import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MainShellTab { home, history, profile }

final mainShellTabProvider = StateProvider<MainShellTab>(
  (ref) => MainShellTab.home,
);
