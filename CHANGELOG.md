## 0.2.0

* Widen `geolocator` constraint to `>=13.0.2 <15.0.0` (compatible with geolocator 14.x).
* Widen `flutter_riverpod` constraint to `>=2.6.1 <4.0.0` (compatible with Riverpod 3.x).
* Move `google_maps_flutter` and `geocoding` out of core `dependencies` into the companion package `packages/in_app_location_kit_maps` (`InAppLocationMapScreen`, `geocodingReverseGeocoder`), so host apps that only need in-app GPS enable and permission do not pull the Maps SDK or require a Maps API key.
* Add `InAppLocationConfig.reverseGeocoder` (`ReverseGeocoder` callback) and widen `LocationFixResult.placemark` to `Object?` for backward compatibility without a `geocoding` core dependency.
* Add `InAppLocationTheme` tokens (`fontFamily`, `dialogBorderRadius`, `dialogBackgroundColor`, `filledButtonStyle`) and `InAppLocationStrings` labels (`notNow`, `continueButton`, `turnOnLocationButton`).
* Add `showDefaultLocationPermissionDialog` and enhance `showDefaultLocationSettingsDialog` / `dialogTypeForFailure` with theming, in-app GPS retry (`onTurnOnInApp` switching to `openSettings` after decline), and optional disabled confirm label.
* Harden `InAppLocationKit.ensureReady()` to catch platform exceptions from `GpsService` and return `LocationFlowError(LocationFlowFailureType.gpsDisabled)`.

## 0.1.1

* Document Google Maps API key requirement prominently in README and `doc/GOOGLE_MAPS_SETUP.md`.
* Example app: setup banner, dialog with `flutter run --dart-define=MAPS_API_KEY=...` instructions.
* `InAppLocationMapScreen`: placeholder when `googleMapsApiKey` is missing.

## 0.1.0

* Initial release.
* In-app GPS enable via `location.requestService()`.
* Runtime permission via `geolocator` and/or `permission_handler`.
* `InAppLocationKit` service with step stream and reverse geocoding.
* Widgets: button, permission screen, loading screen, guard, flow builder.
* `SharedPreferencesLocationStorage` with optional Khaugalli legacy keys.
* `LocationBootstrap` for splash-style routing.
* `InAppLocationMapScreen` (Google Maps pin picker).
* `FakeInAppLocationKit` for tests.
* Riverpod providers (`package:in_app_location_kit/riverpod.dart`).
