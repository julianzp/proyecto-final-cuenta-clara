const { Router } = require('express');
const control = require('../controladores/presupuestos.controlador');

const rutas = Router();
rutas.get('/', control.listar);
rutas.put('/:categoria', control.guardar);

module.exports = rutas;
