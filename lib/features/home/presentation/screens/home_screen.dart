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
import 'package:remas_land/core/session/catalog_sync_cubit.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_feedback.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/home/domain/entities/home_product.dart';
import 'package:remas_land/features/home/presentation/cubit/home_cubit.dart';
import 'package:remas_land/features/home/presentation/cubit/home_state.dart';
import 'package:remas_land/features/home/presentation/widgets/home_hero_carousel.dart';
import 'package:remas_land/features/home/presentation/widgets/home_product_card.dart';

/// Remas Land Dairy Home Screen matching Figma `1:799` (Light) & `1:2514` (Dark).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final GlobalKey _resultsSectionKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToResults() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetCtx = _resultsSectionKey.currentContext;
      if (targetCtx != null) {
        Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          alignment: 0.04,
        );
      } else if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients || _scrollController.offset <= 0) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _onSearchChanged(String value) {
    context.read<HomeCubit>().setSearchQuery(value);
  }

  void _onSearchSubmitted(String value) {
    FocusScope.of(context).unfocus();
    context.read<HomeCubit>().submitSearch(value);
    if (value.trim().isNotEmpty) {
      _scrollToResults();
    }
  }

  void _onSearchCleared() {
    _searchController.clear();
    context.read<HomeCubit>().clearSearch();
    _scrollToTop();
  }

  Future<void> _onAddToCart(HomeProduct product) async {
    final l10n = context.l10n;
    final title = HomeProductCard.localizedTitle(product.key, l10n);
    final ok = await context.read<HomeCubit>().addToCart(product);
    if (!ok || !mounted) return;
    AppFeedback.showSuccess(context, l10n.homeAddedToCart(title));
  }

  Future<void> _onToggleWishlist(HomeProduct product) async {
    final l10n = context.l10n;
    final title = HomeProductCard.localizedTitle(product.key, l10n);
    final isNowWished = await context.read<HomeCubit>().toggleWishlist(product);
    if (isNowWished == null || !mounted) return;
    AppFeedback.showInfo(
      context,
      isNowWished
          ? l10n.wishlistAddedFeedback(title)
          : l10n.wishlistRemovedFeedback(title),
    );
  }

  void _openCategory(String categoryKey) {
    unawaited(context.push(AppRoutes.categoryProductsPath(categoryKey)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return MultiBlocListener(
      listeners: <BlocListener<dynamic, dynamic>>[
        BlocListener<CatalogSyncCubit, CatalogSyncState>(
          listenWhen: (prev, curr) =>
              prev.wishlistVersion != curr.wishlistVersion,
          listener: (context, _) {
            unawaited(context.read<HomeCubit>().loadHome());
          },
        ),
        BlocListener<HomeCubit, HomeState>(
          listenWhen: (prev, curr) =>
              prev.isSearching &&
              !curr.isSearching &&
              curr.searchQuery.isNotEmpty,
          listener: (context, _) => _scrollToResults(),
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final gridColumns = AppBreakpoints.isDesktop(width)
                ? 4
                : AppBreakpoints.isTablet(width)
                ? 3
                : 2;

            return RefreshIndicator(
              onRefresh: () =>
                  context.read<HomeCubit>().loadHome(forceRefresh: true),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  // Top Brand Header + Search Pill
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
                            onNotificationTap: () => unawaited(
                              context.push(AppRoutes.notifications),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _HomeSearchPill(
                            controller: _searchController,
                            hintText: l10n.homeSearchHint,
                            onChanged: _onSearchChanged,
                            onSubmitted: _onSearchSubmitted,
                            onClear: _onSearchCleared,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Above-the-fold Home content (skeletonizes cleanly on initial load & pull-to-refresh)
                  BlocSelector<HomeCubit, HomeState, bool>(
                    selector: (state) =>
                        state.status == HomeStatus.initial ||
                        state.status == HomeStatus.loading,
                    builder: (context, isHomeLoading) {
                      return SliverAppSkeletonizer(
                        enabled: isHomeLoading,
                        sliver: SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg + 4,
                            0,
                            AppSpacing.lg + 4,
                            AppSpacing.md,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                // Hero Promotional Carousel
                                BlocSelector<HomeCubit, HomeState, int>(
                                  selector: (state) => state.activeBannerIndex,
                                  builder: (context, activeIndex) {
                                    return HomeHeroCarousel(
                                      activeIndex: activeIndex,
                                      onPageChanged: (index) => context
                                          .read<HomeCubit>()
                                          .setBannerIndex(index),
                                      onShopNow: () =>
                                          context.go(AppRoutes.categories),
                                      onSlideAction: _openCategory,
                                    );
                                  },
                                ),
                                const SizedBox(height: AppSpacing.lg),

                                // 4 Quick Action Feature Tiles
                                _QuickActionRow(
                                  onCategorySelected: _openCategory,
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // Product Categories Preview Row
                                _SectionHeader(
                                  title: l10n.homeCategoriesTitle,
                                  actionLabel: l10n.commonViewAll,
                                  onActionTap: () =>
                                      context.go(AppRoutes.categories),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                _HomeCategoryStrip(
                                  onCategorySelected: _openCategory,
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // Featured Products Section Header
                                KeyedSubtree(
                                  key: _resultsSectionKey,
                                  child: _SectionHeader(
                                    title: l10n.homeFeaturedTitle,
                                    actionLabel: l10n.commonMore,
                                    showAccentBar: true,
                                    accentColor: colorScheme.primary,
                                    onActionTap: () =>
                                        context.go(AppRoutes.categories),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Featured Products Lazy SliverGrid (120 FPS)
                  BlocBuilder<HomeCubit, HomeState>(
                    buildWhen: (prev, curr) =>
                        prev.products != curr.products ||
                        prev.searchQuery != curr.searchQuery ||
                        prev.isSearching != curr.isSearching ||
                        prev.status != curr.status,
                    builder: (context, state) {
                      final isLoading =
                          state.status == HomeStatus.initial ||
                          state.status == HomeStatus.loading;
                      final isBusy = isLoading || state.isSearching;

                      if (state.status == HomeStatus.failure &&
                          state.products.isEmpty &&
                          !state.isSearching) {
                        return SliverToBoxAdapter(
                          child: AppErrorView(
                            failure: state.failure,
                            compact: true,
                            onRetry: () =>
                                unawaited(context.read<HomeCubit>().loadHome()),
                          ),
                        );
                      }

                      final items = isBusy
                          ? HomeProduct.placeholders
                          : state.products;

                      if (items.isEmpty) {
                        return SliverPadding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          sliver: SliverToBoxAdapter(
                            child: Center(
                              child: Text(
                                l10n.categoriesEmptySearch,
                                style: TextStyle(
                                  color: appColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg + 4,
                          0,
                          AppSpacing.lg + 4,
                          AppSpacing.xxl + AppSpacing.xl,
                        ),
                        sliver: SliverAppSkeletonizer(
                          enabled: isBusy,
                          sliver: SliverGrid.builder(
                            itemCount: items.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridColumns,
                                  crossAxisSpacing: AppSpacing.md - 2,
                                  mainAxisSpacing: AppSpacing.md - 2,
                                  childAspectRatio: 0.78,
                                ),
                            itemBuilder: (context, index) {
                              final product = items[index];
                              final heroTag = isBusy
                                  ? null
                                  : AppHeroTags.homeProduct(product.id);
                              return HomeProductCard(
                                product: product,
                                heroTag: heroTag,
                                onTap: isBusy
                                    ? null
                                    : () {
                                        unawaited(
                                          context.push(
                                            AppRoutes.productDetailsPath(
                                              product.id,
                                            ),
                                            extra: ProductHeroArgs(
                                              heroTag: heroTag!,
                                              previewImageAsset:
                                                  product.imageAsset,
                                            ),
                                          ),
                                        );
                                      },
                                onAddToCart: () =>
                                    unawaited(_onAddToCart(product)),
                                onToggleWishlist: () =>
                                    unawaited(_onToggleWishlist(product)),
                              );
                            },
                          ),
                        ),
                      );
                    },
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

class _HomeSearchPill extends StatelessWidget {
  const _HomeSearchPill({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: 14, color: colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: context.isDarkMode
            ? appColors.inputFill
            : colorScheme.surface,
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.sm,
          ),
          child: SvgPicture.asset(
            AppAssets.icSearch,
            width: 20,
            height: 20,
            colorFilter: ColorFilter.mode(appColors.textMuted, BlendMode.srcIn),
          ),
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: appColors.textMuted,
              ),
            );
          },
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.pillBorder,
          borderSide: BorderSide(color: appColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillBorder,
          borderSide: BorderSide(color: appColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({required this.onCategorySelected});

  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    final actions = <(String, String, String)>[
      (l10n.homeQaValueBoxes, AppAssets.icQaBox, 'valueBoxes'),
      (l10n.homeQaBestSellers, AppAssets.icQaTopRated, 'all'),
      (l10n.homeQaWeeklyOffers, AppAssets.icQaOffers, 'offers'),
      (l10n.homeQaFreshDaily, AppAssets.icQaFreshDaily, 'freshMilk'),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final (label, icon, categoryKey) in actions)
          Expanded(
            child: InkWell(
              onTap: () {
                unawaited(
                  context.push(
                    AppRoutes.categoryProductsPath(categoryKey),
                    extra: CategoryHeroArgs(
                      heroTag: AppHeroTags.homeQuickActionIcon(categoryKey),
                      iconAsset: icon,
                    ),
                  ),
                );
              },
              borderRadius: AppRadius.lgBorder,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Hero(
                      tag: AppHeroTags.homeQuickActionIcon(categoryKey),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: appColors.tileSurface,
                          borderRadius: AppRadius.lgBorder,
                          border: context.isDarkMode
                              ? Border.all(color: appColors.cardBorder)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          icon,
                          width: 26,
                          height: 26,
                          colorFilter: ColorFilter.mode(
                            colorScheme.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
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

class _HomeCategoryStrip extends StatelessWidget {
  const _HomeCategoryStrip({required this.onCategorySelected});

  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    final tiles = <(String, String, String)>[
      (l10n.catFreshMilkTitle, AppAssets.icTileMilk, 'freshMilk'),
      (l10n.catCheeseTitle, AppAssets.icTileCheese, 'artisanCheese'),
      (l10n.catCreamButterTitle, AppAssets.icTileButter, 'creamButter'),
      (l10n.catYogurtTitle, AppAssets.icTileYogurt, 'yogurtRayeb'),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var i = 0; i < tiles.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: InkWell(
              onTap: () {
                unawaited(
                  context.push(
                    AppRoutes.categoryProductsPath(tiles[i].$3),
                    extra: CategoryHeroArgs(
                      heroTag: AppHeroTags.homeCategoryIcon(tiles[i].$3),
                      iconAsset: tiles[i].$2,
                    ),
                  ),
                );
              },
              borderRadius: AppRadius.lgBorder,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AspectRatio(
                    aspectRatio: 1,
                    child: Hero(
                      tag: AppHeroTags.homeCategoryIcon(tiles[i].$3),
                      child: Container(
                        decoration: BoxDecoration(
                          color: appColors.tileSurface,
                          borderRadius: AppRadius.lgBorder,
                          border: context.isDarkMode
                              ? Border.all(color: appColors.cardBorder)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          tiles[i].$2,
                          width: 34,
                          height: 34,
                          colorFilter: ColorFilter.mode(
                            context.isDarkMode
                                ? appColors.linkAccent
                                : colorScheme.onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tiles[i].$1,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
    this.showAccentBar = false,
    this.accentColor,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;
  final bool showAccentBar;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showAccentBar) ...<Widget>[
                Container(
                  width: 6,
                  height: 18,
                  decoration: BoxDecoration(
                    color: accentColor ?? colorScheme.primary,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onActionTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 40),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                actionLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: appColors.linkAccent,
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: appColors.linkAccent),
            ],
          ),
        ),
      ],
    );
  }
}
