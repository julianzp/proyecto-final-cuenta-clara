const app = require('./app');
const { puerto } = require('./config/entorno');

app.listen(puerto, (error) => {
  if (error) throw error;
  console.log(`API de CuentaClara en http://localhost:${puerto}/api`);
});
