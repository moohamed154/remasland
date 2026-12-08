import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/remas_land_logo.dart';

/// Shared top brand header ("Remas Land®" + Notification Bell badge) matching
/// Figma Home (`1:799`/`1:2514`) and Categories (`1:562`/`1:2830`).
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    required this.onNotificationTap,
    super.key,
    this.notificationCount,
    this.showCountNumber = true,
  });

  final VoidCallback onNotificationTap;
  final int? notificationCount;
  final bool showCountNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final liveCount =
        notificationCount ??
        context.select<NotificationBadgeCubit?, int>((c) => c?.state ?? 2);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        // Brand Logo (start side — right in AR RTL, left in EN LTR)
        const RemasLandLogo(height: 52),
        // Notification Button (>= 48dp accessible hit target)
        Semantics(
          button: true,
          label: l10n.commonNotifications,
          child: InkWell(
            onTap: onNotificationTap,
            borderRadius: AppRadius.pillBorder,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? appColors.tileSurface
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AppAssets.icBell,
                      width: 22,
                      height: 22,
                      colorFilter: ColorFilter.mode(
                        colorScheme.onSurface,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  if (liveCount > 0)
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: showCountNumber ? 16 : 9,
                          minHeight: showCountNumber ? 16 : 9,
                        ),
                        padding: showCountNumber
                            ? const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs - 1,
                              )
                            : EdgeInsets.zero,
                        decoration: BoxDecoration(
                          color: appColors.badgeDiscount,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.theme.scaffoldBackgroundColor,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: showCountNumber
                            ? Text(
                                liveCount > 9 ? '9+' : '$liveCount',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: appColors.onBanner,
                                  height: 1,
                                ),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
