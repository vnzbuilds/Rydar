# Fare Engine

RYDAR computes ride fare **estimates on-device** from bundled NCR calibration data and rule-based logic. No partner fare APIs, no scraping, no in-app mock booking screens. Handoff to external apps is separate — see [handoff.md](handoff.md).

Canonical deep reference: [`reference/RYDAR_Fare_Estimation_Algorithm_Report.md`](../../reference/RYDAR_Fare_Estimation_Algorithm_Report.md) (§20 PITX case study, §21 per-provider km).

## MVP Scope

| Provider code | Display name | Fare model | Payment confidence |
|---|---|---|---|
| `angkas` | Angkas | V3 anchor interpolation + time residuals | Cash + card |
| `joyride` | JoyRide | V3 anchor interpolation + time residuals | Cash only; card = cash fallback |
| `moveit` | Move It | **TWG NCR motorcycle matrix** × billed km | Cash + card (same matrix) |

Car providers are future scope.

## Current Algorithm Direction

V3 workbook: 98 observations, 4 route bands. MVP uses explainable rules, not ML/surge:

```text
Move It:  Fare = round(TWG_Matrix(billed_km))
Others:   Fare = round(InterpolatedFare(provider, payment, billed_km) + TimeAdjustment(provider, timeBlock))
```

`billed_km` = per-provider corridor km when calibrated (§21), else `RoutingService` routed km.

Weather, promo, surge remain `0` until sampled.

## Inputs

| Input | Source |
|-------|--------|
| Pickup / dropoff | Route entry / place search |
| **Billed distance (km)** | `places_ncr.json` `providerDistancesKm` **or** routed km |
| Map polyline / routed km | GraphHopper → OSRM (`driving`) → haversine |
| Trip duration (min) | Routing result; display only |
| Payment method | User selection |
| Timestamp | Device clock → time block |

## Bundled Data Assets

```text
assets/data/fare_calibrations.json      — V3 anchors + Move It pricingModel
assets/data/time_adjustments.json       — V3 time residuals (Move It, JoyRide)
assets/data/places_ncr.json             — landmarks + calibratedRoutes + providerDistancesKm
reference/field-samples/                — provider app screenshots (PITX → One Ayala)
```

## Move It — TWG Matrix

Published in Move It app (LTFRB/TWG Metro Manila motorcycle taxi):

```text
₱50 base — first 2 km
+₱10/km — km 3–7
+₱15/km — km 8+
```

Code: `lib/data/fare/services/twg_ncr_moto_fare_matrix.dart`

**Example:** PITX → One Ayala billed **9.87 km** → **₱143** (field sample).

## JoyRide — V3 + Field Anchor

Workbook anchors at 4.5, 5.25, 12.25, 21.0 km. **Gap at 8–12 km** caused under-estimates.

**PITX → One Ayala (JoyRide app price breakdown, June 2026):**

| km | min | fare |
|---:|---:|---:|
| **12.3** | **29** | **₱169** |

Implemented as anchor `{ distanceKm: 12.3, fare: 169 }` + `providerDistancesKm.joyride: 12.3`.

Screenshot path: `reference/field-samples/joyride_pitx_one_ayala_price_breakdown.png`

## Per-Provider Billed Distance (Partial V4)

Same pickup/dropoff can have **different billed km per provider**:

| Corridor | Move It km | JoyRide km |
|---|---:|---:|
| PITX → One Ayala | 9.87 | **12.3** |

```text
lib/data/fare/models/billed_distance_result.dart
lib/data/fare/services/billed_distance_resolver.dart
lib/data/services/ncr_places_index.dart
lib/features/searching/searching_screen.dart  → resolveAll() before FareEngine
lib/data/fare/services/fare_engine.dart     → quotesForRequest(mapRouteKm, billedDistances)
lib/data/models/provider_quote.dart         → mapRouteKm vs distanceKm (billed)
```

Map uses OSRM/GraphHopper polyline; quote cards show **per-provider km**.

## Routing (distance input)

Chain: precomputed corridor (single km only) → GraphHopper → OSRM → haversine.

- OSRM `/nearest` snap when GraphHopper off
- OSRM `alternatives=true` + `RouteCandidateSelector` (main-road preference)
- Corridors with `providerDistancesKm` skip precomputed polyline; OSRM draws map

See report §16, §22.

## Calibration Anchors (V3 + field)

| Provider | 4.5 km | 5.25 km | 12.3 km (field) | 12.25 km | 21.0 km |
|---|---:|---:|---:|---:|---:|
| Angkas cash | ₱64 | ₱72 | — | ₱198 | ₱280 |
| Move It | TWG | TWG | TWG @ 9.87→₱143 | TWG | TWG |
| JoyRide cash | ₱64.20 | ₱71 | **₱169** | ₱196.80 | ₱277 |

## Time Adjustment (V3)

| Provider | Morning | Midday | Afternoon | Evening | Night |
|---|---:|---:|---:|---:|---:|
| Angkas | 0 | 0 | 0 | 0 | 0 |
| JoyRide | 0 | +₱1 | 0 | −₱1 | 0 |
| Move It | +₱4.08 | −₱3.09 | −₱2.34 | +₱6.33 | −₱2.84 |

Move It time residuals **do not apply** when `pricingModel: twg_ncr_matrix`.

## Confidence Rules

| Confidence | Conditions |
|---|---|
| High | Known provider/payment, 4.5–21 km, corridor or GraphHopper km, Angkas/JoyRide cash |
| Medium | OSRM road distance, Move It TWG, interpolated between anchors |
| Low | Outside range, haversine only, JoyRide card fallback, uncalibrated mid-band JoyRide |

## Code Layout

```text
lib/data/fare/
├── models/
│   ├── fare_anchor.dart
│   ├── fare_calibration.dart
│   └── fare_estimate.dart
└── services/
    ├── fare_engine.dart
    ├── twg_ncr_moto_fare_matrix.dart
    └── time_context.dart

lib/data/routing/…
lib/data/services/ncr_places_index.dart
```

## Tests

```text
test/fare_engine_test.dart
test/fare_engine_dataset_fit_test.dart
test/ncr_calibrated_routes_test.dart
test/route_candidate_selector_test.dart
```

## Sampling Needed Next

- Angkas **PITX → One Ayala** price breakdown (km + ₱138 fare)
- Move It km line item on same route (confirm 9.87)
- More 8–12 km corridors with **per-provider km**
- Rainy / rush-hour receipts
- JoyRide card/cashless

## Explicit Non-Goals

- Live provider fare APIs
- Scraping provider apps
- Global distance multipliers without ≥3 samples per provider
- In-app mock partner booking UI

See [roadmap.md](roadmap.md), [map.md](map.md), [handoff.md](handoff.md).
