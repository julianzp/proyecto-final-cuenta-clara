// Lee las variables de entorno una sola vez y falla al arrancar si falta
// alguna: es mejor que descubrirlo cuando un usuario intenta iniciar sesión.
require('dotenv').config({ quiet: true });

const obligatorias = ['DB_HOST', 'DB_PORT', 'DB_NAME', 'DB_USER', 'DB_PASSWORD', 'JWT_SECRET'];
const faltantes = obligatorias.filter((nombre) => !process.env[nombre]);
if (faltantes.length > 0) {
  throw new Error(
    `Faltan variables de entorno: ${faltantes.join(', ')}. Copie .env.example como .env.`,
  );
}
if (process.env.JWT_SECRET.length < 32) {
  throw new Error('JWT_SECRET debe tener al menos 32 caracteres.');
}

module.exports = {
  puerto: Number(process.env.PORT) || 3000,
  db: {
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
  },
  jwt: {
    secreto: process.env.JWT_SECRET,
    expira: process.env.JWT_EXPIRA || '7d',
  },
};
