const fs = require('node:fs');
const path = require('node:path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const swaggerUi = require('swagger-ui-express');
const YAML = require('yaml');

const config = require('./config');
const { getDb } = require('./db/database');
const { seed } = require('./db/seed');
const routes = require('./routes');
const { notFound, errorHandler } = require('./middlewares/error');

getDb();
seed();

const openapiDocument = YAML.parse(
  fs.readFileSync(path.join(__dirname, 'docs', 'openapi.yaml'), 'utf8'),
);

const app = express();

app.disable('x-powered-by');
app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        scriptSrc: ["'self'", "'unsafe-inline'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        imgSrc: ["'self'", 'data:'],
      },
    },
  }),
);
app.use(cors({ origin: config.corsOrigin }));
app.use(express.json({ limit: '100kb' }));
app.use(
  rateLimit({
    windowMs: config.rateLimitWindowMs,
    max: config.rateLimitMax,
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => config.isTest,
  }),
);

if (!config.isTest) {
  app.use((req, _res, next) => {
    console.log(`${new Date().toLocaleTimeString()}  ${req.method} ${req.originalUrl}`);
    next();
  });
}

app.get('/', (_req, res) => {
  res.json({ status: 'ok', app: 'meu-transporte-api' });
});

app.use('/docs', swaggerUi.serve, swaggerUi.setup(openapiDocument));
app.use(routes);
app.use('/admin', express.static(path.join(__dirname, 'public', 'admin')));

app.use(notFound);
app.use(errorHandler);

module.exports = app;
