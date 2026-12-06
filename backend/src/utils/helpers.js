const crypto = require('crypto');

const asyncH = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

class HttpError extends Error {
  constructor(status, message, errors) {
    super(message);
    this.status = status;
    this.errors = errors;
  }
}

const parseList = (text) => {
  if (!text) return [];
  try {
    const v = JSON.parse(text);
    return Array.isArray(v) ? v.map(String) : [];
  } catch {
    return String(text).split(',').map((s) => s.trim()).filter(Boolean);
  }
};

const toList = (arr) =>
  JSON.stringify(
    (Array.isArray(arr) ? arr : [])
      .map((s) => String(s).trim())
      .filter(Boolean)
      .slice(0, 30)
  );

const norm = (s) => String(s).trim().toLowerCase();

// نسبة التوافق = تقاطع مهارات الباحث مع مهارات الوظيفة (40 → 100)
function matchScore(seekerSkills, jobSkills) {
  if (!jobSkills.length) return 70;
  const mine = new Set(seekerSkills.map(norm));
  const hit = jobSkills.filter((s) => mine.has(norm(s))).length;
  return Math.round(40 + 60 * (hit / jobSkills.length));
}

const matchLabel = (m) =>
  m >= 90 ? 'توافق فائق' : m >= 80 ? 'توافق ممتاز' : m >= 70 ? 'توافق جيد' : 'توافق مقبول';

function timeAgoAr(dateStr) {
  const d = dateStr instanceof Date
    ? dateStr
    : new Date(String(dateStr).replace(' ', 'T') + (String(dateStr).includes('Z') ? '' : 'Z'));
  const days = Math.floor((Date.now() - d.getTime()) / 86400000);
  if (isNaN(days) || days <= 0) return 'نُشرت اليوم';
  if (days === 1) return 'نُشرت منذ يوم';
  if (days === 2) return 'نُشرت منذ يومين';
  if (days < 7) return `نُشرت منذ ${days} أيام`;
  const w = Math.floor(days / 7);
  return w === 1 ? 'نُشرت منذ أسبوع' : w === 2 ? 'نُشرت منذ أسبوعين' : `نُشرت منذ ${w} أسابيع`;
}

function agoAr(dateStr) {
  const d = dateStr instanceof Date
    ? dateStr
    : new Date(String(dateStr).replace(' ', 'T') + (String(dateStr).includes('Z') ? '' : 'Z'));
  const mins = Math.floor((Date.now() - d.getTime()) / 60000);
  if (isNaN(mins) || mins < 1) return 'الآن';
  if (mins < 60) return mins === 1 ? 'منذ دقيقة' : mins === 2 ? 'منذ دقيقتين' : `منذ ${mins} دقائق`;
  const h = Math.floor(mins / 60);
  if (h < 24) return h === 1 ? 'منذ ساعة' : h === 2 ? 'منذ ساعتين' : `منذ ${h} ساعات`;
  const days = Math.floor(h / 24);
  if (days < 7) return days === 1 ? 'منذ يوم' : days === 2 ? 'منذ يومين' : `منذ ${days} أيام`;
  const w = Math.floor(days / 7);
  return w === 1 ? 'منذ أسبوع' : w === 2 ? 'منذ أسبوعين' : `منذ ${w} أسابيع`;
}

const initialsOf = (name) =>
  String(name || '').replace(/[^A-Za-z]/g, '').slice(0, 2).toUpperCase() ||
  String(name || '?').trim().slice(0, 1);

const salaryText = (min, max) =>
  min && max ? `${min.toLocaleString('en-US')} - ${max.toLocaleString('en-US')} ج.م`
  : min ? `من ${min.toLocaleString('en-US')} ج.م`
  : max ? `حتى ${max.toLocaleString('en-US')} ج.م` : 'غير محدد';

const intParam = (v, def, min, max) => {
  const n = parseInt(v, 10);
  return Math.min(Math.max(Number.isFinite(n) ? n : def, min), max);
};

const toId = (v) => {
  const n = Number(v);
  if (!Number.isInteger(n) || n <= 0) throw new HttpError(404, 'العنصر غير موجود');
  return n;
};

const sha = (s) => crypto.createHash('sha256').update(String(s)).digest('hex');

const emailOk = (e) => /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(String(e || '').trim());

const pageMeta = (page, limit, total) => {
  const totalPages = Math.max(Math.ceil(total / limit), 1);
  return { page, limit, total, totalPages, hasNext: page < totalPages, hasPrev: page > 1 };
};

module.exports = {
  asyncH, HttpError, parseList, toList, matchScore, matchLabel, timeAgoAr, agoAr,
  initialsOf, salaryText, intParam, sha, emailOk, pageMeta, toId,
};
