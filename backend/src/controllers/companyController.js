const db = require('../config/db');
const bcrypt = require('bcryptjs');
const { signToken } = require('../middleware/auth');
const { notify } = require('../utils/notify');
const { HttpError, parseList, toList, timeAgoAr, emailOk, toId } = require('../utils/helpers');

// ---------- تسجيل شركة (كما كان في مشروعك + token) ----------
const registerCompany = async (req, res) => {
  const { companyName, commercialRegisterNumber, email, industry, address, techCenter, phone, password } = req.body || {};

  if (!companyName || !email || !industry || !address || !phone || !password)
    throw new HttpError(400, 'يرجى إدخال جميع البيانات المطلوبة');
  if (!emailOk(email)) throw new HttpError(400, 'البريد الإلكتروني غير صحيح');
  if (String(password).length < 6) throw new HttpError(400, 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');

  const mail = String(email).trim().toLowerCase();
  const [exists] = await db.execute('SELECT id FROM users WHERE email = ?', [mail]);
  if (exists.length) throw new HttpError(409, 'البريد الإلكتروني مسجل بالفعل');

  const passwordHash = await bcrypt.hash(String(password), 12);
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    const [u] = await connection.execute(
      `INSERT INTO users (full_name, email, password_hash, phone, role) VALUES (?, ?, ?, ?, 'company')`,
      [String(companyName).trim(), mail, passwordHash, String(phone).trim()]);
    await connection.execute(
      `INSERT INTO company_profiles (user_id, company_name, industry, address, commercial_register_number, tech_center)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [u.insertId, String(companyName).trim(), industry, String(address).trim(),
       commercialRegisterNumber ? String(commercialRegisterNumber).trim() : null,
       techCenter ? String(techCenter).trim() : null]);
    await connection.commit();
    await notify(u.insertId, 'general', 'مرحباً بك في HirePath 👋', 'تم إنشاء حساب شركتك وهو الآن قيد المراجعة. يمكنك البدء بنشر وظائفك.');
    res.status(201).json({
      success: true,
      message: 'تم إنشاء حساب الشركة بنجاح',
      token: signToken({ id: u.insertId, role: 'company' }),
      user: { id: u.insertId, companyName: String(companyName).trim(), email: mail, role: 'company' },
    });
  } catch (e) {
    await connection.rollback();
    throw e;
  } finally {
    connection.release();
  }
};

// ---------- الملف الشخصي ----------
async function getProfile(req, res) {
  const [rows] = await db.execute(
    `SELECT u.email, u.phone, c.* FROM users u JOIN company_profiles c ON c.user_id = u.id WHERE u.id = ?`, [req.user.id]);
  const c = rows[0];
  const [[j]] = await db.execute(`SELECT COUNT(*) AS n FROM jobs WHERE company_id = ? AND status = 'active'`, [req.user.id]);
  const [[a]] = await db.execute(
    `SELECT COUNT(*) AS n FROM applications x JOIN jobs j ON j.id = x.job_id WHERE j.company_id = ?`, [req.user.id]);
  res.json({ success: true, data: {
    companyName: c.company_name, email: c.email, phone: c.phone || '', industry: c.industry || '',
    address: c.address || '', commercialRegisterNumber: c.commercial_register_number || '',
    techCenter: c.tech_center || '', about: c.about || '', website: c.website || '',
    verificationStatus: c.verification_status,
    stats: { activeJobs: Number(j.n), applicants: Number(a.n) },
  } });
}

async function updateProfile(req, res) {
  const b = req.body || {};
  const map = { companyName: 'company_name', industry: 'industry', address: 'address', techCenter: 'tech_center', about: 'about', website: 'website' };
  for (const [k, col] of Object.entries(map)) {
    if (b[k] === undefined) continue;
    if (k === 'companyName' && String(b[k]).trim().length < 2) throw new HttpError(400, 'اسم الشركة قصير جداً');
    await db.execute(`UPDATE company_profiles SET ${col} = ? WHERE user_id = ?`, [String(b[k]).trim().slice(0, 5000), req.user.id]);
  }
  if (b.companyName !== undefined)
    await db.execute('UPDATE users SET full_name = ? WHERE id = ?', [String(b.companyName).trim(), req.user.id]);
  if (b.phone !== undefined)
    await db.execute('UPDATE users SET phone = ? WHERE id = ?', [String(b.phone).trim(), req.user.id]);
  return getProfile(req, res);
}

async function reviewStatus(req, res) {
  const [rows] = await db.execute('SELECT verification_status, commercial_register_number FROM company_profiles WHERE user_id = ?', [req.user.id]);
  res.json({ success: true, data: {
    status: rows[0].verification_status,
    hasCommercialRegister: !!rows[0].commercial_register_number,
  } });
}

// ---------- الوظائف ----------
const shapeCompanyJob = (j) => ({
  id: j.id, title: j.title, location: j.location || '', type: j.work_type || '',
  experienceLevel: j.experience_level || '', minSalary: j.min_salary, maxSalary: j.max_salary,
  description: j.description || '', skills: parseList(j.skills), benefits: parseList(j.benefits),
  status: j.status, applicants: Number(j.applicants || 0), matches: Number(j.matches || 0),
  published: j.status === 'closed' ? 'مغلقة' : timeAgoAr(j.created_at), createdAt: j.created_at,
});

const JOB_SELECT = `SELECT j.*,
  (SELECT COUNT(*) FROM applications a WHERE a.job_id = j.id) AS applicants,
  (SELECT COUNT(*) FROM applications a WHERE a.job_id = j.id AND a.match_score >= 90) AS matches
  FROM jobs j`;

async function listJobs(req, res) {
  const status = String(req.query.status || 'all');
  const search = String(req.query.search || '').trim();
  const where = ['j.company_id = ?'];
  const params = [req.user.id];
  if (['active', 'closed', 'draft'].includes(status)) { where.push('j.status = ?'); params.push(status); }
  if (search) { where.push('(j.title LIKE ? OR j.skills LIKE ?)'); params.push(`%${search}%`, `%${search}%`); }
  const [rows] = await db.execute(`${JOB_SELECT} WHERE ${where.join(' AND ')} ORDER BY j.id DESC`, params);
  res.json({ success: true, data: rows.map(shapeCompanyJob) });
}

function validateJob(b, partial) {
  const errors = [];
  if (!partial || b.title !== undefined) if (!b.title || String(b.title).trim().length < 3) errors.push({ field: 'title', message: 'عنوان الوظيفة مطلوب (3 أحرف على الأقل)' });
  if (b.skills !== undefined && !Array.isArray(b.skills)) errors.push({ field: 'skills', message: 'المهارات يجب أن تكون قائمة' });
  const min = b.minSalary == null || b.minSalary === '' ? null : Number(b.minSalary);
  const max = b.maxSalary == null || b.maxSalary === '' ? null : Number(b.maxSalary);
  if ((min !== null && (!Number.isFinite(min) || min < 0)) || (max !== null && (!Number.isFinite(max) || max < 0)))
    errors.push({ field: 'salary', message: 'الراتب غير صحيح' });
  else if (min !== null && max !== null && min > max) errors.push({ field: 'salary', message: 'الحد الأدنى أكبر من الأقصى' });
  if (errors.length) throw new HttpError(422, errors[0].message, errors);
  return { min, max };
}

async function createJob(req, res) {
  const b = req.body || {};
  const { min, max } = validateJob(b, false);
  const status = b.status === 'draft' ? 'draft' : 'active';
  const [r] = await db.execute(
    `INSERT INTO jobs (company_id, title, description, location, work_type, experience_level, min_salary, max_salary, skills, benefits, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [req.user.id, String(b.title).trim(), b.description || null, b.location || null, b.workType || null,
     b.experienceLevel || null, min, max, toList(b.skills), toList(b.benefits), status]);
  const [rows] = await db.execute(`${JOB_SELECT} WHERE j.id = ?`, [r.insertId]);
  res.status(201).json({ success: true, message: status === 'draft' ? 'تم حفظ المسودة' : 'تم نشر الوظيفة', data: shapeCompanyJob(rows[0]) });
}

async function ownJob(req) {
  const [rows] = await db.execute(`${JOB_SELECT} WHERE j.id = ? AND j.company_id = ?`, [toId(req.params.id), req.user.id]);
  if (!rows.length) throw new HttpError(404, 'الوظيفة غير موجودة');
  return rows[0];
}

async function getJob(req, res) {
  res.json({ success: true, data: shapeCompanyJob(await ownJob(req)) });
}

async function updateJob(req, res) {
  const cur = await ownJob(req);
  const b = req.body || {};
  const { min, max } = validateJob(b, true);
  await db.execute(
    `UPDATE jobs SET title = ?, description = ?, location = ?, work_type = ?, experience_level = ?,
       min_salary = ?, max_salary = ?, skills = ?, benefits = ? WHERE id = ?`,
    [b.title !== undefined ? String(b.title).trim() : cur.title,
     b.description !== undefined ? b.description : cur.description,
     b.location !== undefined ? b.location : cur.location,
     b.workType !== undefined ? b.workType : cur.work_type,
     b.experienceLevel !== undefined ? b.experienceLevel : cur.experience_level,
     b.minSalary !== undefined ? min : cur.min_salary,
     b.maxSalary !== undefined ? max : cur.max_salary,
     b.skills !== undefined ? toList(b.skills) : cur.skills,
     b.benefits !== undefined ? toList(b.benefits) : cur.benefits, cur.id]);
  req.params.id = cur.id;
  res.json({ success: true, message: 'تم تحديث الوظيفة', data: shapeCompanyJob(await ownJob(req)) });
}

async function setJobStatus(req, res) {
  const cur = await ownJob(req);
  const status = String((req.body || {}).status || '');
  if (!['active', 'closed', 'draft'].includes(status)) throw new HttpError(400, 'حالة غير صالحة');
  await db.execute('UPDATE jobs SET status = ? WHERE id = ?', [status, cur.id]);
  res.json({ success: true, message: status === 'closed' ? 'تم إغلاق الوظيفة' : 'تم تحديث الحالة', data: shapeCompanyJob(await ownJob(req)) });
}

async function deleteJob(req, res) {
  const cur = await ownJob(req);
  await db.execute('DELETE FROM jobs WHERE id = ?', [cur.id]);
  res.json({ success: true, message: 'تم حذف الوظيفة' });
}

// ---------- المرشحون ----------
const APP_STATUSES = ['submitted', 'reviewed', 'shortlisted', 'interview', 'rejected', 'hired'];

async function candidates(req, res) {
  const filter = String(req.query.filter || 'all');
  const params = [req.user.id];
  let extra = '';
  if (req.query.jobId) { extra = ' AND a.job_id = ?'; params.push(toId(req.query.jobId)); }

  const [rows] = await db.execute(
    `SELECT a.id, a.job_id, a.status, a.match_score, a.created_at, j.title AS job_title, j.skills AS job_skills,
            u.id AS user_id, u.full_name, p.major, p.graduation_year, p.skills AS seeker_skills
     FROM applications a
     JOIN jobs j ON j.id = a.job_id
     JOIN users u ON u.id = a.seeker_id
     LEFT JOIN seeker_profiles p ON p.user_id = u.id
     WHERE j.company_id = ?${extra} ORDER BY a.match_score DESC, a.id DESC`, params);

  let data = rows.map((r) => {
    const jobSkills = parseList(r.job_skills);
    const mine = parseList(r.seeker_skills);
    const have = new Set(mine.map((s) => s.toLowerCase()));
    const matched = jobSkills.filter((s) => have.has(s.toLowerCase()));
    const missing = jobSkills.filter((s) => !have.has(s.toLowerCase()));
    const category = [];
    if (r.match_score >= 90) category.push('top');
    if (!missing.length) category.push('ready');
    if (['reviewed', 'shortlisted', 'interview', 'hired'].includes(r.status)) category.push('reviewed');
    return {
      id: r.id, jobId: r.job_id, jobTitle: r.job_title, userId: r.user_id, name: r.full_name,
      degree: [r.major, r.graduation_year ? `دفعة ${r.graduation_year}` : null].filter(Boolean).join(' — ') || 'باحث عن عمل',
      score: r.match_score, status: r.status, category, skills: matched.length ? matched : mine.slice(0, 5),
      skillsCount: jobSkills.length ? `${matched.length} / ${jobSkills.length} مكتملة` : '',
      gap: missing.length ? `فجوة تعلم: ${missing.join('، ')}` : null,
    };
  });
  if (filter !== 'all') data = data.filter((c) => c.category.includes(filter));
  res.json({ success: true, data });
}

async function setApplicationStatus(req, res) {
  const status = String((req.body || {}).status || '');
  if (!APP_STATUSES.includes(status)) throw new HttpError(400, 'حالة غير صالحة');
  const [rows] = await db.execute(
    `SELECT a.id, a.status, a.seeker_id, j.title, p.company_name
     FROM applications a JOIN jobs j ON j.id = a.job_id
     JOIN company_profiles p ON p.user_id = j.company_id
     WHERE a.id = ? AND j.company_id = ?`,
    [toId(req.params.id), req.user.id]);
  if (!rows.length) throw new HttpError(404, 'الطلب غير موجود');
  const cur = rows[0];
  await db.execute('UPDATE applications SET status = ? WHERE id = ?', [status, cur.id]);

  if (status !== cur.status) {
    const msgs = {
      reviewed: ['طلبك قيد المراجعة', `بدأت ${cur.company_name} مراجعة طلبك لوظيفة ${cur.title}`],
      shortlisted: ['تم ترشيحك للمقابلة 🎉', `رشّحتك ${cur.company_name} لوظيفة ${cur.title}. احجز موعد المقابلة الآن من صفحة طلباتي`],
      rejected: ['تحديث على طلبك', `نأسف، لم يتم اختيارك لوظيفة ${cur.title} في ${cur.company_name}`],
      hired: ['مبروك! تم قبولك 🎊', `تم قبولك في وظيفة ${cur.title} لدى ${cur.company_name}`],
    };
    if (msgs[status]) await notify(cur.seeker_id, 'application', msgs[status][0], msgs[status][1], cur.id);
  }
  res.json({ success: true, message: 'تم تحديث حالة المرشح' });
}

// ---------- المقابلات ----------
const cleanLink = (v) => {
  const t = String(v == null ? '' : v).trim();
  if (!t) return null;
  if (t.length > 500 || !/^https?:\/\/\S+$/i.test(t))
    throw new HttpError(400, 'رابط المقابلة غير صحيح (يجب أن يبدأ بـ https://)');
  return t;
};

const shapeInterview = (i) => ({
  meetingLink: i.meeting_link || '',
  id: i.id, title: i.title, candidate: i.candidate_name || '', type: i.interview_type || '',
  date: i.scheduled_at, slot: i.slot || '', committee: i.committee || '', description: i.description || '',
  status: i.status, jobId: i.job_id, score: i.match_score != null ? `${i.match_score}%` : null,
});

async function listInterviews(req, res) {
  const status = String(req.query.status || '');
  const params = [req.user.id];
  let extra = '';
  if (['pending', 'upcoming', 'done', 'cancelled'].includes(status)) { extra = ' AND i.status = ?'; params.push(status); }
  const [rows] = await db.execute(
    `SELECT i.*, (SELECT a.match_score FROM applications a WHERE a.job_id = i.job_id AND a.seeker_id = i.seeker_id) AS match_score
     FROM interviews i WHERE i.company_id = ?${extra} ORDER BY i.scheduled_at ASC, i.id ASC`, params);
  res.json({ success: true, data: rows.map(shapeInterview) });
}

async function createInterview(req, res) {
  const b = req.body || {};
  if (!b.title || !b.date) throw new HttpError(400, 'عنوان المقابلة والتاريخ مطلوبان');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(b.date))) throw new HttpError(400, 'صيغة التاريخ غير صحيحة (YYYY-MM-DD)');
  let jobId = null;
  if (b.jobId) {
    const [j] = await db.execute('SELECT id FROM jobs WHERE id = ? AND company_id = ?', [toId(b.jobId), req.user.id]);
    if (!j.length) throw new HttpError(404, 'الوظيفة غير موجودة');
    jobId = j[0].id;
  }
  const link = cleanLink(b.meetingLink);
  const [r] = await db.execute(
    `INSERT INTO interviews (job_id, company_id, candidate_name, title, interview_type, scheduled_at, slot, committee, description, meeting_link, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'upcoming')`,
    [jobId, req.user.id, b.candidate || null, String(b.title).trim(), b.type || null, String(b.date),
     b.slot || null, b.committee || null, b.description || null, link]);
  const [rows] = await db.execute('SELECT * FROM interviews WHERE id = ?', [r.insertId]);
  res.status(201).json({ success: true, message: 'تمت جدولة المقابلة', data: shapeInterview(rows[0]) });
}

async function setInterviewStatus(req, res) {
  const body = req.body || {};
  const status = String(body.status || '');
  if (!['pending', 'upcoming', 'done', 'cancelled'].includes(status)) throw new HttpError(400, 'حالة غير صالحة');
  const hasLink = Object.prototype.hasOwnProperty.call(body, 'meetingLink');
  const link = hasLink ? cleanLink(body.meetingLink) : undefined;

  const [rows] = await db.execute(
    `SELECT i.id, i.status, i.seeker_id, i.title, i.scheduled_at, i.slot, i.meeting_link, p.company_name
     FROM interviews i JOIN company_profiles p ON p.user_id = i.company_id
     WHERE i.id = ? AND i.company_id = ?`,
    [toId(req.params.id), req.user.id]);
  if (!rows.length) throw new HttpError(404, 'المقابلة غير موجودة');
  const cur = rows[0];
  await db.execute('UPDATE interviews SET status = ? WHERE id = ?', [status, cur.id]);
  if (hasLink) await db.execute('UPDATE interviews SET meeting_link = ? WHERE id = ?', [link, cur.id]);

  if (status !== cur.status && cur.seeker_id) {
    const when = `${cur.scheduled_at}${cur.slot ? ' (' + cur.slot + ')' : ''}`;
    const finalLink = hasLink ? link : cur.meeting_link;
    if (status === 'upcoming')
      await notify(cur.seeker_id, 'interview', 'تم تأكيد موعد مقابلتك ✅',
        `${cur.company_name} أكدت ${cur.title} يوم ${when}${finalLink ? '. رابط المقابلة: ' + finalLink : ''}`, cur.id);
    if (status === 'cancelled')
      await notify(cur.seeker_id, 'interview', 'تم إلغاء المقابلة', `ألغت ${cur.company_name} ${cur.title} المقررة يوم ${when}`, cur.id);
  } else if (hasLink && link && link !== cur.meeting_link && cur.seeker_id) {
    await notify(cur.seeker_id, 'interview', 'تم تحديث رابط مقابلتك 🔗',
      `${cur.company_name} حدّثت رابط ${cur.title}: ${link}`, cur.id);
  }
  res.json({ success: true, message: 'تم تحديث المقابلة' });
}

async function setInterviewLink(req, res) {
  const link = cleanLink((req.body || {}).meetingLink);
  if (!link) throw new HttpError(400, 'اكتب رابط المقابلة');
  const [rows] = await db.execute(
    `SELECT i.id, i.seeker_id, i.title, i.meeting_link, p.company_name
     FROM interviews i JOIN company_profiles p ON p.user_id = i.company_id
     WHERE i.id = ? AND i.company_id = ?`,
    [toId(req.params.id), req.user.id]);
  if (!rows.length) throw new HttpError(404, 'المقابلة غير موجودة');
  const cur = rows[0];
  await db.execute('UPDATE interviews SET meeting_link = ? WHERE id = ?', [link, cur.id]);
  if (cur.seeker_id && link !== cur.meeting_link)
    await notify(cur.seeker_id, 'interview', 'تم تحديث رابط مقابلتك 🔗', `${cur.company_name} حدّثت رابط ${cur.title}: ${link}`, cur.id);
  res.json({ success: true, message: 'تم حفظ رابط المقابلة', data: { meetingLink: link } });
}

// ---------- لوحة التحكم ----------
async function dashboard(req, res) {
  const id = req.user.id;
  const [[jobs]] = await db.execute(`SELECT COUNT(*) AS n FROM jobs WHERE company_id = ? AND status = 'active'`, [id]);
  const [[apps]] = await db.execute(`SELECT COUNT(*) AS n FROM applications a JOIN jobs j ON j.id = a.job_id WHERE j.company_id = ?`, [id]);
  const [[top]] = await db.execute(`SELECT COUNT(*) AS n FROM applications a JOIN jobs j ON j.id = a.job_id WHERE j.company_id = ? AND a.match_score >= 90`, [id]);
  const [[ints]] = await db.execute(`SELECT COUNT(*) AS n FROM interviews WHERE company_id = ? AND status IN ('upcoming','pending')`, [id]);
  const [recentJobs] = await db.execute(`${JOB_SELECT} WHERE j.company_id = ? ORDER BY j.id DESC LIMIT 3`, [id]);
  const [nextInts] = await db.execute(
    `SELECT * FROM interviews WHERE company_id = ? AND status IN ('upcoming','pending') ORDER BY scheduled_at ASC LIMIT 3`, [id]);
  const [topRows] = await db.execute(
    `SELECT a.id, a.match_score, u.full_name, j.title AS job_title, p.major, p.graduation_year, p.skills AS seeker_skills
     FROM applications a JOIN jobs j ON j.id = a.job_id JOIN users u ON u.id = a.seeker_id
     LEFT JOIN seeker_profiles p ON p.user_id = u.id
     WHERE j.company_id = ? ORDER BY a.match_score DESC, a.id DESC LIMIT 2`, [id]);
  const [recentApps] = await db.execute(
    `SELECT a.id, a.status, a.match_score, a.created_at, u.full_name, j.title AS job_title
     FROM applications a JOIN jobs j ON j.id = a.job_id JOIN users u ON u.id = a.seeker_id
     WHERE j.company_id = ? ORDER BY a.id DESC LIMIT 3`, [id]);
  const [byStatus] = await db.execute(
    `SELECT a.status, COUNT(*) AS n FROM applications a JOIN jobs j ON j.id = a.job_id
     WHERE j.company_id = ? GROUP BY a.status`, [id]);
  const [[avg]] = await db.execute(
    `SELECT AVG(a.match_score) AS m FROM applications a JOIN jobs j ON j.id = a.job_id WHERE j.company_id = ?`, [id]);
  const cnt = (...names) => byStatus.filter((r) => names.includes(r.status)).reduce((t, r) => t + Number(r.n), 0);
  const [[prof]] = await db.execute('SELECT company_name FROM company_profiles WHERE user_id = ?', [id]);

  res.json({ success: true, data: {
    companyName: prof ? prof.company_name : '',
    stats: {
      activeJobs: Number(jobs.n), applicants: Number(apps.n), topCandidates: Number(top.n),
      upcomingInterviews: Number(ints.n), avgMatch: avg && avg.m != null ? Math.round(Number(avg.m)) : 0,
    },
    pipeline: {
      review: cnt('submitted', 'reviewed'), shortlisted: cnt('shortlisted'),
      interview: cnt('interview'), hired: cnt('hired'), rejected: cnt('rejected'),
    },
    recentJobs: recentJobs.map(shapeCompanyJob),
    upcomingInterviews: nextInts.map(shapeInterview),
    topCandidates: topRows.map((r) => ({
      id: r.id, name: r.full_name, jobTitle: r.job_title, score: r.match_score,
      education: [r.major, r.graduation_year ? `دفعة ${r.graduation_year}` : null].filter(Boolean).join(' — ') || 'باحث عن عمل',
      skills: parseList(r.seeker_skills).slice(0, 4),
    })),
    recentApplications: recentApps.map((r) => ({
      id: r.id, name: r.full_name, jobTitle: r.job_title, status: r.status, score: r.match_score,
      timeAgo: timeAgoAr(r.created_at).replace('نُشرت', 'قُدّم'),
    })),
  } });
}

module.exports = {
  registerCompany, getProfile, updateProfile, reviewStatus, listJobs, createJob, getJob, updateJob,
  setJobStatus, deleteJob, candidates, setApplicationStatus, listInterviews, createInterview,
  setInterviewStatus, setInterviewLink, dashboard,
};
