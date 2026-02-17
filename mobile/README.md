# Taski Mobile

Flutter app for the Taski task management platform.

## Prerequisites

- Flutter 3.24+ (`flutter --version`)
- Dart 3.5+

## Setup

```bash
flutter pub get
```

Update `lib/core/constants/app_constants.dart`:
```dart
static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator
// static const String baseUrl = 'http://localhost:8000'; // iOS simulator
// static const String baseUrl = 'https://your-api.onrender.com'; // Production
```

## Run

```bash
flutter run
```

## Architecture

Clean Architecture with BLoC state management:

```
lib/
├── core/
│   ├── constants/       # App constants, API base URL
│   ├── di/              # GetIt dependency injection
│   ├── errors/          # Failures + Exceptions (sealed classes)
│   ├── network/         # Dio client with auth interceptor
│   ├── theme/           # Dark theme, colors, text styles
│   └── utils/           # Date formatter, validators
├── features/
│   ├── auth/            # data / domain / presentation
│   ├── tasks/           # data / domain / presentation
│   └── profile/         # presentation
├── router/              # GoRouter + auth guard
└── shared/widgets/      # Reusable UI components
```

## Testing

```bash
flutter analyze          # lint
flutter test             # all tests
flutter test --coverage  # with lcov coverage
```

## Building

```bash
flutter build apk --release       # APK
flutter build appbundle --release # Play Store bundle
```

## Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_bloc` | State management |
| `dio` | HTTP client |
| `flutter_secure_storage` | JWT token storage |
| `hive_flutter` | Local cache |
| `go_router` | Navigation |
| `get_it` | Dependency injection |
| `dartz` | Functional error handling |
| `google_fonts` | Typography (Poppins) |
| `mocktail` | Test mocking |
