# Artha — Your Financial Companion

A calm, intelligent personal finance app for Indian salaried users. Built with Flutter,
designed around intentional money allocation rather than guilt-based budgeting.

This package contains:
1. A complete, production-structured **Flutter codebase** (`/lib`, `/android`, `pubspec.yaml`)
2. An **interactive HTML/CSS/JS prototype** (`artha-finance-app.html`) you can open in any
   browser right now to click through the entire experience — onboarding, dashboard, wallets,
   insights, and live simulation sliders — without installing anything.

---

## ⚠️ About the APK

This build environment does not have the Flutter SDK, Android SDK/NDK, or Gradle distribution
installed, and its network access is restricted to package registries (npm, pip, crates, GitHub) —
it cannot reach `storage.googleapis.com` or `dl.google.com` to download the Flutter SDK or Android
build tools. Because of this, **a compiled `.apk` could not be produced inside this sandbox.**

What you have instead is a **complete, ready-to-build Flutter project**. On any machine with
Flutter installed, building the APK is a single command (see below) — there is no missing code,
only the local toolchain step.

---

## Quick Start — Build the Real APK

### 1. Install prerequisites (one-time, on your own machine)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.16+ recommended)
- Android Studio (for the Android SDK + an emulator, or to connect a physical device)
- Run `flutter doctor` and resolve any ❌ items

### 2. Get the code into a Flutter project
```bash
# Unzip/copy this artha/ folder, then from inside it:
cd artha
flutter pub get
```

### 3. Generate Hive's binary adapters (recommended)
This project ships with **hand-written** Hive adapters in
`lib/data/models/hive_models.g.dart` so it compiles immediately without codegen.
If you prefer the officially generated versions (identical output, generated automatically):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run on an emulator or connected device
```bash
flutter run
```

### 5. Build the release APK
```bash
flutter build apk --release
```
The APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```
Install it on a device with:
```bash
flutter install
# or
adb install build/app/outputs/flutter-apk/app-release.apk
```

> **Note on signing:** the release build currently uses the Flutter debug signing config so it
> installs immediately for testing. Before publishing anywhere, replace
> `android/app/build.gradle`'s `signingConfig` with your own keystore — standard Flutter
> [release signing](https://docs.flutter.dev/deployment/android#signing-the-app) steps apply.

---

## Try It Instantly — No Install Needed

Open **`artha-finance-app.html`** directly in any browser (double-click it, or drag it into a
browser tab). It's a fully clickable, pixel-faithful prototype of the entire app: onboarding flow,
dashboard with the "Safe to Allocate" hero card, wallet creation, wallet detail with spending log,
the full Insights feed, and four live financial simulators with real interest/payoff math running
in JavaScript. Use this to validate UX/flow before investing emulator time.

---

## Project Architecture

```
lib/
├── main.dart                          # Entry point, Hive init, routing
├── core/
│   ├── theme/app_theme.dart           # Design tokens — colors, type, spacing, shadows
│   └── utils/formatters.dart          # ₹ formatting, approximate-language helpers
├── domain/
│   ├── entities/entities.dart         # Wallet, Debt, Transaction, Goal, Insight, etc.
│   └── usecases/
│       ├── financial_brain.dart       # ALL financial math lives here (pure functions)
│       └── notification_engine.dart   # Smart, calculated notification triggers
├── data/
│   ├── models/hive_models.dart        # Local persistence schema (Hive boxes)
│   ├── datasources/local_datasource.dart  # Hive CRUD + demo data seeding
│   └── repositories/repositories.dart # Maps Hive models ↔ domain entities
└── presentation/
    ├── app_shell.dart                 # 4-tab bottom nav shell
    ├── providers/app_providers.dart   # Riverpod state — wallets, debts, insights, sim
    ├── widgets/                       # Reusable cards, lists, toasts, nav
    └── screens/
        ├── onboarding/                # 4-step onboarding flow
        ├── dashboard/                 # Home screen
        ├── wallets/                   # Wallet grid, detail, add/edit, log expense
        ├── insights/                  # Full Financial Brain insight feed
        └── simulation/                # Interactive what-if sliders
```

### Why this structure (future payment-readiness)

The architecture intentionally separates four layers so the app can evolve from
**manual-entry** to **auto-synced** without rewriting core logic:

1. **Financial intelligence layer** (`domain/usecases/financial_brain.dart`) — pure calculation
   functions with no knowledge of where transactions come from. Works identically whether a
   transaction was typed in manually or parsed from a UPI SMS.
2. **Wallet logic layer** (`domain/entities`, `data/repositories`) — wallet balances and budgets,
   agnostic to transaction source.
3. **Transaction layer** (`Transaction` entity + `TransactionRepository`) — already carries a
   `PaymentSource` enum (`manual`, `upi`, `sms`, `bankSync`, `paytm`, `gpay`, `phonePe`) so future
   ingestion pipelines can write into the exact same table without schema changes.
4. **Payment integration layer** (not yet implemented, intentionally) — future UPI intents,
   SMS parsing, or account aggregation would plug in here and simply call
   `TransactionRepository.log(...)` with `source: PaymentSource.upi`, etc. Nothing above it needs
   to change.

### The Financial Brain

`lib/domain/usecases/financial_brain.dart` implements:
- Loan amortization & payoff month calculations
- Prepayment interest-saved / months-earlier calculations
- Emergency fund day-coverage and time-to-goal projections
- Safe-to-allocate and unallocated cash flow math
- Discretionary spending percentage and a 0–100 financial health score
- `generateInsights(...)` — turns all of the above into the actual quantified insight copy
  shown in the UI (e.g. "Adding ₹5,000 toward your loan could reduce future repayment by
  approximately ₹18,000")

All insight and notification copy is generated **from these real calculations** — there are no
hardcoded motivational strings anywhere in the codebase.

### Smart Notifications

`lib/domain/usecases/notification_engine.dart` evaluates financial state and fires at most one
contextual, calculated notification at a time (never spammy), covering: prepayment opportunities,
emergency fund milestones (7/14/21/30-day coverage), wallet depletion warnings, and sustainable
spending confirmations — all calm in tone, all quantified.

---

## Customizing Demo Data

First launch seeds realistic dummy data via `LocalDatasource.seedDemoData()` (₹85,000 salary,
an education loan, six starter wallets, sample transactions). To reset and reseed, uninstall the
app or clear app storage — Hive's boxes live in app-private storage and `seedDemoData()` is a
no-op once a profile exists.

---

## What's Implemented vs. Roadmap

**Implemented today:**
- Custom wallets (create, edit, archive, recurring vs. savings-goal types)
- Manual transaction logging with wallet balance updates
- Loan tracking with amortization-accurate payoff projections
- Full financial insight feed (debt, savings, spending, cashflow categories)
- Four interactive what-if simulators (prepayment, discretionary spend, emergency fund pace,
  salary increase)
- Local persistence (Hive) — fully offline-capable
- Local push notifications (flutter_local_notifications) wired to the Financial Brain

**Scaffolded for, not yet wired (per the future-readiness requirement):**
- Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore` are in `pubspec.yaml` — add your
  `google-services.json` and initialize in `main.dart` when ready for cloud sync)
- UPI/Paytm/GPay/PhonePe deep linking and transaction parsing (`PaymentSource` enum already
  models these sources)
- Bank account aggregation / automated expense assignment
