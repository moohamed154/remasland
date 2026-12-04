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
import 'package:remas_land/core/utils/app_debouncer.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';
import 'package:remas_land/core/widgets/app_error_view.dart';
import 'package:remas_land/core/widgets/app_skeletonizer.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:remas_land/features/categories/presentation/cubit/categories_state.dart';
import 'package:remas_land/features/categories/presentation/widgets/category_card.dart';

/// Remas Land Categories Screen matching Figma `1:562` (Light) & `1:2830` (Dark).
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _searchController = TextEditingController();
  final _debouncer = AppDebouncer(delay: const Duration(milliseconds: 400));

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debouncer.run(() {
      if (mounted) context.read<CategoriesCubit>().setSearchQuery(value);
    });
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

          return CustomScrollView(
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
                            child: TextField(
                              controller: _searchController,
                              onChanged: _onSearchChanged,
                              textInputAction: TextInputAction.search,
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: l10n.categoriesSearchHint,
                                filled: true,
                                fillColor: context.isDarkMode
                                    ? appColors.inputFill
                                    : colorScheme.surface,
                                prefixIcon: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: AppSpacing.md + 2,
                                    end: AppSpacing.sm,
                                  ),
                                  child: SvgPicture.asset(
                                    AppAssets.icSearch,
                                    width: 20,
                                    height: 20,
                                    colorFilter: ColorFilter.mode(
                                      appColors.textMuted,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                  vertical: AppSpacing.md,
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
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Semantics(
                            button: true,
                            label: l10n.commonFilter,
                            child: Material(
                              color: context.isDarkMode
                                  ? appColors.tileSurfaceAlt
                                  : colorScheme.primary,
                              borderRadius: AppRadius.mdBorder,
                              child: InkWell(
                                onTap: () {
                                  unawaited(
                                    context.push(
                                      AppRoutes.categoryProductsPath('all'),
                                    ),
                                  );
                                },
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
                        context.push(AppRoutes.categoryProductsPath('offers')),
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
                    prev.status != curr.status,
                builder: (context, state) {
                  final isLoading =
                      state.status == CategoriesStatus.initial ||
                      state.status == CategoriesStatus.loading;

                  if (state.status == CategoriesStatus.failure &&
                      state.categories.isEmpty) {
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

                  final query = state.searchQuery.toLowerCase();
                  final source = isLoading
                      ? DairyCategory.placeholders
                      : state.categories;
                  final items = query.isEmpty || isLoading
                      ? source
                      : source.where((c) {
                          final title = CategoryCard.localizedTitle(
                            c.key,
                            l10n,
                          ).toLowerCase();
                          final sub = CategoryCard.localizedSubtitle(
                            c.key,
                            l10n,
                          ).toLowerCase();
                          return title.contains(query) || sub.contains(query);
                        }).toList();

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
                      enabled: isLoading,
                      sliver: SliverGrid.builder(
                        itemCount: items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridColumns,
                          crossAxisSpacing: AppSpacing.sm + 2,
                          mainAxisSpacing: AppSpacing.sm + 2,
                          childAspectRatio: 0.67,
                        ),
                        itemBuilder: (context, index) {
                          final category = items[index];
                          final catHeroTag = isLoading
                              ? null
                              : AppHeroTags.categoryIcon(category.key.name);
                          return CategoryCard(
                            category: category,
                            heroTag: catHeroTag,
                            onTap: () {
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
          constraints: const BoxConstraints(minHeight: 142),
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
          child: Row(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: appColors.onBanner,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.homeHeroSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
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
                width: 120,
                height: 142,
                child: Image.asset(
                  AppAssets.catHeroDairy,
                  fit: BoxFit.cover,
                  cacheWidth: 320,
                  semanticLabel: l10n.homeHeroTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
