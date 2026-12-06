// يضيف إشعار ترحيب لأي مستخدم موجود وعنده 0 إشعارات (آمن للتشغيل أكثر من مرة).
async function backfillNotifications(db) {
  const [r] = await db.query(
    `INSERT INTO notifications (user_id, type, title, body)
     SELECT u.id, 'general', 'مرحباً بك في HirePath 👋',
            CASE WHEN u.role = 'company'
                 THEN 'ستصلك هنا إشعارات الطلبات الجديدة وحجوزات المقابلات على وظائفك.'
                 ELSE 'ستصلك هنا تحديثات طلباتك ومواعيد مقابلاتك.' END
     FROM users u
     WHERE NOT EXISTS (SELECT 1 FROM notifications n WHERE n.user_id = u.id)`
  );
  return Number(r.affectedRows || 0);
}

module.exports = { backfillNotifications };
