import 'package:flutter_test/flutter_test.dart';
import 'package:nice_radio/utils/places.dart';

void main() {
  final brazil = Places.country('BR')!;
  String? region(String country, String? raw) => Places.regionFor(Places.country(country)!, raw);

  test('11 countries, 27 Brazilian states, no code used twice', () {
    expect(Places.countries, hasLength(11));
    expect(brazil.regions, hasLength(27));
    final codes = [
      for (final c in Places.countries) ...[?c.wholeCode, for (final r in c.regions) r.code],
    ];
    expect(codes.toSet(), hasLength(codes.length));
  });

  test('regionFor ignores accents, case and spaces, and accepts codes people use', () {
    for (final raw in ['São Paulo', 'SP', 'sao paulo', '  SÃO  PAULO ']) {
      expect(Places.regionFor(brazil, raw), 'SP');
    }
    expect(region('US', 'California'), 'US-CA');
    expect(region('US', 'CA'), 'US-CA');
  });

  test('regionFor understands how geocoders name regions abroad', () {
    expect(region('AR', 'Provincia de Córdoba'), 'AR-X');
    expect(region('AR', 'Provincia de Buenos Aires'), 'AR-B');
    expect(region('AR', 'Ciudad Autónoma de Buenos Aires'), 'AR-C');
    expect(region('CL', 'Región Metropolitana'), 'CL-RM');
    expect(region('CL', 'Región del Maule'), 'CL-ML');
    expect(region('MX', 'CDMX'), 'MX-CMX');
    expect(region('MX', 'Estado de México'), 'MX-MEX');
    expect(region('UY', 'Departamento de Montevideo'), 'UY-MO');
    expect(region('PT', 'Distrito de Lisboa'), 'PT-11');
    expect(region('GB', 'Scotland'), 'GB-SCT');
  });

  test('regionFor never guesses', () {
    for (final raw in [null, '', '   ', 'Not A Real Place', 'São Paulo, Brazil']) {
      expect(Places.regionFor(brazil, raw), isNull);
    }
    expect(region('PT', '11'), isNull); // an internal code, not a name
  });

  test('a state name saved by version 1.1.1 becomes its code', () {
    expect(Places.fromSaved('São Paulo'), 'SP');
    expect(Places.fromSaved('Amazonas'), 'AM'); // not Venezuela's
    expect(Places.fromSaved('VE-Z'), 'VE-Z');
    expect(Places.fromSaved('UY'), 'UY');
    expect(Places.fromSaved(null), isNull);
    expect(Places.fromSaved('Atlântida'), isNull);
  });

  test('labels, abbreviations and report names', () {
    expect(Places.fullLabel('SP', 'pt'), 'São Paulo, Brasil');
    expect(Places.fullLabel('US-CA', 'pt'), 'California, Estados Unidos');
    expect(Places.fullLabel('UY', 'en'), 'Uruguay');
    expect(Places.abbreviation('RJ'), 'RJ');
    expect(Places.abbreviation('US-CA'), 'CA');
    expect(Places.abbreviation('PT-11'), isNull);
    expect(Places.abbreviation('US'), isNull);
    expect(Places.reportName('AM'), 'Amazonas');
    expect(Places.reportName('VE-Z'), 'VE-Z');
  });
}
