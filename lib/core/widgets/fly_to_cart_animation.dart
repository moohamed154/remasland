import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';

/// Shared registry linking product cards anywhere in the app to the active
/// Cart icon target (Bottom Nav Bar on shell tabs, or AppBar Cart icon on
/// pushed screens) plus a landing bounce trigger.
abstract final class CartFlyTargetRegistry {
  /// Attached to the Cart slot inside `MainShellScreen` (BottomNav or Rail).
  static final GlobalKey shellCartKey = GlobalKey(
    debugLabel: 'shell_cart_fly_target',
  );

  /// Incremented every time a flying product lands inside the Cart icon,
  /// driving a tactile spring bounce via [CartBounceTarget].
  static final ValueNotifier<int> bounceTick = ValueNotifier<int>(0);

  static void triggerBounce() {
    bounceTick.value = bounceTick.value + 1;
  }
}

/// Wraps any Cart icon widget so it performs a snappy spring pop whenever a
/// flying product lands in the cart.
class CartBounceTarget extends StatefulWidget {
  const CartBounceTarget({required this.child, super.key});

  final Widget child;

  @override
  State<CartBounceTarget> createState() => _CartBounceTargetState();
}

class _CartBounceTargetState extends State<CartBounceTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1,
          end: 1.28,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.28,
          end: 0.94,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 28,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 0.94,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 27,
      ),
    ]).animate(_controller);
    CartFlyTargetRegistry.bounceTick.addListener(_onBounce);
  }

  void _onBounce() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    CartFlyTargetRegistry.bounceTick.removeListener(_onBounce);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// Launches a smooth parabolic "fly-to-cart" overlay animation from a product
/// thumbnail (`sourceKey`) to a Cart icon (`targetKey`, defaulting to
/// [CartFlyTargetRegistry.shellCartKey]).
abstract final class FlyToCartAnimation {
  static void launch(
    BuildContext context, {
    required GlobalKey sourceKey,
    GlobalKey? targetKey,
    String? imageAsset,
    IconData fallbackIcon = Icons.shopping_bag_rounded,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) {
      CartFlyTargetRegistry.triggerBounce();
      return;
    }

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final sourceRect = _globalRectOf(sourceKey);
    final resolvedTargetKey = targetKey ?? CartFlyTargetRegistry.shellCartKey;
    final targetRect = _globalRectOf(resolvedTargetKey);
    if (sourceRect == null || targetRect == null) {
      CartFlyTargetRegistry.triggerBounce();
      return;
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingProductOverlay(
        startRect: sourceRect,
        endCenter: targetRect.center,
        imageAsset: imageAsset,
        fallbackIcon: fallbackIcon,
        onCompleted: () {
          if (entry.mounted) {
            entry.remove();
          }
          unawaited(HapticFeedback.lightImpact());
          CartFlyTargetRegistry.triggerBounce();
        },
      ),
    );

    overlay.insert(entry);
  }

  static Rect? _globalRectOf(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final origin = renderObject.localToGlobal(Offset.zero);
    return origin & renderObject.size;
  }
}

class _FlyingProductOverlay extends StatefulWidget {
  const _FlyingProductOverlay({
    required this.startRect,
    required this.endCenter,
    required this.fallbackIcon,
    required this.onCompleted,
    this.imageAsset,
  });

  final Rect startRect;
  final Offset endCenter;
  final String? imageAsset;
  final IconData fallbackIcon;
  final VoidCallback onCompleted;

  @override
  State<_FlyingProductOverlay> createState() => _FlyingProductOverlayState();
}

class _FlyingProductOverlayState extends State<_FlyingProductOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
    _t = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _controller
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onCompleted();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final startCenter = widget.startRect.center;
    final endCenter = widget.endCenter;
    final baseSize = clampDouble(
      math.min(widget.startRect.width, widget.startRect.height),
      54,
      88,
    );

    // Quadratic Bezier control point lifted above the midpoint for a natural arc.
    final midX = (startCenter.dx + endCenter.dx) / 2;
    final arcPeakY = math.min(startCenter.dy, endCenter.dy) - 96;
    final control = Offset(midX, arcPeakY);
    final tiltDirection = endCenter.dx >= startCenter.dx ? 1.0 : -1.0;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) {
          final t = _t.value;
          final inv = 1 - t;
          // B(t) = (1-t)^2 * P0 + 2(1-t)t * P1 + t^2 * P2
          final x =
              inv * inv * startCenter.dx +
              2 * inv * t * control.dx +
              t * t * endCenter.dx;
          final y =
              inv * inv * startCenter.dy +
              2 * inv * t * control.dy +
              t * t * endCenter.dy;

          final size = lerpDouble(baseSize, 24, t)!;
          final radius = lerpDouble(14, size / 2, t)!;
          final opacity = t < 0.82
              ? 1.0
              : clampDouble(1 - (t - 0.82) / 0.18, 0, 1);
          final angle = math.sin(t * math.pi) * 0.22 * tiltDirection;

          return Stack(
            children: <Widget>[
              Positioned(
                left: x - size / 2,
                top: y - size / 2,
                width: size,
                height: size,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.rotate(
                    angle: angle,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: colorScheme.primary,
                          width: 2.2,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: appColors.navFabGlow,
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: widget.imageAsset != null
            ? Image.asset(
                widget.imageAsset!,
                fit: BoxFit.cover,
                cacheWidth: 200,
              )
            : Icon(widget.fallbackIcon, color: colorScheme.primary, size: 28),
      ),
    );
  }
}
