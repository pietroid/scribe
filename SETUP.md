# Project Setup

# 1. Package and App Name

- Replace all instances of `com.atomicostudio.template` with your package name.
- Replace `"Atomico Studio Template"` with your app name.

# 2. Icon and Splash Screen

- Replace the icon in `assets/launch_icon/icon.png` with your app icon.
- Run `dart run flutter_launcher_icons` to generate the app icons for Android and iOS.
- Run `dart run flutter_native_splash:create` to generate the splash screen for Android and iOS.

# 3. Firebase

This template is pre-wired for **production** and **development** Firebase flavors.
The existing Firebase project `atomico-studio-template` is the production project.
Create a separate Firebase project for development and run the commands below.

## 3.1. Firebase Project

- Create a Firebase project for each flavor (Prod, Dev). Usually prod is a regular name and dev is appended with `-dev` (e.g. `myapp` and `myapp-dev`).
- The production project for this template is `atomico-studio-template`.

## 3.2. Firestore Database

- Create a [Cloud Firestore database](https://firebase.google.com/docs/firestore/quickstart#create) in **Native mode** for each Firebase project.
- Firestore is accessed from the **backend only** in this template. The Flutter app talks to the NestJS API, which reads and writes Firestore documents.
- Start in **test mode** for local development, then lock down with [Security Rules](https://firebase.google.com/docs/firestore/security/get-started) before shipping.

## 3.3. Firebase Auth

- Enable [Firebase Auth](https://firebase.google.com/docs/auth) and turn on the **Google** sign-in provider in both projects.

## 3.4. Google Sign-In Setup

The app uses the [`google_sign_in`](https://pub.dev/packages/google_sign_in) plugin.

### Android / Web Client ID

1. **Web Client ID**: In the [Google Cloud Credentials page](https://console.cloud.google.com/apis/credentials), open each Firebase project, find the **Web client** OAuth 2.0 Client ID, and copy its Client ID.
2. Paste the Client ID into:
   - `env/development.json` for the dev project.
   - `env/production.json` for the prod project.
3. **Authorized origins**: In the same Web client settings, add:
   - `http://localhost:7357` for local development.
   - Your production domain(s), e.g. `https://yourproject.firebaseapp.com`.
4. **People API**: Enable the [People API](https://console.cloud.google.com/apis/library/people.googleapis.com) in both projects. `google_sign_in` uses it to fetch the user's profile.

### iOS URL Schemes

On iOS, `google_sign_in` uses the native **iOS client ID** from `GoogleService-Info.plist` (not the web client ID). The app registers the reversed iOS client IDs as URL schemes in the shared `ios/Runner/Info.plist`.

After running `./update_firebase_config.sh`, verify that the following entries in `ios/Runner/Info.plist` still match the `REVERSED_CLIENT_ID` values in:

- `ios/Runner/GoogleService-Info-Development.plist`
- `ios/Runner/GoogleService-Info.plist`

If the client IDs change, update the `CFBundleURLSchemes` entries in `ios/Runner/Info.plist` accordingly.

## 3.5. Firebase Auth - SHA-1 For Android

- Follow https://developers.google.com/android/guides/client-auth to extract the SHA-1 fingerprint for your debug and release keystores.
- Add the SHA-1 fingerprints to both Firebase projects (Prod and Dev) in the Android app settings. This is required for Google Sign-In to work on Android.

## 3.6. Install CLI tools

- Install the [Firebase CLI](https://firebase.google.com/docs/cli#setup_update_cli)
- Activate the FlutterFire CLI:

  ```bash
  dart pub global activate flutterfire_cli
  ```

- Login to Firebase:

  ```bash
  firebase login
  ```

## 3.7. Automatic configuration

Run the helper script. Change the PROD_PROJECT_ID based on your Firebase Project ID.

```bash
./update_firebase_config.sh
```

This will generate:

- `lib/firebase_options_production.dart`
- `lib/firebase_options_development.dart`
- `android/app/src/production/google-services.json`
- `android/app/src/development/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `ios/Runner/GoogleService-Info-Development.plist`

## 3.8. Re-downloading configs later

Whenever you add a new app to a Firebase project or rotate keys, just re-run:

```bash
./update_firebase_config.sh
```

# 4. Backend API

The Flutter app communicates with the NestJS backend via the `api_client` package.

## 4.1. API Base URL

The backend URL is read from the environment files:

- `env/development.json` — dev backend URL
- `env/development.local.json` — local backend URL (`http://localhost:3000`)
- `env/production.json` — production backend URL

Update the `API_BASE_URL` value in each file to match your deployed backend.

Use the VS Code launch targets to run the app with the correct environment file:

- **App - Development** uses `env/development.json`
- **App - Local Development** uses `env/development.local.json` (pointing to `localhost:3000`)
- **App - Production** uses `env/production.json`

## 4.2. Backend Service Accounts

The backend uses the Firebase Admin SDK to verify tokens and write to Firestore.
Instead of storing credentials in `.env`, the backend uses the **service account
identity** directly.

### Dev vs Prod separation

Create a dedicated service account for **each** environment:

| Environment | Firebase project | Cloud Run service account |
|-------------|------------------|---------------------------|
| Dev | `atomico-studio-template-dev` | `atomico-backend@atomico-studio-template-dev.iam.gserviceaccount.com` |
| Prod | `atomico-studio-template` | `atomico-backend@atomico-studio-template.iam.gserviceaccount.com` |

Each account must have these roles on its own Firebase project:

- `Firebase Admin SDK Administrator Service Agent`
- `Cloud Datastore User` (for Firestore)

### Running locally

1. In the Firebase console, go to **Project Settings > Service Accounts**.
2. Generate a private key for the **dev** service account and download the JSON.
3. Save it somewhere outside the repo (e.g. `~/.keys/atomico-backend-dev.json`).
4. Point `GOOGLE_APPLICATION_CREDENTIALS` to that file:

   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS="$HOME/.keys/atomico-backend-dev.json"
   ```

The backend will pick the service account automatically via Application Default
Credentials. No `.env` file is required.

### Run the backend locally

Environment files are used only for the HTTP port:

- `.env.development` → `PORT=3000` (loaded by `npm run start:dev`)
- `.env.production` → `PORT=8080` (loaded by `npm run start:prod`)
- `.env.local` / `.env` → optional local overrides (gitignored)

```bash
cd server
npm install
npm run start:dev
```

The Flutter app will call `POST /users/signup` after a successful sign-in to create the user record in Firestore.

## 4.3. Deploy to Cloud Run

The backend includes a `Dockerfile` configured for Cloud Run.

### Deploy dev

```bash
cd server
npm run deploy:dev
```

### Deploy prod

```bash
cd server
npm run deploy:prod
```

Each command deploys to its own Firebase project and Cloud Run service, using
the service account attached to that Cloud Run revision:

| Environment | Cloud Run service | Firebase project | Service account |
|-------------|-------------------|------------------|-----------------|
| Dev | `atomico-backend-dev` | `atomico-studio-template-dev` | `atomico-backend@atomico-studio-template-dev.iam.gserviceaccount.com` |
| Prod | `atomico-backend` | `atomico-studio-template` | `atomico-backend@atomico-studio-template.iam.gserviceaccount.com` |

### Override defaults

You can override the defaults via environment variables:

```bash
export GOOGLE_CLOUD_REGION=europe-west1
export GOOGLE_CLOUD_PROJECT=my-custom-project
export BACKEND_SERVICE_NAME=my-custom-service
export BACKEND_SERVICE_ACCOUNT=my-custom-sa@my-project.iam.gserviceaccount.com

npm run deploy:dev
```

### Cloud Run service account

When deploying, the script uses `--service-account` to attach the dedicated
service account to the Cloud Run revision. No secrets are stored in the container
or in `.env`: the Admin SDK uses the workload identity automatically.

### Update the app

After deploying, the script prints the service URL. Update the matching app env
file:

- `app/env/development.json` for the dev backend
- `app/env/production.json` for the production backend

```json
{
  "API_BASE_URL": "https://atomico-backend-xxxxxxxxxx-region.run.app"
}
```