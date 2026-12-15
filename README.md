# Wiremit

A mocked mobile banking app built with Flutter for the Wiremit mobile developer practical. It has a dashboard, a flow to add the card to Apple or Google Wallet, and an identity check with liveness. Everything is mocked: there is no backend, and no real card or identity data is ever used.

Repository: https://github.com/MrTayiya/Wiremit.git

> **Status:** work in progress. The [Project status](#project-status) table says exactly what is finished and what is left. Sections marked *(to be completed)* are filled in during the last block of work.

---

## Contents

1. [Project status](#project-status)
2. [Setup guide: from a blank computer to the app on your phone](#setup-guide-from-a-blank-computer-to-the-app-on-your-phone)
3. [Running and testing](#running-and-testing)
4. [Debug switches](#debug-switches)
5. [Try it: a tour of what works](#try-it-a-tour-of-what-works)
6. [Project structure](#project-structure)
7. [Architecture and patterns](#architecture-and-patterns)
8. [Packages used](#packages-used)
9. [Privacy and security notes](#privacy-and-security-notes)
10. [Devices tested](#devices-tested)
11. [Performance note](#performance-note) *(to be completed)*
12. [UX rationale](#ux-rationale) *(to be completed)*
13. [Assumptions and next steps](#assumptions-and-next-steps)
14. [Troubleshooting](#troubleshooting)

---

## Project status

| Area | State | Notes |
|---|---|---|
| Setup, CI, repo structure | Done | GitHub Actions runs analyze and tests for the app and for `packages/wm_ui` |
| Design tokens, light and dark themes | Done | Own palette, checked against WCAG AA by a unit test; Poppins bundled |
| Component library (`packages/wm_ui`) | Mostly done | Buttons, wallet button, amount display, status chip, card tile, list row, segmented control, code input, step indicator, camera frame, plus skeleton, banner, state view, progress bar. Still to do: show every component in the in-app gallery |
| Dashboard and data layer | Done | DTO to domain mapping, skeletons, error with Retry, pull to refresh, hide balance (remembered), identity and wallet status |
| Add card to wallet (Flow A) | Done, tested on the emulator by the author | Biometric "Show details" with 30 s auto-hide, one-time code with resend timer, terms, progress, success and failure, "In Google Wallet" status, app-switcher cover |
| Identity check (Flow B) | **In progress** | Done: file checker (JPG, PNG, PDF up to 5 MB), liveness rules, encrypted image vault, camera frame. Left: permission handling, identity screens, liveness screen, failed and review screens, wiring to the dashboard |
| Activity list with 1,000 items | To do | Seeded data, must scroll at 60 fps |
| Bottom navigation | To do | Home, Cards, Activity, Profile |
| Component gallery (light and dark) | To do | |
| Remaining tests and golden test | To do | Unit tests exist for formatters, validators, the wallet flow, the file checker, the vault and liveness |
| Final README sections | To do | Performance note, UX rationale, devices tested |

### What has been covered so far

- A working dashboard with balance, card tile, identity banner, wallet chip and recent activity.
- A card screen with a masked number, Freeze, Show details (device authentication, then 30 seconds visible) and a Limits preview.
- The full add-to-wallet flow with every state: checking, one-time code, adding, success, and three kinds of failure.
- Privacy protections: details hidden when the app leaves the foreground, a cover in the app switcher, no card data in logs.
- Foundations for the identity flow: file validation, liveness rules, AES-GCM encrypted image storage and the camera frame component.
- 36 or more small commits, each with a clear message, and a dated `DECISIONS.md`.

### What is left to do

1. **Identity flow screens:** document type, camera capture or upload, permission denied states, liveness with random checks, "Liveness failed" with retry, review and submit.
2. **Activity screen** with 1,000 seeded items, and **bottom navigation**.
3. **Component gallery** showing every component and state in light and dark.
4. **More tests:** a golden test (light and dark), and any gaps in unit and widget tests.
5. **This README:** performance note with one DevTools observation, UX rationale, devices tested, final package table.
6. **A fresh-clone check:** clone into an empty folder and follow this guide from the top.

---

## Setup guide: from a blank computer to the app on your phone

These steps are written for **Windows with PowerShell**. macOS and Linux users can follow the same order; only the installers and path styles differ.

### Step 1. Install the tools

You need all four of these.

1. **Git**: https://git-scm.com/downloads. Check it with `git --version`.
2. **Flutter 3.50.3 (stable)**: https://docs.flutter.dev/get-started/install. Unzip it somewhere without spaces, for example `C:\src\flutter`, then add `C:\src\flutter\bin` to your PATH. Open a new PowerShell window and check with `flutter --version`. It should say Flutter 3.50.3 and Dart 3.14.3. A newer stable version will probably work too, but 3.50.3 is the one this project was built and tested with.
3. **Android Studio**: https://developer.android.com/studio. Open it once and let it download the Android SDK.
4. **Android SDK extras.** In Android Studio go to *More Actions, then SDK Manager*:
   - *SDK Platforms* tab: tick the latest **Android SDK Platform**.
   - *SDK Tools* tab: tick **Android SDK Command-line Tools (latest)** and **Android SDK Platform-Tools**. Then tick **Show Package Details** at the bottom right, expand **NDK (Side by side)** and tick version **28.2.13676358**. Click Apply and wait for the download.

### Step 2. Check that Flutter is happy

```powershell
flutter doctor --android-licenses
flutter doctor
```

Press `y` to accept each licence. In the `flutter doctor` output, you need a green tick next to **Flutter** and **Android toolchain**. Warnings about Chrome or Visual Studio can be ignored because this project only targets Android.

### Step 3. Get the code

```powershell
cd C:\Users\<you>
git clone https://github.com/MrTayiya/Wiremit.git
cd Wiremit
```

Do not clone into a folder that already exists and is not empty. If you see `destination path 'Wiremit' already exists`, pick another folder or delete the old one.

### Step 4. Download the packages

```powershell
flutter pub get
```

This also fetches the local `wm_ui` package in `packages/wm_ui`. It takes about a minute.

### Step 5. Check that everything is healthy before running

```powershell
flutter analyze
flutter test
```

`flutter analyze` should say **No issues found**, and `flutter test` should end with **All tests passed**. If either fails on a clean clone, please open an issue, because it is a bug in the repo.

### Step 6. Prepare your Android phone

1. Open **Settings, About phone** and tap **Build number** seven times. You will see "You are now a developer".
2. Go to **Settings, System, Developer options** (the location varies by brand) and turn on **USB debugging**.
3. **Set a screen lock** (PIN, pattern or fingerprint) under *Settings, Security*. The "Show details" feature asks the phone to confirm it is you, so without a lock it shows a message instead of the card number.
4. Connect the phone to the computer with a USB cable. Choose **File transfer** if the phone asks what the connection is for.
5. When the phone shows **Allow USB debugging?**, tick *Always allow from this computer* and tap **Allow**.

Windows normally installs the driver by itself. If the phone never shows up in the next step, install the USB driver from your phone brand (Samsung, Tecno, Infinix, Xiaomi and others each publish one), or try another cable. Some cables only charge.

### Step 7. Check that Flutter can see the phone

```powershell
flutter devices
```

You should see a line with your phone model and an id such as `RZ8N123ABC`. If you also have an emulator running, you will see two Android entries.

### Step 8. Run the app on the phone

```powershell
flutter run -d <your-device-id>
```

Replace `<your-device-id>` with the id from the previous step. If only one device is connected, `flutter run` alone is enough.

The **first build is slow** (it can take 10 to 25 minutes on a slow disk) because Gradle downloads its dependencies. Later builds take seconds. While the app is running in the terminal:

- press **r** for hot reload (applies code changes instantly)
- press **R** for a full restart (resets the in-memory state, useful to try the wallet flow again)
- press **q** to quit

### Step 9. Optional: install a standalone copy on the phone

This produces an app that keeps working after you unplug the cable, and it runs faster than the debug version.

```powershell
flutter build apk --release
flutter install -d <your-device-id>
```

The APK is at `build\app\outputs\flutter-apk\app-release.apk`. You can also copy that file to a phone and open it. Android will ask you to allow installs from that source.

### Step 10. Optional: no cable (wireless debugging)

On Android 11 or newer: *Developer options, Wireless debugging, Pair device with pairing code*. Then:

```powershell
adb pair <ip>:<pairing-port>
adb connect <ip>:<connect-port>
flutter devices
```

`adb` lives in `C:\Users\<you>\AppData\Local\Android\Sdk\platform-tools`. Add that folder to PATH if the command is not found.

---

## Running and testing

| Task | Command |
|---|---|
| Install packages | `flutter pub get` |
| Run on the connected phone or emulator | `flutter run -d <device-id>` |
| Static analysis | `flutter analyze` |
| App tests | `flutter test` |
| Component package tests | `cd packages\wm_ui; flutter test; cd ..\..` |
| Analyze the component package | `cd packages\wm_ui; flutter analyze; cd ..\..` |
| One test file | `flutter test test\core\formatters_test.dart` |

The same analyze and test commands run in GitHub Actions on every push (`.github/workflows/ci.yml`).

---

## Debug switches

Open the **Settings** sheet from the dashboard (gear icon). Under *Developer options* you can:

- **Fail the dashboard load:** shows the error state and its Retry button.
- **Fail liveness:** makes the liveness check run out of time, so the "Liveness failed" screen and retry can be seen. *(Wired up with the identity screens.)*

Other behaviours to know about, all in the mocks:

- **One-time code:** any 6 digits are accepted, except `000000`, which is always rejected. Three wrong codes end the flow.
- **Frozen card:** if you tap **Freeze** on the card screen and then try to add the card to the wallet, you get the "Can't add this card right now" screen.
- **Resend timer:** 30 seconds.
- **Show details:** card number and CVV are visible for 30 seconds.

These switches are available in every build on purpose, so a reviewer can see each failure state without compiling a debug build.

---

## Try it: a tour of what works

1. **Dashboard.** The skeleton shows for about a second, then the balance, card tile and activity. Tap the eye icon to hide the balance; close and reopen the app and it stays hidden.
2. **Theme.** Open Settings and switch between Light, Dark and System.
3. **Card screen.** Tap the card tile (or **Manage**). Tap **Freeze** and **Unfreeze**, and open **Limits**.
4. **Show details.** Tap it and confirm with your fingerprint or PIN. The full number and CVV appear for 30 seconds, then hide. Press the Home button while they are showing and come back: they are hidden.
5. **Add to Google Wallet.** Tap the black button. Enter any 6 digits, tick the terms box and tap **Verify and add card**. You see progress, then "Card added". Go back: the dashboard and the card screen now say the card is in Google Wallet, and the button is gone.
6. **Failure paths.** Restart the app with `R`, then enter `000000` three times. Restart again, freeze the card, then try to add it.
7. **App switcher.** Press the recents button. The preview shows a lock cover, not your balance.

---

## Project structure

```
Wiremit/
├── lib/
│   ├── main.dart               App entry: loads saved settings, starts the app
│   ├── app.dart                MaterialApp, themes, privacy cover, first screen
│   ├── core/                   Small shared helpers with no screens
│   │   ├── formatters.dart       Money, dates, masked and spaced card numbers, countdown
│   │   ├── validators.dart       One-time code check
│   │   ├── document_file.dart    Upload checks: JPG, PNG, PDF, up to 5 MB, by content
│   │   ├── image_vault.dart      AES-GCM encrypted image storage
│   │   ├── device_auth.dart      Fingerprint or screen-lock check (adapter)
│   │   ├── privacy_shield.dart   Cover shown when the app is not in the foreground
│   │   ├── settings.dart         Theme and hide-balance, remembered between launches
│   │   ├── preferences.dart      shared_preferences wiring
│   │   ├── platform.dart         Apple Wallet or Google Wallet wording
│   │   └── debug_flags.dart      The Developer options switches
│   ├── domain/                 Plain Dart models and interfaces, no Flutter UI
│   │   ├── models.dart           Money, Customer, CardInfo, ActivityItem, statuses
│   │   ├── dashboard_repository.dart
│   │   ├── wallet.dart           WalletProvisioner and CardSecrets interfaces
│   │   └── liveness.dart         Liveness rules (random order, timeout, mistakes)
│   ├── data/                   Implementations of the domain interfaces (mocks)
│   │   ├── dashboard_dto.dart    JSON shape, mapped to the domain model
│   │   ├── mock_dashboard_repository.dart
│   │   ├── mock_wallet.dart
│   │   ├── flutter_secure_key_store.dart
│   │   └── repositories.dart     The one place that picks which implementation is used
│   └── features/               One folder per screen group
│       ├── dashboard/
│       ├── card/                 Card screen and the add-to-wallet flow
│       └── settings/
├── packages/
│   └── wm_ui/                  The component library, as its own package
│       └── lib/src/
│           ├── tokens/           Colours, type scale, spacing, radius, sizes, motion
│           ├── theme/            Light and dark ThemeData built only from tokens
│           └── components/       Reusable widgets
├── assets/
│   ├── data/dashboard.json     The mock dashboard response
│   └── fonts/                  Poppins (bundled, no network fonts)
├── test/                       Unit and widget tests, mirroring lib/
├── DECISIONS.md                Dated log of decisions, written as the work went
└── .github/workflows/ci.yml    Analyze and test on every push
```

The rule that keeps this easy to read: **screens only talk to providers, providers only talk to interfaces, and interfaces are implemented in `data/` or `core/`.** Swapping a mock for a real service means changing one line in one wiring file.

---

## Architecture and patterns

- **Design tokens are the single source of truth.** Colours, type, spacing, radius, sizes and motion live in `packages/wm_ui/lib/src/tokens`. Widgets never use raw numbers or colours. The light and dark palettes are our own, and a unit test checks every text and background pair against WCAG AA contrast.
- **State management: Riverpod 3.** `Notifier` and `AsyncNotifier` classes hold state, and screens just read providers. Automatic retry is switched off app-wide, so a failure shows immediately and Retry is the only retry.
- **Repository pattern.** The dashboard reads through `DashboardRepository`; the mock reads JSON and simulates a delay.
- **DTO to domain mapping.** The JSON shape (`dashboard_dto.dart`) is converted to clean domain models, so the UI never depends on the wire format.
- **Adapter pattern.** `WalletProvisioner` (Apple and Google Wallet) and `DeviceAuthenticator` (biometrics) are interfaces. The mocks, the real `local_auth` version and test fakes can be swapped without touching a screen.
- **Money is integer minor units**, never decimals, so there are no rounding errors.
- **Pure logic is kept out of widgets**, so it can be unit tested: formatters, validators, the wallet flow state machine and the liveness sequence. The liveness rules never read the clock; time is passed in, so tests control it exactly.
- **Every screen has loading, empty and error states** where it loads data, and screen-reader labels throughout.

See `DECISIONS.md` for the reasoning behind each choice, with dates.

---

## Packages used

The brief allows low-level packages only: no UI kits, and no identity or liveness SDKs. Fonts are bundled. "Cost to remove" means how much would have to be rewritten if the package were dropped.

| Package | What it is for | Why not do it by hand | Cost to remove |
|---|---|---|---|
| `wm_ui` (local) | Our own component library | It is the project's own code | n/a |
| `material_ui` | The Material widgets, now a separate package | Flutter deprecated `package:flutter/material.dart` in this SDK version | High: every screen imports it |
| `flutter_riverpod` | State management and dependency wiring | Hand-written equivalents are long and error prone | High: all providers |
| `shared_preferences` | Remembers theme and hide-balance | Needs native storage code per platform | Low: one file |
| `local_auth` | Fingerprint, face or screen-lock confirmation | Needs native biometric APIs | Low: one adapter |
| `camera` | Live preview and photo capture | Needs native camera APIs | Medium: capture and liveness screens |
| `permission_handler` | Camera permission, including "permanently denied" and opening Settings | Needs native permission APIs | Low: one adapter |
| `file_picker` | Choosing a JPG, PNG or PDF to upload | Needs the native file chooser | Low: one call |
| `cryptography` | AES-GCM encryption of identity images | Writing your own encryption is unsafe | Low: one file (`image_vault.dart`) |
| `flutter_secure_storage` | Keeps the encryption key in Keystore or Keychain | Needs native secure storage | Low: one file |
| `path_provider` | A private folder for encrypted files | Needs native paths | Low: one call |
| `flutter_test`, `flutter_lints` | Testing and lint rules (dev only) | Part of Flutter | n/a |

*(To be double-checked and finalised in the last block, after the identity screens are built.)*

---

## Privacy and security notes

- **Card data is never logged.** The `CardSecrets` object prints as `CardSecrets(hidden)` even if someone logs it by mistake.
- **Card number and CVV** are fetched only after the phone confirms it is the owner, held in memory only, and cleared after 30 seconds, when the customer taps Hide, when the app leaves the foreground, or when the screen closes.
- **App switcher:** a cover hides the whole app whenever it is not in the foreground, so recents never shows a balance or card. On Android we deliberately do **not** use `FLAG_SECURE`, because it would also block your own screenshots of this prototype. A production app would use it. This is listed under next steps.
- **Identity images** are encrypted with AES-256-GCM before they touch the disk, and the key sits in the Android Keystore or iOS Keychain. They are deleted after the check is submitted or abandoned. The camera plugin writes a plain temporary file when you take a photo, so the app reads it into memory and deletes that file straight away.
- **Uploads** are checked by their real content, not their file name, and limited to JPG, PNG or PDF up to 5 MB.
- **Permissions** (camera) are requested at the moment they are needed, with a clear explanation, and the app handles both "denied" and "permanently denied".
- **No real data anywhere.** Card numbers, names and phone numbers in the mock data are made up.
- **Wallet button artwork:** the black wallet button uses platform wording and a generic icon. The official Apple and Google button artwork cannot be redistributed in a public repository, so a production version would use the official assets from each platform.

---

## Devices tested

| Device | Android version | Result |
|---|---|---|
| Android Studio emulator (the author's machine, Windows) | *(fill in)* | Dashboard, card screen, Show details, add to Google Wallet |
| Real Android phone | *(fill in)* | *(to be tested and filled in)* |

Apple Wallet and iOS were **not** tested: the project was developed on Windows, where iOS apps cannot be built. The iOS side is written to compile (permission text, Face ID text), but it is untested.

---

## Performance note

*(To be completed in the last block.)* This section will contain:

- how startup time was measured and the number
- the activity list with 1,000 seeded items and why it stays at 60 fps (lazy list, constant widgets, no work in `build`)
- one DevTools observation: what was seen, and what was changed because of it

---

## UX rationale

*(To be completed in the last block.)* About one page covering the main choices: the order of the steps, why the wallet button is black and prominent, why details auto-hide, why liveness gives clear time and progress, how errors recover, and how accessibility was handled (text scaling to 200 percent, 360 px wide phones, screen reader labels, reduced motion).

---

## Assumptions and next steps

**Assumptions**

- Adding a card to the wallet does not require the identity check first; the two flows work independently.
- A frozen card is not eligible for the wallet.
- The mock accepts any 6-digit code except `000000`.
- There is no real face detection (the brief forbids liveness SDKs), so the liveness *detector* is simulated while the *rules* (random order, timeouts, mistake limit, pass and fail) are real. A real detector would plug into the same place.

**Next steps for a production version**

- Real Apple Wallet and Google Wallet provisioning, with the official button artwork.
- Real backend for the dashboard, card secrets and identity submission.
- A real liveness detector, with server-side checks.
- `FLAG_SECURE` on Android, plus jailbreak and root detection.
- Certificate pinning and a real session and sign-in flow.
- Test on iOS and a wider range of Android phones.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter` is not recognized | Add `C:\src\flutter\bin` to PATH and open a **new** PowerShell window |
| `Android sdkmanager not found` | Install **Command-line Tools** in Android Studio's SDK Manager, then run `flutter doctor --android-licenses` again |
| `NDK ... did not have a source.properties` or NDK not installed | In the SDK Manager, tick **Show Package Details** and install **NDK (Side by side) 28.2.13676358** |
| The phone does not appear in `flutter devices` | Check USB debugging is on, accept the prompt on the phone, try another cable, and install the brand's USB driver |
| First build takes very long | Normal. Gradle is downloading; later builds are fast |
| `Could not delete ... kotlin-classes` or a plugin "does not exist" (Windows file locks) | Run `cd android; .\gradlew --stop; cd ..`, then `flutter clean`, then `flutter pub get` and run again. If it keeps happening, add `kotlin.incremental=false` to `android/gradle.properties` and exclude the project folder from Windows Defender |
| Two emulators or devices are running | Pick one with `flutter run -d <device-id>` |
| "Show details" says to set up a screen lock | Set a PIN, pattern or fingerprint on the phone or emulator |
| YAML error in `pubspec.yaml` | Check there is only one `uses-material-design: true` and that indentation uses spaces, not tabs |
| `flutter analyze` shows `path_not_posix` | Use forward slashes in `pubspec.yaml`: `path: packages/wm_ui` |

---

*Decisions are logged with dates in [DECISIONS.md](DECISIONS.md).*
