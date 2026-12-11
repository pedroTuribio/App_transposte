const config = require('../config');

function notFound(_req, res) {
  res.status(404).json({ message: 'Rota não encontrada' });
}

function errorHandler(error, _req, res, _next) {
  if (res.headersSent) return;

  const status = error.status || 500;

  if (!config.isTest) {
    console.error(error);
  }

  res.status(status).json({
    message: status === 500 ? 'Erro interno do servidor.' : error.message,
  });
}

module.exports = { notFound, errorHandler };
