// Crea las tablas y una cuenta de demostración con datos ficticios.
// Se puede ejecutar varias veces: si la cuenta ya existe, no la modifica.
const fs = require('node:fs');
const path = require('node:path');
const bcrypt = require('bcryptjs');
const db = require('../src/config/db');

const DEMO = { nombre: 'Usuario Demo', correo: 'demo@cuentaclara.co', contrasena: 'Demo1234' };

// [concepto, categoría, monto, días respecto a hoy, pagado, nota]
const PAGOS = [
  ['Arriendo', 'vivienda', 950000, -2, false, 'Revisar antes de pagar'],
  ['Internet del hogar', 'servicios', 110000, 3, false, 'Factura mensual'],
  ['Energía', 'servicios', 145000, 0, false, ''],
  ['Tarjeta de transporte', 'transporte', 85000, -1, true, ''],
  ['Curso de inglés', 'educacion', 220000, 6, false, 'Cuota 2 de 4'],
  ['Regalo de cumpleaños', 'otros', 70000, -4, true, ''],
];

const PRESUPUESTOS = [
  ['vivienda', 1000000],
  ['servicios', 280000],
  ['transporte', 150000],
];

async function preparar() {
  const esquema = fs.readFileSync(path.join(__dirname, '../db/esquema.sql'), 'utf8');
  await db.query(esquema);

  const hash = await bcrypt.hash(DEMO.contrasena, 10);
  const cliente = await db.connect();
  try {
    // Transacción: se crea la cuenta con todos sus datos o no se crea nada.
    await cliente.query('BEGIN');
    const { rows } = await cliente.query(
      `INSERT INTO usuarios (nombre, correo, contrasena_hash) VALUES ($1, $2, $3)
       ON CONFLICT (correo) DO NOTHING RETURNING id`,
      [DEMO.nombre, DEMO.correo, hash],
    );
    if (rows[0]) {
      for (const [concepto, categoria, monto, dias, pagado, nota] of PAGOS) {
        await cliente.query(
          `INSERT INTO pagos (usuario_id, concepto, categoria, monto, fecha_vencimiento, pagado, nota)
           VALUES ($1, $2, $3, $4, (now() AT TIME ZONE 'America/Bogota')::date + $5::int, $6, $7)`,
          [rows[0].id, concepto, categoria, monto, dias, pagado, nota],
        );
      }
      for (const [categoria, limite] of PRESUPUESTOS) {
        await cliente.query(
          'INSERT INTO presupuestos (usuario_id, categoria, limite) VALUES ($1, $2, $3)',
          [rows[0].id, categoria, limite],
        );
      }
    }
    await cliente.query('COMMIT');
    console.log(rows[0] ? 'Tablas y datos de prueba creados' : 'La base de datos ya estaba lista');
  } catch (error) {
    await cliente.query('ROLLBACK');
    throw error;
  } finally {
    cliente.release();
  }
}

preparar()
  .catch((error) => {
    console.error('No se pudo preparar la base de datos:', error.message);
    process.exitCode = 1;
  })
  .finally(() => db.end());
