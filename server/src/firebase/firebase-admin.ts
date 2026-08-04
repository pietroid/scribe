import { getApps, initializeApp, applicationDefault } from 'firebase-admin/app';

export function initializeFirebaseAdmin() {
  if (getApps().length > 0) {
    return;
  }

  // Use Application Default Credentials (ADC). This keeps the backend from
  // depending on .env files and makes the active service account explicit:
  //
  //   Local development: point GOOGLE_APPLICATION_CREDENTIALS to a service
  //   account key file, e.g. the dev account for the dev Firebase project.
  //
  //   Cloud Run: attach the service account to the Cloud Run revision
  //   (dev service account for dev, prod service account for prod). The Admin
  //   SDK automatically picks up the workload identity.
  //
  //   Optional: set FIREBASE_PROJECT_ID to force a specific Firebase project
  //   when ADC cannot infer one (e.g. some local gcloud credentials).
  const options = process.env.FIREBASE_PROJECT_ID
    ? {
        projectId: process.env.FIREBASE_PROJECT_ID,
        credential: applicationDefault(),
      }
    : { credential: applicationDefault() };

  initializeApp(options);
}
