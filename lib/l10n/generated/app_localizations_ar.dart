// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ريماس لاند';

  @override
  String get splashTagline => 'متتنسيش';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonLoading => 'جاري التحميل...';

  @override
  String get commonOk => 'حسناً';

  @override
  String get commonCurrency => 'ج.م';

  @override
  String get commonAdd => '+ أضف';

  @override
  String get commonViewAll => 'عرض الكل';

  @override
  String get commonMore => 'المزيد';

  @override
  String get commonNotifications => 'الإشعارات';

  @override
  String get commonFilter => 'تصفية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCategories => 'الأقسام';

  @override
  String get navCart => 'السلة';

  @override
  String get navChatbot => 'مساعد آلي';

  @override
  String get navWishlist => 'المفضلة';

  @override
  String get navProfile => 'حسابي';

  @override
  String get themeLight => 'الوضع الفاتح';

  @override
  String get themeDark => 'الوضع الداكن';

  @override
  String get themeSystem => 'تلقائي (النظام)';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.';

  @override
  String get errorTimeout => 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.';

  @override
  String get errorUnauthorized =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorForbidden => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get errorNotFound => 'المحتوى المطلوب غير موجود.';

  @override
  String get errorRateLimit =>
      'عدد الطلبات كبير جداً. يرجى الانتظار قليلاً والمحاولة مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ في الخادم. يرجى المحاولة لاحقاً.';

  @override
  String get errorValidation =>
      'يرجى مراجعة البيانات المدخلة والمحاولة مرة أخرى.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get errorTitleNetwork => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorTitleTimeout => 'انتهت مهلة الاتصال';

  @override
  String get errorTitleUnauthorized => 'انتهت صلاحية الجلسة';

  @override
  String get errorTitleServer => 'الخدمة غير متاحة مؤقتاً';

  @override
  String get errorTitleNotFound => 'غير موجود';

  @override
  String get errorTitleRateLimit => 'طلبات كثيرة جداً';

  @override
  String get errorTitleGeneral => 'حدث خطأ غير متوقع';

  @override
  String get validationRequired => 'هذا الحقل مطلوب';

  @override
  String get validationInvalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get validationInvalidPhone => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String get validationInvalidEmailOrPhone =>
      'يرجى إدخال بريد إلكتروني أو رقم هاتف صحيح';

  @override
  String validationPasswordTooShort(int minLength) {
    return 'يجب أن تكون كلمة المرور $minLength أحرف على الأقل';
  }

  @override
  String get validationPasswordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authWelcomeBack => 'مرحباً بعودتك!';

  @override
  String get authSignInSubtitle => 'سجّل الدخول إلى حسابك';

  @override
  String get authEmailOrPhoneHint => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get authPasswordHint => 'كلمة المرور';

  @override
  String get authRememberMe => 'تذكرني';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authOrContinueWith => 'أو المتابعة باستخدام';

  @override
  String get authDontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authTogglePasswordVisibility => 'إظهار أو إخفاء كلمة المرور';

  @override
  String get authContinueWithGoogle => 'المتابعة باستخدام جوجل';

  @override
  String get authContinueWithApple => 'المتابعة باستخدام أبل';

  @override
  String get authContinueWithFacebook => 'المتابعة باستخدام فيسبوك';

  @override
  String get homeSearchHint => 'ابحث عن منتجات ريماس لاند...';

  @override
  String get homeNaturalBadge => 'طبيعي 100%';

  @override
  String get homeHeroTitle => 'ريماس لاند...ده الطبيعي';

  @override
  String get homeHeroSubtitle => 'منتجات ألبان نقية وصحية بأعلى معايير الجودة';

  @override
  String get homeShopNow => 'تسوق الآن';

  @override
  String get homeQaFreshDaily => 'طازج يومياً';

  @override
  String get homeQaWeeklyOffers => 'عروض الأسبوع';

  @override
  String get homeQaBestSellers => 'الأكثر طلباً';

  @override
  String get homeQaValueBoxes => 'كرتون التوفير';

  @override
  String get homeCategoriesTitle => 'أقسام المنتجات';

  @override
  String get homeDeliveryBadge => 'توصيل مبرد';

  @override
  String get homeDeliveryTitle => 'توصيل سريع ومبرد';

  @override
  String get homeDeliverySubtitle => 'من مصانعنا لباب بيتك طازجاً';

  @override
  String get homeFeaturedTitle => 'منتجات ريماس لاند المميزة';

  @override
  String homeAddedToCart(String productName) {
    return 'تمت إضافة $productName إلى السلة';
  }

  @override
  String get badgeFresh => 'طازج';

  @override
  String get badgeBaladi => 'بلدي 100%';

  @override
  String badgeSaveAmount(int amount) {
    return 'وفر $amount ج.م';
  }

  @override
  String get categoriesSearchHint => 'ابحث عن منتجات ريماس لاند...';

  @override
  String get categoriesHeroCta => 'اكتشف العروض الحصرية';

  @override
  String get categoriesAllTitle => 'جميع الأقسام';

  @override
  String categoriesMainCount(int count) {
    return '$count أقسام رئيسية';
  }

  @override
  String categoriesProductCount(int count) {
    return '$count منتج';
  }

  @override
  String categoriesBundleCount(int count) {
    return '$count باقات';
  }

  @override
  String get categoriesBrowse => 'تصفح القسم';

  @override
  String get categoriesEmptySearch => 'لا توجد أقسام مطابقة لبحثك';

  @override
  String get catFreshMilkTitle => 'الحليب الطازج';

  @override
  String get catFreshMilkSub => 'كامل الدسم، معقم، منكه';

  @override
  String get catCheeseTitle => 'الأجبان الفاخرة';

  @override
  String get catCheeseSub => 'براميلي، فيتا، موتزاريلا';

  @override
  String get catYogurtTitle => 'الزبادي والرايب';

  @override
  String get catYogurtSub => 'يوناني، طبيعي، رايب هاضم';

  @override
  String get catCreamButterTitle => 'القشطة والزبدة';

  @override
  String get catCreamButterSub => 'زبدة فلاحي، سمن بلدي نقية';

  @override
  String get catJuicesTitle => 'العصائر والكوكتيل';

  @override
  String get catJuicesSub => 'عصائر طبيعية، حليب بالفواكه';

  @override
  String get catSavingsTitle => 'بوكسات التوفير';

  @override
  String get catSavingsSub => 'عروض التوفير للبيت المصري';

  @override
  String get prodFullCreamMilk => 'حليب كامل الدسم';

  @override
  String get prodFullCreamMilkSub => 'عبوة 1 لتر طبيعي';

  @override
  String get prodPremiumFeta => 'جبنة فيتا فاخرة';

  @override
  String get prodPremiumFetaSub => '500 جم طبيعية';

  @override
  String get prodFarmButter => 'زبدة فلاحي نقية';

  @override
  String get prodFarmButterSub => 'وزن 1 كجم صافي';

  @override
  String get prodBaladiCream => 'قشطة حليب بلدي';

  @override
  String get prodBaladiCreamSub => '250 جم فاخرة';

  @override
  String get cartClear => 'تفريغ';

  @override
  String cartItemsCount(int count) {
    return '$count منتجات';
  }

  @override
  String cartSingleItemCount(int count) {
    return '$count منتج';
  }

  @override
  String get cartFreeShippingQualified => 'الشحن المجاني مفعّل!';

  @override
  String get cartFreeShippingAlmost => 'شحن مجاني مؤهل!';

  @override
  String cartAddMoreForFree(int amount) {
    return 'أضف $amount ج.م للإعفاء';
  }

  @override
  String get cartFreeShippingHint =>
      'متبقي قليل جداً! وفر 20 ج.م واحصل على توصيل سريع مجاني لباب البيت';

  @override
  String get cartFreeShippingUnlockedHint =>
      'رائع! حصلت على توصيل سريع ومبرد مجاني لباب البيت';

  @override
  String cartSelectedByCategory(int count) {
    return 'المنتجات المختارة حسب القسم ($count)';
  }

  @override
  String get cartSectionMilk => 'قسم الحليب والألبان الطازجة';

  @override
  String get cartSectionCheese => 'قسم الأجبان الطبيعية';

  @override
  String get cartSectionButter => 'قسم الزبدة والقشطة البلدي';

  @override
  String cartUnitPrice(int price) {
    return '($price ج.م / عبوة)';
  }

  @override
  String get cartTotal => 'الإجمالي';

  @override
  String get cartProceedToCheckout => 'إتمام الطلب';

  @override
  String get cartEmptyTitle => 'سلة المشتريات فارغة';

  @override
  String get cartEmptySubtitle => 'أضف منتجات ريماس لاند لتبدأ طلبك.';

  @override
  String get cartBrowseProducts => 'تصفح المنتجات';

  @override
  String get cartRemoveItem => 'حذف المنتج';

  @override
  String get cartIncreaseQty => 'زيادة الكمية';

  @override
  String get cartDecreaseQty => 'تقليل الكمية';

  @override
  String get cartMilkName => 'حليب ريماس لاند كامل الدسم';

  @override
  String get cartMilkSub => 'عبوة عائلية • 1 لتر';

  @override
  String get cartFetaName => 'جبنة فيتا طبيعية فاخرة';

  @override
  String get cartFetaSub => 'قليلة الملح • 500 جم';

  @override
  String get cartButterName => 'زبدة فلاحي طبيعية نقية';

  @override
  String get cartButterSub => 'قشطة جاموسي • 1 كجم';

  @override
  String get wishlistMoveAllToCart => 'نقل الكل للسلة';

  @override
  String get wishlistMovedAllToCart => 'تم نقل كل المنتجات المفضلة للسلة';

  @override
  String get wishlistPriceAlertTitle => 'تنبيه فوري بالأسعار';

  @override
  String get wishlistPriceAlertSub =>
      'سنرسل لك إشعاراً فور تطبيق عروض جديدة على أطعمتك المفضلة';

  @override
  String get wishlistFilterAll => 'الكل';

  @override
  String get wishlistFilterCheese => 'أجبان';

  @override
  String get wishlistFilterMilkCream => 'حليب وقشطة';

  @override
  String get wishlistFilterOffers => 'عروض';

  @override
  String get wishlistAddToCart => 'أضف للسلة';

  @override
  String get wishlistRemove => 'إزالة من المفضلة';

  @override
  String get wishlistEmptyTitle => 'قائمة المفضلة فارغة';

  @override
  String get wishlistEmptySubtitle =>
      'احفظ منتجاتك المفضلة هنا لطلبها بسرعة في أي وقت.';

  @override
  String get wishlistInStock => 'متوفر بالمخزون';

  @override
  String get wishlistLimitedStock => 'الكمية محدودة';

  @override
  String get wishlistReadyToShip => 'جاهز للشحن الفوري';

  @override
  String get wishlistMostPopular => 'الأكثر طلباً';

  @override
  String get wishlistFreshToday => 'طازج اليوم';

  @override
  String get wishlistBaramiliName => 'جبنة براميلي فلفل بلدي';

  @override
  String get wishlistBaramiliSub => 'وزن 500 جم';

  @override
  String get wishlistBaramiliNote => 'توصيل مبرد خلال 60 دقيقة';

  @override
  String get wishlistMilkName => 'حليب طبيعي مبستر 100%';

  @override
  String get wishlistMilkSub => 'حجم 1 لتر كامل الدسم';

  @override
  String get wishlistMilkNote => 'خالي من المواد الحافظة';

  @override
  String get wishlistGheeName => 'سمن بلدي فلاحي نقي';

  @override
  String get wishlistGheeSub => 'برطمان زجاجي 900 جم';

  @override
  String get wishlistGheeNote => 'طعم ورائحة فلاحي أصيلة';

  @override
  String get wishlistYogurtName => 'زبادي طبيعي - باقة 6 عبوات';

  @override
  String get wishlistYogurtSub => '6 × 105 جم كامل الدسم';

  @override
  String get wishlistYogurtNote => 'غني بالبروبيوتيك الطبيعي';

  @override
  String get wishlistCreamName => 'قشطة حليب بلدي فاخر';

  @override
  String get wishlistCreamSub => 'علبة طازجة 250 جم';

  @override
  String get wishlistCreamNote => 'دسم طبيعي نقي 100%';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get foundationReadyTitle => 'أساس مشروع ريماس لاند جاهز';

  @override
  String get foundationReadySubtitle =>
      'تم تأسيس المعمارية والوضع الفاتح والداكن وتعدد اللغات والراوتر والربط الأساسي وجاهزين لتنفيذ الشاشات.';

  @override
  String get toggleTheme => 'تغيير المظهر';

  @override
  String get toggleLanguage => 'تغيير اللغة';

  @override
  String get paymentTitle => 'الدفع وإتمام الطلب';

  @override
  String get paymentSecureSubtitle => 'عملية دفع آمنة ومشفرة';

  @override
  String get paymentStepCart => 'السلة';

  @override
  String get paymentStepPay => 'الدفع';

  @override
  String get paymentStepConfirm => 'التأكيد';

  @override
  String get paymentDeliveryAddress => 'عنوان التوصيل';

  @override
  String get paymentChange => 'تغيير';

  @override
  String get paymentDefaultBadge => 'افتراضي';

  @override
  String get paymentMethodTitle => 'طريقة الدفع';

  @override
  String get paymentMethodHint => 'اختر الطريقة المفضلة';

  @override
  String get paymentCardTitle => 'البطاقة البنكية';

  @override
  String get paymentCardSubtitle => 'فيزا، ماستركارد، وميزة الوطنية';

  @override
  String get paymentCardBrand => 'REMAS PAY';

  @override
  String get paymentCardGoldLabel => 'بطاقة ريماس الذهبية';

  @override
  String get paymentCardExpires => 'تنتهي في';

  @override
  String get paymentCardHolder => 'حامل البطاقة';

  @override
  String get paymentCardCvvHint => 'CVV مطلوب عند التأكيد';

  @override
  String get paymentCardUseAnother => 'استخدام بطاقة أخرى جديدة';

  @override
  String get paymentWalletTitle => 'المحافظ الإلكترونية';

  @override
  String get paymentWalletBadge => 'سريع';

  @override
  String get paymentWalletSubtitle =>
      'فودافون كاش، أورنج، اتصالات، المحفظة الذكية';

  @override
  String get paymentCodTitle => 'الدفع نقداً عند الاستلام';

  @override
  String get paymentCodSubtitle => 'سدد لمندوب ريماس لاند بعد فحص المنتجات';

  @override
  String paymentOrderedItems(int count) {
    return 'الأصناف المطلوبة ($count)';
  }

  @override
  String get paymentViewDetails => 'عرض التفاصيل';

  @override
  String get paymentBillDetails => 'تفاصيل الفاتورة';

  @override
  String paymentSubtotalLabel(int count) {
    return 'المجموع الفرعي ($count منتجات طازجة)';
  }

  @override
  String get paymentChilledDelivery => 'خدمة التوصيل المبرد';

  @override
  String get paymentSpecialOffer => 'عرض خاص';

  @override
  String get paymentFree => 'مجاناً';

  @override
  String get paymentVatLabel => 'ضريبة القيمة المضافة (14%)';

  @override
  String get paymentVatIncluded => 'مشمولة بالسعر';

  @override
  String get paymentCouponTitle => 'كوبون الخصم';

  @override
  String get paymentCouponActiveHint => 'كوبون ترحيبي نشط';

  @override
  String get paymentCouponPlaceholder => 'أدخل الكود (مثل REMAS10)';

  @override
  String get paymentCouponApply => 'تطبيق';

  @override
  String paymentCouponAppliedTitle(String code) {
    return 'تم تفعيل كود الخصم ($code) بنجاح!';
  }

  @override
  String get paymentCouponAppliedSub => 'خصم ترحيبي على إجمالي طلب الألبان';

  @override
  String get paymentAmountDue => 'المبلغ المستحق للدفع';

  @override
  String get paymentGrandTotal => 'المجموع الإجمالي';

  @override
  String get paymentAllInclusive => 'شامل الضريبة وكافة المصاريف';

  @override
  String get paymentTrustEncryption => 'حماية بيانات 256-bit';

  @override
  String get paymentTrustQuality => 'ضمان جودة الألبان';

  @override
  String get paymentTrustSupport => 'دعم فوري';

  @override
  String get paymentConfirmCta => 'تأكيد الطلب والدفع';

  @override
  String get paymentTermsNote =>
      'بالضغط على \"تأكيد الطلب والدفع\"، فإنك توافق على شروط الخدمة وسياسة الاسترجاع الخاصة بريماس لاند.';

  @override
  String get paymentEditAddressTitle => 'تعديل عنوان التوصيل';

  @override
  String get paymentAddressLabelField => 'اسم العنوان (مثل المنزل، العمل)';

  @override
  String get paymentAddressLineField => 'العنوان بالتفصيل';

  @override
  String get paymentSaveAddress => 'حفظ العنوان';

  @override
  String get orderSuccessAppBarTitle => 'تأكيد الطلب';

  @override
  String get orderSuccessReceivedBadge => 'تم استلام وتأكيد الطلب';

  @override
  String get orderSuccessHeadline => 'تم تأكيد طلبك بنجاح!';

  @override
  String get orderSuccessSubtitle =>
      'شكراً لثقتك بريماس لاند. جاري إعداد وتجهيز منتجات الألبان الطازجة بعناية لتصلكم بأعلى معايير الجودة والسلامة.';

  @override
  String get orderSuccessOrderNumberLabel => 'رقم الطلب الخاص بك';

  @override
  String get orderSuccessCopy => 'نسخ';

  @override
  String get orderSuccessCopied => 'تم نسخ رقم الطلب';

  @override
  String get orderSuccessDeliveryTime => 'وقت التوصيل';

  @override
  String orderSuccessTodayEta(String eta) {
    return 'اليوم ($eta)';
  }

  @override
  String get orderSuccessPaymentStatus => 'حالة الدفع';

  @override
  String get orderSuccessPaid => 'مدفوع';

  @override
  String get orderSuccessCashOnDelivery => 'عند الاستلام';

  @override
  String get orderSuccessTrackingTitle => 'مراحل التوصيل السريع';

  @override
  String get orderSuccessTrackingSub => 'من الفرع لباب بيتك';

  @override
  String get orderSuccessStagePlaced => 'تأكيد الطلب';

  @override
  String get orderSuccessStagePreparing => 'التجهيز والتبريد';

  @override
  String get orderSuccessStageOnWay => 'في الطريق';

  @override
  String get orderSuccessStageDelivered => 'الاستلام';

  @override
  String orderSuccessItemsTitle(int count) {
    return 'المنتجات المطلوبة ($count)';
  }

  @override
  String get orderSuccessFreshBadge => 'طازجة 100%';

  @override
  String orderSuccessQty(int count) {
    return 'الكمية: $count';
  }

  @override
  String get orderSuccessItemsValue => 'قيمة المنتجات';

  @override
  String get orderSuccessDeliveryFeeLabel => 'رسوم التوصيل السريع المبرد';

  @override
  String get orderSuccessFreePromo => 'مجاني (عرض ريماس)';

  @override
  String get orderSuccessDiscountLabel => 'خصم الكوبون';

  @override
  String get orderSuccessTotalPaid => 'الإجمالي المدفوع';

  @override
  String get orderSuccessTotalDue => 'الإجمالي عند الاستلام';

  @override
  String get orderSuccessDeliveryDetails => 'تفاصيل عنوان التوصيل';

  @override
  String get orderSuccessChilledNote =>
      'يتم نقل الطلب داخل سيارة مجهزة بنظام تبريد مستمر.';

  @override
  String get orderSuccessTrackCta => 'تتبع حالة الطلب لحظياً';

  @override
  String get orderSuccessReturnHome => 'العودة للرئيسية وتسوق المزيد';

  @override
  String get orderSuccessDownloadInvoice => 'تحميل الفاتورة الإلكترونية (PDF)';

  @override
  String orderSuccessInvoiceReady(String orderId) {
    return 'تم تجهيز الفاتورة الإلكترونية للطلب #$orderId';
  }

  @override
  String get orderSuccessNeedHelp => 'هل تحتاج لمساعدة في طلبك؟ ';

  @override
  String get orderSuccessCustomerCare => 'خدمة عملاء ريماس لاند';

  @override
  String get profileOrdersStat => 'الطلبات';

  @override
  String get profileWishlistStat => 'المفضلة';

  @override
  String get profilePointsStat => 'النقاط';

  @override
  String get profileAccountSection => 'الحساب';

  @override
  String get profileAccountDetails => 'بيانات الحساب';

  @override
  String get profileAddressLabel => 'العنوان';

  @override
  String get profileGenderLabel => 'النوع';

  @override
  String get profileGenderMale => 'ذكر';

  @override
  String get profileGenderFemale => 'أنثى';

  @override
  String get profileGenderPreferNotToSay => 'أفضل عدم التحديد';

  @override
  String get profileNationalityLabel => 'الجنسية';

  @override
  String get profileNationalityHint => 'اختر البلد / الجنسية';

  @override
  String get profileBirthDateLabel => 'تاريخ الميلاد';

  @override
  String get profileBirthDateHint => 'اختر تاريخ الميلاد';

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get profileDeliveryAddresses => 'عناوين التوصيل';

  @override
  String get profilePaymentMethods => 'طرق الدفع';

  @override
  String get profilePreferencesSection => 'التفضيلات';

  @override
  String get profileDarkMode => 'الوضع الداكن';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileCurrentLanguage => 'العربية';

  @override
  String get profileHelpSupport => 'المساعدة والدعم';

  @override
  String get profileDeleteAccount => 'حذف الحساب';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileEditTitle => 'تعديل الحساب';

  @override
  String get profileNameLabel => 'الاسم الكامل';

  @override
  String get profilePhoneLabel => 'رقم الهاتف';

  @override
  String get profileEmailLabel => 'البريد الإلكتروني';

  @override
  String get profileSave => 'حفظ التغييرات';

  @override
  String get profileUpdated => 'تم تحديث البيانات بنجاح';

  @override
  String get profileLogoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get profileLogoutConfirmBody =>
      'هل أنت متأكد أنك تريد تسجيل الخروج من حساب ريماس لاند؟';

  @override
  String get profileDeleteConfirmTitle => 'حذف الحساب؟';

  @override
  String get profileDeleteConfirmBody =>
      'سيتم إغلاق جلستك الحالية وحذف بيانات الحساب. هل تريد المتابعة؟';

  @override
  String get profileCancel => 'إلغاء';

  @override
  String get profileNoOrdersYet => 'لم تقم بإجراء أي طلبات بعد.';

  @override
  String get profileSavedCardsTitle => 'طرق الدفع المحفوظة';

  @override
  String get profileSupportPhone => 'الخط الساخن: 15446 • على مدار 24 ساعة';

  @override
  String wishlistAddedFeedback(String productName) {
    return 'تمت إضافة \"$productName\" للمفضلة';
  }

  @override
  String wishlistRemovedFeedback(String productName) {
    return 'تمت إزالة \"$productName\" من المفضلة';
  }

  @override
  String get categoryAllProductsTitle => 'كل منتجات الألبان';

  @override
  String get categoryOffersTitle => 'عروض الأسبوع';

  @override
  String get categorySearchProductsHint => 'ابحث داخل هذا القسم...';

  @override
  String get categoryToggleWishlist => 'إضافة أو إزالة من المفضلة';

  @override
  String get authCreateAccountTitle => 'إنشاء حساب جديد';

  @override
  String get authCreateAccountSubtitle =>
      'انضم إلى ريماس لاند لأجود منتجات الألبان';

  @override
  String get authFullNameHint => 'الاسم الكامل';

  @override
  String get authFirstNameHint => 'الاسم الأول';

  @override
  String get authLastNameHint => 'الاسم الثاني';

  @override
  String get authEmailHint => 'البريد الإلكتروني';

  @override
  String get authPhoneHint => 'رقم الهاتف';

  @override
  String get authPhoneOptionalHint => 'رقم الهاتف (اختياري)';

  @override
  String get authBirthDateHint => 'تاريخ الميلاد';

  @override
  String get authNationalityHint => 'الجنسية';

  @override
  String get authSelectCountryTitle => 'اختر البلد / الجنسية';

  @override
  String get authSearchCountryHint => 'ابحث عن البلد...';

  @override
  String get authNoCountryFound => 'لا توجد نتائج مطابقة';

  @override
  String get authGenderLabel => 'النوع';

  @override
  String get authGenderMale => 'ذكر';

  @override
  String get authGenderFemale => 'أنثى';

  @override
  String get authGenderPreferNotToSay => 'أفضل عدم التحديد';

  @override
  String get authMustSelectGender => 'يرجى اختيار النوع أولاً';

  @override
  String get authConfirmPasswordHint => 'تأكيد كلمة المرور';

  @override
  String get authCreateAccountCta => 'إنشاء الحساب';

  @override
  String get authAccountCreatedSuccess =>
      'تم إنشاء الحساب بنجاح! يمكنك تسجيل الدخول الآن';

  @override
  String get authAlreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authAgreeTerms =>
      'أوافق على شروط الخدمة وسياسة الخصوصية الخاصة بريماس لاند';

  @override
  String get authMustAcceptTerms =>
      'يرجى الموافقة على الشروط وسياسة الخصوصية أولاً';

  @override
  String get authForgotTitle => 'نسيت كلمة المرور؟';

  @override
  String get authForgotSubtitle =>
      'أدخل بريدك الإلكتروني أو رقم هاتفك لاستلام كود تحقق من 6 أرقام';

  @override
  String get authSendResetCode => 'إرسال كود التحقق';

  @override
  String get authResetStepTitle => 'تعيين كلمة مرور جديدة';

  @override
  String get authResetStepSubtitle =>
      'أدخل كود التحقق واختر كلمة مرور جديدة لحسابك';

  @override
  String get authVerificationCodeHint => 'كود التحقق (6 أرقام)';

  @override
  String get authNewPasswordHint => 'كلمة المرور الجديدة';

  @override
  String get authResetPasswordCta => 'تحديث كلمة المرور';

  @override
  String authDemoCodeBanner(String code) {
    return 'كود التحقق الخاص بك: $code';
  }

  @override
  String get authPasswordResetSuccess =>
      'تم تحديث كلمة المرور بنجاح! يمكنك تسجيل الدخول الآن.';

  @override
  String get authBackToLogin => 'العودة لتسجيل الدخول';

  @override
  String get authChangeIdentifier => 'استخدام بريد أو هاتف آخر';

  @override
  String get profileAddPhoto => 'إضافة صورة';

  @override
  String get profileViewPhoto => 'عرض الصورة';

  @override
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileRemovePhoto => 'حذف الصورة';

  @override
  String get profilePickGallery => 'اختيار من المعرض';

  @override
  String get profilePickCamera => 'التقاط بالكاميرا';

  @override
  String get profilePhotoUpdated => 'تم تحديث الصورة الشخصية بنجاح';

  @override
  String get profilePhotoRemoved => 'تم حذف الصورة الشخصية';

  @override
  String get profilePhotoPickFailed => 'تعذّر تحميل الصورة، حاول مرة أخرى';

  @override
  String get productDetailsAboutTitle => 'عن هذا المنتج';

  @override
  String get productDetailsGuaranteeChilled => 'توصيل مبرد 60 د';

  @override
  String get productDetailsGuaranteeNatural => 'طبيعي 100%';

  @override
  String get productDetailsGuaranteeFarm => 'طازج يومياً';

  @override
  String get productDetailsRelatedTitle => 'منتجات مشابهة قد تعجبك';

  @override
  String productDetailsInCartCount(int count) {
    return '$count في السلة';
  }

  @override
  String get productDetailsAddToCart => 'أضف للسلة';

  @override
  String get productDetailsQuantity => 'الكمية';

  @override
  String productDetailsReviewsCount(int count) {
    return '($count تقييم)';
  }

  @override
  String productDetailsAddedQty(int count, String productName) {
    return 'تمت إضافة $count × $productName إلى السلة';
  }

  @override
  String get categoriesFilterSheetTitle => 'تصفية وترتيب الأقسام';

  @override
  String get categoriesFilterTypeLabel => 'نوع القسم';

  @override
  String get categoriesFilterAll => 'الكل';

  @override
  String get categoriesFilterDairy => 'ألبان وأجبان';

  @override
  String get categoriesFilterOffers => 'العروض والبوكسات';

  @override
  String get categoriesFilterDrinks => 'عصائر ومشروبات';

  @override
  String get categoriesSortLabel => 'ترتيب حسب';

  @override
  String get categoriesSortFeatured => 'الافتراضي';

  @override
  String get categoriesSortMostProducts => 'الأكثر منتجات';

  @override
  String get categoriesSortFewestProducts => 'الأقل منتجات';

  @override
  String get categoriesSortAlphabetical => 'أبجدياً';

  @override
  String get categoriesFilterApply => 'تطبيق الفلتر';

  @override
  String get categoriesFilterReset => 'إعادة تعيين';

  @override
  String get chatbotTitle => 'مساعد ريماس لاند';

  @override
  String get chatbotOnlineStatus => 'متصل الآن • جاهز لمساعدتك';

  @override
  String get chatbotWelcomeMessage =>
      'أهلاً بك في ريماس لاند! 👋\nأنا مساعدك الذكي، جاهز أساعدك في أي استفسار عن منتجاتنا، عروض الأسبوع، التوصيل، أو متابعة طلباتك.';

  @override
  String get chatbotInputHint => 'اكتب رسالتك هنا...';

  @override
  String get chatbotSendTooltip => 'إرسال';

  @override
  String get chatbotClearTooltip => 'محادثة جديدة';

  @override
  String get chatbotQuickProducts => 'منتجاتنا';

  @override
  String get chatbotQuickOffers => 'عروض الأسبوع';

  @override
  String get chatbotQuickDelivery => 'التوصيل والطلبات';

  @override
  String get chatbotQuickHotline => 'الخط الساخن 15446';

  @override
  String get chatbotReplyProducts =>
      'عندنا تشكيلة متنوعة من منتجات ريماس لاند بأعلى معايير الجودة — تقدر تتصفح كل الأقسام وتضيف اللي يعجبك للسلة بسهولة من تبويب الأقسام.';

  @override
  String get chatbotReplyOffers =>
      'تقدر تستفيد من عروض الأسبوع وباقات التوفير بخصومات حصرية وتوصيل مجاني على الطلبات المؤهلة. افتح تبويب الأقسام ← عروض الأسبوع!';

  @override
  String get chatbotReplyDelivery =>
      'بنوصل طلباتك بأسرع وقت لباب البيت وبأعلى عناية بالتغليف، وتقدر تتابع حالة طلبك في أي وقت من قائمة «طلباتي» في حسابك.';

  @override
  String get chatbotReplyHotline =>
      'تقدر تتواصل مع خدمة عملاء ريماس لاند في أي وقت على الخط الساخن 15446 — متاحين لخدمتك على مدار 24 ساعة!';

  @override
  String get chatbotReplyDefault =>
      'شكراً لتواصلك مع مساعد ريماس لاند! 😊 تقدر تسألني عن منتجاتنا، عروض الأسبوع، التوصيل والطلبات، أو تتواصل معنا مباشرة على الخط الساخن 15446.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsFilterAll => 'الكل';

  @override
  String get notificationsFilterUnread => 'غير مقروءة';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsClearAll => 'مسح الكل';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات حالياً';

  @override
  String get notificationsEmptySubtitle =>
      'هتظهر هنا تحديثات طلباتك، عروض الأسبوع الطازجة، ومكافآت النقاط.';

  @override
  String get notificationsEmptyUnread => 'رائع! قرأت كل الإشعارات الجديدة.';

  @override
  String get notificationsMarkedAllRead => 'تم تحديد كل الإشعارات كمقروءة';

  @override
  String get notificationsCleared => 'تم مسح كل الإشعارات';

  @override
  String get notificationsSelect => 'تحديد';

  @override
  String get notificationsSelectAll => 'تحديد الكل';

  @override
  String notificationsSelectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get notificationsMarkRead => 'تحديد كمقروء';

  @override
  String get notificationsDelete => 'حذف';

  @override
  String get notificationsJustNow => 'الآن';

  @override
  String notificationsMinutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String notificationsHoursAgo(int count) {
    return 'منذ $count س';
  }

  @override
  String notificationsDaysAgo(int count) {
    return 'منذ $count ي';
  }
}
