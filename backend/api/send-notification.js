const { sendMessage, sendMulticast } = require('../lib/fcm-http-v1');

const DEFAULT_BACKEND_API_KEY = 'garagehub_shared_secret_2026';

module.exports = async function handler(req, res) {
  applyCors(req, res);

  console.log('[API] /api/send-notification hit', {
    method: req.method,
    url: req.url,
    hasBody: !!req.body,
    body: sanitizeBody(req.body),
    headers: sanitizeHeaders(req.headers),
  });

  if (req.method === 'OPTIONS') {
    console.log('[API] Responding to CORS preflight request');
    return res.status(204).end();
  }

  if (req.method !== 'POST') {
    console.log('[API] Rejecting request because method is not POST');
    res.setHeader('Allow', 'POST, OPTIONS');
    return res.status(405).json({ ok: false, error: 'Method not allowed' });
  }

  try {
    const configuredApiKey =
      process.env.BACKEND_API_KEY || DEFAULT_BACKEND_API_KEY;
    console.log('[API] API key protection', {
      enabled: !!configuredApiKey,
    });
    if (configuredApiKey) {
      const providedApiKey =
        req.headers['x-api-key'] ||
        req.headers['X-API-Key'] ||
        req.body?.apiKey;
      console.log('[API] Validating API key', {
        provided: maskValue(providedApiKey),
        expected: maskValue(configuredApiKey),
      });
      if (providedApiKey !== configuredApiKey) {
        console.log('[API] Unauthorized request');
        return res.status(401).json({ ok: false, error: 'Unauthorized' });
      }
    }

    const {
      token,
      tokens,
      title,
      body,
      data,
    } = req.body || {};

    console.log('[API] Parsed request body', {
      token: maskToken(token),
      tokens: Array.isArray(tokens) ? tokens.map(maskToken) : [],
      title,
      body,
      data,
    });

    if ((!token || !String(token).trim()) && (!Array.isArray(tokens) || tokens.length === 0)) {
      console.log('[API] Validation failed: token/tokens missing');
      return res.status(400).json({
        ok: false,
        error: 'Provide either token or tokens in request body.',
      });
    }

    if (!title || !String(title).trim()) {
      console.log('[API] Validation failed: title missing');
      return res.status(400).json({
        ok: false,
        error: 'title is required.',
      });
    }

    if (!body || !String(body).trim()) {
      console.log('[API] Validation failed: body missing');
      return res.status(400).json({
        ok: false,
        error: 'body is required.',
      });
    }

    console.log('[API] Dispatching notification request');
    const result = Array.isArray(tokens) && tokens.length > 0
      ? await sendMulticast({
          tokens,
          title: String(title),
          body: String(body),
          data: data || {},
        })
      : await sendMessage({
          token: String(token),
          title: String(title),
          body: String(body),
          data: data || {},
        });

    console.log('[API] Notification request completed successfully', result);
    return res.status(200).json({
      ok: true,
      result,
    });
  } catch (error) {
    console.log('[API] Notification request failed', {
      message: error?.message,
      stack: error?.stack,
    });
    return res.status(500).json({
      ok: false,
      error: error?.message || 'Failed to send notification.',
    });
  }
};

function sanitizeBody(body) {
  if (!body || typeof body !== 'object') {
    return body;
  }

  return {
    ...body,
    token: maskToken(body.token),
    tokens: Array.isArray(body.tokens) ? body.tokens.map(maskToken) : body.tokens,
    apiKey: body.apiKey ? maskValue(body.apiKey) : undefined,
  };
}

function sanitizeHeaders(headers) {
  return {
    host: headers?.host,
    'user-agent': headers?.['user-agent'],
    'content-type': headers?.['content-type'],
    'x-api-key': headers?.['x-api-key'] ? maskValue(headers['x-api-key']) : undefined,
  };
}

function maskToken(token) {
  const value = `${token || ''}`;
  if (value.length <= 12) {
    return value;
  }
  return `${value.slice(0, 8)}...${value.slice(-4)}`;
}

function maskValue(value) {
  const text = `${value || ''}`;
  if (text.length <= 10) {
    return text;
  }
  return `${text.slice(0, 4)}...${text.slice(-4)}`;
}

function applyCors(req, res) {
  const origin = req.headers?.origin || '*';
  res.setHeader('Access-Control-Allow-Origin', origin);
  res.setHeader('Vary', 'Origin');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader(
    'Access-Control-Allow-Headers',
    'Content-Type, X-API-Key, x-api-key',
  );
  res.setHeader('Access-Control-Max-Age', '86400');
}
