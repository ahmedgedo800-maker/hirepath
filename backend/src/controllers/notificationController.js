const db = require('../config/db');
const { HttpError, agoAr, intParam, pageMeta, toId } = require('../utils/helpers');

const shape = (n) => ({
  id: n.id,
  type: n.type,
  title: n.title,
  body: n.body || '',
  relatedId: n.related_id,
  isRead: !!n.is_read,
  timeAgo: agoAr(n.created_at),
  createdAt: n.created_at,
});

async function unreadCount(userId) {
  const [[r]] = await db.execute('SELECT COUNT(*) AS n FROM notifications WHERE user_id = ? AND is_read = 0', [userId]);
  return Number(r.n);
}

// GET /api/notifications?page=&limit=&unread=1
async function list(req, res) {
  const page = intParam(req.query.page, 1, 1, 100000);
  const limit = intParam(req.query.limit, 30, 1, 100);
  const onlyUnread = String(req.query.unread || '') === '1';
  const where = 'user_id = ?' + (onlyUnread ? ' AND is_read = 0' : '');

  const [[{ total }]] = await db.execute(`SELECT COUNT(*) AS total FROM notifications WHERE ${where}`, [req.user.id]);
  const [rows] = await db.execute(
    `SELECT * FROM notifications WHERE ${where} ORDER BY id DESC LIMIT ${limit} OFFSET ${(page - 1) * limit}`,
    [req.user.id]
  );
  res.json({
    success: true,
    data: rows.map(shape),
    meta: pageMeta(page, limit, Number(total)),
    unreadCount: await unreadCount(req.user.id),
  });
}

async function count(req, res) {
  res.json({ success: true, unreadCount: await unreadCount(req.user.id) });
}

async function markRead(req, res) {
  const id = toId(req.params.id);
  const [r] = await db.execute('SELECT id FROM notifications WHERE id = ? AND user_id = ?', [id, req.user.id]);
  if (!r.length) throw new HttpError(404, 'الإشعار غير موجود');
  await db.execute('UPDATE notifications SET is_read = 1 WHERE id = ?', [id]);
  res.json({ success: true, unreadCount: await unreadCount(req.user.id) });
}

async function markAllRead(req, res) {
  await db.execute('UPDATE notifications SET is_read = 1 WHERE user_id = ? AND is_read = 0', [req.user.id]);
  res.json({ success: true, message: 'تم تحديد الكل كمقروء', unreadCount: 0 });
}

async function remove(req, res) {
  const id = toId(req.params.id);
  const [r] = await db.execute('SELECT id FROM notifications WHERE id = ? AND user_id = ?', [id, req.user.id]);
  if (!r.length) throw new HttpError(404, 'الإشعار غير موجود');
  await db.execute('DELETE FROM notifications WHERE id = ?', [id]);
  res.json({ success: true, message: 'تم حذف الإشعار', unreadCount: await unreadCount(req.user.id) });
}

module.exports = { list, count, markRead, markAllRead, remove };
