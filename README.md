# Car-code.eg - VIN Decoder App

A Flutter application for decoding Vehicle Identification Numbers (VIN) locally, providing explanations in Arabic and English, with OCR scanning, TTS, PDF export, and Firebase integration.

## Features

- **Local VIN Decoding**: Decode 17-character VINs locally without internet.
- **Check Digit Validation**: Verify VIN validity with built-in check digit calculation.
- **OCR Scanning**: Scan VINs using camera with Google ML Kit.
- **Multi-language Support**: Explanations in Arabic and English.
- **Text-to-Speech**: Hear VIN breakdowns with customizable TTS.
- **PDF Export**: Save and share VIN analysis reports as PDF.
- **User Authentication**: Google Sign-In and Phone OTP via Firebase Auth.
- **Data Persistence**: Local storage with Hive, cloud sync with Firestore.
- **Admin Panel**: Web-based admin dashboard for user and data management.
- **Offline Functionality**: Core features work without internet.
- **Animations and Lottie**: Smooth UI with animations.

## Tech Stack

- **Flutter**: 3.24+ with null-safety
- **Dart**: 3.8.1+
- **Firebase**: Auth, Firestore, Storage, Messaging, Crashlytics, Performance
- **Local DB**: Hive
- **OCR**: Google ML Kit
- **TTS**: Flutter TTS
- **PDF**: PDF package
- **State Management**: Riverpod (for local state if needed)
- **Testing**: Flutter Test, Mockito, Integration Test
- **CI/CD**: GitHub Actions

## Project Structure

```
lib/
├── src/
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── exceptions/
│   │   ├── utils/
│   │   └── services/
│   ├── data/
│   │   ├── models/
│   │   ├── datasources/
│   │   └── repositories/
│   ├── features/
│   │   ├── auth/
│   │   ├── vin_decoder/
│   │   ├── history/
│   │   ├── profile/
│   │   ├── settings/
│   │   └── admin/
│   └── ui/
│       ├── screens/
│       ├── widgets/
│       └── themes/
├── main.dart
test/
admin_panel/
├── lib/
├── test/
```

## Setup Instructions

### Prerequisites

- Flutter 3.24+
- Dart 3.8.1+
- Android Studio or VS Code
- Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/your-repo/carcode_eg.git
cd carcode_eg
```

### 2. Install Dependencies

```bash
flutter pub get
cd admin_panel
flutter pub get
cd ..
```

### 3. Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com/
2. Enable Authentication (Google, Phone)
3. Enable Firestore
4. Enable Storage, Messaging, Crashlytics, Performance
5. For mobile app:
   - Add Android/iOS apps
   - Download google-services.json / GoogleService-Info.plist
   - Place in android/app/ and ios/Runner/
6. For web admin:
   - Add web app
   - Copy firebase config to admin_panel/lib/firebase_options.dart

### 4. Configure Firestore Security Rules

Apply the rules from `firestore_rules.txt` in Firebase Console.

### 5. Local Data

- WMI data: assets/data/wmi.json
- Year codes: assets/data/year_codes.json

### 6. Run the App

```bash
flutter run
```

For admin panel:

```bash
cd admin_panel
flutter run -d web
```

### 7. Testing

```bash
flutter test
cd admin_panel && flutter test
```

### 8. Building

```bash
flutter build apk
flutter build ios
cd admin_panel && flutter build web
```

## Firebase Configuration

### Authentication

- Google Sign-In: Configure SHA keys in Firebase
- Phone OTP: Enabled by default

### Firestore Schema

- `/users/{uid}`: User profile
- `/users/{uid}/decoded_vins/{vin}`: VIN decodings

### Admin Access

- Create admin users in `/admins/{email}` collection
- Login to admin panel with email/password

## API Integration (Optional)

For advanced decoding, integrate with:

- NHTSA API
- CarQuery API
- VINDecoder APIs

Add API keys to environment variables.

## Customization

- **Fonts**: Cairo (Arabic), Inter (English)
- **Colors**: Customize in `lib/src/ui/themes/app_theme.dart`
- **Translations**: Update `assets/translations/ar.json` and `en.json`
- **Lottie Animations**: Add to `assets/lottie/`

## Deployment

### Mobile App

- Android: Upload APK to Google Play
- iOS: Upload to App Store

### Admin Panel

Deploy to Firebase Hosting:

```bash
cd admin_panel
flutter build web
firebase deploy
```

## Contributing

1. Fork the repo
2. Create feature branch
3. Commit changes
4. Push and create PR

## License

MIT License

## Changelog

See [CHANGELOG.md](CHANGELOG.md)

## Support

For issues, open a GitHub issue or contact support@carcode.eg
