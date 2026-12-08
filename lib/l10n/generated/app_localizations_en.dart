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
  String get navChatbot => 'Assistant';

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
  String get errorTitleNetwork => 'No Internet Connection';

  @override
  String get errorTitleTimeout => 'Connection Timed Out';

  @override
  String get errorTitleUnauthorized => 'Session Expired';

  @override
  String get errorTitleServer => 'Server Unavailable';

  @override
  String get errorTitleNotFound => 'Not Found';

  @override
  String get errorTitleRateLimit => 'Too Many Requests';

  @override
  String get errorTitleGeneral => 'Something Went Wrong';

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
  String get homeSearchHint => 'Search Remas Land products...';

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
  String get categoriesSearchHint => 'Search Remas Land products...';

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
      'Add Remas Land products to start your order.';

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

  @override
  String get paymentTitle => 'Payment & Checkout';

  @override
  String get paymentSecureSubtitle => 'Encrypted & secure checkout';

  @override
  String get paymentStepCart => 'Cart';

  @override
  String get paymentStepPay => 'Payment';

  @override
  String get paymentStepConfirm => 'Confirm';

  @override
  String get paymentDeliveryAddress => 'Delivery Address';

  @override
  String get paymentChange => 'Change';

  @override
  String get paymentDefaultBadge => 'Default';

  @override
  String get paymentMethodTitle => 'Payment Method';

  @override
  String get paymentMethodHint => 'Choose your preferred method';

  @override
  String get paymentCardTitle => 'Credit / Debit Card';

  @override
  String get paymentCardSubtitle => 'Visa, Mastercard & Meeza';

  @override
  String get paymentCardBrand => 'REMAS PAY';

  @override
  String get paymentCardGoldLabel => 'Remas Gold Card';

  @override
  String get paymentCardExpires => 'Expires';

  @override
  String get paymentCardHolder => 'Card Holder';

  @override
  String get paymentCardCvvHint => 'CVV required upon confirmation';

  @override
  String get paymentCardUseAnother => 'Use another card';

  @override
  String get paymentWalletTitle => 'E-Wallets';

  @override
  String get paymentWalletBadge => 'Fast';

  @override
  String get paymentWalletSubtitle =>
      'Vodafone Cash, Orange, Etisalat, Smart Wallet';

  @override
  String get paymentCodTitle => 'Cash on Delivery';

  @override
  String get paymentCodSubtitle =>
      'Pay the Remas Land courier after inspecting products';

  @override
  String paymentOrderedItems(int count) {
    return 'Ordered Items ($count)';
  }

  @override
  String get paymentViewDetails => 'View Details';

  @override
  String get paymentBillDetails => 'Bill Breakdown';

  @override
  String paymentSubtotalLabel(int count) {
    return 'Subtotal ($count fresh items)';
  }

  @override
  String get paymentChilledDelivery => 'Chilled Delivery Service';

  @override
  String get paymentSpecialOffer => 'Special Offer';

  @override
  String get paymentFree => 'Free';

  @override
  String get paymentVatLabel => 'VAT (14%)';

  @override
  String get paymentVatIncluded => 'Included in price';

  @override
  String get paymentCouponTitle => 'Discount Coupon';

  @override
  String get paymentCouponActiveHint => 'Welcome coupon ready';

  @override
  String get paymentCouponPlaceholder => 'Enter coupon (e.g. REMAS10)';

  @override
  String get paymentCouponApply => 'Apply';

  @override
  String paymentCouponAppliedTitle(String code) {
    return 'Coupon ($code) applied successfully!';
  }

  @override
  String get paymentCouponAppliedSub =>
      'Welcome discount applied on your dairy order';

  @override
  String get paymentAmountDue => 'Amount Due';

  @override
  String get paymentGrandTotal => 'Grand Total';

  @override
  String get paymentAllInclusive => 'Includes VAT & all fees';

  @override
  String get paymentTrustEncryption => '256-bit Security';

  @override
  String get paymentTrustQuality => 'Dairy Quality Guarantee';

  @override
  String get paymentTrustSupport => 'Instant Support';

  @override
  String get paymentConfirmCta => 'Confirm Order & Pay';

  @override
  String get paymentTermsNote =>
      'By confirming, you agree to Remas Land\'s Terms of Service and Return Policy.';

  @override
  String get paymentEditAddressTitle => 'Edit Delivery Address';

  @override
  String get paymentAddressLabelField => 'Address Label (e.g. Home, Work)';

  @override
  String get paymentAddressLineField => 'Full Street Address';

  @override
  String get paymentSaveAddress => 'Save Address';

  @override
  String get orderSuccessAppBarTitle => 'Order Confirmation';

  @override
  String get orderSuccessReceivedBadge => 'Order received & confirmed';

  @override
  String get orderSuccessHeadline => 'Your order is confirmed!';

  @override
  String get orderSuccessSubtitle =>
      'Thank you for trusting Remas Land. Your fresh dairy products are being carefully prepared and chilled.';

  @override
  String get orderSuccessOrderNumberLabel => 'Your Order Number';

  @override
  String get orderSuccessCopy => 'Copy';

  @override
  String get orderSuccessCopied => 'Order ID copied to clipboard';

  @override
  String get orderSuccessDeliveryTime => 'Delivery Time';

  @override
  String orderSuccessTodayEta(String eta) {
    return 'Today ($eta)';
  }

  @override
  String get orderSuccessPaymentStatus => 'Payment Status';

  @override
  String get orderSuccessPaid => 'Paid';

  @override
  String get orderSuccessCashOnDelivery => 'Cash on Delivery';

  @override
  String get orderSuccessTrackingTitle => 'Fast Delivery Stages';

  @override
  String get orderSuccessTrackingSub => 'From branch to your door';

  @override
  String get orderSuccessStagePlaced => 'Confirmed';

  @override
  String get orderSuccessStagePreparing => 'Preparing';

  @override
  String get orderSuccessStageOnWay => 'On the Way';

  @override
  String get orderSuccessStageDelivered => 'Delivered';

  @override
  String orderSuccessItemsTitle(int count) {
    return 'Ordered Products ($count)';
  }

  @override
  String get orderSuccessFreshBadge => '100% Fresh';

  @override
  String orderSuccessQty(int count) {
    return 'Qty: $count';
  }

  @override
  String get orderSuccessItemsValue => 'Products Value';

  @override
  String get orderSuccessDeliveryFeeLabel => 'Fast Chilled Delivery';

  @override
  String get orderSuccessFreePromo => 'Free (Remas Offer)';

  @override
  String get orderSuccessDiscountLabel => 'Coupon Discount';

  @override
  String get orderSuccessTotalPaid => 'Total Paid';

  @override
  String get orderSuccessTotalDue => 'Total Due';

  @override
  String get orderSuccessDeliveryDetails => 'Delivery Address Details';

  @override
  String get orderSuccessChilledNote =>
      'Your order is transported inside a continuously refrigerated vehicle.';

  @override
  String get orderSuccessTrackCta => 'Track Live Order';

  @override
  String get orderSuccessReturnHome => 'Back to Home & Shop More';

  @override
  String get orderSuccessDownloadInvoice => 'Download Electronic Invoice (PDF)';

  @override
  String orderSuccessInvoiceReady(String orderId) {
    return 'Electronic invoice prepared for #$orderId';
  }

  @override
  String get orderSuccessNeedHelp => 'Need help with your order? ';

  @override
  String get orderSuccessCustomerCare => 'Remas Land Support';

  @override
  String get profileOrdersStat => 'Orders';

  @override
  String get profileWishlistStat => 'Wishlist';

  @override
  String get profilePointsStat => 'Points';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileAccountDetails => 'Account Details';

  @override
  String get profileAddressLabel => 'Address';

  @override
  String get profileGenderLabel => 'Gender';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get profileGenderPreferNotToSay => 'Prefer not to say';

  @override
  String get profileNationalityLabel => 'Nationality';

  @override
  String get profileNationalityHint => 'Select Country / Nationality';

  @override
  String get profileBirthDateLabel => 'Date of Birth';

  @override
  String get profileBirthDateHint => 'Select date of birth';

  @override
  String get profileMyOrders => 'My Orders';

  @override
  String get profileDeliveryAddresses => 'Delivery Addresses';

  @override
  String get profilePaymentMethods => 'Payment Methods';

  @override
  String get profilePreferencesSection => 'Preferences';

  @override
  String get profileDarkMode => 'Dark Mode';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileCurrentLanguage => 'English';

  @override
  String get profileHelpSupport => 'Help & Support';

  @override
  String get profileDeleteAccount => 'Delete Account';

  @override
  String get profileLogout => 'Sign Out';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileNameLabel => 'Full Name';

  @override
  String get profilePhoneLabel => 'Phone Number';

  @override
  String get profileEmailLabel => 'Email Address';

  @override
  String get profileSave => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get profileLogoutConfirmTitle => 'Sign Out?';

  @override
  String get profileLogoutConfirmBody =>
      'Are you sure you want to sign out of your Remas Land account?';

  @override
  String get profileDeleteConfirmTitle => 'Delete Account?';

  @override
  String get profileDeleteConfirmBody =>
      'This will close your current session and remove account data. Continue?';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileNoOrdersYet => 'You haven\'t placed any orders yet.';

  @override
  String get profileSavedCardsTitle => 'Saved Payment Methods';

  @override
  String get profileSupportPhone => 'Hotline: 15446 • Available 24/7';

  @override
  String wishlistAddedFeedback(String productName) {
    return 'Added \"$productName\" to wishlist';
  }

  @override
  String wishlistRemovedFeedback(String productName) {
    return 'Removed \"$productName\" from wishlist';
  }

  @override
  String get categoryAllProductsTitle => 'All Dairy Products';

  @override
  String get categoryOffersTitle => 'Weekly Offers';

  @override
  String get categorySearchProductsHint =>
      'Search products in this category...';

  @override
  String get categoryToggleWishlist => 'Toggle wishlist';

  @override
  String get authCreateAccountTitle => 'Create Account';

  @override
  String get authCreateAccountSubtitle =>
      'Join Remas Land for the finest dairy products';

  @override
  String get authFullNameHint => 'Full Name';

  @override
  String get authFirstNameHint => 'First Name';

  @override
  String get authLastNameHint => 'Last Name';

  @override
  String get authEmailHint => 'Email Address';

  @override
  String get authPhoneHint => 'Phone Number';

  @override
  String get authPhoneOptionalHint => 'Phone Number (Optional)';

  @override
  String get authBirthDateHint => 'Date of Birth';

  @override
  String get authNationalityHint => 'Nationality';

  @override
  String get authSelectCountryTitle => 'Select Country / Nationality';

  @override
  String get authSearchCountryHint => 'Search country...';

  @override
  String get authNoCountryFound => 'No matching countries found';

  @override
  String get authGenderLabel => 'Gender';

  @override
  String get authGenderMale => 'Male';

  @override
  String get authGenderFemale => 'Female';

  @override
  String get authGenderPreferNotToSay => 'Prefer not to say';

  @override
  String get authMustSelectGender => 'Please select your gender first';

  @override
  String get authConfirmPasswordHint => 'Confirm Password';

  @override
  String get authCreateAccountCta => 'Create Account';

  @override
  String get authAccountCreatedSuccess =>
      'Account created successfully! You can sign in now.';

  @override
  String get authAlreadyHaveAccount => 'Already have an account?';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authAgreeTerms =>
      'I agree to Remas Land\'s Terms & Privacy Policy';

  @override
  String get authMustAcceptTerms =>
      'Please accept the Terms & Privacy Policy first';

  @override
  String get authForgotTitle => 'Forgot Password?';

  @override
  String get authForgotSubtitle =>
      'Enter your email or phone to receive a 6-digit verification code';

  @override
  String get authSendResetCode => 'Send Verification Code';

  @override
  String get authResetStepTitle => 'Reset Your Password';

  @override
  String get authResetStepSubtitle =>
      'Enter the verification code and choose a new password';

  @override
  String get authVerificationCodeHint => '6-Digit Verification Code';

  @override
  String get authNewPasswordHint => 'New Password';

  @override
  String get authResetPasswordCta => 'Reset Password';

  @override
  String authDemoCodeBanner(String code) {
    return 'Verification code: $code';
  }

  @override
  String get authPasswordResetSuccess =>
      'Password updated! Sign in with your new password.';

  @override
  String get authBackToLogin => 'Back to Login';

  @override
  String get authChangeIdentifier => 'Use another email or phone';

  @override
  String get profileAddPhoto => 'Add Photo';

  @override
  String get profileViewPhoto => 'View Photo';

  @override
  String get profileChangePhoto => 'Change Photo';

  @override
  String get profileRemovePhoto => 'Remove Photo';

  @override
  String get profilePickGallery => 'Choose from Gallery';

  @override
  String get profilePickCamera => 'Take a Photo';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get profilePhotoRemoved => 'Profile photo removed';

  @override
  String get profilePhotoPickFailed =>
      'Could not load the selected photo. Please try again.';

  @override
  String get productDetailsAboutTitle => 'About This Product';

  @override
  String get productDetailsGuaranteeChilled => 'Chilled 60 min';

  @override
  String get productDetailsGuaranteeNatural => '100% Natural';

  @override
  String get productDetailsGuaranteeFarm => 'Farm Fresh';

  @override
  String get productDetailsRelatedTitle => 'You Might Also Like';

  @override
  String productDetailsInCartCount(int count) {
    return '$count in cart';
  }

  @override
  String get productDetailsAddToCart => 'Add to Cart';

  @override
  String get productDetailsQuantity => 'Quantity';

  @override
  String productDetailsReviewsCount(int count) {
    return '($count reviews)';
  }

  @override
  String productDetailsAddedQty(int count, String productName) {
    return 'Added ${count}x $productName to cart';
  }

  @override
  String get categoriesFilterSheetTitle => 'Filter & Sort Categories';

  @override
  String get categoriesFilterTypeLabel => 'Category Type';

  @override
  String get categoriesFilterAll => 'All';

  @override
  String get categoriesFilterDairy => 'Dairy & Cheese';

  @override
  String get categoriesFilterOffers => 'Offers & Boxes';

  @override
  String get categoriesFilterDrinks => 'Juices & Drinks';

  @override
  String get categoriesSortLabel => 'Sort By';

  @override
  String get categoriesSortFeatured => 'Default';

  @override
  String get categoriesSortMostProducts => 'Most Products';

  @override
  String get categoriesSortFewestProducts => 'Fewest Products';

  @override
  String get categoriesSortAlphabetical => 'Alphabetical';

  @override
  String get categoriesFilterApply => 'Apply Filter';

  @override
  String get categoriesFilterReset => 'Reset';

  @override
  String get chatbotTitle => 'Remas Land Assistant';

  @override
  String get chatbotOnlineStatus => 'Online • Ready to help';

  @override
  String get chatbotWelcomeMessage =>
      'Welcome to Remas Land! 👋\nI\'m your smart assistant—here to help with our products, weekly offers, delivery, and your orders.';

  @override
  String get chatbotInputHint => 'Type your message...';

  @override
  String get chatbotSendTooltip => 'Send';

  @override
  String get chatbotClearTooltip => 'New chat';

  @override
  String get chatbotQuickProducts => 'Our Products';

  @override
  String get chatbotQuickOffers => 'Weekly Offers';

  @override
  String get chatbotQuickDelivery => 'Delivery & Orders';

  @override
  String get chatbotQuickHotline => 'Hotline 15446';

  @override
  String get chatbotReplyProducts =>
      'We offer a wide selection of Remas Land products crafted to the highest quality standards—browse all categories and add your favorites directly from the Categories tab!';

  @override
  String get chatbotReplyOffers =>
      'Enjoy weekly offers and value bundles with exclusive savings plus free delivery on eligible orders. Check Categories -> Weekly Offers!';

  @override
  String get chatbotReplyDelivery =>
      'We deliver your orders right to your doorstep with fast shipping and careful packaging. You can also track your orders anytime from My Orders in your profile.';

  @override
  String get chatbotReplyHotline =>
      'You can reach Remas Land Customer Care anytime on hotline 15446 — available 24/7!';

  @override
  String get chatbotReplyDefault =>
      'Thanks for messaging Remas Land Assistant! 😊 Ask me about our products, weekly offers, delivery & orders, or reach us anytime on hotline 15446.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsClearAll => 'Clear all';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptySubtitle =>
      'Updates on your orders, fresh dairy offers, and rewards will appear here.';

  @override
  String get notificationsEmptyUnread =>
      'You\'re all caught up! No unread notifications.';

  @override
  String get notificationsMarkedAllRead => 'All notifications marked as read';

  @override
  String get notificationsCleared => 'All notifications cleared';

  @override
  String get notificationsSelect => 'Select';

  @override
  String get notificationsSelectAll => 'Select all';

  @override
  String notificationsSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get notificationsMarkRead => 'Mark as read';

  @override
  String get notificationsDelete => 'Delete';

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String notificationsMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String notificationsHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String notificationsDaysAgo(int count) {
    return '${count}d ago';
  }
}
