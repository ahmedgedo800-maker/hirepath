const router = require('express').Router();
const { asyncH } = require('../utils/helpers');
const { requireAuth, optionalAuth } = require('../middleware/auth');
const c = require('../controllers/jobController');

router.get('/', optionalAuth, asyncH(c.listJobs));
router.get('/:id', optionalAuth, asyncH(c.getJob));
router.get('/:id/interview-options', requireAuth('seeker'), asyncH(c.interviewOptions));
router.post('/:id/bookmark', requireAuth('seeker'), asyncH(c.toggleBookmark));
router.post('/:id/apply', requireAuth('seeker'), asyncH(c.applyToJob));

module.exports = router;
