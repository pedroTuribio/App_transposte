const { getDb } = require('../db/database');

function mapTransaction(row) {
  return {
    id: row.id,
    type: row.type,
    description: row.description,
    amount: row.amount,
    date: row.date,
  };
}

function listByUser(userId) {
  return getDb()
    .prepare(
      `
      SELECT * FROM transactions
      WHERE user_id = ?
      ORDER BY datetime(date) ASC, id ASC
    `,
    )
    .all(userId)
    .map(mapTransaction);
}

function create({ userId, type, description, amount, date }) {
  const info = getDb()
    .prepare(
      `
      INSERT INTO transactions (user_id, type, description, amount, date)
      VALUES (?, ?, ?, ?, ?)
    `,
    )
    .run(userId, type, description, amount, date);

  const row = getDb().prepare('SELECT * FROM transactions WHERE id = ?').get(info.lastInsertRowid);

  return mapTransaction(row);
}

module.exports = { listByUser, create };
