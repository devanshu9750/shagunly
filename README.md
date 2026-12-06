# Shagunly

Wedding wishlist app: couples create a wishlist with budgets; guests open a shared link or QR and contribute any amount toward an item (payments mocked in Phase 1).

## Run (Phase 1 — local mock backend)

No Firebase project required. Data persists in the browser via `shared_preferences`.

```bash
flutter pub get
flutter run -d chrome
```

Flow:
1. Sign up → create wishlist → add items  
2. Open **Share** for link + QR  
3. Guest opens `/w/{slug}`, picks an item, pays (mock), optionally anonymous  

## Firebase (optional)

1. Install FlutterFire CLI and run `flutterfire configure` (overwrites `lib/firebase_options.dart`)  
2. Deploy rules from `firestore.rules`  
3. Enable Email/Password auth in Firebase Console  
4. Run:

```bash
flutter run -d chrome --dart-define=USE_FIREBASE=true
```

## Stack

- Flutter Web, `go_router`, `signals` / `signals_flutter`
- Yellow/black seed theme (design polish later)
- Mock payments (`MockPaymentService`) — Razorpay/UPI later
