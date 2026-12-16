const { getDb } = require('../db/database');
const balances = require('../repositories/balance.repository');
const transactions = require('../repositories/transaction.repository');
const users = require('../repositories/user.repository');

function summary(userId) {
  const user = users.findById(userId);
  const list = transactions.listByUser(userId);
  const trips = list.filter((transaction) => transaction.type === 'trip');
  const recharges = list.filter((transaction) => transaction.type === 'recharge');
  const lastRecharge = recharges.length > 0 ? recharges[recharges.length - 1] : null;

  return {
    balance: { amount: balances.getAmount(userId), currency: 'BRL' },
    card_status: 'Ativo',
    card_type: user ? user.cardType || 'Estudantil' : 'Estudantil',
    holder_name: user ? user.name : '',
    card_number: user ? user.cardNumber : '',
    tripsCount: trips.length,
    totalSpent: Math.abs(trips.reduce((sum, transaction) => sum + transaction.amount, 0)),
    lastRecharge,
  };
}

function listTransactions(userId) {
  return [...transactions.listByUser(userId)].reverse();
}

function recharge(userId, amount, method) {
  const roundedAmount = Math.round(Number(amount) * 100) / 100;
  const methodLabel = String(method || 'Pix').trim() || 'Pix';

  const db = getDb();
  const run = db.transaction(() => {
    const newBalance = Math.round((balances.getAmount(userId) + roundedAmount) * 100) / 100;
    balances.setAmount(userId, newBalance);

    const transaction = transactions.create({
      userId,
      type: 'recharge',
      description: `Recarga ${methodLabel}`,
      amount: roundedAmount,
      date: new Date().toISOString(),
    });

    return {
      balance: { amount: newBalance, currency: 'BRL' },
      transaction,
    };
  });

  return run();
}

module.exports = { summary, listTransactions, recharge };
