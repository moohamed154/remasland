import 'package:remas_land/l10n/generated/app_localizations.dart';

/// Maps backend product keys to localized dairy product names inside Checkout.
String localizeCheckoutProduct(AppLocalizations l10n, String productKey) {
  return switch (productKey) {
    'naturalFeta' => l10n.cartFetaName,
    'baladiButter' => l10n.cartButterName,
    'baramiliCheese' => l10n.wishlistBaramiliName,
    'pasteurizedMilk' => l10n.wishlistMilkName,
    'baladiGhee' => l10n.wishlistGheeName,
    'naturalYogurt' => l10n.wishlistYogurtName,
    'baladiCream' => l10n.wishlistCreamName,
    _ => l10n.cartMilkName,
  };
}
