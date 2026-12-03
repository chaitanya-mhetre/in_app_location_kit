import 'package:geocoding/geocoding.dart';
import 'package:in_app_location_kit/in_app_location_kit.dart';

/// Builds a [ReverseGeocoder] backed by `package:geocoding`.
ReverseGeocoder geocodingReverseGeocoder({
  String? Function(Placemark place)? addressFormatter,
}) {
  return (LocationFixResult fix) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        fix.latitude,
        fix.longitude,
      );
      if (placemarks.isEmpty) {
        throw StateError('No placemarks');
      }
      final place = placemarks.first;
      final formatted =
          addressFormatter?.call(place) ?? _defaultAddress(place);
      return fix.copyWith(
        formattedAddress: formatted,
        city: place.locality ?? place.subAdministrativeArea,
        stateName: place.administrativeArea,
        postalCode: place.postalCode,
        country: place.country,
        placemark: place,
      );
    } catch (e) {
      throw LocationFlowFailure(
        type: LocationFlowFailureType.geocodeFailed,
        message: 'Could not determine address from location',
        cause: e,
      );
    }
  };
}

String _defaultAddress(Placemark place) {
  final parts = <String>[
    if (place.name != null && place.name!.isNotEmpty) place.name!,
    if (place.subLocality != null && place.subLocality!.isNotEmpty)
      place.subLocality!,
    if (place.locality != null && place.locality!.isNotEmpty) place.locality!,
    if (place.postalCode != null && place.postalCode!.isNotEmpty)
      place.postalCode!,
  ];
  return parts.join(', ');
}
