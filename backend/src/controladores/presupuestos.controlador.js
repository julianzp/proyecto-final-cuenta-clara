const db = require('../config/db');
const { CATEGORIAS, validarPresupuesto, validarMes } = require('../validadores/validadores');

// Devuelve siempre las cinco categorías con su límite (null si no se ha
// definido) y la suma de los pagos que vencen en el mes consultado.
async function listar(req, res) {
  const primerDia = validarMes(req.query.mes);
  const { rows } = await db.query(
    `SELECT c.categoria, pr.limite, COALESCE(SUM(p.monto), 0)::float8 AS gastado
     FROM unnest($3::text[]) WITH ORDINALITY AS c(categoria, orden)
     LEFT JOIN presupuestos pr
       ON pr.categoria = c.categoria AND pr.usuario_id = $1
     LEFT JOIN pagos p
       ON p.categoria = c.categoria AND p.usuario_id = $1
      AND p.fecha_vencimiento >= $2::date
      AND p.fecha_vencimiento < $2::date + INTERVAL '1 month'
     GROUP BY c.categoria, c.orden, pr.limite
     ORDER BY c.orden`,
    [req.usuarioId, primerDia, CATEGORIAS],
  );
  res.json(rows);
}

// Crea el límite o lo reemplaza si ya existía (UPSERT).
async function guardar(req, res) {
  const { categoria, limite } = validarPresupuesto(req.params.categoria, req.body);
  const { rows } = await db.query(
    `INSERT INTO presupuestos (usuario_id, categoria, limite)
     VALUES ($1, $2, $3)
     ON CONFLICT (usuario_id, categoria) DO UPDATE SET limite = EXCLUDED.limite
     RETURNING categoria, limite`,
    [req.usuarioId, categoria, limite],
  );
  res.json(rows[0]);
}

module.exports = { listar, guardar };
