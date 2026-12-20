const express = require('express');
const cors = require('cors');
const db = require('./config/db');
const autenticar = require('./middleware/autenticacion');
const { rutaNoEncontrada, manejadorErrores } = require('./middleware/errores');

const app = express();
app.disable('x-powered-by');
app.use(cors()); // Necesario solo si la app se ejecuta en un navegador.
app.use(express.json({ limit: '20kb' }));

// Comprueba que la API y la base de datos respondan.
app.get('/api/salud', async (req, res) => {
  await db.query('SELECT 1');
  res.json({ estado: 'ok' });
});

// Express 5 envía al manejador de errores las promesas rechazadas, así que
// los controladores async no necesitan try/catch para eso.
app.use('/api/auth', require('./rutas/auth.rutas'));
app.use('/api/pagos', autenticar, require('./rutas/pagos.rutas'));
app.use('/api/presupuestos', autenticar, require('./rutas/presupuestos.rutas'));

app.use(rutaNoEncontrada);
app.use(manejadorErrores);

module.exports = app;
