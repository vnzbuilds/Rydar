import 'package:flutter/material.dart';
import 'package:rydar/shared/widgets/motion/fade_slide_entrance.dart';

/// Staggered delay for list items (e.g. [ListView.builder]).
Widget entranceAt(
  int index,
  Widget child, {
  Duration step = const Duration(milliseconds: 50),
}) {
  return FadeSlideEntrance(delay: step * index, child: child);
}
