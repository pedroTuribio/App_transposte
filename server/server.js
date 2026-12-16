const app = require('./src/app');
const config = require('./src/config');

if (require.main === module) {
  app.listen(config.port, () => {
    console.log(`Servidor rodando em http://localhost:${config.port}`);
    console.log(`Documentação da API em http://localhost:${config.port}/docs`);
    console.log('Contas configuradas (senha padrão: 123456):');
    console.log(' - Pedro:  CPF 390.533.447-05 | pedro@gmail.com');
    console.log(' - Brunna: CPF 482.915.730-50 | brunna@gmail.com');
    console.log(' - Ana:    CPF 123.456.789-09 | ana@carteira.dev');
    console.log(`Painel admin em http://localhost:${config.port}/admin`);
    console.log(` - Admin:  ${config.adminEmail} (senha via ADMIN_PASSWORD)`);
  });
}

module.exports = app;
