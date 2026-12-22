require('dotenv').config({ quiet: true });

const path = require('node:path');

const isTest = process.env.NODE_ENV === 'test';
const isProduction = process.env.NODE_ENV === 'production';

const DEV_JWT_SECRET = 'dev-secret-change-me';
const DEV_ADMIN_PASSWORD = 'admin123';
const DEFAULT_CORS_ORIGINS = [
  'http://localhost:8080',
  'http://127.0.0.1:8080',
  'http://localhost:5000',
];

const jwtSecret = process.env.JWT_SECRET || DEV_JWT_SECRET;
const adminPassword = process.env.ADMIN_PASSWORD || DEV_ADMIN_PASSWORD;

if (isProduction) {
  if (jwtSecret === DEV_JWT_SECRET) {
    throw new Error('JWT_SECRET deve ser definido com um valor seguro em producao.');
  }
  if (adminPassword === DEV_ADMIN_PASSWORD) {
    throw new Error('ADMIN_PASSWORD deve ser definido em producao.');
  }
}

module.exports = {
  isTest,
  isProduction,
  port: Number(process.env.PORT) || 8080,
  dbPath:
    process.env.DB_PATH ||
    (isTest ? ':memory:' : path.join(__dirname, '..', 'data', 'meu-transporte.db')),
  jwtSecret,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '15m',
  refreshTokenTtlDays: Number(process.env.REFRESH_TOKEN_TTL_DAYS) || 30,
  corsOrigin: process.env.CORS_ORIGIN
    ? process.env.CORS_ORIGIN.split(',').map((origin) => origin.trim())
    : DEFAULT_CORS_ORIGINS,
  rateLimitWindowMs: Number(process.env.RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000,
  rateLimitMax: Number(process.env.RATE_LIMIT_MAX) || 100,
  adminEmail: process.env.ADMIN_EMAIL || 'admin@transporte.dev',
  adminPassword,
};
