const { ErrorApi } = require('../middleware/errores');

const CATEGORIAS = ['vivienda', 'servicios', 'transporte', 'educacion', 'otros'];
const MONTO_MAXIMO = 1_000_000_000;
const FORMATO_CORREO = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const FORMATO_UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;

const texto = (valor) => (typeof valor === 'string' ? valor.trim() : '');

// Si hay errores lanza un 400 con el mensaje de cada campo.
function comprobar(campos) {
  if (Object.keys(campos).length > 0) {
    throw new ErrorApi(400, 'Revise los datos ingresados', campos);
  }
}

// Acepta solo fechas reales: '2026-02-31' tiene el formato pero no existe.
function esFechaValida(valor) {
  if (typeof valor !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(valor)) return false;
  const fecha = new Date(`${valor}T00:00:00Z`);
  return !Number.isNaN(fecha.getTime()) && fecha.toISOString().startsWith(valor);
}

function errorMonto(valor) {
  if (!Number.isInteger(valor) || valor <= 0) return 'Debe ser un número entero mayor a cero';
  if (valor > MONTO_MAXIMO) return 'El valor es demasiado alto';
  return null;
}

function validarRegistro(cuerpo = {}) {
  const nombre = texto(cuerpo.nombre);
  const correo = texto(cuerpo.correo).toLowerCase();
  const contrasena = typeof cuerpo.contrasena === 'string' ? cuerpo.contrasena : '';
  const errores = {};

  if (nombre.length < 2 || nombre.length > 60) errores.nombre = 'Debe tener entre 2 y 60 caracteres';
  if (!FORMATO_CORREO.test(correo) || correo.length > 120) errores.correo = 'Correo no válido';
  if (contrasena.length < 8 || !/[a-z]/i.test(contrasena) || !/\d/.test(contrasena)) {
    errores.contrasena = 'Mínimo 8 caracteres, con letras y números';
  } else if (Buffer.byteLength(contrasena) > 72) {
    errores.contrasena = 'Máximo 72 caracteres'; // bcrypt ignora lo que pase de 72 bytes.
  }
  comprobar(errores);
  return { nombre, correo, contrasena };
}

function validarLogin(cuerpo = {}) {
  const correo = texto(cuerpo.correo).toLowerCase();
  const contrasena = typeof cuerpo.contrasena === 'string' ? cuerpo.contrasena : '';
  const errores = {};
  if (!FORMATO_CORREO.test(correo)) errores.correo = 'Correo no válido';
  if (!contrasena) errores.contrasena = 'La contraseña es obligatoria';
  comprobar(errores);
  return { correo, contrasena };
}

function validarPago(cuerpo = {}) {
  const concepto = texto(cuerpo.concepto);
  const nota = texto(cuerpo.nota);
  const errores = {};

  if (!concepto || concepto.length > 60) errores.concepto = 'Debe tener entre 1 y 60 caracteres';
  if (!CATEGORIAS.includes(cuerpo.categoria)) errores.categoria = 'Categoría no válida';
  const monto = errorMonto(cuerpo.monto);
  if (monto) errores.monto = monto;
  if (!esFechaValida(cuerpo.fechaVencimiento)) errores.fechaVencimiento = 'Fecha no válida';
  if (typeof cuerpo.pagado !== 'boolean') errores.pagado = 'Debe ser verdadero o falso';
  if (nota.length > 120) errores.nota = 'Máximo 120 caracteres';
  comprobar(errores);

  return {
    concepto,
    categoria: cuerpo.categoria,
    monto: cuerpo.monto,
    fechaVencimiento: cuerpo.fechaVencimiento,
    pagado: cuerpo.pagado,
    nota,
  };
}

function validarEstado(cuerpo = {}) {
  comprobar(typeof cuerpo.pagado === 'boolean' ? {} : { pagado: 'Debe ser verdadero o falso' });
  return cuerpo.pagado;
}

function validarId(id) {
  // Un id mal formado se trata igual que uno inexistente.
  if (!FORMATO_UUID.test(id)) throw new ErrorApi(404, 'Pago no encontrado');
  return id;
}

function validarPresupuesto(categoria, cuerpo = {}) {
  const errores = {};
  if (!CATEGORIAS.includes(categoria)) errores.categoria = 'Categoría no válida';
  const limite = errorMonto(cuerpo.limite);
  if (limite) errores.limite = limite;
  comprobar(errores);
  return { categoria, limite: cuerpo.limite };
}

// Recibe 'AAAA-MM' y devuelve el primer día de ese mes.
function validarMes(mes) {
  const primerDia = `${mes}-01`;
  comprobar(esFechaValida(primerDia) ? {} : { mes: 'Use el formato AAAA-MM' });
  return primerDia;
}

module.exports = {
  CATEGORIAS,
  validarRegistro,
  validarLogin,
  validarPago,
  validarEstado,
  validarId,
  validarPresupuesto,
  validarMes,
};
