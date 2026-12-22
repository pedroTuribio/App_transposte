process.env.NODE_ENV = 'test';
process.env.DB_PATH = ':memory:';

const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');

const app = require('../server');

test('GET / responde com status ok', async () => {
  const res = await request(app).get('/');
  assert.equal(res.status, 200);
  assert.equal(res.body.status, 'ok');
});

test('login do Pedro devolve token, refresh token e usuário', async () => {
  const res = await request(app)
    .post('/auth/login')
    .send({ email: 'pedro@gmail.com', password: '123456' });

  assert.equal(res.status, 200);
  assert.equal(typeof res.body.token, 'string');
  assert.equal(typeof res.body.refreshToken, 'string');
  assert.ok(res.body.refreshToken.length >= 20);
  assert.equal(res.body.user.name, 'Pedro');
});

test('login sem credenciais devolve mensagem de validação', async () => {
  const res = await request(app).post('/auth/login').send({});

  assert.equal(res.status, 400);
  assert.equal(res.body.message, 'Informe e-mail e senha.');
});

test('CORS não permite origem arbitrária por padrão', async () => {
  const res = await request(app).get('/').set('Origin', 'https://exemplo.invalido');

  assert.equal(res.headers['access-control-allow-origin'], undefined);
});

test('login inválido devolve 401', async () => {
  const res = await request(app)
    .post('/auth/login')
    .send({ email: 'pedro@gmail.com', password: 'senha-errada' });

  assert.equal(res.status, 401);
  assert.equal(res.body.message, 'E-mail ou senha inválidos');
});

test('rota protegida sem token devolve 401', async () => {
  const res = await request(app).get('/summary');
  assert.equal(res.status, 401);
  assert.equal(res.body.message, 'Não autorizado');
});

async function loginToken(email = 'pedro@gmail.com') {
  const res = await request(app).post('/auth/login').send({ email, password: '123456' });
  return res.body.token;
}

test('fluxo autenticado: summary, recarga e transações', async () => {
  const token = await loginToken();
  const auth = { Authorization: `Bearer ${token}` };

  const summary = await request(app).get('/summary').set(auth);
  assert.equal(summary.status, 200);
  const before = summary.body.balance.amount;

  const recharge = await request(app)
    .post('/recharge')
    .set(auth)
    .send({ amount: 25, method: 'Pix' });
  assert.equal(recharge.status, 201);
  assert.equal(recharge.body.balance.amount, Math.round((before + 25) * 100) / 100);

  const list = await request(app).get('/transactions').set(auth);
  assert.equal(list.status, 200);
  assert.equal(list.body[0].description, 'Recarga Pix');
  assert.equal(list.body[0].amount, 25);
});

test('recarga com valor inválido devolve 400', async () => {
  const token = await loginToken();
  const res = await request(app)
    .post('/recharge')
    .set('Authorization', `Bearer ${token}`)
    .send({ amount: 0 });

  assert.equal(res.status, 400);
  assert.equal(res.body.message, 'Informe um valor entre R$ 1,00 e R$ 1.000,00.');
});

test('logout revoga o token', async () => {
  const token = await loginToken();
  const auth = { Authorization: `Bearer ${token}` };

  const logout = await request(app).post('/auth/logout').set(auth);
  assert.equal(logout.status, 200);

  const summary = await request(app).get('/summary').set(auth);
  assert.equal(summary.status, 401);
});

test('refresh rotaciona tokens e invalida o refresh anterior', async () => {
  const login = await request(app)
    .post('/auth/login')
    .send({ email: 'pedro@gmail.com', password: '123456' });
  assert.equal(login.status, 200);

  const firstRefresh = login.body.refreshToken;
  const refreshed = await request(app).post('/auth/refresh').send({ refreshToken: firstRefresh });

  assert.equal(refreshed.status, 200);
  assert.equal(typeof refreshed.body.token, 'string');
  assert.equal(typeof refreshed.body.refreshToken, 'string');
  assert.notEqual(refreshed.body.refreshToken, firstRefresh);

  const summary = await request(app)
    .get('/summary')
    .set('Authorization', `Bearer ${refreshed.body.token}`);
  assert.equal(summary.status, 200);

  const reused = await request(app).post('/auth/refresh').send({ refreshToken: firstRefresh });
  assert.equal(reused.status, 401);

  const rotated = await request(app)
    .post('/auth/refresh')
    .send({ refreshToken: refreshed.body.refreshToken });
  assert.equal(rotated.status, 200);
});

test('refresh inválido devolve 401', async () => {
  const res = await request(app)
    .post('/auth/refresh')
    .send({ refreshToken: 'refresh-token-invalido-com-tamanho-suficiente' });

  assert.equal(res.status, 401);
  assert.equal(res.body.message, 'Sessão expirada');
});

test('logout revoga também o refresh token rotacionado', async () => {
  const login = await request(app)
    .post('/auth/login')
    .send({ email: 'pedro@gmail.com', password: '123456' });
  const refreshed = await request(app)
    .post('/auth/refresh')
    .send({ refreshToken: login.body.refreshToken });
  assert.equal(refreshed.status, 200);

  const auth = { Authorization: `Bearer ${refreshed.body.token}` };
  const logout = await request(app).post('/auth/logout').set(auth);
  assert.equal(logout.status, 200);

  const summary = await request(app).get('/summary').set(auth);
  assert.equal(summary.status, 401);

  const refreshAgain = await request(app)
    .post('/auth/refresh')
    .send({ refreshToken: refreshed.body.refreshToken });
  assert.equal(refreshAgain.status, 401);
});

test('documentação Swagger disponível em /docs/', async () => {
  const res = await request(app).get('/docs/');
  assert.equal(res.status, 200);
  assert.match(res.text, /Swagger UI/);
});

test('login do admin é marcado com isAdmin', async () => {
  const res = await request(app)
    .post('/auth/login')
    .send({ email: 'admin@transporte.dev', password: 'admin123' });

  assert.equal(res.status, 200);
  assert.equal(res.body.user.isAdmin, true);
});

test('rotas admin bloqueiam usuário comum', async () => {
  const token = await loginToken();
  const res = await request(app).get('/admin/api/users').set('Authorization', `Bearer ${token}`);

  assert.equal(res.status, 403);
  assert.equal(res.body.message, 'Acesso restrito ao administrador');
});

test('admin lista usuários, estatísticas e sessões (quem entrou)', async () => {
  const login = await request(app)
    .post('/auth/login')
    .send({ email: 'admin@transporte.dev', password: 'admin123' });
  const auth = { Authorization: `Bearer ${login.body.token}` };

  const me = await request(app).get('/admin/api/me').set(auth);
  assert.equal(me.status, 200);
  assert.equal(me.body.isAdmin, true);

  const users = await request(app).get('/admin/api/users').set(auth);
  assert.equal(users.status, 200);
  assert.ok(users.body.length >= 4);
  const admin = users.body.find((user) => user.isAdmin);
  assert.ok(admin);
  assert.equal(admin.cardType, 'Comum');
  assert.ok(users.body.every((user) => !('password_hash' in user)));

  const stats = await request(app).get('/admin/api/stats').set(auth);
  assert.equal(stats.status, 200);
  assert.ok(stats.body.users >= 4);
  assert.ok(stats.body.sessions >= 1);

  const sessions = await request(app).get('/admin/api/sessions').set(auth);
  assert.equal(sessions.status, 200);
  assert.ok(sessions.body.length >= 1);
  assert.ok(sessions.body.some((session) => session.user.isAdmin));
  assert.ok(sessions.body.every((session) => typeof session.active === 'boolean'));
});
