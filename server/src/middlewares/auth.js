const jwt = require('jsonwebtoken');

const config = require('../config');
const sessions = require('../repositories/session.repository');
const users = require('../repositories/user.repository');

function unauthorized(res) {
  return res.status(401).json({ message: 'Não autorizado' });
}

module.exports = function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;

  if (!token) return unauthorized(res);

  try {
    const payload = jwt.verify(token, config.jwtSecret);

    // Tokens novos usam `sid`; tokens antigos usavam o próprio `jti`.
    const sessionId = payload.sid || payload.jti;
    if (!sessionId || !sessions.isActive(sessionId)) {
      return unauthorized(res);
    }

    const user = users.findById(Number(payload.sub));
    if (!user) return unauthorized(res);

    req.user = user;
    req.token = token;
    req.jti = payload.jti;
    req.sessionId = sessionId;
    return next();
  } catch {
    return unauthorized(res);
  }
};
