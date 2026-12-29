// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get back => 'Atrás';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get stateLabel => 'Ubicación';

  @override
  String get noStateChosen => 'Ninguna elegida';

  @override
  String get change => 'Cambiar';

  @override
  String get settingsLoadError => 'No se pudieron cargar los ajustes.';

  @override
  String get dataUsedLabel => 'Datos usados';

  @override
  String since(String date) {
    return 'Desde el $date';
  }

  @override
  String get resetCounter => 'Reiniciar contador';

  @override
  String get aboutLabel => 'Acerca de';

  @override
  String get aboutSemantics =>
      'Acerca de Nice Radio. Abrir detalles de la aplicación';

  @override
  String get appVersion => 'Versión de la aplicación';

  @override
  String get rateApp => 'Calificar la aplicación';

  @override
  String get onboardingMessage =>
      '¿Qué tal escuchar las radios locales con pocos toques? Activa tu ubicación para encontrar las emisoras de tu región y guarda tus favoritas.';

  @override
  String get allowLocation => 'Permitir ubicación';

  @override
  String get chooseFromList => 'Elegir de la lista';

  @override
  String get areYouHere => '¿Estás aquí?';

  @override
  String get yesHere => 'Sí';

  @override
  String get noOtherPlace => 'No, elegir otro lugar';

  @override
  String get whichCountry => '¿En qué país estás?';

  @override
  String get whichState => '¿Cuál es tu estado?';

  @override
  String get whichRegion => '¿Cuál es tu región?';

  @override
  String get wholeCountry => 'Todo el país';

  @override
  String get changeCountry => 'Cambiar país';

  @override
  String get lightModeOn => 'Activar modo claro';

  @override
  String get darkModeOn => 'Activar modo nocturno';

  @override
  String get favoritesTab => 'Favoritas';

  @override
  String get allTab => 'Todas';

  @override
  String foundFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count radios favoritas',
      one: 'Se encontró 1 radio favorita',
    );
    return '$_temp0';
  }

  @override
  String foundForState(int count, String state) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count radios para $state',
      one: 'Se encontró 1 radio para $state',
    );
    return '$_temp0';
  }

  @override
  String foundStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count radios',
      one: 'Se encontró 1 radio',
    );
    return '$_temp0';
  }

  @override
  String get searchingStations => 'Buscando radios...';

  @override
  String get fetchFailed =>
      'No se pudieron buscar las radios. Revisa tu conexión a internet.';

  @override
  String get stationUnavailable =>
      'Esta radio no está disponible ahora. Prueba otra emisora.';

  @override
  String get sleepTitle => 'Dormir';

  @override
  String sleepRemainingTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dormir: faltan $count minutos',
      one: 'Dormir: falta 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get sleepHeading => 'Apagar la radio automáticamente en:';

  @override
  String sleepRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count min',
      one: 'Falta 1 min',
    );
    return '$_temp0';
  }

  @override
  String get sleepOff => 'No apagar';

  @override
  String sleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get stationsTitle => 'Emisoras';

  @override
  String get searchStation => 'Buscar emisora';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get noStationsHere => 'Todavía no hay emisoras aquí.';

  @override
  String get noStationFound => 'No se encontró ninguna emisora.';

  @override
  String get removeFavorite => 'Quitar de favoritas';

  @override
  String get addFavorite => 'Marcar como favorita';

  @override
  String get aboutIconLabel => 'Icono de Nice Radio';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get featureState => 'Las principales emisoras de tu estado';

  @override
  String get featureEasy => 'Funciones pensadas para facilitar el uso';

  @override
  String get featureFavorites => 'Elige tus emisoras favoritas';

  @override
  String get featureSleep => 'Temporizador para dormirte escuchando la radio';

  @override
  String get featureNight => 'Modo nocturno';

  @override
  String get featureVoice =>
      'Atajos y comandos de voz para escuchar sin tocar la pantalla';

  @override
  String get aboutWhatTitle => 'Qué es';

  @override
  String get aboutWhat =>
      'Una radio por internet hecha para ser fácil de usar. En una sola pantalla eliges la emisora, reproduces y pausas, ajustas el volumen y guardas tus favoritas.';

  @override
  String get aboutFeaturesTitle => 'Funciones principales';

  @override
  String get aboutWhyTitle => 'Por qué se creó';

  @override
  String get aboutWhy =>
      'Nice Radio nació para que las personas mayores y con discapacidad puedan escuchar la radio con autonomía: botones grandes, letras fáciles de leer, colores pensados para la baja visión y el daltonismo, y compatibilidad con lectores de pantalla y comandos de voz.';

  @override
  String get aboutSafeTitle => 'Seguro y sin publicidad';

  @override
  String get aboutSafe =>
      'Sin anuncios, sin registro y sin contraseña. Tu ubicación se usa una sola vez, solo para saber en qué estado estás, y no se guarda ni se envía.';

  @override
  String get tapStationToStart => 'Toca una radio para empezar a escuchar.';

  @override
  String get noFavoritesYet =>
      'Todavía no has añadido ninguna emisora favorita. Explora todas las emisoras y elige tus preferidas.';

  @override
  String get noStationsForState =>
      'Por ahora no se encontró ninguna emisora para tu estado. Toca el icono de actualizar abajo para intentarlo de nuevo.';

  @override
  String get fetchFailedRetry =>
      'No se pudieron buscar las radios ahora. Toca el icono de actualizar abajo para intentarlo de nuevo.';

  @override
  String get unknownStateTitle => 'Todavía no sabemos tu estado';

  @override
  String get unknownStateMessage =>
      'Elige tu país y tu estado para ver las radios de tu región.';

  @override
  String get chooseMyState => 'Elegir mi estado';

  @override
  String get copySongName => 'Copiar nombre de la canción';

  @override
  String get previousStation => 'Emisora anterior';

  @override
  String get nextStation => 'Emisora siguiente';

  @override
  String get retry => 'Intentar de nuevo';

  @override
  String get pause => 'Pausar';

  @override
  String get play => 'Reproducir';

  @override
  String get volumeTitle => 'VOLUMEN';

  @override
  String get volumeDown => 'Bajar volumen';

  @override
  String get volumeUp => 'Subir volumen';

  @override
  String get chooseStation => 'Elegir emisora';

  @override
  String get nowPlaying => 'SONANDO AHORA';

  @override
  String get genericGenre => 'Radio';

  @override
  String get offlineTitle => '¡Oh, no!';

  @override
  String get offlineMessage =>
      'Algunas emisoras están fuera del aire ahora. No te preocupes, inténtalo más tarde o explora las otras opciones.';

  @override
  String get dontShowAgain => 'No mostrar de nuevo';

  @override
  String get gotIt => 'Entendido';

  @override
  String get playCurrentStation => 'Reproducir radio actual';

  @override
  String yourStateFolder(String state) {
    return '$state (tu estado)';
  }
}
