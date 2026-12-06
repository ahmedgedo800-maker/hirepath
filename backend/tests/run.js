// مشغّل الاختبارات: يحوّل mysql2 إلى قاعدة SQLite مؤقتة في الذاكرة
// عشان الاختبارات ما تلمسش قاعدة بياناتك الحقيقية أبداً.
// (يحتاج Node 22.13 أو أحدث لأنه يستخدم node:sqlite)
const Module = require('module');
const path = require('path');

const shims = path.join(__dirname, 'shims', 'node_modules');
process.env.NODE_PATH = shims; // بدائل احتياطية فقط لو المكتبة الحقيقية غير منصّبة
Module._initPaths();

const originalLoad = Module._load;
Module._load = function (request, parent, isMain) {
  if (request === 'mysql2/promise') {
    return originalLoad.call(this, path.join(shims, 'mysql2', 'promise.js'), parent, isMain);
  }
  return originalLoad.apply(this, arguments);
};

require('./api.test.js');
