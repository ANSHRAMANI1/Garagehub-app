const fs = require('node:fs');
const path = require('node:path');
const { GoogleAuth } = require('google-auth-library');

const FCM_SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

function getServiceAccountPath() {
  const resolvedPath = process.env.GOOGLE_APPLICATION_CREDENTIALS
    ? path.resolve(process.cwd(), process.env.GOOGLE_APPLICATION_CREDENTIALS)
    : path.resolve(process.cwd(), 'credentials/service-account.json');
  console.log('[FCM] Resolved service account path:', resolvedPath);
  return resolvedPath;
}

function loadServiceAccount() {
  const serviceAccountPath = getServiceAccountPath();
  console.log('[FCM] Checking service account file existence');
  if (!fs.existsSync(serviceAccountPath)) {
    throw new Error(
      `Service account JSON not found at ${serviceAccountPath}. ` +
          'Create backend/credentials/service-account.json from the placeholder first.',
    );
  }

  const credentials = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
  console.log('[FCM] Service account loaded', {
    projectId: credentials.project_id,
    clientEmail: maskEmail(credentials.client_email),
    privateKeyId: maskValue(credentials.private_key_id),
  });
  return credentials;
}

async function getAccessToken() {
  console.log('[FCM] Generating OAuth access token');
  const credentials = loadServiceAccount();
  const auth = new GoogleAuth({
    credentials,
    scopes: [FCM_SCOPE],
  });

  const client = await auth.getClient();
  const tokenResponse = await client.getAccessToken();
  const accessToken =
    typeof tokenResponse === 'string' ? tokenResponse : tokenResponse?.token;

  if (!accessToken) {
    throw new Error('Failed to generate Google OAuth access token for FCM.');
  }

  const projectId = process.env.FIREBASE_PROJECT_ID || credentials.project_id;
  console.log('[FCM] Access token generated successfully', {
    projectId,
    accessTokenPreview: maskValue(accessToken),
  });

  return {
    accessToken,
    projectId,
  };
}

async function sendMessage({ token, title, body, data = {} }) {
  console.log('[FCM] sendMessage called', {
    token: maskToken(token),
    title,
    body,
    data,
  });
  if (!token || !token.trim()) {
    throw new Error('FCM target token is required.');
  }

  const { accessToken, projectId } = await getAccessToken();
  if (!projectId) {
    throw new Error('Firebase project ID is missing.');
  }

  const url = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;
  const payload = {
    message: {
      token,
      notification: {
        title,
        body,
      },
      data: normalizeData(data),
      android: {
        priority: 'HIGH',
        notification: {
          sound: 'default',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
          },
        },
      },
    },
  };

  console.log('[FCM] Sending HTTP v1 request', {
    url,
    token: maskToken(token),
    payload,
  });

  const response = await fetch(
    url,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    },
  );

  const responseBody = await response.json().catch(() => ({}));
  console.log('[FCM] HTTP v1 response received', {
    status: response.status,
    ok: response.ok,
    body: responseBody,
  });
  if (!response.ok) {
    const errorMessage =
      responseBody?.error?.message ||
      `FCM HTTP v1 request failed with status ${response.status}`;
    throw new Error(errorMessage);
  }

  return responseBody;
}

async function sendMulticast({ tokens, title, body, data = {} }) {
  const uniqueTokens = [...new Set((tokens || []).map((token) => `${token}`.trim()).filter(Boolean))];
  console.log('[FCM] sendMulticast called', {
    requestedCount: Array.isArray(tokens) ? tokens.length : 0,
    uniqueCount: uniqueTokens.length,
    title,
    body,
    data,
    tokens: uniqueTokens.map(maskToken),
  });
  const results = await Promise.allSettled(
    uniqueTokens.map((token) => sendMessage({ token, title, body, data })),
  );

  const summary = {
    total: uniqueTokens.length,
    successCount: results.filter((result) => result.status === 'fulfilled').length,
    failureCount: results.filter((result) => result.status === 'rejected').length,
    results: results.map((result, index) => ({
      token: maskToken(uniqueTokens[index]),
      ok: result.status === 'fulfilled',
      response: result.status === 'fulfilled' ? result.value : undefined,
      error: result.status === 'rejected' ? result.reason?.message || 'Unknown error' : undefined,
    })),
  };
  console.log('[FCM] Multicast summary', summary);
  return summary;
}

function normalizeData(data) {
  const normalized = Object.fromEntries(
    Object.entries(data || {}).map(([key, value]) => [key, String(value ?? '')]),
  );
  console.log('[FCM] Normalized data payload', normalized);
  return normalized;
}

function maskToken(token) {
  const value = `${token || ''}`;
  if (value.length <= 12) {
    return value;
  }
  return `${value.slice(0, 8)}...${value.slice(-4)}`;
}

function maskEmail(email) {
  const value = `${email || ''}`;
  const [localPart = '', domain = ''] = value.split('@');
  if (!localPart || !domain) {
    return value;
  }
  return `${localPart.slice(0, 3)}***@${domain}`;
}

function maskValue(value) {
  const text = `${value || ''}`;
  if (text.length <= 10) {
    return text;
  }
  return `${text.slice(0, 4)}...${text.slice(-4)}`;
}

module.exports = {
  sendMessage,
  sendMulticast,
};
