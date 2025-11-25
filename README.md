# LabLink - Flutter Mobile Application

A production-ready Flutter application for enterprise QR code scanning and management with secure authentication.

## Project Overview

LabLink is a modern Flutter application designed for Android and iOS platforms, featuring:

- **QR Code Scanning & Generation**: Scan and generate QR codes with qr_code_scanner and qr_flutter
- **Authentication**: Secure auth with Supabase integration
- **State Management**: Provider and Riverpod support for reactive app state
- **Image Handling**: Built-in image picking capabilities
- **Internationalization**: Multi-language support with intl
- **API Integration**: HTTP client for backend communication
- **Modern UI**: Material Design 3 with custom theming

## Project Structure

```
lib/
├── config/              # Configuration files
│   ├── app_config.dart  # App configuration for dev/prod
│   ├── environment.dart # Environment settings
│   ├── router.dart      # Go Router navigation configuration
│   └── theme.dart       # Material theme definitions
├── constants/           # Application constants
│   ├── app_constants.dart
│   └── route_constants.dart
├── models/              # Data models
│   └── app_user.dart    # User model
├── screens/             # UI screens
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   ├── qr_scanner_screen.dart
│   ├── profile_screen.dart
│   └── settings_screen.dart
├── services/            # Business logic services
│   ├── auth_service.dart        # Authentication service
│   ├── api_service.dart         # HTTP API service
│   └── qr_service.dart          # QR code service
├── utils/               # Utility functions
│   ├── logger.dart      # Logging utility
│   ├── validators.dart  # Input validation
│   └── date_formatter.dart
├── widgets/             # Reusable UI components
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   └── custom_app_bar.dart
└── main.dart            # App entry point
```

## Getting Started

### Prerequisites

- Flutter 3.10+ with Dart 3.10+
- Xcode (for iOS development)
- Android Studio or Android SDK (for Android development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd lablink
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate necessary files**
   ```bash
   flutter pub run build_runner build
   ```

### Running the App

#### Development Build

```bash
# iOS
flutter run -t lib/main.dart

# Android
flutter run -t lib/main.dart --target-platform android
```

#### Production Build

To build for production, update the environment configuration in `main.dart`:

```dart
EnvironmentConfig.setEnvironment(Environment.prod);
```

### Environment Configuration

The app supports multiple environments via `lib/config/environment.dart`:

- **Development**: Dev Supabase endpoints, logging enabled
- **Production**: Production Supabase endpoints, logging disabled

Switch environments in `main.dart`:

```dart
void main() {
  EnvironmentConfig.setEnvironment(Environment.prod); // or Environment.dev
  runApp(const MyApp());
}
```

## Features

### 1. Theming
- Light and dark theme support
- Material Design 3 components
- Custom color scheme: Primary (Blue), Secondary (Slate), Accent (Light Blue)
- Customizable via `lib/config/theme.dart`

### 2. Navigation
- Go Router for type-safe navigation
- Deep linking support
- Error handling for invalid routes
- Route definitions in `lib/constants/route_constants.dart`

### 3. Authentication
- Supabase authentication integration
- User profile management
- Session handling

### 4. QR Code Features
- Real-time QR code scanning
- QR code generation for data
- Integration with image picker

### 5. State Management
- Provider for simple state
- Riverpod for advanced reactive programming
- Service layer for business logic

## Dependencies

- **supabase_flutter**: 2.4.0 - Backend & authentication
- **provider**: 6.1.0 - State management
- **riverpod**: 2.4.0 - Advanced state management
- **flutter_riverpod**: 2.4.0 - Riverpod widgets
- **go_router**: 13.0.0 - Navigation
- **qr_flutter**: 4.1.0 - QR code generation
- **qr_code_scanner**: 1.0.1 - QR code scanning
- **intl**: 0.19.0 - Internationalization
- **image_picker**: 1.0.0 - Image selection
- **http**: 1.1.0 - HTTP requests

## API Integration

The `lib/services/api_service.dart` provides a base service for API communication:

```dart
// Example usage
final apiService = ApiServiceImpl(baseUrl: 'https://api.example.com');
final data = await apiService.get<Map>('/endpoint');
```

## Logging

Use the Logger utility for consistent logging:

```dart
import 'package:lablink/utils/logger.dart';

Logger.debug('Debug message');
Logger.info('Info message');
Logger.warning('Warning message');
Logger.error('Error message', error, stackTrace);
```

## Input Validation

Use the Validators utility for form validation:

```dart
import 'package:lablink/utils/validators.dart';

Validators.validateEmail('test@example.com');
Validators.validatePassword('password123');
Validators.validatePhoneNumber('+1-234-567-8900');
```

## Building for Production

### iOS Build

```bash
flutter build ios --release
# Archive and submit to App Store Connect
```

### Android Build

```bash
flutter build apk --release
# or
flutter build appbundle --release  # For Google Play
```

## Screens Overview

### Splash Screen
- Initial app loading screen
- Shows app branding
- Navigates to home after 2 seconds

### Home Screen
- Dashboard with feature cards
- QR scanner access
- Quick links to main features
- Bottom navigation bar

### QR Scanner Screen
- Real-time QR code scanning
- Camera integration
- Result display

### Profile Screen
- User information display
- Account settings
- Profile management options
- Logout functionality

### Settings Screen
- App settings
- Notifications toggle
- Dark mode option
- App information

## Extending the Application

### Adding New Screens

1. Create a new file in `lib/screens/`
2. Add route constant in `lib/constants/route_constants.dart`
3. Add route in `lib/config/router.dart`

### Adding New Services

1. Create abstract service interface in `lib/services/`
2. Implement the interface
3. Use in screens via Provider/Riverpod

### Adding New Utilities

1. Create utility file in `lib/utils/`
2. Import and use throughout the app

## Testing

```bash
flutter test
```

## Code Style

- Use meaningful variable names
- Follow Dart naming conventions (camelCase)
- Add documentation comments for public APIs
- Keep files under 300 lines when possible

## License

Proprietary - LabLink

## Support

For issues, feature requests, or documentation updates, please contact the development team.

## Version History

### 1.0.0 (Initial Release)
- Project structure and architecture setup
- Core screens implementation
- State management setup
- Service layer integration
- Authentication setup
- QR code functionality scaffolding
