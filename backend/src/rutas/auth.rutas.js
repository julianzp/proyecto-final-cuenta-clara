const { Router } = require('express');
const { rateLimit } = require('express-rate-limit');
const autenticar = require('../middleware/autenticacion');
const control = require('../controladores/auth.controlador');

// Frena los intentos masivos de adivinar contraseñas.
const limiteIntentos = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 50,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: { mensaje: 'Demasiados intentos. Espere unos minutos' } },
});

const rutas = Router();
rutas.post('/registro', limiteIntentos, control.registrar);
rutas.post('/login', limiteIntentos, control.iniciarSesion);
rutas.get('/perfil', autenticar, control.obtenerPerfil);

module.exports = rutas;
