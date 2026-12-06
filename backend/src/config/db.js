const mysql = require('mysql2/promise');
require('dotenv').config();

// SSL: مفعّل افتراضياً كما كان في مشروعك. لو سيرفر MySQL المحلي مش بيدعمه حط DB_SSL=false في .env
const useSsl = String(process.env.DB_SSL || 'true').toLowerCase() !== 'false';

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,

  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  charset: 'utf8mb4',

  ...(useSsl ? { ssl: { rejectUnauthorized: false } } : {}),
});

module.exports = pool;
