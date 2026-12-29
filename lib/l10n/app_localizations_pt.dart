// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get back => 'Voltar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get stateLabel => 'Localização';

  @override
  String get noStateChosen => 'Nenhuma escolhida';

  @override
  String get change => 'Trocar';

  @override
  String get settingsLoadError => 'Não foi possível carregar as configurações.';

  @override
  String get dataUsedLabel => 'Dados usados';

  @override
  String since(String date) {
    return 'Desde $date';
  }

  @override
  String get resetCounter => 'Zerar contador';

  @override
  String get aboutLabel => 'Sobre';

  @override
  String get aboutSemantics =>
      'Sobre o Nice Radio. Abrir detalhes do aplicativo';

  @override
  String get appVersion => 'Versão do aplicativo';

  @override
  String get rateApp => 'Avaliar o app';

  @override
  String get onboardingMessage =>
      'Que tal ouvir as rádios locais em poucos toques? Ative sua localização para encontrarmos as estações do seu estado e comece a favoritar suas preferidas.';

  @override
  String get allowLocation => 'Permitir localização';

  @override
  String get chooseFromList => 'Escolher na lista';

  @override
  String get areYouHere => 'Você está aqui?';

  @override
  String get yesHere => 'Sim';

  @override
  String get noOtherPlace => 'Não, escolher outro lugar';

  @override
  String get whichCountry => 'Em que país você está?';

  @override
  String get whichState => 'Qual é o seu estado?';

  @override
  String get whichRegion => 'Qual é a sua região?';

  @override
  String get wholeCountry => 'Todo o país';

  @override
  String get changeCountry => 'Trocar país';

  @override
  String get lightModeOn => 'Ativar modo claro';

  @override
  String get darkModeOn => 'Ativar modo noturno';

  @override
  String get favoritesTab => 'Favoritas';

  @override
  String get allTab => 'Todas';

  @override
  String foundFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Foram encontradas $count Rádios favoritas',
      one: 'Foi encontrada 1 rádio favorita',
    );
    return '$_temp0';
  }

  @override
  String foundForState(int count, String state) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Foram encontradas $count Rádios para $state',
      one: 'Foi encontrada 1 rádio para $state',
    );
    return '$_temp0';
  }

  @override
  String foundStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Foram encontradas $count Rádios',
      one: 'Foi encontrada 1 rádio',
    );
    return '$_temp0';
  }

  @override
  String get searchingStations => 'Buscando rádios...';

  @override
  String get fetchFailed =>
      'Não foi possível buscar as rádios. Verifique sua internet.';

  @override
  String get stationUnavailable =>
      'Rádio não disponível no momento. Tente outra estação.';

  @override
  String get sleepTitle => 'Dormir';

  @override
  String sleepRemainingTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dormir: faltam $count minutos',
      one: 'Dormir: falta 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get sleepHeading => 'Desligar a rádio sozinha em:';

  @override
  String sleepRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count min',
      one: 'Falta 1 min',
    );
    return '$_temp0';
  }

  @override
  String get sleepOff => 'Não desligar';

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
  String get stationsTitle => 'Estações';

  @override
  String get searchStation => 'Buscar estação';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get noStationsHere => 'Nenhuma estação aqui ainda.';

  @override
  String get noStationFound => 'Nenhuma estação encontrada.';

  @override
  String get removeFavorite => 'Remover dos favoritos';

  @override
  String get addFavorite => 'Favoritar';

  @override
  String get aboutIconLabel => 'Ícone do Nice Radio';

  @override
  String version(String version) {
    return 'Versão $version';
  }

  @override
  String get featureState => 'As principais estações do seu estado';

  @override
  String get featureEasy => 'Funcionalidades pensadas para facilitar';

  @override
  String get featureFavorites => 'Escolha suas estações favoritas';

  @override
  String get featureSleep => 'Temporizador para dormir ouvindo rádio';

  @override
  String get featureNight => 'Modo noturno';

  @override
  String get featureVoice =>
      'Atalhos e comandos de voz para tocar sem mexer na tela';

  @override
  String get aboutWhatTitle => 'O que é';

  @override
  String get aboutWhat =>
      'Um rádio de internet feito para ser fácil de usar. Em uma única tela você escolhe a estação, toca e pausa, ajusta o volume e guarda suas favoritas.';

  @override
  String get aboutFeaturesTitle => 'Principais funções';

  @override
  String get aboutWhyTitle => 'Por que foi criado';

  @override
  String get aboutWhy =>
      'O Nice Radio nasceu para que idosos e pessoas com deficiência consigam ouvir rádio com autonomia: botões grandes, letras fáceis de ler, cores pensadas para quem tem baixa visão ou daltonismo, e compatibilidade com leitores de tela e comandos de voz.';

  @override
  String get aboutSafeTitle => 'Seguro e sem propagandas';

  @override
  String get aboutSafe =>
      'Sem anúncios, sem cadastro e sem senha. Sua localização é usada uma única vez, só para descobrir o seu estado, e não é guardada nem enviada.';

  @override
  String get tapStationToStart => 'Toque em uma rádio para começar a ouvir.';

  @override
  String get noFavoritesYet =>
      'Você ainda não adicionou nenhuma estação favorita. Navegue entre todas as estações e escolha as suas preferidas.';

  @override
  String get noStationsForState =>
      'Nenhuma estação foi encontrada para o seu estado no momento. Toque no ícone de atualizar abaixo para tentar novamente.';

  @override
  String get fetchFailedRetry =>
      'Não foi possível buscar as rádios agora. Toque no ícone de atualizar abaixo para tentar novamente.';

  @override
  String get unknownStateTitle => 'Ainda não sabemos o seu estado';

  @override
  String get unknownStateMessage =>
      'Escolha o seu país e o seu estado para vermos as rádios da sua região.';

  @override
  String get chooseMyState => 'Escolher meu estado';

  @override
  String get copySongName => 'Copiar nome da música';

  @override
  String get previousStation => 'Estação anterior';

  @override
  String get nextStation => 'Próxima estação';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get pause => 'Pausar';

  @override
  String get play => 'Tocar';

  @override
  String get volumeTitle => 'VOLUME';

  @override
  String get volumeDown => 'Diminuir volume';

  @override
  String get volumeUp => 'Aumentar volume';

  @override
  String get chooseStation => 'Escolher estação';

  @override
  String get nowPlaying => 'TOCANDO AGORA';

  @override
  String get genericGenre => 'Rádio';

  @override
  String get offlineTitle => 'Ah, não!';

  @override
  String get offlineMessage =>
      'Algumas estações estão fora do ar agora. Não se preocupe, tente novamente mais tarde ou explore as outras opções disponíveis.';

  @override
  String get dontShowAgain => 'Não mostrar novamente';

  @override
  String get gotIt => 'Entendi';

  @override
  String get playCurrentStation => 'Tocar rádio atual';

  @override
  String yourStateFolder(String state) {
    return '$state (seu estado)';
  }
}
