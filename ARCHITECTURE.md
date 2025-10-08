# CarCode EG - Architecture Documentation

## Overview
CarCode EG follows **Clean Architecture** principles with **BLoC** state management pattern, ensuring separation of concerns, testability, and scalability.

---

## Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│  ┌────────────┐  ┌────────────┐  ┌────────────────────────┐ │
│  │  Screens   │  │  Widgets   │  │  BLoC (State Mgmt)     │ │
│  └────────────┘  └────────────┘  └────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                       Domain Layer                           │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Repositories (Business Logic Orchestration)           │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                        Data Layer                            │
│  ┌────────────┐  ┌────────────┐  ┌────────────────────────┐ │
│  │  Services  │  │   Models   │  │  Data Sources          │ │
│  │  (API,     │  │  (Entities)│  │  (Firebase, Hive, etc) │ │
│  │   Auth,    │  │            │  │                        │ │
│  │   etc)     │  │            │  │                        │ │
│  └────────────┘  └────────────┘  └────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

---

## Directory Structure

```
lib/
├── main.dart                    # App entry point, Firebase init, BLoC providers
├── config/
│   └── router.dart              # GoRouter configuration, routes, guards
├── core/
│   ├── constants/
│   │   ├── app_colors.dart      # Material 3 color schemes
│   │   └── app_themes.dart      # Light/Dark themes
│   ├── errors/
│   │   └── failures.dart        # Failure hierarchy for error handling
│   └── utils/
│       ├── validators.dart      # VIN, email, phone validation
│       └── logger.dart          # Logging utility
├── models/
│   ├── user_model.dart          # User entity
│   ├── vin_data_model.dart      # VIN decode result entity
│   ├── settings_model.dart      # App settings entity
│   └── history_item_model.dart  # History item entity
├── services/
│   ├── api_service.dart         # NHTSA API integration
│   ├── auth_service.dart        # Firebase Auth wrapper
│   ├── firestore_service.dart   # Firestore operations
│   ├── hive_service.dart        # Local cache (Hive)
│   ├── settings_service.dart    # SharedPreferences wrapper
│   └── pdf_service.dart         # PDF generation
├── repositories/
│   ├── auth_repository.dart     # Auth business logic
│   ├── vin_repository.dart      # VIN decode business logic
│   ├── history_repository.dart  # History management
│   ├── settings_repository.dart # Settings management
│   └── profile_repository.dart  # Profile management
├── blocs/
│   ├── app/                     # App-level state (theme, locale)
│   │   ├── app_bloc.dart
│   │   ├── app_event.dart
│   │   └── app_state.dart
│   ├── auth/                    # Authentication state
│   │   ├── auth_bloc.dart
│   │   ├── auth_event.dart
│   │   └── auth_state.dart
│   ├── vin/                     # VIN decode state
│   │   ├── vin_bloc.dart
│   │   ├── vin_event.dart
│   │   └── vin_state.dart
│   ├── history/                 # History state
│   │   ├── history_bloc.dart
│   │   ├── history_event.dart
│   │   └── history_state.dart
│   ├── settings/                # Settings state
│   │   ├── settings_bloc.dart
│   │   ├── settings_event.dart
│   │   └── settings_state.dart
│   └── profile/                 # Profile state
│       ├── profile_bloc.dart
│       ├── profile_event.dart
│       └── profile_state.dart
├── screens/
│   ├── onboarding/
│   │   └── onboarding_screen.dart
│   ├── auth/
│   │   └── login_screen.dart
│   ├── home/
│   │   └── home_shell.dart      # Bottom navigation shell
│   ├── vin/
│   │   ├── vin_input_screen.dart
│   │   └── vin_results_screen.dart
│   ├── history/
│   │   └── history_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   ├── guide/
│   │   └── guide_screen.dart
│   ├── settings/
│   │   └── settings_screen.dart
│   ├── crop/
│   │   └── crop_screen.dart
│   └── admin/
│       └── admin_dashboard.dart # Web-only
├── widgets/
│   ├── vin_card.dart
│   ├── glass_card.dart
│   ├── animated_chart.dart
│   └── ...
└── l10n/
    ├── app_en.arb               # English strings
    └── app_ar.arb               # Arabic strings (RTL)
```

---

## Data Flow

### Example: VIN Decode Flow

```
User Input (VIN)
      │
      ▼
┌─────────────────┐
│  VinInputScreen │ (UI)
└─────────────────┘
      │ dispatch VinDecodeRequested event
      ▼
┌─────────────────┐
│    VinBloc      │ (State Management)
└─────────────────┘
      │ call repository.decodeVin()
      ▼
┌─────────────────┐
│  VinRepository  │ (Business Logic)
└─────────────────┘
      │ orchestrate services
      ├─► ApiService.decodeVin() ──► NHTSA API
      ├─► FirestoreService.saveVinDecode() ──► Firestore
      └─► HiveService.saveHistoryItem() ──► Local Cache
      │
      ▼ return VinDataModel
┌─────────────────┐
│    VinBloc      │ emit VinDecodeSuccess(data)
└─────────────────┘
      │
      ▼
┌─────────────────┐
│ VinResultsScreen│ (UI) - Display decoded data
└─────────────────┘
```

---

## Key Design Patterns

### 1. Repository Pattern
- **Purpose**: Abstracts data sources from business logic
- **Example**: `VinRepository` coordinates `ApiService`, `FirestoreService`, and `HiveService`
- **Benefits**: Easy to mock for testing, swap data sources

### 2. BLoC Pattern
- **Purpose**: Separates business logic from UI
- **Components**:
  - **Events**: User actions (e.g., `VinDecodeRequested`)
  - **States**: UI states (e.g., `VinDecodeLoading`, `VinDecodeSuccess`)
  - **BLoC**: Event handler, emits states
- **Benefits**: Testable, reactive, predictable state management

### 3. Dependency Injection
- **Purpose**: Loose coupling, testability
- **Implementation**: Constructor injection in repositories and BLoCs
- **Example**:
  ```dart
  VinRepository({
    ApiService? apiService,
    FirestoreService? firestoreService,
  }) : _apiService = apiService ?? ApiService(),
       _firestoreService = firestoreService ?? FirestoreService();
  ```

### 4. Failure Handling
- **Purpose**: Consistent error handling across layers
- **Hierarchy**:
  - `Failure` (abstract base)
    - `NetworkFailure`
    - `AuthFailure`
    - `FirestoreFailure`
    - `CacheFailure`
    - `DataFailure`
    - `ValidationFailure`
    - `UnknownFailure`
- **Usage**: Services throw `Failure`, BLoCs catch and emit error states

---

## State Management (BLoC)

### BLoC Lifecycle

```
┌──────────────┐
│  UI Widget   │
└──────────────┘
      │ BlocProvider
      ▼
┌──────────────┐
│     BLoC     │ ◄─── Events (from UI)
└──────────────┘
      │
      ├─► Repository ──► Services ──► Data Sources
      │
      ▼ emit States
┌──────────────┐
│  BlocBuilder │ (rebuilds UI)
└──────────────┘
```

### Example: AuthBloc

```dart
// Event
class AuthSignInWithGoogleRequested extends AuthEvent {}

// State
class AuthAuthenticated extends AuthState {
  final UserModel user;
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc({required this.repository}) : super(AuthInitial()) {
    on<AuthSignInWithGoogleRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await repository.signInWithGoogle();
        emit(AuthAuthenticated(user));
      } on Failure catch (e) {
        emit(AuthError(failure: e, message: e.message));
      }
    });
  }
}
```

---

## Offline-First Architecture

### Strategy
1. **Write**: Save to local cache (Hive) immediately, queue for Firestore sync
2. **Read**: Stream from Firestore, fallback to cache if offline
3. **Sync**: On connectivity restored, sync queued operations

### Implementation

```dart
// VinRepository.decodeVin()
Future<VinDataModel> decodeVin(String vin) async {
  // 1. Decode via API
  final data = await _apiService.decodeVin(vin);
  
  // 2. Save to cache immediately
  await _hiveService.saveHistoryItem(vin, data.toJson());
  
  // 3. Try to save to Firestore
  try {
    await _firestoreService.saveVinDecode(uid, data);
  } catch (e) {
    // If offline, queue for sync
    await _hiveService.addToSyncQueue(vin, data.toJson());
  }
  
  return data;
}

// On connectivity restored
Future<void> syncOfflineQueue() async {
  final queue = _hiveService.getSyncQueue();
  for (final item in queue) {
    await _firestoreService.saveVinDecode(uid, item);
    await _hiveService.removeFromSyncQueue(item.id);
  }
}
```

---

## Localization (l10n)

### Setup
- **Package**: `flutter_localizations`, `intl`
- **Files**: `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`
- **Generation**: `flutter gen-l10n` (configured in `pubspec.yaml`)

### Usage

```dart
// In UI
Text(AppLocalizations.of(context)!.appTitle) // "CarCode EG"

// ARB file (app_ar.arb)
{
  "appTitle": "CarCode EG",
  "decodeVin": "فك رمز VIN",
  "scanVin": "مسح VIN"
}
```

### RTL Support
- **Directionality**: Automatic based on locale
- **Fonts**: Cairo (Arabic), Inter (English)
- **Testing**: Ensure all layouts flip correctly for RTL

---

## Routing (GoRouter)

### Configuration

```dart
final router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final authState = context.read<AuthBloc>().state;
    final isAuthenticated = authState is AuthAuthenticated;
    
    if (!isAuthenticated && state.location != '/login') {
      return '/login';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => OnboardingScreen()),
    GoRoute(path: '/login', builder: (_, __) => LoginScreen()),
    ShellRoute(
      builder: (_, __, child) => HomeShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => VinInputScreen()),
        GoRoute(path: '/history', builder: (_, __) => HistoryScreen()),
        GoRoute(path: '/profile', builder: (_, __) => ProfileScreen()),
        GoRoute(path: '/guide', builder: (_, __) => GuideScreen()),
        GoRoute(path: '/settings', builder: (_, __) => SettingsScreen()),
      ],
    ),
    GoRoute(path: '/results', builder: (_, __) => VinResultsScreen()),
    GoRoute(path: '/crop', builder: (_, __) => CropScreen()),
    GoRoute(path: '/admin', builder: (_, __) => AdminDashboard()),
  ],
);
```

---

## Testing Strategy

### Unit Tests
- **Target**: Services, Repositories, Validators
- **Tools**: `mockito`, `bloc_test`
- **Example**:
  ```dart
  test('VIN validation accepts valid 17-char VIN', () {
    expect(Validators.isValidVin('1HGBH41JXMN109186'), true);
  });
  ```

### BLoC Tests
- **Target**: All BLoCs
- **Tools**: `bloc_test`
- **Example**:
  ```dart
  blocTest<VinBloc, VinState>(
    'emits [VinDecodeLoading, VinDecodeSuccess] on valid VIN',
    build: () => VinBloc(repository: mockRepository),
    act: (bloc) => bloc.add(VinDecodeRequested('1HGBH41JXMN109186')),
    expect: () => [
      VinDecodeLoading(),
      VinDecodeSuccess(mockVinData),
    ],
  );
  ```

### Integration Tests
- **Target**: End-to-end flows (auth, decode, etc.)
- **Tools**: `integration_test`

### Widget Tests
- **Target**: UI components
- **Tools**: `flutter_test`

---

## Security Considerations

### Firebase Security Rules

```javascript
// Firestore rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
      
      // History subcollection
      match /history/{vin} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
    
    // Admin-only access
    match /admin/{document=**} {
      allow read, write: if request.auth != null && 
        request.auth.token.admin == true;
    }
  }
}
```

### Best Practices
- ✅ Never store sensitive data in logs
- ✅ Validate all user inputs
- ✅ Use HTTPS for all API calls
- ✅ Implement rate limiting for API calls
- ✅ Secure Firebase API keys (use environment variables)
- ✅ Implement proper auth token refresh

---

## Performance Optimization

### Strategies
1. **Const Constructors**: Use `const` for immutable widgets
2. **Lazy Loading**: Load images and data on demand
3. **Pagination**: Limit Firestore queries (50 items per page)
4. **Caching**: Use Hive for offline data
5. **Code Splitting**: Use deferred loading for large features
6. **Image Optimization**: Compress images, use appropriate formats
7. **Build Optimization**: Use `flutter build --release` with optimizations

### Monitoring
- **Firebase Performance**: Track app startup, network requests
- **Firebase Crashlytics**: Monitor crashes and errors
- **Flutter DevTools**: Profile performance, memory usage

---

## Deployment

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
firebase deploy --only hosting
```

---

## Future Enhancements

1. **Multi-language Support**: Add more languages (French, Spanish)
2. **Advanced Analytics**: User behavior tracking, A/B testing
3. **Social Features**: Share VIN decodes with friends
4. **Vehicle Marketplace**: Link to car listings based on VIN
5. **Maintenance Reminders**: Push notifications for service intervals
6. **AI-Powered Insights**: Predict vehicle issues based on VIN data
7. **Blockchain Integration**: Verify vehicle history on blockchain

---

**Last Updated**: 2024-01-XX
**Version**: 1.0.0-dev
