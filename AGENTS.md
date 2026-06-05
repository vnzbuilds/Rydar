# AGENTS.md

## Cursor Cloud specific instructions

### Product overview

RYDAR is a single Flutter client app (no backend in this repo). Provider quotes, routing, and booking handoff are mocked in-app. Optional network calls go to OpenStreetMap (place search / map tiles).

### Flutter SDK

Flutter is **not** vendored in the repo. The Cloud VM installs stable Flutter to `$HOME/flutter`. Ensure it is on `PATH` before running Flutter commands:

```bash
export PATH="$HOME/flutter/bin:$PATH"
```

`flutter doctor` may warn about missing Android SDK and incomplete Linux desktop toolchain; **web (Chrome)** is the supported dev target in this environment.

### Common commands

| Task | Command (from repo root) |
|------|---------------------------|
| Install deps | `flutter pub get` |
| Lint / analyze | `flutter analyze` |
| Tests | `flutter test` |
| Run (web, Chrome) | `flutter run -d chrome` |
| Run (web server, headless-friendly) | `flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0` |

### Services

Only one process is required: the Flutter app. No Docker, database, or local API server.

### Gotchas

- **`test/widget_test.dart`** expects splash copy `"Check before you book."` but the splash UI shows `"Compare rides across all providers."` — the widget test currently fails until the test or UI is aligned.
- First `flutter run` / `flutter test` downloads the Web SDK and may take ~30s+.
- MotoTaxi flow: Home → Route entry → Compare; Car flow goes through seat selection first.
- Place search can use bundled mock locations offline; live Nominatim search needs network.
