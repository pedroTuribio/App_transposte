const express = require('express');

const auth = require('../middlewares/auth');
const { validate } = require('../middlewares/validate');
const { rechargeSchema } = require('../schemas/card.schema');
const cardService = require('../services/card.service');
const users = require('../repositories/user.repository');

const router = express.Router();

router.get('/me', auth, (req, res) => {
  res.json(users.toPublic(req.user));
});

router.get('/summary', auth, (req, res) => {
  res.json(cardService.summary(req.user.id));
});

router.get('/transactions', auth, (req, res) => {
  res.json(cardService.listTransactions(req.user.id));
});

router.post('/recharge', auth, validate(rechargeSchema), (req, res) => {
  const result = cardService.recharge(req.user.id, req.body.amount, req.body.method);
  res.status(201).json(result);
});

module.exports = router;
