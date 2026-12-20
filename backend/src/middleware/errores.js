// Error previsto por la aplicación: lleva el código HTTP y, si aplica,
// un mensaje por cada campo del formulario.
class ErrorApi extends Error {
  constructor(estado, mensaje, campos) {
    super(mensaje);
    this.estado = estado;
    this.campos = campos;
  }
}

function rutaNoEncontrada(req, res, next) {
  next(new ErrorApi(404, 'Ruta no encontrada'));
}

// Todos los errores terminan aquí y salen con el mismo formato JSON.
// Express reconoce este middleware por tener cuatro parámetros.
// eslint-disable-next-line no-unused-vars
function manejadorErrores(error, req, res, next) {
  if (error instanceof ErrorApi) {
    return res
      .status(error.estado)
      .json({ error: { mensaje: error.message, campos: error.campos } });
  }
  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({ error: { mensaje: 'El cuerpo no es un JSON válido' } });
  }
  // Error inesperado: el detalle queda en el servidor, no se le muestra al cliente.
  console.error(error);
  return res.status(500).json({ error: { mensaje: 'Error interno del servidor' } });
}

module.exports = { ErrorApi, rutaNoEncontrada, manejadorErrores };
