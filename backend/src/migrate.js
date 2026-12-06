// تجهيز قاعدة البيانات: node src/migrate.js   (أو: npm run migrate)
// - ينشئ الجداول الناقصة (آمن: CREATE TABLE IF NOT EXISTS)
// - يضيف الأعمدة الناقصة في الجداول القديمة (users / company_profiles)
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const db = require('./config/db');
const { backfillNotifications } = require('./utils/backfillNotifications');

const EXTRA_COLUMNS = {
  users: {
    phone: 'VARCHAR(40) NULL',
    role: "VARCHAR(20) NOT NULL DEFAULT 'seeker'",
    created_at: 'DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP',
  },
  interviews: {
    meeting_link: 'VARCHAR(500) NULL',
    reminded_day: 'TINYINT NOT NULL DEFAULT 0',
    reminded_hour: 'TINYINT NOT NULL DEFAULT 0',
  },
  company_profiles: {
    industry: 'VARCHAR(120) NULL',
    address: 'VARCHAR(255) NULL',
    commercial_register_number: 'VARCHAR(80) NULL',
    tech_center: 'VARCHAR(190) NULL',
    about: 'TEXT NULL',
    website: 'VARCHAR(255) NULL',
    verification_status: "VARCHAR(20) NOT NULL DEFAULT 'pending'",
  },
};

async function columnExists(table, column) {
  const [rows] = await db.query(
    `SELECT 1 FROM information_schema.columns
     WHERE table_schema = DATABASE() AND table_name = ? AND column_name = ?`,
    [table, column]
  );
  return rows.length > 0;
}

async function main() {
  // نوع users.id الحالي (لو الجدول موجود) عشان المفاتيح الأجنبية تتطابق معه
  let idType = 'INT';
  const [t] = await db.query(
    `SELECT column_type FROM information_schema.columns
     WHERE table_schema = DATABASE() AND table_name = 'users' AND column_name = 'id'`
  );
  if (t.length) idType = String(t[0].column_type || t[0].COLUMN_TYPE).toUpperCase();

  const raw = fs.readFileSync(path.join(__dirname, '../database/schema.sql'), 'utf8');
  const statements = raw
    .replace(/--.*$/gm, '')
    .split(';')
    .map((s) => s.trim())
    .filter(Boolean)
    .map((s) => s.replace(/\b(user_id|company_id|seeker_id) INT\b/g, `$1 ${idType}`));

  for (const sql of statements) await db.query(sql);
  console.log(`✔ الجداول جاهزة (${statements.length} statement)`);

  for (const [table, cols] of Object.entries(EXTRA_COLUMNS)) {
    for (const [col, ddl] of Object.entries(cols)) {
      if (!(await columnExists(table, col))) {
        await db.query(`ALTER TABLE ${table} ADD COLUMN ${col} ${ddl}`);
        console.log(`＋ أضفت العمود ${table}.${col}`);
      }
    }
  }
  const added = await backfillNotifications(db);
  if (added) console.log(`＋ أضفت إشعار ترحيب لـ ${added} مستخدم`);
  console.log('✔ Migration تمت بنجاح');
  await db.end();
}

main().catch((e) => {
  console.error('✘ فشل الـ migration:', e.message);
  process.exit(1);
});
