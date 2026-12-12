# Build configuration for the auth connection (D-461)

`lib/app/config/app_config.dart` reads compile-time `--dart-define` values. Nothing here is a secret.

## Rules

- A **release** build (`flutter build apk|appbundle|ipa --release`, `dart.vm.product`) never runs `APP_ENV=dev` or the fake
  backend. With no `APP_ENV` it is `prod`. A release build started with `APP_ENV=dev` or `BACKEND_MODE=fake` stops at start-up
  with a `FormatException`.
- A debug or profile build with no defines is `dev` with the fake backend (local development and tests).
- `prod` never uses the fake backend, in any build.
- In a release build, and in `prod` everywhere, `REMOTE_API_BASE` and `REMOTE_API_ORIGIN` must be `https`.
- `REMOTE_API_ORIGIN` must equal the origin (scheme, host, port) of `REMOTE_API_BASE`: the gateway accepts an `Origin` only when it
  equals the origin that was called, and Persons must also allow-list it.
- `BACKEND_MODE=remote` requires both `REMOTE_API_BASE` (no trailing slash, ending at `/api/persons`) and `REMOTE_API_ORIGIN`.

## Defines

| Define | Meaning |
|---|---|
| `APP_ENV` | `dev`, `stage` or `prod` |
| `BACKEND_MODE` | `fake` (dev only) or `remote` |
| `REMOTE_API_BASE` | `https://<player-host>/api/persons` |
| `REMOTE_API_ORIGIN` | `https://<player-host>` |
| `TERMS_URL`, `PRIVACY_URL` | https URLs |

## Commands

Release (stage or prod), with symbols kept for crash reports:

```powershell
flutter build appbundle --release `
  --dart-define=APP_ENV=prod `
  --dart-define=REMOTE_API_BASE=https://player.example.com/api/persons `
  --dart-define=REMOTE_API_ORIGIN=https://player.example.com `
  --obfuscate --split-debug-info=build/symbols
```

Archive `build/symbols` with every release; it is needed to read obfuscated stack traces.

Local development against a gateway on this machine (debug build; cleartext is allowed only for the loopback hosts of the
debug and profile network security config):

```powershell
flutter run `
  --dart-define=APP_ENV=dev --dart-define=BACKEND_MODE=remote `
  --dart-define=REMOTE_API_BASE=http://10.0.2.2:8999/api/persons `
  --dart-define=REMOTE_API_ORIGIN=http://10.0.2.2:8999
```

The Android emulator reaches the host as `10.0.2.2`. Persons must list that origin in its allowed origins for the local profile.

## Not covered here

- Fixture assets and the test APK are still bundled as assets (audit S-CODE-01); moving them out of product builds is a later task.
- Android release signing is P9.

## Android release signing (P9)

A release build needs `android/key.properties` (gitignored) with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`.
Without it the build fails. For a local demo only: `flutter build apk --release -PallowDebugSigning=true` is **not** a valid
Flutter flag, so pass it through Gradle: `cd android; ./gradlew assembleRelease -PallowDebugSigning=true` (with the same `--dart-define` set).
