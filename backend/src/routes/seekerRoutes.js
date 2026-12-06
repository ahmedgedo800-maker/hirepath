const router = require('express').Router();
const { asyncH } = require('../utils/helpers');
const { requireAuth } = require('../middleware/auth');
const c = require('../controllers/seekerController');

router.use(requireAuth('seeker'));
router.get('/applications', asyncH(c.applications));
router.get('/matches', asyncH(c.matches));
router.get('/profile', asyncH(c.getProfile));
router.put('/profile', asyncH(c.updateProfile));
router.get('/interviews', asyncH(c.myInterviews));
router.post('/interviews', asyncH(c.bookInterview));

module.exports = router;
