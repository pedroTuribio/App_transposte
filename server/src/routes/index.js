const express = require('express');

const authRoutes = require('./auth.routes');
const cardRoutes = require('./card.routes');
const adminRoutes = require('./admin.routes');

const router = express.Router();

router.use('/auth', authRoutes);
router.use('/admin/api', adminRoutes);
router.use(cardRoutes);

module.exports = router;
