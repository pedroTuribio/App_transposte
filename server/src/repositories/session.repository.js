const { getDb } = require('../db/database');

function create(jti, userId, refreshHash, refreshExpiresAt) {
  getDb()
    .prepare(
      `INSERT INTO sessions (jti, user_id, refresh_hash, refresh_expires_at)
       VALUES (?, ?, ?, ?)`,
    )
    .run(jti, userId, refreshHash, refreshExpiresAt);
}

function isActive(jti) {
  const row = getDb().prepare('SELECT revoked FROM sessions WHERE jti = ?').get(jti);
  return Boolean(row) && row.revoked === 0;
}

function findByRefreshHash(refreshHash) {
  return getDb()
    .prepare(
      `SELECT jti, user_id, revoked, refresh_expires_at
       FROM sessions WHERE refresh_hash = ?`,
    )
    .get(refreshHash);
}

function rotate(jti, refreshHash, refreshExpiresAt) {
  getDb()
    .prepare(
      `UPDATE sessions
       SET refresh_hash = ?, refresh_expires_at = ?
       WHERE jti = ? AND revoked = 0`,
    )
    .run(refreshHash, refreshExpiresAt, jti);
}

function revoke(jti) {
  getDb().prepare('UPDATE sessions SET revoked = 1 WHERE jti = ?').run(jti);
}

module.exports = { create, isActive, findByRefreshHash, rotate, revoke };
