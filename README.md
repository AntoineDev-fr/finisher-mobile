# Finisher Mobile (Flutter)

Mobile app for Finisher API with JWT auth, paginated list, race details, and race creation with device geolocation and photo upload.

## Installation
1. Install Flutter stable.
2. From project root:
```bash
flutter pub get
```

## Configuration (baseUrl)
Edit `lib/config/api_config.dart`:
```dart
static const String baseUrl = 'http://10.0.2.2:8001';
```
- Android emulator: use `10.0.2.2` instead of `localhost`.
- iOS simulator: use `http://localhost:8001`.
- Physical device: use your machine LAN IP (ex: `http://192.168.1.10:8001`).

## Run
```bash
flutter run
```

## Demo credentials
- Email: `admin@finisher.test`
- Password: `Password123!`

## Permissions (Geolocation)
Add these to platform configs:

**Android** (`android/app/src/main/AndroidManifest.xml`)
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`

**iOS** (`ios/Runner/Info.plist`)
- `NSLocationWhenInUseUsageDescription`

## Manual tests
1. Open the app and browse races without login (tab `Races`).
2. Scroll list to 80% and check next page loads.
3. Tap a race to open detail.
4. Go to tab `Admin` and login.
5. Use + to create a race.
6. Select latitude/longitude on the map or use device location.
7. Select a photo, submit, and verify new race appears.
