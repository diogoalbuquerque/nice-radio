// Full list of stations for the user's state, with the same
// Favoritas/Todas filter as the home screen (see visibleStationsProvider
// for why that filter logic is shared, not duplicated, between the two
// screens).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/radio_station.dart';
import '../providers/favorites_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/stations_provider.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../utils/station_lists.dart';
import '../utils/places.dart';
import '../widgets/segmented_toggle.dart';
import '../widgets/station_avatar.dart';

class StationListScreen extends ConsumerStatefulWidget {
  const StationListScreen({super.key});

  @override
  ConsumerState<StationListScreen> createState() => _StationListScreenState();
}

class _StationListScreenState extends ConsumerState<StationListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(viewModeProviderOrAll);
    final visibleStations = ref.watch(visibleStationsProvider);
    final currentStationId = ref.watch(playerProvider.select((player) => player.currentStation?.id));
    final favoriteIds = ref.watch(favoritesProviderOrEmpty);
    final place = ref.watch(settingsProvider.select((async) => async.value?.selectedState));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: context.l10n.back,
                    onPressed: () {
                      ref.trackTap('station_list_back');
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.stationsTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(place == null ? '' : Places.label(place, context.l10n.localeName), style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
              child: SegmentedToggle(
                leftLabel: context.l10n.favoritesTab,
                rightLabel: context.l10n.allTab,
                leftIcon: Icons.star,
                rightIcon: Icons.radio,
                isLeftSelected: viewMode == StationViewMode.favorites,
                onSelectLeft: () {
                  ref.trackTap('view_favorites', screen: 'station_list');
                  ref.read(playerProvider.notifier).switchViewMode(StationViewMode.favorites);
                },
                onSelectRight: () {
                  ref.trackTap('view_all', screen: 'station_list');
                  ref.read(playerProvider.notifier).switchViewMode(StationViewMode.all);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 17),
                decoration: InputDecoration(
                  hintText: context.l10n.searchStation,
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  suffixIcon: _query.isEmpty
                      ? Icon(Icons.search, color: AppColors.textSecondary)
                      : IconButton(
                          icon: Icon(Icons.close, color: AppColors.textSecondary),
                          tooltip: context.l10n.clearSearch,
                          onPressed: () {
                            ref.trackTap('station_search_clear');
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: AppColors.border, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: AppColors.border, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            Expanded(
              child: visibleStations.when(
                data: (all) {
                  final stations = filterStationsByQuery(all, _query);
                  if (stations.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          _query.trim().isEmpty ? context.l10n.noStationsHere : context.l10n.noStationFound,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
                    itemCount: stations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final station = stations[index];
                      return _StationRow(
                        station: station,
                        place: stationPlaceLabel(station, selected: place, localeName: context.l10n.localeName),
                        isSelected: station.id == currentStationId,
                        isFavorite: favoriteIds.contains(station.id),
                        onTap: () {
                          ref.trackTap('station_select');
                          ref.read(playerProvider.notifier).playStation(station);
                          Navigator.of(context).pop();
                        },
                        onToggleFavorite: () {
                          ref.trackTap('favorite_toggle', screen: 'station_list');
                          ref.read(favoritesProvider.notifier).toggle(station.id);
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      context.l10n.fetchFailed,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  final RadioStation station;

  /// Where it is from, when the list mixes states.
  final String? place;
  final bool isSelected;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _StationRow({
    required this.station,
    required this.place,
    required this.isSelected,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryTint : AppColors.card,
        border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          StationAvatar(station: station, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.displayName,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      // The city is often at the end of the name.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (place != null)
                      Text(place!, style: TextStyle(fontSize: 16, color: AppColors.textPrimary)),
                    Text(
                      station.genreLabel(context.l10n.genericGenre),
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isSelected) ...[
            Icon(Icons.graphic_eq, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
          ],
          IconButton(
            icon: Icon(
              isFavorite ? Icons.star : Icons.star_border,
              color: isFavorite ? AppColors.favorite : AppColors.textSecondary,
            ),
            tooltip: isFavorite ? context.l10n.removeFavorite : context.l10n.addFavorite,
            onPressed: onToggleFavorite,
          ),
        ],
      ),
    );
  }
}
