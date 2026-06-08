import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rydar/shared/widgets/motion/motion_policy.dart';

/// Shared slide/fade motion for bottom sheets and dialogs (Set Route map style).
abstract final class RydarSheetMotion {
  static const sheetDuration = Duration(milliseconds: 380);
  static const dialogDuration = Duration(milliseconds: 320);
  static const curve = Curves.easeOutCubic;
  static const dismissCurve = Curves.easeInCubic;

  static CurvedAnimation curved(Animation<double> animation) {
    return CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: dismissCurve,
    );
  }

  static Widget bottomSheetEnter(Animation<double> animation, Widget child) {
    final curvedAnim = curved(animation);
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(curvedAnim),
      child: child,
    );
  }

  static Widget dialogEnter(Animation<double> animation, Widget child) {
    final curvedAnim = curved(animation);
    return FadeTransition(
      opacity: curvedAnim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(curvedAnim),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curvedAnim),
          child: child,
        ),
      ),
    );
  }

  static Future<T?> showDraggableBottomSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool keyboardAware = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (ctx, _, __) {
        final sheet = keyboardAware
            ? _KeyboardAwareBottomSheet(child: builder(ctx))
            : builder(ctx);
        return RydarAnimatedSheetOverlay(
          onDismissed: () {
            if (Navigator.canPop(ctx)) Navigator.pop(ctx);
          },
          sheet: sheet,
        );
      },
      transitionBuilder: (_, __, ___, child) => child,
    );
  }

  /// Bottom sheet via [showGeneralDialog] — no modal route ghost barriers.
  static Future<T?> showBottomSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    String? barrierLabel,
    bool keyboardAware = true,
  }) {
    final motionEnabled = MotionPolicy.enabled(context);
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel ?? 'Dismiss',
      barrierColor: Colors.transparent,
      transitionDuration: motionEnabled ? sheetDuration : Duration.zero,
      pageBuilder: (ctx, _, __) => Align(
        alignment: Alignment.bottomCenter,
        child: keyboardAware
            ? _KeyboardAwareBottomSheet(child: builder(ctx))
            : builder(ctx),
      ),
      transitionBuilder: (ctx, animation, _, child) {
        if (!motionEnabled) {
          return _barrierStack(
            ctx,
            animation: kAlwaysCompleteAnimation,
            barrierDismissible: barrierDismissible,
            child: child,
          );
        }
        return _barrierStack(
          ctx,
          animation: animation,
          barrierDismissible: barrierDismissible,
          child: bottomSheetEnter(animation, child),
        );
      },
    );
  }

  /// Center dialog with fade + rise (saved places, home/work forms).
  static Future<T?> showDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    String? barrierLabel,
  }) {
    final motionEnabled = MotionPolicy.enabled(context);
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel ?? 'Dismiss',
      barrierColor: Colors.transparent,
      transitionDuration: motionEnabled ? dialogDuration : Duration.zero,
      pageBuilder: (ctx, _, __) => Center(child: builder(ctx)),
      transitionBuilder: (ctx, animation, _, child) {
        if (!motionEnabled) {
          return _barrierStack(
            ctx,
            animation: kAlwaysCompleteAnimation,
            barrierDismissible: barrierDismissible,
            child: child,
          );
        }
        return _barrierStack(
          ctx,
          animation: animation,
          barrierDismissible: barrierDismissible,
          child: dialogEnter(animation, child),
        );
      },
    );
  }

  static Widget _barrierStack(
    BuildContext context, {
    required Animation<double> animation,
    required bool barrierDismissible,
    required Widget child,
  }) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: animation,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: barrierDismissible ? () => Navigator.pop(context) : null,
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.65)),
          ),
        ),
        child,
      ],
    );
  }
}

/// Inline animated overlay (Available Rides handoff) with drag-to-dismiss.
class RydarAnimatedSheetOverlay extends StatefulWidget {
  const RydarAnimatedSheetOverlay({
    super.key,
    required this.sheet,
    required this.onDismissed,
    this.draggable = true,
  });

  final Widget sheet;
  final VoidCallback onDismissed;
  final bool draggable;

  @override
  State<RydarAnimatedSheetOverlay> createState() =>
      RydarAnimatedSheetOverlayState();
}

class RydarAnimatedSheetOverlayState extends State<RydarAnimatedSheetOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<Offset>? _slideAnimation;
  var _dragOffset = 0.0;
  var _dismissing = false;

  @override
  void initState() {
    super.initState();
    if (!MotionPolicy.enabled(context)) {
      return;
    }
    _controller = AnimationController(
      vsync: this,
      duration: RydarSheetMotion.sheetDuration,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller!,
        curve: RydarSheetMotion.curve,
        reverseCurve: RydarSheetMotion.dismissCurve,
      ),
    );
    _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> dismiss({VoidCallback? then}) async {
    if (_dismissing) return;
    _dismissing = true;
    if (_controller == null || !MotionPolicy.enabled(context)) {
      then?.call();
      widget.onDismissed();
      return;
    }
    await _controller!.reverse();
    if (!mounted) return;
    then?.call();
    widget.onDismissed();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (!widget.draggable || _dismissing) return;
    setState(() {
      _dragOffset = math.max(0, _dragOffset + details.delta.dy);
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (!widget.draggable || _dismissing) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragOffset > 72 || velocity > 520) {
      dismiss();
      return;
    }
    setState(() => _dragOffset = 0);
  }

  @override
  Widget build(BuildContext context) {
    final motionEnabled =
        MotionPolicy.enabled(context) && _controller != null;

    final sheet = GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: widget.sheet,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: motionEnabled ? _controller! : kAlwaysCompleteAnimation,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => dismiss(),
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.65)),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: motionEnabled
              ? SlideTransition(
                  position: _slideAnimation!,
                  child: sheet,
                )
              : sheet,
        ),
      ],
    );
  }
}

/// Lifts bottom sheets above the software keyboard (showGeneralDialog does not
/// resize like [showModalBottomSheet] with isScrollControlled).
class _KeyboardAwareBottomSheet extends StatelessWidget {
  const _KeyboardAwareBottomSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: child,
    );
  }
}

/// Drag handle strip for bottom sheets (map picker / handoff style).
class RydarSheetDragHandle extends StatelessWidget {
  const RydarSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
