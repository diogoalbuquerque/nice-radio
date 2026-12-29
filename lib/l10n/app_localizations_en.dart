// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get stateLabel => 'Location';

  @override
  String get noStateChosen => 'None selected';

  @override
  String get change => 'Change';

  @override
  String get settingsLoadError => 'Could not load the settings.';

  @override
  String get dataUsedLabel => 'Data used';

  @override
  String since(String date) {
    return 'Since $date';
  }

  @override
  String get resetCounter => 'Reset counter';

  @override
  String get aboutLabel => 'About';

  @override
  String get aboutSemantics => 'About Nice Radio. Open app details';

  @override
  String get appVersion => 'App version';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get onboardingMessage =>
      'Listen to your local radio in just a few taps. Turn on your location so we can find the stations near you, then save your favorites.';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get chooseFromList => 'Choose from a list';

  @override
  String get areYouHere => 'Are you here?';

  @override
  String get yesHere => 'Yes';

  @override
  String get noOtherPlace => 'No, choose another place';

  @override
  String get whichCountry => 'Which country are you in?';

  @override
  String get whichState => 'Which state are you in?';

  @override
  String get whichRegion => 'Which region are you in?';

  @override
  String get wholeCountry => 'Whole country';

  @override
  String get changeCountry => 'Change country';

  @override
  String get lightModeOn => 'Turn on light mode';

  @override
  String get darkModeOn => 'Turn on night mode';

  @override
  String get favoritesTab => 'Favorites';

  @override
  String get allTab => 'All';

  @override
  String foundFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorite stations found',
      one: '1 favorite station found',
    );
    return '$_temp0';
  }

  @override
  String foundForState(int count, String state) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations found for $state',
      one: '1 station found for $state',
    );
    return '$_temp0';
  }

  @override
  String foundStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations found',
      one: '1 station found',
    );
    return '$_temp0';
  }

  @override
  String get searchingStations => 'Searching for stations...';

  @override
  String get fetchFailed =>
      'Could not load the stations. Check your internet connection.';

  @override
  String get stationUnavailable =>
      'This station is not available right now. Try another one.';

  @override
  String get sleepTitle => 'Sleep';

  @override
  String sleepRemainingTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sleep: $count minutes left',
      one: 'Sleep: 1 minute left',
    );
    return '$_temp0';
  }

  @override
  String get sleepHeading => 'Turn the radio off automatically in:';

  @override
  String sleepRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min left',
      one: '1 min left',
    );
    return '$_temp0';
  }

  @override
  String get sleepOff => 'Keep playing';

  @override
  String sleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get stationsTitle => 'Stations';

  @override
  String get searchStation => 'Search stations';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noStationsHere => 'No stations here yet.';

  @override
  String get noStationFound => 'No stations found.';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get aboutIconLabel => 'Nice Radio icon';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get featureState => 'The main stations in your state';

  @override
  String get featureEasy => 'Features designed to keep things simple';

  @override
  String get featureFavorites => 'Pick your favorite stations';

  @override
  String get featureSleep => 'Sleep timer to doze off with the radio on';

  @override
  String get featureNight => 'Night mode';

  @override
  String get featureVoice =>
      'Shortcuts and voice commands to play without touching the screen';

  @override
  String get aboutWhatTitle => 'What it is';

  @override
  String get aboutWhat =>
      'An internet radio made to be easy to use. On a single screen you pick a station, play and pause, adjust the volume and save your favorites.';

  @override
  String get aboutFeaturesTitle => 'Main features';

  @override
  String get aboutWhyTitle => 'Why it was made';

  @override
  String get aboutWhy =>
      'Nice Radio was born so that older people and people with disabilities can listen to the radio on their own: big buttons, easy-to-read text, colors chosen for low vision and color blindness, and support for screen readers and voice commands.';

  @override
  String get aboutSafeTitle => 'Safe and ad-free';

  @override
  String get aboutSafe =>
      'No ads, no sign-up and no password. Your location is used only once, just to find your state, and it is never stored or sent.';

  @override
  String get tapStationToStart => 'Tap a station to start listening.';

  @override
  String get noFavoritesYet =>
      'You have not added any favorite stations yet. Browse all stations and pick the ones you like best.';

  @override
  String get noStationsForState =>
      'No stations were found for your state right now. Tap the refresh icon below to try again.';

  @override
  String get fetchFailedRetry =>
      'Could not load the stations right now. Tap the refresh icon below to try again.';

  @override
  String get unknownStateTitle => 'We don\'t know your state yet';

  @override
  String get unknownStateMessage =>
      'Choose your country and state to see the stations in that region.';

  @override
  String get chooseMyState => 'Choose my state';

  @override
  String get copySongName => 'Copy song name';

  @override
  String get previousStation => 'Previous station';

  @override
  String get nextStation => 'Next station';

  @override
  String get retry => 'Try again';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get volumeTitle => 'VOLUME';

  @override
  String get volumeDown => 'Volume down';

  @override
  String get volumeUp => 'Volume up';

  @override
  String get chooseStation => 'Choose station';

  @override
  String get nowPlaying => 'NOW PLAYING';

  @override
  String get genericGenre => 'Radio';

  @override
  String get offlineTitle => 'Oh no!';

  @override
  String get offlineMessage =>
      'Some stations are off the air right now. Don\'t worry, try again later or explore the other options.';

  @override
  String get dontShowAgain => 'Don\'t show again';

  @override
  String get gotIt => 'Got it';

  @override
  String get playCurrentStation => 'Play current station';

  @override
  String yourStateFolder(String state) {
    return '$state (your state)';
  }
}
