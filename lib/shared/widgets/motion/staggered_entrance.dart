import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:rydar/shared/widgets/motion/motion_policy.dart';

/// Children appear in sequence with a short fade + rise (lists, cards, sections).
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
    this.itemDuration = const Duration(milliseconds: 400),
    this.stagger = const Duration(milliseconds: 55),
    this.offsetY = 16,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final Duration itemDuration;
  final Duration stagger;
  final double offsetY;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  Widget _buildAnimatedChild(int index, int count) {
    final child = widget.children[index];
    if (child is ParentDataWidget<ParentData>) {
      return child;
    }

    return FadeTransition(
      opacity: _opacityFor(index, count),
      child: SlideTransition(
        position: _slideFor(index, count),
        child: child,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MotionPolicy.enabled(context)) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    if (_controller != null) return;

    final count = widget.children.length;
    final totalMs =
        widget.itemDuration.inMilliseconds +
        widget.stagger.inMilliseconds * (count > 0 ? count - 1 : 0);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs.clamp(1, 4000)),
    )..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  int get _totalMs => _controller!.duration?.inMilliseconds ?? 1;

  Animation<double> _opacityFor(int index, int count) {
    final total = _totalMs;
    final start = (index * widget.stagger.inMilliseconds) / total;
    final end =
        ((index * widget.stagger.inMilliseconds) +
            widget.itemDuration.inMilliseconds) /
        total;
    return Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller!,
        curve: Interval(
          start.clamp(0, 1),
          end.clamp(0, 1),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  Animation<Offset> _slideFor(int index, int count) {
    final total = _totalMs;
    final start = (index * widget.stagger.inMilliseconds) / total;
    final end =
        ((index * widget.stagger.inMilliseconds) +
            widget.itemDuration.inMilliseconds) /
        total;
    return Tween<Offset>(
      begin: Offset(0, widget.offsetY / 320),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller!,
        curve: Interval(
          start.clamp(0, 1),
          end.clamp(0, 1),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) {
      return Column(
        crossAxisAlignment: widget.crossAxisAlignment,
        mainAxisAlignment: widget.mainAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        children: widget.children,
      );
    }

    final count = widget.children.length;
    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: widget.crossAxisAlignment,
          mainAxisAlignment: widget.mainAxisAlignment,
          mainAxisSize: widget.mainAxisSize,
          children: [for (var i = 0; i < count; i++) _buildAnimatedChild(i, count)],
        );
      },
    );
  }
}
