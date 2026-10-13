# Bluty app

The Flutter app for residents and employees: log in with your phone number on your own phone, see your units and, in the next stages, open their gates remotely or over Bluetooth without internet. Spanish and English. Stack and reasons: [ADR-0010](../docs/adr/0010-mobile-app-stack.md).

## Status

| Stage | What | |
|---|---|---|
| 1 | Flavors, login bound to the phone, session renewal, profile with units | ✅ |
| 2 | Sync (`/app/sync`) into a local database; units and gates offline for 7 days | ⏳ |
| 3 | Opening over Bluetooth (fake first, then the ESP32), optional fingerprint / Face ID | ⏳ |
| 4 | Queue of access events, uploaded when the network is back; history | ⏳ |
| 5 | Primary members manage their unit's members | ⏳ |

Remote opening waits for the device link (M2).

## How login works

- The person types their phone number. The **first** login binds the account to this phone ([ADR-0007](../docs/adr/0007-device-bound-app-login.md)); later ones only work from it. The phone is identified by `ANDROID_ID` on Android and by a UUID kept in the Keychain on iOS (both survive reinstalling the app).
- Tokens live in the Keychain / Keystore ([session_store.dart](lib/features/auth/data/session_store.dart)), never in plain storage.
- The [auth interceptor](lib/core/network/auth_interceptor.dart) adds the access token and, when it expires, renews it **once** for every request waiting on it (refresh tokens are single use).
- When renewing is impossible the session ends and the login screen says why: the CMS released the phone, the person no longer belongs to any unit, or the session expired. Without network the session is kept.

## Running it

Requirements: [FVM](https://fvm.app), Xcode for iOS, Android SDK for Android, and the API running ([root README](../README.md#getting-started)).

The Flutter version is pinned in [`.fvmrc`](.fvmrc) (3.47.7, Dart 3.13), and CI reads it from there too. Once per machine, in `mobile/`:

```bash
fvm install     # downloads that version and links it in .fvm/ (not committed)
```

Then run every Flutter and Dart command through FVM (`fvm flutter …`, `fvm dart …`): a plain `flutter` uses whatever version is installed globally. VS Code takes the pinned version from the repository's `.vscode/settings.json`, and `.vscode/launch.json` has a configuration per flavor (*App: dev*, *App: staging*, *App: prod*).

There are three flavors, installable side by side:

| Flavor | App name | App id | API | Plain HTTP |
|---|---|---|---|---|
| `dev` | Bluty Dev | `com.bluty.app.dev` | your machine (`10.0.2.2:3000` from the Android emulator, `localhost:3000` from the iOS simulator) | ✅ |
| `staging` | Bluty Staging | `com.bluty.app.staging` | `config/staging.json` | ✅ |
| `prod` | Bluty | `com.bluty.app` | `config/prod.json` (HTTPS) | ❌ |

Each flavor's settings are in `config/<flavor>.json` and always go with it:

```bash
fvm flutter pub get
fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
```

On a physical phone set `API_URL` in `config/dev.json` to your machine's IP (e.g. `http://192.168.1.20:3000`). To log in, the phone number must be a member of some unit (add it from the CMS).

In dev builds the bug icon on the home screen opens the **log viewer** (requests, state changes, errors), meant for debugging in the field. Tokens, keys and request bodies are never logged.

## Generated code

Committed, so the app builds right away. Regenerate after changing what it comes from; CI fails if it's out of date.

| Command | When | Produces |
|---|---|---|
| `fvm dart run swagger_parser` | `backend/openapi.json` changed | API client and models in `lib/api/generated` |
| `fvm dart run build_runner build -d` | after the above, or after changing a `@freezed`, `@injectable`, route or JSON class | `*.freezed.dart`, `*.g.dart`, `injection.config.dart` |
| `fvm flutter gen-l10n` | texts in `lib/l10n/*.arb` changed | `lib/l10n/app_localizations*.dart` |
| `fvm dart run flutter_launcher_icons` | images in `assets/icon` changed | app icons of every flavor |
| `fvm dart run flutter_native_splash:create` | splash image changed | launch screens |

The icons are a placeholder door, with a DEV / STG badge outside prod.

## Tests

```bash
fvm flutter analyze
fvm flutter test
```

Cubits with `bloc_test`, the repository with `mocktail`, the auth interceptor against a fake HTTP adapter (renewal, concurrent expiry, each way a session ends), and the login screen with widget tests.

## Structure

```
lib/
├── main.dart, bootstrap.dart   # one entry point for every flavor; DI, logs, session
├── app/                        # MaterialApp, theme, routes and the session redirect
├── core/                       # config, DI, network (auth interceptor), Result
├── api/generated/              # client generated from backend/openapi.json
├── features/
│   ├── auth/                   # login, session, device identity
│   └── home/                   # profile and units
└── l10n/                       # Spanish (template) and English texts
```

Each feature is split into `data` (API, storage), `domain` (types it exposes) and `presentation` (cubits and screens).
