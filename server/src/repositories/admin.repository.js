const { getDb } = require('../db/database');

function listUsers() {
  return getDb()
    .prepare(
      `SELECT u.id, u.name, u.email, u.cpf, u.registration, u.card_type, u.role, u.created_at,
              COALESCE(b.amount, 0) AS balance
       FROM users u
       LEFT JOIN balances b ON b.user_id = u.id
       ORDER BY u.id`,
    )
    .all();
}

function listSessions(limit = 200) {
  return getDb()
    .prepare(
      `SELECT s.jti, s.created_at, s.revoked, s.refresh_expires_at,
              u.id AS user_id, u.name, u.email, u.cpf, u.role
       FROM sessions s
       JOIN users u ON u.id = s.user_id
       ORDER BY s.created_at DESC, s.rowid DESC
       LIMIT ?`,
    )
    .all(limit);
}

function stats() {
  const db = getDb();
  const users = db.prepare('SELECT COUNT(*) AS total FROM users').get().total;
  const sessions = db.prepare('SELECT COUNT(*) AS total FROM sessions').get().total;
  const active = db.prepare('SELECT COUNT(*) AS total FROM sessions WHERE revoked = 0').get().total;
  const today = db
    .prepare(
      `SELECT COUNT(*) AS total FROM sessions
       WHERE date(created_at) = date('now')`,
    )
    .get().total;

  return { users, sessions, activeSessions: active, loginsToday: today };
}

function revokeSession(jti) {
  const info = getDb().prepare('UPDATE sessions SET revoked = 1 WHERE jti = ?').run(jti);
  return info.changes > 0;
}

module.exports = { listUsers, listSessions, stats, revokeSession };
