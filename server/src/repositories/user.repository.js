const { getDb } = require('../db/database');

function mapUser(row) {
  if (!row) return null;
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    cpf: row.cpf,
    registration: row.registration,
    cardNumber: row.card_number,
    cardType: row.card_type,
    passwordHash: row.password_hash,
    role: row.role,
  };
}

function findByEmail(email) {
  const row = getDb().prepare('SELECT * FROM users WHERE email = ? COLLATE NOCASE').get(email);
  return mapUser(row);
}

function findById(id) {
  const row = getDb().prepare('SELECT * FROM users WHERE id = ?').get(id);
  return mapUser(row);
}

function create({ name, email, cpf, registration, cardNumber, cardType, passwordHash }) {
  const db = getDb();

  const insert = db.transaction(() => {
    const info = db
      .prepare(
        `
        INSERT INTO users (name, email, cpf, registration, card_number, card_type, password_hash)
        VALUES (?, ?, ?, ?, ?, ?, ?)
      `,
      )
      .run(name, email, cpf, registration, cardNumber, cardType || 'Estudantil', passwordHash);
    db.prepare('INSERT INTO balances (user_id, amount) VALUES (?, 0)').run(info.lastInsertRowid);
    return Number(info.lastInsertRowid);
  });

  return findById(insert());
}

function updatePassword(id, passwordHash) {
  getDb().prepare('UPDATE users SET password_hash = ? WHERE id = ?').run(passwordHash, id);
}

function toPublic(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    cpf: user.cpf,
    registration: user.registration,
    isAdmin: user.role === 'admin',
  };
}

module.exports = { findByEmail, findById, create, updatePassword, toPublic };
