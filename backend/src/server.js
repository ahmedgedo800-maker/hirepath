require('dotenv').config();

if (!process.env.JWT_SECRET) {
  console.error('JWT_SECRET مفقود في ملف .env — أضف سطر JWT_SECRET=<نص عشوائي طويل>');
  process.exit(1);
}

const app = require('./app');
const db = require('./config/db');
const { startScheduler } = require('./utils/scheduler');
const PORT = process.env.PORT || 5000;

// 0.0.0.0 عشان الموبايل / الـ emulator يقدر يوصل للسيرفر
app.listen(PORT, '0.0.0.0', () => {
  console.log(`HirePath API running on port ${PORT}`);
  startScheduler(db); // تذكيرات المقابلات والإنهاء التلقائي
});
