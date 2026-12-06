# HirePath

منصة توظيف تربط **الباحثين عن عمل** بـ **الشركات**: بحث عن وظائف مع نسبة توافق حسب المهارات، تقديم، إشعارات، وحجز مقابلات برابط اجتماع وتذكيرات تلقائية.

- **التطبيق:** Flutter (`lib/`)
- **الـ API:** Node.js + Express + MySQL (`backend/`)

## التشغيل السريع

### 1) الـ Backend
```bash
cd backend
npm install
cp .env.example .env      # ثم عدّل بيانات قاعدة البيانات و JWT_SECRET
npm run migrate           # إنشاء الجداول
npm run seed              # (اختياري) بيانات تجريبية
npm run dev               # http://localhost:5000
npm test                  # اختبارات آلية (تحتاج Node 22.13+)
```

### 2) التطبيق
```bash
flutter pub get
flutter run -d chrome
# موبايل حقيقي:
flutter run --dart-define=API_URL=http://<IP-جهازك>:5000/api
```

### حسابات تجريبية (بعد `npm run seed`)
| النوع | الإيميل | كلمة المرور |
|---|---|---|
| باحث | `demo.seeker@hirepath.test` | `Demo@1234` |
| شركة | `demo.paymob@hirepath.test` | `Demo@1234` |

## ملاحظات
- لا ترفع ملف `backend/.env` (محمي في `.gitignore`).
- التفاصيل الكاملة وقائمة الـ endpoints: `RUN_GUIDE_AR.md`.
