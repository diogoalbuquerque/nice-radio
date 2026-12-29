import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @stateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Localização'**
  String get stateLabel;

  /// No description provided for @noStateChosen.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma escolhida'**
  String get noStateChosen;

  /// No description provided for @change.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get change;

  /// No description provided for @settingsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as configurações.'**
  String get settingsLoadError;

  /// No description provided for @dataUsedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dados usados'**
  String get dataUsedLabel;

  /// No description provided for @since.
  ///
  /// In pt, this message translates to:
  /// **'Desde {date}'**
  String since(String date);

  /// No description provided for @resetCounter.
  ///
  /// In pt, this message translates to:
  /// **'Zerar contador'**
  String get resetCounter;

  /// No description provided for @aboutLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get aboutLabel;

  /// No description provided for @aboutSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Nice Radio. Abrir detalhes do aplicativo'**
  String get aboutSemantics;

  /// No description provided for @appVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão do aplicativo'**
  String get appVersion;

  /// No description provided for @rateApp.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar o app'**
  String get rateApp;

  /// No description provided for @onboardingMessage.
  ///
  /// In pt, this message translates to:
  /// **'Que tal ouvir as rádios locais em poucos toques? Ative sua localização para encontrarmos as estações do seu estado e comece a favoritar suas preferidas.'**
  String get onboardingMessage;

  /// No description provided for @allowLocation.
  ///
  /// In pt, this message translates to:
  /// **'Permitir localização'**
  String get allowLocation;

  /// No description provided for @chooseFromList.
  ///
  /// In pt, this message translates to:
  /// **'Escolher na lista'**
  String get chooseFromList;

  /// No description provided for @areYouHere.
  ///
  /// In pt, this message translates to:
  /// **'Você está aqui?'**
  String get areYouHere;

  /// No description provided for @yesHere.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get yesHere;

  /// No description provided for @noOtherPlace.
  ///
  /// In pt, this message translates to:
  /// **'Não, escolher outro lugar'**
  String get noOtherPlace;

  /// No description provided for @whichCountry.
  ///
  /// In pt, this message translates to:
  /// **'Em que país você está?'**
  String get whichCountry;

  /// No description provided for @whichState.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o seu estado?'**
  String get whichState;

  /// No description provided for @whichRegion.
  ///
  /// In pt, this message translates to:
  /// **'Qual é a sua região?'**
  String get whichRegion;

  /// No description provided for @wholeCountry.
  ///
  /// In pt, this message translates to:
  /// **'Todo o país'**
  String get wholeCountry;

  /// No description provided for @changeCountry.
  ///
  /// In pt, this message translates to:
  /// **'Trocar país'**
  String get changeCountry;

  /// No description provided for @lightModeOn.
  ///
  /// In pt, this message translates to:
  /// **'Ativar modo claro'**
  String get lightModeOn;

  /// No description provided for @darkModeOn.
  ///
  /// In pt, this message translates to:
  /// **'Ativar modo noturno'**
  String get darkModeOn;

  /// No description provided for @favoritesTab.
  ///
  /// In pt, this message translates to:
  /// **'Favoritas'**
  String get favoritesTab;

  /// No description provided for @allTab.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get allTab;

  /// No description provided for @foundFavorites.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Foi encontrada 1 rádio favorita} other{Foram encontradas {count} Rádios favoritas}}'**
  String foundFavorites(int count);

  /// No description provided for @foundForState.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Foi encontrada 1 rádio para {state}} other{Foram encontradas {count} Rádios para {state}}}'**
  String foundForState(int count, String state);

  /// No description provided for @foundStations.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Foi encontrada 1 rádio} other{Foram encontradas {count} Rádios}}'**
  String foundStations(int count);

  /// No description provided for @searchingStations.
  ///
  /// In pt, this message translates to:
  /// **'Buscando rádios...'**
  String get searchingStations;

  /// No description provided for @fetchFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível buscar as rádios. Verifique sua internet.'**
  String get fetchFailed;

  /// No description provided for @stationUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Rádio não disponível no momento. Tente outra estação.'**
  String get stationUnavailable;

  /// No description provided for @sleepTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dormir'**
  String get sleepTitle;

  /// No description provided for @sleepRemainingTooltip.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Dormir: falta 1 minuto} other{Dormir: faltam {count} minutos}}'**
  String sleepRemainingTooltip(int count);

  /// No description provided for @sleepHeading.
  ///
  /// In pt, this message translates to:
  /// **'Desligar a rádio sozinha em:'**
  String get sleepHeading;

  /// No description provided for @sleepRemaining.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 min} other{Faltam {count} min}}'**
  String sleepRemaining(int count);

  /// No description provided for @sleepOff.
  ///
  /// In pt, this message translates to:
  /// **'Não desligar'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 minuto} other{{count} minutos}}'**
  String sleepMinutes(int count);

  /// No description provided for @stationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estações'**
  String get stationsTitle;

  /// No description provided for @searchStation.
  ///
  /// In pt, this message translates to:
  /// **'Buscar estação'**
  String get searchStation;

  /// No description provided for @clearSearch.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get clearSearch;

  /// No description provided for @noStationsHere.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma estação aqui ainda.'**
  String get noStationsHere;

  /// No description provided for @noStationFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma estação encontrada.'**
  String get noStationFound;

  /// No description provided for @removeFavorite.
  ///
  /// In pt, this message translates to:
  /// **'Remover dos favoritos'**
  String get removeFavorite;

  /// No description provided for @addFavorite.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar'**
  String get addFavorite;

  /// No description provided for @aboutIconLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ícone do Nice Radio'**
  String get aboutIconLabel;

  /// No description provided for @version.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String version(String version);

  /// No description provided for @featureState.
  ///
  /// In pt, this message translates to:
  /// **'As principais estações do seu estado'**
  String get featureState;

  /// No description provided for @featureEasy.
  ///
  /// In pt, this message translates to:
  /// **'Funcionalidades pensadas para facilitar'**
  String get featureEasy;

  /// No description provided for @featureFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Escolha suas estações favoritas'**
  String get featureFavorites;

  /// No description provided for @featureSleep.
  ///
  /// In pt, this message translates to:
  /// **'Temporizador para dormir ouvindo rádio'**
  String get featureSleep;

  /// No description provided for @featureNight.
  ///
  /// In pt, this message translates to:
  /// **'Modo noturno'**
  String get featureNight;

  /// No description provided for @featureVoice.
  ///
  /// In pt, this message translates to:
  /// **'Atalhos e comandos de voz para tocar sem mexer na tela'**
  String get featureVoice;

  /// No description provided for @aboutWhatTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que é'**
  String get aboutWhatTitle;

  /// No description provided for @aboutWhat.
  ///
  /// In pt, this message translates to:
  /// **'Um rádio de internet feito para ser fácil de usar. Em uma única tela você escolhe a estação, toca e pausa, ajusta o volume e guarda suas favoritas.'**
  String get aboutWhat;

  /// No description provided for @aboutFeaturesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Principais funções'**
  String get aboutFeaturesTitle;

  /// No description provided for @aboutWhyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que foi criado'**
  String get aboutWhyTitle;

  /// No description provided for @aboutWhy.
  ///
  /// In pt, this message translates to:
  /// **'O Nice Radio nasceu para que idosos e pessoas com deficiência consigam ouvir rádio com autonomia: botões grandes, letras fáceis de ler, cores pensadas para quem tem baixa visão ou daltonismo, e compatibilidade com leitores de tela e comandos de voz.'**
  String get aboutWhy;

  /// No description provided for @aboutSafeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seguro e sem propagandas'**
  String get aboutSafeTitle;

  /// No description provided for @aboutSafe.
  ///
  /// In pt, this message translates to:
  /// **'Sem anúncios, sem cadastro e sem senha. Sua localização é usada uma única vez, só para descobrir o seu estado, e não é guardada nem enviada.'**
  String get aboutSafe;

  /// No description provided for @tapStationToStart.
  ///
  /// In pt, this message translates to:
  /// **'Toque em uma rádio para começar a ouvir.'**
  String get tapStationToStart;

  /// No description provided for @noFavoritesYet.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não adicionou nenhuma estação favorita. Navegue entre todas as estações e escolha as suas preferidas.'**
  String get noFavoritesYet;

  /// No description provided for @noStationsForState.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma estação foi encontrada para o seu estado no momento. Toque no ícone de atualizar abaixo para tentar novamente.'**
  String get noStationsForState;

  /// No description provided for @fetchFailedRetry.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível buscar as rádios agora. Toque no ícone de atualizar abaixo para tentar novamente.'**
  String get fetchFailedRetry;

  /// No description provided for @unknownStateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não sabemos o seu estado'**
  String get unknownStateTitle;

  /// No description provided for @unknownStateMessage.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o seu país e o seu estado para vermos as rádios da sua região.'**
  String get unknownStateMessage;

  /// No description provided for @chooseMyState.
  ///
  /// In pt, this message translates to:
  /// **'Escolher meu estado'**
  String get chooseMyState;

  /// No description provided for @copySongName.
  ///
  /// In pt, this message translates to:
  /// **'Copiar nome da música'**
  String get copySongName;

  /// No description provided for @previousStation.
  ///
  /// In pt, this message translates to:
  /// **'Estação anterior'**
  String get previousStation;

  /// No description provided for @nextStation.
  ///
  /// In pt, this message translates to:
  /// **'Próxima estação'**
  String get nextStation;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get retry;

  /// No description provided for @pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In pt, this message translates to:
  /// **'Tocar'**
  String get play;

  /// No description provided for @volumeTitle.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get volumeTitle;

  /// No description provided for @volumeDown.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir volume'**
  String get volumeDown;

  /// No description provided for @volumeUp.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar volume'**
  String get volumeUp;

  /// No description provided for @chooseStation.
  ///
  /// In pt, this message translates to:
  /// **'Escolher estação'**
  String get chooseStation;

  /// No description provided for @nowPlaying.
  ///
  /// In pt, this message translates to:
  /// **'TOCANDO AGORA'**
  String get nowPlaying;

  /// No description provided for @genericGenre.
  ///
  /// In pt, this message translates to:
  /// **'Rádio'**
  String get genericGenre;

  /// No description provided for @offlineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ah, não!'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In pt, this message translates to:
  /// **'Algumas estações estão fora do ar agora. Não se preocupe, tente novamente mais tarde ou explore as outras opções disponíveis.'**
  String get offlineMessage;

  /// No description provided for @dontShowAgain.
  ///
  /// In pt, this message translates to:
  /// **'Não mostrar novamente'**
  String get dontShowAgain;

  /// No description provided for @gotIt.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get gotIt;

  /// No description provided for @playCurrentStation.
  ///
  /// In pt, this message translates to:
  /// **'Tocar rádio atual'**
  String get playCurrentStation;

  /// No description provided for @yourStateFolder.
  ///
  /// In pt, this message translates to:
  /// **'{state} (seu estado)'**
  String yourStateFolder(String state);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
