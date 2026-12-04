import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/localization/cubit/locale_cubit.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/cubit/theme_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_durations.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

/// User Profile & Preferences screen matching Figma frames 1:1244 (Light) & 1:3244 (Dark).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();
    final nameCtrl = TextEditingController(text: profile.name);
    final phoneCtrl = TextEditingController(text: profile.phone);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.profileEditTitle,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: sheetCtx.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.profileNameLabel),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l10n.profilePhoneLabel),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    final ok = await cubit.updateProfile(
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                    );
                    if (ok && sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop();
                      if (context.mounted) {
                        AppFeedback.showSuccess(context, l10n.profileUpdated);
                      }
                    }
                  },
                  child: Text(l10n.profileSave),
                ),
              ),
            ],
          ),
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _showEditAddressSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();
    final labelCtrl = TextEditingController(text: profile.addressLabel);
    final lineCtrl = TextEditingController(text: profile.addressLine);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.paymentEditAddressTitle,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: sheetCtx.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: labelCtrl,
                decoration: InputDecoration(
                  labelText: l10n.paymentAddressLabelField,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: lineCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.paymentAddressLineField,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    final ok = await cubit.updateProfile(
                      addressLabel: labelCtrl.text,
                      addressLine: lineCtrl.text,
                    );
                    if (ok && sheetCtx.mounted) {
                      Navigator.of(sheetCtx).pop();
                      if (context.mounted) {
                        AppFeedback.showSuccess(context, l10n.profileUpdated);
                      }
                    }
                  },
                  child: Text(l10n.paymentSaveAddress),
                ),
              ),
            ],
          ),
        );
      },
    );

    labelCtrl.dispose();
    lineCtrl.dispose();
  }

  Future<void> _showMyOrdersSheet(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    unawaited(cubit.loadOrders());

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        final l10n = sheetCtx.l10n;
        final appColors = sheetCtx.appColors;
        return BlocProvider<ProfileCubit>.value(
          value: cubit,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (ctx, state) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.profileMyOrders,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ctx.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (state.orders.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xl,
                          ),
                          child: Text(
                            l10n.profileNoOrdersYet,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: appColors.textSecondary),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 360),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: state.orders.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (_, index) {
                              final order = state.orders[index];
                              return ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.mdBorder,
                                  side: BorderSide(color: appColors.cardBorder),
                                ),
                                tileColor: appColors.tileSurface,
                                title: Text(
                                  '#${order.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${order.paymentLabel} • ${l10n.orderSuccessItemsTitle(order.itemCount)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Text(
                                  '${order.total} ${l10n.commonCurrency}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: ctx.colorScheme.primary,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.of(sheetCtx).pop();
                                  unawaited(
                                    context.push(
                                      AppRoutes.orderSuccessPath(order.id),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInfoSheet(
    BuildContext context, {
    required String title,
    required String body,
    required IconData icon,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(icon, color: sheetCtx.colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: sheetCtx.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 14,
                    color: sheetCtx.appColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    required VoidCallback onConfirmed,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.profileCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: dialogCtx.colorScheme.error,
              foregroundColor: dialogCtx.appColors.onBanner,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      onConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<CatalogSyncCubit, CatalogSyncState>(
      listener: (context, _) {
        unawaited(context.read<ProfileCubit>().loadProfile());
      },
      child: Scaffold(
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listenWhen: (prev, curr) => prev.failure != curr.failure,
          listener: (context, state) {
            final failure = state.failure;
            if (failure != null && state.profile != null) {
              AppFeedback.showFailure(context, failure);
            }
          },
          builder: (context, state) {
            final profile = state.profile;
            if (state.status == ProfileStatus.failure && profile == null) {
              return AppErrorView(
                failure: state.failure,
                onRetry: () => context.read<ProfileCubit>().loadProfile(),
              );
            }

            final isLoading =
                (state.status == ProfileStatus.initial ||
                    state.status == ProfileStatus.loading) &&
                profile == null;

            final activeProfile =
                profile ??
                const UserProfile(
                  id: 0,
                  name: 'Mohamed Ahmed',
                  email: 'demo@remasland.com',
                  phone: '01012345678',
                  points: 350,
                  ordersCount: 0,
                  wishlistCount: 0,
                  addressLabel: 'Home',
                  addressLine: '5th Settlement, Al Narges, Villa 14, New Cairo',
                );

            return ResponsiveCenter(
              child: RefreshIndicator(
                onRefresh: () => context.read<ProfileCubit>().loadProfile(),
                child: AppSkeletonizer(
                  enabled: isLoading,
                  child: ListView(
                    physics: isLoading
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.xxl + AppSpacing.xl,
                    ),
                    children: <Widget>[
                      // Curved Royal Navy Header + Overlapping 3-Column Stats Card
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              MediaQuery.paddingOf(context).top + AppSpacing.xl,
                              AppSpacing.lg,
                              72,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(36),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  appColors.bannerStart,
                                  appColors.bannerEnd,
                                ],
                              ),
                            ),
                            child: Column(
                              children: <Widget>[
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: <Widget>[
                                    Container(
                                      width: 92,
                                      height: 92,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: appColors.tileSurface,
                                        border: Border.all(
                                          color: appColors.onBanner.withValues(
                                            alpha: 0.35,
                                          ),
                                          width: 4,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        activeProfile.initials,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    PositionedDirectional(
                                      bottom: 0,
                                      end: 0,
                                      child: Material(
                                        color: appColors.bannerStart,
                                        shape: CircleBorder(
                                          side: BorderSide(
                                            color: appColors.onBanner,
                                            width: 2,
                                          ),
                                        ),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () => _showEditProfileSheet(
                                            context,
                                            activeProfile,
                                          ),
                                          child: SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: Icon(
                                              Icons.edit_outlined,
                                              size: 15,
                                              color: appColors.onBanner,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  activeProfile.name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: appColors.onBanner,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeProfile.email,
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: appColors.bannerSubtitle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            left: AppSpacing.lg,
                            right: AppSpacing.lg,
                            bottom: -36,
                            child: _StatsOverviewCard(
                              ordersCount: activeProfile.ordersCount,
                              wishlistCount: activeProfile.wishlistCount,
                              points: activeProfile.points,
                              onOrdersTap: () => _showMyOrdersSheet(context),
                              onWishlistTap: () =>
                                  context.go(AppRoutes.wishlist),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 56),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          children: <Widget>[
                            // Account Section
                            _ProfileSectionCard(
                              title: l10n.profileAccountSection,
                              children: <Widget>[
                                _ProfileMenuTile(
                                  icon: Icons.receipt_long_outlined,
                                  title: l10n.profileMyOrders,
                                  onTap: () => _showMyOrdersSheet(context),
                                ),
                                _ProfileMenuTile(
                                  icon: Icons.location_on_outlined,
                                  title: l10n.profileDeliveryAddresses,
                                  subtitle: activeProfile.addressLine.isEmpty
                                      ? null
                                      : activeProfile.addressLine,
                                  onTap: () => _showEditAddressSheet(
                                    context,
                                    activeProfile,
                                  ),
                                ),
                                _ProfileMenuTile(
                                  icon: Icons.credit_card_outlined,
                                  title: l10n.profilePaymentMethods,
                                  onTap: () => _showInfoSheet(
                                    context,
                                    title: l10n.profileSavedCardsTitle,
                                    body:
                                        '${l10n.paymentCardGoldLabel} (•••• 4242)\n${l10n.paymentWalletTitle}\n${l10n.paymentCodTitle}',
                                    icon: Icons.credit_card_outlined,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            // Preferences Section (Live Dark Mode Switch + Live AR/EN Switch)
                            _ProfileSectionCard(
                              title: l10n.profilePreferencesSection,
                              children: <Widget>[
                                _ProfileMenuTile(
                                  icon: Icons.dark_mode_outlined,
                                  title: l10n.profileDarkMode,
                                  trailing: Switch.adaptive(
                                    key: const Key('profile_dark_mode_switch'),
                                    value: isDark,
                                    onChanged: (enabled) =>
                                        context.read<ThemeCubit>().setThemeMode(
                                          enabled
                                              ? ThemeMode.dark
                                              : ThemeMode.light,
                                        ),
                                  ),
                                  onTap: () =>
                                      context.read<ThemeCubit>().setThemeMode(
                                        isDark
                                            ? ThemeMode.light
                                            : ThemeMode.dark,
                                      ),
                                ),
                                _ProfileMenuTile(
                                  key: const Key('profile_language_tile'),
                                  icon: Icons.language_rounded,
                                  title: l10n.profileLanguage,
                                  subtitle: l10n.profileCurrentLanguage,
                                  trailing: _LanguageSegmentedToggle(
                                    activeCode: Localizations.localeOf(context)
                                        .languageCode,
                                    onSelect: (locale) {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                      unawaited(
                                        context.read<LocaleCubit>().setLocale(
                                          locale,
                                        ),
                                      );
                                    },
                                  ),
                                  onTap: () {
                                    unawaited(HapticFeedback.selectionClick());
                                    unawaited(
                                      context
                                          .read<LocaleCubit>()
                                          .toggleLocale(),
                                    );
                                  },
                                ),
                                _ProfileMenuTile(
                                  icon: Icons.help_outline_rounded,
                                  title: l10n.profileHelpSupport,
                                  onTap: () => _showInfoSheet(
                                    context,
                                    title: l10n.profileHelpSupport,
                                    body: l10n.profileSupportPhone,
                                    icon: Icons.headset_mic_outlined,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            // Delete Account Action
                            _DangerActionButton(
                              icon: Icons.delete_outline_rounded,
                              label: l10n.profileDeleteAccount,
                              isStrong: false,
                              onTap: state.isSigningOut
                                  ? null
                                  : () => _confirmAction(
                                      context,
                                      title: l10n.profileDeleteConfirmTitle,
                                      body: l10n.profileDeleteConfirmBody,
                                      confirmLabel: l10n.profileDeleteAccount,
                                      onConfirmed: () => unawaited(
                                        context
                                            .read<ProfileCubit>()
                                            .deleteAccount(),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.sm + 4),
                            // Sign Out Action
                            _DangerActionButton(
                              key: const Key('profile_logout_button'),
                              icon: Icons.logout_rounded,
                              label: l10n.profileLogout,
                              isStrong: true,
                              isLoading: state.isSigningOut,
                              onTap: state.isSigningOut
                                  ? null
                                  : () => _confirmAction(
                                      context,
                                      title: l10n.profileLogoutConfirmTitle,
                                      body: l10n.profileLogoutConfirmBody,
                                      confirmLabel: l10n.profileLogout,
                                      onConfirmed: () => unawaited(
                                        context.read<ProfileCubit>().signOut(),
                                      ),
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
          },
        ),
      ),
    );
  }
}

class _StatsOverviewCard extends StatelessWidget {
  const _StatsOverviewCard({
    required this.ordersCount,
    required this.wishlistCount,
    required this.points,
    required this.onOrdersTap,
    required this.onWishlistTap,
  });

  final int ordersCount;
  final int wishlistCount;
  final int points;
  final VoidCallback onOrdersTap;
  final VoidCallback onWishlistTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: appColors.cardBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: appColors.buttonShadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            Expanded(
              child: _StatColumn(
                value: '$ordersCount',
                label: l10n.profileOrdersStat,
                onTap: onOrdersTap,
              ),
            ),
            VerticalDivider(color: appColors.cardBorder, width: 1),
            Expanded(
              child: _StatColumn(
                value: '$wishlistCount',
                label: l10n.profileWishlistStat,
                onTap: onWishlistTap,
              ),
            ),
            VerticalDivider(color: appColors.cardBorder, width: 1),
            Expanded(
              child: _StatColumn(
                value: '$points',
                label: l10n.profilePointsStat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label, this.onTap});

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smBorder,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: appColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) Divider(color: appColors.cardBorder, height: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 4),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: appColors.tileSurface,
                borderRadius: AppRadius.smBorder,
              ),
              child: Icon(icon, size: 19, color: colorScheme.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: appColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: appColors.textMuted,
                ),
          ],
        ),
      ),
    );
  }
}

class _DangerActionButton extends StatelessWidget {
  const _DangerActionButton({
    required this.icon,
    required this.label,
    required this.isStrong,
    required this.onTap,
    this.isLoading = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool isStrong;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return SizedBox(
      height: 50,
      width: double.infinity,
      child: Material(
        color: appColors.offerPillBg.withValues(alpha: isStrong ? 0.65 : 0.35),
        borderRadius: AppRadius.mdBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdBorder,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: appColors.offerPillText,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(icon, size: 19, color: appColors.offerPillText),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: appColors.offerPillText,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSegmentedToggle extends StatelessWidget {
  const _LanguageSegmentedToggle({
    required this.activeCode,
    required this.onSelect,
  });

  final String activeCode;
  final ValueChanged<Locale> onSelect;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isAr = activeCode == 'ar';

    Widget buildChip({
      required String label,
      required bool selected,
      required Locale locale,
      required Key chipKey,
    }) {
      return Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          key: chipKey,
          onTap: () => onSelect(locale),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: AppDurations.defaultCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: selected ? colorScheme.primary : Colors.transparent,
              borderRadius: AppRadius.pillBorder,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? appColors.onBanner : appColors.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: appColors.tileSurface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          buildChip(
            chipKey: const Key('lang_pill_ar'),
            label: 'عربي',
            selected: isAr,
            locale: const Locale('ar'),
          ),
          buildChip(
            chipKey: const Key('lang_pill_en'),
            label: 'EN',
            selected: !isAr,
            locale: const Locale('en'),
          ),
        ],
      ),
    );
  }
}
