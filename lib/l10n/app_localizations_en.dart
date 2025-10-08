// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CarCode EG';

  @override
  String get onboardingTitle1 => 'Enter VIN';

  @override
  String get onboardingSubtitle1 => 'Type the 17-character Vehicle Identification Number';

  @override
  String get onboardingTitle2 => 'Scan with Camera';

  @override
  String get onboardingSubtitle2 => 'Use the scanner to accurately extract VIN';

  @override
  String get onboardingTitle3 => 'Save as PDF';

  @override
  String get onboardingSubtitle3 => 'Export and share the decoded report';

  @override
  String get welcome => 'Welcome to CarCode EG';

  @override
  String get startUsing => 'Get Started';

  @override
  String get skip => 'Skip';

  @override
  String get login => 'Login';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInWithPhone => 'Sign in with Phone';

  @override
  String get signInWithEmail => 'Email/Password';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get password => 'Password';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get otp => 'OTP Code';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verify => 'Verify';

  @override
  String get createAccount => 'Create Account';

  @override
  String get vin => 'VIN';

  @override
  String get enterVin => 'Enter VIN';

  @override
  String get scanNow => 'Scan Now';

  @override
  String get voice => 'Voice';

  @override
  String get decode => 'Decode';

  @override
  String get hintVin => 'Make sure VIN has 17 characters and excludes I, O, Q.';

  @override
  String get vinMustBe17Chars => 'VIN must be 17 characters';

  @override
  String get vinCannotContainIOQ => 'VIN cannot contain I, O, or Q';

  @override
  String get invalidVinFormat => 'Invalid VIN format';

  @override
  String get decoding => 'Decoding...';

  @override
  String get results => 'Results';

  @override
  String get vehicleInfo => 'Vehicle Info';

  @override
  String get engine => 'Engine';

  @override
  String get safety => 'Safety';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get share => 'Share';

  @override
  String get generatePdf => 'Generate PDF';

  @override
  String get saved => 'Saved';

  @override
  String get saveToHistory => 'Save to History';

  @override
  String get vinDetails => 'VIN Details';

  @override
  String get history => 'History';

  @override
  String get profile => 'Profile';

  @override
  String get guide => 'Guide';

  @override
  String get settings => 'Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get logout => 'Logout';

  @override
  String get cropImage => 'Crop Image for better scan';

  @override
  String get tips => 'Tips';

  @override
  String get vinStructure => 'VIN is exactly 17 characters';

  @override
  String get vinExcludes => 'Does not contain letters I, O, Q';

  @override
  String get vinLocation => 'Found on dashboard or driver\'s door';

  @override
  String get useScanner => 'Use scanner for faster results';

  @override
  String get noRecentSearches => 'No recent searches';

  @override
  String get recentSearches => 'Recent Searches';

  @override
  String get pleaseEnterVin => 'Please enter VIN';

  @override
  String get or => 'OR';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get scannerComingSoon => 'Scanner feature coming soon';

  @override
  String get voiceComingSoon => 'Voice input feature coming soon';

  @override
  String get noNotifications => 'No notifications';
}
