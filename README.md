# Shagunly

Wedding wishlist app: couples create a wishlist with budgets; guests open a shared link or QR and contribute any amount toward an item (payments mocked for now).

## Setup Firebase (required for shared backend)

Credentials are **not** in this repo. Generate them locally:

```bash
npm install -g firebase-tools   # if needed
dart pub global activate flutterfire_cli
firebase login
cp .firebaserc.example .firebaserc   # set your project id
flutterfire configure               # writes lib/firebase_options.dart (gitignored)
firebase deploy --only firestore:rules
```

Enable **Authentication → Email/Password** in the Firebase console.

## Run

```bash
flutter pub get
flutter run -d chrome
```

Firebase is used automatically when `lib/firebase_options.dart` is configured.

Flow:
1. Sign up → create wishlist → add items  
2. Open **Share** for link + QR  
3. Guest opens `/w/{slug}`, picks an item, pays (mock), optionally anonymous  

### Local mock (no Firebase)

```bash
flutter run -d chrome --dart-define=USE_LOCAL=true
```

## Deploy (Firebase Hosting)

```bash
flutter build web
firebase deploy --only hosting
```

Live URL (default): `https://shagunly-19ad5.web.app`  
Also: `https://shagunly-19ad5.firebaseapp.com`

Guest links look like `/w/{slug}` on that host. After first deploy, confirm the Hosting domain is listed under **Authentication → Settings → Authorized domains**.

## Stack

- Flutter Web, `go_router`, `signals` / `signals_flutter`
- Firebase Auth + Cloud Firestore (local mock available)
- Yellow/black seed theme (design polish later)
- Mock payments (`MockPaymentService`) — Razorpay/UPI later
