const db = require('../config/db');
const { ErrorApi } = require('../middleware/errores');
const { validarPago, validarEstado, validarId } = require('../validadores/validadores');

// Los alias dejan el JSON con los mismos nombres que usa el modelo en Dart.
const COLUMNAS = `id, concepto, categoria, monto,
  fecha_vencimiento AS "fechaVencimiento", pagado, nota`;

// Todas las consultas filtran por usuario_id: nadie puede leer ni modificar
// los pagos de otra persona aunque conozca el id.

async function listar(req, res) {
  const { rows } = await db.query(
    `SELECT ${COLUMNAS} FROM pagos
     WHERE usuario_id = $1
     ORDER BY fecha_vencimiento, creado_en`,
    [req.usuarioId],
  );
  res.json(rows);
}

async function crear(req, res) {
  const pago = validarPago(req.body);
  // Los valores van como parámetros ($1, $2...), lo que evita inyección SQL.
  const { rows } = await db.query(
    `INSERT INTO pagos (usuario_id, concepto, categoria, monto, fecha_vencimiento, pagado, nota)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING ${COLUMNAS}`,
    [
      req.usuarioId,
      pago.concepto,
      pago.categoria,
      pago.monto,
      pago.fechaVencimiento,
      pago.pagado,
      pago.nota,
    ],
  );
  res.status(201).json(rows[0]);
}

async function actualizar(req, res) {
  const id = validarId(req.params.id);
  const pago = validarPago(req.body);
  const { rows } = await db.query(
    `UPDATE pagos
     SET concepto = $3, categoria = $4, monto = $5, fecha_vencimiento = $6,
         pagado = $7, nota = $8, actualizado_en = now()
     WHERE id = $1 AND usuario_id = $2
     RETURNING ${COLUMNAS}`,
    [
      id,
      req.usuarioId,
      pago.concepto,
      pago.categoria,
      pago.monto,
      pago.fechaVencimiento,
      pago.pagado,
      pago.nota,
    ],
  );
  if (!rows[0]) throw new ErrorApi(404, 'Pago no encontrado');
  res.json(rows[0]);
}

async function cambiarEstado(req, res) {
  const id = validarId(req.params.id);
  const pagado = validarEstado(req.body);
  const { rows } = await db.query(
    `UPDATE pagos SET pagado = $3, actualizado_en = now()
     WHERE id = $1 AND usuario_id = $2
     RETURNING ${COLUMNAS}`,
    [id, req.usuarioId, pagado],
  );
  if (!rows[0]) throw new ErrorApi(404, 'Pago no encontrado');
  res.json(rows[0]);
}

async function eliminar(req, res) {
  const id = validarId(req.params.id);
  const { rowCount } = await db.query('DELETE FROM pagos WHERE id = $1 AND usuario_id = $2', [
    id,
    req.usuarioId,
  ]);
  if (rowCount === 0) throw new ErrorApi(404, 'Pago no encontrado');
  res.status(204).end();
}

module.exports = { listar, crear, actualizar, cambiarEstado, eliminar };
