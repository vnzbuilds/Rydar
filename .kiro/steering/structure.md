# Project Structure

## Current Layout

```
lib/
├── main.dart              # Entry point, initializes storage & ProviderScope
├── app/
│   ├── app.dart           # MaterialApp widget (RydarApp)
│   ├── routes.dart        # Named route definitions & onGenerateRoute
│   └── theme.dart         # AppTheme.dark — Material 3 dark theme
├── core/
│   ├── constants/         # Design tokens: colors, spacing, text styles, strings, asset paths
│   └── utils/             # Utility functions (formatters, etc.)
├── data/
│   ├── mock/              # LEGACY — mock provider service (→ FareEngine)
│   ├── models/            # Immutable data classes (ride mode, quotes, locations, bookings)
│   ├── services/          # Service classes (e.g., place search)
│   └── storage/           # Local persistence (shared_preferences wrappers)
├── features/
│   ├── home/
│   ├── route_entry/       # Route inputs + map picker sheet
│   ├── searching/         # LEGACY copy: "scanning providers" → "computing estimates"
│   ├── comparison/
│   ├── seat_selection/
│   ├── handoff/           # KEEP — handoff summary before external app exit
│   ├── provider_booking/  # LEGACY — fake in-app partner UI, REMOVE (Phase 4)
│   ├── confirmation/
│   ├── history/
│   ├── profile/
│   ├── splash/
│   └── main_shell/        # Bottom nav shell
├── shared/
│   └── widgets/
│       ├── motion/
│       ├── saved_places/
│       └── handoff_bottom_sheet.dart  # KEEP — refine for external exit
└── state/                 # Global app state (Riverpod StateNotifiers)
```

## Planned Additions (pivot)

```
lib/data/
├── fare/                  # NEW — fare calibrations, time adjustments, fare engine
│   ├── models/            # FareCalibration, FareAnchor, FareEstimate
│   └── services/          # FareEngine, TimeContext
├── routing/               # NEW — trip distance/duration (strategy TBD — see map.md)
└── mock/                  # DEPRECATE — remove after FareEngine ships (Phase 3–4)

lib/features/
├── map/                   # NEW — primary route map screen (Phase 1)
│   └── route_map_screen.dart
└── route_entry/           # Existing — may embed or navigate to map feature

assets/
├── images/
├── figma/
└── data/                  # NEW — bundled NCR datasets (Phase 2)
    ├── fare_calibrations.json  # MVP: Angkas, JoyRide, Move It moto anchors
    ├── time_adjustments.json
    ├── places_ncr.json
    └── samples/                 # NCR route sampling imports (optional)
```

## Legacy Code (deprecation schedule)

| Path | Action | Phase |
|------|--------|-------|
| `lib/data/mock/mock_provider_service.dart` | Replace with `FareEngine` | 3–4 |
| `lib/features/provider_booking/` | Retain for now / legacy provider-booking flow | 4 |
| Route `/provider-booking` | Retain for now | 4 |
| `lib/features/handoff/` | Legacy/inactive for MVP direct app launch | 4 |
| `lib/shared/widgets/handoff_bottom_sheet.dart` | Legacy/inactive for MVP direct app launch | 4 |
| Route `/handoff` | **Remove from active routes** | 4 |
| `ProviderQuote.etaMinutes` | Remove from UI; use trip duration only | 4 |
| `lib/features/seat_selection/` | Hide/remove for MVP; car returns later | 4 |

Do not delete legacy code until Phase 4 (except fare engine replaces mock service in Phase 3). New code goes under `fare/`, `routing/`, and `map/`.

## Conventions

- **Feature folders**: Each screen gets its own folder under `features/`. Screen file is named `{feature}_screen.dart`.
- **Shared widgets**: Cross-feature widgets go in `shared/widgets/`. Private widgets stay in screen files (prefixed with `_`).
- **Constants as abstract final classes**: Design tokens use `abstract final class` with static members.
- **Models are immutable**: Data classes use `const` constructors and `copyWith` methods.
- **Routing**: Named routes on `AppRoutes`; generation via switch in `onGenerateRoute`.
- **State**: Riverpod `StateNotifier<T>` + `StateNotifierProvider` in `lib/state/`.
- **No code generation**: Hand-written models; manual JSON parsing.
- **Naming**: Files `snake_case.dart`; classes `PascalCase`; private widgets prefixed with `_`.
- **Provider profiles/calibrations**: Named brands (`angkas`, `joyride`, `moveit`); MVP ships motorcycle calibration anchors for all three — not generic anonymous codes.

## Related Docs

- [product.md](product.md) — vision and pivot
- [fare-engine.md](fare-engine.md) — fare calibrations and computation
- [map.md](map.md) — map UX and routing R&D
- [handoff.md](handoff.md) — external app exit vs mock booking
- [roadmap.md](roadmap.md) — build phases
- [tech.md](tech.md) — stack and dependencies
