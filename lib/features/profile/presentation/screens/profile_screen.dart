import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_countries.dart';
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
import 'package:remas_land/core/widgets/country_picker_sheet.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

/// User Profile & Preferences screen matching Figma frames 1:1244 (Light) & 1:3244 (Dark).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<({String? base64, String? error})> _pickAvatarBase64(
    BuildContext context,
    ImageSource source,
  ) async {
    final l10n = context.l10n;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return (base64: null, error: null);
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        return (base64: null, error: l10n.profilePhotoPickFailed);
      }
      return (base64: base64Encode(bytes), error: null);
    } on MissingPluginException {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    } on PlatformException {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    } on Exception {
      return (base64: null, error: l10n.profilePhotoPickFailed);
    }
  }

  Future<void> _showPhotoPreviewDialog(
    BuildContext context, {
    required String avatarBase64,
    required String initials,
  }) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final l10n = context.l10n;
    Uint8List? bytes;
    try {
      bytes = base64Decode(avatarBase64);
    } on FormatException {
      bytes = null;
    }

    return showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: colorScheme.scrim,
      builder: (dialogCtx) {
        return Dialog.fullscreen(
          key: const Key('photo_preview_fullscreen'),
          backgroundColor: colorScheme.scrim,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Full-screen zoomable & pannable photo canvas
              if (bytes != null)
                InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: SizedBox.expand(
                    child: Center(
                      child: Image.memory(
                        bytes,
                        key: const Key('photo_preview_image'),
                        width: double.infinity,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => _ProfileAvatar(
                          initials: initials,
                          borderColor: appColors.onBanner,
                          size: 160,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Center(
                  child: _ProfileAvatar(
                    initials: initials,
                    borderColor: appColors.onBanner,
                    size: 160,
                  ),
                ),
              // Subtle top scrim bar with title and accessible close button
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        colorScheme.scrim.withValues(alpha: 0.72),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.profileViewPhoto,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: appColors.onBanner,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: l10n.profileCancel,
                            child: Material(
                              color: appColors.onBanner.withValues(alpha: 0.16),
                              shape: const CircleBorder(),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: IconButton(
                                  key: const Key('photo_preview_close_btn'),
                                  onPressed: () =>
                                      Navigator.of(dialogCtx).pop(),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: appColors.onBanner,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<_PhotoAction?> _showPhotoSourceSheet(
    BuildContext context, {
    required bool hasPhoto,
  }) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return showModalBottomSheet<_PhotoAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appColors.cardBorder,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  hasPhoto ? l10n.profileChangePhoto : l10n.profileAddPhoto,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (hasPhoto)
                  ListTile(
                    key: const Key('photo_source_view'),
                    leading: Icon(
                      Icons.visibility_outlined,
                      color: colorScheme.primary,
                    ),
                    title: Text(l10n.profileViewPhoto),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdBorder,
                    ),
                    onTap: () => Navigator.of(sheetCtx).pop(_PhotoAction.view),
                  ),
                ListTile(
                  key: const Key('photo_source_gallery'),
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.profilePickGallery),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdBorder,
                  ),
                  onTap: () => Navigator.of(sheetCtx).pop(_PhotoAction.gallery),
                ),
                ListTile(
                  key: const Key('photo_source_camera'),
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.profilePickCamera),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdBorder,
                  ),
                  onTap: () => Navigator.of(sheetCtx).pop(_PhotoAction.camera),
                ),
                if (hasPhoto)
                  ListTile(
                    key: const Key('photo_source_remove'),
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: colorScheme.error,
                    ),
                    title: Text(
                      l10n.profileRemovePhoto,
                      style: TextStyle(color: colorScheme.error),
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdBorder,
                    ),
                    onTap: () =>
                        Navigator.of(sheetCtx).pop(_PhotoAction.remove),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showQuickAvatarSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final cubit = context.read<ProfileCubit>();
    final l10n = context.l10n;
    final action = await _showPhotoSourceSheet(
      context,
      hasPhoto: profile.hasAvatar,
    );
    if (action == null || !context.mounted) return;

    if (action == _PhotoAction.view && profile.hasAvatar) {
      await _showPhotoPreviewDialog(
        context,
        avatarBase64: profile.avatarBase64!,
        initials: profile.initials,
      );
      return;
    }

    if (action == _PhotoAction.remove) {
      final ok = await cubit.updateProfile(removeAvatar: true);
      if (ok && context.mounted) {
        AppFeedback.showSuccess(context, l10n.profilePhotoRemoved);
      }
      return;
    }

    final source = action == _PhotoAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final result = await _pickAvatarBase64(context, source);
    if (!context.mounted) return;
    if (result.error != null) {
      AppFeedback.showError(context, result.error!);
      return;
    }
    if (result.base64 != null) {
      final ok = await cubit.updateProfile(avatarBase64: result.base64);
      if (ok && context.mounted) {
        AppFeedback.showSuccess(context, l10n.profilePhotoUpdated);
      }
    }
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _EditProfileSheetBody(
        profile: profile,
        cubit: cubit,
        onShowPhotoSourceSheet: _showPhotoSourceSheet,
        onPickAvatarBase64: _pickAvatarBase64,
        onShowPhotoPreview: _showPhotoPreviewDialog,
      ),
    );

    if (saved == true && context.mounted) {
      AppFeedback.showSuccess(context, l10n.profileUpdated);
    }
  }

  Future<void> _showAccountDetailsSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _AccountDetailsSheetBody(profile: profile, cubit: cubit),
    );

    if (saved == true && context.mounted) {
      AppFeedback.showSuccess(context, l10n.profileUpdated);
    }
  }

  Future<void> _showEditAddressSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _EditAddressSheetBody(profile: profile, cubit: cubit),
    );

    if (saved == true && context.mounted) {
      AppFeedback.showSuccess(context, l10n.profileUpdated);
    }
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
                state.status == ProfileStatus.initial ||
                state.status == ProfileStatus.loading;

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
                onRefresh: () => context.read<ProfileCubit>().loadProfile(
                  forceRefresh: true,
                ),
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
                                    _ProfileAvatar(
                                      key: const Key('profile_header_avatar'),
                                      initials: activeProfile.initials,
                                      avatarBase64: activeProfile.avatarBase64,
                                      borderColor: appColors.onBanner
                                          .withValues(alpha: 0.35),
                                      onTap: () => _showQuickAvatarSheet(
                                        context,
                                        activeProfile,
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
                                          key: const Key('profile_edit_btn'),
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
                                  unawaited(context.push(AppRoutes.wishlist)),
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
                                  key: const Key(
                                    'profile_account_details_tile',
                                  ),
                                  icon: Icons.badge_outlined,
                                  title: l10n.profileAccountDetails,
                                  onTap: () => _showAccountDetailsSheet(
                                    context,
                                    activeProfile,
                                  ),
                                ),
                                _ProfileMenuTile(
                                  icon: Icons.receipt_long_outlined,
                                  title: l10n.profileMyOrders,
                                  onTap: () => _showMyOrdersSheet(context),
                                ),
                                _ProfileMenuTile(
                                  key: const Key('profile_wishlist_tile'),
                                  icon: Icons.favorite_border_rounded,
                                  title: l10n.navWishlist,
                                  onTap: () => unawaited(
                                    context.push(AppRoutes.wishlist),
                                  ),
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

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.initials,
    required this.borderColor,
    this.avatarBase64,
    this.size = 92,
    this.onTap,
    super.key,
  });

  final String initials;
  final String? avatarBase64;
  final Color borderColor;
  final double size;
  final VoidCallback? onTap;

  Uint8List? _decodeBytes() {
    final raw = avatarBase64;
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final bytes = _decodeBytes();

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: appColors.tileSurface,
        border: Border.all(color: borderColor, width: 4),
      ),
      alignment: Alignment.center,
      child: bytes != null
          ? ClipOval(
              child: Image.memory(
                bytes,
                width: size - 8,
                height: size - 8,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => _InitialsText(
                  initials: initials,
                  size: size,
                  color: colorScheme.primary,
                ),
              ),
            )
          : _InitialsText(
              initials: initials,
              size: size,
              color: colorScheme.primary,
            ),
    );

    if (onTap == null) return avatar;
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: avatar,
      ),
    );
  }
}

enum _PhotoAction { view, gallery, camera, remove }

class _EditProfileSheetBody extends StatefulWidget {
  const _EditProfileSheetBody({
    required this.profile,
    required this.cubit,
    required this.onShowPhotoSourceSheet,
    required this.onPickAvatarBase64,
    required this.onShowPhotoPreview,
  });

  final UserProfile profile;
  final ProfileCubit cubit;
  final Future<_PhotoAction?> Function(
    BuildContext context, {
    required bool hasPhoto,
  })
  onShowPhotoSourceSheet;
  final Future<({String? base64, String? error})> Function(
    BuildContext context,
    ImageSource source,
  )
  onPickAvatarBase64;
  final Future<void> Function(
    BuildContext context, {
    required String avatarBase64,
    required String initials,
  })
  onShowPhotoPreview;

  @override
  State<_EditProfileSheetBody> createState() => _EditProfileSheetBodyState();
}

class _EditProfileSheetBodyState extends State<_EditProfileSheetBody> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  String? _draftAvatar;
  bool _avatarChanged = false;
  bool _isSaving = false;
  String? _inlinePhotoError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _phoneCtrl = TextEditingController(text: widget.profile.phone);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _draftAvatar = widget.profile.avatarBase64;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  bool get _hasDraftPhoto => _draftAvatar != null && _draftAvatar!.isNotEmpty;

  Future<void> _choosePhoto() async {
    final action = await widget.onShowPhotoSourceSheet(
      context,
      hasPhoto: _hasDraftPhoto,
    );
    if (action == null || !mounted) return;

    if (action == _PhotoAction.view && _hasDraftPhoto) {
      await widget.onShowPhotoPreview(
        context,
        avatarBase64: _draftAvatar!,
        initials: widget.profile.initials,
      );
      return;
    }

    if (action == _PhotoAction.remove) {
      setState(() {
        _draftAvatar = null;
        _avatarChanged = true;
        _inlinePhotoError = null;
      });
      return;
    }

    final source = action == _PhotoAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final result = await widget.onPickAvatarBase64(context, source);
    if (!mounted) return;
    if (result.error != null) {
      setState(() => _inlinePhotoError = result.error);
      return;
    }
    if (result.base64 != null) {
      setState(() {
        _draftAvatar = result.base64;
        _avatarChanged = true;
        _inlinePhotoError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: appColors.cardBorder,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.profileEditTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Column(
                children: <Widget>[
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      _ProfileAvatar(
                        initials: widget.profile.initials,
                        avatarBase64: _draftAvatar,
                        size: 84,
                        borderColor: colorScheme.primary.withValues(
                          alpha: 0.35,
                        ),
                        onTap: _choosePhoto,
                      ),
                      PositionedDirectional(
                        bottom: 0,
                        end: 0,
                        child: Material(
                          color: colorScheme.primary,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: colorScheme.surface,
                              width: 2,
                            ),
                          ),
                          child: InkWell(
                            key: const Key('edit_sheet_photo_badge'),
                            customBorder: const CircleBorder(),
                            onTap: _choosePhoto,
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: Icon(
                                Icons.camera_alt_outlined,
                                size: 14,
                                color: appColors.onBanner,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      if (_hasDraftPhoto)
                        OutlinedButton.icon(
                          key: const Key('edit_sheet_view_photo_btn'),
                          onPressed: () => unawaited(
                            widget.onShowPhotoPreview(
                              context,
                              avatarBase64: _draftAvatar!,
                              initials: widget.profile.initials,
                            ),
                          ),
                          icon: const Icon(Icons.visibility_outlined, size: 17),
                          label: Text(l10n.profileViewPhoto),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 38),
                            side: BorderSide(color: appColors.cardBorder),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.pillBorder,
                            ),
                          ),
                        ),
                      OutlinedButton.icon(
                        key: const Key('edit_sheet_change_photo_btn'),
                        onPressed: _choosePhoto,
                        icon: const Icon(Icons.photo_camera_outlined, size: 17),
                        label: Text(
                          _hasDraftPhoto
                              ? l10n.profileChangePhoto
                              : l10n.profileAddPhoto,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 38),
                          side: BorderSide(color: appColors.cardBorder),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.pillBorder,
                          ),
                        ),
                      ),
                      if (_hasDraftPhoto)
                        TextButton.icon(
                          key: const Key('edit_sheet_remove_photo_btn'),
                          onPressed: () {
                            setState(() {
                              _draftAvatar = null;
                              _avatarChanged = true;
                            });
                          },
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                            color: colorScheme.error,
                          ),
                          label: Text(
                            l10n.profileRemovePhoto,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                    ],
                  ),
                  if (_inlinePhotoError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _inlinePhotoError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.profileNameLabel),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.profilePhoneLabel),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('edit_sheet_email_field'),
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l10n.profileEmailLabel),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final trimmedEmail = _emailCtrl.text.trim();
                        final ok = await widget.cubit.updateProfile(
                          name: _nameCtrl.text,
                          phone: _phoneCtrl.text,
                          email:
                              trimmedEmail.isNotEmpty &&
                                  trimmedEmail != widget.profile.email
                              ? trimmedEmail
                              : null,
                          avatarBase64: _avatarChanged && _hasDraftPhoto
                              ? _draftAvatar
                              : null,
                          removeAvatar: _avatarChanged && !_hasDraftPhoto,
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop(true);
                        } else {
                          setState(() => _isSaving = false);
                        }
                      },
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: appColors.onBanner,
                        ),
                      )
                    : Text(l10n.profileSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountDetailsSheetBody extends StatefulWidget {
  const _AccountDetailsSheetBody({required this.profile, required this.cubit});

  final UserProfile profile;
  final ProfileCubit cubit;

  @override
  State<_AccountDetailsSheetBody> createState() =>
      _AccountDetailsSheetBodyState();
}

class _AccountDetailsSheetBodyState extends State<_AccountDetailsSheetBody> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  String? _selectedNationality;
  ProfileGender? _selectedGender;
  String? _selectedBirthDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _phoneCtrl = TextEditingController(text: widget.profile.phone);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _selectedNationality = widget.profile.nationality;
    _selectedGender = widget.profile.gender;
    _selectedBirthDate = widget.profile.birthDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  DateTime? _parseIsoDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  IconData _genderIcon(ProfileGender? gender) {
    return switch (gender) {
      ProfileGender.male => Icons.male_rounded,
      ProfileGender.female => Icons.female_rounded,
      ProfileGender.preferNotToSay => Icons.remove_circle_outline_rounded,
      null => Icons.wc_rounded,
    };
  }

  String _nationalityDisplayText(String langCode, String fallbackHint) {
    final raw = _selectedNationality?.trim();
    if (raw == null || raw.isEmpty) return fallbackHint;
    final matched = findCountryByValue(raw);
    return matched != null ? matched.displayLabel(langCode) : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final langCode = Localizations.localeOf(context).languageCode;
    final hasNationality =
        _selectedNationality != null && _selectedNationality!.trim().isNotEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: appColors.cardBorder,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.profileAccountDetails,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('account_details_name_field'),
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.profileNameLabel,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              key: const Key('account_details_nationality_field'),
              borderRadius: AppRadius.mdBorder,
              onTap: () async {
                final current = findCountryByValue(_selectedNationality);
                final picked = await showCountryPickerSheet(
                  context,
                  selectedCode: current?.code,
                );
                if (picked != null && mounted) {
                  setState(() => _selectedNationality = picked.nameEn);
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.profileNationalityLabel,
                  prefixIcon: const Icon(Icons.public_outlined),
                  suffixIcon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22,
                  ),
                ),
                child: Text(
                  _nationalityDisplayText(
                    langCode,
                    l10n.profileNationalityHint,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: hasNationality
                        ? colorScheme.onSurface
                        : appColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('account_details_phone_field'),
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.profilePhoneLabel,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('account_details_email_field'),
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.profileEmailLabel,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              key: const Key('account_details_birth_date_field'),
              borderRadius: AppRadius.mdBorder,
              onTap: () async {
                final now = DateTime.now();
                final initial =
                    _parseIsoDate(_selectedBirthDate) ?? DateTime(2000);
                final picked = await showDatePicker(
                  context: context,
                  initialDate: initial.isAfter(now) ? now : initial,
                  firstDate: DateTime(1920),
                  lastDate: now,
                );
                if (picked != null && mounted) {
                  setState(() => _selectedBirthDate = _formatIsoDate(picked));
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.profileBirthDateLabel,
                  prefixIcon: const Icon(Icons.cake_outlined),
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                  ),
                ),
                child: Text(
                  _selectedBirthDate ?? l10n.profileBirthDateHint,
                  style: TextStyle(
                    fontSize: 14,
                    color: _selectedBirthDate != null
                        ? colorScheme.onSurface
                        : appColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ProfileGender>(
              key: const Key('account_details_gender_field'),
              initialValue: _selectedGender,
              isExpanded: true,
              dropdownColor: colorScheme.surface,
              borderRadius: AppRadius.mdBorder,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: appColors.textMuted,
              ),
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: l10n.profileGenderLabel,
                prefixIcon: Icon(_genderIcon(_selectedGender)),
              ),
              onChanged: (value) => setState(() => _selectedGender = value),
              selectedItemBuilder: (context) => <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.profileGenderMale,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.profileGenderFemale,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.profileGenderPreferNotToSay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              items: <DropdownMenuItem<ProfileGender>>[
                DropdownMenuItem<ProfileGender>(
                  key: const Key('account_details_gender_male'),
                  value: ProfileGender.male,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.male_rounded,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.profileGenderMale,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem<ProfileGender>(
                  key: const Key('account_details_gender_female'),
                  value: ProfileGender.female,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.female_rounded,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.profileGenderFemale,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem<ProfileGender>(
                  key: const Key('account_details_gender_prefer_not_to_say'),
                  value: ProfileGender.preferNotToSay,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.remove_circle_outline_rounded,
                        size: 20,
                        color: appColors.textMuted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.profileGenderPreferNotToSay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 48,
              child: FilledButton(
                key: const Key('account_details_save_btn'),
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final trimmedEmail = _emailCtrl.text.trim();
                        final ok = await widget.cubit.updateProfile(
                          name: _nameCtrl.text,
                          phone: _phoneCtrl.text,
                          email:
                              trimmedEmail.isNotEmpty &&
                                  trimmedEmail != widget.profile.email
                              ? trimmedEmail
                              : null,
                          nationality: _selectedNationality,
                          gender: _selectedGender,
                          birthDate: _selectedBirthDate,
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop(true);
                        } else {
                          setState(() => _isSaving = false);
                        }
                      },
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: appColors.onBanner,
                        ),
                      )
                    : Text(l10n.profileSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditAddressSheetBody extends StatefulWidget {
  const _EditAddressSheetBody({required this.profile, required this.cubit});

  final UserProfile profile;
  final ProfileCubit cubit;

  @override
  State<_EditAddressSheetBody> createState() => _EditAddressSheetBodyState();
}

class _EditAddressSheetBodyState extends State<_EditAddressSheetBody> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _lineCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.profile.addressLabel);
    _lineCtrl = TextEditingController(text: widget.profile.addressLine);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _lineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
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
                color: context.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _labelCtrl,
              decoration: InputDecoration(
                labelText: l10n.paymentAddressLabelField,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _lineCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.paymentAddressLineField,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        final ok = await widget.cubit.updateProfile(
                          addressLabel: _labelCtrl.text,
                          addressLine: _lineCtrl.text,
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop(true);
                        } else {
                          setState(() => _isSaving = false);
                        }
                      },
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: appColors.onBanner,
                        ),
                      )
                    : Text(l10n.paymentSaveAddress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InitialsText extends StatelessWidget {
  const _InitialsText({
    required this.initials,
    required this.size,
    required this.color,
  });

  final String initials;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      initials,
      style: TextStyle(
        fontSize: size * 0.3,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    );
  }
}
