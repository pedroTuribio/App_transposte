const { getDb } = require('../db/database');

function getAmount(userId) {
  const row = getDb().prepare('SELECT amount FROM balances WHERE user_id = ?').get(userId);
  return row ? row.amount : 0;
}

function setAmount(userId, amount) {
  getDb()
    .prepare(
      `
      INSERT INTO balances (user_id, amount) VALUES (?, ?)
      ON CONFLICT (user_id) DO UPDATE SET amount = excluded.amount
    `,
    )
    .run(userId, amount);
}

module.exports = { getAmount, setAmount };
