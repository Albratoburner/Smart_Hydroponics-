# Smart Hydroponics

**Smart Hydroponics – Intelligent Solar-Powered Vertical Farming System**  
Flutter mobile control room for an ESP32-based vertical hydroponic tower.

**Repository:** <https://github.com/Albratoburner/Smart_Hydroponics->

> **Current build scope: Login + Homepage only.**  
> This is an offline demonstration build. It does **not** connect to Firebase, an ESP32, or any live hardware. Every sensor value on the homepage is simulated and clearly labelled **DEMO DATA**.

---

## What is implemented

| Area | Status |
|---|---|
| Branded splash / launch screen | ✅ Custom Android launch screen + app icon |
| Login screen | ✅ Local demo login, validation, password visibility, loading state, error banner, "Remember me", "Forgot password?" help dialog |
| Session management | ✅ Local session restore via `SharedPreferences` (email only; no password stored) |
| Homepage dashboard | ✅ Greeting, system health ring, 7 sensor cards, water pump summary, active alerts, ESP32 demo status, last updated time, pull-to-refresh |
| Demo data | ✅ 7 simulated sensors with status bands, trend chips, sparklines, and 2 warning alerts |
| Alerts | ✅ Summary card + detailed bottom sheet with recommended actions |
| Light / dark mode | ✅ Toggle on login and home, persisted locally |
| Logout | ✅ Account menu → confirmation dialog → returns to login |
| Responsive layout | ✅ Small phones → tablets → desktop / wide screens |
| Android + Linux desktop targets | ✅ Android APK plus a Linux desktop runner for fast previewing |
| Accessibility | ✅ Larger-text layouts checked at 1.3× scaling, contrast-tuned labels, merged "Remember me" semantics |
| Tests | ✅ 30 unit and widget tests, including overflow checks for 7 screen sizes in both themes |

### Not part of this build (by request)

Firebase Authentication, Firebase Realtime Database, ESP32 communication, pump control screen, full monitoring screen, analytics screen, settings screen, registration, push notifications, and bottom navigation for the remaining sections are **not implemented** in this build. The architecture leaves clear extension points for them.

---

## Demo account

```
Email:    demo@smarthydro.app
Password: hydro1234
```

Tap **Autofill** on the login screen to fill both fields in one tap.

These credentials belong to a local demo account only. They are not real secrets and are not connected to any server.

---

## Screenshots

| Login (mobile, light) | Homepage (mobile, light) |
|---|---|
| ![Login mobile](screenshots/login_mobile_light.png) | ![Home mobile](screenshots/home_mobile_light_top.png) |

| Login (desktop, light) | Homepage (desktop, light) |
|---|---|
| ![Login desktop](screenshots/login_desktop_light.png) | ![Home desktop](screenshots/home_desktop_light.png) |

More reference images are in [`screenshots/`](screenshots/):

- `login_mobile_dark.png`
- `home_mobile_light_scrolled.png`, `home_mobile_light_bottom.png`
- `home_mobile_dark_top.png`
- `home_desktop_light_bottom.png`, `home_desktop_dark.png`
- `alerts_sheet_mobile_light.png`

Screenshots are rendered from the real widgets with the bundled fonts by running:

```bash
flutter test tool/screenshot_capture_test.dart
```

---

## Requirements

- Flutter **3.50.2** (Dart 3.14.2)
- Android Studio / Android SDK (platform + build tools)
- An Android device or emulator, or a working desktop target

### SDK note for this workspace

Flutter was not present on `PATH` when this project was started, so Flutter **3.50.2** was installed at:

```text
/home/ramu/development/flutter
```

Use that SDK in your terminal with:

```bash
export PATH="/home/ramu/development/flutter/bin:$PATH"
```

To make it permanent, add that line to `~/.bashrc` (or your shell profile), then restart the terminal. If Flutter is already installed elsewhere on your machine, use your own `flutter` path instead.

The Android SDK path for this workspace is written to `android/local.properties` (machine-specific, normally git-ignored):

```properties
flutter.sdk=/home/ramu/development/flutter
sdk.dir=/home/ramu/Android/Sdk
```

---

## Run, test and build

From the project root (`/home/ramu/Documents/aliza_didi`):

```bash
# 1. Check the SDK
flutter --version

# 2. Install packages
flutter pub get

# 3. See available targets
flutter devices

# 4a. Run on a connected Android device/emulator
flutter run -d emulator-5554

# 4b. Run the Linux desktop preview
flutter run -d linux

# 5. Static analysis
flutter analyze

# 6. All unit + widget tests
flutter test

# 7. Release APK
flutter build apk --release
```

> The Linux desktop runner was added so that pressing **Run** with the Linux target selected in Android Studio / VS Code also works. The Android emulator target is still the primary demonstration target. If more than one device is connected, pick one explicitly with `-d <device-id>`.

The APK is written to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The release build currently uses the debug signing key from the Flutter template, which is fine for demonstration. Configure your own upload/release keystore before publishing to a store.

---

## Project structure

```text
lib/
  main.dart                      App bootstrap, SharedPreferences override, edge-to-edge UI
  app.dart                       MaterialApp, themes, AuthGate
  core/
    constants/app_constants.dart Demo credentials, prefs keys, app strings
    providers/                   SharedPreferences provider + ThemeController
    theme/                       AppColors (light/dark tokens), AppTheme, system UI style
    utils/                       Formatters and validators
  data/
    services/
      local_auth_service.dart    Offline stand-in for Firebase Authentication
      demo_sensor_service.dart   Simulated sensor snapshot generator
  domain/
    entities/                    AppUser, AuthState, SensorReading, DashboardSnapshot, alerts, pump info
  features/
    authentication/
      providers/auth_controller.dart
      screens/login_screen.dart
      widgets/                   Demo access card, brand panel
    dashboard/
      providers/dashboard_controller.dart
      screens/home_screen.dart
      widgets/                   Health card, sensor card, pump card, alerts card/sheet, visuals
  shared/
    widgets/                     AppLogo (vector-drawn), SoftCard, StatusPill, Sparkline, AppIconButton
assets/
  branding/                      Source SVGs for launcher icon, adaptive icon and splash mark
  fonts/                         Bundled Plus Jakarta Sans (OFL licence included)
test/                            Unit + widget tests and test font loader
tool/
  screenshot_capture_test.dart   Renders reference screenshots into screenshots/
android/                         Android app, custom adaptive icon, branded launch screen
linux/                           Linux desktop preview runner (window title "Smart Hydroponics")
```

### Architecture

- **UI** — `features/*/screens` and `widgets` only render state and forward user actions.
- **State** — Riverpod `Notifier` controllers (`AuthController`, `DashboardController`, `ThemeController`).
- **Business rules** — validators, status ranges, health score and alert generation live outside widgets.
- **Data** — `LocalAuthService` and `DemoSensorService` are local stand-ins. The dashboard consumes a `DashboardSnapshot` entity, so a live data source can later return the same type without redesigning the UI.
- **Theme** — `AppColors` is a `ThemeExtension`; every widget reads semantic tokens via `context.colors`, so light and dark mode stay consistent.

### Login flow

1. User enters the demo credentials or taps **Autofill**.
2. `AppValidators` checks email format and password length.
3. `AuthController.signIn` sets a loading state and calls `LocalAuthService` (short simulated latency, no network).
4. Wrong credentials show an inline error banner; editing either field clears it.
5. Correct credentials store the demo email **only if "Remember me" is on**, then `AuthGate` cross-fades to `HomeScreen`.
6. Profile menu → **Sign out** → confirmation dialog → clears the stored email and returns to `LoginScreen`.

### Homepage demo data

| Sensor | Demo value | Target | Status |
|---|---|---|---|
| Temperature (DHT22) | ~24.6 °C | 18–28 °C | Optimal |
| Humidity (DHT22) | ~68 % | 50–75 % | Optimal |
| pH | ~6.2 | 5.8–6.8 | Optimal |
| Nutrient / EC (TDS sensor) | ~1.42 mS/cm | 1.0–1.8 mS/cm | Optimal |
| Water level | ~37 % | 50–100 % (refill line 40 %) | Low / Warning |
| Light intensity (LDR) | ~18.4 klx | 10–25 klx | Optimal |
| Solar battery voltage | ~11.7 V | 12.2–13.6 V | Low / Warning |

- The values are generated with small random jitter inside stable bands; tapping refresh or pulling down generates a new snapshot and timestamp.
- The health score is a transparent demo formula: `100 − 7 × warnings − 16 × criticals` (5 optimal + 2 warnings ⇒ **86 / 100**, "Needs attention").
- Refresh, temperature, humidity, pH, nutrient and battery logic are present in `DemoSensorService`; the base demo values reliably trigger the water-level and battery warnings.
- The water pump summary is read-only (`Running`, `Automatic mode · Cycle 2 of 6`, flow rate, last/next cycle).

---

## Security and privacy notes

- No Firebase project, API keys, database URLs, or server secrets are included.
- No network calls are made and no internet permission is declared in the main manifest.
- The only data written to disk is a local theme preference and, when "Remember me" is enabled, the demo account email. Passwords are never persisted.
- Android cleartext/secret configuration is unnecessary for this offline build.

## Extending later (Firebase + ESP32)

The UI is intentionally decoupled from the data source:

1. Replace `LocalAuthService` with a Firebase Auth implementation behind the same `signIn` contract and keep `AuthController`/`AuthGate`.
2. Replace `DemoSensorService`/`DashboardController` with a Realtime Database stream that maps JSON into `DashboardSnapshot` (sensor readings, device status, pump status, alerts).
3. Add a `deviceOnline` / `lastSeen` timestamp check (STALE after 30 s) and pump command IDs/acknowledgements before enabling any write controls.
4. Remove the "DEMO DATA" labels only once real device data is flowing.

## Troubleshooting

- **`flutter: command not found`** — run `export PATH="/home/ramu/development/flutter/bin:$PATH"` or add your Flutter SDK's `bin` folder to `PATH`.
- **Gradle cannot find the Android SDK** — make sure `android/local.properties` contains the correct `sdk.dir` for your machine (Android Studio → SDK Manager → copy the SDK path), or set `ANDROID_HOME`.
- **First Android build is slow** — Gradle downloads its wrapper, Android Gradle Plugin and (on first use) the NDK; subsequent builds are much faster. `android/gradle.properties` caps the Gradle heap at 3 GB so it stays stable alongside the Android emulator and Android Studio.
- **`No Linux desktop project configured`** — this project now includes `linux/`; if you still see the error, run `flutter pub get` from the project root and restart the IDE.
- **Fonts look different in a screenshot test** — widget tests disable asset fonts by default; `test/font_loader.dart` and `tool/screenshot_capture_test.dart` load Plus Jakarta Sans and Material Icons explicitly.

---

Built for a final-year Industrial Engineering demonstration project.
