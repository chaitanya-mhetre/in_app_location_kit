/// Maps availability helpers.
///
/// `InAppLocationMapScreen` and `geocodingReverseGeocoder` live in the
/// companion package `in_app_location_kit_maps` so host apps that only need
/// in-app GPS enable + permission do not pull `google_maps_flutter` or
/// `geocoding` into their APK.
library;

export 'src/maps/maps_availability.dart';
export 'src/maps/maps_unavailable_placeholder.dart';
