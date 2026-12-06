const express = require('express');
const router = express.Router();
const { asyncH } = require('../utils/helpers');
const { requireAuth } = require('../middleware/auth');
const c = require('../controllers/companyController');

// POST /api/companies/register  (عام)
router.post('/register', asyncH(c.registerCompany));

// كل ما بعده للشركات فقط
router.use(requireAuth('company'));
router.get('/dashboard', asyncH(c.dashboard));
router.get('/profile', asyncH(c.getProfile));
router.put('/profile', asyncH(c.updateProfile));
router.get('/review-status', asyncH(c.reviewStatus));

router.get('/jobs', asyncH(c.listJobs));
router.post('/jobs', asyncH(c.createJob));
router.get('/jobs/:id', asyncH(c.getJob));
router.put('/jobs/:id', asyncH(c.updateJob));
router.patch('/jobs/:id/status', asyncH(c.setJobStatus));
router.delete('/jobs/:id', asyncH(c.deleteJob));

router.get('/candidates', asyncH(c.candidates));
router.patch('/applications/:id/status', asyncH(c.setApplicationStatus));

router.get('/interviews', asyncH(c.listInterviews));
router.post('/interviews', asyncH(c.createInterview));
router.patch('/interviews/:id/status', asyncH(c.setInterviewStatus));
router.patch('/interviews/:id/link', asyncH(c.setInterviewLink));

module.exports = router;
