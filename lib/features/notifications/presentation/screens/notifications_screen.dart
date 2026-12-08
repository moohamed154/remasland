import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_back_button.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/notifications/domain/entities/app_notification.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Full-screen Notifications center with All/Unread filters, swipe-to-delete,
/// mark-all-read, deep-link routing, and live bell badge sync.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _formatRelativeTime(DateTime time, AppLocalizations l10n) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) {
      return l10n.notificationsJustNow;
    }
    if (diff.inMinutes < 60) {
      return l10n.notificationsMinutesAgo(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return l10n.notificationsHoursAgo(diff.inHours);
    }
    return l10n.notificationsDaysAgo(diff.inDays);
  }

  void _handleNotificationTap(
    BuildContext context,
    AppNotification notification,
  ) {
    if (!notification.isRead) {
      unawaited(context.read<NotificationsCubit>().markAsRead(notification.id));
    }
    final route = notification.actionRoute;
    if (route == null || route.isEmpty) return;
    if (route == AppRoutes.cart ||
        route == AppRoutes.profile ||
        route == AppRoutes.home ||
        route == AppRoutes.categories) {
      context.go(route);
    } else {
      unawaited(context.push(route));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocConsumer<NotificationsCubit, NotificationsState>(
        listenWhen: (prev, curr) =>
            curr.failure != null && prev.failure != curr.failure,
        listener: (context, state) {
          final failure = state.failure;
          if (failure != null && state.items.isNotEmpty) {
            AppFeedback.showFailure(context, failure);
          }
        },
        builder: (context, state) {
          final isLoading =
              state.status == NotificationsStatus.initial ||
              (state.status == NotificationsStatus.loading &&
                  state.items.isEmpty);

          return Column(
            children: <Widget>[
              // Top Curved Brand Header
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  MediaQuery.paddingOf(context).top + AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    AppBackButton(
                      key: const Key('notifications_back_btn'),
                      elevated: true,
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              l10n.notificationsTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: appColors.onBanner,
                              ),
                            ),
                          ),
                          if (state.unreadCount > 0) ...<Widget>[
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: appColors.badgeDiscount,
                                borderRadius: AppRadius.pillBorder,
                              ),
                              child: Text(
                                '${state.unreadCount}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: appColors.onBanner,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (state.unreadCount > 0)
                      TextButton(
                        key: const Key('notifications_mark_all_read_btn'),
                        onPressed: () async {
                          unawaited(HapticFeedback.selectionClick());
                          await context
                              .read<NotificationsCubit>()
                              .markAllAsRead();
                          if (context.mounted) {
                            AppFeedback.showSuccess(
                              context,
                              l10n.notificationsMarkedAllRead,
                            );
                          }
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: appColors.onBanner,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                        ),
                        child: Text(
                          l10n.notificationsMarkAllRead,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Filter Chips + Clear All Bar
              ResponsiveCenter(
                maxWidth: 680,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      key: const Key('notifications_filter_all'),
                      label: Text(l10n.notificationsFilterAll),
                      selected: state.filter == NotificationsFilter.all,
                      onSelected: (_) => context
                          .read<NotificationsCubit>()
                          .setFilter(NotificationsFilter.all),
                      selectedColor: colorScheme.primary,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: state.filter == NotificationsFilter.all
                            ? appColors.onBanner
                            : colorScheme.onSurface,
                      ),
                      side: BorderSide(
                        color: state.filter == NotificationsFilter.all
                            ? colorScheme.primary
                            : appColors.cardBorder,
                      ),
                      backgroundColor: appColors.tileSurface,
                      showCheckmark: false,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ChoiceChip(
                      key: const Key('notifications_filter_unread'),
                      label: Text(l10n.notificationsFilterUnread),
                      selected: state.filter == NotificationsFilter.unread,
                      onSelected: (_) => context
                          .read<NotificationsCubit>()
                          .setFilter(NotificationsFilter.unread),
                      selectedColor: colorScheme.primary,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: state.filter == NotificationsFilter.unread
                            ? appColors.onBanner
                            : colorScheme.onSurface,
                      ),
                      side: BorderSide(
                        color: state.filter == NotificationsFilter.unread
                            ? colorScheme.primary
                            : appColors.cardBorder,
                      ),
                      backgroundColor: appColors.tileSurface,
                      showCheckmark: false,
                    ),
                    const Spacer(),
                    if (state.items.isNotEmpty)
                      TextButton.icon(
                        key: const Key('notifications_clear_all_btn'),
                        onPressed: () async {
                          unawaited(HapticFeedback.selectionClick());
                          await context.read<NotificationsCubit>().clearAll();
                          if (context.mounted) {
                            AppFeedback.showInfo(
                              context,
                              l10n.notificationsCleared,
                            );
                          }
                        },
                        icon: Icon(
                          Icons.delete_sweep_outlined,
                          size: 18,
                          color: colorScheme.error,
                        ),
                        label: Text(
                          l10n.notificationsClearAll,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Notifications Feed
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (state.status == NotificationsStatus.failure &&
                        state.items.isEmpty) {
                      return AppErrorView(
                        failure: state.failure,
                        onRetry: () => unawaited(
                          context.read<NotificationsCubit>().loadNotifications(
                            forceRefresh: true,
                          ),
                        ),
                      );
                    }

                    final visible = isLoading
                        ? AppNotification.placeholders
                        : state.visibleItems;

                    if (visible.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: () => context
                            .read<NotificationsCubit>()
                            .loadNotifications(forceRefresh: true),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          children: <Widget>[
                            const SizedBox(height: AppSpacing.xxl),
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: appColors.tileSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.notifications_none_rounded,
                                size: 36,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              state.filter == NotificationsFilter.unread
                                  ? l10n.notificationsEmptyUnread
                                  : l10n.notificationsEmptyTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            if (state.filter ==
                                NotificationsFilter.all) ...<Widget>[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.notificationsEmptySubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: appColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => context
                          .read<NotificationsCubit>()
                          .loadNotifications(forceRefresh: true),
                      child: ResponsiveCenter(
                        maxWidth: 680,
                        child: AppSkeletonizer(
                          enabled: isLoading,
                          child: ListView.separated(
                            physics: isLoading
                                ? const NeverScrollableScrollPhysics()
                                : const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.xxl,
                            ),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm + 2),
                            itemBuilder: (context, index) {
                              final item = visible[index];
                              final card = _NotificationCard(
                                item: item,
                                lang: lang,
                                relativeTime: _formatRelativeTime(
                                  item.createdAt,
                                  l10n,
                                ),
                                onTap: isLoading
                                    ? null
                                    : () =>
                                          _handleNotificationTap(context, item),
                              );
                              if (isLoading) return card;
                              return Dismissible(
                                key: ValueKey<String>(item.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => unawaited(
                                  context
                                      .read<NotificationsCubit>()
                                      .deleteNotification(item.id),
                                ),
                                background: Container(
                                  alignment: AlignmentDirectional.centerEnd,
                                  padding: const EdgeInsetsDirectional.only(
                                    end: AppSpacing.lg,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.error,
                                    borderRadius: AppRadius.lgBorder,
                                  ),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    color: appColors.onBanner,
                                  ),
                                ),
                                child: card,
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.lang,
    required this.relativeTime,
    this.onTap,
  });

  final AppNotification item;
  final String lang;
  final String relativeTime;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    final (icon, accent) = switch (item.type) {
      NotificationType.order => (
        Icons.receipt_long_rounded,
        colorScheme.primary,
      ),
      NotificationType.offer => (
        Icons.local_offer_rounded,
        appColors.badgeDiscount,
      ),
      NotificationType.delivery => (
        Icons.local_shipping_outlined,
        appColors.success,
      ),
      NotificationType.system => (Icons.stars_rounded, appColors.warning),
    };

    return Material(
      color: item.isRead
          ? colorScheme.surface
          : colorScheme.primary.withValues(alpha: 0.06),
      borderRadius: AppRadius.lgBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(
              color: item.isRead
                  ? appColors.cardBorder
                  : colorScheme.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Icon(icon, size: 22, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.localizedTitle(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: item.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.localizedBody(lang),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      relativeTime,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: appColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
