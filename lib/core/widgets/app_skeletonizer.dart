import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Centralized, theme-aware Skeletonizer wrapper for all box widget trees.
///
/// Wrap the **real UI widget tree** with `enabled: isLoading` and pass
/// lightweight `const` placeholder entities only while loading — never build
/// duplicate skeleton-only widgets.
class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({
    required this.enabled,
    required this.child,
    this.ignoreContainers = false,
    super.key,
  });

  final bool enabled;
  final Widget child;
  final bool ignoreContainers;

  static PaintingEffect effectFor(BuildContext context) {
    final appColors = context.appColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      return PulseEffect(
        from: appColors.tileSurface,
        to: appColors.tileSurfaceAlt,
        duration: Duration.zero,
      );
    }
    return ShimmerEffect(
      baseColor: appColors.tileSurface,
      highlightColor: appColors.tileSurfaceAlt,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: enabled,
      effect: effectFor(context),
      ignoreContainers: ignoreContainers,
      enableSwitchAnimation: !MediaQuery.disableAnimationsOf(context),
      switchAnimationConfig: const SwitchAnimationConfig(
        duration: AppDurations.normal,
      ),
      child: child,
    );
  }
}

/// Centralized, theme-aware Skeletonizer wrapper for Slivers inside [CustomScrollView].
class SliverAppSkeletonizer extends StatelessWidget {
  const SliverAppSkeletonizer({
    required this.enabled,
    required this.sliver,
    this.ignoreContainers = false,
    super.key,
  });

  final bool enabled;
  final Widget sliver;
  final bool ignoreContainers;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer.sliver(
      enabled: enabled,
      effect: AppSkeletonizer.effectFor(context),
      ignoreContainers: ignoreContainers,
      child: sliver,
    );
  }
}
