// Pure functions over a `List<RadioStation>`: dial ordering, de-duplication,
// the cold-start pick and voice search. No providers or I/O, so they are
// unit-tested directly (`test/utils/station_lists_test.dart`).
import '../models/radio_station.dart';
import 'places.dart';

/// Orders [stations] like a real radio dial — ascending by
/// [RadioStation.frequencySortKey] — instead of leaving them in Radio
/// Browser's raw votes-ranked order ([StationListService.fetchStationsByState]
/// still requests `order: votes` from the API itself, since that is still
/// what the server uses to rank/filter results; this is a client-side
/// re-sort layered on top of whatever comes back). Stations with no
/// detectable frequency sort after every station that has one, ordered
/// alphabetically among themselves, so the result is always fully
/// deterministic. Pulled out as its own top-level function — rather than
/// inlined in [stationsProvider] below — so it can be unit tested
/// directly, with no `ProviderContainer` or network call needed; see
/// `stations_provider_test.dart`.
List<RadioStation> sortStationsByFrequency(List<RadioStation> stations) {
  final sorted = [...stations];
  sorted.sort((a, b) {
    final byFrequency = a.frequencySortKey.compareTo(b.frequencySortKey);
    if (byFrequency != 0) return byFrequency;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}

/// Which station the home screen should pre-select on a cold start: the one
/// the person was on when they last closed the app ([saved]) if it is still
/// in [stations] (matched by id, and returning the *list's* copy so a
/// changed stream URL or logo is picked up), otherwise the first entry.
/// Pulled out as a top-level function, like [sortStationsByFrequency], so
/// it can be unit tested with no `ProviderContainer`. Returns null only for
/// an empty list.
RadioStation? pickInitialStation(List<RadioStation> stations, RadioStation? saved) {
  if (stations.isEmpty) return null;
  if (saved != null) {
    for (final station in stations) {
      if (station.id == saved.id) return station;
    }
  }
  return stations.first;
}

/// Finds the station a person asked for by voice or Shortcuts text, e.g.
/// "Antena 1", "rock" or "94,7". Case, accents and punctuation are ignored;
/// every word of [query] must appear in the station's display name or name.
/// Among several matches the shortest name wins (the most specific:
/// "Antena 1" over "Antena 1 Rock"), ties keeping list order.
RadioStation? findStationByQuery(List<RadioStation> stations, String query) {
  final words = _searchWords(query);
  if (words.isEmpty) return null;
  RadioStation? best;
  var bestLength = 1 << 30;
  for (final station in stations) {
    final haystack = _searchWords('${station.displayName} ${station.name}').toSet();
    if (words.every(haystack.contains) && station.name.length < bestLength) {
      best = station;
      bestLength = station.name.length;
    }
  }
  return best;
}

/// Stations whose name starts-with-matches every word typed (accent/case
/// insensitive, "94" finds "94,7 FM"). Blank query keeps the list as is.
List<RadioStation> filterStationsByQuery(List<RadioStation> stations, String query) {
  final words = _searchWords(query);
  if (words.isEmpty) return stations;
  return stations.where((station) {
    final haystack = _searchWords('${station.displayName} ${station.name}');
    return words.every((w) => haystack.any((h) => h.startsWith(w)));
  }).toList();
}

/// Text search typed in Android Auto: [filterStationsByQuery] over every list
/// in order, one entry per stream. A blank query finds nothing.
List<RadioStation> searchStations(Iterable<List<RadioStation>> lists, String query) {
  if (query.trim().isEmpty) return const [];
  final byStream = <String, RadioStation>{};
  for (final list in lists) {
    for (final station in filterStationsByQuery(list, query)) {
      byStream.putIfAbsent(station.streamUrl, () => station);
    }
  }
  return byStream.values.toList();
}

List<String> _searchWords(String text) {
  const from = 'àáâãäçèéêëìíîïñòóôõöùúûü';
  const to = 'aaaaaceeeeiiiinooooouuuu';
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer.toString().split(RegExp(r'[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();
}

/// Radio Browser is crowdsourced, so one real stream is often registered
/// several times under different `stationuuid`s (and sometimes a cache-
/// busting `?timestamp` on the URL). Two entries are the same stream when
/// their host, port and path match — scheme, query string and a trailing
/// `/` or `;` are ignored. Host alone is NOT enough: e.g. every Rádio
/// Cidade channel shares `streamtheworld.com` and differs only by path.
///
/// Keeps the first entry of each group; the API already returns most-voted
/// first, so that is the most trusted copy. Order is preserved. The same
/// station under different streams is merged earlier, by the CDN pipeline
/// (`dedupe_by_frequency` in `tool/build_stations.py`).
List<RadioStation> dedupeStationsByStream(List<RadioStation> stations) {
  final seen = <String>{};
  return [
    for (final station in stations)
      if (seen.add(_streamKey(station.streamUrl))) station,
  ];
}

String _streamKey(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return url;
  final path = uri.path.replaceAll(RegExp(r'[/;]+$'), '');
  final port = uri.hasPort ? ':${uri.port}' : '';
  return '${uri.host.toLowerCase()}$port$path';
}

/// How old the station list may get before returning to the app downloads it
/// again (the CDN publishes weekly, or right after a hand edit).
const stationListMaxAge = Duration(days: 1);

bool isStationListStale(DateTime fetchedAt, DateTime now) =>
    now.difference(fetchedAt) >= stationListMaxAge;

/// What the browsable list (Android Auto, lock-screen skip buttons) should
/// become when [fresh] arrives for [freshState]; `null` means "keep the
/// current list". [currentListState] is the state the current list belongs to.
///
/// An empty [fresh] — every mirror failed, or the phone is offline — must not
/// wipe a list that already belongs to the *same* state: stale stations beat an
/// empty car screen. An empty result for a *different* state does replace it,
/// so another state's stations are never shown. A pure function, like
/// [sortStationsByFrequency], so the rule is unit tested without a player.
List<RadioStation>? nextBrowsableList({
  required List<RadioStation> fresh,
  required String? freshState,
  required String? currentListState,
}) {
  if (fresh.isEmpty && freshState != null && freshState == currentListState) return null;
  return fresh;
}

/// Place codes for Android Auto's root folders: [home] first, then the rest of
/// its country in the canonical order. Only that country (Brazil when unknown):
/// 200+ folders are unusable while driving. [available] leaves out the states
/// with no stations; null means unknown, so all are kept.
List<String> browseStateOrder(String? home, {Set<String>? available}) {
  final country = Places.countryOf(home) ?? Places.countries.first;
  final whole = country.wholeCode;
  return {
    if (Places.countryOf(home) != null) home!,
    ?whole,
    for (final region in country.regions)
      if (whole == null || available == null || available.contains(region.code)) region.code,
  }.toList();
}

/// The state to show beside [station] in the list of [selected]: only in a
/// whole-country list, where the same frequency repeats in different cities.
/// Null inside a single state, or when the station's state is unknown.
String? stationPlaceLabel(RadioStation station, {required String? selected, required String localeName}) {
  final region = station.regionCode;
  if (region == null || selected == null || Places.countryOf(region)?.wholeCode != selected) return null;
  return Places.label(region, localeName);
}

/// Which station to select when entering a Favoritas/Todas tab whose stations
/// are [tabList]: the one the person last had in that tab ([remembered], matched
/// by id, if it is still listed), else the playing/selected one ([current], if
/// it belongs to the tab), else the tab's first. Null only for an empty list.
/// Returns the *list's* copy, like [pickInitialStation].
RadioStation? stationForTab(
  List<RadioStation> tabList, {
  required String? rememberedId,
  required RadioStation? current,
}) {
  if (tabList.isEmpty) return null;
  for (final id in [rememberedId, current?.id]) {
    if (id == null) continue;
    for (final station in tabList) {
      if (station.id == id) return station;
    }
  }
  return tabList.first;
}
