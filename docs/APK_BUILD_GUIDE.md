# Building APK for Baloch Vehicle Service

## Prerequisites

- Flutter SDK installed and on PATH
- Android Studio with Android SDK
- Java JDK 11+
- A configured Android device or emulator (for testing)

## Step 1: Verify Flutter setup

```bash
flutter doctor
```

Ensure Android toolchain shows no issues.

## Step 2: Get dependencies

```bash
cd baloch_vehicle_service
flutter pub get
```

## Step 3: Generate code (Freezed/Riverpod/JSON)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Step 4: Configure Supabase credentials

Create `lib/src/config/env.dart`:

```dart
class EnvConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String appName = 'Baloch Vehicle Service';
  static const String appVersion = '1.0.0';
  static const String bundleId = 'com.baloch.vehicleservice';
}
```

Or pass via `--dart-define`:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=your_url \
  --dart-define=SUPABASE_ANON_KEY=your_key
```

## Step 5: Build Debug APK

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

## Step 6: Build Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Step 7: Build Split APKs (smaller size, per ABI)

```bash
flutter build apk --release --split-per-abi
```

Outputs:
- `app-armeabi-v7a-release.apk`
- `app-arm64-v8a-release.apk`
- `app-x86_64-release.apk`

## Step 8: Build App Bundle (for Google Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Step 9: Sign the APK (for release)

1. Generate a keystore:

```bash
keytool -genkey -v -keystore baloch-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias baloch
```

2. Create `android/key.properties`:

```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=baloch
storeFile=../baloch-release-key.jks
```

3. Update `android/app/build.gradle` signing config (already configured in template).

4. Rebuild:

```bash
flutter build apk --release
```

## Step 10: Install on device

```bash
flutter install
```

Or manually:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Troubleshooting

- **Gradle errors**: Run `cd android && ./gradlew clean` then rebuild.
- **SDK version mismatch**: Update `compileSdkVersion` in `android/app/build.gradle`.
- **Missing dependencies**: Run `flutter clean && flutter pub get`.
- **Build cache issues**: Run `flutter clean`.

## Output Locations

| Build Type | Path |
|------------|------|
| Debug APK | `build/app/outputs/flutter-apk/app-debug.apk` |
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` |
| Split APKs | `build/app/outputs/flutter-apk/app-*-release.apk` |
| App Bundle | `build/app/outputs/bundle/release/app-release.aab` |
