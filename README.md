# Plantlets

Vegetable ordering management app built with Flutter and Firebase. The project has two modules:

- **Store panel** — Admin manages vegetables, shops, and orders
- **Shop panel** — Shops browse stock, add items to cart, place orders, and track order status

## Setup Instructions

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Android Studio or VS Code with Flutter/Dart extensions
- A physical device or emulator (Android / iOS)
- Node.js (for Firebase CLI)
- A Google account with access to the Firebase project

Check your environment:

```bash
flutter doctor
```

### 1. Clone and install dependencies

```bash
git clone <repository-url>
cd veggie_order_app
flutter pub get
```

### 2. Run the app

```bash
flutter run
```

On first launch, choose **Store Panel** or **Shop Panel** from the role selection screen.

### 3. Build release APK (Android)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### 4. App usage

**Store (admin)**

1. Log in with a store admin account created in Firebase Authentication
2. Manage vegetables, shops, and orders from the bottom navigation
3. Approve, reject, or mark orders as completed

**Shop (user)**

1. Log in with shop credentials created by the store admin
2. Browse vegetables, add items to cart, and confirm the order
3. View order history and cancel pending orders from My Orders

---

## Firebase Configuration Steps

Firebase project: **[veggieorderapp](https://console.firebase.google.com/u/0/project/veggieorderapp/overview)**

### Step 1 — Enable Firebase services

In [Firebase Console](https://console.firebase.google.com/):

1. **Authentication** → Sign-in method → enable **Email/Password**
2. **Firestore Database** → Create database (start in test mode for development)

### Step 2 — Link Flutter app with FlutterFire CLI

Install tools (one-time):

```bash
dart pub global activate flutterfire_cli
npm install -g firebase-tools
firebase login
```

From the project root:

```bash
flutterfire configure --project=veggieorderapp
```

Select **Android** (and iOS if needed). This generates:

- `lib/firebase_options.dart` — platform Firebase config (local only, not committed to Git)
- `android/app/google-services.json` — Android Firebase config (local only, not committed to Git)

> **GitHub secret scanning alert?**  
> If GitHub emails you about Google API keys in `firebase_options.dart`, that file was pushed to a public repo. Firebase client API keys are not server passwords, but you should still:
> 1. **Restrict keys** — [Google Cloud Console](https://console.cloud.google.com/apis/credentials) → select each API key → Application restrictions → Android app (package `com.example.veggie_order_app`) / HTTP referrers as needed
> 2. **Remove from GitHub** — run the commands below, then push again
> 3. **Keep Firestore rules** — only authenticated users can read/write (`firestore.rules`)

```bash
git rm --cached lib/firebase_options.dart
git rm --cached android/app/google-services.json
git commit -m "Stop tracking Firebase config files"
git push
```

Clone the repo on a new machine, then run `flutterfire configure` to regenerate those files locally.

### Step 3 — Deploy Firestore security rules

Development rules are in `firestore.rules` at the project root. Deploy with:

```bash
firebase deploy --only firestore:rules
```

Current rules allow read/write for any authenticated user. Update before production.

### Step 4 — Create Firestore composite index (if prompted)

When shop users open **My Orders**, Firebase may ask for an index on:

| Collection | Field 1   | Field 2    |
|------------|-----------|------------|
| `orders`   | `shopId` ↑ | `createdAt` ↓ |

Use the link in the Firebase console error message to create it automatically.

### Step 5 — Create accounts

**Store admin**

Create the admin user in Firebase Console → Authentication → Add user, or use the credentials below if already set up:

| Field    | Value             |
|----------|-------------------|
| Email    | `admin@store.com` |
| Password | `admin123`        |

1. Open the app → **Store Panel** → log in with the credentials above
2. On first login, the app creates the `users` document in Firestore with role `store`

**Shop users**

1. Log in as store admin → **Shops** → Add shop
2. The app creates the Firebase Auth account and Firestore `shops` document
3. Shops log in via **Shop Panel** with those credentials

### Firestore collections

| Collection    | Purpose |
|---------------|---------|
| `users`       | Auth user profile — email, role, shopId |
| `vegetables`  | Product catalog — name, price, unit, stock, status |
| `shops`       | Registered shops — name, owner, contact, address, status |
| `orders`      | Orders — shopId, items, total, status, timestamps |

---

## Folder Structure Explanation

The project follows a layered structure: UI talks to providers, providers talk to repositories, repositories talk to Firebase/local storage.

```
lib/
├── main.dart                    # App entry, providers, MaterialApp
├── firebase_options.dart        # Generated Firebase platform config
│
├── core/                        # Shared code used across the app
│   ├── constants/               # App name, enums, asset paths, Firestore keys
│   ├── di/
│   │   └── service_locator.dart # Wires repositories and creates providers
│   ├── theme/                   # App, store, and shop color themes
│   ├── utils/                   # Validators, date formatting, email helpers
│   └── widgets/                 # Reusable UI — login form, loaders, errors
│
├── domain/                      # Business contracts (no Firebase imports)
│   ├── entities/                # User, Vegetable, Shop, Order models
│   └── repositories/            # Abstract repository interfaces
│
├── data/                        # Firebase and local persistence
│   ├── datasources/
│   │   ├── firebase_auth_datasource.dart
│   │   ├── firestore_datasource.dart
│   │   └── local_storage_datasource.dart   # SharedPreferences session
│   ├── models/                  # Firestore serialization (to/from JSON)
│   └── repositories/            # Repository implementations
│
└── presentation/                # UI and state
    ├── providers/               # ChangeNotifier — auth, vegetable, shop, order
    └── screens/
        ├── common/              # Splash, role selection
        ├── store/               # Admin — dashboard, vegetables, shops, orders
        │   └── widgets/         # Store header, bottom nav, order cards
        └── shop/                # Shop — home, cart, orders, profile
            └── widgets/         # Shop header, order placed sheet

assets/
├── .gitkeep                     # Keeps assets folder in Git when empty
└── images/
    ├── .gitkeep                 # Essential — preserves images folder in version control
    └── *.png                    # Store/shop icons, splash logo
```

### Essential files

| File | Purpose |
|------|---------|
| `assets/.gitkeep` | Ensures the `assets/` directory is tracked by Git |
| `assets/images/.gitkeep` | Ensures the `assets/images/` directory is tracked by Git (required even when images are added later) |
| `lib/firebase_options.dart.example` | Template — run `flutterfire configure` to generate real `firebase_options.dart` locally |
| `lib/firebase_options.dart` | Generated locally (gitignored — never push to public GitHub) |
| `android/app/google-services.json` | Generated locally (gitignored) |
| `firestore.rules` | Firestore security rules |

**Data flow example (place order)**

1. `shop_previous_order_screen.dart` calls `OrderProvider.placeOrder()`
2. `OrderProvider` calls `OrderRepository` (domain interface)
3. `OrderRepositoryImpl` writes to Firestore via `FirestoreDataSource`
4. Store orders screen listens to the same collection and updates in real time

---

## Figma Design

- [Shop prototype](https://www.figma.com/proto/l7tySlLWPLI8fqfEg9jHwx/App-Development-Task?starting-point-node-id=1%3A1816)
- [Store prototype](https://www.figma.com/proto/l7tySlLWPLI8fqfEg9jHwx/App-Development-Task?starting-point-node-id=1%3A3051)

## Tech Stack

| Technology        | Use |
|-------------------|-----|
| Flutter           | UI |
| Firebase Auth     | Email/password login |
| Cloud Firestore   | Database |
| Provider          | State management |
| SharedPreferences | Session persistence |
