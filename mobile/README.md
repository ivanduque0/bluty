# Bluty app

The Flutter app for residents and employees: log in with your phone number on your own phone, see your contracts and units, and open their gates over Bluetooth (without internet) or remotely. Primary members also manage their unit and read its access log. Spanish and English. Stack and reasons: [ADR-0010](../docs/adr/0010-mobile-app-stack.md); design: [`design/bluty-app.fig`](design/bluty-app.fig) (OpenPencil).

## How the app is organised

Two tabs, the same for every role: **Inicio** and **Abrir**.

- **Inicio** shows a card per section:
  - **Active contract**: the building being viewed, with the person's unit and role. "Change contract" lists every contract they belong to (suspended memberships included, marked as such) and switches the active one. The choice is kept on the phone.
  - **My unit**: only for active primary members of the active contract's unit. *Users* (secondary members and employees, by role) and *Accesses* (the unit's access log: every member's attempts, filtered by person, date, result, gate and direction; each one says whether it was opened over Bluetooth or the internet).
  - **My profile**: details, the phone the account is bound to, the optional fingerprint / Face ID before opening (off by default), logout. The person's own access history is planned there (stage 4, on hold).
- **Abrir** has the Bluetooth / Internet switch (the choice is kept on the phone) and two buttons, **Enter** and **Leave**. The choice is the event's `direction`: the app sends it to the controller (inside the HMAC) and in its own event report. It doesn't change which gates are offered; it only records whether the person was entering or leaving.
  - **Bluetooth:** the app scans and shows **only the gates of the controllers it detects** that belong to the person's contracts (`/app/sync` → `controllers[].gateIds`), grouped by controller and crossed with the gates the person may use (restricted ones are shown locked, with the reason). Any contract counts, not only the active one: the scan tells where the person is. **If no controller is detected, no gate is shown**: only "no accesses nearby", *Search again* and *Open over the internet*. *Open* checks the access again at that moment, asks for the fingerprint / Face ID if it's on, and talks to the controller as [ADR-0011](../docs/adr/0011-ble-opening-protocol.md) says: it only reports *opened* when the controller's answer is signed for that exchange, and the controller answers once the gate's actuator has driven the relay. A locked gate, touched, shows why. Here and over the internet, each gate has the icon of its type (a car or a person, as the CMS has it; a door until the next sync brings it), with a small lock when it's blocked.
  - **Internet:** **every gate of the active contract**, with the same *Enter* / *Leave* cards; no scan. The gates the synced data says are blocked (a gate restriction, the internet service restricted, a suspended membership, outside the schedule) are greyed out with the reason but **can still be tried**: the backend decides with current data, so expired data (over 7 days) doesn't block this mode either. *Open* asks for the fingerprint / Face ID if it's on, then `POST /app/gates/:gateId/open` ([ADR-0015](../docs/adr/0015-remote-opening.md)) with a new `eventId` and the phone's `X-Device-Identifier`, and shows *Opening…* while the server waits for the controller (up to 15 s; the app waits 25 s for this call only). Results, full screen like Bluetooth's: opened; denied with the rule's reason; failed with its reason (*controller offline* suggests Bluetooth with a button that switches to it; *controller timeout* says the gate may have opened). Without internet it says so and offers Bluetooth; *Retry* there sends the **same** attempt again (same `eventId`: the backend joins its wait or answers what it stored, never opening twice), while *Try again* after a result is a new attempt. Remote openings are **never** queued on the phone: the backend records them. *Open over the internet* in the scan and Bluetooth screens switches **Abrir** to this mode.
- Results (opened, denied with the reason, e.g. outside the schedule, or failed: not connected, no answer — the gate may have opened anyway —, refused, or the gate's actuator didn't answer or refused) are full screens, not dialogs.
- In dev and staging builds a floating bug button, bottom right on every screen, opens the log viewer.

## Status

| Stage | What | |
|---|---|---|
| 1 | Flavors, login bound to the phone, session renewal, profile with units | ✅ |
| 2 | ✅ The design's theme (palette, type, shared widgets) applied to login and home. ✅ Sync (`/app/sync`, and who is logged in) into a local database, valid offline for 7 days and wiped on sign-out. ✅ **Inicio** from that database: active contract and switching it (*My contracts*), how long the data stays valid offline. ✅ *My profile*: details, the bound phone, the app's language, the fingerprint / Face ID setting (asked before opening from stage 5), logout | ✅ |
| 3 | **My unit** for primary members: users (add, edit, schedules, restrictions, suspend) and the unit's access log | ✅ |
| 4 | The person's own access history (in *My profile*) | ⏸ on hold, not a priority (the backend already serves `/app/events`) |
| 5 | **Abrir** over Bluetooth: Enter / Leave, scan, gates of the detected controllers, nothing shown when none is found; fake BLE first, then the ESP32; permissions; the fingerprint / Face ID before opening. With it, the queue of access events (with their direction), uploaded when the network is back | ✅ (tried with the real controller and actuator) |
| 6 | **Abrir** over the internet: every gate of the active contract (blocked ones greyed, still tappable), the fingerprint / Face ID, `POST /app/gates/:gateId/open`, full-screen results, *Retry* with the same `eventId` | ✅ (tried on a phone against `npm run device:simulate`, then with the real controller and actuator) |

Every stage but the own history (stage 4) is done; that one is on hold, not a priority. *My unit* came before opening because it only talks to the backend, while opening depends on the hardware (the ESP32) and its events only exist once it does. The backend already serves stages 2 to 6: `/app/sync`, `/app/events/batch` (with `direction`), `/app/events`, the unit's members and restrictions, `/app/contracts/:contractId/units/:unitId/events` and `/app/gates/:gateId/open`.

## How login works

- The person picks the country code (Venezuela, `+58`, by default; every country is offered, with a search box) and types their number. The app sends it in E.164, the format the backend stores phones in: `+58` and `0412-123-4567` become `+584121234567`, since for Venezuela the leading 0 is dropped.
- The **first** login binds the account to this phone ([ADR-0007](../docs/adr/0007-device-bound-app-login.md)); later ones only work from it. The phone is identified by `ANDROID_ID` on Android and by a UUID kept in the Keychain on iOS (both survive reinstalling the app).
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

Each flavor's settings are in `config/<flavor>.json` and always go with it (without its `FLAVOR` the app refuses to start rather than assume dev):

```bash
fvm flutter pub get
fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
```

On a physical phone set `API_URL` in `config/dev.json` to your machine's IP (e.g. `http://192.168.1.20:3000`). To log in, the phone number must be a member of some unit (add it from the CMS).

In dev and staging builds a floating bug button (bottom right, on every screen) opens the **log viewer** (requests, state changes, errors), meant for debugging with an ESP32 in the field. Prod has neither the button nor those logs. Tokens, keys and request bodies are never logged.

Only in dev, **Abrir** has a **Simulate controllers** switch above the Bluetooth / Internet choice (off by default, kept on the phone): with it on, Bluetooth counts as ready and the scan and opening run against simulated copies of your synced controllers (their Bluetooth names, gates and keys, as ADR-0011 defines), so the whole flow can be tried on an emulator or without an ESP32. Staging and prod never show it nor simulate.

Every Bluetooth attempt to open (granted, denied with its reason, failed) is kept on the phone and uploaded to `POST /app/events/batch` in batches of 100: after each attempt, as the session starts, when the app comes back to the foreground and when the network returns. `stored`, `duplicate` and `rejected` leave the queue; offline or any other failure, it waits. If the API can't read a batch, its events go one by one, and one it refuses on its own is dropped so it doesn't hold the others. The upload at login runs after the first sync, which brings who is logged in. Signing out and syncing keep it: each attempt is uploaded only while the person who made it is logged in, and ones older than 31 days are dropped (the API refuses them). Looking at why a gate is locked and a fingerprint / Face ID not confirmed aren't attempts. Simulated openings are uploaded like real ones for now.

## Generated code

Committed, so the app builds right away. Regenerate after changing what it comes from. CI regenerates the first three (swagger_parser, build_runner and gen-l10n) and fails if they're out of date; it doesn't check the icons or the splash.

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
fvm dart format --output=none --set-exit-if-changed $(find lib test -name '*.dart' ! -path 'lib/api/generated/*')
```

CI runs the three; the format check skips `lib/api/generated`, which keeps swagger_parser's formatting.

`test/features/` has a folder per feature (auth, events, home, opening, remote_opening, settings, sync, unit): cubits with `bloc_test`, repositories with `mocktail` (the API ones against a fake HTTP adapter), the domain rules (offline access policy, ADR-0011's exchange, schedules) as plain unit tests, and their screens with widget tests. `test/core/` covers the flavor config, the local database, the auth interceptor (renewal, concurrent expiry, each way a session ends), the theme's tokens and the shared widgets; `test/app/` the app shell and the dev log button. Shared fakes and fixtures are in `test/helpers/`.

## Theme

The design's tokens live in [`BlutyColors`](lib/core/theme/bluty_colors.dart): "Laguna" in light mode and "Laguna oscuro" in dark mode, copied from the `00 Style guide` and `00b Dark palette` frames of the design. [`BlutyTheme`](lib/core/theme/bluty_theme.dart) builds Material's theme from them: the type scale, buttons (56 high, radius 18), fields (radius 16) and cards (radius 24). The app follows the phone's light or dark setting.

- Colours that Material has no slot for (soft fills, warning, the header gradient) come from `BlutyColors.of(context)`. Never hardcode a hex value in a screen.
- Plus Jakarta Sans is bundled in [`assets/fonts`](assets/fonts) (SIL Open Font License), not downloaded with `google_fonts`: the app must look right without internet.
- Shared widgets in [`lib/core/widgets`](lib/core/widgets): `ActionTile` (the home's tiles), `InfoBanner` (info, warning and danger notices), `StatusChip` (roles, "Suspended") and `BrandMark` (the logo).

## Structure

```
lib/
├── main.dart, bootstrap.dart   # one entry point for every flavor; DI, logs, session
├── app/                        # MaterialApp, routes and the session redirect
├── core/                       # config, DI, network (auth interceptor), Result, theme, shared widgets,
│                               # time zones,
│                               # local database (Drift: the synced data, who is logged in, the phone's choices;
│                               # controller secrets live in secure storage)
├── api/generated/              # client generated from backend/openapi.json
├── features/
│   ├── auth/                   # login, session, device identity
│   ├── home/                   # Inicio, My contracts and My profile, read from the local database
│   ├── settings/               # the phone's settings: the app's language, fingerprint / Face ID
│   ├── unit/                   # My unit, for primary members: the unit's users (added and edited) and its access log (online only)
│   ├── opening/                # Abrir: the Bluetooth / Internet choice; over Bluetooth, the access rules offline,
│                               # the scan, ADR-0011's exchange
│   ├── remote_opening/         # Abrir over the internet: the contract's gates, POST /app/gates/:gateId/open (ADR-0015)
│   ├── events/                 # the access log's queue: every Bluetooth attempt kept on the phone, uploaded in batches
│   └── sync/                   # /app/sync into the local database, all or nothing; how long it stays valid offline;
│                               # syncs on login/start, on resume and when the network returns; wiped on sign-out
└── l10n/                       # English (template, and the fallback) and Spanish texts
```

Each feature is split into `domain` (entities, failures and repository interfaces; plain Dart), `data` (the implementations over the API or storage, which map the generated DTOs to entities) and `presentation` (cubits and screens, which see `domain` only). Dependencies point inwards; the rule and its reasons are in [ADR-0010](../docs/adr/0010-mobile-app-stack.md).
