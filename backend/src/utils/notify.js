const db = require('../config/db');

// إنشاء إشعار لمستخدم. لو فشل الإشعار لا نفشّل العملية الأساسية.
async function notify(userId, type, title, body = null, relatedId = null) {
  if (!userId) return;
  try {
    await db.execute(
      'INSERT INTO notifications (user_id, type, title, body, related_id) VALUES (?, ?, ?, ?, ?)',
      [userId, type, title, body, relatedId]
    );
  } catch (e) {
    console.error('notify failed:', e.message);
  }
}

module.exports = { notify };
