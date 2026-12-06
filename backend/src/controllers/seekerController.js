const db = require('../config/db');
const { notify } = require('../utils/notify');
const { HttpError, parseList, toList, timeAgoAr, toId } = require('../utils/helpers');
const { shapeJob, userSets, BASE } = require('./jobController');

const STATUS_AR = {
  submitted: 'تم الإرسال', reviewed: 'قيد المراجعة', shortlisted: 'مرشح مبدئياً',
  interview: 'مقابلة', rejected: 'مرفوض', hired: 'تم القبول',
};

async function applications(req, res) {
  const [rows] = await db.execute(
    `SELECT a.*, j.title, c.company_name, j.location, j.work_type
     FROM applications a
     JOIN jobs j ON j.id = a.job_id
     JOIN company_profiles c ON c.user_id = j.company_id
     WHERE a.seeker_id = ? ORDER BY a.id DESC`, [req.user.id]);
  const [ints] = await db.execute(
    `SELECT * FROM interviews WHERE seeker_id = ? AND status <> 'cancelled' ORDER BY id ASC`, [req.user.id]);
  const lastByJob = {};
  for (const i of ints) lastByJob[i.job_id] = i;
  res.json({
    success: true,
    data: rows.map((a) => ({
      interview: lastByJob[a.job_id] ? {
        id: lastByJob[a.job_id].id, date: lastByJob[a.job_id].scheduled_at, slot: lastByJob[a.job_id].slot || '',
        status: lastByJob[a.job_id].status, meetingLink: lastByJob[a.job_id].meeting_link || '',
      } : null,
      id: a.id, jobId: a.job_id, title: a.title, company: a.company_name,
      location: a.location || '', workType: a.work_type || '',
      status: a.status, statusLabel: STATUS_AR[a.status] || a.status,
      match: a.match_score, appliedAgo: timeAgoAr(a.created_at).replace('نُشرت', 'قُدّمت'),
      createdAt: a.created_at,
    })),
    summary: {
      total: rows.length,
      inReview: rows.filter((a) => ['submitted', 'reviewed'].includes(a.status)).length,
      interviews: rows.filter((a) => a.status === 'interview').length,
      accepted: rows.filter((a) => a.status === 'hired').length,
    },
  });
}

// GET /api/seeker/matches?sort=highest|newest
async function matches(req, res) {
  const [rows] = await db.execute(`${BASE} WHERE j.status = 'active' ORDER BY j.id DESC LIMIT 100`);
  const { mine, saved, applied } = await userSets(req.user);
  let data = rows.map((r) => shapeJob(r, mine, saved, applied));
  if (String(req.query.sort || 'highest') === 'highest') data.sort((a, b) => b.match - a.match || b.id - a.id);
  res.json({ success: true, data });
}

async function getProfile(req, res) {
  const [rows] = await db.execute(
    `SELECT u.full_name, u.email, u.phone, p.* FROM users u
     LEFT JOIN seeker_profiles p ON p.user_id = u.id WHERE u.id = ?`, [req.user.id]);
  const p = rows[0];
  const [[apps]] = await db.execute('SELECT COUNT(*) AS n FROM applications WHERE seeker_id = ?', [req.user.id]);
  const [[saved]] = await db.execute('SELECT COUNT(*) AS n FROM bookmarks WHERE user_id = ?', [req.user.id]);
  const skills = parseList(p.skills);
  const filled = [p.full_name, p.phone, p.major, p.graduation_year, p.headline, p.summary, p.cv_file_name]
    .filter(Boolean).length + (skills.length ? 1 : 0);
  res.json({
    success: true,
    data: {
      fullName: p.full_name, email: p.email, phone: p.phone || '', isStudent: !!p.is_student,
      major: p.major || '', graduationYear: p.graduation_year || '', headline: p.headline || '',
      summary: p.summary || '', skills, githubUrl: p.github_url || '', cvFileName: p.cv_file_name || null,
      completion: Math.round((filled / 8) * 100),
      stats: { applications: Number(apps.n), saved: Number(saved.n) },
    },
  });
}

async function updateProfile(req, res) {
  const b = req.body || {};
  if (b.fullName !== undefined && String(b.fullName).trim().length < 2) throw new HttpError(400, 'الاسم قصير جداً');

  if (b.fullName !== undefined || b.phone !== undefined) {
    await db.execute('UPDATE users SET full_name = COALESCE(?, full_name), phone = COALESCE(?, phone) WHERE id = ?',
      [b.fullName !== undefined ? String(b.fullName).trim() : null,
       b.phone !== undefined ? String(b.phone).trim() : null, req.user.id]);
  }
  const map = {
    major: 'major', graduationYear: 'graduation_year', headline: 'headline',
    summary: 'summary', githubUrl: 'github_url', cvFileName: 'cv_file_name',
  };
  for (const [k, col] of Object.entries(map)) {
    if (b[k] !== undefined)
      await db.execute(`UPDATE seeker_profiles SET ${col} = ? WHERE user_id = ?`, [b[k] === null ? null : String(b[k]).slice(0, 5000), req.user.id]);
  }
  if (b.skills !== undefined) {
    if (!Array.isArray(b.skills)) throw new HttpError(400, 'المهارات يجب أن تكون قائمة');
    await db.execute('UPDATE seeker_profiles SET skills = ? WHERE user_id = ?', [toList(b.skills), req.user.id]);
  }
  return getProfile(req, res);
}

async function bookInterview(req, res) {
  const { jobId, date, slot } = req.body || {};
  if (!jobId || !date || !slot) throw new HttpError(400, 'اختر الوظيفة والتاريخ والموعد');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(date))) throw new HttpError(400, 'صيغة التاريخ غير صحيحة');

  const [apps] = await db.execute(
    `SELECT a.id, j.title, j.company_id FROM applications a JOIN jobs j ON j.id = a.job_id
     WHERE a.job_id = ? AND a.seeker_id = ?`, [toId(jobId), req.user.id]);
  if (!apps.length) throw new HttpError(400, 'قدّم على الوظيفة أولاً قبل حجز مقابلة');

  const [dup] = await db.execute(
    `SELECT id FROM interviews WHERE job_id = ? AND seeker_id = ? AND status <> 'cancelled'`, [toId(jobId), req.user.id]);
  if (dup.length) throw new HttpError(409, 'لديك مقابلة محجوزة بالفعل لهذه الوظيفة');

  const [clash] = await db.execute(
    `SELECT id FROM interviews WHERE company_id = ? AND scheduled_at = ? AND slot = ? AND status <> 'cancelled'`,
    [apps[0].company_id, String(date), String(slot)]);
  if (clash.length) throw new HttpError(409, 'هذا الموعد محجوز، اختر موعداً آخر');

  const [r] = await db.execute(
    `INSERT INTO interviews (job_id, company_id, seeker_id, candidate_name, title, interview_type, scheduled_at, slot, status)
     VALUES (?, ?, ?, ?, ?, 'مقابلة تقنية', ?, ?, 'pending')`,
    [toId(jobId), apps[0].company_id, req.user.id, req.user.full_name, `مقابلة ${apps[0].title}`, String(date), String(slot)]);
  await db.execute(`UPDATE applications SET status = 'interview' WHERE id = ?`, [apps[0].id]);
  await notify(apps[0].company_id, 'interview', 'حجز مقابلة جديد',
    `${req.user.full_name} حجز مقابلة لوظيفة ${apps[0].title} يوم ${String(date)} (${String(slot)})`, r.insertId);
  res.status(201).json({ success: true, message: 'تم حجز المقابلة', data: { id: r.insertId } });
}

async function myInterviews(req, res) {
  const [rows] = await db.execute(
    `SELECT i.*, c.company_name FROM interviews i
     JOIN company_profiles c ON c.user_id = i.company_id
     WHERE i.seeker_id = ? ORDER BY i.scheduled_at DESC`, [req.user.id]);
  res.json({ success: true, data: rows.map((i) => ({
    id: i.id, title: i.title, company: i.company_name, date: i.scheduled_at, slot: i.slot, status: i.status,
    meetingLink: i.meeting_link || '',
  })) });
}

module.exports = { applications, matches, getProfile, updateProfile, bookInterview, myInterviews };
