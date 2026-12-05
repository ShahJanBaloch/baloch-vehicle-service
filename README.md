# Baloch Vehicle Service - Flutter Mobile Application

A comprehensive vehicle service management application built with Flutter and Supabase.

## Features

- **Authentication**: User registration, login, logout, password recovery
- **Vehicle Management**: Add, edit, delete vehicles with image upload
- **Service Booking**: Book services with vehicle selection, category, date/time
- **Booking Tracking**: Real-time status updates (Requested → Confirmed → Vehicle Received → In Progress → Completed)
- **Service History**: Complete maintenance records with costs and details
- **Notifications**: Booking confirmations, status updates, maintenance reminders
- **Profile Management**: User profile, preferences, notification settings

## Tech Stack

- **Frontend**: Flutter 3.x, Dart 3.x, Material Design 3
- **State Management**: Riverpod
- **Routing**: GoRouter
- **Backend**: Supabase (PostgreSQL, Auth, Storage, Realtime)
- **Architecture**: Clean Architecture with Repository Pattern

## Prerequisites

- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio / VS Code
- Supabase account

## Setup Instructions

### 1. Install Flutter

```bash
# Download Flutter SDK from https://flutter.dev/docs/get-started/install
# Add to PATH
flutter doctor
```

### 2. Clone and Setup Project

```bash
cd baloch_vehicle_service
flutter pub get
```

### 3. Configure Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Copy your project URL and anon key
3. Create `lib/src/config/env.dart` with your credentials:

```dart
class EnvConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  // ... other config
}
```

Or set environment variables:
```bash
export SUPABASE_URL=your_url
export SUPABASE_ANON_KEY=your_key
```

### 4. Database Setup

Run the SQL migrations in your Supabase SQL editor (see `supabase/migrations/`).

### 5. Storage Buckets

Create these buckets in Supabase Storage:
- `avatars` (for profile pictures)
- `vehicle-images` (for vehicle photos)

Set appropriate RLS policies for each bucket.

### 6. Run the App

```bash
# Debug mode
flutter run

# Release mode
flutter run --release

# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── config/               # App configuration
│   │   ├── env.dart          # Environment variables
│   │   ├── router.dart       # GoRouter configuration
│   │   ├── supabase.dart     # Supabase client
│   │   └── theme.dart        # Material 3 theme
│   ├── constants/            # App constants
│   │   └── app_constants.dart
│   ├── models/               # Data models (Freezed)
│   │   ├── user_model.dart
│   │   ├── vehicle_model.dart
│   │   ├── booking_model.dart
│   │   └── notification_model.dart
│   ├── repositories/         # Data access layer
│   │   ├── base_repository.dart
│   │   ├── user_repository.dart
│   │   ├── vehicle_repository.dart
│   │   ├── booking_repository.dart
│   │   ├── service_category_repository.dart
│   │   ├── service_record_repository.dart
│   │   └── notification_repository.dart
│   ├── providers/            # Riverpod state management
│   │   ├── auth_provider.dart
│   │   ├── vehicle_provider.dart
│   │   ├── booking_provider.dart
│   │   ├── service_category_provider.dart
│   │   └── notification_provider.dart
│   ├── screens/              # UI screens
│   │   ├── auth/
│   │   ├── home/
│   │   ├── vehicle/
│   │   ├── booking/
│   │   ├── history/
│   │   ├── notification/
│   │   └── profile/
│   ├── utils/                # Utilities
│   │   ├── date_time_utils.dart
│   │   ├── validators.dart
│   │   ├── extensions.dart
│   │   ├── logger.dart
│   │   └── result.dart
│   └── widgets/              # Reusable widgets
│       ├── common/
│       ├── forms/
│       └── cards/
```

## Database Schema

### Tables

- **profiles**: User profile information
- **vehicles**: User vehicles
- **service_categories**: Available service types
- **bookings**: Service bookings
- **service_records**: Completed service history
- **notifications**: User notifications

### Row Level Security (RLS)

All tables have RLS policies ensuring users only access their own data.

## Development

### Code Generation

```bash
# Generate Freezed models, Riverpod providers, JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode
flutter pub run build_runner watch --delete-conflicting-outputs
```

### Linting

```bash
flutter analyze
```

### Testing

```bash
flutter test
```

## Build Commands

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (requires macOS)
flutter build ios --release

# Web
flutter build web --release
```

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `SUPABASE_URL` | Supabase project URL | Yes |
| `SUPABASE_ANON_KEY` | Supabase anon key | Yes |

## License

MIT License - see LICENSE file for details.