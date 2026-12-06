const { notify } = require('./notify');

const HOUR = 3600 * 1000;
const END_AFTER = 2 * HOUR; // المقابلة تعتبر منتهية بعد موعدها بساعتين

// يحوّل (التاريخ YYYY-MM-DD + نص الموعد مثل "02:00 م - 02:45 م") إلى Date بتوقيت السيرفر.
function parseStart(dateStr, slot) {
  const [y, m, d] = String(dateStr).split('-').map(Number);
  let h = 9;
  let min = 0;
  const mt = /(\d{1,2}):(\d{2})\s*(ص|م|AM|PM|am|pm)?/.exec(String(slot || ''));
  if (mt) {
    h = Number(mt[1]);
    min = Number(mt[2]);
    const ap = mt[3];
    if (ap && /م|PM|pm/.test(ap)) { if (h < 12) h += 12; }
    else if (ap && /ص|AM|am/.test(ap) && h === 12) h = 0;
  }
  return new Date(y, m - 1, d, h, min, 0);
}

// تذكيرات + إنهاء تلقائي. تُستدعى كل دقيقة، وآمنة للتكرار (كل تذكير يُرسل مرة واحدة).
async function runInterviewJobs(db, now = new Date()) {
  const stats = { dayReminders: 0, hourReminders: 0, finished: 0, expired: 0 };
  const [rows] = await db.query(
    `SELECT * FROM interviews WHERE status IN ('upcoming', 'pending')`
  );

  for (const i of rows) {
    const start = parseStart(i.scheduled_at, i.slot);
    if (isNaN(start.getTime())) continue;
    const diff = start.getTime() - now.getTime();
    const when = `${i.scheduled_at}${i.slot ? ' (' + i.slot + ')' : ''}`;
    const link = i.meeting_link ? ` — الرابط: ${i.meeting_link}` : '';
    const who = i.candidate_name || 'المرشح';

    if (i.status === 'upcoming') {
      if (diff <= 0 && -diff >= END_AFTER) {
        await db.execute(`UPDATE interviews SET status = 'done' WHERE id = ?`, [i.id]);
        await notify(i.company_id, 'interview', 'انتهت المقابلة',
          `انتهى موعد ${i.title} مع ${who}. سجّل قرارك (قبول أو رفض) من صفحة المرشحين`, i.id);
        stats.finished++;
      } else if (diff > 0 && diff <= HOUR && !i.reminded_hour) {
        await db.execute('UPDATE interviews SET reminded_hour = 1, reminded_day = 1 WHERE id = ?', [i.id]);
        await notify(i.seeker_id, 'interview', 'مقابلتك بعد أقل من ساعة ⏰', `${i.title} ${when}${link}`, i.id);
        await notify(i.company_id, 'interview', 'مقابلة بعد أقل من ساعة ⏰', `${i.title} مع ${who} ${when}${link}`, i.id);
        stats.hourReminders++;
      } else if (diff > HOUR && diff <= 24 * HOUR && !i.reminded_day) {
        await db.execute('UPDATE interviews SET reminded_day = 1 WHERE id = ?', [i.id]);
        await notify(i.seeker_id, 'interview', 'تذكير: مقابلتك خلال 24 ساعة 📅', `${i.title} ${when}${link}`, i.id);
        await notify(i.company_id, 'interview', 'تذكير: مقابلة خلال 24 ساعة 📅', `${i.title} مع ${who} ${when}`, i.id);
        stats.dayReminders++;
      }
    } else if (i.status === 'pending' && diff <= 0 && -diff >= END_AFTER) {
      await db.execute(`UPDATE interviews SET status = 'cancelled' WHERE id = ?`, [i.id]);
      await notify(i.seeker_id, 'interview', 'انتهى موعد المقابلة دون تأكيد',
        `لم تؤكد الشركة ${i.title} (${when}). يمكنك حجز موعد جديد`, i.id);
      await notify(i.company_id, 'interview', 'مقابلة لم تُؤكَّد وانتهى موعدها', `${i.title} مع ${who} (${when}) أُلغيت تلقائياً`, i.id);
      stats.expired++;
    }
  }
  return stats;
}

function startScheduler(db, everyMs = 60 * 1000) {
  const tick = () => runInterviewJobs(db).catch((e) => console.error('scheduler error:', e.message));
  tick();
  const timer = setInterval(tick, everyMs);
  if (timer.unref) timer.unref();
  return timer;
}

module.exports = { parseStart, runInterviewJobs, startScheduler };
