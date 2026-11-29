const express = require('express');
const cors = require('cors');
const crypto = require('crypto');

const app = express();
const PORT = process.env.PORT || 8080;

app.use(cors());
app.use(express.json());

// Log simples de cada requisição
app.use((req, _res, next) => {
  console.log(`${new Date().toLocaleTimeString()}  ${req.method} ${req.url}`);
  next();
});

// ---------- "Banco de dados" em memória ----------
const hash = (senha) => crypto.createHash('sha256').update(senha).digest('hex');

let nextId = 4;
let nextTransactionId = 100;
const users = [
  {
    id: 1,
    name: 'Pedro',
    email: 'pedro@gmail.com',
    cpf: '39053344705',
    registration: '202600101',
    cardNumber: '2026 0010 1001 4821',
    passwordHash: hash('123456'),
  },
  {
    id: 2,
    name: 'Brunna',
    email: 'brunna@gmail.com',
    cpf: '48291573050',
    registration: '202600102',
    cardNumber: '2026 0010 2002 7394',
    passwordHash: hash('123456'),
  },
  {
    id: 3,
    name: 'Ana Souza',
    email: 'ana@carteira.dev',
    cpf: '12345678909',
    registration: '202600103',
    cardNumber: '2026 0010 3003 5510',
    passwordHash: hash('123456'),
  },
];
const sessions = new Map(); // token -> userId

// Dados de exemplo (cartão de transporte estudantil)
const balances = new Map([
  [1, 65.0],
  [2, 54.5],
  [3, 42.5],
]);
const transactionsByUser = new Map([
  [1, [
    { id: 12, type: 'recharge', description: 'Recarga Outubro', amount: 40.0, date: '2026-10-10T11:00:00Z' },
    { id: 13, type: 'trip', description: 'Passagem - Linha 204', amount: -5.0, date: '2026-10-18T07:45:00Z' },
    { id: 1, type: 'recharge', description: 'Recarga Pix', amount: 80.0, date: '2026-11-02T10:15:00Z' },
    { id: 2, type: 'trip', description: 'Passagem - Linha 101', amount: -5.0, date: '2026-11-05T07:20:00Z' },
    { id: 3, type: 'trip', description: 'Passagem - Linha 204', amount: -5.0, date: '2026-11-12T18:10:00Z' },
    { id: 4, type: 'trip', description: 'Passagem - Linha 101', amount: -5.0, date: '2026-11-20T07:25:00Z' },
  ]],
  [2, [
    { id: 14, type: 'recharge', description: 'Recarga Outubro', amount: 30.0, date: '2026-10-12T09:15:00Z' },
    { id: 15, type: 'trip', description: 'Passagem - Linha 302', amount: -2.75, date: '2026-10-22T14:20:00Z' },
    { id: 5, type: 'recharge', description: 'Recarga Terminal', amount: 60.0, date: '2026-11-03T08:40:00Z' },
    { id: 6, type: 'trip', description: 'Passagem - Linha 302', amount: -2.75, date: '2026-11-08T13:05:00Z' },
    { id: 7, type: 'trip', description: 'Passagem - Linha 302', amount: -2.75, date: '2026-11-18T17:50:00Z' },
  ]],
  [3, [
    { id: 8, type: 'recharge', description: 'Recarga', amount: 50.0, date: '2026-11-01T09:00:00Z' },
    { id: 9, type: 'trip', description: 'Passagem - Linha 101', amount: -2.5, date: '2026-11-03T07:15:00Z' },
    { id: 10, type: 'trip', description: 'Passagem - Linha 101', amount: -2.5, date: '2026-11-03T12:40:00Z' },
    { id: 11, type: 'trip', description: 'Passagem - Linha 205', amount: -2.5, date: '2026-11-04T07:10:00Z' },
  ]],
]);

// ---------- Autenticação ----------
function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  const userId = token && sessions.get(token);
  if (!userId) return res.status(401).json({ message: 'Não autorizado' });
  req.user = users.find((u) => u.id === userId);
  req.token = token;
  next();
}

const publicUser = (u) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  cpf: u.cpf || '',
  registration: u.registration || '',
});

function createSession(user) {
  const token = crypto.randomBytes(24).toString('hex');
  sessions.set(token, user.id);
  return token;
}

// ---------- Rotas ----------
app.get('/', (_req, res) => res.json({ status: 'ok', app: 'carteira_server_novo' }));

app.post('/auth/register', (req, res) => {
  const { name, email, password } = req.body || {};
  if (!name || !email || !password) {
    return res.status(400).json({ message: 'Informe nome, e-mail e senha' });
  }
  if (users.some((u) => u.email.toLowerCase() === String(email).toLowerCase())) {
    return res.status(409).json({ message: 'E-mail já cadastrado' });
  }
  const id = nextId++;
  const cpfMatch = String(email).match(/^(\d{11})@transporte\.dev$/i);
  const user = {
    id,
    name,
    email,
    cpf: cpfMatch ? cpfMatch[1] : '',
    registration: `202600${100 + id}`,
    cardNumber: `2026 0010 ${String(id).padStart(4, '0')} 0001`,
    passwordHash: hash(password),
  };
  users.push(user);
  balances.set(user.id, 0);
  transactionsByUser.set(user.id, []);
  const token = createSession(user);
  res.status(201).json({ token, user: publicUser(user) });
});

app.post('/auth/login', (req, res) => {
  const { email, password } = req.body || {};
  const user = users.find(
    (u) => u.email.toLowerCase() === String(email || '').toLowerCase()
  );
  if (!user || user.passwordHash !== hash(String(password || ''))) {
    return res.status(401).json({ message: 'E-mail ou senha inválidos' });
  }
  const token = createSession(user);
  res.json({ token, user: publicUser(user) });
});

app.post('/auth/logout', auth, (req, res) => {
  sessions.delete(req.token);
  res.json({ ok: true });
});

app.post('/auth/set-password', auth, (req, res) => {
  const password = String(req.body?.password || '');
  if (password.length < 6) {
    return res.status(400).json({ message: 'A senha deve ter ao menos 6 caracteres.' });
  }
  req.user.passwordHash = hash(password);
  res.json({ ok: true });
});

app.get('/me', auth, (req, res) => {
  res.json(publicUser(req.user));
});

app.get('/summary', auth, (req, res) => {
  const list = transactionsByUser.get(req.user.id) || [];
  const trips = list.filter((t) => t.type === 'trip');
  const lastRecharge = list.filter((t) => t.type === 'recharge').pop();
  res.json({
    balance: { amount: balances.get(req.user.id) || 0, currency: 'BRL' },
    card_status: 'Ativo',
    card_type: 'Estudantil',
    holder_name: req.user.name,
    card_number: req.user.cardNumber || '2026 0000 0000 0000',
    tripsCount: trips.length,
    totalSpent: Math.abs(trips.reduce((s, t) => s + t.amount, 0)),
    lastRecharge: lastRecharge || null,
  });
});

app.get('/transactions', auth, (req, res) => {
  const list = [...(transactionsByUser.get(req.user.id) || [])].reverse();
  res.json(list);
});

app.post('/recharge', auth, (req, res) => {
  const { amount, method } = req.body || {};
  const parsedAmount = Number(amount);
  if (!Number.isFinite(parsedAmount) || parsedAmount < 1 || parsedAmount > 1000) {
    return res.status(400).json({
      message: 'Informe um valor entre R$ 1,00 e R$ 1.000,00.',
    });
  }
  const roundedAmount = Math.round(parsedAmount * 100) / 100;
  const methodLabel = String(method || 'Pix').trim() || 'Pix';
  const currentBalance = balances.get(req.user.id) || 0;
  const newBalance = Math.round((currentBalance + roundedAmount) * 100) / 100;
  balances.set(req.user.id, newBalance);

  const transaction = {
    id: nextTransactionId++,
    type: 'recharge',
    description: `Recarga ${methodLabel}`,
    amount: roundedAmount,
    date: new Date().toISOString(),
  };
  const list = transactionsByUser.get(req.user.id) || [];
  list.push(transaction);
  transactionsByUser.set(req.user.id, list);

  res.status(201).json({
    balance: { amount: newBalance, currency: 'BRL' },
    transaction,
  });
});

app.listen(PORT, () => {
  console.log(`Servidor rodando em http://localhost:${PORT}`);
  console.log('Contas configuradas (senha padrão: 123456):');
  console.log(' - Pedro:  CPF 390.533.447-05 | pedro@gmail.com');
  console.log(' - Brunna: CPF 482.915.730-50 | brunna@gmail.com');
  console.log(' - Ana:    CPF 123.456.789-09 | ana@carteira.dev');
});
