import 'package:flutter/material.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';

/// Wraps a screen body with staggered section entrance on first paint.
class ScreenEntrance extends StatelessWidget {
  const ScreenEntrance({
    super.key,
    required this.sections,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> sections;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return StaggeredEntrance(
      crossAxisAlignment: crossAxisAlignment,
      children: sections,
    );
  }
}
