// Resolves "what country and state is the user in" from the device's GPS
// position, so the app can show only local stations without the user
// ever typing anything.
//
// WHY this is allowed to fail quietly at every step (permission denied,
// GPS unavailable, reverse geocoding not supported, no match found) and
// just return `null`: this service is explicitly the *automatic* half of
// a two-path design. The manual state picker in Settings is the other
// half and is always available. A `null` here is a normal, expected outcome, not an error to
// surface to the user.
import 'dart:ui' show Locale;

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/places.dart';

class LocationService {
  /// The supported country the phone is in and, when the geocoder's answer
  /// matches one, the code of its state. `null` if it could not be determined
  /// for any reason, or the country has no stations here.
  Future<({Country country, String? region})?> resolvePlace() async {
    try {
      if (!await _hasLocationPermission()) return null;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // we only need state-level precision
          timeLimit: Duration(seconds: 10),
        ),
      );

      // `geocoding` has no web implementation (it wraps each platform's
      // native geocoder, and browsers do not expose one) — on Flutter Web
      // this throws, which we treat the same as "could not resolve" and
      // fall back to manual selection, exactly per the documented design.
      Future<Placemark?> lookUp(Locale locale) async => (await Geocoding().placemarkFromCoordinates(
            position.latitude,
            position.longitude,
            locale: locale,
          ))
              .firstOrNull;

      // State names are matched in the country's own language: an English
      // phone would otherwise get "Federal District". Portuguese first because
      // most people are in Brazil and need no second lookup.
      final first = await lookUp(const Locale('pt', 'BR'));
      final country = Places.country(first?.isoCountryCode);
      if (country == null) return null;
      final place = country.code == 'BR' ? first : await lookUp(Locale(country.language, country.code));
      return (country: country, region: Places.regionFor(country, place?.administrativeArea));
    } catch (_) {
      return null;
    }
  }

  Future<bool> _hasLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
