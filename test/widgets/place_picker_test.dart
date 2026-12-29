import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nice_radio/l10n/l10n.dart';
import 'package:nice_radio/providers/stations_provider.dart';
import 'package:nice_radio/screens/onboarding_screen.dart';
import 'package:nice_radio/services/location_service.dart';
import 'package:nice_radio/services/station_list_service.dart';
import 'package:nice_radio/services/storage_service.dart';
import 'package:nice_radio/utils/places.dart';
import 'package:nice_radio/widgets/place_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeService extends StationListService {
  final Set<String>? available;
  _FakeService(this.available);

  @override
  Future<Set<String>?> fetchAvailableRegions() async => available;
}

class _FakeLocation extends LocationService {
  final String region;
  _FakeLocation(this.region);

  @override
  Future<({Country country, String? region})?> resolvePlace() async =>
      (country: Places.countryOf(region)!, region: region);
}

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {Set<String>? available, double textScale = 1, String? gps}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        stationListServiceProvider.overrideWithValue(_FakeService(available)),
        if (gps != null) locationServiceProvider.overrideWithValue(_FakeLocation(gps)),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: child),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('country, then state, hiding the states with no stations', (tester) async {
    String? picked;
    await pump(tester, PlacePicker(onPick: (c) => picked = c, onBack: () {}), available: {'UY-MO', 'UY-SA'});
    expect(find.text('Em que país você está?'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Uruguai'), 200);
    await tester.tap(find.text('Uruguai'));
    await tester.pumpAndSettle();

    expect(find.text('Salto'), findsOneWidget);
    expect(find.text('San José'), findsNothing);
    await tester.tap(find.text('Montevideo'));
    expect(picked, 'UY-MO');
  });

  testWidgets('offline shows every state', (tester) async {
    await pump(tester, PlacePicker(initialCountry: Places.country('BO'), onPick: (_) {}, onBack: () {}));
    expect(find.text('Pando'), findsOneWidget);

    await pump(tester, PlacePicker(key: UniqueKey(), initialCountry: Places.country('BR'), onPick: (_) {}, onBack: () {}));
    expect(find.text('Acre'), findsOneWidget);
  });

  testWidgets('back from the country list returns to the states, then leaves', (tester) async {
    var left = 0;
    await pump(tester, PlacePicker(initialCountry: Places.country('BR'), onPick: (_) {}, onBack: () => left++));
    await tester.tap(find.text('Trocar país'));
    await tester.pumpAndSettle();
    expect(find.text('Em que país você está?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Qual é a sua localização?'), findsOneWidget);
    expect(left, 0);
    await tester.tap(find.byIcon(Icons.arrow_back));
    expect(left, 1);
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, PlacePicker(initialCountry: Places.country('CL'), onPick: (_) {}, onBack: () {}), textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Trocar país'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding asks for another state when the one found has no stations', (tester) async {
    for (final (gps, shown) in [('EC-A', 'Azuay, Equador'), ('EC-E', 'Equador')]) {
      await pump(tester, OnboardingScreen(key: UniqueKey()), available: {'EC-A'}, gps: gps);
      await tester.tap(find.text('Permitir localização'));
      await tester.pumpAndSettle();
      expect(find.text(shown), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('onboarding without a location', () {
    Future<void> open(WidgetTester tester, Locale phone, {double textScale = 1}) async {
      SharedPreferences.setMockInitialValues({});
      // The phone's location is off ("isLocationServiceEnabled" -> false).
      const geolocator = MethodChannel('flutter.baseflow.com/geolocator');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(geolocator, (_) async => false);
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(geolocator, null));
      tester.platformDispatcher.localeTestValue = phone;
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await pump(tester, const OnboardingScreen(), textScale: textScale);
    }

    testWidgets('suggests the phone\'s country, then asks for the state', (tester) async {
      await open(tester, const Locale('es', 'UY'));
      await tester.tap(find.text('Permitir localização'));
      await tester.pumpAndSettle();
      expect(find.text('Você está aqui?'), findsOneWidget);
      expect(find.text('Uruguai'), findsOneWidget);

      await tester.tap(find.text('Sim'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Montevideo'), 200);
      await tester.tap(find.text('Montevideo'));
      await tester.pumpAndSettle();
      expect(await StorageService().getSelectedState(), 'UY-MO');
      expect(await StorageService().getOnboardingDone(), isTrue);
    });

    testWidgets('"no" opens the country list', (tester) async {
      await open(tester, const Locale('pt', 'BR'));
      await tester.tap(find.text('Permitir localização'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Não, escolher outro lugar'));
      await tester.pumpAndSettle();
      expect(find.text('Em que país você está?'), findsOneWidget);
    });

    testWidgets('a phone from an unsupported country goes straight to the list', (tester) async {
      await open(tester, const Locale('fr', 'FR'));
      await tester.tap(find.text('Permitir localização'));
      await tester.pumpAndSettle();
      expect(find.text('Em que país você está?'), findsOneWidget);
    });

    testWidgets('fits a small phone with very large text', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, const Locale('pt', 'BR'), textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Permitir localização'));
      await tester.tap(find.text('Permitir localização'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
