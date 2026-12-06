const notFound = (req, res) =>
  res.status(404).json({ success: false, message: `المسار غير موجود: ${req.method} ${req.originalUrl}` });

// eslint-disable-next-line no-unused-vars
const errorHandler = (err, req, res, next) => {
  if (err.type === 'entity.parse.failed')
    return res.status(400).json({ success: false, message: 'صيغة JSON غير صحيحة' });
  const status = err.status || 500;
  if (status === 500) console.error('Server error:', err);
  res.status(status).json({
    success: false,
    message: status === 500 ? 'حدث خطأ في السيرفر' : err.message,
    ...(err.errors ? { errors: err.errors } : {}),
  });
};

module.exports = { notFound, errorHandler };
