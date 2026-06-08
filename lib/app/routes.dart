import 'package:flutter/material.dart';
import 'package:rydar/features/comparison/comparison_screen.dart';
import 'package:rydar/features/confirmation/confirmation_screen.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/features/main_shell/main_shell_screen.dart';
import 'package:rydar/state/main_shell_state.dart';
import 'package:rydar/features/provider_booking/provider_booking_screen.dart';
import 'package:rydar/features/route_entry/route_entry_screen.dart';
import 'package:rydar/features/searching/searching_screen.dart';
import 'package:rydar/features/seat_selection/seat_selection_screen.dart';
import 'package:rydar/features/onboarding/location_permission_screen.dart';
import 'package:rydar/features/splash/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const locationPermission = '/location-permission';
  static const home = '/home';
  static const profile = '/profile';
  static const history = '/history';
  static const seatSelection = '/seat-selection';
  static const routeEntry = '/route-entry';
  static const searching = '/searching';
  static const comparison = '/comparison';
  static const providerBooking = '/provider-booking';
  static const confirmation = '/confirmation';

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
      case seatSelection:
        return _page(const SeatSelectionScreen(), settings);
      case routeEntry:
        return _page(const RouteEntryScreen(), settings);
      case searching:
        return _page(const SearchingScreen(), settings);
      case comparison:
        return _page(const ComparisonScreen(), settings);
      case providerBooking:
        final payload = settings.arguments as HandoffPayload?;
        return _page(ProviderBookingScreen(payload: payload), settings);
      case confirmation:
        return _page(const ConfirmationScreen(), settings);
      default:
        return _page(const SplashScreen(), settings);
    }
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
