const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
const entorno = require('../config/entorno');
const { ErrorApi } = require('../middleware/errores');
const { validarRegistro, validarLogin } = require('../validadores/validadores');

const RONDAS_BCRYPT = 10;
const VIOLACION_UNICIDAD = '23505'; // Código de PostgreSQL para UNIQUE.

// Respuesta común de registro y login. Nunca incluye el hash.
function crearSesion(usuario) {
  const token = jwt.sign({}, entorno.jwt.secreto, {
    subject: usuario.id,
    expiresIn: entorno.jwt.expira,
  });
  return {
    token,
    usuario: { id: usuario.id, nombre: usuario.nombre, correo: usuario.correo },
  };
}

async function registrar(req, res) {
  const { nombre, correo, contrasena } = validarRegistro(req.body);
  const hash = await bcrypt.hash(contrasena, RONDAS_BCRYPT);
  try {
    const { rows } = await db.query(
      `INSERT INTO usuarios (nombre, correo, contrasena_hash)
       VALUES ($1, $2, $3)
       RETURNING id, nombre, correo`,
      [nombre, correo, hash],
    );
    res.status(201).json(crearSesion(rows[0]));
  } catch (error) {
    if (error.code === VIOLACION_UNICIDAD) {
      throw new ErrorApi(409, 'Ya existe una cuenta con ese correo', {
        correo: 'Este correo ya está registrado',
      });
    }
    throw error;
  }
}

async function iniciarSesion(req, res) {
  const { correo, contrasena } = validarLogin(req.body);
  const { rows } = await db.query('SELECT * FROM usuarios WHERE correo = $1', [correo]);
  const usuario = rows[0];
  const coincide = usuario && (await bcrypt.compare(contrasena, usuario.contrasena_hash));
  // El mismo mensaje en ambos casos: no se revela qué correos existen.
  if (!coincide) throw new ErrorApi(401, 'Correo o contraseña incorrectos');
  res.json(crearSesion(usuario));
}

async function obtenerPerfil(req, res) {
  const { rows } = await db.query('SELECT id, nombre, correo FROM usuarios WHERE id = $1', [
    req.usuarioId,
  ]);
  if (!rows[0]) throw new ErrorApi(401, 'La cuenta ya no existe');
  res.json(rows[0]);
}

module.exports = { registrar, iniciarSesion, obtenerPerfil };
