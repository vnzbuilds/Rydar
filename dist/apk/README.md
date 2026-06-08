# Rydar Android APK builds

Release APKs for sideloading on any Android phone (no Play Store required).

| File | Description |
|------|-------------|
| `rydar-latest-release.apk` | Most recent release build (easy link/share name) |
| `rydar-<version>-release.apk` | Versioned copy (e.g. `rydar-1.0.0-build1-release.apk`) |

## Build a new APK

From the repo root:

```powershell
powershell -File tools\build-apk.ps1
```

Uses `env/supabase.local.json` for Supabase credentials when that file exists (same as `tools/run-android.ps1`).

## Install on a phone

1. Copy `rydar-latest-release.apk` to the phone (USB, cloud drive, messaging app, etc.).
2. Open the file on the phone and tap **Install**.
3. If Android blocks it, allow installs from that source (Files, Chrome, etc.) in Settings.

Or with USB debugging and `adb`:

```powershell
adb install -r dist\apk\rydar-latest-release.apk
```

## Notes

- Universal APK (works on arm64 and armeabi-v7a devices Flutter supports).
- `env/supabase.local.json` is not committed; rebuild on each machine that has Supabase keys configured.
