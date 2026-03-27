module.exports = async function handler(req, res) {
  console.log('[API] /api/health hit', {
    method: req.method,
    url: req.url,
    timestamp: new Date().toISOString(),
  });
  res.status(200).json({
    ok: true,
    service: 'garage-hub-backend',
  });
};
