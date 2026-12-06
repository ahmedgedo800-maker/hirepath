const db = require('../config/db');
const { notify } = require('../utils/notify');
const {
  HttpError, parseList, toList, matchScore, matchLabel, timeAgoAr, initialsOf,
  salaryText, intParam, pageMeta, toId,
} = require('../utils/helpers');

async function seekerSkills(userId) {
  const [r] = await db.execute('SELECT skills FROM seeker_profiles WHERE user_id = ?', [userId]);
  return r.length ? parseList(r[0].skills) : [];
}

function shapeJob(row, mySkills, saved, appliedIds) {
  const skills = parseList(row.skills);
  const mine = new Set(mySkills.map((s) => s.toLowerCase()));
  const match = matchScore(mySkills, skills);
  return {
    id: row.id,
    title: row.title,
    company: row.company_name,
    initials: initialsOf(row.company_name),
    location: row.location || '',
    workType: row.work_type || '',
    experienceLevel: row.experience_level || '',
    minSalary: row.min_salary,
    maxSalary: row.max_salary,
    salary: salaryText(row.min_salary, row.max_salary),
    skills,
    verifiedSkills: skills.filter((s) => mine.has(s.toLowerCase())),
    benefits: parseList(row.benefits),
    description: row.description || '',
    status: row.status,
    companyInfo: {
      about: row.company_about || '',
      address: row.company_address || '',
      industry: row.company_industry || '',
      website: row.company_website || '',
      phone: row.company_phone || '',
      email: row.company_email || '',
    },
    postedAgo: timeAgoAr(row.created_at),
    createdAt: row.created_at,
    match,
    matchLabel: matchLabel(match),
    saved: saved.has(row.id),
    applied: appliedIds.has(row.id),
  };
}

async function userSets(user) {
  if (!user || user.role !== 'seeker') return { mine: [], saved: new Set(), applied: new Set() };
  const mine = await seekerSkills(user.id);
  const [b] = await db.execute('SELECT job_id FROM bookmarks WHERE user_id = ?', [user.id]);
  const [a] = await db.execute('SELECT job_id FROM applications WHERE seeker_id = ?', [user.id]);
  return { mine, saved: new Set(b.map((x) => x.job_id)), applied: new Set(a.map((x) => x.job_id)) };
}

const BASE = `SELECT j.*, c.company_name, c.about AS company_about, c.address AS company_address,
                     c.industry AS company_industry, c.website AS company_website,
                     u.phone AS company_phone, u.email AS company_email
              FROM jobs j
              JOIN company_profiles c ON c.user_id = j.company_id
              JOIN users u ON u.id = j.company_id`;

// GET /api/jobs?search=&filter=all|saved|remote|internship&page=&limit=
async function listJobs(req, res) {
  const page = intParam(req.query.page, 1, 1, 100000);
  const limit = intParam(req.query.limit, 20, 1, 50);
  const search = String(req.query.search || '').trim();
  const filter = String(req.query.filter || 'all');

  const where = [`j.status = 'active'`];
  const params = [];
  if (search) {
    where.push('(j.title LIKE ? OR c.company_name LIKE ? OR j.skills LIKE ? OR j.location LIKE ?)');
    const q = `%${search}%`;
    params.push(q, q, q, q);
  }
  if (filter === 'remote') where.push(`(j.work_type LIKE '%عن بُعد%' OR j.work_type LIKE '%remote%')`);
  if (filter === 'internship') where.push(`(j.work_type LIKE '%تدريب%' OR j.experience_level LIKE '%intern%')`);
  if (filter === 'saved') {
    if (!req.user) throw new HttpError(401, 'سجّل الدخول لعرض الوظائف المحفوظة');
    where.push('j.id IN (SELECT job_id FROM bookmarks WHERE user_id = ?)');
    params.push(req.user.id);
  }
  const W = ' WHERE ' + where.join(' AND ');

  const [[{ total }]] = await db.execute(
    `SELECT COUNT(*) AS total FROM jobs j JOIN company_profiles c ON c.user_id = j.company_id${W}`, params);
  const [rows] = await db.execute(
    `${BASE}${W} ORDER BY j.id DESC LIMIT ${limit} OFFSET ${(page - 1) * limit}`, params);

  const { mine, saved, applied } = await userSets(req.user);
  res.json({
    success: true,
    data: rows.map((r) => shapeJob(r, mine, saved, applied)),
    meta: pageMeta(page, limit, Number(total)),
  });
}

async function getJob(req, res) {
  const [rows] = await db.execute(`${BASE} WHERE j.id = ?`, [toId(req.params.id)]);
  if (!rows.length) throw new HttpError(404, 'الوظيفة غير موجودة');
  const { mine, saved, applied } = await userSets(req.user);
  const [[{ n }]] = await db.execute('SELECT COUNT(*) AS n FROM applications WHERE job_id = ?', [rows[0].id]);
  res.json({ success: true, data: { ...shapeJob(rows[0], mine, saved, applied), applicantsCount: Number(n) } });
}

async function toggleBookmark(req, res) {
  const jobId = toId(req.params.id);
  const [j] = await db.execute('SELECT id FROM jobs WHERE id = ?', [jobId]);
  if (!j.length) throw new HttpError(404, 'الوظيفة غير موجودة');
  const [ex] = await db.execute('SELECT 1 FROM bookmarks WHERE user_id = ? AND job_id = ?', [req.user.id, jobId]);
  if (ex.length) {
    await db.execute('DELETE FROM bookmarks WHERE user_id = ? AND job_id = ?', [req.user.id, jobId]);
    return res.json({ success: true, saved: false, message: 'تمت إزالة الوظيفة من المحفوظات' });
  }
  await db.execute('INSERT INTO bookmarks (user_id, job_id) VALUES (?, ?)', [req.user.id, jobId]);
  res.json({ success: true, saved: true, message: 'تم حفظ الوظيفة' });
}

async function applyToJob(req, res) {
  const jobId = toId(req.params.id);
  const [j] = await db.execute(`SELECT id, title, company_id, skills, status FROM jobs WHERE id = ?`, [jobId]);
  if (!j.length) throw new HttpError(404, 'الوظيفة غير موجودة');
  if (j[0].status !== 'active') throw new HttpError(400, 'هذه الوظيفة مغلقة ولا تقبل تقديمات');

  const [dup] = await db.execute('SELECT id FROM applications WHERE job_id = ? AND seeker_id = ?', [jobId, req.user.id]);
  if (dup.length) throw new HttpError(409, 'سبق أن قدّمت على هذه الوظيفة');

  const { coverLetter, githubUrl, experience, cvFileName } = req.body || {};
  const mine = await seekerSkills(req.user.id);
  const score = matchScore(mine, parseList(j[0].skills));
  const [prof] = await db.execute('SELECT cv_file_name FROM seeker_profiles WHERE user_id = ?', [req.user.id]);

  const [r] = await db.execute(
    `INSERT INTO applications (job_id, seeker_id, cover_letter, github_url, experience, cv_file_name, match_score)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [jobId, req.user.id, coverLetter ? String(coverLetter).slice(0, 5000) : null,
     githubUrl ? String(githubUrl).slice(0, 255) : null, experience ? String(experience).slice(0, 60) : null,
     cvFileName || (prof[0] && prof[0].cv_file_name) || null, score]
  );
  await notify(j[0].company_id, 'application', 'طلب تقديم جديد',
    `${req.user.full_name} تقدّم على وظيفة ${j[0].title} (توافق ${score}%)`, r.insertId);
  res.status(201).json({ success: true, message: 'تم إرسال طلبك بنجاح', data: { id: r.insertId, match: score } });
}

// فتحات المقابلة + أسئلة مقترحة من مهارات الوظيفة
async function interviewOptions(req, res) {
  const [j] = await db.execute('SELECT id, title, skills FROM jobs WHERE id = ?', [toId(req.params.id)]);
  if (!j.length) throw new HttpError(404, 'الوظيفة غير موجودة');
  const days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
  const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
  const dates = [];
  const d = new Date();
  while (dates.length < 3) {
    d.setDate(d.getDate() + 1);
    if (d.getDay() === 5 || d.getDay() === 6) continue; // جمعة/سبت إجازة
    dates.push({
      iso: d.toISOString().slice(0, 10),
      day: days[d.getDay()],
      date: `${d.getDate()} ${months[d.getMonth()]}`,
    });
  }
  const skills = parseList(j[0].skills);
  const questions = (skills.length ? skills : [j[0].title]).slice(0, 4).map((s) => `حدّثنا عن خبرتك العملية في ${s}`);
  res.json({
    success: true,
    data: { dates, slots: ['01:00 م - 01:45 م', '03:00 م - 03:45 م', '05:30 م - 06:15 م'], questions },
  });
}

module.exports = {
  listJobs, getJob, toggleBookmark, applyToJob, interviewOptions,
  shapeJob, userSets, seekerSkills, BASE, toList,
};
