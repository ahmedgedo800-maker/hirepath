// تشغيل:  npm test
// (في الـ sandbox بنستخدم بدائل مصغّرة للمكتبات + SQLite؛ على جهازك شغّله بعد npm install ضد قاعدة اختبار)
const test = require('node:test');
const assert = require('node:assert/strict');

process.env.JWT_SECRET = 'test-secret';
process.env.NODE_ENV = 'test';

const app = require('../src/app');
const db = require('../src/config/db');
const { seed } = require('../src/seed');

let base;
let server;
test.before(async () => {
  server = await new Promise((r) => { const s = app.listen(0, '127.0.0.1', () => r(s)); });
  base = `http://127.0.0.1:${server.address().port}`;
});
test.after(() => server.close());

async function call(method, path, body, token, raw) {
  const res = await fetch(base + path, {
    method,
    headers: { ...(raw ? {} : { 'Content-Type': 'application/json' }), ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: raw ? raw : body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, body: await res.json() };
}

const S = {}; // shared state

test('health + 404 + invalid JSON', async () => {
  const h = await call('GET', '/api/health');
  assert.equal(h.status, 200); assert.equal(h.body.success, true);
  assert.equal((await call('GET', '/api/nope')).status, 404);
  const bad = await call('POST', '/api/auth/login', null, null, '{bad json');
  assert.equal(bad.status, 400);
});

test('company register / login', async () => {
  const body = { companyName: 'DigiTech', commercialRegisterNumber: 'CR-777', email: 'Hr@Digitech.com', industry: 'تقنية', address: 'القاهرة', techCenter: 'Smart', phone: '0100', password: 'secret1' };
  const r = await call('POST', '/api/companies/register', body);
  assert.equal(r.status, 201); assert.ok(r.body.token); assert.equal(r.body.user.role, 'company');
  assert.equal((await call('POST', '/api/companies/register', body)).status, 409);
  assert.equal((await call('POST', '/api/companies/register', { ...body, email: 'x@y.com', password: '123' })).status, 400);
  assert.equal((await call('POST', '/api/companies/register', { companyName: 'x' })).status, 400);

  const ok = await call('POST', '/api/auth/company/login', { email: 'hr@digitech.com', password: 'secret1', commercialRegisterNumber: 'CR-777' });
  assert.equal(ok.status, 200); S.company = ok.body.token;
  assert.equal(ok.body.user.companyName, 'DigiTech');
  assert.equal((await call('POST', '/api/auth/company/login', { email: 'hr@digitech.com', password: 'wrong1' })).status, 401);
  assert.equal((await call('POST', '/api/auth/company/login', { email: 'hr@digitech.com', password: 'secret1', commercialRegisterNumber: 'CR-000' })).status, 401);
});

test('seeker register / login / me / guards', async () => {
  const r = await call('POST', '/api/auth/register', { fullName: 'سارة علي', email: 'sara@test.com', phone: '0111', password: 'pass123', isStudent: true, major: 'حاسبات', graduationYear: '2025' });
  assert.equal(r.status, 201); assert.ok(r.body.token);
  assert.equal((await call('POST', '/api/auth/register', { fullName: 'سارة تانية', email: 'sara@test.com', password: 'pass123' })).status, 409);
  assert.equal((await call('POST', '/api/auth/register', { fullName: 'سارة', email: 'bad', password: 'pass123' })).status, 400);
  assert.equal((await call('POST', '/api/auth/register', { fullName: 'سارة', email: 'a@b.com', password: '12' })).status, 400);

  const l = await call('POST', '/api/auth/login', { email: 'SARA@test.com', password: 'pass123' });
  assert.equal(l.status, 200); S.seeker = l.body.token;
  assert.equal((await call('POST', '/api/auth/login', { email: 'sara@test.com', password: 'nope123' })).status, 401);
  assert.equal((await call('POST', '/api/auth/login', { email: 'hr@digitech.com', password: 'secret1' })).status, 403); // حساب شركة
  assert.equal((await call('GET', '/api/auth/me', null, S.seeker)).body.user.email, 'sara@test.com');

  assert.equal((await call('GET', '/api/auth/me')).status, 401);
  assert.equal((await call('GET', '/api/auth/me', null, 'garbage')).status, 401);
  assert.equal((await call('GET', '/api/companies/dashboard', null, S.seeker)).status, 403);
  assert.equal((await call('GET', '/api/seeker/applications', null, S.company)).status, 403);
});

test('company jobs CRUD', async () => {
  const bad = await call('POST', '/api/companies/jobs', { title: 'x' }, S.company);
  assert.equal(bad.status, 422);
  assert.equal((await call('POST', '/api/companies/jobs', { title: 'Frontend', minSalary: 20, maxSalary: 10 }, S.company)).status, 422);

  const j1 = await call('POST', '/api/companies/jobs', { title: 'مطور React', description: 'وصف', location: 'القاهرة', workType: 'هجين', experienceLevel: 'junior', minSalary: 12000, maxSalary: 18000, skills: ['React', 'TypeScript', 'Git'], benefits: ['تأمين'] }, S.company);
  assert.equal(j1.status, 201); S.job1 = j1.body.data.id;
  const j2 = await call('POST', '/api/companies/jobs', { title: 'مصمم UI', location: 'عن بُعد', workType: 'عن بُعد بالكامل', skills: ['Figma'] }, S.company);
  S.job2 = j2.body.data.id;
  const draft = await call('POST', '/api/companies/jobs', { title: 'مسودة', status: 'draft' }, S.company);
  assert.equal(draft.body.data.status, 'draft');

  const list = await call('GET', '/api/companies/jobs', null, S.company);
  assert.equal(list.body.data.length, 3);
  assert.equal((await call('GET', '/api/companies/jobs?status=draft', null, S.company)).body.data.length, 1);
  assert.equal((await call('GET', '/api/companies/jobs?search=React', null, S.company)).body.data.length, 1);

  const up = await call('PUT', `/api/companies/jobs/${S.job2}`, { title: 'مصمم UI/UX' }, S.company);
  assert.equal(up.body.data.title, 'مصمم UI/UX'); assert.deepEqual(up.body.data.skills, ['Figma']);
  assert.equal((await call('GET', '/api/companies/jobs/abc', null, S.company)).status, 404);
  assert.equal((await call('PATCH', `/api/companies/jobs/${S.job2}/status`, { status: 'zzz' }, S.company)).status, 400);
});

test('another company cannot touch my jobs', async () => {
  const o = await call('POST', '/api/companies/register', { companyName: 'Other', email: 'o@o.com', industry: 'x', address: 'y', phone: '1', password: 'secret1' });
  assert.equal((await call('PUT', `/api/companies/jobs/${S.job1}`, { title: 'hack job' }, o.body.token)).status, 404);
  assert.equal((await call('DELETE', `/api/companies/jobs/${S.job1}`, null, o.body.token)).status, 404);
  assert.equal((await call('GET', '/api/companies/jobs', null, o.body.token)).body.data.length, 0);
});

test('seeker profile + jobs + bookmarks + apply', async () => {
  const p = await call('PUT', '/api/seeker/profile', { headline: 'Frontend', skills: ['React', 'git'], phone: '0122', cvFileName: 'cv.pdf' }, S.seeker);
  assert.equal(p.status, 200); assert.deepEqual(p.body.data.skills, ['React', 'git']); assert.equal(p.body.data.cvFileName, 'cv.pdf');
  assert.equal((await call('PUT', '/api/seeker/profile', { skills: 'react' }, S.seeker)).status, 400);

  const all = await call('GET', '/api/jobs?limit=1&page=1', null, S.seeker);
  assert.equal(all.body.data.length, 1); assert.equal(all.body.meta.total, 2); assert.equal(all.body.meta.hasNext, true);
  const pub = await call('GET', '/api/jobs'); // بدون تسجيل دخول
  assert.equal(pub.status, 200); assert.equal(pub.body.data.length, 2);

  const q = await call('GET', '/api/jobs?search=React', null, S.seeker);
  assert.equal(q.body.data.length, 1);
  const job = q.body.data[0];
  assert.equal(job.match, 80); // 2 من 3 مهارات: 40 + 60*2/3
  assert.deepEqual(job.verifiedSkills.sort(), ['React', 'Git'].sort());
  assert.equal((await call('GET', '/api/jobs?filter=remote', null, S.seeker)).body.data.length, 1);

  assert.equal((await call('GET', '/api/jobs?filter=saved', null, S.seeker)).body.data.length, 0);
  assert.equal((await call('POST', `/api/jobs/${S.job1}/bookmark`, null, S.seeker)).body.saved, true);
  assert.equal((await call('GET', '/api/jobs?filter=saved', null, S.seeker)).body.data.length, 1);
  const det = (await call('GET', `/api/jobs/${S.job1}`, null, S.seeker)).body.data;
  assert.equal(det.saved, true);
  assert.equal(det.companyInfo.email, 'hr@digitech.com');
  assert.equal(det.companyInfo.address, 'القاهرة');
  assert.equal((await call('POST', `/api/jobs/${S.job1}/bookmark`, null, S.seeker)).body.saved, false);
  assert.equal((await call('POST', '/api/jobs/9999/bookmark', null, S.seeker)).status, 404);
  assert.equal((await call('GET', '/api/jobs/9999')).status, 404);

  const ap = await call('POST', `/api/jobs/${S.job1}/apply`, { coverLetter: 'مهتمة', githubUrl: 'https://github.com/sara', experience: 'junior' }, S.seeker);
  assert.equal(ap.status, 201); assert.equal(ap.body.data.match, 80); S.app1 = ap.body.data.id;
  assert.equal((await call('POST', `/api/jobs/${S.job1}/apply`, {}, S.seeker)).status, 409);
  assert.equal((await call('POST', `/api/jobs/${S.job1}/apply`, {})).status, 401);
  assert.equal((await call('GET', `/api/jobs/${S.job1}`, null, S.seeker)).body.data.applied, true);

  await call('PATCH', `/api/companies/jobs/${S.job2}/status`, { status: 'closed' }, S.company);
  assert.equal((await call('POST', `/api/jobs/${S.job2}/apply`, {}, S.seeker)).status, 400);
  assert.equal((await call('GET', '/api/jobs', null, S.seeker)).body.data.length, 1); // المغلقة لا تظهر
});

test('applications + matches', async () => {
  const a = await call('GET', '/api/seeker/applications', null, S.seeker);
  assert.equal(a.body.data.length, 1); assert.equal(a.body.data[0].statusLabel, 'تم الإرسال');
  assert.equal(a.body.summary.total, 1);
  const m = await call('GET', '/api/seeker/matches?sort=highest', null, S.seeker);
  assert.equal(m.status, 200); assert.equal(m.body.data[0].id, S.job1);
});

test('interview booking', async () => {
  const opt = await call('GET', `/api/jobs/${S.job1}/interview-options`, null, S.seeker);
  assert.equal(opt.body.data.dates.length, 3); assert.equal(opt.body.data.questions.length, 3);
  const date = opt.body.data.dates[0].iso; const slot = opt.body.data.slots[0];

  assert.equal((await call('POST', '/api/seeker/interviews', { jobId: S.job1 }, S.seeker)).status, 400);
  assert.equal((await call('POST', '/api/seeker/interviews', { jobId: S.job1, date: '15/05', slot }, S.seeker)).status, 400);
  const ok = await call('POST', '/api/seeker/interviews', { jobId: S.job1, date, slot }, S.seeker);
  assert.equal(ok.status, 201);
  assert.equal((await call('POST', '/api/seeker/interviews', { jobId: S.job1, date, slot }, S.seeker)).status, 409);

  // باحث تاني بدون تقديم
  const s2 = await call('POST', '/api/auth/register', { fullName: 'كريم حسن', email: 'k@k.com', password: 'pass123' });
  assert.equal((await call('POST', '/api/seeker/interviews', { jobId: S.job1, date, slot }, s2.body.token)).status, 400);
  // باحث تاني قدّم ويحاول نفس الموعد
  await call('POST', `/api/jobs/${S.job1}/apply`, {}, s2.body.token);
  assert.equal((await call('POST', '/api/seeker/interviews', { jobId: S.job1, date, slot }, s2.body.token)).status, 409);
  assert.equal((await call('GET', '/api/seeker/interviews', null, S.seeker)).body.data.length, 1);
  S.k = s2.body.token;
});

test('company candidates / interviews / dashboard / profile', async () => {
  const c = await call('GET', '/api/companies/candidates', null, S.company);
  assert.equal(c.body.data.length, 2);
  const sara = c.body.data.find((x) => x.name === 'سارة علي');
  assert.equal(sara.score, 80); assert.match(sara.gap, /TypeScript/); assert.equal(sara.status, 'interview');
  assert.equal((await call('GET', `/api/companies/candidates?jobId=${S.job1}&filter=ready`, null, S.company)).body.data.length, 0);
  assert.equal((await call('GET', '/api/companies/candidates?filter=reviewed', null, S.company)).body.data.length, 1);

  assert.equal((await call('PATCH', `/api/companies/applications/${S.app1}/status`, { status: 'shortlisted' }, S.company)).status, 200);
  assert.equal((await call('PATCH', `/api/companies/applications/${S.app1}/status`, { status: 'bogus' }, S.company)).status, 400);
  assert.equal((await call('PATCH', '/api/companies/applications/9999/status', { status: 'hired' }, S.company)).status, 404);

  const ints = await call('GET', '/api/companies/interviews', null, S.company);
  assert.equal(ints.body.data.length, 1); assert.equal(ints.body.data[0].status, 'pending'); assert.equal(ints.body.data[0].score, '80%');
  assert.equal((await call('PATCH', `/api/companies/interviews/${ints.body.data[0].id}/status`, { status: 'upcoming' }, S.company)).status, 200);
  assert.equal((await call('GET', '/api/companies/interviews?status=upcoming', null, S.company)).body.data.length, 1);

  assert.equal((await call('POST', '/api/companies/interviews', { title: 'x' }, S.company)).status, 400);
  const ni = await call('POST', '/api/companies/interviews', { title: 'مقابلة HR', candidate: 'عمر', date: '2026-12-20', slot: '01:00 م', type: 'HR', jobId: S.job1 }, S.company);
  assert.equal(ni.status, 201);
  assert.equal((await call('POST', '/api/companies/interviews', { title: 'x', date: '2026-12-20', jobId: 9999 }, S.company)).status, 404);

  const d = await call('GET', '/api/companies/dashboard', null, S.company);
  assert.equal(d.body.data.stats.applicants, 2); assert.equal(d.body.data.stats.upcomingInterviews, 2);
  assert.equal(d.body.data.recentJobs.length, 3);
  assert.equal(d.body.data.companyName, 'DigiTech');
  assert.equal(d.body.data.pipeline.shortlisted, 1); // سارة بعد الترشيح
  assert.equal(d.body.data.pipeline.review + d.body.data.pipeline.shortlisted + d.body.data.pipeline.interview, 2);
  assert.equal(d.body.data.stats.avgMatch >= 40, true);
  assert.equal(d.body.data.recentApplications.length, 2);
  assert.equal(d.body.data.topCandidates[0].name, 'سارة علي');
  assert.ok(d.body.data.topCandidates[0].skills.length >= 1);

  const pr = await call('PUT', '/api/companies/profile', { about: 'شركة برمجيات', website: 'https://digitech.com' }, S.company);
  assert.equal(pr.body.data.about, 'شركة برمجيات'); assert.equal(pr.body.data.stats.applicants, 2);
  assert.equal((await call('GET', '/api/companies/review-status', null, S.company)).body.data.status, 'pending');

  assert.equal((await call('DELETE', `/api/companies/jobs/${S.job2}`, null, S.company)).status, 200);
});

test('forgot / verify / reset password', async () => {
  const none = await call('POST', '/api/auth/forgot-password', { email: 'ghost@x.com' });
  assert.equal(none.status, 200); assert.equal(none.body.devOtp, undefined); // لا نكشف وجود الحساب
  assert.equal((await call('POST', '/api/auth/forgot-password', { email: 'bad' })).status, 400);

  const f = await call('POST', '/api/auth/forgot-password', { email: 'sara@test.com' });
  assert.match(f.body.devOtp, /^\d{4}$/); const otp = f.body.devOtp;
  const wrong = otp === '1234' ? '4321' : '1234';

  assert.equal((await call('POST', '/api/auth/reset-password', { email: 'sara@test.com', otp, password: 'newpass1' })).status, 400); // لم يتم التحقق
  assert.equal((await call('POST', '/api/auth/verify-otp', { email: 'sara@test.com', otp: wrong })).status, 400);
  assert.equal((await call('POST', '/api/auth/verify-otp', { email: 'sara@test.com', otp: '12' })).status, 400);
  assert.equal((await call('POST', '/api/auth/verify-otp', { email: 'sara@test.com', otp })).status, 200);
  assert.equal((await call('POST', '/api/auth/reset-password', { email: 'sara@test.com', otp, password: '123' })).status, 400);
  assert.equal((await call('POST', '/api/auth/reset-password', { email: 'sara@test.com', otp, password: 'newpass1' })).status, 200);
  assert.equal((await call('POST', '/api/auth/reset-password', { email: 'sara@test.com', otp, password: 'again123' })).status, 400); // الرمز استُخدم
  assert.equal((await call('POST', '/api/auth/login', { email: 'sara@test.com', password: 'pass123' })).status, 401);
  assert.equal((await call('POST', '/api/auth/login', { email: 'sara@test.com', password: 'newpass1' })).status, 200);

  // حد المحاولات
  const f2 = await call('POST', '/api/auth/forgot-password', { email: 'k@k.com' });
  const w2 = f2.body.devOtp === '1111' ? '2222' : '1111';
  for (let i = 0; i < 5; i++) await call('POST', '/api/auth/verify-otp', { email: 'k@k.com', otp: w2 });
  assert.equal((await call('POST', '/api/auth/verify-otp', { email: 'k@k.com', otp: f2.body.devOtp })).status, 429);
});

test('seed script runs and is idempotent', async () => {
  assert.equal((await seed(db)).skipped, false);
  assert.equal((await seed(db)).skipped, true);
  const l = await call('POST', '/api/auth/login', { email: 'demo.seeker@hirepath.test', password: 'Demo@1234' });
  assert.equal(l.status, 200);
  const jobs = await call('GET', '/api/jobs?limit=50', null, l.body.token);
  assert.ok(jobs.body.data.length >= 5);
  assert.ok(jobs.body.data.some((j) => j.match >= 90));
});
