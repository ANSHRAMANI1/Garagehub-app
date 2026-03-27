# Garage Hub Backend

Small Node.js backend for sending Firebase Cloud Messaging notifications through the latest HTTP v1 API using a Firebase service account.

## Folder Structure

- `api/send-notification.js`: Vercel serverless endpoint for push notifications
- `api/health.js`: simple health check
- `lib/fcm-http-v1.js`: Google OAuth token + FCM HTTP v1 sender
- `credentials/service-account.placeholder.json`: template for your Firebase service account

## Setup

1. Go to `backend/credentials/`
2. Copy `service-account.placeholder.json`
3. Rename the copy to `service-account.json`
4. Paste your real Firebase service account JSON into that file
5. Run `npm install` inside `backend/`

Optional env vars:

- `GOOGLE_APPLICATION_CREDENTIALS=./credentials/service-account.json`
- `FIREBASE_PROJECT_ID=your-firebase-project-id`
- `BACKEND_API_KEY=your-shared-secret`

## Local Run

```bash
cd backend
npm install
vercel dev
```

## Deploy To Vercel

1. Create a new Vercel project from the `backend/` folder
2. Upload or add the same service account JSON in your deployment workflow
3. Set env vars in Vercel if needed:
   - `GOOGLE_APPLICATION_CREDENTIALS=./credentials/service-account.json`
   - `FIREBASE_PROJECT_ID=your-firebase-project-id`
   - `BACKEND_API_KEY=your-shared-secret`

If you do not want to commit the real JSON file, keep using the placeholder in git and add the real file only in deployment/local machine.

## Request Example

POST `/api/send-notification`

```json
{
  "token": "fcm_device_token_here",
  "title": "Job Card Updated",
  "body": "JC-12345 has moved to Work In Progress",
  "data": {
    "type": "job_card_status_changed",
    "referenceId": "job_card_doc_id",
    "referenceType": "job_card"
  }
}
```

Multicast example:

```json
{
  "tokens": ["token_1", "token_2"],
  "title": "New Job Card",
  "body": "A new job card has been assigned",
  "data": {
    "type": "job_card_created"
  }
}
```
