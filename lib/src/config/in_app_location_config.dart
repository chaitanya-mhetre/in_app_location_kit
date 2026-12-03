import 'package:geolocator/geolocator.dart';

import 'permission_backend.dart';
import '../analytics/location_analytics_callbacks.dart';
import '../models/location_fix_result.dart';

/// Optional callback that enriches a coordinate fix with address fields.
///
/// Provided separately (e.g. via `in_app_location_kit_maps`) so apps that only
/// need GPS-enable + permission do not pull `geocoding` or Google Maps.
typedef ReverseGeocoder = Future<LocationFixResult> Function(
  LocationFixResult fix,
);

/// Behavior knobs for [InAppLocationKit] and bundled widgets.
class InAppLocationConfig {
  const InAppLocationConfig({
    this.gpsStabilizeDelay = const Duration(seconds: 2),
    this.accuracy = LocationAccuracy.medium,
    this.positionTimeout = const Duration(seconds: 18),
    this.reverseGeocode = true,
    this.reverseGeocoder,
    this.permissionBackend = PermissionBackend.auto,
    this.requestPermissionOnGpsEnable = true,
    this.openAppSettingsOnDeniedForever = true,
    this.addressFormatter,
    this.analytics,
  });

  /// Khaugalli-style wait after user enables GPS before fetching fix.
  final Duration gpsStabilizeDelay;
  final LocationAccuracy accuracy;
  final Duration positionTimeout;
  final bool reverseGeocode;
  final ReverseGeocoder? reverseGeocoder;
  final PermissionBackend permissionBackend;

  /// After [Location.requestService], also call geolocator permission (iOS).
  final bool requestPermissionOnGpsEnable;
  final bool openAppSettingsOnDeniedForever;

  /// Build display address from a geocoder placemark. Return null for default.
  final String? Function(dynamic place)? addressFormatter;

  final LocationAnalyticsCallbacks? analytics;

  static const InAppLocationConfig defaults = InAppLocationConfig();

  LocationSettings get locationSettings => LocationSettings(
        accuracy: accuracy,
        timeLimit: positionTimeout,
      );
}
