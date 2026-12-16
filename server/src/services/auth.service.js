const crypto = require('node:crypto');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const config = require('../config');
const { getDb } = require('../db/database');
const users = require('../repositories/user.repository');
const sessions = require('../repositories/session.repository');

const REFRESH_TOKEN_BYTES = 48;

function hashToken(value) {
  return crypto.createHash('sha256').update(value).digest('hex');
}

function newRefreshToken() {
  return crypto.randomBytes(REFRESH_TOKEN_BYTES).toString('base64url');
}

function refreshExpiresAt() {
  const ttlMs = config.refreshTokenTtlDays * 24 * 60 * 60 * 1000;
  return new Date(Date.now() + ttlMs).toISOString();
}

function issueAccessToken(user, sessionId) {
  return jwt.sign(
    { sub: String(user.id), sid: sessionId, jti: crypto.randomUUID() },
    config.jwtSecret,
    { expiresIn: config.jwtExpiresIn },
  );
}

function createSession(user) {
  const sessionId = crypto.randomUUID();
  const refreshToken = newRefreshToken();
  sessions.create(sessionId, user.id, hashToken(refreshToken), refreshExpiresAt());

  return {
    token: issueAccessToken(user, sessionId),
    refreshToken,
    user: users.toPublic(user),
  };
}

function login(email, password) {
  const user = users.findByEmail(email);
  if (!user || !bcrypt.compareSync(password, user.passwordHash)) {
    return null;
  }
  return createSession(user);
}

const CARD_TYPES = new Set(['Comum', 'Estudantil', 'Idoso', 'PCD']);
function normalizeCardType(value) {
  const raw = String(value || '').trim();
  if (CARD_TYPES.has(raw)) return raw;
  const v = raw.toLowerCase();
  if (v === 'estudante' || v === 'student') return 'Estudantil';
  if (v === 'comum' || v === 'normal') return 'Comum';
  if (v === 'idoso' || v === 'senior' || v === 'elderly') return 'Idoso';
  if (v === 'pcd' || v === 'deficiente') return 'PCD';
  return 'Estudantil';
}

function register({ name, email, password, cardType }) {
  if (users.findByEmail(email)) {
    return { conflict: true };
  }

  const cpfMatch = String(email).match(/^(\d{11})@transporte\.dev$/i);
  const cpf = cpfMatch ? cpfMatch[1] : '';
  const { count } = getDb().prepare('SELECT COUNT(*) AS count FROM users').get();
  const id = count + 1;

  const user = users.create({
    name,
    email,
    cpf,
    registration: `202600${100 + id}`,
    cardNumber: `2026 0010 ${String(id).padStart(4, '0')} 0001`,
    cardType: normalizeCardType(cardType),
    passwordHash: bcrypt.hashSync(password, 10),
  });

  return createSession(user);
}

/**
 * Renova o access token usando um refresh token válido.
 * O refresh token é rotativo: o anterior deixa de funcionar após o uso.
 */
function refresh(refreshToken) {
  if (typeof refreshToken !== 'string' || refreshToken.length === 0) {
    return null;
  }

  const session = sessions.findByRefreshHash(hashToken(refreshToken));
  if (!session || session.revoked) return null;

  if (Date.parse(session.refresh_expires_at) <= Date.now()) {
    sessions.revoke(session.jti);
    return null;
  }

  const user = users.findById(session.user_id);
  if (!user) {
    sessions.revoke(session.jti);
    return null;
  }

  const nextRefreshToken = newRefreshToken();
  sessions.rotate(session.jti, hashToken(nextRefreshToken), refreshExpiresAt());

  return {
    token: issueAccessToken(user, session.jti),
    refreshToken: nextRefreshToken,
    user: users.toPublic(user),
  };
}

function setPassword(userId, password) {
  users.updatePassword(userId, bcrypt.hashSync(password, 10));
}

function logout(sessionId) {
  sessions.revoke(sessionId);
}

module.exports = { login, register, refresh, setPassword, logout };
