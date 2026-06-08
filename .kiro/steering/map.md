# Map

RYDAR uses **OpenStreetMap** for map display and route visualization. The map is the primary surface for pickup, dropoff, and route planning — not just a pin picker.

## Stack

| Package | Purpose |
|---------|---------|
| `flutter_map` | Map widget |
| `latlong2` | Coordinates, polylines |
| OSM tile server | Map tiles (display only) |

Already declared in `pubspec.yaml`.

## Current State

Map exists only in [`lib/features/route_entry/map_picker_sheet.dart`](../../lib/features/route_entry/map_picker_sheet.dart):

- Bottom-sheet pin picker with OSM tiles
- Fixed center pin; user pans map
- Address labels use reverse geocoding when available
- Default center: Makati (~14.5547, 121.0244)
- Route distance/duration now comes from `lib/data/routing/`; dedicated route polyline display is still planned

Route entry screen ([`route_entry_screen.dart`](../../lib/features/route_entry/route_entry_screen.dart)) uses text inputs + Nominatim place search alongside the map picker.

## Target State

Primary **route map screen** (`lib/features/map/` — planned):

- Full-screen map with pickup and dropoff markers
- Route polyline between points (road-following once routing strategy is chosen)
- Trip distance and duration labels on map or bottom sheet
- Fare totals per provider in bottom sheet / comparison (not necessarily per-km overlay in v0)
- Integrates with fare engine inputs (see [fare-engine.md](fare-engine.md))

## Routing Strategy

Routing is implemented behind a provider abstraction so RYDAR can swap route-distance providers without changing `FareEngine`:

| Option | Approach | Pros | Cons |
|--------|----------|------|------|
| **A** | Haversine / formula straight-line polyline | Fastest to ship; fully offline | Does not follow roads; less "ride-hailing map" feel |
| **B** | Free routing API R&D (OSRM public demo, OpenRouteService, GraphHopper) | Road-following polyline; real distance/duration | Needs network; public demos not for production |
| **C** | Self-hosted OSRM or bundled NCR corridor tables | Independent; no third-party routing dependency | Ops work or limited to precomputed corridors |

**Current MVP/R&D implementation:** `RoutingService` tries providers in this order:

1. `PrecomputedCorridorRoutingProvider` for known V3 calibration routes.
2. `OsrmRoutingProvider` using OSRM public routing (`router.project-osrm.org`) for road-following distance, duration, and GeoJSON polyline.
3. `HaversineFallbackRoutingProvider` for offline/local fallback.

Future providers such as OpenRouteService, GraphHopper, self-hosted OSRM, and expanded NCR corridor tables should implement the same `RoutingProvider` interface.

Routing APIs used for **geometry/distance only** — not ride-hailing partner endpoints.

### v0 (whichever option ships first)

- Polyline on map between pickup and dropoff
- Trip distance (km) and trip duration (min) passed to `FareEngine`; precomputed corridor/OSRM preferred, local fallback marked lower confidence
- No driver pickup ETA

### v2 (optional)

- Expand precomputed corridor distance/duration tables in bundled JSON for common NCR routes
- Snap user route to nearest corridor for better accuracy without live API
- Add OpenRouteService or GraphHopper provider as hosted fallback if needed

## Price on Map (future)

Optional Phase 5+ enhancement:

- Color segments or per-km labels along polyline using calibrated fare-per-segment estimates
- Requires route segmentation and richer sampling data

**v0:** route polyline + fare totals in comparison list / bottom sheet only.

## NCR Defaults

| Setting | Value |
|---------|-------|
| Default center | 14.5547, 121.0244 (Makati) |
| Default zoom | ~13–14 (city level) |
| NCR bounding box (sampling) | ~14.35–14.85 lat, 120.90–121.15 lng (approximate) |

Routes outside NCR bbox should show a warning until nationwide datasets exist.

## Map Tiles

OSM tiles are the acceptable external dependency for map **display**:

```
https://tile.openstreetmap.org/{z}/{x}/{y}.png
```

Future option: cache tiles locally for offline map view. Map infrastructure only — not a ride-hailing dependency.

## Place Search (related)

| Source | Status |
|--------|--------|
| Nominatim API | Used today in `PlaceSearchService` — demote to optional fallback |
| Bundled NCR place list | Target — JSON in `assets/data/places_ncr.json` |
| Local mock places | Used today as fast local matches |

Target: primary search from bundled NCR list; Nominatim only when offline list has no match.

## Future Map Overlays

Optional visual layers once fare data matures:

- Peak-zone shading (AM/PM rush corridors)
- Higher-multiplier areas from sampling
- No live traffic API — derived from historical samples only

## Legacy Notes

- `MapPickerSheet` mock addresses → bundled places or coordinate labels
- Distance estimates in `MockLocations` → `lib/data/routing/` (planned)

See [structure.md](structure.md) and [roadmap.md](roadmap.md).
