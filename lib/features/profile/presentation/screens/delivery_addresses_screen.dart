import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_back_button.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:remas_land/features/profile/presentation/cubit/profile_state.dart';

/// Dedicated full-screen Delivery Addresses management page.
class DeliveryAddressesScreen extends StatefulWidget {
  const DeliveryAddressesScreen({super.key});

  @override
  State<DeliveryAddressesScreen> createState() =>
      _DeliveryAddressesScreenState();
}

class _DeliveryAddressesScreenState extends State<DeliveryAddressesScreen> {
  final _labelCtrl = TextEditingController();
  final _lineCtrl = TextEditingController();
  bool _hydrated = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final initial = context.read<ProfileCubit>().state.profile;
    if (initial != null) {
      _hydrate(initial);
    }
  }

  void _hydrate(UserProfile profile) {
    if (_hydrated) return;
    _hydrated = true;
    _labelCtrl.text = profile.addressLabel;
    _lineCtrl.text = profile.addressLine;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _lineCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final ok = await context.read<ProfileCubit>().updateProfile(
      addressLabel: _labelCtrl.text.trim(),
      addressLine: _lineCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      AppFeedback.showSuccess(context, context.l10n.profileUpdated);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Scaffold(
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (prev, curr) =>
            prev.profile != curr.profile || prev.failure != curr.failure,
        listener: (context, state) {
          final loaded = state.profile;
          if (loaded != null && !_hydrated) {
            setState(() => _hydrate(loaded));
          }
          final failure = state.failure;
          if (failure != null) {
            AppFeedback.showFailure(context, failure);
          }
        },
        builder: (context, state) {
          final isLoading =
              state.profile == null &&
              (state.status == ProfileStatus.initial ||
                  state.status == ProfileStatus.loading);
          final profile = state.profile;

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
                      key: const Key('delivery_addresses_back_btn'),
                      elevated: true,
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.profile);
                        }
                      },
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: appColors.onBanner.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: appColors.onBanner,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.profileDeliveryAddresses,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: appColors.onBanner,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: AppSkeletonizer(
                  enabled: isLoading,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    child: ResponsiveCenter(
                      maxWidth: 640,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Active Saved Address Preview Card
                          if (profile != null &&
                              profile.addressLine.isNotEmpty) ...<Widget>[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: appColors.tileSurface,
                                borderRadius: AppRadius.lgBorder,
                                border: Border.all(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.location_on_rounded,
                                      size: 20,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          profile.addressLabel.isEmpty
                                              ? l10n.profileAddressLabel
                                              : profile.addressLabel,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          profile.addressLine,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.45,
                                            color: appColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],

                          // Address Edit Form Card
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: AppRadius.lgBorder,
                              border: Border.all(color: appColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  l10n.paymentEditAddressTitle,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_address_label_field'),
                                  controller: _labelCtrl,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.paymentAddressLabelField,
                                    prefixIcon: const Icon(
                                      Icons.bookmark_outline_rounded,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  key: const Key('edit_address_line_field'),
                                  controller: _lineCtrl,
                                  minLines: 2,
                                  maxLines: 4,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    labelText: l10n.paymentAddressLineField,
                                    prefixIcon: const Icon(Icons.map_outlined),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Sticky Bottom Save CTA
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border(top: BorderSide(color: appColors.cardBorder)),
                ),
                child: SafeArea(
                  top: false,
                  child: ResponsiveCenter(
                    maxWidth: 640,
                    child: AppButton(
                      key: const Key('edit_address_save_btn'),
                      label: l10n.paymentSaveAddress,
                      isLoading: _isSaving,
                      onPressed: isLoading ? null : () => unawaited(_save()),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
