// Every place the app has stations for: 11 countries and their states.
//
// A place is identified by the code of its list on the CDN (`v1/<code>.json`),
// never by its name: names repeat across countries (Amazonas is in Brazil and
// Venezuela, Santa Cruz in Argentina and Bolivia). Codes match
// `tool/build_stations.py` (checked by `tool/test_build_stations.py`):
//   "SP"     a Brazilian state (bare: what older installed apps ask for);
//   "UY-MO"  a state of another country;
//   "UY"     a whole country other than Brazil. It also has the stations whose
//            state nobody knows, so it must stay reachable.

class Region {
  final String code;
  final String name;

  /// Other spellings phones' geocoders return for it.
  final List<String> aliases;

  const Region(this.code, this.name, [this.aliases = const []]);
}

class Country {
  /// ISO 3166-1, as geocoders and phone settings report it.
  final String code;
  final String flag;
  final String namePt, nameEn, nameEs;

  /// Language its state names are written in, to ask the geocoder for them.
  final String language;
  final List<Region> regions;

  const Country(this.code, this.flag, this.namePt, this.nameEn, this.nameEs, this.language, this.regions);

  /// [localeName] is the app's language ("pt", "en", "es").
  String name(String localeName) => localeName.startsWith('pt')
      ? namePt
      : localeName.startsWith('es')
          ? nameEs
          : nameEn;

  /// The code of its country-wide list; Brazil has none, only states.
  String? get wholeCode => code == 'BR' ? null : code;

  /// Whether people there call the regions "states".
  bool get hasStates => const {'BR', 'US', 'MX', 'VE'}.contains(code);
}

class Places {
  Places._();

  static Country? country(String? countryCode) => _countryByCode[countryCode?.toUpperCase()];

  /// The country a list code belongs to; null for an unknown code.
  static Country? countryOf(String? code) => code == null ? null : _regionByCode[code]?.$1 ?? _wholeCountry(code);

  static Country? _wholeCountry(String code) => code == 'BR' ? null : _countryByCode[code];

  /// What to show for [code]: the state's name, or the country's.
  static String label(String code, String localeName) =>
      _regionByCode[code]?.$2.name ?? _wholeCountry(code)?.name(localeName) ?? code;

  /// "São Paulo, Brasil"; just "Uruguai" for a whole country.
  static String fullLabel(String code, String localeName) {
    final region = _regionByCode[code];
    return region == null ? label(code, localeName) : '${region.$2.name}, ${region.$1.name(localeName)}';
  }

  /// Short prefix people recognize ("RJ", "CA"); null where codes mean nothing
  /// to them (Lisbon is "11").
  static String? abbreviation(String? code) => switch (countryOf(code)?.code) {
        'BR' => code,
        'US' when code!.length > 2 => code.substring(3),
        _ => null,
      };

  /// Name for usage reports: Brazilian states by name, as always; the rest by
  /// code, because names repeat.
  static String reportName(String code) => countryOf(code)?.code == 'BR' ? label(code, 'pt') : code;

  /// Up to version 1.1.1 the app saved the Brazilian state's *name*.
  static String? fromSaved(String? saved) {
    if (saved == null || countryOf(saved) != null) return saved;
    return regionFor(countries.first, saved);
  }

  /// The code of [country]'s state that a geocoder calls [raw], or null.
  /// Only whole-name matches (ignoring accents, case and words like "Provincia
  /// de"): a loose match would silently show another state's stations.
  static String? regionFor(Country country, String? raw) {
    if (raw == null) return null;
    final exact = _fold(raw);
    if (exact.isEmpty) return null;
    for (final wanted in {exact, exact.replaceFirst(_kindOfRegion, '').replaceFirst(_kindOfRegionAfter, '')}) {
      for (final region in country.regions) {
        if (_fold(region.name) == wanted || region.aliases.any((a) => _fold(a) == wanted)) return region.code;
        // Phones do say "SP" and "CA"; other countries' codes are never shown.
        if (abbreviation(region.code)?.toLowerCase() == wanted) return region.code;
      }
    }
    return null;
  }

  static final _kindOfRegion =
      RegExp(r'^(provincia|departamento|region|estado|distrito|state|province|department)( (de|del|do|da|of))?( (la|los|las|el))? ');
  static final _kindOfRegionAfter = RegExp(r' (province|department|region|state|district)$');

  static String _fold(String input) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final folded = input.toLowerCase().split('').map((c) {
      final i = from.indexOf(c);
      return i < 0 ? c : to[i];
    }).join();
    return folded.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static final Map<String, Country> _countryByCode = {for (final c in countries) c.code: c};
  static final Map<String, (Country, Region)> _regionByCode = {
    for (final c in countries)
      for (final r in c.regions) r.code: (c, r),
  };

  /// Brazil first (most of the audience), then alphabetical in Portuguese.
  static const List<Country> countries = [
    Country('BR', '🇧🇷', 'Brasil', 'Brazil', 'Brasil', 'pt', [
      Region('AC', 'Acre'),
      Region('AL', 'Alagoas'),
      Region('AP', 'Amapá'),
      Region('AM', 'Amazonas'),
      Region('BA', 'Bahia'),
      Region('CE', 'Ceará'),
      Region('DF', 'Distrito Federal'),
      Region('ES', 'Espírito Santo'),
      Region('GO', 'Goiás'),
      Region('MA', 'Maranhão'),
      Region('MT', 'Mato Grosso'),
      Region('MS', 'Mato Grosso do Sul'),
      Region('MG', 'Minas Gerais'),
      Region('PA', 'Pará'),
      Region('PB', 'Paraíba'),
      Region('PR', 'Paraná'),
      Region('PE', 'Pernambuco'),
      Region('PI', 'Piauí'),
      Region('RJ', 'Rio de Janeiro'),
      Region('RN', 'Rio Grande do Norte'),
      Region('RS', 'Rio Grande do Sul'),
      Region('RO', 'Rondônia'),
      Region('RR', 'Roraima'),
      Region('SC', 'Santa Catarina'),
      Region('SP', 'São Paulo'),
      Region('SE', 'Sergipe'),
      Region('TO', 'Tocantins'),
    ]),
    Country('AR', '🇦🇷', 'Argentina', 'Argentina', 'Argentina', 'es', [
      Region('AR-B', 'Buenos Aires (provincia)', ['Buenos Aires']),
      Region('AR-K', 'Catamarca'),
      Region('AR-H', 'Chaco'),
      Region('AR-U', 'Chubut'),
      Region('AR-C', 'Ciudad de Buenos Aires', ['Ciudad Autónoma de Buenos Aires', 'CABA', 'Buenos Aires F.D.']),
      Region('AR-X', 'Córdoba'),
      Region('AR-W', 'Corrientes'),
      Region('AR-E', 'Entre Ríos'),
      Region('AR-P', 'Formosa'),
      Region('AR-Y', 'Jujuy'),
      Region('AR-L', 'La Pampa'),
      Region('AR-F', 'La Rioja'),
      Region('AR-M', 'Mendoza'),
      Region('AR-N', 'Misiones'),
      Region('AR-Q', 'Neuquén'),
      Region('AR-R', 'Río Negro'),
      Region('AR-A', 'Salta'),
      Region('AR-J', 'San Juan'),
      Region('AR-D', 'San Luis'),
      Region('AR-Z', 'Santa Cruz'),
      Region('AR-S', 'Santa Fe'),
      Region('AR-G', 'Santiago del Estero'),
      Region('AR-V', 'Tierra del Fuego', ['Tierra del Fuego, Antártida e Islas del Atlántico Sur']),
      Region('AR-T', 'Tucumán'),
    ]),
    Country('BO', '🇧🇴', 'Bolívia', 'Bolivia', 'Bolivia', 'es', [
      Region('BO-B', 'Beni', ['El Beni']),
      Region('BO-H', 'Chuquisaca'),
      Region('BO-C', 'Cochabamba'),
      Region('BO-L', 'La Paz'),
      Region('BO-O', 'Oruro'),
      Region('BO-N', 'Pando'),
      Region('BO-P', 'Potosí'),
      Region('BO-S', 'Santa Cruz'),
      Region('BO-T', 'Tarija'),
    ]),
    Country('CL', '🇨🇱', 'Chile', 'Chile', 'Chile', 'es', [
      Region('CL-AN', 'Antofagasta'),
      Region('CL-AP', 'Arica y Parinacota'),
      Region('CL-AT', 'Atacama'),
      Region('CL-AI', 'Aysén', ['Aisén']),
      Region('CL-BI', 'Biobío'),
      Region('CL-CO', 'Coquimbo'),
      Region('CL-AR', 'La Araucanía', ['Araucanía']),
      Region('CL-LL', 'Los Lagos'),
      Region('CL-LR', 'Los Ríos'),
      Region('CL-MA', 'Magallanes', ['Magallanes y de la Antártica Chilena', 'Magallanes y la Antártica Chilena']),
      Region('CL-ML', 'Maule'),
      Region('CL-NB', 'Ñuble'),
      Region('CL-LI', "O'Higgins", ["Libertador General Bernardo O'Higgins"]),
      Region('CL-RM', 'Santiago (Región Metropolitana)', ['Metropolitana de Santiago', 'Región Metropolitana', 'Santiago Metropolitan']),
      Region('CL-TA', 'Tarapacá'),
      Region('CL-VS', 'Valparaíso'),
    ]),
    Country('EC', '🇪🇨', 'Equador', 'Ecuador', 'Ecuador', 'es', [
      Region('EC-A', 'Azuay'),
      Region('EC-B', 'Bolívar'),
      Region('EC-F', 'Cañar'),
      Region('EC-C', 'Carchi'),
      Region('EC-H', 'Chimborazo'),
      Region('EC-X', 'Cotopaxi'),
      Region('EC-O', 'El Oro'),
      Region('EC-E', 'Esmeraldas'),
      Region('EC-W', 'Galápagos'),
      Region('EC-G', 'Guayas'),
      Region('EC-I', 'Imbabura'),
      Region('EC-L', 'Loja'),
      Region('EC-R', 'Los Ríos'),
      Region('EC-M', 'Manabí'),
      Region('EC-S', 'Morona Santiago'),
      Region('EC-N', 'Napo'),
      Region('EC-D', 'Orellana'),
      Region('EC-Y', 'Pastaza'),
      Region('EC-P', 'Pichincha'),
      Region('EC-SE', 'Santa Elena'),
      Region('EC-SD', 'Santo Domingo', ['Santo Domingo de los Tsáchilas']),
      Region('EC-U', 'Sucumbíos'),
      Region('EC-T', 'Tungurahua'),
      Region('EC-Z', 'Zamora Chinchipe'),
    ]),
    Country('US', '🇺🇸', 'Estados Unidos', 'United States', 'Estados Unidos', 'en', [
      Region('US-AL', 'Alabama'),
      Region('US-AK', 'Alaska'),
      Region('US-AZ', 'Arizona'),
      Region('US-AR', 'Arkansas'),
      Region('US-CA', 'California'),
      Region('US-CO', 'Colorado'),
      Region('US-CT', 'Connecticut'),
      Region('US-DE', 'Delaware'),
      Region('US-DC', 'District of Columbia'),
      Region('US-FL', 'Florida'),
      Region('US-GA', 'Georgia'),
      Region('US-HI', 'Hawaii'),
      Region('US-ID', 'Idaho'),
      Region('US-IL', 'Illinois'),
      Region('US-IN', 'Indiana'),
      Region('US-IA', 'Iowa'),
      Region('US-KS', 'Kansas'),
      Region('US-KY', 'Kentucky'),
      Region('US-LA', 'Louisiana'),
      Region('US-ME', 'Maine'),
      Region('US-MD', 'Maryland'),
      Region('US-MA', 'Massachusetts'),
      Region('US-MI', 'Michigan'),
      Region('US-MN', 'Minnesota'),
      Region('US-MS', 'Mississippi'),
      Region('US-MO', 'Missouri'),
      Region('US-MT', 'Montana'),
      Region('US-NE', 'Nebraska'),
      Region('US-NV', 'Nevada'),
      Region('US-NH', 'New Hampshire'),
      Region('US-NJ', 'New Jersey'),
      Region('US-NM', 'New Mexico'),
      Region('US-NY', 'New York'),
      Region('US-NC', 'North Carolina'),
      Region('US-ND', 'North Dakota'),
      Region('US-OH', 'Ohio'),
      Region('US-OK', 'Oklahoma'),
      Region('US-OR', 'Oregon'),
      Region('US-PA', 'Pennsylvania'),
      Region('US-RI', 'Rhode Island'),
      Region('US-SC', 'South Carolina'),
      Region('US-SD', 'South Dakota'),
      Region('US-TN', 'Tennessee'),
      Region('US-TX', 'Texas'),
      Region('US-UT', 'Utah'),
      Region('US-VT', 'Vermont'),
      Region('US-VA', 'Virginia'),
      Region('US-WA', 'Washington'),
      Region('US-WV', 'West Virginia'),
      Region('US-WI', 'Wisconsin'),
      Region('US-WY', 'Wyoming'),
    ]),
    Country('MX', '🇲🇽', 'México', 'Mexico', 'México', 'es', [
      Region('MX-AGU', 'Aguascalientes'),
      Region('MX-BCN', 'Baja California'),
      Region('MX-BCS', 'Baja California Sur'),
      Region('MX-CAM', 'Campeche'),
      Region('MX-CHP', 'Chiapas'),
      Region('MX-CHH', 'Chihuahua'),
      Region('MX-CMX', 'Ciudad de México', ['CDMX', 'Mexico City']),
      Region('MX-COA', 'Coahuila', ['Coahuila de Zaragoza']),
      Region('MX-COL', 'Colima'),
      Region('MX-DUR', 'Durango'),
      Region('MX-MEX', 'Estado de México', ['México', 'State of Mexico']),
      Region('MX-GUA', 'Guanajuato'),
      Region('MX-GRO', 'Guerrero'),
      Region('MX-HID', 'Hidalgo'),
      Region('MX-JAL', 'Jalisco'),
      Region('MX-MIC', 'Michoacán', ['Michoacán de Ocampo']),
      Region('MX-MOR', 'Morelos'),
      Region('MX-NAY', 'Nayarit'),
      Region('MX-NLE', 'Nuevo León'),
      Region('MX-OAX', 'Oaxaca'),
      Region('MX-PUE', 'Puebla'),
      Region('MX-QUE', 'Querétaro'),
      Region('MX-ROO', 'Quintana Roo'),
      Region('MX-SLP', 'San Luis Potosí'),
      Region('MX-SIN', 'Sinaloa'),
      Region('MX-SON', 'Sonora'),
      Region('MX-TAB', 'Tabasco'),
      Region('MX-TAM', 'Tamaulipas'),
      Region('MX-TLA', 'Tlaxcala'),
      Region('MX-VER', 'Veracruz', ['Veracruz de Ignacio de la Llave']),
      Region('MX-YUC', 'Yucatán'),
      Region('MX-ZAC', 'Zacatecas'),
    ]),
    Country('PT', '🇵🇹', 'Portugal', 'Portugal', 'Portugal', 'pt', [
      Region('PT-20', 'Açores', ['Região Autónoma dos Açores']),
      Region('PT-01', 'Aveiro'),
      Region('PT-02', 'Beja'),
      Region('PT-03', 'Braga'),
      Region('PT-04', 'Bragança'),
      Region('PT-05', 'Castelo Branco'),
      Region('PT-06', 'Coimbra'),
      Region('PT-07', 'Évora'),
      Region('PT-08', 'Faro'),
      Region('PT-09', 'Guarda'),
      Region('PT-10', 'Leiria'),
      Region('PT-11', 'Lisboa', ['Lisbon']),
      Region('PT-30', 'Madeira', ['Região Autónoma da Madeira']),
      Region('PT-12', 'Portalegre'),
      Region('PT-13', 'Porto'),
      Region('PT-14', 'Santarém'),
      Region('PT-15', 'Setúbal'),
      Region('PT-16', 'Viana do Castelo'),
      Region('PT-17', 'Vila Real'),
      Region('PT-18', 'Viseu'),
    ]),
    Country('GB', '🇬🇧', 'Reino Unido', 'United Kingdom', 'Reino Unido', 'en', [
      Region('GB-ENG', 'England'),
      Region('GB-NIR', 'Northern Ireland'),
      Region('GB-SCT', 'Scotland'),
      Region('GB-WLS', 'Wales'),
    ]),
    Country('UY', '🇺🇾', 'Uruguai', 'Uruguay', 'Uruguay', 'es', [
      Region('UY-AR', 'Artigas'),
      Region('UY-CA', 'Canelones'),
      Region('UY-CL', 'Cerro Largo'),
      Region('UY-CO', 'Colonia'),
      Region('UY-DU', 'Durazno'),
      Region('UY-FS', 'Flores'),
      Region('UY-FD', 'Florida'),
      Region('UY-LA', 'Lavalleja'),
      Region('UY-MA', 'Maldonado'),
      Region('UY-MO', 'Montevideo'),
      Region('UY-PA', 'Paysandú'),
      Region('UY-RN', 'Río Negro'),
      Region('UY-RV', 'Rivera'),
      Region('UY-RO', 'Rocha'),
      Region('UY-SA', 'Salto'),
      Region('UY-SJ', 'San José'),
      Region('UY-SO', 'Soriano'),
      Region('UY-TA', 'Tacuarembó'),
      Region('UY-TT', 'Treinta y Tres'),
    ]),
    Country('VE', '🇻🇪', 'Venezuela', 'Venezuela', 'Venezuela', 'es', [
      Region('VE-Z', 'Amazonas'),
      Region('VE-B', 'Anzoátegui'),
      Region('VE-C', 'Apure'),
      Region('VE-D', 'Aragua'),
      Region('VE-E', 'Barinas'),
      Region('VE-F', 'Bolívar'),
      Region('VE-G', 'Carabobo'),
      Region('VE-H', 'Cojedes'),
      Region('VE-Y', 'Delta Amacuro'),
      Region('VE-A', 'Distrito Capital', ['Caracas']),
      Region('VE-I', 'Falcón'),
      Region('VE-J', 'Guárico'),
      Region('VE-X', 'La Guaira', ['Vargas']),
      Region('VE-K', 'Lara'),
      Region('VE-L', 'Mérida'),
      Region('VE-M', 'Miranda'),
      Region('VE-N', 'Monagas'),
      Region('VE-O', 'Nueva Esparta'),
      Region('VE-P', 'Portuguesa'),
      Region('VE-R', 'Sucre'),
      Region('VE-S', 'Táchira'),
      Region('VE-T', 'Trujillo'),
      Region('VE-U', 'Yaracuy'),
      Region('VE-V', 'Zulia'),
    ]),
  ];
}
