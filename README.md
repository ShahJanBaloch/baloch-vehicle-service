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

The local `.env` file contains the Supabase project URL and publishable key.
It is ignored by Git. Copy `.env.example` to `.env` and set your values if
you are setting up a different project. Flutter loads `.env` at startup; build
time `--dart-define=SUPABASE_URL=...` and
`--dart-define=SUPABASE_PUBLISHABLE_KEY=...` values are also supported and take
precedence over `.env`.

The publishable key is included in the client application (including the Web
build), so database access must be protected by correctly configured Supabase
Row Level Security policies. Never put a Supabase secret/service-role key in
this file.

After applying `supabase/migrations/001_initial_schema.sql`, also run
`supabase/migrations/002_auth_profiles_admin.sql` in the Supabase SQL Editor.
It creates profile rows when users register, backfills existing auth users,
and grants read access to the admin dashboard through a server-controlled role
claim. Run `supabase/migrations/003_admin_booking_management.sql` as well to
enable the role-checked admin booking status workflow. Admins can view customer
and vehicle records, review bookings, approve requests, and progress or cancel
active services. Completing a booking creates its service record and sends the
existing status notification.

In Supabase **Authentication → Sign In / Providers → Email**, enable the Email
provider for email/password sign-in. This is separate from allowing new
sign-ups. If email confirmation is enabled, configure email delivery and run
`002_auth_profiles_admin.sql`; the database trigger creates the profile before
the user confirms their email.

### Admin account

Create a dedicated admin user under **Supabase Dashboard → Authentication →
Users**, setting its `full_name` and `phone` user metadata so the profile
trigger can save them. Then assign the role using the SQL Editor, replacing the
email:

```sql
UPDATE auth.users
SET raw_app_meta_data =
  COALESCE(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
WHERE lower(email) = lower('admin@gmail.com')
RETURNING id, email, raw_app_meta_data ->> 'role' AS role;
```

Sign in at `/admin/login` with that user's Supabase Auth email and password.
Sign out and sign back in after changing the role so Supabase issues a token
with the updated admin claim. Do not assign admin access through
`user_metadata`; users can edit their own user metadata. Passwords are managed
by Supabase Auth and must never be added to `.env`, `profiles`, or app code.

If sign-in reports invalid credentials, confirm the account exists in the same
Supabase project configured by the app and set or reset its password in
**Authentication → Users**. The admin role only matters after Supabase accepts
the email and password.

```bash
flutter run -d chrome
```

For a release build:

```bash
flutter build web --release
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