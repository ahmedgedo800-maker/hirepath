const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const db = require('../config/db');
const { signToken } = require('../middleware/auth');
const { notify } = require('../utils/notify');
const { HttpError, emailOk, sha, toList } = require('../utils/helpers');

const publicUser = (u, extra = {}) => ({
  id: u.id,
  fullName: u.full_name,
  email: u.email,
  phone: u.phone || null,
  role: u.role,
  ...extra,
});

const OTP_TTL_MS = 10 * 60 * 1000;
const MAX_OTP_ATTEMPTS = 5;

// ---------- تسجيل باحث عن عمل ----------
async function registerSeeker(req, res) {
  const { fullName, email, phone, password, isStudent, major, graduationYear } = req.body || {};

  if (!fullName || String(fullName).trim().length < 2) throw new HttpError(400, 'الاسم مطلوب');
  if (!emailOk(email)) throw new HttpError(400, 'البريد الإلكتروني غير صحيح');
  if (!password || String(password).length < 6)
    throw new HttpError(400, 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');

  const mail = String(email).trim().toLowerCase();
  const [exists] = await db.execute('SELECT id FROM users WHERE email = ?', [mail]);
  if (exists.length) throw new HttpError(409, 'البريد الإلكتروني مسجل بالفعل');

  const hash = await bcrypt.hash(String(password), 12);
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [r] = await conn.execute(
      `INSERT INTO users (full_name, email, password_hash, phone, role) VALUES (?, ?, ?, ?, 'seeker')`,
      [String(fullName).trim(), mail, hash, phone ? String(phone).trim() : null]
    );
    await conn.execute(
      `INSERT INTO seeker_profiles (user_id, is_student, major, graduation_year, skills) VALUES (?, ?, ?, ?, ?)`,
      [r.insertId, isStudent === false ? 0 : 1, major ? String(major).trim() : null,
       graduationYear ? String(graduationYear).trim() : null, toList([])]
    );
    await conn.commit();
    await notify(r.insertId, 'general', 'مرحباً بك في HirePath 👋', 'أضف مهاراتك في صفحة السيرة الذاتية لتظهر لك أفضل الوظائف المطابقة.');
    const user = { id: r.insertId, full_name: String(fullName).trim(), email: mail, phone: phone || null, role: 'seeker' };
    res.status(201).json({ success: true, message: 'تم إنشاء الحساب بنجاح', token: signToken(user), user: publicUser(user) });
  } catch (e) {
    await conn.rollback();
    throw e;
  } finally {
    conn.release();
  }
}

// ---------- تسجيل الدخول (باحث) ----------
async function login(req, res) {
  const { email, password } = req.body || {};
  if (!emailOk(email) || !password) throw new HttpError(400, 'أدخل البريد الإلكتروني وكلمة المرور');

  const [rows] = await db.execute('SELECT * FROM users WHERE email = ?', [String(email).trim().toLowerCase()]);
  const user = rows[0];
  if (!user || !(await bcrypt.compare(String(password), user.password_hash)))
    throw new HttpError(401, 'البريد الإلكتروني أو كلمة المرور غير صحيحة');
  if (user.role !== 'seeker')
    throw new HttpError(403, 'هذا حساب شركة. استخدم تسجيل دخول الشركات');

  res.json({ success: true, message: 'تم تسجيل الدخول', token: signToken(user), user: publicUser(user) });
}

// ---------- تسجيل الدخول (شركة) ----------
async function companyLogin(req, res) {
  const { email, password, commercialRegisterNumber } = req.body || {};
  if (!emailOk(email) || !password) throw new HttpError(400, 'أدخل البريد الإلكتروني وكلمة المرور');

  const [rows] = await db.execute(
    `SELECT u.*, c.commercial_register_number, c.company_name, c.verification_status
     FROM users u LEFT JOIN company_profiles c ON c.user_id = u.id WHERE u.email = ?`,
    [String(email).trim().toLowerCase()]
  );
  const user = rows[0];
  if (!user || !(await bcrypt.compare(String(password), user.password_hash)))
    throw new HttpError(401, 'البريد الإلكتروني أو كلمة المرور غير صحيحة');
  if (user.role !== 'company') throw new HttpError(403, 'هذا حساب باحث عن عمل. استخدم تسجيل دخول الأفراد');

  const cr = commercialRegisterNumber ? String(commercialRegisterNumber).trim() : '';
  if (cr && user.commercial_register_number && cr !== user.commercial_register_number)
    throw new HttpError(401, 'رقم السجل التجاري غير مطابق');

  res.json({
    success: true,
    message: 'تم تسجيل الدخول',
    token: signToken(user),
    user: publicUser(user, { companyName: user.company_name, verificationStatus: user.verification_status }),
  });
}

async function me(req, res) {
  res.json({ success: true, user: publicUser(req.user) });
}

// ---------- استعادة كلمة المرور (OTP من 4 أرقام) ----------
async function forgotPassword(req, res) {
  const { email } = req.body || {};
  if (!emailOk(email)) throw new HttpError(400, 'البريد الإلكتروني غير صحيح');
  const mail = String(email).trim().toLowerCase();

  const [users] = await db.execute('SELECT id FROM users WHERE email = ?', [mail]);
  const body = { success: true, message: 'إذا كان البريد مسجلاً سيصلك رمز التحقق' };

  if (users.length) {
    const otp = String(crypto.randomInt(1000, 10000));
    await db.execute('UPDATE password_resets SET used = 1 WHERE email = ? AND used = 0', [mail]);
    await db.execute(
      'INSERT INTO password_resets (email, otp_hash, expires_at) VALUES (?, ?, ?)',
      [mail, sha(otp + mail), Date.now() + OTP_TTL_MS]
    );
    console.log(`[OTP] ${mail} -> ${otp}  (اربط خدمة بريد SMTP لإرساله فعلياً)`);
    // في بيئة التطوير فقط نرجّع الرمز عشان تقدر تجرّب بدون خدمة بريد
    if (process.env.NODE_ENV !== 'production') body.devOtp = otp;
  }
  res.json(body);
}

async function findActiveReset(mail) {
  const [rows] = await db.execute(
    'SELECT * FROM password_resets WHERE email = ? AND used = 0 ORDER BY id DESC LIMIT 1',
    [mail]
  );
  const r = rows[0];
  if (!r || Number(r.expires_at) < Date.now()) throw new HttpError(400, 'انتهت صلاحية الرمز، اطلب رمزاً جديداً');
  if (r.attempts >= MAX_OTP_ATTEMPTS) throw new HttpError(429, 'تجاوزت عدد المحاولات، اطلب رمزاً جديداً');
  return r;
}

async function checkOtp(mail, otp) {
  const r = await findActiveReset(mail);
  if (sha(String(otp) + mail) !== r.otp_hash) {
    await db.execute('UPDATE password_resets SET attempts = attempts + 1 WHERE id = ?', [r.id]);
    throw new HttpError(400, 'رمز التحقق غير صحيح');
  }
  return r;
}

async function verifyOtp(req, res) {
  const { email, otp } = req.body || {};
  if (!emailOk(email) || !/^\d{4}$/.test(String(otp || ''))) throw new HttpError(400, 'أدخل رمز التحقق المكون من 4 أرقام');
  const mail = String(email).trim().toLowerCase();
  const r = await checkOtp(mail, otp);
  await db.execute('UPDATE password_resets SET verified = 1 WHERE id = ?', [r.id]);
  res.json({ success: true, message: 'تم التحقق من الرمز' });
}

async function resetPassword(req, res) {
  const { email, otp, password } = req.body || {};
  if (!emailOk(email) || !/^\d{4}$/.test(String(otp || ''))) throw new HttpError(400, 'بيانات غير مكتملة');
  if (!password || String(password).length < 6) throw new HttpError(400, 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');
  const mail = String(email).trim().toLowerCase();
  const r = await checkOtp(mail, otp);
  if (!r.verified) throw new HttpError(400, 'يجب التحقق من الرمز أولاً');

  const hash = await bcrypt.hash(String(password), 12);
  await db.execute('UPDATE users SET password_hash = ? WHERE email = ?', [hash, mail]);
  await db.execute('UPDATE password_resets SET used = 1 WHERE email = ?', [mail]);
  res.json({ success: true, message: 'تم تغيير كلمة المرور بنجاح' });
}

module.exports = { registerSeeker, login, companyLogin, me, forgotPassword, verifyOtp, resetPassword, publicUser };
