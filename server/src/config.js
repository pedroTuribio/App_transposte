require('dotenv').config({ quiet: true });

const path = require('node:path');

const isTest = process.env.NODE_ENV === 'test';
const isProduction = process.env.NODE_ENV === 'production';

module.exports = {
  isTest,
  isProduction,
  port: Number(process.env.PORT) || 8080,
  dbPath:
    process.env.DB_PATH ||
    (isTest ? ':memory:' : path.join(__dirname, '..', 'data', 'meu-transporte.db')),
  jwtSecret: process.env.JWT_SECRET || 'dev-secret-change-me',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '15m',
  refreshTokenTtlDays: Number(process.env.REFRESH_TOKEN_TTL_DAYS) || 30,
  corsOrigin: process.env.CORS_ORIGIN || '*',
  rateLimitWindowMs: Number(process.env.RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000,
  rateLimitMax: Number(process.env.RATE_LIMIT_MAX) || 100,
  adminEmail: process.env.ADMIN_EMAIL || 'admin@transporte.dev',
  adminPassword: process.env.ADMIN_PASSWORD || 'admin123',
};
