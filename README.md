# Baloch Vehicle Service

A vehicle service management application built with Flutter and Supabase for customers and administrators.

## Features

- **Authentication**: Customer registration, login, logout, password recovery, and a role-protected admin portal
- **Vehicle Management**: Add, edit, delete vehicles with image upload
- **Service Booking**: Book services with vehicle selection, category, date/time
- **Booking Tracking**: View booking progress (Requested → Confirmed → Vehicle Received → In Progress → Completed)
- **Service History**: Complete maintenance records with costs and details
- **Notifications**: Booking confirmations and status-change alerts with per-user preferences
- **Profile Management**: User profile, preferences, notification settings
- **Admin Operations**: Review customer and vehicle records, filter bookings, approve requests, progress services, and cancel bookings

## Tech Stack

- **Frontend**: Flutter 3.x, Dart 3.x, Material Design 3
- **State Management**: Riverpod
- **Routing**: GoRouter
- **Backend**: Supabase (PostgreSQL, Auth, and Storage)
- **Architecture**: Layered Flutter app with Riverpod providers and repositories

## Prerequisites

- Flutter SDK 3.27+ (Dart 3.6+)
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

Copy `.env.example` to `.env` and set your Supabase project URL and publishable
key. For PowerShell, run `Copy-Item .env.example .env`. The `.env` file is
ignored by Git. Flutter loads it at startup; build-time
`--dart-define=SUPABASE_URL=...` and
`--dart-define=SUPABASE_PUBLISHABLE_KEY=...` values are also supported and
take precedence over `.env`.

The publishable key is included in the client application (including the Web
build), so database access must be protected by correctly configured Supabase
Row Level Security policies. Never put a Supabase secret/service-role key in
this file.

In the Supabase SQL Editor, run these migrations in order:

1. `supabase/migrations/001_initial_schema.sql` creates the tables, customer
   RLS policies, and default service categories.
2. `supabase/migrations/002_auth_profiles_admin.sql` creates and backfills
   profiles and adds admin read access based on a server-controlled role claim.
3. `supabase/migrations/003_admin_booking_management.sql` enables the
   role-checked admin booking status workflow.
4. `supabase/migrations/004_repair_admin_booking_status_rpc.sql` reinstalls the
   booking status function and refreshes the PostgREST schema cache. Apply this
   migration if admin approval or cancellation reports `PGRST202`.

The admin portal can view customer and vehicle records and manage booking
statuses. Completing a booking creates its service record and sends the
existing status notification.

In Supabase **Authentication → Sign In / Providers → Email**, enable the Email
provider for email/password sign-in. This is separate from allowing new
sign-ups. If email confirmation is enabled, configure email delivery. The
profile trigger from migration 002 creates a profile before the user confirms
their email.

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

### 5. Storage Buckets

Create these buckets in Supabase Storage:
- `avatars` (for profile pictures)
- `vehicle-images` (for vehicle photos)

After creating the buckets, apply the storage RLS policy examples commented
out at the bottom of `supabase/migrations/001_initial_schema.sql`.

### 6. Run the App

```bash
# Web
flutter run -d chrome

# Default connected device
flutter run

# Tests and static analysis
flutter test
flutter analyze
```

For release builds:

```bash
flutter build web --release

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
│   ├── config/               # Environment, Supabase, routing, and theme
│   ├── constants/
│   ├── models/
│   ├── providers/            # Riverpod state management
│   ├── repositories/         # Supabase data access
│   ├── screens/
│   │   ├── admin/
│   │   ├── auth/
│   │   ├── booking/
│   │   ├── dashboard/
│   │   ├── history/
│   │   ├── notification/
│   │   ├── profile/
│   │   └── vehicle/
│   ├── utils/
│   └── widgets/
├── assets/
│   ├── icons/
│   └── images/
├── supabase/migrations/
└── test/
```

## Database Schema

### Tables

- **profiles**: User profile information
- **vehicles**: User vehicles
- **service_categories**: Available service types
- **bookings**: Service bookings
- **service_records**: Completed service history
- **notifications**: User notifications
- **notification_preferences**: Per-user notification settings

### Row Level Security (RLS)

RLS is enabled on the database tables. Customer policies restrict access to
owned records, while active service categories are publicly readable.
Migration 002 grants admins read access to profiles, vehicles, and bookings
using the JWT `app_metadata.role` claim. Migration 003 permits booking status
changes only through a role-checked RPC and an allowed status workflow.

## Development

### Code Generation

```bash
# Generate Freezed models, Riverpod providers, JSON serialization
dart run build_runner build --delete-conflicting-outputs

# Watch mode
dart run build_runner watch --delete-conflicting-outputs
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
| `SUPABASE_PUBLISHABLE_KEY` | Supabase publishable key used by the client | Yes |
