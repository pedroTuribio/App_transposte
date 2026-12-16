const bcrypt = require('bcryptjs');

const config = require('../config');
const { getDb } = require('./database');

const demoUsers = [
  {
    id: 1,
    name: 'Pedro',
    email: 'pedro@gmail.com',
    cpf: '39053344705',
    registration: '202600101',
    cardNumber: '2026 0010 1001 4821',
    cardType: 'Estudantil',
    balance: 65.0,
    transactions: [
      {
        id: 12,
        type: 'recharge',
        description: 'Recarga Outubro',
        amount: 40.0,
        date: '2026-10-10T11:00:00Z',
      },
      {
        id: 13,
        type: 'trip',
        description: 'Passagem - Linha 204',
        amount: -5.0,
        date: '2026-10-18T07:45:00Z',
      },
      {
        id: 1,
        type: 'recharge',
        description: 'Recarga Pix',
        amount: 80.0,
        date: '2026-11-02T10:15:00Z',
      },
      {
        id: 2,
        type: 'trip',
        description: 'Passagem - Linha 101',
        amount: -5.0,
        date: '2026-11-05T07:20:00Z',
      },
      {
        id: 3,
        type: 'trip',
        description: 'Passagem - Linha 204',
        amount: -5.0,
        date: '2026-11-12T18:10:00Z',
      },
      {
        id: 4,
        type: 'trip',
        description: 'Passagem - Linha 101',
        amount: -5.0,
        date: '2026-11-20T07:25:00Z',
      },
    ],
  },
  {
    id: 2,
    name: 'Brunna',
    email: 'brunna@gmail.com',
    cpf: '48291573050',
    registration: '202600102',
    cardNumber: '2026 0010 2002 7394',
    cardType: 'Comum',
    balance: 54.5,
    transactions: [
      {
        id: 14,
        type: 'recharge',
        description: 'Recarga Outubro',
        amount: 30.0,
        date: '2026-10-12T09:15:00Z',
      },
      {
        id: 15,
        type: 'trip',
        description: 'Passagem - Linha 302',
        amount: -2.75,
        date: '2026-10-22T14:20:00Z',
      },
      {
        id: 5,
        type: 'recharge',
        description: 'Recarga Terminal',
        amount: 60.0,
        date: '2026-11-03T08:40:00Z',
      },
      {
        id: 6,
        type: 'trip',
        description: 'Passagem - Linha 302',
        amount: -2.75,
        date: '2026-11-08T13:05:00Z',
      },
      {
        id: 7,
        type: 'trip',
        description: 'Passagem - Linha 302',
        amount: -2.75,
        date: '2026-11-18T17:50:00Z',
      },
    ],
  },
  {
    id: 3,
    name: 'Ana Souza',
    email: 'ana@carteira.dev',
    cpf: '12345678909',
    registration: '202600103',
    cardNumber: '2026 0010 3003 5510',
    cardType: 'Idoso',
    balance: 42.5,
    transactions: [
      {
        id: 8,
        type: 'recharge',
        description: 'Recarga',
        amount: 50.0,
        date: '2026-11-01T09:00:00Z',
      },
      {
        id: 9,
        type: 'trip',
        description: 'Passagem - Linha 101',
        amount: -2.5,
        date: '2026-11-03T07:15:00Z',
      },
      {
        id: 10,
        type: 'trip',
        description: 'Passagem - Linha 101',
        amount: -2.5,
        date: '2026-11-03T12:40:00Z',
      },
      {
        id: 11,
        type: 'trip',
        description: 'Passagem - Linha 205',
        amount: -2.5,
        date: '2026-11-04T07:10:00Z',
      },
    ],
  },
];

/** Garante que a conta de administrador exista, mesmo em bancos já povoados. */
function ensureAdmin(db) {
  const existing = db
    .prepare('SELECT id FROM users WHERE email = ? COLLATE NOCASE')
    .get(config.adminEmail);

  if (existing) {
    db.prepare("UPDATE users SET role = 'admin' WHERE id = ?").run(existing.id);
    return existing.id;
  }

  const info = db
    .prepare(
      `INSERT INTO users (name, email, cpf, registration, card_number, card_type, password_hash, role)
       VALUES (?, ?, ?, ?, ?, ?, ?, 'admin')`,
    )
    .run(
      'Administrador',
      config.adminEmail,
      '00000000000',
      'ADMIN001',
      '0000 0000 0000 0000',
      'Comum',
      bcrypt.hashSync(config.adminPassword, 10),
    );

  db.prepare('INSERT INTO balances (user_id, amount) VALUES (?, 0)').run(info.lastInsertRowid);

  return Number(info.lastInsertRowid);
}

function seed() {
  const db = getDb();
  const { count } = db.prepare('SELECT COUNT(*) AS count FROM users').get();

  if (count === 0) {
    const insertUser = db.prepare(`
      INSERT INTO users (id, name, email, cpf, registration, card_number, card_type, password_hash)
      VALUES (@id, @name, @email, @cpf, @registration, @cardNumber, @cardType, @passwordHash)
    `);
    const insertBalance = db.prepare('INSERT INTO balances (user_id, amount) VALUES (?, ?)');
    const insertTransaction = db.prepare(`
      INSERT INTO transactions (id, user_id, type, description, amount, date)
      VALUES (@id, @userId, @type, @description, @amount, @date)
    `);

    const passwordHash = bcrypt.hashSync('123456', 10);

    const run = db.transaction(() => {
      for (const user of demoUsers) {
        insertUser.run({
          id: user.id,
          name: user.name,
          email: user.email,
          cpf: user.cpf,
          registration: user.registration,
          cardNumber: user.cardNumber,
          cardType: user.cardType || 'Estudantil',
          passwordHash,
        });
        insertBalance.run(user.id, user.balance);
        for (const transaction of user.transactions) {
          insertTransaction.run({
            id: transaction.id,
            userId: user.id,
            type: transaction.type,
            description: transaction.description,
            amount: transaction.amount,
            date: transaction.date,
          });
        }
      }
    });

    run();
  }

  ensureAdmin(db);
}

module.exports = { seed, demoUsers, ensureAdmin };
