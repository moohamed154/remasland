import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/errors/failure_l10n.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/features/checkout/domain/entities/checkout_order.dart';
import 'package:remas_land/features/checkout/presentation/cubit/order_success_cubit.dart';
import 'package:remas_land/features/checkout/presentation/widgets/checkout_product_l10n.dart';

/// Order Confirmation & Live Tracking screen matching Figma frames 1:2 (Light) & 1:3415 (Dark).
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: <Widget>[
              // Header
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(color: appColors.cardBorder),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.orderSuccessAppBarTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${l10n.appName}®',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<OrderSuccessCubit, OrderSuccessState>(
                  builder: (context, state) {
                    return switch (state.status) {
                      OrderSuccessStatus.initial ||
                      OrderSuccessStatus.loading => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      OrderSuccessStatus.failure => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                state.failure?.toLocalizedMessage(l10n) ??
                                    l10n.errorUnknown,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FilledButton(
                                onPressed: () => context
                                    .read<OrderSuccessCubit>()
                                    .loadOrder(orderId),
                                child: Text(l10n.commonRetry),
                              ),
                            ],
                          ),
                        ),
                      ),
                      OrderSuccessStatus.success => _OrderSuccessBody(
                        order: state.order!,
                      ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderSuccessBody extends StatelessWidget {
  const _OrderSuccessBody({required this.order});

  final CheckoutOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // Celebratory Hero Section
        Column(
          children: <Widget>[
            Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: appColors.bannerBadgeBg,
                  ),
                ),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: appColors.tileSurface,
                  ),
                ),
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[
                        appColors.bannerStart,
                        appColors.bannerEnd,
                      ],
                    ),
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 34,
                    color: appColors.onBanner,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: appColors.bannerBadgeBg,
                borderRadius: AppRadius.pillBorder,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.verified_rounded,
                    size: 14,
                    color: appColors.linkAccent,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    l10n.orderSuccessReceivedBadge,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: appColors.linkAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.orderSuccessHeadline,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.orderSuccessSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: appColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        // Order Milestone Card (ID + Copy + ETA + Payment Status)
        Container(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.orderSuccessOrderNumberLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '#${order.id}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      unawaited(
                        Clipboard.setData(ClipboardData(text: order.id)),
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.orderSuccessCopied)),
                        );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: Text(l10n.orderSuccessCopy),
                  ),
                ],
              ),
              const Divider(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _StatusHighlightBox(
                      icon: Icons.local_shipping_outlined,
                      label: l10n.orderSuccessDeliveryTime,
                      value: l10n.orderSuccessTodayEta(order.estimatedDelivery),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _StatusHighlightBox(
                      icon: Icons.credit_card_outlined,
                      label: l10n.orderSuccessPaymentStatus,
                      badge: order.isPaid
                          ? l10n.orderSuccessPaid
                          : l10n.orderSuccessCashOnDelivery,
                      value: order.paymentLabel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // 4-Stage Dairy Freshness Delivery Stepper
        _DeliveryStagesCard(stage: order.stage),
        const SizedBox(height: AppSpacing.md),
        // Ordered Products + Breakdown
        _OrderItemsReceiptCard(order: order),
        const SizedBox(height: AppSpacing.md),
        // Delivery Address & Recipient Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.mdBorder,
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.orderSuccessDeliveryDetails,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                order.addressLine,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: 4,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.person_outline_rounded,
                        size: 15,
                        color: appColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.recipientName,
                        style: TextStyle(
                          fontSize: 12,
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.phone_outlined,
                        size: 15,
                        color: appColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.recipientPhone,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 12,
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.ac_unit_rounded,
                    size: 15,
                    color: appColors.badgeFresh,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.orderSuccessChilledNote,
                      style: TextStyle(
                        fontSize: 12,
                        color: appColors.linkAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Action Buttons Group
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: () {
              unawaited(context.read<OrderSuccessCubit>().loadOrder(order.id));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      '${l10n.orderSuccessStagePreparing} • #${order.id}',
                    ),
                  ),
                );
            },
            icon: const Icon(Icons.near_me_outlined, size: 18),
            label: Text(l10n.orderSuccessTrackCta),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 48,
          child: FilledButton.tonalIcon(
            onPressed: () => context.go(AppRoutes.home),
            icon: const Icon(Icons.storefront_outlined, size: 18),
            label: Text(l10n.orderSuccessReturnHome),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(l10n.orderSuccessInvoiceReady(order.id)),
                  ),
                );
            },
            icon: Icon(
              Icons.picture_as_pdf_outlined,
              size: 16,
              color: appColors.linkAccent,
            ),
            label: Text(
              l10n.orderSuccessDownloadInvoice,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: appColors.linkAccent,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: appColors.tileSurface,
            borderRadius: AppRadius.smBorder,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.headset_mic_outlined,
                size: 16,
                color: appColors.linkAccent,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: l10n.orderSuccessNeedHelp,
                    style: TextStyle(
                      fontSize: 12,
                      color: appColors.textSecondary,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: l10n.orderSuccessCustomerCare,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusHighlightBox extends StatelessWidget {
  const _StatusHighlightBox({
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: appColors.tileSurface,
        borderRadius: AppRadius.smBorder,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: appColors.tileSurfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: appColors.textSecondary,
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.bannerBadgeBg,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: appColors.linkAccent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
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

class _DeliveryStagesCard extends StatelessWidget {
  const _DeliveryStagesCard({required this.stage});

  final OrderStage stage;

  int get _activeIndex => switch (stage) {
    OrderStage.placed => 0,
    OrderStage.preparing => 1,
    OrderStage.onTheWay => 2,
    OrderStage.delivered => 3,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final steps = <(IconData, String)>[
      (Icons.check_rounded, l10n.orderSuccessStagePlaced),
      (Icons.inventory_2_outlined, l10n.orderSuccessStagePreparing),
      (Icons.local_shipping_outlined, l10n.orderSuccessStageOnWay),
      (Icons.location_on_outlined, l10n.orderSuccessStageDelivered),
    ];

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
              Icon(Icons.eco_outlined, size: 18, color: colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.orderSuccessTrackingTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                l10n.orderSuccessTrackingSub,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: appColors.linkAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < steps.length; i++)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Container(
                              height: 3,
                              color: i == 0
                                  ? Colors.transparent
                                  : (i <= _activeIndex
                                        ? colorScheme.primary
                                        : appColors.cardBorder),
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= _activeIndex
                                  ? colorScheme.primary
                                  : appColors.tileSurfaceAlt,
                            ),
                            child: Icon(
                              steps[i].$1,
                              size: 14,
                              color: i <= _activeIndex
                                  ? appColors.onBanner
                                  : appColors.textMuted,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 3,
                              color: i == steps.length - 1
                                  ? Colors.transparent
                                  : (i < _activeIndex
                                        ? colorScheme.primary
                                        : appColors.cardBorder),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i].$2,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: i <= _activeIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i <= _activeIndex
                              ? colorScheme.onSurface
                              : appColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderItemsReceiptCard extends StatelessWidget {
  const _OrderItemsReceiptCard({required this.order});

  final CheckoutOrder order;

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
              Expanded(
                child: Text(
                  l10n.orderSuccessItemsTitle(order.items.length),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                l10n.orderSuccessFreshBadge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: appColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < order.items.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: AppSpacing.md),
            Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: AppRadius.smBorder,
                  child: Image.asset(
                    order.items[i].imageAsset ?? AppAssets.catFreshMilk,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        localizeCheckoutProduct(
                          l10n,
                          order.items[i].productKey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.orderSuccessQty(order.items[i].quantity),
                        style: TextStyle(
                          fontSize: 12,
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${order.items[i].lineTotal} ${l10n.commonCurrency}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 4),
            decoration: BoxDecoration(
              color: appColors.tileSurface,
              borderRadius: AppRadius.smBorder,
            ),
            child: Column(
              children: <Widget>[
                _ReceiptRow(
                  label: l10n.orderSuccessItemsValue,
                  value: '${order.subtotal} ${l10n.commonCurrency}',
                ),
                const SizedBox(height: 6),
                _ReceiptRow(
                  label: l10n.orderSuccessDeliveryFeeLabel,
                  value: order.deliveryFee == 0
                      ? l10n.orderSuccessFreePromo
                      : '${order.deliveryFee} ${l10n.commonCurrency}',
                  accentValue: order.deliveryFee == 0,
                ),
                if (order.discountAmount > 0) ...<Widget>[
                  const SizedBox(height: 6),
                  _ReceiptRow(
                    label: l10n.orderSuccessDiscountLabel,
                    value: '- ${order.discountAmount} ${l10n.commonCurrency}',
                    accentValue: true,
                  ),
                ],
                const Divider(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        order.isPaid
                            ? l10n.orderSuccessTotalPaid
                            : l10n.orderSuccessTotalDue,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${order.total} ${l10n.commonCurrency}',
                      style: TextStyle(
                        fontSize: 19,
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

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.accentValue = false,
  });

  final String label;
  final String value;
  final bool accentValue;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, color: appColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: accentValue ? FontWeight.w700 : FontWeight.w500,
            color: accentValue ? appColors.linkAccent : appColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
