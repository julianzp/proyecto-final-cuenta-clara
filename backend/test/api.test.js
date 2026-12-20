// Pruebas de integración: levantan la API en un puerto libre y usan la base
// de datos configurada en .env. Los usuarios que crean se borran al final.
const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const app = require('../src/app');
const db = require('../src/config/db');

const sufijo = Date.now();
const correoA = `a${sufijo}@prueba.test`;
const correoB = `b${sufijo}@prueba.test`;
const CLAVE = 'Prueba1234';
const PAGO = {
  concepto: 'Agua',
  categoria: 'servicios',
  monto: 60000,
  fechaVencimiento: '2026-03-31',
  pagado: false,
  nota: '',
};
let servidor;
let tokenA;
let tokenB;

async function api(metodo, ruta, { token, cuerpo } = {}) {
  const respuesta = await fetch(`http://localhost:${servidor.address().port}/api${ruta}`, {
    method: metodo,
    headers: {
      'Content-Type': 'application/json',
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    body: cuerpo && JSON.stringify(cuerpo),
  });
  const texto = await respuesta.text();
  return { estado: respuesta.status, datos: texto ? JSON.parse(texto) : null };
}

before(async () => {
  servidor = app.listen(0);
  await new Promise((listo) => servidor.once('listening', listo));
  const registrar = (nombre, correo) =>
    api('POST', '/auth/registro', { cuerpo: { nombre, correo, contrasena: CLAVE } });
  tokenA = (await registrar('Ana', correoA)).datos.token;
  tokenB = (await registrar('Beto', correoB)).datos.token;
});

after(async () => {
  await db.query('DELETE FROM usuarios WHERE correo = ANY($1)', [[correoA, correoB]]);
  servidor.close();
  await db.end();
});

test('la contraseña se guarda cifrada con bcrypt', async () => {
  const { rows } = await db.query('SELECT contrasena_hash FROM usuarios WHERE correo = $1', [correoA]);
  assert.match(rows[0].contrasena_hash, /^\$2[aby]\$10\$/);
});

test('registro rechaza correo repetido y datos inválidos', async () => {
  const repetido = await api('POST', '/auth/registro', {
    cuerpo: { nombre: 'Ana', correo: correoA.toUpperCase(), contrasena: CLAVE },
  });
  assert.equal(repetido.estado, 409);
  const invalido = await api('POST', '/auth/registro', {
    cuerpo: { nombre: '', correo: 'x', contrasena: '123' },
  });
  assert.equal(invalido.estado, 400);
  assert.deepEqual(Object.keys(invalido.datos.error.campos), ['nombre', 'correo', 'contrasena']);
});

test('login correcto e incorrecto', async () => {
  const bien = await api('POST', '/auth/login', { cuerpo: { correo: correoA, contrasena: CLAVE } });
  assert.equal(bien.estado, 200);
  assert.equal(bien.datos.usuario.contrasena_hash, undefined);
  const mal = await api('POST', '/auth/login', { cuerpo: { correo: correoA, contrasena: 'otra' } });
  assert.equal(mal.estado, 401);
});

test('las rutas privadas exigen un token válido', async () => {
  assert.equal((await api('GET', '/pagos')).estado, 401);
  assert.equal((await api('GET', '/pagos', { token: 'falso' })).estado, 401);
});

test('crear, editar, cambiar estado y eliminar un pago', async () => {
  const creado = await api('POST', '/pagos', { token: tokenA, cuerpo: PAGO });
  assert.equal(creado.estado, 201);
  assert.equal(creado.datos.fechaVencimiento, '2026-03-31');
  const { id } = creado.datos;

  const editado = await api('PUT', `/pagos/${id}`, { token: tokenA, cuerpo: { ...PAGO, monto: 75000 } });
  assert.equal(editado.datos.monto, 75000);
  const pagado = await api('PATCH', `/pagos/${id}/estado`, { token: tokenA, cuerpo: { pagado: true } });
  assert.equal(pagado.datos.pagado, true);

  const lista = await api('GET', '/pagos', { token: tokenA });
  assert.deepEqual(lista.datos, [pagado.datos]);

  assert.equal((await api('DELETE', `/pagos/${id}`, { token: tokenA })).estado, 204);
  assert.deepEqual((await api('GET', '/pagos', { token: tokenA })).datos, []);
});

test('un usuario no puede ver ni modificar pagos de otro', async () => {
  const { datos } = await api('POST', '/pagos', { token: tokenA, cuerpo: PAGO });
  assert.deepEqual((await api('GET', '/pagos', { token: tokenB })).datos, []);
  assert.equal((await api('PUT', `/pagos/${datos.id}`, { token: tokenB, cuerpo: PAGO })).estado, 404);
  assert.equal((await api('DELETE', `/pagos/${datos.id}`, { token: tokenB })).estado, 404);
  await api('DELETE', `/pagos/${datos.id}`, { token: tokenA });
});

test('el servidor valida el pago aunque la app no lo haga', async () => {
  const { estado, datos } = await api('POST', '/pagos', {
    token: tokenA,
    cuerpo: { ...PAGO, concepto: ' ', monto: -5, categoria: 'lujo', fechaVencimiento: '2026-02-31' },
  });
  assert.equal(estado, 400);
  assert.deepEqual(Object.keys(datos.error.campos), [
    'concepto',
    'categoria',
    'monto',
    'fechaVencimiento',
  ]);
  assert.equal((await api('PUT', '/pagos/no-es-uuid', { token: tokenA, cuerpo: PAGO })).estado, 404);
});

test('el presupuesto suma solo los pagos del mes y se puede reemplazar', async () => {
  await api('POST', '/pagos', { token: tokenB, cuerpo: PAGO });
  await api('POST', '/pagos', { token: tokenB, cuerpo: { ...PAGO, fechaVencimiento: '2026-04-01' } });
  await api('PUT', '/presupuestos/servicios', { token: tokenB, cuerpo: { limite: 100000 } });
  await api('PUT', '/presupuestos/servicios', { token: tokenB, cuerpo: { limite: 200000 } });

  const { datos } = await api('GET', '/presupuestos?mes=2026-03', { token: tokenB });
  assert.equal(datos.length, 5);
  assert.deepEqual(datos[1], { categoria: 'servicios', limite: 200000, gastado: 60000 });
  assert.deepEqual(datos[0], { categoria: 'vivienda', limite: null, gastado: 0 });
  assert.equal((await api('GET', '/presupuestos?mes=marzo', { token: tokenB })).estado, 400);
});
