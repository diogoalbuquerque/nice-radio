// Changes the country/state, from Settings or from the home screen's "choose
// your state" prompt. Picking one applies it and goes back.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/places.dart';
import '../widgets/place_picker.dart';

class PlaceScreen extends ConsumerWidget {
  const PlaceScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(settings: const RouteSettings(name: 'place'), builder: (_) => const PlaceScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider.select((s) => s.value?.selectedState));
    return Scaffold(
      body: SafeArea(
        child: PlacePicker(
          ownsRoute: true,
          selected: selected,
          initialCountry: Places.countryOf(selected) ?? Places.country(View.of(context).platformDispatcher.locale.countryCode),
          onBack: () => Navigator.of(context).pop(),
          onPick: (code) {
            ref.read(settingsProvider.notifier).selectState(code);
            // A stale "Rádio não disponível" banner belongs to the previous
            // state's station (see PlayerNotifier.clearError).
            ref.read(playerProvider.notifier).clearError();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
