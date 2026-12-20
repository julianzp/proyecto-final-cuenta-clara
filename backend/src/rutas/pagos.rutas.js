const { Router } = require('express');
const control = require('../controladores/pagos.controlador');

const rutas = Router();
rutas.get('/', control.listar);
rutas.post('/', control.crear);
rutas.put('/:id', control.actualizar);
rutas.patch('/:id/estado', control.cambiarEstado);
rutas.delete('/:id', control.eliminar);

module.exports = rutas;
