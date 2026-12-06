// بيانات تجريبية: node src/seed.js   (آمن للتشغيل أكثر من مرة)
const bcrypt = require('bcryptjs');
const { toList } = require('./utils/helpers');
const { backfillNotifications } = require('./utils/backfillNotifications');

async function seed(db) {
  const [ex] = await db.execute(`SELECT id FROM users WHERE email = 'demo.seeker@hirepath.test'`);
  if (ex.length) return { skipped: true };

  const hash = await bcrypt.hash('Demo@1234', 10);

  const [s] = await db.execute(
    `INSERT INTO users (full_name, email, password_hash, phone, role) VALUES ('أحمد محمود', 'demo.seeker@hirepath.test', ?, '01000000000', 'seeker')`, [hash]);
  await db.execute(
    `INSERT INTO seeker_profiles (user_id, major, graduation_year, headline, skills) VALUES (?, 'علوم الحاسب', '2025', 'Frontend Developer', ?)`,
    [s.insertId, toList(['React.js', 'JavaScript', 'Tailwind CSS', 'Git'])]);

  const companies = [
    ['Paymob', 'demo.paymob@hirepath.test', 'التقنية المالية', 'المعادي، القاهرة'],
    ['Vodafone VOIS', 'demo.vois@hirepath.test', 'الاتصالات', 'القرية الذكية، الجيزة'],
    ['Swvl', 'demo.swvl@hirepath.test', 'النقل', 'القاهرة الجديدة'],
  ];
  const ids = [];
  for (const [name, email, industry, address] of companies) {
    const [u] = await db.execute(
      `INSERT INTO users (full_name, email, password_hash, phone, role) VALUES (?, ?, ?, '01100000000', 'company')`, [name, email, hash]);
    await db.execute(
      `INSERT INTO company_profiles (user_id, company_name, industry, address, commercial_register_number, verification_status)
       VALUES (?, ?, ?, ?, ?, 'verified')`, [u.insertId, name, industry, address, `CR-${u.insertId}0001`]);
    ids.push(u.insertId);
  }

  const jobs = [
    [0, 'مطور واجهات أمامية', 'المعادي، القاهرة', 'دوام كامل / هجين', 'junior', 14000, 18000, ['React.js', 'Tailwind CSS', 'JavaScript']],
    [1, 'أخصائي تحليل بيانات مبتدئ', 'القرية الذكية', 'دوام كامل', 'junior', 10000, 14000, ['SQL', 'Python', 'Power BI']],
    [2, 'مصمم واجهات وتجربة مستخدم', 'عن بُعد', 'عن بُعد بالكامل', 'mid', 12000, 16000, ['Figma', 'Design Systems', 'Prototyping']],
    [0, 'تدريب مهندس ذكاء اصطناعي', 'المعادي', 'تدريب صيفي مدفوع', 'intern', 6000, 6000, ['Python', 'PyTorch']],
    [1, 'مطور Node.js', 'الجيزة', 'دوام كامل', 'mid', 18000, 25000, ['Node.js', 'MySQL', 'Docker']],
  ];
  for (const [ci, title, location, workType, level, min, max, skills] of jobs) {
    await db.execute(
      `INSERT INTO jobs (company_id, title, description, location, work_type, experience_level, min_salary, max_salary, skills, benefits, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')`,
      [ids[ci], title, `نبحث عن ${title} للانضمام لفريقنا.`, location, workType, level, min, max,
       toList(skills), toList(['تأمين صحي', 'تدريب مستمر'])]);
  }
  await backfillNotifications(db);
  return { skipped: false };
}

module.exports = { seed };

if (require.main === module) {
  require('dotenv').config();
  const db = require('./config/db');
  seed(db)
    .then((r) => {
      console.log(r.skipped ? 'Seed already applied.' : 'Seed done. حسابات التجربة: demo.seeker@hirepath.test / demo.paymob@hirepath.test — كلمة المرور Demo@1234');
      return db.end();
    })
    .catch((e) => { console.error(e); process.exit(1); });
}
