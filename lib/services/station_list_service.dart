// Downloads the station list for one place from this project's own CDN
// (Cloudflare Pages), built weekly by `.github/workflows/stations.yml` from
// Radio Browser plus the hand edits in `stations/overrides.json` — see
// `stations/README.md`. The JSON keeps Radio Browser's field names, so
// `RadioStation.fromJson` (and its URL validation: this is still a trust
// boundary) parses it unchanged.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/radio_station.dart';
import '../utils/places.dart';

class StationListService {
  /// Baked into every installed app: changing it strands older versions.
  static const baseUrl = 'https://nice-radio-stations.pages.dev/v1';

  static const Duration _timeout = Duration(seconds: 8);

  final http.Client _client;

  StationListService({http.Client? client}) : _client = client ?? http.Client();

  /// The published stations of a place ([code], see `utils/places.dart`),
  /// in Radio Browser's votes order. `const []` on any failure — offline,
  /// CDN down, bad JSON — so callers fall back calmly instead of crashing.
  Future<List<RadioStation>> fetchStationsByState(String code) async {
    if (Places.countryOf(code) == null) return const [];
    try {
      final decoded = await _getJson('$code.json');
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RadioStation.fromJson)
          .whereType<RadioStation>() // drops malformed entries
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Codes of the states outside Brazil that have at least one station, or
  /// `null` when unknown (offline): callers then offer them all.
  Future<Set<String>?> fetchAvailableRegions() async {
    try {
      final decoded = await _getJson('regions.json') as Map<String, dynamic>;
      return {for (final regions in decoded.values) ...(regions as Map<String, dynamic>).keys};
    } catch (_) {
      return null;
    }
  }

  /// Decoded file, or null when the server doesn't have it. Throws when offline.
  Future<Object?> _getJson(String file) async {
    final response = await _client.get(Uri.parse('$baseUrl/$file')).timeout(_timeout);
    return response.statusCode == 200 ? jsonDecode(utf8.decode(response.bodyBytes)) : null;
  }
}
