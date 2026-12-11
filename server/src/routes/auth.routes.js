const express = require('express');
const rateLimit = require('express-rate-limit');

const config = require('../config');
const auth = require('../middlewares/auth');
const { validate } = require('../middlewares/validate');
const {
  loginSchema,
  refreshSchema,
  registerSchema,
  setPasswordSchema,
} = require('../schemas/auth.schema');
const authService = require('../services/auth.service');

const router = express.Router();

const authLimiter = rateLimit({
  windowMs: config.rateLimitWindowMs,
  max: config.rateLimitMax,
  standardHeaders: true,
  legacyHeaders: false,
  message: { message: 'Muitas tentativas. Tente novamente em alguns minutos.' },
  skip: () => config.isTest,
});

router.post('/login', authLimiter, validate(loginSchema), (req, res) => {
  const session = authService.login(req.body.email, req.body.password);

  if (!session) {
    return res.status(401).json({ message: 'E-mail ou senha inválidos' });
  }

  return res.json(session);
});

router.post('/register', authLimiter, validate(registerSchema), (req, res) => {
  const session = authService.register(req.body);

  if (session.conflict) {
    return res.status(409).json({ message: 'E-mail já cadastrado' });
  }

  return res.status(201).json(session);
});

router.post('/refresh', authLimiter, validate(refreshSchema), (req, res) => {
  const session = authService.refresh(req.body.refreshToken);

  if (!session) {
    return res.status(401).json({ message: 'Sessão expirada' });
  }

  return res.json(session);
});

router.post('/logout', auth, (req, res) => {
  authService.logout(req.sessionId);
  res.json({ ok: true });
});

router.post('/set-password', auth, validate(setPasswordSchema), (req, res) => {
  authService.setPassword(req.user.id, req.body.password);
  res.json({ ok: true });
});

module.exports = router;
