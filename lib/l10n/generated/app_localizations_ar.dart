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
  String get foundationReadyTitle => 'أساس مشروع ريماس لاند جاهز';

  @override
  String get foundationReadySubtitle =>
      'تم تأسيس المعمارية والوضع الفاتح والداكن وتعدد اللغات والراوتر والربط الأساسي وجاهزين لتنفيذ الشاشات.';

  @override
  String get toggleTheme => 'تغيير المظهر';

  @override
  String get toggleLanguage => 'تغيير اللغة';
}
