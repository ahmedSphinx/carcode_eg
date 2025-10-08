// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'CarCode EG';

  @override
  String get onboardingTitle1 => 'أدخل رقم الهيكل';

  @override
  String get onboardingSubtitle1 => 'اكتب رقم VIN المكوّن من 17 خانة';

  @override
  String get onboardingTitle2 => 'امسح بالكاميرا';

  @override
  String get onboardingSubtitle2 => 'استخدم الماسح لاستخراج VIN بدقة';

  @override
  String get onboardingTitle3 => 'احفظ كملف PDF';

  @override
  String get onboardingSubtitle3 => 'صدّر وشارك تقرير فك الترميز';

  @override
  String get welcome => 'مرحباً بك في CarCode EG';

  @override
  String get startUsing => 'بدء الاستخدام';

  @override
  String get skip => 'تخطي';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signInWithGoogle => 'تسجيل الدخول بجوجل';

  @override
  String get signInWithPhone => 'التسجيل برقم الهاتف';

  @override
  String get signInWithEmail => 'البريد الإلكتروني/كلمة المرور';

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get otp => 'رمز OTP';

  @override
  String get sendOtp => 'إرسال OTP';

  @override
  String get verify => 'تحقق';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get vin => 'VIN';

  @override
  String get enterVin => 'أدخل VIN';

  @override
  String get scanNow => 'مسح الآن';

  @override
  String get voice => 'صوت';

  @override
  String get decode => 'فك';

  @override
  String get hintVin => 'تأكد أن رقم VIN من 17 خانة وبدون الحروف I و O و Q.';

  @override
  String get vinMustBe17Chars => 'يجب أن يكون VIN 17 خانة';

  @override
  String get vinCannotContainIOQ => 'لا يمكن أن يحتوي VIN على I أو O أو Q';

  @override
  String get invalidVinFormat => 'تنسيق VIN غير صالح';

  @override
  String get decoding => 'جاري فك الترميز...';

  @override
  String get results => 'النتائج';

  @override
  String get vehicleInfo => 'معلومات المركبة';

  @override
  String get engine => 'المحرك';

  @override
  String get safety => 'السلامة';

  @override
  String get savePdf => 'حفظ PDF';

  @override
  String get share => 'مشاركة';

  @override
  String get generatePdf => 'إنشاء PDF';

  @override
  String get saved => 'محفوظ';

  @override
  String get saveToHistory => 'حفظ في السجل';

  @override
  String get vinDetails => 'تفاصيل VIN';

  @override
  String get history => 'السجل';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get guide => 'الدليل';

  @override
  String get settings => 'الإعدادات';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get language => 'اللغة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get cropImage => 'قص الصورة لتحسين المسح';

  @override
  String get tips => 'نصائح';

  @override
  String get vinStructure => 'VIN هو بالضبط 17 خانة';

  @override
  String get vinExcludes => 'لا يحتوي على الحروف I و O و Q';

  @override
  String get vinLocation => 'موجود على لوحة القيادة أو باب السائق';

  @override
  String get useScanner => 'استخدم الماسح لنتائج أسرع';

  @override
  String get noRecentSearches => 'لا توجد عمليات بحث حديثة';

  @override
  String get recentSearches => 'عمليات البحث الحديثة';

  @override
  String get pleaseEnterVin => 'يرجى إدخال VIN';

  @override
  String get or => 'أو';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get logoutConfirm => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get scannerComingSoon => 'ميزة الماسح قادمة قريباً';

  @override
  String get voiceComingSoon => 'ميزة الإدخال الصوتي قادمة قريباً';

  @override
  String get noNotifications => 'لا توجد إشعارات';
}
