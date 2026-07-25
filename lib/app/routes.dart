import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/features/comparison/comparison_screen.dart';
import 'package:rydar/features/main_shell/main_shell_screen.dart';
import 'package:rydar/features/map/route_map_screen.dart';
import 'package:rydar/state/main_shell_state.dart';
import 'package:rydar/features/route_entry/route_entry_screen.dart';
import 'package:rydar/features/searching/searching_screen.dart';
import 'package:rydar/features/onboarding/location_permission_screen.dart';
import 'package:rydar/features/splash/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const locationPermission = '/location-permission';
  static const home = '/home';
  static const profile = '/profile';
  static const history = '/history';
  static const routeEntry = '/route-entry';
  static const searching = '/searching';
  static const comparison = '/comparison';
  static const routeMap = '/route-map';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _page(const SplashScreen(), settings);
      case locationPermission:
        return _page(const LocationPermissionScreen(), settings);
      case home:
        return _page(const MainShellScreen(), settings);
      case history:
        return _page(
          const MainShellScreen(initialTab: MainShellTab.history),
          settings,
        );
      case profile:
        return _page(
          const MainShellScreen(initialTab: MainShellTab.profile),
          settings,
        );
      case routeEntry:
        return _page(const RouteEntryScreen(), settings);
      case searching:
        return _page(const SearchingScreen(), settings);
      case comparison:
        return _page(const ComparisonScreen(), settings);
      case routeMap:
        final args = settings.arguments;
        if (args is! RouteMapArgs) {
          return _page(const ComparisonScreen(), settings);
        }
        return _routeMapPage(RouteMapScreen(args: args), settings);
      default:
        return _page(const SplashScreen(), settings);
    }
  }

  /// Fast fade-only transition for the full-screen route map. Drop the shared
  /// slide so the map surface appears without fighting tile pop-in.
  static Route<dynamic> _routeMapPage(Widget child, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      opaque: true,
      pageBuilder: (_, animation, __) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return ColoredBox(color: AppColors.background, child: child);
        }

        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return ColoredBox(
          color: AppColors.background,
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  static Route<dynamic> _page(Widget child, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, animation, __) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;

        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.028),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
