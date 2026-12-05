import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_cubit.dart';
import 'package:remas_land/features/checkout/presentation/cubit/payment_state.dart';
import 'package:remas_land/features/checkout/presentation/widgets/checkout_product_l10n.dart';

/// Payment & Checkout screen matching Figma frames 1:1864 (Light) & 1:3979 (Dark).
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _couponController = TextEditingController(
    text: 'REMAS10',
  );

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _showEditAddressSheet(
    BuildContext context,
    PaymentState state,
  ) async {
    final l10n = context.l10n;
    final labelCtrl = TextEditingController(text: state.addressLabel);
    final lineCtrl = TextEditingController(text: state.addressLine);
    final cubit = context.read<PaymentCubit>();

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
                  onPressed: () {
                    cubit.updateAddress(
                      label: labelCtrl.text,
                      line: lineCtrl.text,
                    );
                    Navigator.of(sheetCtx).pop();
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<PaymentCubit, PaymentState>(
          listenWhen: (prev, curr) =>
              prev.placedOrder != curr.placedOrder ||
              prev.failure != curr.failure ||
              prev.couponFailure != curr.couponFailure,
          listener: (context, state) {
            final order = state.placedOrder;
            if (state.status == PaymentStatus.success && order != null) {
              context.go(AppRoutes.orderSuccessPath(order.id), extra: order);
              return;
            }
            final err = state.failure ?? state.couponFailure;
            if (err != null && state.items.isNotEmpty) {
              AppFeedback.showFailure(context, err);
            }
          },
          builder: (context, rawState) {
            final isLoading =
                rawState.status == PaymentStatus.initial ||
                rawState.status == PaymentStatus.loading;
            final state = isLoading
                ? rawState.copyWith(
                    items: CheckoutItem.placeholders,
                    addressLabel: 'Home',
                    addressLine:
                        '5th Settlement, Al Narges, Villa 14, New Cairo',
                    recipientName: 'Mohamed Ahmed',
                    recipientPhone: '01012345678',
                  )
                : rawState;

            return ResponsiveCenter(
              child: Column(
                children: <Widget>[
                  AppBrandHeader(onNotificationTap: () {}),
                  _PaymentSubHeader(
                    onBack: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.cart);
                      }
                    },
                  ),
                  Expanded(
                    child:
                        rawState.status == PaymentStatus.failure &&
                            rawState.items.isEmpty
                        ? AppErrorView(
                            failure: rawState.failure,
                            onRetry: () =>
                                context.read<PaymentCubit>().loadCheckout(),
                          )
                        : RefreshIndicator(
                            onRefresh: () => context
                                .read<PaymentCubit>()
                                .loadCheckout(forceRefresh: true),
                            child: AppSkeletonizer(
                              enabled: isLoading,
                              child: ListView(
                                physics: isLoading
                                    ? const NeverScrollableScrollPhysics()
                                    : const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.lg,
                                  AppSpacing.md,
                                  AppSpacing.lg,
                                  AppSpacing.xxl,
                                ),
                                children: <Widget>[
                                  const _CheckoutStepper(),
                                  const SizedBox(height: AppSpacing.md),
                                  _DeliveryAddressCard(
                                    addressLabel: state.addressLabel,
                                    addressLine: state.addressLine,
                                    phone: state.recipientPhone,
                                    onChange: () =>
                                        _showEditAddressSheet(context, state),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  _PaymentMethodsCard(
                                    selected: state.paymentMethod,
                                    cardHolder: state.recipientName,
                                    onSelect: (m) => context
                                        .read<PaymentCubit>()
                                        .selectPaymentMethod(m),
                                  ),
                                  if (state.items.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: AppSpacing.md),
                                    _OrderedItemsPreviewCard(
                                      items: state.items,
                                      onViewDetails: () =>
                                          context.go(AppRoutes.cart),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.md),
                                  _BillBreakdownCard(
                                    state: state,
                                    couponController: _couponController,
                                    onApplyCoupon: () => context
                                        .read<PaymentCubit>()
                                        .applyCoupon(_couponController.text),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  const _TrustBadgesStrip(),
                                  const SizedBox(height: AppSpacing.lg),
                                  _ConfirmPayButton(
                                    total: state.grandTotal,
                                    isLoading: state.isSubmitting,
                                    enabled:
                                        !isLoading && state.items.isNotEmpty,
                                    onPressed: () => context
                                        .read<PaymentCubit>()
                                        .submitOrder(),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    l10n.paymentTermsNote,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: appColors.textMuted,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PaymentSubHeader extends StatelessWidget {
  const _PaymentSubHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(bottom: BorderSide(color: appColors.cardBorder)),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              onPressed: onBack,
              style: IconButton.styleFrom(
                backgroundColor: appColors.tileSurfaceAlt,
              ),
              icon: Icon(
                Icons.arrow_back_rounded,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  l10n.paymentTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.verified_user_outlined,
                      size: 13,
                      color: appColors.linkAccent,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.paymentSecureSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: appColors.linkAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: appColors.tileSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  const _CheckoutStepper();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    final steps =
        <({String label, String number, bool completed, bool active})>[
          (
            label: l10n.paymentStepCart,
            number: '1',
            completed: true,
            active: false,
          ),
          (
            label: l10n.paymentStepPay,
            number: '2',
            completed: false,
            active: true,
          ),
          (
            label: l10n.paymentStepConfirm,
            number: '3',
            completed: false,
            active: false,
          ),
        ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color: i == 0
                              ? Colors.transparent
                              : (steps[i - 1].completed
                                    ? appColors.success
                                    : appColors.cardBorder),
                        ),
                      ),
                      _StepDot(
                        completed: steps[i].completed,
                        active: steps[i].active,
                        number: steps[i].number,
                      ),
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color: i == steps.length - 1
                              ? Colors.transparent
                              : (steps[i].completed
                                    ? appColors.success
                                    : appColors.cardBorder),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    steps[i].label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: steps[i].active || steps[i].completed
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: steps[i].active
                          ? colorScheme.onSurface
                          : (steps[i].completed
                                ? appColors.success
                                : appColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.completed,
    required this.active,
    required this.number,
  });

  final bool completed;
  final bool active;
  final String number;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final filled = completed || active;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed
            ? appColors.success
            : (active ? colorScheme.primary : appColors.tileSurfaceAlt),
      ),
      alignment: Alignment.center,
      child: completed
          ? Icon(Icons.check_rounded, size: 16, color: appColors.onBanner)
          : Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: filled ? appColors.onBanner : appColors.textMuted,
              ),
            ),
    );
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  const _DeliveryAddressCard({
    required this.addressLabel,
    required this.addressLine,
    required this.phone,
    required this.onChange,
  });

  final String addressLabel;
  final String addressLine;
  final String phone;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: appColors.tileSurface,
                  borderRadius: AppRadius.smBorder,
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.paymentDeliveryAddress,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: onChange,
                child: Text(
                  l10n.paymentChange,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: appColors.linkAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 4),
            decoration: BoxDecoration(
              color: appColors.tileSurface,
              borderRadius: AppRadius.smBorder,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              addressLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: appColors.bannerBadgeBg,
                              borderRadius: AppRadius.pillBorder,
                            ),
                            child: Text(
                              l10n.paymentDefaultBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: appColors.linkAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        addressLine,
                        style: TextStyle(
                          fontSize: 13,
                          color: appColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phone,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 12,
                          color: appColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: appColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: appColors.onBanner,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodsCard extends StatelessWidget {
  const _PaymentMethodsCard({
    required this.selected,
    required this.cardHolder,
    required this.onSelect,
  });

  final PaymentMethod selected;
  final String cardHolder;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: appColors.tileSurface,
                  borderRadius: AppRadius.smBorder,
                ),
                child: Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.paymentMethodTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.paymentMethodHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: appColors.linkAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Option 1: Credit / Debit Card with Remas Pay Card visual
          _PaymentOptionTile(
            selected: selected == PaymentMethod.card,
            title: l10n.paymentCardTitle,
            subtitle: l10n.paymentCardSubtitle,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: AppRadius.smBorder,
                border: Border.all(color: appColors.cardBorder),
              ),
              child: Text(
                'VISA  MEEZA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: appColors.linkAccent,
                ),
              ),
            ),
            onTap: () => onSelect(PaymentMethod.card),
            expandedChild: selected == PaymentMethod.card
                ? Column(
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.sm + 4),
                      _RemasPayCardVisual(cardHolder: cardHolder),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.add_circle_outline_rounded,
                            size: 16,
                            color: colorScheme.onSurface,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.paymentCardUseAnother,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              l10n.paymentCardCvvHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: appColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Option 2: Smart Wallets
          _PaymentOptionTile(
            selected: selected == PaymentMethod.wallet,
            title: l10n.paymentWalletTitle,
            subtitle: l10n.paymentWalletSubtitle,
            badge: l10n.paymentWalletBadge,
            trailing: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: appColors.tileSurfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                size: 17,
                color: colorScheme.primary,
              ),
            ),
            onTap: () => onSelect(PaymentMethod.wallet),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Option 3: Cash on Delivery
          _PaymentOptionTile(
            selected: selected == PaymentMethod.cod,
            title: l10n.paymentCodTitle,
            subtitle: l10n.paymentCodSubtitle,
            trailing: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: appColors.tileSurfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_atm_outlined,
                size: 17,
                color: colorScheme.primary,
              ),
            ),
            onTap: () => onSelect(PaymentMethod.cod),
          ),
        ],
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.badge,
    this.expandedChild,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final String? badge;
  final Widget trailing;
  final VoidCallback onTap;
  final Widget? expandedChild;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdBorder,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.sm + 6),
        decoration: BoxDecoration(
          color: selected ? appColors.tileSurface : colorScheme.surface,
          borderRadius: AppRadius.mdBorder,
          border: Border.all(
            color: selected ? colorScheme.primary : appColors.cardBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? colorScheme.primary
                        : appColors.tileSurfaceAlt,
                    border: Border.all(
                      color: selected
                          ? colorScheme.primary
                          : appColors.checkboxBorder,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: appColors.onBanner,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (badge != null) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: appColors.bannerBadgeBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                badge!,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: appColors.linkAccent,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                trailing,
              ],
            ),
            ?expandedChild,
          ],
        ),
      ),
    );
  }
}

class _RemasPayCardVisual extends StatelessWidget {
  const _RemasPayCardVisual({required this.cardHolder});

  final String cardHolder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdBorder,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.contactless_outlined,
                color: appColors.onBanner,
                size: 20,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.paymentCardGoldLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: appColors.bannerSubtitle,
                  ),
                ),
              ),
              Text(
                l10n.paymentCardBrand,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: appColors.onBanner,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: <Widget>[
                  Text(
                    '••••  ••••  ••••  ',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 1.4,
                      color: appColors.bannerSubtitle,
                    ),
                  ),
                  Text(
                    '4242',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: appColors.onBanner,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.paymentCardHolder,
                      style: TextStyle(
                        fontSize: 10,
                        color: appColors.bannerSubtitle,
                      ),
                    ),
                    Text(
                      cardHolder.isEmpty ? 'Mohamed Ahmed' : cardHolder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: appColors.onBanner,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    l10n.paymentCardExpires,
                    style: TextStyle(
                      fontSize: 10,
                      color: appColors.bannerSubtitle,
                    ),
                  ),
                  Text(
                    '08/27',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: appColors.onBanner,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderedItemsPreviewCard extends StatelessWidget {
  const _OrderedItemsPreviewCard({
    required this.items,
    required this.onViewDetails,
  });

  final List<CheckoutItem> items;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: appColors.tileSurface,
                  borderRadius: AppRadius.smBorder,
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.paymentOrderedItems(items.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: onViewDetails,
                child: Text(
                  l10n.paymentViewDetails,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: appColors.linkAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 66,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final item = items[index];
                return Container(
                  width: 204,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: appColors.tileSurface,
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          item.imageAsset ?? AppAssets.catFreshMilk,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              localizeCheckoutProduct(l10n, item.productKey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '${item.quantity} × ${item.unitPrice} ${l10n.commonCurrency}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: appColors.linkAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BillBreakdownCard extends StatelessWidget {
  const _BillBreakdownCard({
    required this.state,
    required this.couponController,
    required this.onApplyCoupon,
  });

  final PaymentState state;
  final TextEditingController couponController;
  final VoidCallback onApplyCoupon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: appColors.tileSurface,
                  borderRadius: AppRadius.smBorder,
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.paymentBillDetails,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Subtotal
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.paymentSubtotalLabel(state.totalUnits),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: appColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '${state.subtotal} ${l10n.commonCurrency}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Chilled Delivery
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      l10n.paymentChilledDelivery,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: appColors.textSecondary,
                      ),
                    ),
                    if (state.isFreeDelivery)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.bannerBadgeBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          l10n.paymentSpecialOffer,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: appColors.linkAccent,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (state.isFreeDelivery) ...<Widget>[
                Text(
                  '${PaymentState.standardDeliveryFee} ${l10n.commonCurrency}',
                  style: TextStyle(
                    fontSize: 12,
                    color: appColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.paymentFree,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: appColors.linkAccent,
                  ),
                ),
              ] else
                Text(
                  '${state.deliveryFee} ${l10n.commonCurrency}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // VAT
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.paymentVatLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: appColors.textSecondary,
                  ),
                ),
              ),
              Text(
                l10n.paymentVatIncluded,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          // Coupon section strictly after Tax / VAT
          Row(
            children: <Widget>[
              Icon(
                Icons.local_offer_outlined,
                size: 16,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.paymentCouponTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                l10n.paymentCouponActiveHint,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: appColors.linkAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: l10n.paymentCouponPlaceholder,
                    prefixIcon: const Icon(Icons.confirmation_number_outlined),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: state.isValidatingCoupon ? null : onApplyCoupon,
                  child: state.isValidatingCoupon
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: appColors.onBanner,
                          ),
                        )
                      : Text(l10n.paymentCouponApply),
                ),
              ),
            ],
          ),
          if (state.appliedCoupon != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm + 4),
              decoration: BoxDecoration(
                color: appColors.tileSurface,
                borderRadius: AppRadius.smBorder,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: appColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: appColors.onBanner,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.paymentCouponAppliedTitle(
                            state.appliedCoupon!.code,
                          ),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          l10n.paymentCouponAppliedSub,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '- ${state.discountAmount} ${l10n.commonCurrency}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: AppSpacing.lg),
          // Final Total Highlight Box
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: appColors.tileSurface,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.paymentAmountDue,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: appColors.textMuted,
                        ),
                      ),
                      Text(
                        l10n.paymentGrandTotal,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        l10n.paymentAllInclusive,
                        style: TextStyle(
                          fontSize: 11,
                          color: appColors.linkAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    if (state.discountAmount > 0)
                      Text(
                        '${state.subtotal + state.deliveryFee} ${l10n.commonCurrency}',
                        style: TextStyle(
                          fontSize: 12,
                          color: appColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      '${state.grandTotal} ${l10n.commonCurrency}',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustBadgesStrip extends StatelessWidget {
  const _TrustBadgesStrip();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: appColors.tileSurface,
        borderRadius: AppRadius.mdBorder,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _TrustChip(
              icon: Icons.shield_outlined,
              label: l10n.paymentTrustEncryption,
            ),
          ),
          Expanded(
            child: _TrustChip(
              icon: Icons.thumb_up_alt_outlined,
              label: l10n.paymentTrustQuality,
            ),
          ),
          Expanded(
            child: _TrustChip(
              icon: Icons.support_agent_outlined,
              label: l10n.paymentTrustSupport,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 15, color: appColors.linkAccent),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: appColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfirmPayButton extends StatelessWidget {
  const _ConfirmPayButton({
    required this.total,
    required this.isLoading,
    required this.enabled,
    required this.onPressed,
  });

  final int total;
  final bool isLoading;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mdBorder,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdBorder,
            gradient: LinearGradient(
              colors: <Color>[appColors.gradientStart, appColors.gradientEnd],
            ),
          ),
          child: InkWell(
            onTap: (!enabled || isLoading) ? null : onPressed,
            borderRadius: AppRadius.mdBorder,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: isLoading
                  ? Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: appColors.onBanner,
                        ),
                      ),
                    )
                  : Row(
                      children: <Widget>[
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: appColors.onBanner,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.paymentConfirmCta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: appColors.onBanner,
                            ),
                          ),
                        ),
                        Text(
                          '$total ${l10n.commonCurrency}',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: appColors.bannerSubtitle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: appColors.onBanner,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
