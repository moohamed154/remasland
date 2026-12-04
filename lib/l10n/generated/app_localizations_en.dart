// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Remas Land';

  @override
  String get splashTagline => 'Unforgettable';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCurrency => 'EGP';

  @override
  String get commonAdd => '+ Add';

  @override
  String get commonViewAll => 'View All';

  @override
  String get commonMore => 'More';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonFilter => 'Filter';

  @override
  String get navHome => 'Home';

  @override
  String get navCategories => 'Categories';

  @override
  String get navCart => 'Cart';

  @override
  String get navWishlist => 'Wishlist';

  @override
  String get navProfile => 'Profile';

  @override
  String get themeLight => 'Light Mode';

  @override
  String get themeDark => 'Dark Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get errorNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get errorTimeout => 'Request timed out. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden =>
      'You do not have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested resource was not found.';

  @override
  String get errorRateLimit =>
      'Too many requests. Please wait a moment and try again.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get errorValidation =>
      'Please check the entered information and try again.';

  @override
  String get errorUnknown => 'An unexpected error occurred. Please try again.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationInvalidEmail => 'Please enter a valid email address';

  @override
  String get validationInvalidPhone => 'Please enter a valid phone number';

  @override
  String get validationInvalidEmailOrPhone =>
      'Please enter a valid email or phone number';

  @override
  String validationPasswordTooShort(int minLength) {
    return 'Password must be at least $minLength characters';
  }

  @override
  String get validationPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authWelcomeBack => 'Welcome Back!';

  @override
  String get authSignInSubtitle => 'Sign in to your account';

  @override
  String get authEmailOrPhoneHint => 'Email or Phone Number';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authRememberMe => 'Remember Me';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authLogin => 'Login';

  @override
  String get authOrContinueWith => 'Or continue with';

  @override
  String get authDontHaveAccount => 'Don\'t have an account?';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authTogglePasswordVisibility => 'Toggle password visibility';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String get authContinueWithFacebook => 'Continue with Facebook';

  @override
  String get homeSearchHint => 'Search milk, cheese, butter...';

  @override
  String get homeNaturalBadge => '100% Natural';

  @override
  String get homeHeroTitle => 'Remas Land... Purely Natural';

  @override
  String get homeHeroSubtitle =>
      'Pure, healthy dairy crafted to the highest quality standards';

  @override
  String get homeShopNow => 'Shop Now';

  @override
  String get homeQaFreshDaily => 'Daily Fresh';

  @override
  String get homeQaWeeklyOffers => 'Weekly Offers';

  @override
  String get homeQaBestSellers => 'Best Sellers';

  @override
  String get homeQaValueBoxes => 'Value Boxes';

  @override
  String get homeCategoriesTitle => 'Product Categories';

  @override
  String get homeDeliveryBadge => 'Chilled Delivery';

  @override
  String get homeDeliveryTitle => 'Fast & Chilled Delivery';

  @override
  String get homeDeliverySubtitle =>
      'Fresh from our dairy straight to your door';

  @override
  String get homeFeaturedTitle => 'Remas Land Featured Products';

  @override
  String homeAddedToCart(String productName) {
    return '$productName added to cart';
  }

  @override
  String get badgeFresh => 'Fresh';

  @override
  String get badgeBaladi => '100% Farm';

  @override
  String badgeSaveAmount(int amount) {
    return 'Save $amount EGP';
  }

  @override
  String get categoriesSearchHint => 'Search category or product...';

  @override
  String get categoriesHeroCta => 'Discover Exclusive Offers';

  @override
  String get categoriesAllTitle => 'All Categories';

  @override
  String categoriesMainCount(int count) {
    return '$count Main Categories';
  }

  @override
  String categoriesProductCount(int count) {
    return '$count Products';
  }

  @override
  String categoriesBundleCount(int count) {
    return '$count Bundles';
  }

  @override
  String get categoriesBrowse => 'Browse';

  @override
  String get categoriesEmptySearch => 'No matching categories found';

  @override
  String get catFreshMilkTitle => 'Fresh Milk';

  @override
  String get catFreshMilkSub => 'Full cream, UHT, flavored';

  @override
  String get catCheeseTitle => 'Artisan Cheese';

  @override
  String get catCheeseSub => 'Baramili, Feta, Mozzarella';

  @override
  String get catYogurtTitle => 'Yogurt & Rayeb';

  @override
  String get catYogurtSub => 'Greek, natural, digestive rayeb';

  @override
  String get catCreamButterTitle => 'Cream & Butter';

  @override
  String get catCreamButterSub => 'Farm butter, pure baladi ghee';

  @override
  String get catJuicesTitle => 'Juices & Cocktails';

  @override
  String get catJuicesSub => 'Natural juices, fruit milk';

  @override
  String get catSavingsTitle => 'Value Boxes';

  @override
  String get catSavingsSub => 'Family savings bundles';

  @override
  String get prodFullCreamMilk => 'Full Cream Milk';

  @override
  String get prodFullCreamMilkSub => '1L natural carton';

  @override
  String get prodPremiumFeta => 'Premium Feta Cheese';

  @override
  String get prodPremiumFetaSub => '500g natural';

  @override
  String get prodFarmButter => 'Pure Farm Butter';

  @override
  String get prodFarmButterSub => '1kg net weight';

  @override
  String get prodBaladiCream => 'Baladi Milk Cream';

  @override
  String get prodBaladiCreamSub => '250g premium';

  @override
  String get cartClear => 'Clear';

  @override
  String cartItemsCount(int count) {
    return '$count Items';
  }

  @override
  String cartSingleItemCount(int count) {
    return '$count Item';
  }

  @override
  String get cartFreeShippingQualified => 'Free shipping unlocked!';

  @override
  String get cartFreeShippingAlmost => 'Free shipping eligible!';

  @override
  String cartAddMoreForFree(int amount) {
    return 'Add $amount EGP more';
  }

  @override
  String get cartFreeShippingHint =>
      'Almost there! Save 20 EGP and enjoy fast chilled delivery to your door';

  @override
  String get cartFreeShippingUnlockedHint =>
      'Awesome! You unlocked free chilled delivery to your door';

  @override
  String cartSelectedByCategory(int count) {
    return 'Selected Items by Category ($count)';
  }

  @override
  String get cartSectionMilk => 'Fresh Milk & Dairy';

  @override
  String get cartSectionCheese => 'Natural Cheeses';

  @override
  String get cartSectionButter => 'Baladi Butter & Cream';

  @override
  String cartUnitPrice(int price) {
    return '($price EGP / pack)';
  }

  @override
  String get cartTotal => 'Total';

  @override
  String get cartProceedToCheckout => 'Proceed to Checkout';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptySubtitle =>
      'Add fresh dairy products from Remas Land to start your order.';

  @override
  String get cartBrowseProducts => 'Browse Products';

  @override
  String get cartRemoveItem => 'Remove item';

  @override
  String get cartIncreaseQty => 'Increase quantity';

  @override
  String get cartDecreaseQty => 'Decrease quantity';

  @override
  String get cartMilkName => 'Remas Land Full Cream Milk';

  @override
  String get cartMilkSub => 'Family Pack • 1L';

  @override
  String get cartFetaName => 'Premium Natural Feta Cheese';

  @override
  String get cartFetaSub => 'Low Salt • 500g';

  @override
  String get cartButterName => 'Pure Natural Farm Butter';

  @override
  String get cartButterSub => 'Buffalo Cream • 1kg';

  @override
  String get wishlistMoveAllToCart => 'Move All to Cart';

  @override
  String get wishlistMovedAllToCart => 'All wishlist items moved to cart';

  @override
  String get wishlistPriceAlertTitle => 'Instant Price Alerts';

  @override
  String get wishlistPriceAlertSub =>
      'We\'ll notify you as soon as new deals drop on your favorites';

  @override
  String get wishlistFilterAll => 'All';

  @override
  String get wishlistFilterCheese => 'Cheeses';

  @override
  String get wishlistFilterMilkCream => 'Milk & Cream';

  @override
  String get wishlistFilterOffers => 'Offers';

  @override
  String get wishlistAddToCart => 'Add to Cart';

  @override
  String get wishlistRemove => 'Remove from wishlist';

  @override
  String get wishlistEmptyTitle => 'Your wishlist is empty';

  @override
  String get wishlistEmptySubtitle =>
      'Save your favorite dairy items here for quick reordering.';

  @override
  String get wishlistInStock => 'In Stock';

  @override
  String get wishlistLimitedStock => 'Limited Stock';

  @override
  String get wishlistReadyToShip => 'Ready to Ship';

  @override
  String get wishlistMostPopular => 'Best Seller';

  @override
  String get wishlistFreshToday => 'Fresh Today';

  @override
  String get wishlistBaramiliName => 'Baladi Pepper Baramili Cheese';

  @override
  String get wishlistBaramiliSub => 'Weight 500g';

  @override
  String get wishlistBaramiliNote => 'Chilled delivery in 60 mins';

  @override
  String get wishlistMilkName => '100% Natural Pasteurized Milk';

  @override
  String get wishlistMilkSub => '1L Full Cream';

  @override
  String get wishlistMilkNote => 'Preservative-free';

  @override
  String get wishlistGheeName => 'Pure Baladi Farm Ghee';

  @override
  String get wishlistGheeSub => '900g Glass Jar';

  @override
  String get wishlistGheeNote => 'Authentic baladi aroma & taste';

  @override
  String get wishlistYogurtName => 'Natural Yogurt — 6-Pack';

  @override
  String get wishlistYogurtSub => '6 x 105g Full Cream';

  @override
  String get wishlistYogurtNote => 'Rich in natural probiotics';

  @override
  String get wishlistCreamName => 'Premium Baladi Milk Cream';

  @override
  String get wishlistCreamSub => '250g Fresh Pack';

  @override
  String get wishlistCreamNote => '100% pure natural cream';

  @override
  String get comingSoonTitle => 'Coming Next';

  @override
  String get foundationReadyTitle => 'Remas Land Foundation Ready';

  @override
  String get foundationReadySubtitle =>
      'Clean Architecture, Light/Dark Theme, Arabic/English RTL, GoRouter, GetIt, and Dio are configured and ready for UI designs.';

  @override
  String get toggleTheme => 'Switch Theme';

  @override
  String get toggleLanguage => 'Switch Language';
}
