// "Where are you?" in two short lists: the country, then its state. Used by
// onboarding and by `PlaceScreen` (Settings), so there is one way to learn.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../providers/stations_provider.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../utils/places.dart';

class PlacePicker extends ConsumerStatefulWidget {
  /// Code of the current place, shown with a check mark.
  final String? selected;

  /// Opens straight on this country's states; null starts with the countries.
  final Country? initialCountry;
  final ValueChanged<String> onPick;
  final VoidCallback onBack;

  /// Whether leaving the picker is leaving its route, so the system back
  /// gesture can do it by itself.
  final bool ownsRoute;

  const PlacePicker({
    super.key,
    required this.onPick,
    required this.onBack,
    this.selected,
    this.initialCountry,
    this.ownsRoute = false,
  });

  @override
  ConsumerState<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends ConsumerState<PlacePicker> {
  late Country? _country = widget.initialCountry;
  late bool _choosingCountry = _country == null;

  bool get _backStaysHere => _choosingCountry && _country != null;

  void _back() => _backStaysHere ? setState(() => _choosingCountry = false) : widget.onBack();

  @override
  Widget build(BuildContext context) {
    final country = _country;
    return PopScope(
      canPop: widget.ownsRoute && !_backStaysHere,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 22, 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: context.l10n.back,
                  onPressed: () {
                    ref.trackTap('place_back');
                    _back();
                  },
                ),
                Expanded(
                  child: Text(
                    _choosingCountry || country == null
                        ? context.l10n.whichCountry
                        : country.hasStates
                            ? context.l10n.whichState
                            : context.l10n.whichRegion,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          // Keyed: each list starts at its own top instead of inheriting the scroll.
          Expanded(
            key: ValueKey(_choosingCountry ? null : country?.code),
            child: _choosingCountry || country == null ? _countries() : _regions(country),
          ),
        ],
      ),
    );
  }

  Widget _countries() {
    final current = Places.countryOf(widget.selected) ?? _country;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
      children: [
        for (final c in Places.countries)
          _PlaceRow(
            flag: c.flag,
            label: c.name(context.l10n.localeName),
            selected: c == current,
            onTap: () {
              ref.trackTap('place_country');
              setState(() {
                _country = c;
                _choosingCountry = false;
              });
            },
          ),
      ],
    );
  }

  Widget _regions(Country country) {
    // Brazil's states all have stations; elsewhere some have none.
    final available = country.wholeCode == null ? null : ref.watch(availableRegionsProvider);
    if (available != null && available.isLoading) return const Center(child: CircularProgressIndicator());
    final codes = available?.value;
    final whole = country.wholeCode;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
      children: [
        _PlaceRow(
          flag: country.flag,
          label: country.name(context.l10n.localeName),
          action: context.l10n.changeCountry,
          onTap: () {
            ref.trackTap('place_change_country');
            setState(() => _choosingCountry = true);
          },
        ),
        const SizedBox(height: 12),
        if (whole != null)
          _PlaceRow(
            label: context.l10n.wholeCountry,
            selected: whole == widget.selected,
            onTap: () => widget.onPick(whole),
          ),
        for (final region in country.regions)
          if (codes == null || codes.contains(region.code))
            _PlaceRow(
              label: region.name,
              selected: region.code == widget.selected,
              onTap: () => widget.onPick(region.code),
            ),
      ],
    );
  }
}

/// One big row: optional flag (never without the written name), label, and a
/// check mark when selected or [action] in words.
class _PlaceRow extends StatelessWidget {
  final String? flag;
  final String label;
  final bool selected;
  final String? action;
  final VoidCallback onTap;

  const _PlaceRow({required this.label, required this.onTap, this.flag, this.selected = false, this.action});

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppColors.primary : AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    if (flag != null) ...[
                      ExcludeSemantics(child: Text(flag!, style: const TextStyle(fontSize: 28))),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Text(label, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: color)),
                    ),
                    if (action != null) ...[
                      const SizedBox(width: 10),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            action!,
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ],
                    if (selected) const Icon(Icons.check, color: Colors.white, size: 26),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
