import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/features/history/history_screen.dart';
import 'package:rydar/features/home/home_screen.dart';
import 'package:rydar/features/profile/profile_screen.dart';
import 'package:rydar/shared/widgets/bottom_nav.dart';

enum MainShellTab { home, history, profile }

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialTab = MainShellTab.home});

  final MainShellTab initialTab;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late MainShellTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final bodies = [
      const HomeScreen(),
      HistoryScreen(onBack: () => setState(() => _tab = MainShellTab.home)),
      ProfileScreen(onBack: () => setState(() => _tab = MainShellTab.home)),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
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
      bottomNavigationBar: RydarBottomNav(
        current: RydarNavItem.values[_tab.index],
        onTap: (item) => setState(() => _tab = MainShellTab.values[item.index]),
      ),
    );
  }
}
