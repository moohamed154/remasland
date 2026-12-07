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
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_state.dart';
import 'package:remas_land/features/categories/presentation/widgets/category_card.dart';
import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Remas Land Categories Screen matching Figma `1:562` (Light) & `1:2830` (Dark).
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    context.read<CategoriesCubit>().setSearchQuery(value);
  }

  void _onSearchSubmitted(String value) {
    context.read<CategoriesCubit>().submitSearch(value);
  }

  void _onSearchCleared() {
    _searchController.clear();
    context.read<CategoriesCubit>().clearSearch();
  }

  String _filterTypeLabel(CategoriesFilterType type, AppLocalizations l10n) {
    return switch (type) {
      CategoriesFilterType.all => l10n.categoriesFilterAll,
      CategoriesFilterType.dairy => l10n.categoriesFilterDairy,
      CategoriesFilterType.offers => l10n.categoriesFilterOffers,
      CategoriesFilterType.drinks => l10n.categoriesFilterDrinks,
    };
  }

  String _sortByLabel(CategoriesSortBy sortBy, AppLocalizations l10n) {
    return switch (sortBy) {
      CategoriesSortBy.featured => l10n.categoriesSortFeatured,
      CategoriesSortBy.mostProducts => l10n.categoriesSortMostProducts,
      CategoriesSortBy.fewestProducts => l10n.categoriesSortFewestProducts,
      CategoriesSortBy.alphabetical => l10n.categoriesSortAlphabetical,
    };
  }

  Future<void> _showFilterSheet(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<CategoriesCubit>();
    var selectedType = cubit.state.filterType;
    var selectedSort = cubit.state.sortBy;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final colorScheme = sheetCtx.colorScheme;
            final appColors = sheetCtx.appColors;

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
                      l10n.categoriesFilterSheetTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.categoriesFilterTypeLabel,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final type in CategoriesFilterType.values)
                          ChoiceChip(
                            label: Text(_filterTypeLabel(type, l10n)),
                            selected: selectedType == type,
                            onSelected: (_) =>
                                setSheetState(() => selectedType = type),
                            selectedColor: colorScheme.primary,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selectedType == type
                                  ? appColors.onBanner
                                  : colorScheme.onSurface,
                            ),
                            side: BorderSide(
                              color: selectedType == type
                                  ? colorScheme.primary
                                  : appColors.cardBorder,
                            ),
                            backgroundColor: appColors.tileSurface,
                            showCheckmark: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.categoriesSortLabel,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final sort in CategoriesSortBy.values)
                          ChoiceChip(
                            label: Text(_sortByLabel(sort, l10n)),
                            selected: selectedSort == sort,
                            onSelected: (_) =>
                                setSheetState(() => selectedSort = sort),
                            selectedColor: colorScheme.primary,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selectedSort == sort
                                  ? appColors.onBanner
                                  : colorScheme.onSurface,
                            ),
                            side: BorderSide(
                              color: selectedSort == sort
                                  ? colorScheme.primary
                                  : appColors.cardBorder,
                            ),
                            backgroundColor: appColors.tileSurface,
                            showCheckmark: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              cubit.resetFilters();
                              Navigator.of(sheetCtx).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              side: BorderSide(color: appColors.cardBorder),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.mdBorder,
                              ),
                            ),
                            child: Text(l10n.categoriesFilterReset),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: () {
                              cubit.applyFilter(
                                filterType: selectedType,
                                sortBy: selectedSort,
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.mdBorder,
                              ),
                            ),
                            child: Text(l10n.categoriesFilterApply),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return SafeArea(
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
            onRefresh: () => context.read<CategoriesCubit>().loadCategories(
              forceRefresh: true,
            ),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                // Top Brand Header + Search & Filter Controls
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
                          onNotificationTap: () {
                            // TODO: Navigate to Notifications screen
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _searchController,
                                builder: (context, value, _) {
                                  final hasText = value.text.isNotEmpty;
                                  return TextField(
                                    controller: _searchController,
                                    onChanged: _onSearchChanged,
                                    onSubmitted: _onSearchSubmitted,
                                    textInputAction: TextInputAction.search,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: colorScheme.onSurface,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: l10n.categoriesSearchHint,
                                      hintStyle: TextStyle(
                                        fontSize: 13,
                                        color: appColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      filled: true,
                                      fillColor: context.isDarkMode
                                          ? appColors.inputFill
                                          : colorScheme.surface,
                                      prefixIconConstraints:
                                          const BoxConstraints(
                                            minWidth: 40,
                                            minHeight: 40,
                                          ),
                                      prefixIcon: Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              start: AppSpacing.md,
                                              end: AppSpacing.xs,
                                            ),
                                        child: SvgPicture.asset(
                                          AppAssets.icSearch,
                                          width: 19,
                                          height: 19,
                                          colorFilter: ColorFilter.mode(
                                            appColors.textMuted,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                      ),
                                      suffixIcon: hasText
                                          ? IconButton(
                                              onPressed: _onSearchCleared,
                                              icon: Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                                color: appColors.textMuted,
                                              ),
                                            )
                                          : null,
                                      contentPadding:
                                          const EdgeInsetsDirectional.only(
                                            start: AppSpacing.xs,
                                            end: AppSpacing.md,
                                            top: AppSpacing.md,
                                            bottom: AppSpacing.md,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: AppRadius.mdBorder,
                                        borderSide: BorderSide(
                                          color: appColors.cardBorder,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: AppRadius.mdBorder,
                                        borderSide: BorderSide(
                                          color: appColors.cardBorder,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            BlocSelector<
                              CategoriesCubit,
                              CategoriesState,
                              bool
                            >(
                              selector: (s) => s.hasActiveFilter,
                              builder: (context, hasActiveFilter) {
                                return Semantics(
                                  button: true,
                                  label: l10n.commonFilter,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: <Widget>[
                                      Material(
                                        color: hasActiveFilter
                                            ? colorScheme.primary
                                            : (context.isDarkMode
                                                  ? appColors.tileSurfaceAlt
                                                  : colorScheme.primary),
                                        borderRadius: AppRadius.mdBorder,
                                        child: InkWell(
                                          key: const Key(
                                            'categories_filter_button',
                                          ),
                                          onTap: () => unawaited(
                                            _showFilterSheet(context),
                                          ),
                                          borderRadius: AppRadius.mdBorder,
                                          child: SizedBox(
                                            width: 48,
                                            height: 48,
                                            child: Center(
                                              child: SvgPicture.asset(
                                                AppAssets.icFilter,
                                                width: 20,
                                                height: 20,
                                                colorFilter: ColorFilter.mode(
                                                  appColors.onBanner,
                                                  BlendMode.srcIn,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (hasActiveFilter)
                                        PositionedDirectional(
                                          top: -3,
                                          end: -3,
                                          child: Container(
                                            width: 11,
                                            height: 11,
                                            decoration: BoxDecoration(
                                              color: appColors.badgeDiscount,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: colorScheme.surface,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Featured Seasonal Hero Card
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg + 4,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _SeasonalHeroCard(
                      onTap: () {
                        unawaited(
                          context.push(
                            AppRoutes.categoryProductsPath('offers'),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Section Title ("All Categories" + "6 Main Categories")
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg + 4,
                    AppSpacing.lg + 4,
                    AppSpacing.lg + 4,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: BlocSelector<CategoriesCubit, CategoriesState, int>(
                      selector: (state) => state.categories.length,
                      builder: (context, totalCount) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 6,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: appColors.linkAccent,
                                      borderRadius: AppRadius.pillBorder,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: Text(
                                      l10n.categoriesAllTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                l10n.categoriesMainCount(totalCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: appColors.linkAccent,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // Adaptive Categories SliverGrid (120 FPS)
                BlocBuilder<CategoriesCubit, CategoriesState>(
                  buildWhen: (prev, curr) =>
                      prev.categories != curr.categories ||
                      prev.searchQuery != curr.searchQuery ||
                      prev.isSearching != curr.isSearching ||
                      prev.filterType != curr.filterType ||
                      prev.sortBy != curr.sortBy ||
                      prev.status != curr.status,
                  builder: (context, state) {
                    final isLoading =
                        state.status == CategoriesStatus.initial ||
                        state.status == CategoriesStatus.loading;
                    final isBusy = isLoading || state.isSearching;

                    if (state.status == CategoriesStatus.failure &&
                        state.categories.isEmpty &&
                        !state.isSearching) {
                      return SliverToBoxAdapter(
                        child: AppErrorView(
                          failure: state.failure,
                          compact: true,
                          onRetry: () => unawaited(
                            context.read<CategoriesCubit>().loadCategories(),
                          ),
                        ),
                      );
                    }

                    final items = isBusy
                        ? DairyCategory.placeholders
                        : state.categories;

                    if (items.isEmpty) {
                      return SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        sliver: SliverToBoxAdapter(
                          child: Center(
                            child: Text(
                              l10n.categoriesEmptySearch,
                              style: TextStyle(color: appColors.textSecondary),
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
                                crossAxisSpacing: AppSpacing.sm + 2,
                                mainAxisSpacing: AppSpacing.sm + 2,
                                childAspectRatio: 0.67,
                              ),
                          itemBuilder: (context, index) {
                            final category = items[index];
                            final catHeroTag = isBusy
                                ? null
                                : AppHeroTags.categoryIcon(category.key.name);
                            return CategoryCard(
                              category: category,
                              heroTag: catHeroTag,
                              onTap: isBusy
                                  ? () {}
                                  : () {
                                      unawaited(
                                        context.push(
                                          AppRoutes.categoryProductsPath(
                                            category.key.name,
                                          ),
                                          extra: catHeroTag == null
                                              ? null
                                              : CategoryHeroArgs(
                                                  heroTag: catHeroTag,
                                                  iconAsset: category.iconAsset,
                                                ),
                                        ),
                                      );
                                    },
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
    );
  }
}

class _SeasonalHeroCard extends StatelessWidget {
  const _SeasonalHeroCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 148),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[appColors.bannerStart, appColors.bannerEnd],
            ),
            border: context.isDarkMode
                ? Border.all(color: appColors.cardBorder)
                : null,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: appColors.bannerBadgeBg,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SvgPicture.asset(
                                AppAssets.icLeaf,
                                width: 13,
                                height: 13,
                                colorFilter: ColorFilter.mode(
                                  appColors.bannerBadgeText,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.homeNaturalBadge,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: appColors.bannerBadgeText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs + 2),
                        Text(
                          l10n.homeHeroTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.5,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: appColors.onBanner,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.homeHeroSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.35,
                            color: appColors.bannerSubtitle,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                l10n.categoriesHeroCta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: appColors.bannerBadgeText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            SvgPicture.asset(
                              AppAssets.icArrowForward,
                              width: 14,
                              height: 14,
                              matchTextDirection: true,
                              colorFilter: ColorFilter.mode(
                                appColors.bannerBadgeText,
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Image.asset(
                        AppAssets.catHeroDairy,
                        fit: BoxFit.cover,
                        cacheWidth: 320,
                        semanticLabel: l10n.homeHeroTitle,
                      ),
                      PositionedDirectional(
                        top: 0,
                        bottom: 0,
                        start: 0,
                        width: 24,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: <Color>[
                                appColors.bannerEnd,
                                appColors.bannerEnd.withValues(alpha: 0),
                              ],
                            ),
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
      ),
    );
  }
}
