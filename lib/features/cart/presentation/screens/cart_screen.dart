import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_hero_tags.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/breakpoints.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';
import 'package:remas_land/core/widgets/app_button.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/cart/domain/entities/cart_item.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:remas_land/features/cart/presentation/cubit/cart_state.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:remas_land/features/cart/presentation/widgets/free_shipping_banner.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Remas Land Cart Screen matching Figma `1:1415` (Light) & `1:2225` (Dark).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String _sectionTitle(CartSectionKey section, AppLocalizations l10n) {
    return switch (section) {
      CartSectionKey.milk => l10n.cartSectionMilk,
      CartSectionKey.cheese => l10n.cartSectionCheese,
      CartSectionKey.butter => l10n.cartSectionButter,
    };
  }

  String _sectionIcon(CartSectionKey section) {
    return switch (section) {
      CartSectionKey.milk => AppAssets.icCatMilkDrop,
      CartSectionKey.cheese => AppAssets.icCatCheese,
      CartSectionKey.butter => AppAssets.icCatCream,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return BlocListener<CatalogSyncCubit, CatalogSyncState>(
      listenWhen: (prev, curr) => prev.cartVersion != curr.cartVersion,
      listener: (context, _) {
        unawaited(context.read<CartCubit>().loadCart());
      },
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, rawState) {
            if (rawState.status == CartStatus.failure &&
                rawState.items.isEmpty) {
              return AppErrorView(
                failure: rawState.failure,
                onRetry: () => unawaited(context.read<CartCubit>().loadCart()),
              );
            }
            if (rawState.items.isEmpty &&
                rawState.status == CartStatus.success) {
              return RefreshIndicator(
                onRefresh: () =>
                    context.read<CartCubit>().loadCart(forceRefresh: true),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _EmptyCartView(
                        onBrowse: () => context.go(AppRoutes.categories),
                      ),
                    ),
                  ),
                ),
              );
            }

            final isLoading =
                rawState.status == CartStatus.initial ||
                rawState.status == CartStatus.loading;
            final state = isLoading
                ? rawState.copyWith(items: CartItem.placeholders)
                : rawState;

            // Group items by dairy section preserving order
            final grouped = <CartSectionKey, List<CartItem>>{};
            for (final item in state.items) {
              grouped.putIfAbsent(item.section, () => <CartItem>[]).add(item);
            }

            return Column(
              children: <Widget>[
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () =>
                        context.read<CartCubit>().loadCart(forceRefresh: true),
                    child: AppSkeletonizer(
                      enabled: isLoading,
                      child: CustomScrollView(
                        physics: isLoading
                            ? const NeverScrollableScrollPhysics()
                            : const AlwaysScrollableScrollPhysics(),
                        slivers: <Widget>[
                          // Top Brand Header + Item Count Pill + Clear Action
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg + 4,
                              AppSpacing.sm,
                              AppSpacing.lg + 4,
                              AppSpacing.md,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  AppBrandHeader(
                                    showCountNumber: false,
                                    onNotificationTap: () => unawaited(
                                      context.push(AppRoutes.notifications),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: appColors.tileSurfaceAlt,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: SvgPicture.asset(
                                              AppAssets.icNavCart,
                                              width: 17,
                                              height: 17,
                                              colorFilter: ColorFilter.mode(
                                                colorScheme.onSurface,
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.md,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: context.isDarkMode
                                                  ? appColors.navFabStart
                                                  : appColors.tileSurface,
                                              borderRadius:
                                                  AppRadius.pillBorder,
                                            ),
                                            child: Text(
                                              l10n.cartItemsCount(
                                                state.items.length,
                                              ),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: context.isDarkMode
                                                    ? appColors.onBanner
                                                    : colorScheme.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => context
                                            .read<CartCubit>()
                                            .clearCart(),
                                        icon: Icon(
                                          Icons.delete_sweep_outlined,
                                          size: 18,
                                          color: appColors.linkAccent,
                                        ),
                                        label: Text(
                                          l10n.cartClear,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: appColors.linkAccent,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(48, 40),
                                          side: BorderSide(
                                            color: appColors.cardBorder,
                                          ),
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: AppRadius.smBorder,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  FreeShippingBanner(
                                    remainingAmount:
                                        state.remainingForFreeShipping,
                                    progress: state.freeShippingProgress,
                                    isUnlocked: state.hasFreeShipping,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    l10n.cartSelectedByCategory(
                                      state.items.length,
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Grouped Sections + Cards
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg + 4,
                              0,
                              AppSpacing.lg + 4,
                              AppSpacing.xl,
                            ),
                            sliver: SliverList.builder(
                              itemCount: grouped.length,
                              itemBuilder: (context, index) {
                                final entry = grouped.entries.elementAt(index);
                                final section = entry.key;
                                final sectionItems = entry.value;

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.lg,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Flexible(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                SvgPicture.asset(
                                                  _sectionIcon(section),
                                                  width: 18,
                                                  height: 18,
                                                  colorFilter: ColorFilter.mode(
                                                    appColors.linkAccent,
                                                    BlendMode.srcIn,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Flexible(
                                                  child: Text(
                                                    _sectionTitle(
                                                      section,
                                                      l10n,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          colorScheme.onSurface,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: appColors.tileSurfaceAlt,
                                              borderRadius:
                                                  AppRadius.pillBorder,
                                            ),
                                            child: Text(
                                              l10n.cartSingleItemCount(
                                                sectionItems.length,
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: appColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      for (final item
                                          in sectionItems) ...<Widget>[
                                        CartItemCard(
                                          item: item,
                                          heroTag: isLoading
                                              ? null
                                              : AppHeroTags.cartProduct(
                                                  item.id,
                                                ),
                                          onTap: isLoading
                                              ? null
                                              : () {
                                                  final tag =
                                                      AppHeroTags.cartProduct(
                                                        item.id,
                                                      );
                                                  unawaited(
                                                    context.push(
                                                      AppRoutes.productDetailsPath(
                                                        item.id,
                                                      ),
                                                      extra: ProductHeroArgs(
                                                        heroTag: tag,
                                                        previewImageAsset:
                                                            item.imageAsset,
                                                      ),
                                                    ),
                                                  );
                                                },
                                          onIncrement: () => context
                                              .read<CartCubit>()
                                              .incrementQuantity(item.id),
                                          onDecrement: () => context
                                              .read<CartCubit>()
                                              .decrementQuantity(item.id),
                                          onRemove: () => context
                                              .read<CartCubit>()
                                              .removeItem(item.id),
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Compact Sticky Checkout Bar
                if (state.items.isNotEmpty)
                  AppSkeletonizer(
                    enabled: isLoading,
                    child: Container(
                      key: const Key('cart_sticky_checkout_bar'),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg + 4,
                        AppSpacing.md + 2,
                        AppSpacing.lg + 4,
                        AppBreakpoints.isMobile(
                              MediaQuery.sizeOf(context).width,
                            )
                            ? AppSpacing.bottomNavBubbleClearance
                            : AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        border: Border(
                          top: BorderSide(color: appColors.cardBorder),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                l10n.cartTotal,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: appColors.textMuted,
                                ),
                              ),
                              Text(
                                '${state.subtotal} ${l10n.commonCurrency}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: AppButton(
                              label: l10n.cartProceedToCheckout,
                              trailingIcon: Icons.arrow_forward,
                              onPressed: () {
                                unawaited(context.push(AppRoutes.payment));
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return ResponsiveCenter(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: appColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.cartEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.cartEmptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: appColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: l10n.cartBrowseProducts, onPressed: onBrowse),
        ],
      ),
    );
  }
}
