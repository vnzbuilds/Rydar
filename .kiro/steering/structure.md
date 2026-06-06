# Project Structure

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
│   ├── mock/              # Mock provider services and location data
│   ├── models/            # Immutable data classes (ride mode, quotes, locations, bookings)
│   ├── services/          # Service classes (e.g., place search)
│   └── storage/           # Local persistence (shared_preferences wrappers)
├── features/              # Feature-based screen organization (one folder per screen/flow)
│   ├── home/
│   ├── route_entry/
│   ├── searching/
│   ├── comparison/
│   ├── seat_selection/
│   ├── handoff/
│   ├── provider_booking/
│   ├── confirmation/
│   ├── history/
│   ├── profile/
│   ├── splash/
│   └── main_shell/        # Bottom nav shell wrapping home/history/profile
├── shared/
│   └── widgets/           # Reusable UI components
│       ├── motion/        # Animation wrappers (staggered entrance, fade-slide, etc.)
│       └── saved_places/  # Saved place dialogs and cards
└── state/                 # Global app state (Riverpod StateNotifiers)
```

## Conventions

- **Feature folders**: Each screen gets its own folder under `features/`. Screen file is named `{feature}_screen.dart`.
- **Shared widgets**: Cross-feature widgets go in `shared/widgets/`. Private widgets used only in one screen stay in that screen file (prefixed with `_`).
- **Constants as abstract final classes**: Design tokens use `abstract final class` with static members (e.g., `AppColors`, `AppSpacing`).
- **Models are immutable**: Data classes use `const` constructors and `copyWith` methods.
- **Routing**: Named routes defined as static const strings on `AppRoutes`. Route generation uses a switch in `onGenerateRoute`.
- **State**: Riverpod `StateNotifier<T>` classes with a companion `StateNotifierProvider`. State classes live in `lib/state/`.
- **No code generation**: No build_runner, freezed, or json_serializable. Models are hand-written.
- **Naming**: Files use `snake_case.dart`. Classes use `PascalCase`. Private widgets prefixed with `_`.
