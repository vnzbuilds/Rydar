import 'package:flutter/material.dart';
import 'package:rydar/shared/widgets/motion/motion_policy.dart';

/// Single block fades in and rises slightly (page sections, hero areas).
class FadeSlideEntrance extends StatefulWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 14,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final Curve curve;

  @override
  State<FadeSlideEntrance> createState() => _FadeSlideEntranceState();
}

class _FadeSlideEntranceState extends State<FadeSlideEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _opacity;
  Animation<Offset>? _slide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MotionPolicy.enabled(context)) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    if (_controller != null) return;

    final totalMs =
        widget.delay.inMilliseconds + widget.duration.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller!,
        curve: Interval(
          widget.delay.inMilliseconds / totalMs,
          1,
          curve: widget.curve,
        ),
      ),
    );
    _slide =
        Tween<Offset>(
          begin: Offset(0, widget.offsetY / 400),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller!,
            curve: Interval(
              widget.delay.inMilliseconds / totalMs,
              1,
              curve: widget.curve,
            ),
          ),
        );

    _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) return widget.child;

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, child) {
        return FadeTransition(
          opacity: _opacity!,
          child: SlideTransition(position: _slide!, child: child),
        );
      },
      child: widget.child,
    );
  }
}
