const router = require('express').Router();
const { asyncH } = require('../utils/helpers');
const { requireAuth } = require('../middleware/auth');
const c = require('../controllers/notificationController');

router.use(requireAuth()); // باحث أو شركة
router.get('/', asyncH(c.list));
router.get('/unread-count', asyncH(c.count));
router.post('/read-all', asyncH(c.markAllRead));
router.patch('/:id/read', asyncH(c.markRead));
router.delete('/:id', asyncH(c.remove));

module.exports = router;
