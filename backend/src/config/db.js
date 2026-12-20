const { Pool, types } = require('pg');
const entorno = require('./entorno');

// PostgreSQL DATE (tipo 1082) llega como texto 'AAAA-MM-DD'. Sin esto, el
// driver lo convierte en Date con hora y la zona horaria puede correr el día.
types.setTypeParser(1082, (valor) => valor);

// El pool reutiliza conexiones en lugar de abrir una por cada petición.
const pool = new Pool(entorno.db);

// Si una conexión inactiva se cae, se registra sin tumbar el servidor.
pool.on('error', (error) => console.error('Conexión inactiva perdida:', error.message));

module.exports = pool;
