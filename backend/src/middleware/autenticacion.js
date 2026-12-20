const jwt = require('jsonwebtoken');
const entorno = require('../config/entorno');
const { ErrorApi } = require('./errores');

// Protege las rutas privadas: exige "Authorization: Bearer <token>".
function autenticar(req, res, next) {
  const [tipo, token] = (req.headers.authorization || '').split(' ');
  if (tipo !== 'Bearer' || !token) {
    return next(new ErrorApi(401, 'Debe iniciar sesión'));
  }
  try {
    const datos = jwt.verify(token, entorno.jwt.secreto);
    // El id sale del token firmado, nunca de un dato que envíe el cliente.
    req.usuarioId = datos.sub;
    return next();
  } catch {
    return next(new ErrorApi(401, 'La sesión expiró. Inicie sesión de nuevo'));
  }
}

module.exports = autenticar;
