# Roadmap

Phased plan for the RYDAR pivot: map-first, provider-branded fare estimation (Angkas first), handoff to external app — no partner fare APIs, no in-app mock booking.

## Phase 0 — Documentation & Schema Design

**Status: Complete**

- Initial steering docs (product, fare-engine, map, roadmap, structure, tech)
- README project overview
- JSON schemas documented (provider profiles, time bands, NCR samples)

## Phase 0b — Documentation Refinement

**Status: Complete (this pass)**

- Angkas-first v0 provider scope
- Provider-branded profiles (not generic rate labels)
- Handoff vs mock in-app booking clarified ([handoff.md](handoff.md))
- Routing strategy marked decision pending
- ETA removed from spec
- Phase 4 corrected: keep handoff, remove `ProviderBookingScreen`

---

## Phase 1 — Map Route Screen + Routing R&D

**Status: Next**

- New `lib/features/map/` with primary route map screen
- Pickup / dropoff markers, polyline, trip distance & duration display
- **Routing R&D spike:** evaluate options A/B/C from [map.md](map.md)
  - Option A (formula) acceptable for first UI ship
  - Spike Option B (OSRM demo / OpenRouteService) for road-following routes
- Wire into existing route entry / home flow
- Merge or supersede `MapPickerSheet`

**Deliverables:** Route map UI, `lib/data/routing/` service, routing decision doc note

---

## Phase 2 — NCR Provider Dataset (Angkas first)

**Status: Planned**

- Create `assets/data/` with seed JSON:
  - `provider_profiles.json` — **Angkas motorcycle only** in v0
  - `time_bands.json` — peak/rush/off-peak multipliers (placeholder)
  - `places_ncr.json` — bundled NCR place list
- Begin manual NCR route sampling; record observations per provider name (`angkas`, `grab`, …)
- Document sampling format in [fare-engine.md](fare-engine.md)

**Deliverables:** Bundled assets with Angkas profile; sampling guide

---

## Phase 3 — Fare Engine

**Status: Planned**

- Implement `lib/data/fare/`:
  - Models: provider profile, time band, fare estimate
  - Services: `FareEngine`, `TimeContext`
- Load bundled JSON at app start
- v0: `FareEngine.estimateAll()` returns **Angkas only**
- Replace `MockProviderService.fetchQuotes()` with fare engine
- Update searching screen: "Computing estimates" (not "Scanning providers")
- Output: fare, distance, trip duration — **no ETA**

**Deliverables:** Working on-device fare computation for Angkas

---

## Phase 4 — Comparison UI, Handoff Refinement & Legacy Cleanup

**Status: Planned**

**Wire up:**

- Comparison screen → `FareEngine` output (multi-provider as data grows)
- Strip ETA from comparison cards and handoff UI
- Handoff v0: "Continue to Angkas" → simulate external app exit (toast / store link)

**Remove:**

- `lib/data/mock/mock_provider_service.dart`
- `lib/features/provider_booking/` (fake in-app Grab/Angkas UI)
- Route `/provider-booking`

**Keep & refine:**

- `lib/features/handoff/handoff_preview_screen.dart`
- `lib/shared/widgets/handoff_bottom_sheet.dart`
- Route `/handoff`
- `HandoffPayload` model

**Deliverables:** Angkas comparison + handoff exit flow; no mock in-app booking

---

## Phase 5 — Multi-Provider + Pattern Recognition

**Status: Future**

- Add Grab and other providers to `provider_profiles.json` from sampling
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

- In-app mock Grab / Angkas / etc. booking screens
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
