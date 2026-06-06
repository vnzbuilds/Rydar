# Handoff

Handoff is the step where the user **leaves RYDAR** to complete booking in the **real provider app** (Angkas, Grab, etc.). It is a transition screen — **not** a mock clone of the partner app inside RYDAR.

## Purpose

After comparing estimates, the user picks a provider (v0: Angkas). RYDAR shows a summary and offers to **open that provider's app**. RYDAR does not process payment or confirm rides.

```mermaid
flowchart LR
  Compare[Comparison in RYDAR]
  Handoff[Handoff summary in RYDAR]
  External[Real Angkas or Grab app]

  Compare --> Handoff
  Handoff --> External
```

## What This Is Not

- **Not** a fake Grab/Angkas booking screen inside RYDAR
- **Not** a call to partner fare APIs
- **Not** a simulation of the partner app's full UI (payment picker, driver matching, etc.)

[`ProviderBookingScreen`](../../lib/features/provider_booking/provider_booking_screen.dart) is legacy and scheduled for **removal**. It built an entire fake partner app — that is explicitly out of scope.

## What Stays

| Component | Role |
|-----------|------|
| [`HandoffPayload`](../../lib/data/models/handoff_payload.dart) | Data bundle: pickup, dropoff, quote, provider code |
| [`handoff_preview_screen.dart`](../../lib/features/handoff/handoff_preview_screen.dart) | RYDAR-branded summary before exit |
| [`handoff_bottom_sheet.dart`](../../lib/shared/widgets/handoff_bottom_sheet.dart) | Quick handoff panel from comparison |
| Route `/handoff` | Kept |

## HandoffPayload fields

```dart
providerCode, providerName, mode,
pickup, dropoff, quote, seatCount, bookingToken?
```

These fields support future deep links (pre-filled pickup/dropoff). `bookingToken` is reserved for partnership integrations.

## v0 Behavior (Angkas first)

When user taps **Continue to Angkas**:

1. Show handoff summary (route, estimated fare, provider name)
2. On confirm → simulate exit:
   - Toast / dialog: "Opening Angkas…"
   - Link to Angkas on Play Store / App Store if app not installed
   - Or `url_launcher` to Angkas app if scheme is known

No in-app booking form. User completes the ride in Angkas itself.

## Future Behavior (partnerships)

When formal partnerships exist:

- Real deep link with pre-filled route: `angkas://…` or partner-specific URL
- Optional `bookingToken` from partnership agreement
- Still **no** in-app clone — user always finishes in the provider app

See roadmap Phase 6 in [roadmap.md](roadmap.md).

## UI Copy Guidelines

| Use | Avoid |
|-----|-------|
| "Continue to Angkas" | "Confirm booking" (inside RYDAR) |
| "You're leaving RYDAR" | Partner-themed payment screens |
| Estimated fare (from RYDAR) | "Driver arriving in X min" (ETA) |

## Metrics on Handoff Screen

Show: pickup, dropoff, estimated fare, provider name, trip distance/duration.

Do **not** show driver-to-pickup ETA.

## Related Docs

- [product.md](product.md) — full user flow
- [fare-engine.md](fare-engine.md) — where estimate numbers come from
- [roadmap.md](roadmap.md) — Phase 4 handoff refinement
