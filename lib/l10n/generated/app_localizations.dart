import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Remas Land'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Unforgettable'**
  String get splashTagline;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCurrency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get commonCurrency;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get commonAdd;

  /// No description provided for @commonViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get commonViewAll;

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

  /// No description provided for @commonNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get commonNotifications;

  /// No description provided for @commonFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navChatbot.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get navChatbot;

  /// No description provided for @navWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get navWishlist;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get errorNotFound;

  /// No description provided for @errorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a moment and try again.'**
  String get errorRateLimit;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the entered information and try again.'**
  String get errorValidation;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorTitleNetwork.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get errorTitleNetwork;

  /// No description provided for @errorTitleTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection Timed Out'**
  String get errorTitleTimeout;

  /// No description provided for @errorTitleUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session Expired'**
  String get errorTitleUnauthorized;

  /// No description provided for @errorTitleServer.
  ///
  /// In en, this message translates to:
  /// **'Server Unavailable'**
  String get errorTitleServer;

  /// No description provided for @errorTitleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get errorTitleNotFound;

  /// No description provided for @errorTitleRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too Many Requests'**
  String get errorTitleRateLimit;

  /// No description provided for @errorTitleGeneral.
  ///
  /// In en, this message translates to:
  /// **'Something Went Wrong'**
  String get errorTitleGeneral;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationInvalidEmail;

  /// No description provided for @validationInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get validationInvalidPhone;

  /// No description provided for @validationInvalidEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email or phone number'**
  String get validationInvalidEmailOrPhone;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters'**
  String validationPasswordTooShort(int minLength);

  /// No description provided for @validationPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsDoNotMatch;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get authSignInSubtitle;

  /// No description provided for @authEmailOrPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Email or Phone Number'**
  String get authEmailOrPhoneHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordHint;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get authRememberMe;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get authOrContinueWith;

  /// No description provided for @authDontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authDontHaveAccount;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// No description provided for @authTogglePasswordVisibility.
  ///
  /// In en, this message translates to:
  /// **'Toggle password visibility'**
  String get authTogglePasswordVisibility;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueWithApple;

  /// No description provided for @authContinueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get authContinueWithFacebook;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Remas Land products...'**
  String get homeSearchHint;

  /// No description provided for @homeNaturalBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Natural'**
  String get homeNaturalBadge;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Remas Land... Purely Natural'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pure, healthy dairy crafted to the highest quality standards'**
  String get homeHeroSubtitle;

  /// No description provided for @homeShopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop Now'**
  String get homeShopNow;

  /// No description provided for @homeQaFreshDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Fresh'**
  String get homeQaFreshDaily;

  /// No description provided for @homeQaWeeklyOffers.
  ///
  /// In en, this message translates to:
  /// **'Weekly Offers'**
  String get homeQaWeeklyOffers;

  /// No description provided for @homeQaBestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best Sellers'**
  String get homeQaBestSellers;

  /// No description provided for @homeQaValueBoxes.
  ///
  /// In en, this message translates to:
  /// **'Value Boxes'**
  String get homeQaValueBoxes;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Categories'**
  String get homeCategoriesTitle;

  /// No description provided for @homeDeliveryBadge.
  ///
  /// In en, this message translates to:
  /// **'Chilled Delivery'**
  String get homeDeliveryBadge;

  /// No description provided for @homeDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast & Chilled Delivery'**
  String get homeDeliveryTitle;

  /// No description provided for @homeDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh from our dairy straight to your door'**
  String get homeDeliverySubtitle;

  /// No description provided for @homeFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Remas Land Featured Products'**
  String get homeFeaturedTitle;

  /// No description provided for @homeAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String homeAddedToCart(String productName);

  /// No description provided for @badgeFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get badgeFresh;

  /// No description provided for @badgeBaladi.
  ///
  /// In en, this message translates to:
  /// **'100% Farm'**
  String get badgeBaladi;

  /// No description provided for @badgeSaveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} EGP'**
  String badgeSaveAmount(int amount);

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Remas Land products...'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesHeroCta.
  ///
  /// In en, this message translates to:
  /// **'Discover Exclusive Offers'**
  String get categoriesHeroCta;

  /// No description provided for @categoriesAllTitle.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get categoriesAllTitle;

  /// No description provided for @categoriesMainCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Main Categories'**
  String categoriesMainCount(int count);

  /// No description provided for @categoriesProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Products'**
  String categoriesProductCount(int count);

  /// No description provided for @categoriesBundleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Bundles'**
  String categoriesBundleCount(int count);

  /// No description provided for @categoriesBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get categoriesBrowse;

  /// No description provided for @categoriesEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No matching categories found'**
  String get categoriesEmptySearch;

  /// No description provided for @catFreshMilkTitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh Milk'**
  String get catFreshMilkTitle;

  /// No description provided for @catFreshMilkSub.
  ///
  /// In en, this message translates to:
  /// **'Full cream, UHT, flavored'**
  String get catFreshMilkSub;

  /// No description provided for @catCheeseTitle.
  ///
  /// In en, this message translates to:
  /// **'Artisan Cheese'**
  String get catCheeseTitle;

  /// No description provided for @catCheeseSub.
  ///
  /// In en, this message translates to:
  /// **'Baramili, Feta, Mozzarella'**
  String get catCheeseSub;

  /// No description provided for @catYogurtTitle.
  ///
  /// In en, this message translates to:
  /// **'Yogurt & Rayeb'**
  String get catYogurtTitle;

  /// No description provided for @catYogurtSub.
  ///
  /// In en, this message translates to:
  /// **'Greek, natural, digestive rayeb'**
  String get catYogurtSub;

  /// No description provided for @catCreamButterTitle.
  ///
  /// In en, this message translates to:
  /// **'Cream & Butter'**
  String get catCreamButterTitle;

  /// No description provided for @catCreamButterSub.
  ///
  /// In en, this message translates to:
  /// **'Farm butter, pure baladi ghee'**
  String get catCreamButterSub;

  /// No description provided for @catJuicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Juices & Cocktails'**
  String get catJuicesTitle;

  /// No description provided for @catJuicesSub.
  ///
  /// In en, this message translates to:
  /// **'Natural juices, fruit milk'**
  String get catJuicesSub;

  /// No description provided for @catSavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Value Boxes'**
  String get catSavingsTitle;

  /// No description provided for @catSavingsSub.
  ///
  /// In en, this message translates to:
  /// **'Family savings bundles'**
  String get catSavingsSub;

  /// No description provided for @prodFullCreamMilk.
  ///
  /// In en, this message translates to:
  /// **'Full Cream Milk'**
  String get prodFullCreamMilk;

  /// No description provided for @prodFullCreamMilkSub.
  ///
  /// In en, this message translates to:
  /// **'1L natural carton'**
  String get prodFullCreamMilkSub;

  /// No description provided for @prodPremiumFeta.
  ///
  /// In en, this message translates to:
  /// **'Premium Feta Cheese'**
  String get prodPremiumFeta;

  /// No description provided for @prodPremiumFetaSub.
  ///
  /// In en, this message translates to:
  /// **'500g natural'**
  String get prodPremiumFetaSub;

  /// No description provided for @prodFarmButter.
  ///
  /// In en, this message translates to:
  /// **'Pure Farm Butter'**
  String get prodFarmButter;

  /// No description provided for @prodFarmButterSub.
  ///
  /// In en, this message translates to:
  /// **'1kg net weight'**
  String get prodFarmButterSub;

  /// No description provided for @prodBaladiCream.
  ///
  /// In en, this message translates to:
  /// **'Baladi Milk Cream'**
  String get prodBaladiCream;

  /// No description provided for @prodBaladiCreamSub.
  ///
  /// In en, this message translates to:
  /// **'250g premium'**
  String get prodBaladiCreamSub;

  /// No description provided for @cartClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get cartClear;

  /// No description provided for @cartItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Items'**
  String cartItemsCount(int count);

  /// No description provided for @cartSingleItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Item'**
  String cartSingleItemCount(int count);

  /// No description provided for @cartFreeShippingQualified.
  ///
  /// In en, this message translates to:
  /// **'Free shipping unlocked!'**
  String get cartFreeShippingQualified;

  /// No description provided for @cartFreeShippingAlmost.
  ///
  /// In en, this message translates to:
  /// **'Free shipping eligible!'**
  String get cartFreeShippingAlmost;

  /// No description provided for @cartAddMoreForFree.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} EGP more'**
  String cartAddMoreForFree(int amount);

  /// No description provided for @cartFreeShippingHint.
  ///
  /// In en, this message translates to:
  /// **'Almost there! Save 20 EGP and enjoy fast chilled delivery to your door'**
  String get cartFreeShippingHint;

  /// No description provided for @cartFreeShippingUnlockedHint.
  ///
  /// In en, this message translates to:
  /// **'Awesome! You unlocked free chilled delivery to your door'**
  String get cartFreeShippingUnlockedHint;

  /// No description provided for @cartSelectedByCategory.
  ///
  /// In en, this message translates to:
  /// **'Selected Items by Category ({count})'**
  String cartSelectedByCategory(int count);

  /// No description provided for @cartSectionMilk.
  ///
  /// In en, this message translates to:
  /// **'Fresh Milk & Dairy'**
  String get cartSectionMilk;

  /// No description provided for @cartSectionCheese.
  ///
  /// In en, this message translates to:
  /// **'Natural Cheeses'**
  String get cartSectionCheese;

  /// No description provided for @cartSectionButter.
  ///
  /// In en, this message translates to:
  /// **'Baladi Butter & Cream'**
  String get cartSectionButter;

  /// No description provided for @cartUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'({price} EGP / pack)'**
  String cartUnitPrice(int price);

  /// No description provided for @cartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartProceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get cartProceedToCheckout;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add Remas Land products to start your order.'**
  String get cartEmptySubtitle;

  /// No description provided for @cartBrowseProducts.
  ///
  /// In en, this message translates to:
  /// **'Browse Products'**
  String get cartBrowseProducts;

  /// No description provided for @cartRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get cartRemoveItem;

  /// No description provided for @cartIncreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get cartIncreaseQty;

  /// No description provided for @cartDecreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get cartDecreaseQty;

  /// No description provided for @cartMilkName.
  ///
  /// In en, this message translates to:
  /// **'Remas Land Full Cream Milk'**
  String get cartMilkName;

  /// No description provided for @cartMilkSub.
  ///
  /// In en, this message translates to:
  /// **'Family Pack • 1L'**
  String get cartMilkSub;

  /// No description provided for @cartFetaName.
  ///
  /// In en, this message translates to:
  /// **'Premium Natural Feta Cheese'**
  String get cartFetaName;

  /// No description provided for @cartFetaSub.
  ///
  /// In en, this message translates to:
  /// **'Low Salt • 500g'**
  String get cartFetaSub;

  /// No description provided for @cartButterName.
  ///
  /// In en, this message translates to:
  /// **'Pure Natural Farm Butter'**
  String get cartButterName;

  /// No description provided for @cartButterSub.
  ///
  /// In en, this message translates to:
  /// **'Buffalo Cream • 1kg'**
  String get cartButterSub;

  /// No description provided for @wishlistMoveAllToCart.
  ///
  /// In en, this message translates to:
  /// **'Move All to Cart'**
  String get wishlistMoveAllToCart;

  /// No description provided for @wishlistMovedAllToCart.
  ///
  /// In en, this message translates to:
  /// **'All wishlist items moved to cart'**
  String get wishlistMovedAllToCart;

  /// No description provided for @wishlistPriceAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant Price Alerts'**
  String get wishlistPriceAlertTitle;

  /// No description provided for @wishlistPriceAlertSub.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you as soon as new deals drop on your favorites'**
  String get wishlistPriceAlertSub;

  /// No description provided for @wishlistFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wishlistFilterAll;

  /// No description provided for @wishlistFilterCheese.
  ///
  /// In en, this message translates to:
  /// **'Cheeses'**
  String get wishlistFilterCheese;

  /// No description provided for @wishlistFilterMilkCream.
  ///
  /// In en, this message translates to:
  /// **'Milk & Cream'**
  String get wishlistFilterMilkCream;

  /// No description provided for @wishlistFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get wishlistFilterOffers;

  /// No description provided for @wishlistAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get wishlistAddToCart;

  /// No description provided for @wishlistRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from wishlist'**
  String get wishlistRemove;

  /// No description provided for @wishlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get wishlistEmptyTitle;

  /// No description provided for @wishlistEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save your favorite dairy items here for quick reordering.'**
  String get wishlistEmptySubtitle;

  /// No description provided for @wishlistInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get wishlistInStock;

  /// No description provided for @wishlistLimitedStock.
  ///
  /// In en, this message translates to:
  /// **'Limited Stock'**
  String get wishlistLimitedStock;

  /// No description provided for @wishlistReadyToShip.
  ///
  /// In en, this message translates to:
  /// **'Ready to Ship'**
  String get wishlistReadyToShip;

  /// No description provided for @wishlistMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Best Seller'**
  String get wishlistMostPopular;

  /// No description provided for @wishlistFreshToday.
  ///
  /// In en, this message translates to:
  /// **'Fresh Today'**
  String get wishlistFreshToday;

  /// No description provided for @wishlistBaramiliName.
  ///
  /// In en, this message translates to:
  /// **'Baladi Pepper Baramili Cheese'**
  String get wishlistBaramiliName;

  /// No description provided for @wishlistBaramiliSub.
  ///
  /// In en, this message translates to:
  /// **'Weight 500g'**
  String get wishlistBaramiliSub;

  /// No description provided for @wishlistBaramiliNote.
  ///
  /// In en, this message translates to:
  /// **'Chilled delivery in 60 mins'**
  String get wishlistBaramiliNote;

  /// No description provided for @wishlistMilkName.
  ///
  /// In en, this message translates to:
  /// **'100% Natural Pasteurized Milk'**
  String get wishlistMilkName;

  /// No description provided for @wishlistMilkSub.
  ///
  /// In en, this message translates to:
  /// **'1L Full Cream'**
  String get wishlistMilkSub;

  /// No description provided for @wishlistMilkNote.
  ///
  /// In en, this message translates to:
  /// **'Preservative-free'**
  String get wishlistMilkNote;

  /// No description provided for @wishlistGheeName.
  ///
  /// In en, this message translates to:
  /// **'Pure Baladi Farm Ghee'**
  String get wishlistGheeName;

  /// No description provided for @wishlistGheeSub.
  ///
  /// In en, this message translates to:
  /// **'900g Glass Jar'**
  String get wishlistGheeSub;

  /// No description provided for @wishlistGheeNote.
  ///
  /// In en, this message translates to:
  /// **'Authentic baladi aroma & taste'**
  String get wishlistGheeNote;

  /// No description provided for @wishlistYogurtName.
  ///
  /// In en, this message translates to:
  /// **'Natural Yogurt — 6-Pack'**
  String get wishlistYogurtName;

  /// No description provided for @wishlistYogurtSub.
  ///
  /// In en, this message translates to:
  /// **'6 x 105g Full Cream'**
  String get wishlistYogurtSub;

  /// No description provided for @wishlistYogurtNote.
  ///
  /// In en, this message translates to:
  /// **'Rich in natural probiotics'**
  String get wishlistYogurtNote;

  /// No description provided for @wishlistCreamName.
  ///
  /// In en, this message translates to:
  /// **'Premium Baladi Milk Cream'**
  String get wishlistCreamName;

  /// No description provided for @wishlistCreamSub.
  ///
  /// In en, this message translates to:
  /// **'250g Fresh Pack'**
  String get wishlistCreamSub;

  /// No description provided for @wishlistCreamNote.
  ///
  /// In en, this message translates to:
  /// **'100% pure natural cream'**
  String get wishlistCreamNote;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Next'**
  String get comingSoonTitle;

  /// No description provided for @foundationReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remas Land Foundation Ready'**
  String get foundationReadyTitle;

  /// No description provided for @foundationReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clean Architecture, Light/Dark Theme, Arabic/English RTL, GoRouter, GetIt, and Dio are configured and ready for UI designs.'**
  String get foundationReadySubtitle;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch Theme'**
  String get toggleTheme;

  /// No description provided for @toggleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch Language'**
  String get toggleLanguage;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment & Checkout'**
  String get paymentTitle;

  /// No description provided for @paymentSecureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted & secure checkout'**
  String get paymentSecureSubtitle;

  /// No description provided for @paymentStepCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get paymentStepCart;

  /// No description provided for @paymentStepPay.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentStepPay;

  /// No description provided for @paymentStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get paymentStepConfirm;

  /// No description provided for @paymentDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get paymentDeliveryAddress;

  /// No description provided for @paymentChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get paymentChange;

  /// No description provided for @paymentDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get paymentDefaultBadge;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodTitle;

  /// No description provided for @paymentMethodHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred method'**
  String get paymentMethodHint;

  /// No description provided for @paymentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit Card'**
  String get paymentCardTitle;

  /// No description provided for @paymentCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard & Meeza'**
  String get paymentCardSubtitle;

  /// No description provided for @paymentCardBrand.
  ///
  /// In en, this message translates to:
  /// **'REMAS PAY'**
  String get paymentCardBrand;

  /// No description provided for @paymentCardGoldLabel.
  ///
  /// In en, this message translates to:
  /// **'Remas Gold Card'**
  String get paymentCardGoldLabel;

  /// No description provided for @paymentCardExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get paymentCardExpires;

  /// No description provided for @paymentCardHolder.
  ///
  /// In en, this message translates to:
  /// **'Card Holder'**
  String get paymentCardHolder;

  /// No description provided for @paymentCardCvvHint.
  ///
  /// In en, this message translates to:
  /// **'CVV required upon confirmation'**
  String get paymentCardCvvHint;

  /// No description provided for @paymentCardUseAnother.
  ///
  /// In en, this message translates to:
  /// **'Use another card'**
  String get paymentCardUseAnother;

  /// No description provided for @paymentWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'E-Wallets'**
  String get paymentWalletTitle;

  /// No description provided for @paymentWalletBadge.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get paymentWalletBadge;

  /// No description provided for @paymentWalletSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash, Orange, Etisalat, Smart Wallet'**
  String get paymentWalletSubtitle;

  /// No description provided for @paymentCodTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get paymentCodTitle;

  /// No description provided for @paymentCodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay the Remas Land courier after inspecting products'**
  String get paymentCodSubtitle;

  /// No description provided for @paymentOrderedItems.
  ///
  /// In en, this message translates to:
  /// **'Ordered Items ({count})'**
  String paymentOrderedItems(int count);

  /// No description provided for @paymentViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get paymentViewDetails;

  /// No description provided for @paymentBillDetails.
  ///
  /// In en, this message translates to:
  /// **'Bill Breakdown'**
  String get paymentBillDetails;

  /// No description provided for @paymentSubtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({count} fresh items)'**
  String paymentSubtotalLabel(int count);

  /// No description provided for @paymentChilledDelivery.
  ///
  /// In en, this message translates to:
  /// **'Chilled Delivery Service'**
  String get paymentChilledDelivery;

  /// No description provided for @paymentSpecialOffer.
  ///
  /// In en, this message translates to:
  /// **'Special Offer'**
  String get paymentSpecialOffer;

  /// No description provided for @paymentFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paymentFree;

  /// No description provided for @paymentVatLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT (14%)'**
  String get paymentVatLabel;

  /// No description provided for @paymentVatIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included in price'**
  String get paymentVatIncluded;

  /// No description provided for @paymentCouponTitle.
  ///
  /// In en, this message translates to:
  /// **'Discount Coupon'**
  String get paymentCouponTitle;

  /// No description provided for @paymentCouponActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Welcome coupon ready'**
  String get paymentCouponActiveHint;

  /// No description provided for @paymentCouponPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon (e.g. REMAS10)'**
  String get paymentCouponPlaceholder;

  /// No description provided for @paymentCouponApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get paymentCouponApply;

  /// No description provided for @paymentCouponAppliedTitle.
  ///
  /// In en, this message translates to:
  /// **'Coupon ({code}) applied successfully!'**
  String paymentCouponAppliedTitle(String code);

  /// No description provided for @paymentCouponAppliedSub.
  ///
  /// In en, this message translates to:
  /// **'Welcome discount applied on your dairy order'**
  String get paymentCouponAppliedSub;

  /// No description provided for @paymentAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount Due'**
  String get paymentAmountDue;

  /// No description provided for @paymentGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get paymentGrandTotal;

  /// No description provided for @paymentAllInclusive.
  ///
  /// In en, this message translates to:
  /// **'Includes VAT & all fees'**
  String get paymentAllInclusive;

  /// No description provided for @paymentTrustEncryption.
  ///
  /// In en, this message translates to:
  /// **'256-bit Security'**
  String get paymentTrustEncryption;

  /// No description provided for @paymentTrustQuality.
  ///
  /// In en, this message translates to:
  /// **'Dairy Quality Guarantee'**
  String get paymentTrustQuality;

  /// No description provided for @paymentTrustSupport.
  ///
  /// In en, this message translates to:
  /// **'Instant Support'**
  String get paymentTrustSupport;

  /// No description provided for @paymentConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order & Pay'**
  String get paymentConfirmCta;

  /// No description provided for @paymentTermsNote.
  ///
  /// In en, this message translates to:
  /// **'By confirming, you agree to Remas Land\'s Terms of Service and Return Policy.'**
  String get paymentTermsNote;

  /// No description provided for @paymentEditAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Delivery Address'**
  String get paymentEditAddressTitle;

  /// No description provided for @paymentAddressLabelField.
  ///
  /// In en, this message translates to:
  /// **'Address Label (e.g. Home, Work)'**
  String get paymentAddressLabelField;

  /// No description provided for @paymentAddressLineField.
  ///
  /// In en, this message translates to:
  /// **'Full Street Address'**
  String get paymentAddressLineField;

  /// No description provided for @paymentSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get paymentSaveAddress;

  /// No description provided for @orderSuccessAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmation'**
  String get orderSuccessAppBarTitle;

  /// No description provided for @orderSuccessReceivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Order received & confirmed'**
  String get orderSuccessReceivedBadge;

  /// No description provided for @orderSuccessHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your order is confirmed!'**
  String get orderSuccessHeadline;

  /// No description provided for @orderSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for trusting Remas Land. Your fresh dairy products are being carefully prepared and chilled.'**
  String get orderSuccessSubtitle;

  /// No description provided for @orderSuccessOrderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Order Number'**
  String get orderSuccessOrderNumberLabel;

  /// No description provided for @orderSuccessCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get orderSuccessCopy;

  /// No description provided for @orderSuccessCopied.
  ///
  /// In en, this message translates to:
  /// **'Order ID copied to clipboard'**
  String get orderSuccessCopied;

  /// No description provided for @orderSuccessDeliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery Time'**
  String get orderSuccessDeliveryTime;

  /// No description provided for @orderSuccessTodayEta.
  ///
  /// In en, this message translates to:
  /// **'Today ({eta})'**
  String orderSuccessTodayEta(String eta);

  /// No description provided for @orderSuccessPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get orderSuccessPaymentStatus;

  /// No description provided for @orderSuccessPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get orderSuccessPaid;

  /// No description provided for @orderSuccessCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get orderSuccessCashOnDelivery;

  /// No description provided for @orderSuccessTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery Stages'**
  String get orderSuccessTrackingTitle;

  /// No description provided for @orderSuccessTrackingSub.
  ///
  /// In en, this message translates to:
  /// **'From branch to your door'**
  String get orderSuccessTrackingSub;

  /// No description provided for @orderSuccessStagePlaced.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get orderSuccessStagePlaced;

  /// No description provided for @orderSuccessStagePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderSuccessStagePreparing;

  /// No description provided for @orderSuccessStageOnWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get orderSuccessStageOnWay;

  /// No description provided for @orderSuccessStageDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderSuccessStageDelivered;

  /// No description provided for @orderSuccessItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ordered Products ({count})'**
  String orderSuccessItemsTitle(int count);

  /// No description provided for @orderSuccessFreshBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Fresh'**
  String get orderSuccessFreshBadge;

  /// No description provided for @orderSuccessQty.
  ///
  /// In en, this message translates to:
  /// **'Qty: {count}'**
  String orderSuccessQty(int count);

  /// No description provided for @orderSuccessItemsValue.
  ///
  /// In en, this message translates to:
  /// **'Products Value'**
  String get orderSuccessItemsValue;

  /// No description provided for @orderSuccessDeliveryFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fast Chilled Delivery'**
  String get orderSuccessDeliveryFeeLabel;

  /// No description provided for @orderSuccessFreePromo.
  ///
  /// In en, this message translates to:
  /// **'Free (Remas Offer)'**
  String get orderSuccessFreePromo;

  /// No description provided for @orderSuccessDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Coupon Discount'**
  String get orderSuccessDiscountLabel;

  /// No description provided for @orderSuccessTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get orderSuccessTotalPaid;

  /// No description provided for @orderSuccessTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get orderSuccessTotalDue;

  /// No description provided for @orderSuccessDeliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address Details'**
  String get orderSuccessDeliveryDetails;

  /// No description provided for @orderSuccessChilledNote.
  ///
  /// In en, this message translates to:
  /// **'Your order is transported inside a continuously refrigerated vehicle.'**
  String get orderSuccessChilledNote;

  /// No description provided for @orderSuccessTrackCta.
  ///
  /// In en, this message translates to:
  /// **'Track Live Order'**
  String get orderSuccessTrackCta;

  /// No description provided for @orderSuccessReturnHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home & Shop More'**
  String get orderSuccessReturnHome;

  /// No description provided for @orderSuccessDownloadInvoice.
  ///
  /// In en, this message translates to:
  /// **'Download Electronic Invoice (PDF)'**
  String get orderSuccessDownloadInvoice;

  /// No description provided for @orderSuccessInvoiceReady.
  ///
  /// In en, this message translates to:
  /// **'Electronic invoice prepared for #{orderId}'**
  String orderSuccessInvoiceReady(String orderId);

  /// No description provided for @orderSuccessNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help with your order? '**
  String get orderSuccessNeedHelp;

  /// No description provided for @orderSuccessCustomerCare.
  ///
  /// In en, this message translates to:
  /// **'Remas Land Support'**
  String get orderSuccessCustomerCare;

  /// No description provided for @profileOrdersStat.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profileOrdersStat;

  /// No description provided for @profileWishlistStat.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get profileWishlistStat;

  /// No description provided for @profilePointsStat.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get profilePointsStat;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get profileAccountDetails;

  /// No description provided for @profileAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddressLabel;

  /// No description provided for @profileGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profileGenderLabel;

  /// No description provided for @profileGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profileGenderMale;

  /// No description provided for @profileGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profileGenderFemale;

  /// No description provided for @profileGenderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get profileGenderPreferNotToSay;

  /// No description provided for @profileNationalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get profileNationalityLabel;

  /// No description provided for @profileNationalityHint.
  ///
  /// In en, this message translates to:
  /// **'Select Country / Nationality'**
  String get profileNationalityHint;

  /// No description provided for @profileBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get profileBirthDateLabel;

  /// No description provided for @profileBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get profileBirthDateHint;

  /// No description provided for @profileMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get profileMyOrders;

  /// No description provided for @profileDeliveryAddresses.
  ///
  /// In en, this message translates to:
  /// **'Delivery Addresses'**
  String get profileDeliveryAddresses;

  /// No description provided for @profilePaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get profilePaymentMethods;

  /// No description provided for @profilePreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferencesSection;

  /// No description provided for @profileDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get profileDarkMode;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileCurrentLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileCurrentLanguage;

  /// No description provided for @profileHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profileHelpSupport;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileLogout;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileNameLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get profilePhoneLabel;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get profileEmailLabel;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSave;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out of your Remas Land account?'**
  String get profileLogoutConfirmBody;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will close your current session and remove account data. Continue?'**
  String get profileDeleteConfirmBody;

  /// No description provided for @profileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// No description provided for @profileNoOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t placed any orders yet.'**
  String get profileNoOrdersYet;

  /// No description provided for @profileSavedCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Payment Methods'**
  String get profileSavedCardsTitle;

  /// No description provided for @profileSupportPhone.
  ///
  /// In en, this message translates to:
  /// **'Hotline: 15446 • Available 24/7'**
  String get profileSupportPhone;

  /// No description provided for @wishlistAddedFeedback.
  ///
  /// In en, this message translates to:
  /// **'Added \"{productName}\" to wishlist'**
  String wishlistAddedFeedback(String productName);

  /// No description provided for @wishlistRemovedFeedback.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{productName}\" from wishlist'**
  String wishlistRemovedFeedback(String productName);

  /// No description provided for @categoryAllProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Dairy Products'**
  String get categoryAllProductsTitle;

  /// No description provided for @categoryOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Offers'**
  String get categoryOffersTitle;

  /// No description provided for @categorySearchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products in this category...'**
  String get categorySearchProductsHint;

  /// No description provided for @categoryToggleWishlist.
  ///
  /// In en, this message translates to:
  /// **'Toggle wishlist'**
  String get categoryToggleWishlist;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join Remas Land for the finest dairy products'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameHint;

  /// No description provided for @authFirstNameHint.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authFirstNameHint;

  /// No description provided for @authLastNameHint.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authLastNameHint;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailHint;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhoneHint;

  /// No description provided for @authPhoneOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get authPhoneOptionalHint;

  /// No description provided for @authBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get authBirthDateHint;

  /// No description provided for @authNationalityHint.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get authNationalityHint;

  /// No description provided for @authSelectCountryTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Country / Nationality'**
  String get authSelectCountryTitle;

  /// No description provided for @authSearchCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Search country...'**
  String get authSearchCountryHint;

  /// No description provided for @authNoCountryFound.
  ///
  /// In en, this message translates to:
  /// **'No matching countries found'**
  String get authNoCountryFound;

  /// No description provided for @authGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get authGenderLabel;

  /// No description provided for @authGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get authGenderMale;

  /// No description provided for @authGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get authGenderFemale;

  /// No description provided for @authGenderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get authGenderPreferNotToSay;

  /// No description provided for @authMustSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender first'**
  String get authMustSelectGender;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authCreateAccountCta.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountCta;

  /// No description provided for @authAccountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! You can sign in now.'**
  String get authAccountCreatedSuccess;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to Remas Land\'s Terms & Privacy Policy'**
  String get authAgreeTerms;

  /// No description provided for @authMustAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms & Privacy Policy first'**
  String get authMustAcceptTerms;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotTitle;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone to receive a 6-digit verification code'**
  String get authForgotSubtitle;

  /// No description provided for @authSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get authSendResetCode;

  /// No description provided for @authResetStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get authResetStepTitle;

  /// No description provided for @authResetStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code and choose a new password'**
  String get authResetStepSubtitle;

  /// No description provided for @authVerificationCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Verification Code'**
  String get authVerificationCodeHint;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPasswordHint;

  /// No description provided for @authResetPasswordCta.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPasswordCta;

  /// No description provided for @authDemoCodeBanner.
  ///
  /// In en, this message translates to:
  /// **'Verification code: {code}'**
  String authDemoCodeBanner(String code);

  /// No description provided for @authPasswordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated! Sign in with your new password.'**
  String get authPasswordResetSuccess;

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get authBackToLogin;

  /// No description provided for @authChangeIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Use another email or phone'**
  String get authChangeIdentifier;

  /// No description provided for @profileAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get profileAddPhoto;

  /// No description provided for @profileViewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View Photo'**
  String get profileViewPhoto;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get profileChangePhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get profileRemovePhoto;

  /// No description provided for @profilePickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get profilePickGallery;

  /// No description provided for @profilePickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get profilePickCamera;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the selected photo. Please try again.'**
  String get profilePhotoPickFailed;

  /// No description provided for @productDetailsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About This Product'**
  String get productDetailsAboutTitle;

  /// No description provided for @productDetailsGuaranteeChilled.
  ///
  /// In en, this message translates to:
  /// **'Chilled 60 min'**
  String get productDetailsGuaranteeChilled;

  /// No description provided for @productDetailsGuaranteeNatural.
  ///
  /// In en, this message translates to:
  /// **'100% Natural'**
  String get productDetailsGuaranteeNatural;

  /// No description provided for @productDetailsGuaranteeFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm Fresh'**
  String get productDetailsGuaranteeFarm;

  /// No description provided for @productDetailsRelatedTitle.
  ///
  /// In en, this message translates to:
  /// **'You Might Also Like'**
  String get productDetailsRelatedTitle;

  /// No description provided for @productDetailsInCartCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in cart'**
  String productDetailsInCartCount(int count);

  /// No description provided for @productDetailsAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get productDetailsAddToCart;

  /// No description provided for @productDetailsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get productDetailsQuantity;

  /// No description provided for @productDetailsReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'({count} reviews)'**
  String productDetailsReviewsCount(int count);

  /// No description provided for @productDetailsAddedQty.
  ///
  /// In en, this message translates to:
  /// **'Added {count}x {productName} to cart'**
  String productDetailsAddedQty(int count, String productName);

  /// No description provided for @categoriesFilterSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter & Sort Categories'**
  String get categoriesFilterSheetTitle;

  /// No description provided for @categoriesFilterTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Type'**
  String get categoriesFilterTypeLabel;

  /// No description provided for @categoriesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoriesFilterAll;

  /// No description provided for @categoriesFilterDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy & Cheese'**
  String get categoriesFilterDairy;

  /// No description provided for @categoriesFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers & Boxes'**
  String get categoriesFilterOffers;

  /// No description provided for @categoriesFilterDrinks.
  ///
  /// In en, this message translates to:
  /// **'Juices & Drinks'**
  String get categoriesFilterDrinks;

  /// No description provided for @categoriesSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get categoriesSortLabel;

  /// No description provided for @categoriesSortFeatured.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get categoriesSortFeatured;

  /// No description provided for @categoriesSortMostProducts.
  ///
  /// In en, this message translates to:
  /// **'Most Products'**
  String get categoriesSortMostProducts;

  /// No description provided for @categoriesSortFewestProducts.
  ///
  /// In en, this message translates to:
  /// **'Fewest Products'**
  String get categoriesSortFewestProducts;

  /// No description provided for @categoriesSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get categoriesSortAlphabetical;

  /// No description provided for @categoriesFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get categoriesFilterApply;

  /// No description provided for @categoriesFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get categoriesFilterReset;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'Remas Land Assistant'**
  String get chatbotTitle;

  /// No description provided for @chatbotOnlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online • Ready to help'**
  String get chatbotOnlineStatus;

  /// No description provided for @chatbotWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Remas Land! 👋\nI\'m your smart assistant—here to help with our products, weekly offers, delivery, and your orders.'**
  String get chatbotWelcomeMessage;

  /// No description provided for @chatbotInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get chatbotInputHint;

  /// No description provided for @chatbotSendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatbotSendTooltip;

  /// No description provided for @chatbotClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatbotClearTooltip;

  /// No description provided for @chatbotQuickProducts.
  ///
  /// In en, this message translates to:
  /// **'Our Products'**
  String get chatbotQuickProducts;

  /// No description provided for @chatbotQuickOffers.
  ///
  /// In en, this message translates to:
  /// **'Weekly Offers'**
  String get chatbotQuickOffers;

  /// No description provided for @chatbotQuickDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery & Orders'**
  String get chatbotQuickDelivery;

  /// No description provided for @chatbotQuickHotline.
  ///
  /// In en, this message translates to:
  /// **'Hotline 15446'**
  String get chatbotQuickHotline;

  /// No description provided for @chatbotReplyProducts.
  ///
  /// In en, this message translates to:
  /// **'We offer a wide selection of Remas Land products crafted to the highest quality standards—browse all categories and add your favorites directly from the Categories tab!'**
  String get chatbotReplyProducts;

  /// No description provided for @chatbotReplyOffers.
  ///
  /// In en, this message translates to:
  /// **'Enjoy weekly offers and value bundles with exclusive savings plus free delivery on eligible orders. Check Categories -> Weekly Offers!'**
  String get chatbotReplyOffers;

  /// No description provided for @chatbotReplyDelivery.
  ///
  /// In en, this message translates to:
  /// **'We deliver your orders right to your doorstep with fast shipping and careful packaging. You can also track your orders anytime from My Orders in your profile.'**
  String get chatbotReplyDelivery;

  /// No description provided for @chatbotReplyHotline.
  ///
  /// In en, this message translates to:
  /// **'You can reach Remas Land Customer Care anytime on hotline 15446 — available 24/7!'**
  String get chatbotReplyHotline;

  /// No description provided for @chatbotReplyDefault.
  ///
  /// In en, this message translates to:
  /// **'Thanks for messaging Remas Land Assistant! 😊 Ask me about our products, weekly offers, delivery & orders, or reach us anytime on hotline 15446.'**
  String get chatbotReplyDefault;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsFilterUnread;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClearAll;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Updates on your orders, fresh dairy offers, and rewards will appear here.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @notificationsEmptyUnread.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up! No unread notifications.'**
  String get notificationsEmptyUnread;

  /// No description provided for @notificationsMarkedAllRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get notificationsMarkedAllRead;

  /// No description provided for @notificationsCleared.
  ///
  /// In en, this message translates to:
  /// **'All notifications cleared'**
  String get notificationsCleared;

  /// No description provided for @notificationsSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get notificationsSelect;

  /// No description provided for @notificationsSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get notificationsSelectAll;

  /// No description provided for @notificationsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String notificationsSelectedCount(int count);

  /// No description provided for @notificationsMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationsMarkRead;

  /// No description provided for @notificationsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationsDelete;

  /// No description provided for @notificationsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationsJustNow;

  /// No description provided for @notificationsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String notificationsMinutesAgo(int count);

  /// No description provided for @notificationsHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String notificationsHoursAgo(int count);

  /// No description provided for @notificationsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String notificationsDaysAgo(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
