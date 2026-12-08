import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remas_land/app/router/routes.dart';
import 'package:remas_land/core/extensions/context_extensions.dart';
import 'package:remas_land/core/responsive/responsive_center.dart';
import 'package:remas_land/core/theme/tokens/app_radius.dart';
import 'package:remas_land/core/theme/tokens/app_spacing.dart';
import 'package:remas_land/core/widgets/app_back_button.dart';

/// Dedicated full-screen Payment Methods page.
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Scaffold(
      body: Column(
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
                  key: const Key('payment_methods_back_btn'),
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
                    Icons.credit_card_outlined,
                    size: 20,
                    color: appColors.onBanner,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.profilePaymentMethods,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: ResponsiveCenter(
                maxWidth: 640,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      l10n.profileSavedCardsTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PaymentMethodTile(
                      icon: Icons.credit_card_rounded,
                      title: l10n.paymentCardGoldLabel,
                      subtitle: '•••• •••• •••• 4242',
                      isPrimary: true,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PaymentMethodTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: l10n.paymentWalletTitle,
                      subtitle: l10n.paymentWalletSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PaymentMethodTile(
                      icon: Icons.payments_outlined,
                      title: l10n.paymentCodTitle,
                      subtitle: l10n.paymentCodSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: appColors.tileSurface,
                        borderRadius: AppRadius.lgBorder,
                        border: Border.all(color: appColors.cardBorder),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.verified_user_outlined,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: Text(
                              l10n.paymentSecureSubtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: appColors.textSecondary,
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
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isPrimary = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(
          color: isPrimary
              ? colorScheme.primary.withValues(alpha: 0.45)
              : appColors.cardBorder,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: appColors.tileSurface,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Icon(icon, size: 22, color: colorScheme.primary),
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
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isPrimary)
            Icon(
              Icons.check_circle_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
        ],
      ),
    );
  }
}
