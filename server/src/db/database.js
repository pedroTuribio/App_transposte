const fs = require('node:fs');
const path = require('node:path');
const Database = require('better-sqlite3');

const config = require('../config');

let db;

function getDb() {
  if (db) return db;

  if (config.dbPath !== ':memory:') {
    fs.mkdirSync(path.dirname(config.dbPath), { recursive: true });
  }

  db = new Database(config.dbPath);
  db.pragma('journal_mode = WAL');
  db.pragma('foreign_keys = ON');

  const schema = fs.readFileSync(path.join(__dirname, 'schema.sql'), 'utf8');
  db.exec(schema);
  migrate(db);

  return db;
}

/** Migrações leves para bancos já existentes (CREATE TABLE não altera). */
function migrate(database) {
  const userColumns = new Set(
    database
      .prepare('PRAGMA table_info(users)')
      .all()
      .map((column) => column.name),
  );
  if (!userColumns.has('role')) {
    database.exec("ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user'");
  }

  if (!userColumns.has('card_type')) {
    database.exec("ALTER TABLE users ADD COLUMN card_type TEXT NOT NULL DEFAULT 'Estudantil'");
  }

  const columns = new Set(
    database
      .prepare('PRAGMA table_info(sessions)')
      .all()
      .map((column) => column.name),
  );

  if (!columns.has('refresh_hash')) {
    database.exec('ALTER TABLE sessions ADD COLUMN refresh_hash TEXT');
  }
  if (!columns.has('refresh_expires_at')) {
    database.exec('ALTER TABLE sessions ADD COLUMN refresh_expires_at TEXT');
  }

  database.exec(
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_sessions_refresh ON sessions (refresh_hash)',
  );
}

function closeDb() {
  if (!db) return;
  db.close();
  db = undefined;
}

module.exports = { getDb, closeDb };
