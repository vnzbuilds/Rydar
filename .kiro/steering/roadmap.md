# Roadmap

Phased plan for the RYDAR pivot: map-first, provider-branded fare estimation (Angkas, JoyRide, and Move It first), handoff to external app — no partner fare APIs, no in-app mock booking.

## Phase 0 — Documentation & Schema Design

**Status: Complete**

- Initial steering docs (product, fare-engine, map, roadmap, structure, tech)
- README project overview
- JSON schemas documented (fare calibrations, time adjustments, NCR samples)

## Phase 0b — Documentation Refinement

**Status: Complete (this pass)**

- Motorcycle-only MVP scope: Angkas, JoyRide, and Move It; remove car entry points from MVP UI
- Provider-branded profiles (not generic rate labels)
- External app launch vs mock in-app booking clarified ([handoff.md](handoff.md))
- Routing strategy marked decision pending
- ETA removed from spec
- Phase 4 corrected: remove active handoff preview page; retain quick popup/provider-booking legacy for now; popup opens external apps

---

## Phase 1 — Map Route Screen + Routing R&D

**Status: Next**

- New `lib/features/map/` with primary route map screen / map-first home direction
- Pickup / dropoff markers, polyline, trip distance & duration display
- **Routing R&D spike:** evaluate options A/B/C from [map.md](map.md)
  - Option A (formula) acceptable for first UI ship
  - Spike Option B (OSRM demo / OpenRouteService) for road-following routes
- Wire into existing route entry / home flow
- Merge or supersede `MapPickerSheet`

**Deliverables:** Route map UI, `lib/data/routing/` service, routing decision doc note

---

## Phase 2 — NCR Provider Dataset (motorcycle providers first)

**Status: Planned**

- Create `assets/data/` with seed JSON:
  - `fare_calibrations.json` — **Angkas, JoyRide, and Move It motorcycle** calibration anchors
  - `time_adjustments.json` — current Move It time residuals plus zero adjustments for Angkas/JoyRide
  - `places_ncr.json` — bundled NCR place list
- Begin manual NCR route sampling; record observations per provider name (`angkas`, `joyride`, `moveit`, …)
- Document sampling format in [fare-engine.md](fare-engine.md)

**Deliverables:** Bundled calibration assets for Angkas, JoyRide, and Move It; sampling guide

---

## Phase 3 — Fare Engine

**Status: Planned**

- Implement `lib/data/fare/`:
  - Models: fare calibration, fare anchor, fare estimate
  - Services: `FareEngine`, `TimeContext`
- Load bundled JSON at app start
- MVP: `FareEngine.estimateAll()` returns **Angkas, JoyRide, and Move It** for motorcycle mode
- Replace `MockProviderService.fetchQuotes()` with fare engine
- Update searching screen: "Computing estimates" (not "Scanning providers")
- Output: whole-peso fare, distance, trip duration — **no ETA**

**Deliverables:** Working on-device fare computation for Angkas, JoyRide, and Move It

---

## Phase 4 — Comparison UI, External App Launch & Legacy Cleanup

**Status: Planned**

**Wire up:**

- Comparison screen → `FareEngine` output (multi-provider as data grows)
- Strip ETA from comparison cards and handoff UI
- Provider card tap shows the quick popup; popup button attempts to open the selected external app via `url_launcher`; fallback to Play Store / App Store search

**Remove:**

- `lib/data/mock/mock_provider_service.dart`
- Full handoff preview page/route only

**Keep & refine:**

- `HandoffPayload` model only if needed for history/deep-link metadata

**Deliverables:** Motorcycle provider comparison + handoff exit flow; no mock in-app booking

---

## Phase 5 — Multi-Provider + Pattern Recognition

**Status: Future**

- Add car providers and other ride-hailing providers after separate sampling
- Analyze accumulated NCR samples; calibrate constants and time-band multipliers
- Optional corridor-specific adjustments
- Optional per-km price overlay on map

**Deliverables:** Multi-provider comparison; improved estimate accuracy

---

## Phase 6 — Partner Handoff (Optional)

**Status: Out of scope until partnerships exist**

- Real deep links to provider apps with pre-filled route
- Not a mock UI — actual handoff to partner app
- Requires partnership agreement; `bookingToken` if applicable

**Deliverables:** TBD based on partnership terms

---

## What We Are Not Building

- In-app mock provider booking screens
- Simulated partner fare API calls
- Driver-to-pickup ETA
- Backend server (current scope)
- Automated scraping of partner app prices

---

## Reading Order

1. [product.md](product.md) — vision and flow
2. [roadmap.md](roadmap.md) — this file
3. [map.md](map.md) + [fare-engine.md](fare-engine.md) + [handoff.md](handoff.md)
4. [structure.md](structure.md) + [tech.md](tech.md)
