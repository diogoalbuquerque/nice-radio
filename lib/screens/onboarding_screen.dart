// Shown on the very first launch: explains the app in one line and finds out
// where the person is, so the right stations are there from the start.
//
// Allowing the location turns that into one yes/no question. Without it (or
// when it fails) the phone's own region is the guess, and there is always the
// list. No path is a dead end, and none needs typing.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../providers/settings_provider.dart';
import '../providers/stations_provider.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../utils/places.dart';
import '../widgets/place_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isResolvingLocation = false;

  /// The place being confirmed ("are you here?"); null on the welcome step.
  ({Country country, String? region})? _guess;
  bool _picking = false;

  /// "Not here" may mean another country, so the list starts with countries.
  bool _rejected = false;

  @override
  void initState() {
    super.initState();
    // OnboardingScreen is never a pushed route either — same reasoning
    // as HomeScreen's own `initState` call in `home_screen.dart`.
    ref.read(analyticsServiceProvider).logScreenView('onboarding');
  }

  Future<void> _requestLocationAndContinue() async {
    ref.trackTap('onboarding_allow_location');
    setState(() => _isResolvingLocation = true);

    var guess = await ref.read(locationServiceProvider).resolvePlace();
    if (guess?.region != null && guess!.country.mayHaveEmptyRegions) {
      // A state with no stations would open an empty home: ask for another one.
      final available = await ref.read(stationListServiceProvider).fetchAvailableRegions();
      if (available != null && !available.contains(guess.region)) guess = (country: guess.country, region: null);
    }
    if (!mounted) return;
    final phoneCountry = _phoneCountry;
    setState(() {
      _isResolvingLocation = false;
      _guess = guess ?? (phoneCountry == null ? null : (country: phoneCountry, region: null));
      _picking = _guess == null;
    });
  }

  Country? get _phoneCountry => Places.country(View.of(context).platformDispatcher.locale.countryCode);

  void _chooseFromList() {
    ref.trackTap('onboarding_choose_from_list');
    setState(() => _picking = true);
  }

  void _confirmGuess() {
    ref.trackTap('place_confirm_yes');
    final region = _guess?.region;
    // Right country, unknown state: the state is still a question.
    region == null ? setState(() => _picking = true) : _finish(region);
  }

  void _rejectGuess() {
    ref.trackTap('place_confirm_no');
    setState(() {
      _guess = null;
      _rejected = true;
      _picking = true;
    });
  }

  Future<void> _finish(String code) async {
    await ref.read(settingsProvider.notifier).selectState(code);
    await _finishOnboarding();
  }

  // WHY this doesn't navigate: see main.dart's `_StartupGate` doc — a
  // `Navigator` push here used to discard the wrapper widgets above it
  // (the home-screen widget sync, the iOS resume fix, the quick-action
  // shortcut sync), silently breaking all three for the rest of the
  // session. Marking the provider done instead just lets `_StartupGate`
  // swap to `HomeScreen` as a plain, in-place rebuild.
  Future<void> _finishOnboarding() {
    return ref.read(onboardingDoneProvider.notifier).markDone();
  }

  @override
  Widget build(BuildContext context) {
    final guess = _guess;
    return Scaffold(
      body: SafeArea(
        child: _picking
            ? PlacePicker(
                initialCountry: _rejected ? null : guess?.country ?? _phoneCountry,
                onPick: _finish,
                onBack: () => setState(() {
                  _picking = false;
                  _rejected = false;
                }),
              )
            // Scrolls only when very large text needs it.
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(children: guess == null ? _welcome() : _confirm(guess.country, guess.region)),
                ),
              ),
      ),
    );
  }

  List<Widget> _welcome() => [
        // The app's actual launcher icon, not a generic Material icon.
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset('assets/icon/icon.png', width: 72, height: 72),
        ),
        const SizedBox(height: 20),
        const Text(
          'Nice Radio',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.onboardingMessage,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, height: 1.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),
        _primaryButton(
          onPressed: _isResolvingLocation ? null : _requestLocationAndContinue,
          child: _isResolvingLocation
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : Text(context.l10n.allowLocation, style: const TextStyle(fontSize: 19)),
        ),
        const SizedBox(height: 12),
        _secondaryButton(context.l10n.chooseFromList, _isResolvingLocation ? null : _chooseFromList),
      ];

  List<Widget> _confirm(Country country, String? region) => [
        ExcludeSemantics(child: Text(country.flag, style: const TextStyle(fontSize: 72))),
        const SizedBox(height: 16),
        Text(
          context.l10n.areYouHere,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(
          region == null
              ? country.name(context.l10n.localeName)
              : Places.fullLabel(region, context.l10n.localeName),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 32),
        _primaryButton(
          onPressed: _confirmGuess,
          child: Text(context.l10n.yesHere, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        _secondaryButton(context.l10n.noOtherPlace, _rejectGuess),
      ];

  Widget _primaryButton({required VoidCallback? onPressed, required Widget child}) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: onPressed,
          child: child,
        ),
      );

  Widget _secondaryButton(String label, VoidCallback? onPressed) => SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(color: AppColors.border, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          ),
          onPressed: onPressed,
          child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19)),
        ),
      );
}
