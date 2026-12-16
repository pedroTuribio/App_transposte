const express = require('express');

const auth = require('../middlewares/auth');
const requireAdmin = require('../middlewares/admin');
const admin = require('../repositories/admin.repository');

const router = express.Router();

router.use(auth, requireAdmin);

router.get('/me', (req, res) => {
  res.json({
    id: req.user.id,
    name: req.user.name,
    email: req.user.email,
    isAdmin: req.user.role === 'admin',
  });
});

router.get('/stats', (_req, res) => {
  res.json(admin.stats());
});

router.get('/users', (_req, res) => {
  const users = admin.listUsers().map((user) => ({
    id: user.id,
    name: user.name,
    email: user.email,
    cpf: user.cpf,
    registration: user.registration,
    cardType: user.card_type || 'Estudantil',
    balance: user.balance,
    isAdmin: user.role === 'admin',
    createdAt: user.created_at,
  }));
  res.json(users);
});

router.get('/sessions', (req, res) => {
  const limit = Math.min(Number(req.query.limit) || 200, 500);
  const sessions = admin.listSessions(limit).map((session) => ({
    jti: session.jti,
    user: {
      id: session.user_id,
      name: session.name,
      email: session.email,
      cpf: session.cpf,
      isAdmin: session.role === 'admin',
    },
    createdAt: session.created_at,
    refreshExpiresAt: session.refresh_expires_at,
    revoked: session.revoked === 1,
    active:
      session.revoked === 0 &&
      (!session.refresh_expires_at || Date.parse(session.refresh_expires_at) > Date.now()),
  }));

  res.json(sessions);
});

router.post('/sessions/:jti/revoke', (req, res) => {
  if (!admin.revokeSession(req.params.jti)) {
    return res.status(404).json({ message: 'Sessão não encontrada' });
  }
  return res.json({ ok: true });
});

module.exports = router;
