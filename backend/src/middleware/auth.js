const jwt = require('jsonwebtoken');
const db = require('../config/db');
const { HttpError } = require('../utils/helpers');

const secret = () => {
  if (!process.env.JWT_SECRET) throw new Error('JWT_SECRET is not set in .env');
  return process.env.JWT_SECRET;
};

const signToken = (user) =>
  jwt.sign({ id: user.id, role: user.role }, secret(), {
    expiresIn: process.env.JWT_EXPIRES_IN || '30d',
  });

async function loadUser(req) {
  const header = req.headers.authorization || '';
  if (!header.startsWith('Bearer ')) return null;
  let payload;
  try {
    payload = jwt.verify(header.slice(7), secret());
  } catch {
    throw new HttpError(401, 'انتهت الجلسة، سجّل الدخول مرة أخرى');
  }
  const [rows] = await db.execute(
    'SELECT id, full_name, email, phone, role FROM users WHERE id = ?',
    [payload.id]
  );
  if (!rows.length) throw new HttpError(401, 'الحساب غير موجود');
  return rows[0];
}

// requireAuth() أو requireAuth('company') أو requireAuth('seeker')
const requireAuth = (...roles) => async (req, res, next) => {
  try {
    const user = await loadUser(req);
    if (!user) throw new HttpError(401, 'يجب تسجيل الدخول أولاً');
    if (roles.length && !roles.includes(user.role))
      throw new HttpError(403, 'ليس لديك صلاحية لهذه العملية');
    req.user = user;
    next();
  } catch (e) {
    next(e);
  }
};

const optionalAuth = async (req, res, next) => {
  try {
    req.user = await loadUser(req);
    next();
  } catch (e) {
    next(e);
  }
};

module.exports = { signToken, requireAuth, optionalAuth };
