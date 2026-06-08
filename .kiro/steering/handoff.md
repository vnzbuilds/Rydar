# External App Launch

For the MVP, RYDAR no longer uses the full handoff preview page. When a user taps a provider card in the comparison list, RYDAR may show the existing quick popup/bottom sheet, then the button opens the real provider app.

```mermaid
flowchart LR
  Compare[Comparison in RYDAR]
  External[Real Angkas, JoyRide, or Move It app]
  Store[Play Store / App Store fallback]

  Compare --> External
  Compare --> Store
```

## Purpose

RYDAR computes a fare estimate, then exits to the selected provider app for the actual booking. RYDAR does not dispatch rides, process payment, or confirm bookings.

## MVP Behavior

When user taps a provider card:

1. Save/select the quote in local session state.
2. Try to open the installed provider app:
   - Android: provider package / intent and URL scheme candidates
   - iOS: provider URL scheme candidates
3. If the app cannot be opened, fall back to provider search in:
   - Google Play Store / Play Store web
   - Apple App Store search
4. Show a lightweight toast/snackbar such as `Opening Angkas…`.

Current provider targets are best-effort because official deep links require provider documentation or partnerships:

| Provider | Code | MVP launch approach |
|---|---|---|
| Angkas | `angkas` | Android package candidates + `angkas://` + store fallback |
| JoyRide | `joyride` | Android package candidates + `joyride://` + store fallback |
| Move It | `moveit` | Android package candidates + `moveit://` + store fallback |

## What This Is Not

- Not a fake Angkas/JoyRide/Move It booking screen inside RYDAR
- Not a partner fare API call
- Not driver matching or dispatch
- Not payment inside RYDAR

## Legacy / Inactive Components

These are no longer part of the active MVP flow and should be removed or kept only temporarily during cleanup:

| Component | Status |
|---|---|
| `ProviderBookingScreen` | Retained for now / legacy; not the handoff page |
| `HandoffPreviewScreen` | Legacy/inactive for MVP direct launch |
| `HandoffBottomSheet` | Retained as the quick popup before opening provider app |
| Route `/handoff` | Removed from active routes |
| Route `/provider-booking` | Retained for now |
| `HandoffPayload` | Keep only if needed for future deep-link/history metadata |

## UI Copy Guidelines

| Use | Avoid |
|-----|-------|
| "Open Angkas" | "Confirm booking" |
| "Opening JoyRide…" | "Driver assigned" |
| "Continue in provider app" | Fake partner payment forms |

## Future Behavior

When formal partnerships exist, replace best-effort package/scheme opening with official provider deep links that may pre-fill pickup/dropoff:

```text
angkas://...
joyride://...
moveit://...
```

Until then, app opening is best-effort and may fall back to store search.

## Related Docs

- [product.md](product.md)
- [fare-engine.md](fare-engine.md)
- [roadmap.md](roadmap.md)
