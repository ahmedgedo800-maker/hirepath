const router = require('express').Router();
const { asyncH } = require('../utils/helpers');
const { requireAuth } = require('../middleware/auth');
const c = require('../controllers/authController');

router.post('/register', asyncH(c.registerSeeker));
router.post('/login', asyncH(c.login));
router.post('/company/login', asyncH(c.companyLogin));
router.post('/forgot-password', asyncH(c.forgotPassword));
router.post('/verify-otp', asyncH(c.verifyOtp));
router.post('/reset-password', asyncH(c.resetPassword));
router.get('/me', requireAuth(), asyncH(c.me));

module.exports = router;
