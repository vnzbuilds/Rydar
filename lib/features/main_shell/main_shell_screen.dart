import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/features/history/history_screen.dart';
import 'package:rydar/features/home/home_screen.dart';
import 'package:rydar/features/profile/profile_screen.dart';
import 'package:rydar/shared/widgets/background/rydar_ambient_background.dart';
import 'package:rydar/shared/widgets/bottom_nav.dart';
import 'package:rydar/state/location_state.dart';
import 'package:rydar/state/ride_session.dart';

enum MainShellTab { home, history, profile }

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, this.initialTab = MainShellTab.home});

  final MainShellTab initialTab;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late MainShellTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolvePickupLocation());
  }

  Future<void> _resolvePickupLocation() async {
    await ref.read(rideSessionProvider.notifier).refreshCurrentLocationPickup(
          ref.read(locationServiceProvider),
        );
  }

  @override
  Widget build(BuildContext context) {
    final bodies = [
      const HomeScreen(),
      HistoryScreen(),
      ProfileScreen(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const RydarAmbientBackground(style: AmbientBackgroundStyle.screen),
            Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      if (MediaQuery.disableAnimationsOf(context)) {
                        return child;
                      }
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: bodies[_tab.index],
                    ),
                  ),
                  ),
                ),
                RydarBottomNav(
                  current: RydarNavItem.values[_tab.index],
                  onTap: (item) =>
                      setState(() => _tab = MainShellTab.values[item.index]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
