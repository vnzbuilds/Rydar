# RYDAR Fare Estimation Algorithm — Consolidated V1/V2/V3 Report

Last updated: 2026-06-02 (PITX → One Ayala field samples; per-provider billed km; route selection v2)

This is the canonical reference for RYDAR's MVP motorcycle-taxi fare estimation. It merges:

- **V1** — calibrated distance-band algorithm from the initial dataset
- **V2** — minimum-fare guard for short trips
- **V3** — latest workbook analysis from `RYDAR_ PRICE DATASET(3).xlsx`
- **Routing layer (2026-06)** — GraphHopper + OSRM (`driving`) + haversine; pin snap; corridor route selector; **per-provider billed km** on known corridors

RYDAR must remain independent from ride-hailing fare APIs. Fare estimates are computed on-device from bundled calibration assets and a local/self-hosted routing stack for distance input.

---

## 1. Product / MVP Context

RYDAR is a Philippine ride-hailing fare comparison app.

MVP scope:

```text
Region: NCR / Metro Manila first
Mode: Motorcycle taxi only
Providers: Angkas, JoyRide, Move It
Fare source: RYDAR-owned dataset + on-device algorithm
Booking: external provider app launch / store fallback
No live fare APIs, no scraping, no fake partner booking UI required for estimate generation
```

The model should be explainable and conservative. Do **not** force a machine-learning surge model yet because the data is still small.

---

## 2. Dataset Versions

### V1 dataset

Source: earlier workbook / normalized CSV.

```text
Total observations: 80
Providers: Angkas, Move It, JoyRide
Routes: 4 route-distance bands
Weather: Sunny / Cloudy only
Vouchers: none
Add-ons: none
```

V1 established the calibrated distance-band model.

### V2 update

V2 fixed unrealistic short-distance estimates caused by backward linear extrapolation below the first dataset anchor at 4.5 km.

Core V2 rule:

```text
Never extrapolate below the first anchor without a minimum-fare guard.
```

### V3 dataset

Source:

```text
reference/RYDAR_ PRICE DATASET(3).xlsx
```

Parsed V3 observations:

| Provider | Cash observations | Card observations | Notes |
|---|---:|---:|---|
| Angkas | 20 | 20 | Cash/card available; stable prices |
| Move It | 19 | 19 | Cash/card same; dynamic by time |
| JoyRide | 20 | 0 | Cash-only; one new low R1 value |

Total parsed observations:

```text
98 fare observations
```

A normalized V3 CSV was generated for review:

```text
reference/rydar_normalized_price_dataset_v3.csv
```

---

## 3. Route Coverage

The dataset still covers four NCR route bands.

| Route | Type | Pickup | Dropoff | Distance range | Modeling midpoint |
|---|---|---|---|---|---:|
| R1 | short | Glorietta 4, Makati | Hippodromo St. Circuit Makati | 4.0–5.0 km | 4.5 |
| R2 | medium | Greenbelt 1, Makati | BGC Portal | 4.5–6.0 km | 5.25 |
| R3 | long | University of Santo Tomas | UP Town Center, Katipunan Avenue | 11.0–13.5 km | 12.25 |
| R4 | boundary_long | Ayala Triangle Gardens, Makati | Festival Mall Alabang Entrance 1 | 19.0–23.0 km | 21.0 |

Because exact app-routed kilometers are not in the workbook, RYDAR uses the midpoint as the calibration distance.

---

## 4. V3 Calibration Anchors

Use mean observed fare per provider + payment + route midpoint.

| Provider | Payment | 4.5 km | 5.25 km | 12.25 km | 21.0 km |
|---|---|---:|---:|---:|---:|
| Angkas | Cash | ₱64.00 | ₱72.00 | ₱198.00 | ₱280.00 |
| Angkas | Card | ₱67.00 | ₱75.00 | ₱206.00 | ₱291.00 |
| Move It | Cash | ₱67.75 | ₱76.60 | ₱213.80 | ₱291.20 |
| Move It | Card | ₱67.75 | ₱76.60 | ₱213.80 | ₱291.20 |
| JoyRide | Cash | ₱64.20 | ₱71.00 | ₱196.80 | ₱277.00 |

**Field anchor (June 2026, not in original V3 workbook):** PITX → One Ayala **12.3 km / ₱169** (JoyRide app price breakdown). Stored in `fare_calibrations.json` and used when billed km = 12.3.

### Key V3 differences vs V1

- Angkas anchors are unchanged and still perfectly stable.
- Move It changed slightly:
  - R2 mean increased from ₱75.50 to ₱76.60.
  - R3 mean changed from ₱214.00 to ₱213.80.
  - R4 mean increased from ₱289.25 to ₱291.20.
- JoyRide changed slightly:
  - R1 mean decreased from ₱65.00 to ₱64.20 because of one ₱61 sample.
  - R3 mean decreased from ₱197.00 to ₱196.80.

---

## 5. Final MVP Formula

The current MVP fare formula is:

```text
Fare(provider, payment, route, time)
= max(
    round(
      ShortDistanceAwareInterpolatedFare(provider, payment, RoutingDistanceKm(pickup, dropoff))
      + TimeAdjustment(provider, timeBlock)
    ),
    HardNcrMinimumFare,
    ProviderMinimumFare(provider, payment)
  )
```

Where:

```text
HardNcrMinimumFare = ₱50
MinimumFareDistanceKm = 2.0 km
KnownAnchorToleranceKm = ±0.25 km
```

---

## 6. Distance Fare Logic

### 6.1 Known route anchor

If estimated distance is close to a known anchor:

```text
abs(distanceKm - anchorKm) <= 0.25
```

use the anchor fare directly.

### 6.2 Between anchors

Use linear interpolation:

```text
fare = f1 + ((f2 - f1) / (d2 - d1)) × (distanceKm - d1)
```

### 6.3 Short-distance guard from V2

Do **not** extrapolate backward below 4.5 km from the first two dataset points.

Use a synthetic minimum-fare anchor:

```text
If distanceKm <= 2.0:
    fare = providerMinimumFare

If 2.0 < distanceKm < 4.5:
    fare = interpolate(
        (2.0 km, providerMinimumFare),
        (4.5 km, firstDatasetAnchorFare)
    )
```

This prevents unrealistic fares like ₱20 for short routes.

### 6.4 Above last anchor

For distance above 21.0 km, extrapolate from the last segment but mark confidence low because the dataset does not cover >23 km routes.

---

## 7. Minimum Fare Constants

Use these minimums in MVP:

```json
{
  "hardMinimumFare": 50,
  "minimumFareDistanceKm": 2.0,
  "providerMinimumFares": {
    "angkas": { "cash": 60, "card": 63 },
    "moveit": { "cash": 51, "card": 51 },
    "joyride": { "cash": 65, "card": 65 }
  }
}
```

Reasoning:

| Provider | Floor | Reason |
|---|---:|---|
| Hard NCR minimum | ₱50 | Public motorcycle taxi base-fare references. |
| Angkas cash | ₱60 | Public short-route check and avoids underpricing. |
| Angkas card | ₱63 | Cashless/card is consistently higher than cash. |
| Move It cash/card | ₱51 | Public base-fare reference; cash/card same in RYDAR data. |
| JoyRide cash/card fallback | ₱65 | RYDAR dataset begins near ₱65 and no card samples exist. |

---

## 8. Payment Method Rules

User can select:

```text
Cash or Card
```

| Provider | Cash behavior | Card behavior |
|---|---|---|
| Angkas | V3 cash anchors | V3 card anchors |
| Move It | TWG matrix × routed km | Same as cash |
| JoyRide | V3 cash anchors | Cash fallback, low confidence |

### Move It — TWG published matrix (in-app)

Move It displays the LTFRB/TWG **Metro Manila motorcycle taxi fare matrix** in-app. RYDAR uses this for Move It estimates (`pricingModel: twg_ncr_matrix` in `fare_calibrations.json`), not V3 anchor interpolation:

```text
≤ 2.0 km     → ₱50 base
2.0–7.0 km   → ₱50 + ₱10 × (km − 2)
> 7.0 km     → ₱50 + ₱50 + ₱15 × (km − 7)
```

Implementation: `lib/data/fare/services/twg_ncr_moto_fare_matrix.dart`

Cash and card share the same matrix. No V3 time residual is added on top (the matrix is the quoted regulatory fare). **Distance accuracy still matters** — e.g. 6.2 km → ₱92, 6.84 km → ₱98.

Do not invent JoyRide card pricing until real card/cashless samples exist.

---

## 9. Time Adjustment — V3

Time adjustment is calculated as:

```text
TimeAdjustment(provider, timeBlock)
= average(actual fare - provider/payment/route midpoint mean)
```

### V3 residual table

| Provider | Morning | Midday | Afternoon | Evening | Night |
|---|---:|---:|---:|---:|---:|
| Angkas | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| Move It | +4.08 | -3.09 | -2.34 | +6.33 | -2.84 |
| JoyRide | 0.00 | +1.00 | 0.00 | -1.00 | 0.00 |

### Interpretation

- Angkas remains stable across sampled times.
- Move It still has the strongest time effect, especially morning/evening.
- JoyRide has tiny observed residuals. Applying ±₱1 is acceptable but should be considered low impact.

---

## 10. Confidence Rules

| Confidence | Conditions |
|---|---|
| High | Known provider/payment, distance 4.5–21 km, no voucher/add-on, Sunny/Cloudy, Angkas or JoyRide cash. |
| Medium | New route inside 4.5–21 km, Move It estimate with time residual, or route uses non-exact distance estimate. |
| Low | Distance <4.5 or >21 km, outside NCR, rainy/weather surge, voucher/add-on, JoyRide card, or haversine-only distance (`usedFallback = true`). |

MVP should display estimates as whole pesos only:

```text
Display: ₱64
Do not display: ₱64.00
```

---

## 11. Distance Estimation — Current Production Behavior

Fare accuracy depends heavily on **routed distance (km)**, not straight-line map distance. Provider apps compute fare from motorcycle-specific road graphs with pin snapping, one-way rules, and traffic-aware path choice. RYDAR approximates that input using a layered routing stack, then feeds the result into the V3 fare engine.

### 11.1 Current provider chain

```text
1. PrecomputedCorridorRoutingProvider   — V3 dataset route midpoints only (high confidence)
2. GraphHopperRoutingProvider           — self-hosted motorcycle profile (when configured)
3. OsrmRoutingProvider                  — public OSRM **driving** profile; alternatives + corridor selector
4. HaversineFallbackRoutingProvider     — straight-line × roadDistanceFactor (offline last resort)
```

Implementation:

```text
lib/data/routing/routing_service.dart
lib/data/routing/routing_server_config.dart
lib/data/routing/providers/precomputed_corridor_routing_provider.dart
lib/data/routing/providers/graphhopper_routing_provider.dart
lib/data/routing/providers/osrm_routing_provider.dart
lib/data/routing/providers/haversine_fallback_routing_provider.dart
lib/data/routing/services/pin_snap_service.dart
```

Search flow (`lib/features/searching/searching_screen.dart`):

```text
1. User confirms pickup, dropoff, payment.
2. RoutingService.route(pickup, dropoff)
3. If GraphHopper base URL is configured:
      snap pickup/dropoff to nearest road (GraphHopper /nearest)
4. Try each RoutingProvider in order; first non-null result wins.
5. FareEngine.quotesForRequest(distanceKm, durationMin, usedHaversineDistance, inNcr)
6. Store RoutingResult in RideSession.activeRouting for comparison UI.
```

### 11.2 What each routing source provides

| Source | `providerName` | UI label | Confidence | When used |
|---|---|---|---|---|
| Precomputed corridor | `precomputed_corridor` | Calibrated corridor | high | Labels match a V3 dataset route pair |
| Self-hosted GraphHopper | `graphhopper` | Self-hosted motorcycle route | high | `RYDAR_ROUTING_BASE_URL` set and server reachable |
| Public OSRM | `osrm` | OSRM road route | medium | GraphHopper unavailable; snapped endpoints |
| Haversine fallback | `haversine_fallback` | Straight-line estimate | low | All network routing failed or offline |

### 11.3 Haversine fallback formula

When all network providers fail:

```text
straightLineKm = haversine(pickup, dropoff)
distanceKm = clamp(straightLineKm × roadDistanceFactor, 1.0, 60.0)
roadDistanceFactor = 1.45   (from assets/data/places_ncr.json)
durationMin = round(distanceKm × 4.2 + 8)
usedFallback = true
```

Precomputed corridor distances for the four V3 dataset routes live in `assets/data/places_ncr.json` under `calibratedRoutes` (not hardcoded in Dart).

### 11.4 Provider apps vs RYDAR routing (expectation gap)

| Factor | Move It / Angkas / JoyRide | RYDAR (current) |
|---|---|---|
| Map engine | GrabMaps (Move It), proprietary + Google (Angkas) | OSM via GraphHopper / OSRM |
| Travel mode | Motorcycle + traffic | GraphHopper `motorcycle`; OSRM **`driving`** fallback |
| Pin handling | Terminal lane / accessible road side | GraphHopper `/nearest` when self-hosted |
| Fare formula | TWG distance matrix + app adjustments | V3 anchors + time residuals |

RYDAR will **not** match provider km exactly until enough real samples exist for V4 distance correction. Do **not** hardcode one-off route fares in app logic.

Do not confuse **trip duration** with **driver pickup ETA**. RYDAR does not model dispatch/supply ETA in MVP.

---

## 12. Current Bundled Asset Values

The app bundles:

```text
assets/data/fare_calibrations.json      — V3 provider/payment/distance anchors
assets/data/time_adjustments.json       — V3 time-block residuals
assets/data/places_ncr.json             — NCR landmarks, roadDistanceFactor, calibratedRoutes
```

### 12.1 `places_ncr.json` (geocoding + routing hints only — no fares)

Purpose: offline place autocomplete and routing configuration. **No prices** are stored here.

```text
region, bounds                    — NCR bounding box
roadDistanceFactor: 1.45          — haversine fallback multiplier
landmarks[]                       — One Ayala, PITX, MOA, BGC, NAIA T3, etc.
calibratedRoutes[]                — token-matched V3 dataset route pairs → distanceKm
```

Place search uses Nominatim + bundled landmarks via `NcrPlacesIndex`. Pricing always comes from `RoutingService` + `FareEngine`.

Files: `lib/data/services/place_search_service.dart`, `lib/data/services/ncr_places_index.dart`

### 12.2 Fare calibration assets

`fare_calibrations.json` and `time_adjustments.json` load at startup via `FareEngine.loadFromAssets()` in `lib/data/fare/services/fare_engine.dart`. Register all asset paths in root `pubspec.yaml`.

---

## 13. Data Needed Next

To improve beyond V3, collect:

```text
sample_id,date,time,app,route_id,pickup,dropoff,
pickup_lat,pickup_lng,dropoff_lat,dropoff_lng,
exact_app_distance_km,eta_min,pickup_eta_min,
payment_method,quoted_fare,voucher_used,add_on_used,
weather,notes,screenshot_filename,rydar_routed_km,routing_source
```

Most important missing fields:

- **exact app-shown kilometers** (from ride receipt)
- **route screenshot** (compare polyline to RYDAR map)
- rainy samples
- JoyRide card/cashless samples
- more short routes below 4 km
- **more routes between 6–10 km** (mid-distance gap — see §20)
- more routes beyond 23 km
- repeated same-minute samples across all providers

New samples → reference dataset → recalibrate JSON assets. Never add route-specific fare overrides in Dart.

---

## 14. Recommended Implementation Summary For Other AI Agents

Use this algorithm, not a generic ML model:

```text
Input: provider, paymentMethod, pickup, dropoff, timestamp

1. RoutingService.route(pickup, dropoff):
     a. Snap pins via GraphHopper /nearest if self-hosted URL configured.
     b. Try precomputed corridor → GraphHopper → OSRM → haversine fallback.
     c. Return distanceKm, durationMin, polyline, providerName, confidence, usedFallback.
2. Determine payment key: cash/card.
3. Select provider/payment V3 anchors.
4. If distance <= 2.0 km: base = providerMinimumFare
5. Else if distance < 4.5 km: base = interpolate((2.0, floor), firstAnchor)
6. Else if distance within ±0.25 km of anchor: base = anchor fare
7. Else if between anchors: base = linear interpolation
8. Else: extrapolate; mark low confidence
9. Add V3 time adjustment.
10. Round to nearest peso; apply minimum floors.
11. Return fare, confidence, note (JoyRide card = cash fallback).
12. Display whole pesos; show routing source + map on comparison screen.
```

Do not:

- call live provider fare APIs
- scrape apps or automate provider UIs
- hardcode one-off route prices in Dart
- produce decimal fare display
- show driver pickup ETA
- backward-extrapolate below 4.5 km without floors

---

## 15. V3 Validation Snapshot

Against the V3 workbook:

- Angkas remains exact with distance/payment anchors.
- Move It is best represented by distance anchors + time residuals.
- JoyRide is nearly fixed; V3 suggests only small ±₱1 time residuals.
- The biggest remaining modeling error is **route-distance accuracy**, not fare interpolation.

Recommended production priority:

```text
1. Keep V3 calibrated fare assets.
2. Run self-hosted GraphHopper for motorcycle OSM routing (see §16).
3. Collect mid-distance samples (6–10 km) with receipt km + screenshots.
4. Add JoyRide card samples and rainy samples.
5. Introduce V4 provider distance correction when enough data exists (see §21).
```

---

## 16. Self-Hosted GraphHopper Routing

RYDAR uses **free self-hosted GraphHopper** as the preferred road-routing engine when a base URL is configured at build time. Public OSRM remains the automatic fallback when GraphHopper is unreachable.

### 16.1 Why GraphHopper (not public OSRM alone)

Public OSRM often returns **short chord routes** (e.g. direct SLEX → EDSA) that do not match motorcycle apps routing via one-way networks and longer corridor paths (e.g. via Pasay / MOA). GraphHopper on a **local Metro Manila / Philippines OSM extract** with a **motorcycle custom model** supports:

```text
/route   — road distance, duration, GeoJSON polyline
/nearest — snap pickup/dropoff pins to routable roads
```

### 16.2 Docker setup (developer machine)

```text
tools/routing/docker-compose.yml
tools/routing/graphhopper-data/config.yml
tools/routing/graphhopper-data/motorcycle.json
tools/routing/start-graphhopper.ps1
```

```powershell
cd tools/routing
.\start-graphhopper.ps1              # Metro Manila OSM (BBBike, fast)
.\start-graphhopper.ps1 -Region Full # Full Philippines (large)
.\start-graphhopper.ps1 -Logs
```

First run imports `map.osm.pbf` into `graph-cache/` (expect **10–30 min** for NCR). API: **port 8989**. Health: `curl http://localhost:8989/health`

### 16.3 Build-time routing URL

```text
--dart-define=RYDAR_ROUTING_BASE_URL=http://<LAN-IP>:8989
```

```powershell
.\run.ps1 -InstallOnly -RoutingUrl "http://192.168.0.111:8989"
```

Debug Android **emulator** default (no dart-define): `http://10.0.2.2:8989`. **Physical device** requires explicit `-RoutingUrl`.

Config: `lib/data/routing/routing_server_config.dart`

### 16.4 GraphHopper API

```text
GET {baseUrl}/route?profile=motorcycle&points_encoded=false&locale=en
    &point={pickupLat},{pickupLng}&point={dropoffLat},{dropoffLng}

GET {baseUrl}/nearest?point={lat},{lng}
```

```text
distanceKm   = paths[0].distance / 1000
durationMin  = round(paths[0].time / 60000)
providerName = "graphhopper"
confidence   = high
```

Motorcycle model: `tools/routing/graphhopper-data/motorcycle.json` (`distance_influence: 70`).

Motorcycle model: `tools/routing/graphhopper-data/motorcycle.json` (`distance_influence: 90`; penalizes `residential` / `service` roads; boosts `trunk` / `primary`).

### 16.5 Public OSRM fallback

**Endpoint snap (always when GraphHopper URL is not set):**

```text
GET https://router.project-osrm.org/nearest/v1/driving/{lng},{lat}?number=1
```

Moves pins off terminal / mall centroids onto routable edges (e.g. PITX → **South Luzon Expressway**).

**Route request:**

```text
https://router.project-osrm.org/route/v1/driving/{pickupLng},{pickupLat};{dropoffLng},{dropoffLat}
  ?overview=full&geometries=geojson&alternatives=true&steps=false
```

Profile is **`driving`** (NCR moto taxis use car-class arterials more than OSRM `bike` shortcuts).

When multiple routes return, `RouteCandidateSelector` picks the path with **fewer sharp turns** and **longer average segment length** (main-road-like), not the alley zigzag.

`providerName = "osrm"`, `confidence = medium`.

Files: `lib/data/routing/providers/osrm_routing_provider.dart`, `lib/data/routing/services/osrm_nearest_service.dart`, `lib/data/routing/services/route_candidate_selector.dart`

### 16.6 Provider abstraction and chain

```text
RoutingProvider.getRoute(pickup, dropoff) -> RoutingResult?

RoutingResult: distanceKm, durationMin, polyline, providerName, confidence, usedFallback, sourceLabel
```

Chain: precomputed corridor → GraphHopper (if URL set) → OSRM → haversine.

### 16.7 End-to-end flow

```text
1. User selects pickup, dropoff, payment.
2. Snap pins (GraphHopper /nearest if configured; else OSRM /nearest).
3. RoutingService tries providers in order (corridor without per-provider split → OSRM/GraphHopper polyline).
4. If calibrated corridor has providerDistancesKm, each quote uses that provider's billed km; else routed km.
5. FareEngine: Move It → TWG matrix; Angkas/JoyRide → V3 anchors + time adjustment.
6. Output whole-peso estimates; store RoutingResult for map UI (OSRM/GraphHopper polyline).
```

### 16.8 Confidence impact

| Routing result | Effect |
|---|---|
| Precomputed V3 corridor | High route-distance input |
| GraphHopper motorcycle | High route-distance input |
| OSRM public | Medium |
| Haversine fallback | Low (`usedHaversineDistance = true`) |

### 16.9 Limitations

GraphHopper on OSM does **not** replicate GrabMaps (Move It), Angkas proprietary routing, live traffic, surge, or exact terminal lane selection. Routing inputs only — not fare sources.

---

## 17. Pin Snapping

When GraphHopper is configured, `PinSnapService` calls `/nearest` for pickup and dropoff before routing. Reduces error when geocodes land on landmark centroids vs routable road edges (e.g. PITX terminal area). On failure, original coordinates are kept.

File: `lib/data/routing/services/pin_snap_service.dart`

---

## 18. Route Preview Map (Comparison Screen)

`RideSession.activeRouting` stores the full `RoutingResult` after search. Comparison screen shows:

- Read-only map with route polyline
- Cyan = pickup, red = dropoff
- `{distanceKm} km · {durationMin} min · {sourceLabel}`
- Warning if `usedFallback`

Files: `lib/shared/widgets/route_preview_map.dart`, `lib/features/comparison/comparison_screen.dart`

---

## 19. Place Search (Geocoding Only)

`PlaceSearchService` resolves names to coordinates. **No fares.**

```text
1. Local match: assets/data/places_ncr.json landmarks
2. Remote: Nominatim (Philippines-biased)
3. Dedupe; return up to 10 results
```

---

## 20. Case Study — PITX → One Ayala (Field Samples, June 2026)

This corridor is the primary **mid-distance (≈10–12 km)** validation route used during MVP tuning. It exposed three separate problems: **routing shape**, **Move It TWG distance**, and **JoyRide using a different billed km than Move It**.

### 20.1 Route

```text
Pickup:  PITX / PITX STATION / Parañaque Integrated Terminal Exchange
Dropoff: One Ayala, Ayala Avenue, Makati
Mode:    Motorcycle taxi (MC Taxi / MotoTaxi)
Payment: Cash (user comparisons)
```

### 20.2 Provider app evidence (screenshots)

Save copies under `reference/field-samples/` (see that folder's README). Markdown embeds use relative paths from the repo root.

#### JoyRide — Price Breakdown (canonical km + fare)

![JoyRide PITX → One Ayala price breakdown](field-samples/joyride_pitx_one_ayala_price_breakdown.png)

*If the image is missing locally, copy the JoyRide app screenshot into the path above.*

| Field | JoyRide app value |
|---|---|
| Route label | PITX STATION → One Ayala (Ayala…) |
| Service | MC Taxi |
| **Distance** | **12.3 km** |
| **Duration** | **29 min** |
| Fare | ₱169 |
| Promo | ₱0 |
| **Total** | **₱169** |

This screenshot is the **authoritative JoyRide billed distance** for this corridor. RYDAR must not use Move It's km for JoyRide on this trip.

#### Move It — app fare (user field check)

![Move It PITX → One Ayala](field-samples/moveit_pitx_one_ayala.png)

| Field | Move It app (user report) | RYDAR TWG back-solve |
|---|---:|---:|
| Fare | **₱143** | ₱143 at **9.87 km** |
| Implied billed km | (use receipt breakdown when captured) | **9.87 km** from TWG inverse |

TWG Metro Manila matrix (Move It in-app):

```text
₱50  — first 2 km included
+₱10/km — km 3 through 7
+₱15/km — km 8 and above
```

Check: `9.87 km → ₱50 + ₱50 + 15×(9.87−7) = ₱143.05 ≈ ₱143` ✓

#### Angkas — GrabMaps route (reference)

![Angkas PITX → One Ayala GrabMaps route](field-samples/angkas_pitx_one_ayala.png)

| Field | Angkas app (user screenshot) |
|---|---|
| Map engine | GrabMaps |
| Service | Standard Mototaxi |
| Fare | **₱138.00** |
| Driver ETA | ~4 min away |
| Route shape | Main-road corridor (north from PITX, east, northeast via arterial network — not residential zigzag) |

Angkas **billed km not yet captured** from a price-breakdown screen. Add when available.

#### RYDAR — before per-provider km fix

![RYDAR comparison before calibration](field-samples/rydar_pitx_one_ayala_comparison.png)

| Field | RYDAR (OSRM-only era) | Gap vs apps |
|---|---|---|
| Routed km | ~9.58 km (OSRM driving, unsnapped / alley-prone) | Shorter than JoyRide **12.3 km** |
| Move It estimate | ~₱139 | **₱4 low** vs app ₱143 |
| JoyRide estimate | ~₱150 | **₱19 low** vs app ₱169 |
| Map label | OSRM road route | Polyline sometimes zigzagged through side streets |

### 20.3 Root causes

| Issue | Cause | Fix implemented |
|---|---|---|
| Move It ₱139 vs ₱143 | Routed **~9.6 km** vs Move It billed **~9.87 km** | Corridor `providerDistancesKm.moveit: 9.87` + TWG |
| JoyRide ₱150 vs ₱169 | Used **same km as Move It**; V3 had **no anchor** near 12 km; linear interp between 5.25 km and 12.25 km underestimates | `providerDistancesKm.joyride: 12.3` + anchor **12.3 km / ₱169** |
| Ugly / short OSRM line | Unsnapped pins; single OSRM alternative; residential shortcuts | OSRM `/nearest` snap; `alternatives=true`; `RouteCandidateSelector` |
| One map km for all providers | Single `routing.distanceKm` fed to every quote | **Per-provider billed km** on calibrated corridors |

**Key insight:** For the **same pickup and dropoff**, providers may show **different billed kilometers** (Move It **9.87** vs JoyRide **12.3** on PITX → One Ayala). This is not a bug in TWG or V3 alone — it is **provider-specific trip metering**.

### 20.4 Implemented calibration (bundled assets)

**`assets/data/places_ncr.json`** — calibrated corridor:

```json
{
  "fromTokens": ["pitx", "paranaque integrated", "terminal exchange", "pitx station"],
  "toTokens": ["one ayala", "ayala avenue", "ayala ave"],
  "distanceKm": 9.87,
  "providerDistancesKm": {
    "moveit": 9.87,
    "joyride": 12.3
  },
  "note": "Field samples 2026-06: Move It ₱143; JoyRide 12.3 km / ₱169 / 29 min"
}
```

When `providerDistancesKm` is present:

- **Fares** use each provider's km via `BilledDistanceResolver` → `FareEngine.quotesForRequest(billedDistances: ...)`.
- **Map polyline** still comes from OSRM/GraphHopper (precomputed corridor returns `null` so the road path is drawn).
- **Quote cards** may show **different km per provider** (e.g. Move It 9.9 km, JoyRide 12.3 km).

**`assets/data/fare_calibrations.json`** — JoyRide anchor added from JoyRide breakdown:

```json
{ "distanceKm": 12.3, "fare": 169 }
```

**Anchor tolerance:** if multiple anchors fall within ±0.25 km, the **closest** anchor wins (so 12.3 km → ₱169, not the V3 UST route anchor at 12.25 km / ₱196.80).

### 20.5 Expected RYDAR output (after fix)

| Provider | Billed km (PITX → One Ayala) | Formula | Expected fare |
|---|---:|---|---:|
| Move It | 9.87 | TWG matrix | **₱143** |
| JoyRide | 12.3 | V3 anchor 12.3 / ₱169 | **₱169** (±₱1 time residual) |
| Angkas | OSRM/GraphHopper until sample added | V3 interpolation | TBD — collect km + fare |

### 20.6 What still does not match automatically

```text
JoyRide 29 min vs RYDAR ~13 min OSRM duration   → display-only; not used in fare
Angkas ₱138 vs Move It ₱143 vs JoyRide ₱169     → different formulas + different km
GrabMaps / Angkas proprietary routing           → not replicable on OSM alone
Live surge, promo, rain                           → not in MVP model
```

### 20.7 How to add the next provider on this route

1. Screenshot **price breakdown** with **km**, **minutes**, **fare**.
2. Add `providerDistancesKm.angkas` (or other code) to the corridor in `places_ncr.json`.
3. Add JoyRide-style **anchor row(s)** to `fare_calibrations.json` if interpolation would miss the fare.
4. Add a row to `reference/rydar_normalized_price_dataset_v3.csv` (future V4 export).
5. Run `flutter test` — `fare_engine_test.dart`, `ncr_calibrated_routes_test.dart`.

**Do not** hardcode a one-off fare override in Dart.

---

## 21. Per-Provider Billed Distance (Partial V4)

V4 originally planned a global multiplier:

```text
billed_km = routed_km × ProviderDistanceCorrection(provider)
```

June 2026 implementation is **corridor-specific** and **data-backed only**:

```text
assets/data/places_ncr.json → calibratedRoutes[].providerDistancesKm
lib/data/services/ncr_places_index.dart → providerBilledDistanceKm()
lib/data/fare/services/billed_distance_resolver.dart → resolve() / resolveAll()
lib/features/searching/searching_screen.dart → BilledDistanceResolver before FareEngine
lib/data/fare/services/fare_engine.dart → quotesForRequest(mapRouteKm, billedDistances)
lib/data/models/provider_quote.dart → mapRouteKm, distanceKm (billed), billedDistanceSource
```

Rules:

- If a corridor match exists and `providerDistancesKm` has an entry → use it for that provider's fare and quote card km.
- Else → use `RoutingService` routed km for all providers.
- If a corridor has **only** a single `distanceKm` (legacy V3 routes) → precomputed corridor may still short-circuit routing for distance; all providers share that km.

Do not invent multipliers without field samples.

---

## 22. Route Selection Optimization (June 2026)

### 22.1 Problem

Public OSRM from raw geocodes often produced **residential zigzag** polylines (~9.6 km) whereas Angkas/GrabMaps showed **arterial corridors**. Fare error followed wrong km for Move It; JoyRide had an additional **longer billed km** even when routing improved.

### 22.2 Mitigations

| Layer | Behavior |
|---|---|
| OSRM `/nearest` | Snap pickup/dropoff to drivable edge before routing |
| GraphHopper `/nearest` | Same when `RYDAR_ROUTING_BASE_URL` set; `profile=motorcycle` |
| OSRM `alternatives=true` | Up to 3 candidate paths |
| GraphHopper `alternative_route` | Up to 3 paths when self-hosted |
| `RouteCandidateSelector` | Score candidates: penalize sharp turns + high sinuosity; prefer long segments |
| `motorcycle.json` | Down-rank `residential`, `service`, `living_street`; up-rank `trunk`, `primary` |
| Per-provider km | Corrects fare when OSRM km ≠ app billed km on known corridors |

### 22.3 Map UI

- Basemap: Carto **Voyager** (light mode) via `lib/core/constants/map_tiles.dart`
- Route polyline: lime with **dark shadow underlay** for contrast on light tiles
- Footer: `{km} · {min} · {sourceLabel}`; warning if haversine fallback

---

## 23. V4 Roadmap (Remaining)

```text
Global billed_km = routed_km × ProviderDistanceCorrection(provider)   [needs N≥3 routes per provider]
Angkas PITX → One Ayala providerDistancesKm + anchor
Rain / surge / promo layers
JoyRide published matrix (if LTFRB/TWG equivalent found)
GraphHopper always-on on dev LAN for polyline parity
```

Per-corridor `providerDistancesKm` (§21) is the current incremental approach.

---

## 24. Build, Deploy, and Tests

```text
run.ps1 / tools/run-android.ps1     — APK install; -RoutingUrl for GraphHopper
tools/routing/start-graphhopper.ps1
```

Oppo/ColorOS: use release builds. Android allows cleartext HTTP to LAN GraphHopper via `network_security_config.xml` (R&D only).

```bash
flutter analyze && flutter test
```

Tests: `fare_engine_test.dart`, `fare_engine_dataset_fit_test.dart`, `routing_service_test.dart`, `graphhopper_routing_test.dart`, `route_candidate_selector_test.dart`, `ncr_calibrated_routes_test.dart`

---

## 25. Algorithm Fit Test — V3 Dataset Validation

A dataset-level regression test now validates `FareEngine` against the normalized V3 workbook export:

```text
test/fare_engine_dataset_fit_test.dart
reference/rydar_normalized_price_dataset_v3.csv
```

The test loads all 98 normalized V3 observations and runs the production `FareEngine` using:

```text
providerCode
paymentMethod
distanceKm = km_mid
timeBlock
inNcr = true
usedHaversineDistance = false
```

### 25.1 Validation expectations

The regression test verifies:

```text
V3 dataset row count = 98
Providers = Angkas, Move It, JoyRide
Angkas in-sample mean absolute error = 0
JoyRide in-sample mean absolute error <= ₱1.00
Move It in-sample mean absolute error <= ₱3.00
Overall in-sample mean absolute error <= ₱1.25
Maximum absolute error <= ₱11.00
```

### 25.2 Current measured fit

Current measured fit from V3 calibration assets:

| Provider | Rows | Mean absolute error | Max absolute error | Interpretation |
|---|---:|---:|---:|---|
| Angkas | 40 | ₱0.00 | ₱0.00 | Exact fit; no time residual needed. |
| Move It | 38 | ~₱2.74 | ₱11.00 | Good fit for a time-adjusted mean model; remaining error is sample-level variation. |
| JoyRide | 20 | ~₱0.65 | ₱4.00 | Very close; tiny residuals only. |
| Overall | 98 | ~₱1.19 | ₱11.00 | Passes MVP in-sample validation. |

### 25.3 Meaning of this test

This test proves the on-device **V3 fare formula** reproduces the controlled RYDAR dataset. It does **not** prove live provider fare parity on arbitrary NCR routes.

External accuracy depends on:

```text
GraphHopper / OSRM / haversine distance vs provider app km
per-provider billed km on calibrated corridors (§21)
exact receipt kilometers + price-breakdown screenshots (§20)
PITX → One Ayala partially covered: Move It 9.87 km, JoyRide 12.3 km
rainy/rush-hour samples
JoyRide card samples
global V4 distance multipliers (future)
```

Re-run whenever `fare_calibrations.json`, `time_adjustments.json`, `FareEngine`, or routing providers change.

---

## 26. Implementation File Map

| Area | Path |
|---|---|
| Fare engine | `lib/data/fare/services/fare_engine.dart` |
| Move It TWG matrix | `lib/data/fare/services/twg_ncr_moto_fare_matrix.dart` |
| V3 calibrations | `assets/data/fare_calibrations.json` |
| V3 time residuals | `assets/data/time_adjustments.json` |
| NCR places / corridors / **providerDistancesKm** | `assets/data/places_ncr.json` |
| Corridor index | `lib/data/services/ncr_places_index.dart` |
| Routing orchestration | `lib/data/routing/routing_service.dart` |
| Routing config | `lib/data/routing/routing_server_config.dart` |
| GraphHopper provider | `lib/data/routing/providers/graphhopper_routing_provider.dart` |
| OSRM provider | `lib/data/routing/providers/osrm_routing_provider.dart` |
| Corridor precompute | `lib/data/routing/providers/precomputed_corridor_routing_provider.dart` |
| Haversine fallback | `lib/data/routing/providers/haversine_fallback_routing_provider.dart` |
| Route candidate scoring | `lib/data/routing/services/route_candidate_selector.dart` |
| GraphHopper pin snap | `lib/data/routing/services/pin_snap_service.dart` |
| OSRM pin snap | `lib/data/routing/services/osrm_nearest_service.dart` |
| Map tiles (Voyager light) | `lib/core/constants/map_tiles.dart` |
| Place search | `lib/data/services/place_search_service.dart` |
| Search + routing + billed km | `lib/features/searching/searching_screen.dart` |
| Route map UI | `lib/shared/widgets/route_preview_map.dart` |
| Comparison screen | `lib/features/comparison/comparison_screen.dart` |
| Handoff sheet | `lib/shared/widgets/handoff_bottom_sheet.dart` |
| Session state | `lib/state/ride_session.dart` |
| Field sample screenshots | `reference/field-samples/` |
| GraphHopper Docker | `tools/routing/` |
| Deploy | `run.ps1`, `run.bat`, `tools/run-android.ps1` |

---

## 27. Change Log (Documentation Sync)

| Date | Change |
|---|---|
| V1 | Initial calibrated distance-band model |
| V2 | Minimum-fare guard; no backward extrapolation below 4.5 km |
| V3 | Anchors/time residuals from `RYDAR_ PRICE DATASET(3).xlsx`; 98 samples |
| 2026-06 | OSRM road routing before fare estimation |
| 2026-06 | Landmarks → `places_ncr.json`; place search has no fares |
| 2026-06 | Route preview map on comparison screen |
| 2026-06 | Move It → **TWG NCR matrix** (`twg_ncr_moto_fare_matrix.dart`) |
| 2026-06 | Self-hosted GraphHopper: motorcycle model, Docker, pin snap, `-RoutingUrl` |
| 2026-06 | Provider chain: corridor → GraphHopper → OSRM → haversine |
| 2026-06 | OSRM profile **`driving`** + `/nearest` snap + route alternatives |
| 2026-06 | `RouteCandidateSelector` — prefer main-road-like OSRM/GH paths |
| 2026-06 | GraphHopper `motorcycle.json` — penalize residential/service roads |
| 2026-06 | Map tiles: Carto Voyager light; polyline shadow underlay |
| 2026-06 | **PITX → One Ayala** field samples: Move It ₱143 / 9.87 km; JoyRide **12.3 km / ₱169 / 29 min** |
| 2026-06 | **`providerDistancesKm`** per corridor; JoyRide anchor 12.3 / ₱169 |
| 2026-06 | **`BilledDistanceResolver`** — separates `mapRouteKm` (map polyline) from `providerBilledKm` (fare) |
| 2026-06 | Closest-anchor tolerance fix (12.3 km vs 12.25 km UST anchor) |
| Future | Angkas PITX km; global V4 multipliers; rain/surge |
