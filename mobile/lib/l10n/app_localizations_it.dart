// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeViewPaywall => 'Visualizza abbonamenti';

  @override
  String homeGreeting(String name) {
    return 'Ciao, $name!';
  }

  @override
  String get homeGreetingFallback => 'Ciao!';

  @override
  String get homeUpcomingPlay => 'Riproduci';

  @override
  String get homeUpcomingTitle => 'Prossimo evento';

  @override
  String get homeChatWithPriest => 'Parla con The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Nessun transito importante nei prossimi 3 mesi.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Impossibile caricare i prossimi transiti. Riprova.';

  @override
  String get homeTransitOrbitLabel => 'Cronologia dei transiti';

  @override
  String get homeTransitOrbitToday => 'Ora';

  @override
  String get homeTransitOrbitTimingPast => 'Passato';

  @override
  String get homeTransitOrbitTimingOngoing => 'In corso';

  @override
  String get homeTransitOrbitTimingFuture => 'Futuro';

  @override
  String get homeTransitOrbitViewDetail => 'Vedi dettagli';

  @override
  String get homeTransitOrbitAsk => 'Chiedi di questo transito';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Casa $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'INGRESSO';

  @override
  String get homeTransitMilestoneExact => 'ESATTO';

  @override
  String get homeTransitMilestoneExit => 'USCITA';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Tema vedico',
      'other': 'Tema di astrologia siderale',
    });
    return 'Legame con il tema · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'un aspetto',
      'ingress': 'un evento',
      'event': 'un evento',
      'other': '$source',
    });
    return '$planet in $sign, in relazione con la casa $house tramite $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Periodo',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periodo',
      'antar': 'Sottoperiodo',
      'praty': 'Periodo minore',
      'other': 'Periodo',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String homeTransitChartPeriod(String tier, String lord) {
    return '$tier: $lord';
  }

  @override
  String homeTransitChartGovernedHouses(int count, String houses) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'governa le case $houses',
      one: 'governa la casa $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'posizione natale: casa $house';
  }

  @override
  String homeTransitChartMatch(
    String relation,
    String lord,
    String tier,
    String planet,
    String sign,
    int house,
  ) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'direct': 'diretto',
      'indirect': 'indiretto',
      'other': 'con il tema',
    });
    return 'Legame $_temp0 attraverso $lord ($tier) mentre $planet transita in $sign, casa $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Casa $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Periodo';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'Perché ti riguarda';

  @override
  String get copy => 'Copia';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attivo nei prossimi $count giorni',
      one: 'Attivo nel prossimo giorno',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Attivo alle $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Chiedi a The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet in $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet è passato da $fromSign a $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet è entrato in $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet ha iniziato il moto retrogrado in $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet ha ripreso il moto diretto in $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet è in $sign e attraversa una nuova fase del transito.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet è attualmente in $sign, portando i temi di $focus nel contesto di questo segno.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet è passato da $fromPosition a $toPosition: il transito si sposta così da un contesto a un altro.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet sta attraversando $nakshatra. Questa posizione aggiunge una sfumatura al modo in cui si esprimono i temi di $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra è governato da $ruler, quindi l’influenza di $ruler aggiunge una sfumatura al transito di $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet si trova nel pada $division di $nakshatra, che precisa ulteriormente come si esprime questa influenza nel nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet è passato dal nakshatra $fromNakshatra a $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet è entrato nel nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet è passato da $fromNakshatra a $toNakshatra in $sign. Il transito resta nello stesso segno, ma i temi di $focus assumono ora il carattere di $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet si trova ora in $toNakshatra, nel segno $sign. I temi di $focus si esprimono quindi attraverso il carattere di questo nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra è governato da $ruler, quindi l’influenza di $ruler aggiunge una sfumatura al modo in cui si esprime questo transito.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet si trova ora nel pada $pada di $toNakshatra, che precisa come si esprime l’influenza di questo nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet è passato dal pada $fromPada al pada $toPada di $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet è entrato nel pada $toPada di $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet ha cambiato pada all’interno di $nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet è passato dal pada $fromPada al pada $toPada di $nakshatra in $sign. È un cambiamento più sottile all’interno dello stesso nakshatra, che modifica il modo in cui si esprimono i temi di $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet si trova ora in un nuovo pada di $nakshatra in $sign. Questa posizione precisa il modo in cui si esprimono i temi di $focus, senza cambiare nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Usa questo cambiamento come spunto per riflettere sui temi che questo pianeta mette in risalto.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign rivolge la sua Drishti della casa $house verso $aspected in $aspectedSign. Questo aspetto mette in relazione diretta i temi di $aspecting con quelli di $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Attivo nelle prossime $count h';
  }

  @override
  String get transitDetailClose => 'Chiudi i dettagli del transito';

  @override
  String get transitDetailWesternNorthNode => 'Nodo Nord';

  @override
  String get transitDetailWesternSouthNode => 'Nodo Sud';

  @override
  String get transitDetailFocusSun => 'scopo, vitalità ed espressione di sé';

  @override
  String get transitDetailFocusMoon => 'emozioni, sicurezza e modo di reagire';

  @override
  String get transitDetailFocusMercury =>
      'pensiero, comunicazione e modo di elaborare le informazioni';

  @override
  String get transitDetailFocusVenus =>
      'relazioni, armonia e ciò a cui dai valore';

  @override
  String get transitDetailFocusMars =>
      'motivazione, azione e modo di usare le tue energie';

  @override
  String get transitDetailFocusJupiter =>
      'crescita, convinzioni e ricerca di significato';

  @override
  String get transitDetailFocusSaturn =>
      'responsabilità, limiti e ciò che va costruito con cura';

  @override
  String get transitDetailFocusRahu =>
      'ambizione, attenzione ed esperienze che ti attraggono';

  @override
  String get transitDetailFocusKetu =>
      'lasciare andare, distacco e ciò che è diventato familiare';

  @override
  String get transitDetailFocusUranus =>
      'cambiamento, libertà e bisogno di agire in modo diverso';

  @override
  String get transitDetailFocusNeptune =>
      'intuizione, ideali e ciò che non è ancora del tutto chiaro';

  @override
  String get transitDetailFocusPluto =>
      'trasformazione, potere e cambiamento profondo';

  @override
  String get transitDetailFocusUnknown =>
      'i temi che questo pianeta mette in risalto';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet continua il suo transito in $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet è entrato in $sign, portando i temi di $focus in un nuovo contesto.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet è entrato in $sign, aprendo un nuovo contesto per i temi di $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ha iniziato il moto retrogrado in $sign, invitando a riesaminare i temi di $focus.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ha iniziato il moto retrogrado in $sign, riportando l’attenzione sui temi di $focus per un esame più attento.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ha ripreso il moto diretto in $sign, segnando una nuova fase per i temi di $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ha ripreso il moto diretto in $sign, portando i temi di $focus in una nuova fase.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet continua il suo transito in $sign. I temi di $focus restano nel contesto dello stesso segno, ma cambia ciò che il transito mette in risalto.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'C’è qualcosa in questo tema che vale la pena riesaminare con più attenzione proprio ora?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'C’è qualcosa in questo tema che ora ti sembra pronto ad andare avanti?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Noti qualche cambiamento sottile nello stesso tema generale?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Nota come cambia l’accento quando il pianeta entra in un nuovo nakshatra.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Quale piccolo dettaglio di questo tema merita più attenzione?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Nota come i temi di $focus possono manifestarsi in modo diverso in questa fase.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign entra in relazione con $aspected in $aspectedSign. I temi di crescita, convinzioni e significato di $aspecting incontrano le emozioni e le reazioni interiori rappresentate da $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign rivolge la sua nona Drishti verso $aspected in $aspectedSign. I temi di crescita, convinzioni e significato di $aspecting si rivolgono alle emozioni e alle reazioni interiori rappresentate da $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'I temi di $castingFocus interagiscono con quelli di $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Una prospettiva più ampia potrebbe aiutarti a capire meglio ciò che provi?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign uniscono le loro influenze. Questo legame mette in risalto contemporaneamente i temi di entrambi i pianeti.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign formano un legame favorevole. I temi dei due pianeti tendono a collaborare, favorendo sviluppi costruttivi.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign formano un legame più teso. Le differenze tra i temi dei due pianeti diventano più evidenti e possono richiedere una risposta più attiva.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign formano un legame armonioso. I temi dei due pianeti tendono a sostenersi in modo più naturale.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign pongono due influenze su fronti opposti. Questo legame invita a vedere chiaramente entrambe le parti e a trovare un equilibrio tra i loro temi.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign e $aspected in $aspectedSign formano un legame non facile da conciliare. I temi dei due pianeti possono richiedere adattamenti per collaborare meglio.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign è in relazione con $aspected in $aspectedSign. Questo rapporto mette in risalto contemporaneamente i temi di entrambi i pianeti.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Mentre l’influenza di $aspecting raggiunge $aspected, quale tema senti più presente in questo momento?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Mentre i temi di $aspecting e $aspected emergono insieme, cosa merita più attenzione?';
  }

  @override
  String get transitDetailReadingLabel => 'Cosa significa questo transito';

  @override
  String get transitDetailGuidanceLabel => 'Un piccolo suggerimento';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Attivo nei prossimi $count min';
  }

  @override
  String get homeTransitTimingEnded => 'Appena terminato';

  @override
  String get astrologyPlanetSun => 'Sole';

  @override
  String get astrologyPlanetMoon => 'Luna';

  @override
  String get astrologyPlanetMercury => 'Mercurio';

  @override
  String get astrologyPlanetVenus => 'Venere';

  @override
  String get astrologyPlanetMars => 'Marte';

  @override
  String get astrologyPlanetJupiter => 'Giove';

  @override
  String get astrologyPlanetSaturn => 'Saturno';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Urano';

  @override
  String get astrologyPlanetNeptune => 'Nettuno';

  @override
  String get astrologyPlanetPluto => 'Plutone';

  @override
  String get astrologyPlanetUnknown => 'Un corpo celeste';

  @override
  String get vedicZodiacSignMesha => 'Mesha';

  @override
  String get vedicZodiacSignVrishabha => 'Vrishabha';

  @override
  String get vedicZodiacSignMithuna => 'Mithuna';

  @override
  String get vedicZodiacSignKarka => 'Karka';

  @override
  String get vedicZodiacSignSimha => 'Simha';

  @override
  String get vedicZodiacSignKanya => 'Kanya';

  @override
  String get vedicZodiacSignTula => 'Tula';

  @override
  String get vedicZodiacSignVrishchika => 'Vrishchika';

  @override
  String get vedicZodiacSignDhanu => 'Dhanu';

  @override
  String get vedicZodiacSignMakara => 'Makara';

  @override
  String get vedicZodiacSignKumbha => 'Kumbha';

  @override
  String get vedicZodiacSignMeena => 'Meena';

  @override
  String get vedicZodiacSignUnknown => 'il suo Rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensità & Trasformazione)';

  @override
  String get zodiacSignAries => 'Ariete';

  @override
  String get zodiacSignTaurus => 'Toro';

  @override
  String get zodiacSignGemini => 'Gemelli';

  @override
  String get zodiacSignCancer => 'Cancro';

  @override
  String get zodiacSignLeo => 'Leone';

  @override
  String get zodiacSignVirgo => 'Vergine';

  @override
  String get zodiacSignLibra => 'Bilancia';

  @override
  String get zodiacSignScorpio => 'Scorpione';

  @override
  String get zodiacSignSagittarius => 'Sagittario';

  @override
  String get zodiacSignCapricorn => 'Capricorno';

  @override
  String get zodiacSignAquarius => 'Acquario';

  @override
  String get zodiacSignPisces => 'Pesci';

  @override
  String get zodiacSignUnknown => 'il suo segno';

  @override
  String get homeRectificationCtaTitle => 'Rettifica';

  @override
  String get homeRectificationCtaSubtitle => 'Aggiorna l’ora di nascita';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Nessuna rettifica disponibile questo mese';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Hai usato la rettifica di questo mese. Potrai affinare di nuovo l’ora di nascita il $date alle $time.';
  }

  @override
  String get notificationScreenTitle => 'Risposta sigillata';

  @override
  String get notificationScreenEmpty => 'Non ci sono ancora risposte sigillate';

  @override
  String get notificationNew => 'Nuovo';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count h';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count g';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count sett';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count mesi';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count anni';
  }

  @override
  String get notificationDetailBannerLabel => 'Dettagli della notifica';

  @override
  String get notificationDetailClose => 'Chiudi';

  @override
  String routeNotFound(String route) {
    return 'Non trovato: $route';
  }

  @override
  String get lifeMap => 'Mappa della vita';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Casa $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Cicli di vita';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periodo',
      'antar': 'Sottoperiodo',
      'other': 'Periodo minore',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'Non ci sono ancora dati sui cicli di vita.';

  @override
  String get chartCycleLevelUnavailable =>
      'Nessun dato disponibile per questo livello del ciclo.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Tempo rimanente: $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Inizia tra $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Chiedi a The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Chiedi di questo ciclo di vita e ricevi i consigli di The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periodo',
      'antar': 'Sottoperiodo',
      'other': 'Periodo minore',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String chartCycleQuestionPeriodName(
    String mode,
    String planet,
    String level,
  ) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': '$planet $level',
      'other': '$planet $level',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return 'In che modo $period nel periodo $dateRange influisce su di me?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'In che modo $period nel periodo $dateRange, all’interno di $majorPeriod, influisce su di me?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'In che modo $period nel periodo $dateRange, all’interno di $subPeriod e di $majorPeriod, influisce su di me?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimangono $count giorni',
      one: 'Rimane 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inizia tra $count giorni',
      one: 'Inizia tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Terminato';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Trascorso: $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Rimanente: $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 case';

  @override
  String get chartLifeMapPlanetsTab => '9 pianeti';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'Nakshatra: $name (Pada $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Dimora lunare: $name (Quarto $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Non sono ancora disponibili posizioni planetarie.';

  @override
  String get lifeMapChartEmpty =>
      'Non sono ancora disponibili dettagli del tema.';

  @override
  String get lifeMapChartFailure =>
      'Impossibile caricare i dettagli del tuo tema.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Impossibile caricare questa spiegazione. Riprova.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'LA TUA PRIMA CASA',
      '2': 'LA TUA SECONDA CASA',
      '3': 'LA TUA TERZA CASA',
      '4': 'LA TUA QUARTA CASA',
      '5': 'LA TUA QUINTA CASA',
      '6': 'LA TUA SESTA CASA',
      '7': 'LA TUA SETTIMA CASA',
      '8': 'LA TUA OTTAVA CASA',
      '9': 'LA TUA NONA CASA',
      '10': 'LA TUA DECIMA CASA',
      '11': 'LA TUA UNDICESIMA CASA',
      '12': 'LA TUA DODICESIMA CASA',
      'other': 'LA TUA CASA',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Segno zodiacale';

  @override
  String get houseDetailPlanets => 'Pianeti in questa casa';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Chiedi della $house nel tuo tema e ricevi i consigli di The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identità · Aspetto · Percorso di vita',
      '2': 'Valori · Risorse · Sicurezza',
      '3': 'Comunicazione · Apprendimento · Legami',
      '4': 'Radici · Casa · Appartenenza',
      '5': 'Creatività · Amore · Gioia',
      '6': 'Abitudini · Lavoro · Benessere',
      '7': 'Relazioni · Cooperazione · Impegno',
      '8': 'Trasformazione · Intimità · Risorse condivise',
      '9': 'Convinzioni · Esplorazione · Studi superiori',
      '10': 'Direzione · Carriera · Responsabilità',
      '11': 'Amicizie · Comunità · Aspirazioni',
      '12': 'Vita interiore · Solitudine · Lasciare andare',
      'other': 'Il tuo tema natale personale',
    });
    return '$_temp0';
  }

  @override
  String houseDetailAskPriestQuestion(
    String house,
    String sign,
    String occupancy,
    String planets,
  ) {
    String _temp0 = intl.Intl.selectLogic(occupancy, {
      'populated': 'con i pianeti $planets',
      'empty': 'senza pianeti al suo interno',
      'other': 'con dati planetari non disponibili',
    });
    return 'Cosa mette in risalto la $house in $sign, $_temp0, nel mio tema natale?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Non ci sono pianeti in questa casa.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'I dati planetari di questa casa non sono ancora disponibili.';

  @override
  String get houseDetailUnknownHouse => 'Dettagli della casa';

  @override
  String get houseDetailDirect => 'Diretto';

  @override
  String get houseDetailRetrograde => 'Retrogrado';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identità e modo in cui\nincontri il mondo',
      '2': 'Valori e risorse che costruisci',
      '3': 'Comunicazione e legami quotidiani',
      '4': 'Radici e casa interiore',
      '5': 'Creatività e ciò che ti dà gioia',
      '6': 'Ritmi quotidiani e cura di te',
      '7': 'Relazioni e legami significativi',
      '8': 'Trasformazione e ciò che si cela in profondità',
      '9': 'Convinzioni e nuovi orizzonti',
      '10': 'Direzione e posto nel mondo',
      '11': 'Comunità e speranze per il futuro',
      '12': 'Vita interiore e lasciare andare',
      'other': 'Uno sguardo più attento al tuo tema natale',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'La prima casa esplora identità, presenza e modo di iniziare. Ti invita a osservare come ti esprimi e affronti nuove esperienze.',
      '2':
          'La seconda casa riguarda risorse personali, valori e senso di sicurezza. Aiuta a riflettere su ciò che costruisci, conservi e ritieni importante.',
      '3':
          'La terza casa riguarda apprendimento, comunicazione e legami vicini. Richiama l’attenzione su come scambi idee e trovi la tua voce nella vita quotidiana.',
      '4':
          'La quarta casa riguarda casa, radici e basi emotive. Invita a riflettere sull’appartenenza e sullo spazio privato in cui ti senti sostenuto.',
      '5':
          'La quinta casa esplora creatività, affetto e piacere. Offre una prospettiva su come ti esprimi, giochi e coltivi ciò che ha significato per te.',
      '6':
          'La sesta casa riguarda abitudini quotidiane, lavoro e cura. Ti invita a notare come le piccole abitudini sostengono benessere e responsabilità.',
      '7':
          'La settima casa esplora relazioni strette e cooperazione. Richiama l’attenzione su come incontri gli altri, prendi accordi e concili bisogni diversi.',
      '8':
          'L’ottava casa riguarda cambiamenti profondi, risorse condivise e ciò che è nascosto. Offre uno spazio per riflettere su fiducia, intimità e crescita attraverso le transizioni.',
      '9':
          'La nona casa esplora convinzioni, studi superiori e orizzonti più ampi. Ti invita a considerare come l’esperienza forma la tua visione e il tuo senso del significato.',
      '10':
          'La decima casa riguarda direzione, responsabilità e vita pubblica. Offre una prospettiva sul tuo contributo e sul percorso che scegli di sviluppare nel tempo.',
      '11':
          'L’undicesima casa esplora amicizie, comunità e aspirazioni condivise. Invita a riflettere sulle persone e sulle speranze che ti legano a un mondo più ampio.',
      '12':
          'La dodicesima casa riguarda solitudine, vita interiore e lasciare andare. Offre uno spazio tranquillo per riflettere sul riposo, sulle emozioni irrisolte e sugli schemi inconsci.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Questo segno porta temi di iniziativa, coraggio ed espressione diretta. In questa casa invita a riflettere su come inizi e agisci per ciò che conta.',
      'taurus':
          'Questo segno porta temi di stabilità, pazienza e valori concreti. In questa casa invita a riflettere su ciò che ti dà sicurezza.',
      'gemini':
          'Questo segno porta temi di curiosità, scambio e adattabilità. In questa casa invita a riflettere sulle idee e sulle conversazioni che esplori.',
      'cancer':
          'Questo segno porta temi di cura, appartenenza e memoria emotiva. In questa casa invita a riflettere su come crei sicurezza e legami.',
      'leo':
          'Questo segno porta temi di creatività, calore ed espressione di sé. In questa casa invita a riflettere su ciò che condividi con fiducia e passione.',
      'virgo':
          'Questo segno porta temi di discernimento, cura pratica e miglioramento. In questa casa invita a riflettere sui dettagli e sulle abitudini che ti sostengono.',
      'libra':
          'Questo segno porta temi di equilibrio, cooperazione ed equità. In questa casa invita a fare spazio a prospettive diverse.',
      'scorpio':
          'Questo segno porta temi di profondità, fiducia e trasformazione. In questa casa invita a riflettere su ciò che vuoi comprendere con più onestà.',
      'sagittarius':
          'Questo segno porta temi di esplorazione, convinzioni e prospettive più ampie. In questa casa invita a riflettere su ciò che ti aiuta a superare i limiti familiari.',
      'capricorn':
          'Questo segno porta temi di responsabilità, struttura e crescita paziente. In questa casa invita a riflettere su come costruire basi durature senza perdere di vista i tuoi bisogni.',
      'aquarius':
          'Questo segno porta temi di indipendenza, comunità e nuove prospettive. In questa casa invita a riflettere su come la tua individualità si lega a un insieme più ampio.',
      'pisces':
          'Questo segno porta temi di immaginazione, sensibilità e compassione. In questa casa invita ad ascoltare le sensazioni sottili mantenendo confini sani.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalità • Identità • Scopo',
      'moon': 'Emozioni • Istinto • Cura',
      'mercury': 'Mente • Comunicazione • Apprendimento',
      'venus': 'Armonia • Amore • Valori',
      'mars': 'Motivazione • Coraggio • Azione',
      'jupiter': 'Crescita • Saggezza • Abbondanza',
      'saturn': 'Disciplina • Struttura • Responsabilità',
      'rahu': 'Desiderio • Ambizione • Nuove strade',
      'ketu': 'Lasciare andare • Intuizione • Lezioni passate',
      'uranus': 'Cambiamento • Originalità • Risveglio',
      'neptune': 'Immaginazione • Intuizione • Sogni',
      'pluto': 'Trasformazione • Potere • Rinascita',
      'other': 'Il tuo tema natale personale',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Informazioni su $planet';
  }

  @override
  String get planetDetailPlacements => 'La tua posizione';

  @override
  String get planetDetailSign => 'Segno zodiacale';

  @override
  String get planetDetailDegree => 'Grado';

  @override
  String get planetDetailHouse => 'Casa';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Dimora lunare';

  @override
  String get planetDetailQuarter => 'Quarto';

  @override
  String get planetDetailStatus => 'Stato';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return 'In che modo $planet in $sign nella $house, in $mansion, $quarter, influisce sul mio tema natale?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Esplora come la posizione di $planet influisce sul tuo tema e ricevi i consigli di The Priest';
  }

  @override
  String get overview => 'Panoramica';

  @override
  String get bottomNavHome => 'Home';

  @override
  String get bottomNavAsk => 'Chiedi';

  @override
  String get bottomNavCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarSubtitle => 'Messaggi di consulenza vedica';

  @override
  String get calendarTabPersonalized => 'Calendario personalizzato';

  @override
  String get calendarTabJournal => 'Diario';

  @override
  String get calendarWindowVeryLucky => 'Ora molto fortunata';

  @override
  String get calendarWindowLucky => 'Ora fortunata';

  @override
  String get calendarWindowNeutral => 'Ora neutra';

  @override
  String get calendarWindowCaution => 'Ora di cautela';

  @override
  String get calendarWindowBadLuck => 'Ora meno favorevole';

  @override
  String get calendarAskPriest => 'Chiedi a The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Chiedi del tuo calendario personalizzato e ricevi i consigli di The Priest';

  @override
  String get calendarStatusSupportive => 'Favorevole';

  @override
  String get calendarStatusNeutral => 'Neutro';

  @override
  String get calendarStatusCaution => 'Cautela';

  @override
  String get calendarMonthLoadFailed =>
      'Impossibile caricare i consigli giornalieri di questo mese. Riprova.';

  @override
  String get calendarPurposeContract => 'Contratti';

  @override
  String get calendarPurposeConstruction => 'Costruzioni';

  @override
  String get calendarPurposeBusiness => 'Affari';

  @override
  String get calendarPurposeProperty => 'Immobili';

  @override
  String get calendarPurposeWeddings => 'Matrimoni';

  @override
  String get calendarPurposeGrandOpening => 'Inaugurazioni';

  @override
  String get calendarPurposeLongTravel => 'Lunghi viaggi';

  @override
  String get calendarPurposeLitigation => 'Controversie legali';

  @override
  String get calendarPurposeMedicalTreatment => 'Cure mediche';

  @override
  String get calendarPurposeStudy => 'Studio';

  @override
  String get calendarPurposeFinance => 'Finanze';

  @override
  String get calendarPurposeOther => 'Altro';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Impossibile caricare gli orari di questo giorno. Riprova.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Attiva la posizione per calcolare gli orari del luogo in cui ti trovi.';

  @override
  String get calendarMuhurtaEmpty =>
      'Nessun orario da mostrare per questo giorno.';

  @override
  String get journalWriteCta => 'Scrivi nel diario';

  @override
  String get bottomNavChart => 'Cicli';

  @override
  String get chartTitle => 'Cicli di vita';

  @override
  String get chartSubtitle => 'Esplora il tuo tema natale';

  @override
  String get chartRectificationHint =>
      'Per interpretazioni più accurate, aggiorna l’ora di nascita!';

  @override
  String get chartRectificationRequiredHint =>
      'Aggiorna l’ora di nascita per vedere la Mappa della vita e gli Ambiti della vita';

  @override
  String get chartSynastryTitle => 'Sinastria';

  @override
  String get chartSynastrySubtitle => 'Tema di coppia';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Esploriamo i temi di energia e benessere nel tuo tema',
      'career':
          'Esploriamo i tuoi punti di forza e la tua direzione professionale',
      'finance': 'Esploriamo il tuo rapporto con denaro e risorse',
      'love': 'Esploriamo i temi emotivi e le relazioni nel tuo tema',
      'spiritual': 'Esploriamo i temi di significato e crescita interiore',
      'other': 'Esploriamo il quadro generale del tuo tema natale',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Colleghiamo gli schemi del tema al tuo equilibrio quotidiano',
      'career':
          'Colleghiamo gli schemi del tema alle opportunità di crescita sul lavoro',
      'finance':
          'Colleghiamo gli schemi del tema alle tue priorità finanziarie',
      'love':
          'Colleghiamo gli schemi del tema al tuo modo di costruire relazioni',
      'spiritual':
          'Colleghiamo gli schemi del tema al tuo percorso di scoperta di te',
      'other': 'Riuniamo i temi principali del tuo tema natale',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Raccogliamo spunti per prenderti cura del tuo benessere',
      'career': 'Raccogliamo spunti per il tuo percorso professionale',
      'finance': 'Raccogliamo spunti per gestire le tue risorse',
      'love': 'Raccogliamo spunti su legami e comprensione reciproca',
      'spiritual': 'Raccogliamo spunti per il tuo percorso interiore',
      'other': 'Raccogliamo spunti per la tua lettura personale',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Ambiti della vita';

  @override
  String get bottomNavProfile => 'Profilo';

  @override
  String get bottomNavFilm => 'Film';

  @override
  String get filmYourSky => 'YOUR SKY';

  @override
  String get filmOverviewTitle => 'A chart built from your details.';

  @override
  String get filmExploreHint =>
      'Tap ASC or a planet to explore its placement. Tap a zodiac glyph or house number to open that house, or browse every detail in Explore.';

  @override
  String get filmViewAspect => 'View Aspect';

  @override
  String get filmHideAspect => 'Hide aspect';

  @override
  String get filmAskNow => 'Ask now';

  @override
  String get filmViewOverview => 'View overview';

  @override
  String get filmImageInformation => 'Image information';

  @override
  String get filmExploreMenu => 'Explore';

  @override
  String get filmSidebarBirthChart => 'Birth chart';

  @override
  String get filmSettingsTitle => 'Settings';

  @override
  String get filmSettingsVoice => 'Video Voice';

  @override
  String get filmSettingsStyle => 'Video style';

  @override
  String get filmLineColor => 'Line color';

  @override
  String get filmPreferenceChange => 'Change';

  @override
  String get filmLineGreen => 'Green';

  @override
  String get filmLineBlue => 'Blue';

  @override
  String get filmLineWhite => 'White';

  @override
  String get filmLinePink => 'Pink';

  @override
  String get filmVoiceDownloadStay =>
      'Downloading your voice. Stay on this screen.';

  @override
  String get filmVoiceTitle => 'Film voice';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => 'Checking the voice pack…';

  @override
  String filmVoiceDownloadSize(String size) {
    return 'Download $size MB to use this voice offline.';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return 'Downloading… $progress';
  }

  @override
  String get filmVoiceInstalled => 'Ready for your next Film playback.';

  @override
  String get filmVoiceDownloadFailed =>
      'The download could not finish. Check your connection or available storage.';

  @override
  String get filmVoicePreviewFailed =>
      'The voice preview could not play on this device.';

  @override
  String get filmVoiceRemoveFailed => 'The voice pack could not be removed.';

  @override
  String get filmVoiceDownload => 'Download voice';

  @override
  String get filmVoicePreview => 'Play sample';

  @override
  String get filmVoiceStopPreview => 'Stop sample';

  @override
  String get filmVoiceRemove => 'Remove voice pack';

  @override
  String get filmVoiceClose => 'Close';

  @override
  String get filmVoiceSample =>
      'Every birth chart offers a different perspective. On October 15, look up and find Jupiter in the night sky.';

  @override
  String get filmGenerationFailed =>
      'The film service could not generate your chart film. Please try again.';

  @override
  String get filmInvalidManifest =>
      'The film data does not match your chart or could not be read. Please try again.';

  @override
  String get filmServiceUnavailable =>
      'The film service is temporarily unavailable. Please try again later.';

  @override
  String get filmLoadFailed =>
      'Non è stato possibile caricare il film della tua carta astrale. Riprova.';

  @override
  String get filmChartUnavailable =>
      'La tua carta astrale non è ancora disponibile per Film.';

  @override
  String get filmNarrationPreparing =>
      'Preparing narration. Film will play when the voice is ready.';

  @override
  String get filmGenerating =>
      'Film is being created. It will play automatically when ready.';

  @override
  String get filmNarrationFailed =>
      'Narration could not be prepared. Tap Retry to try again.';

  @override
  String get askPriestTitle => 'Chiedi a The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Oggi rimangono $remaining su $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max caratteri';
  }

  @override
  String get loadingHide => 'Nascondi caricamento';

  @override
  String get paywallStartWithPro => 'Inizia con Pro';

  @override
  String get paywallPlanWeekly => 'Settimanale';

  @override
  String get paywallPlanMonthly => 'Mensile';

  @override
  String get paywallPlanAnnual => 'Annuale';

  @override
  String get paywallAnnualTrial => 'Prova gratuita di 3 giorni';

  @override
  String get welcomeTitle => 'Benvenuto';

  @override
  String get welcomeSubtitle =>
      'Tutto ciò che ti serve, in un’unica semplice app.';

  @override
  String get welcomeGetStarted => 'Inizia';

  @override
  String get welcomeAlreadyHaveAccount => 'Hai già un account?';

  @override
  String get welcomeLogIn => 'Accedi';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingGetStarted => 'Inizia';

  @override
  String get onboardingSlide1Title => 'Conosci The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest condivide conoscenze antiche con parole accessibili. Non serve conoscere l’astrologia o la tradizione vedica per capire i messaggi.';

  @override
  String get onboardingSlide2Title => 'Scopri il tuo destino';

  @override
  String get onboardingSlide2Description =>
      'Conosci i movimenti celesti e orienta la tua vita, la carriera e le relazioni';

  @override
  String get onboardingSlide3Title => 'Lettere sacre';

  @override
  String get onboardingSlide3Description =>
      'Risposte su misura per le tue domande, nel tono che preferisci.';

  @override
  String get onboardingSlide4Title => 'Trova la tua vera ora di nascita';

  @override
  String get onboardingSlide4Description =>
      '«Perché l’astrologia non sembra descrivermi?»\nForse la tua ora di nascita non è esatta: scoprilo!';

  @override
  String get onboardingSlide5Title =>
      'Scopri come si incontrano i vostri destini';

  @override
  String get onboardingSlide5Description =>
      'Esplora la vostra intesa astrologica, gli schemi emotivi e il potenziale a lungo termine con una persona speciale.';

  @override
  String get onboardingSlide6Title => 'Scegli il momento con le stelle';

  @override
  String get onboardingSlide6Description =>
      'Agisci con fiducia al momento giusto e cogli le opportunità migliori con i consigli dell’astrologia vedica.';

  @override
  String get onboardingAstrologyAlignment => 'Allineamento astrologico';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Passaggio $step di $total';
  }

  @override
  String get onboardingProfileTitle => 'Parlaci di te';

  @override
  String get onboardingYourName => 'Il tuo nome *';

  @override
  String get onboardingNamePlaceholder => 'Inserisci il tuo nome';

  @override
  String get onboardingGender => 'Genere *';

  @override
  String get onboardingGenderFemale => 'Donna';

  @override
  String get onboardingGenderMale => 'Uomo';

  @override
  String get onboardingGenderOther => 'Altro';

  @override
  String get onboardingGenderPreferNotToSay => 'Preferisco non dirlo';

  @override
  String get onboardingContinue => 'Continua';

  @override
  String get onboardingCreateBirthChart => 'Crea il tuo tema natale';

  @override
  String get onboardingCompleteFailed =>
      'Impossibile completare il profilo. Controlla la connessione e riprova.';

  @override
  String get onboardingConsentTitle => 'Prima di iniziare';

  @override
  String get onboardingConsentCardTitle => 'Saggezza e consigli vedici';

  @override
  String get onboardingConsentDescription =>
      'Astara offre calcoli e interpretazioni astrologiche basati sul sistema di astrologia siderale.\n\nQuesti contenuti sono destinati esclusivamente alla riflessione e all’esplorazione personale. L’astrologia non sostituisce una consulenza medica, legale o finanziaria.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Comprendo come vengono usati questi calcoli e accetto le condizioni per ricevere consigli spirituali personalizzati.';

  @override
  String get onboardingConsentReadOur => 'Leggi i nostri';

  @override
  String get onboardingTermsOfService => 'Termini di servizio';

  @override
  String get onboardingConsentAnd => ' e la nostra';

  @override
  String get onboardingPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get ahaMomentEyebrow => 'La tua lettura astrologica gratuita';

  @override
  String get ahaMomentTitle => 'Un primo sguardo';

  @override
  String get ahaMomentQuestionPrefix => 'D:';

  @override
  String get ahaMomentEmpty =>
      'Le tue prime interpretazioni non sono ancora disponibili. Puoi continuare a esplorare Astara.';

  @override
  String get ahaMomentCardTitle => 'Interpretazione astrologica';

  @override
  String get ahaMomentContent =>
      'Nell’istante esatto della tua nascita, l’allineamento celeste ha dato inizio a un intenso percorso spirituale nella casa delle relazioni e della devozione.\n\nLa saggezza di The Priest dice: «Ciò che cerchi cerca anche te alla velocità della luce».';

  @override
  String get onboardingBirthDateTitle => 'Quando sei nato?';

  @override
  String get onboardingBirthDateCardTitle => 'Il libro dei giorni di nascita';

  @override
  String get onboardingAddressTitle => 'Dove sei nato?';

  @override
  String get onboardingAddressCityLabel => 'Città di nascita';

  @override
  String get onboardingAddressSearchHint => 'Cerca città';

  @override
  String get onboardingAddressSelect => 'Seleziona';

  @override
  String get onboardingAddressSearchLoading => 'Ricerca in corso...';

  @override
  String get onboardingAddressSearchEmpty => 'Nessuna città trovata';

  @override
  String get onboardingAddressSearchError => 'Impossibile caricare le città';

  @override
  String get onboardingBirthTimeTitle =>
      'Conosci la tua ora esatta di nascita?';

  @override
  String get onboardingBirthTimeKnownTitle =>
      'Sì, conosco la mia ora di nascita';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Un’ora di nascita precisa aiuta a calcolare l’ascendente e i nakshatra e a sbloccare la Mappa della vita interattiva completa.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'No, non conosco la mia ora';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Puoi continuare ora. In seguito, trova e applica la tua ora di nascita in Cicli per sbloccare la tua Mappa della Vita.';

  @override
  String get onboardingBirthTimePickerTitle => 'A che ora sei nato?';

  @override
  String get onboardingBirthTimePickerEyebrow =>
      'PASSAGGIO 1/2: VERIFICA INIZIALE';

  @override
  String get onboardingBirthTimePickerDescription =>
      'L’ora di nascita influisce sull’ascendente (Lagna) e sugli altri calcoli del tema. Dati più accurati consentono letture più precise.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Non conosco la mia ora di nascita';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Puoi continuare ora e affinare l’ora di nascita in seguito con la rettifica.';

  @override
  String get onboardingInterestsTitle => 'Cosa ti interessa di più?';

  @override
  String get onboardingInterestsDescription =>
      'Scegli gli ambiti della vita su cui vuoi concentrarti. Queste scelte guideranno la tua prima lettura gratuita.';

  @override
  String get onboardingInterestsPrompt =>
      'Questo sarà il tema principale nella Home.';

  @override
  String get onboardingInterestHealth => 'Salute';

  @override
  String get onboardingInterestCareer => 'Carriera';

  @override
  String get onboardingInterestFinance => 'Finanze';

  @override
  String get onboardingInterestSpirituality => 'Spiritualità';

  @override
  String get onboardingInterestLovePartnership => 'Amore/Relazioni';

  @override
  String get onboardingInterestFamily => 'Famiglia';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Stile di vita';

  @override
  String get onboardingReadingVoiceTitle => 'Scegli il tono delle letture';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Anima gemella digitale';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitivo, caloroso ed empatico';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Amico fidato';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Colloquiale e incoraggiante';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Coach pratico';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Diretto e orientato all’azione';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Jyotishi classico';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Basato sull’interpretazione vedica tradizionale';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Narratore poetico';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narrativo, ricco e simbolico';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Per principianti';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Spiegazioni chiare e semplici';

  @override
  String get onboardingReadingLengthTitle =>
      'Quanto devono essere dettagliate le letture?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Breve';

  @override
  String get onboardingReadingLengthBriefDescription => 'Panoramica rapida';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Equilibrata';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'Contesto più approfondito';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Coach pratico';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Diretto e orientato all’azione';

  @override
  String get onboardingTimePickerHour => 'Ora';

  @override
  String get onboardingTimePickerMinute => 'Minuto';

  @override
  String get onboardingTimePickerPeriod => 'Periodo';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Gennaio';

  @override
  String get onboardingMonthFebruary => 'Febbraio';

  @override
  String get onboardingMonthMarch => 'Marzo';

  @override
  String get onboardingMonthApril => 'Aprile';

  @override
  String get onboardingMonthMay => 'Maggio';

  @override
  String get onboardingMonthJune => 'Giugno';

  @override
  String get onboardingMonthJuly => 'Luglio';

  @override
  String get onboardingMonthAugust => 'Agosto';

  @override
  String get onboardingMonthSeptember => 'Settembre';

  @override
  String get onboardingMonthOctober => 'Ottobre';

  @override
  String get onboardingMonthNovember => 'Novembre';

  @override
  String get onboardingMonthDecember => 'Dicembre';

  @override
  String get onboardingDatePickerDay => 'Giorno';

  @override
  String get onboardingDatePickerMonth => 'Mese';

  @override
  String get onboardingDatePickerYear => 'Anno';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get loginSubtitle => 'Scegli come continuare.';

  @override
  String get loginWelcomeSubtitle => 'Comprendi te stesso';

  @override
  String get loginWelcomeSubtitleEmphasis => 'come mai prima d’ora';

  @override
  String get loginSignUpWithApple => 'Registrati con Apple';

  @override
  String get loginSignUpWithGoogle => 'Registrati con Google';

  @override
  String get loginSignUpWithFacebook => 'Registrati con Facebook';

  @override
  String get loginContinueWithGoogle => 'Continua con Google';

  @override
  String get loginContinueWithFacebook => 'Continua con Facebook';

  @override
  String get loginContinueWithApple => 'Continua con Apple';

  @override
  String get loginTermsAgreement =>
      'Accetto i Termini di servizio e l’Informativa sulla privacy';

  @override
  String get loginTermsRequired => 'Accetta i Termini per continuare';

  @override
  String get loginFailedGeneric => 'Accesso non riuscito. Riprova.';

  @override
  String get deepenYourCosmicJourneyTitle =>
      'Approfondisci il tuo viaggio astrologico';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Sblocca calcoli metafisici approfonditi e oroscopi giornalieri.';

  @override
  String get proAskPriestDaily => 'Chiedi a The Priest 8 volte al giorno';

  @override
  String get proExplorePersonalProfiles =>
      'Salva 4 profili di Sinastria in totale (1 gratis + 3 in più con Pro)';

  @override
  String get proDiscoverSynastry =>
      'Scopri le dinamiche delle relazioni con la Sinastria';

  @override
  String get proFreeBirthChartRectification =>
      'Affina il tema natale con la rettifica gratuita';

  @override
  String get lifetimeAskPriestDaily => 'Chiedi a The Priest 10 volte al giorno';

  @override
  String get lifetimeExploreProfiles => 'Esplora fino a 8 profili';

  @override
  String get lifetimePayOnceForever =>
      'Paga una volta. Continua a esplorare per sempre.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Scopri legami più profondi con la Sinastria';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Affina il tema natale con la rettifica gratuita';

  @override
  String get planTypeMonthly => 'Mensile';

  @override
  String get planTypeAnnual => 'Annuale';

  @override
  String get billedMonthly => 'Fatturazione mensile';

  @override
  String get billedAnnual => 'Fatturazione annuale';

  @override
  String get proAstrologer => 'Astrologo Pro';

  @override
  String startWithProTrial(int days) {
    return 'Inizia con Pro (prova di $days giorni)';
  }

  @override
  String get trialCancelAnytime =>
      'Senza impegno. Annulla la prova in qualsiasi momento nelle impostazioni.';

  @override
  String get continueWithFree => 'Continua gratis';

  @override
  String get paywallTitle => 'Approfondisci il tuo viaggio astrologico';

  @override
  String get paywallBenefit1Title => 'Accesso illimitato';

  @override
  String get paywallBenefit1Description =>
      'Usa tutte le funzioni senza limiti.';

  @override
  String get paywallBenefit2Title => 'Nessuna pubblicità';

  @override
  String get paywallBenefit2Description => 'Un’esperienza senza distrazioni.';

  @override
  String get paywallBenefit3Title => 'Assistenza prioritaria';

  @override
  String get paywallBenefit3Description =>
      'Ricevi aiuto più rapidamente quando ne hai bisogno.';

  @override
  String get paywallBenefit4Title => 'Accesso anticipato';

  @override
  String get paywallBenefit4Description =>
      'Prova le nuove funzioni prima degli altri.';

  @override
  String get paywallCta => 'Abbonati';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Risparmia $amount';
  }

  @override
  String get paywallRestore => 'Ripristina';

  @override
  String get paywallPurchaseSuccess => 'È tutto pronto!';

  @override
  String get paywallPurchaseFailed => 'Acquisto non riuscito. Riprova.';

  @override
  String get paywallNoPurchases => 'Nessun acquisto da ripristinare.';

  @override
  String get apiErrorNetwork => 'Nessuna connessione a Internet.';

  @override
  String get apiErrorTimeout => 'La richiesta è scaduta. Riprova.';

  @override
  String get apiErrorServer =>
      'Si è verificato un problema sui nostri sistemi.';

  @override
  String get apiErrorUnauthorized => 'Accedi di nuovo.';

  @override
  String get apiErrorForbidden => 'Non hai i permessi per questa azione.';

  @override
  String get apiErrorNotFound => 'Impossibile trovare ciò che cercavi.';

  @override
  String get apiErrorValidation => 'Controlla i campi evidenziati.';

  @override
  String get apiErrorRateLimited => 'Troppe richieste. Riprova tra poco.';

  @override
  String get apiErrorGeneric => 'Si è verificato un problema.';

  @override
  String get welcomeGivingJourneyTitle =>
      'Inizia il tuo percorso di generosità';

  @override
  String get apiErrorConflict =>
      'Questa azione non è compatibile con lo stato attuale. Aggiorna e riprova.';

  @override
  String get apiErrorLocked =>
      'Questa azione è temporaneamente bloccata. Riprova più tardi.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'La sessione è terminata. Accedi di nuovo.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'È in corso l’eliminazione di questo account. Riprova più tardi.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Questo metodo di accesso è già collegato a un altro account.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Questa sessione non è più valida. Riprova.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Questo metodo di accesso è già associato a un altro account.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Al momento il tuo account non può accedere a questa funzione.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Il diario è temporaneamente bloccato dopo troppi tentativi errati. Riprova più tardi.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Impossibile verificare l’accesso tramite social. Accedi di nuovo.';

  @override
  String get apiErrorAuthSessionExpired =>
      'La sessione è scaduta. Accedi di nuovo.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'La sessione non è più disponibile. Accedi di nuovo.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Questo account social è già collegato a un altro account.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Non puoi rimuovere l’unico metodo di accesso. Aggiungine prima un altro.';

  @override
  String get apiErrorNoPurchases => 'Non hai acquisti da ripristinare.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Questo metodo di pagamento non è supportato.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Impossibile verificare questo acquisto. Riprova.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Questo acquisto non è più attivo.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Il prodotto acquistato non corrisponde al piano selezionato.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Impossibile trovare il piano di abbonamento per questo acquisto.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Troppi tentativi di verifica dell’acquisto. Riprova più tardi.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Il servizio di pagamento è temporaneamente non disponibile. Riprova più tardi.';

  @override
  String get apiErrorPaymentInvalid =>
      'Impossibile convalidare i dati di pagamento.';

  @override
  String get apiErrorPaymentPending =>
      'Il tuo acquisto è ancora in elaborazione. Riprova tra poco.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Impossibile attivare il tuo acquisto. Riprova.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Questo abbonamento è già collegato a un altro account.';

  @override
  String get apiErrorAffirmationLimit =>
      'Hai raggiunto il limite giornaliero di rigenerazione delle affermazioni.';

  @override
  String get apiErrorPremiumRequired =>
      'Questa funzione richiede un abbonamento Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Hai raggiunto il limite di utilizzo attuale. Riprova più tardi.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Hai raggiunto il limite di storie.';

  @override
  String get apiErrorResourceNotFound =>
      'Questo elemento non è stato trovato o non è più disponibile.';

  @override
  String get apiErrorInvalidResourceState =>
      'Questa azione non è disponibile nello stato attuale dell’elemento.';

  @override
  String get apiErrorTooManyGoals => 'Puoi selezionare fino a 3 obiettivi.';

  @override
  String get apiErrorGoalTooLong =>
      'Questo obiettivo è troppo lungo. Abbrevialo.';

  @override
  String get apiErrorContentTooShort => 'Inserisci almeno 50 caratteri.';

  @override
  String get apiErrorStorage =>
      'Impossibile caricare questo file o accedervi. Riprova.';

  @override
  String get apiErrorAiUnavailable =>
      'Il servizio di lettura è temporaneamente non disponibile. Riprova più tardi.';

  @override
  String get apiErrorJobDispatch =>
      'Impossibile avviare questa richiesta. Riprova.';

  @override
  String get journalPinSetupTitle => 'Crea un nuovo PIN';

  @override
  String get journalPinSetupDescription =>
      'Scegli un PIN di 6 cifre per proteggere il tuo diario.';

  @override
  String get journalPinConfirmTitle => 'Conferma il PIN';

  @override
  String get journalPinConfirmDescription =>
      'Inserisci di nuovo il PIN per verificarlo.';

  @override
  String get journalPinRequiredHint =>
      'Il PIN è richiesto ogni volta che apri il Diario.';

  @override
  String get journalPinMismatchError => 'I PIN non coincidono. Riprova.';

  @override
  String get journalPinSetupFailedError =>
      'Impossibile impostare il PIN. Riprova.';

  @override
  String get journalPinDeleteSemantics => 'Elimina cifra';

  @override
  String get journalEnterPinTitle => 'Inserisci il tuo PIN';

  @override
  String get journalEnterPinDescription =>
      'Inserisci il PIN per sbloccare il diario';

  @override
  String get journalSecureLedgerTitle => 'Sicurezza del diario';

  @override
  String get journalProtectedTitle => 'Il tuo diario è protetto';

  @override
  String get journalProtectedDescription =>
      'Il PIN è stato creato. Le tue riflessioni private sono ora protette.';

  @override
  String get journalProtectedCta => 'Apri il diario';

  @override
  String get journalLockedAppBarTitle => 'Accesso sospeso';

  @override
  String get journalLockedTitle => 'Diario bloccato';

  @override
  String get journalLockedCountdownLabel => 'Troppi tentativi errati. Attendi:';

  @override
  String get journalLockedDescription =>
      'Per sicurezza, l’accesso al diario è temporaneamente bloccato.';

  @override
  String get journalLockedBackHome => 'Torna alla Home';

  @override
  String get journalForgotPin => 'PIN dimenticato?';

  @override
  String get journalResetPinAppBarTitle => 'Reimposta il PIN del diario';

  @override
  String get journalResetPinTitle => 'Reimposta il PIN';

  @override
  String get journalResetPinDescription =>
      'Accedi di nuovo per creare un nuovo PIN. Il PIN attuale verrà sostituito.';

  @override
  String get journalResetPinWarning =>
      'Per tutelare la tua privacy, il vecchio PIN non potrà essere recuperato dopo la sostituzione.';

  @override
  String get journalPinWrongError => 'PIN errato. Riprova.';

  @override
  String get journalReauthAccountMismatchError =>
      'Questo accesso appartiene a un altro account. Accedi con l’account del diario che vuoi sbloccare.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimangono $countString tentativi',
      one: 'Rimane 1 tentativo',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle =>
      'Consenti a The Priest di leggere il diario';

  @override
  String get journalAiOptinSubtitle =>
      'Personalizza le letture in base a ciò che scrivi.';

  @override
  String get journalAiOptinConsentTitle =>
      'Consentire a The Priest di leggere il diario?';

  @override
  String get journalAiOptinConsentDescription =>
      'Vuoi consentire a The Priest di leggere il diario per personalizzare le tue letture? Puoi disattivare questa opzione in qualsiasi momento.';

  @override
  String get journalAiOptinConsentAccept => 'Consenti';

  @override
  String get journalAiOptinConsentDecline => 'Non ora';

  @override
  String get journalChangePinTitle => 'Cambia il PIN del diario';

  @override
  String get journalChangePinCurrentStep => 'Inserisci il PIN attuale';

  @override
  String get journalChangePinCurrentDescription =>
      'Conferma la tua identità prima di scegliere un nuovo PIN.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN del diario aggiornato';

  @override
  String get journalChangePinUpdatedDescription =>
      'Il tuo diario è ora protetto dal nuovo PIN.';

  @override
  String get journalChangePinUpdatedCta => 'Fine';

  @override
  String get journalChangePinMismatchError =>
      'I PIN non coincidono. Inserisci di nuovo il nuovo PIN.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Il PIN attuale non è corretto.';

  @override
  String get journalChangePinSuccess => 'Il PIN del diario è stato cambiato.';

  @override
  String get journalChangePinForgotCta => 'Hai dimenticato il PIN?';

  @override
  String get journalReauthExpiredError =>
      'La conferma dell’accesso ha richiesto troppo tempo. Accedi di nuovo per reimpostare il PIN.';

  @override
  String get journalEmptyTitle => 'Il tuo diario ti aspetta.';

  @override
  String get journalEmptyDescription =>
      'Annota pensieri, emozioni, sogni o riflessioni. Ogni pagina diventa parte del tuo percorso personale.';

  @override
  String get journalEmptyCta => 'Scrivi la prima pagina';

  @override
  String get journalCalendarDayEmpty => 'Nessuna voce in questo giorno.';

  @override
  String get journalLockedPromptMessage =>
      'Inserisci il PIN per accedere a questa funzione.';

  @override
  String get journalLockedPromptCta => 'Inserisci PIN';

  @override
  String get journalLoadFailedMessage => 'Impossibile caricare il diario.';

  @override
  String get journalRetryCta => 'Riprova';

  @override
  String get journalCalendarWeekdaySu => 'Do';

  @override
  String get journalCalendarWeekdayMo => 'Lu';

  @override
  String get journalCalendarWeekdayTu => 'Ma';

  @override
  String get journalCalendarWeekdayWe => 'Me';

  @override
  String get journalCalendarWeekdayTh => 'Gi';

  @override
  String get journalCalendarWeekdayFr => 'Ve';

  @override
  String get journalCalendarWeekdaySa => 'Sa';

  @override
  String get journalCalendarDayEntriesEmpty =>
      'Nessuna voce per questo giorno.';

  @override
  String get journalComposeWriteTitle => 'Scrivi nel diario';

  @override
  String get journalComposeEditTitle => 'Modifica voce del diario';

  @override
  String get journalComposeSave => 'Salva';

  @override
  String get journalComposeTitlePlaceholder => 'Titolo';

  @override
  String get journalComposeBodyPlaceholder => 'Scrivi ciò che hai in mente...';

  @override
  String get journalDetailTitle => 'Leggi il diario';

  @override
  String get journalDetailEditCta => 'Modifica voce';

  @override
  String get journalDeleteConfirmTitle => 'Eliminare la voce?';

  @override
  String get journalDeleteConfirmDescription =>
      'Questa voce verrà eliminata definitivamente dal diario. L’azione non può essere annullata.';

  @override
  String get journalDeleteConfirmCancelCta => 'Annulla';

  @override
  String get journalDeleteConfirmCta => 'Elimina';

  @override
  String get journalSaveConfirmTitle => 'Voce salvata';

  @override
  String get journalSaveConfirmDescription =>
      'La tua riflessione è pronta ogni volta che vorrai rileggerla.';

  @override
  String get journalSaveConfirmSaveCta => 'Leggi il diario';

  @override
  String get journalSaveConfirmDiscardCta => 'Torna all’elenco';

  @override
  String get journalCancelTitle => 'Scartare questa voce del diario?';

  @override
  String get journalCancelDescription =>
      'Se scarti questa voce, le modifiche non salvate andranno perse.';

  @override
  String get journalCancelKeepWritingCta => 'Continua a scrivere';

  @override
  String get journalCancelDiscardCta => 'Scarta voce';

  @override
  String get journalSaveSuccessMessage => 'Il diario è stato salvato.';

  @override
  String get journalBodyCannotBeEmpty =>
      'Il testo della voce non può essere vuoto.';

  @override
  String get journalTitleCannotBeEmpty =>
      'Il titolo della voce non può essere vuoto.';

  @override
  String get deleteJournalLabel => 'Elimina voce del diario';

  @override
  String get conversationAskTitle => 'Chiedi a The Priest';

  @override
  String get conversationAskDescription =>
      'Condividi ciò che ti incuriosisce. The Priest consulterà il tuo tema per offrirti spunti e consigli.';

  @override
  String get conversationAskPlaceholder => 'Scrivi la tua domanda...';

  @override
  String get conversationAskQuotaExhausted =>
      'Hai usato tutte le domande di oggi. Torna domani.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Hai usato tutte le domande di oggi per The Priest';

  @override
  String get conversationAskQuotaUpgrade =>
      'Passa ad Astara Pro per parlare con The Priest e ricevere consigli su misura per te.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Oggi rimangono $remaining/$total domande';
  }

  @override
  String get conversationAskSuggestions => 'Non sai cosa chiedere?';

  @override
  String get conversationAskSendSemantics => 'Invia domanda';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Cronologia, risposta non letta';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Per raggiungere il mio obiettivo, oggi dovrei scrivere o incontrarci di persona?';

  @override
  String get conversationGuideTravelOrSave =>
      'Mi conviene viaggiare o risparmiare nel prossimo futuro?';

  @override
  String get conversationGuideExReturn => 'Il mio ex potrebbe tornare?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Cronologia';

  @override
  String get conversationQuestionsTitle => 'Domanda';

  @override
  String get askLetterListTitle => 'Le tue lettere';

  @override
  String get askLetterListSubtitle => 'Messaggi di consulenza vedica';

  @override
  String get askLetterListToday => 'Oggi';

  @override
  String get askLetterListYesterday => 'Ieri';

  @override
  String get askLetterListEmpty => 'Le tue lettere appariranno qui.';

  @override
  String get askLetterListComposeSemantics => 'Chiedi a The Priest';

  @override
  String get conversationListEmptyTitle => 'La tua casella è vuota.';

  @override
  String get conversationListEmptyDescription =>
      'Invia la tua prima domanda per ricevere una risposta da The Priest.';

  @override
  String get conversationListStartAsking => 'Inizia a chiedere';

  @override
  String get conversationSuggestionTopicGeneral => 'Generale';

  @override
  String get conversationSuggestionTopicSelf => 'Sé';

  @override
  String get conversationSuggestionTopicLove => 'Amore';

  @override
  String get conversationSuggestionTopicSocial => 'Vita sociale';

  @override
  String get conversationSuggestionTopicWork => 'Lavoro';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Quali imprevisti potrebbero presentarsi questa settimana e come posso prepararmi?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Oggi ho qualcosa di importante da affrontare. Quali energie mi sostengono?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Come posso organizzare la settimana per sfruttare al meglio i giorni più favorevoli?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Su cosa dovrei concentrarmi per far andare bene la giornata di domani?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Quale tema attraversa la mia settimana e a cosa dovrei prestare attenzione?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Guardando al resto dell’anno, quali saranno i miei punti di svolta?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Sto valutando una scelta di vita importante. Quando avrò più lucidità per decidere?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Ho voglia di staccare. Qual è il periodo dell’anno migliore per un viaggio?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Sto pensando di ricominciare in una nuova città. È il momento giusto?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Cosa dovrei considerare prima di mettere radici in una casa tutta mia?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Sto valutando un acquisto importante. Dovrei procedere o aspettare?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Voglio rinnovare il mio look. È un buon momento per cambiare?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Quale fase della mia vita offre più crescita e soddisfazione?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Mi ritrovo sempre nella stessa situazione. Quale schema dovrei interrompere?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Sto attraversando un periodo difficile. Cosa può aiutarmi a voltare pagina?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Molte cose stanno cambiando nella mia vita. Cosa può darmi stabilità?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Le cose mi stanno andando bene. Come posso preservare questo buon momento?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Continuo a pensare a un sogno di stanotte. Quale messaggio potrebbe contenere?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Quali piccoli rituali o simboli portafortuna potrebbero darmi energia questa settimana?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Cosa mi sta chiedendo di imparare quest’anno?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Chi sono davvero, al di là dei ruoli che ricopro ogni giorno?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Quali talenti naturali sto usando poco e quali abitudini mi frenano?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Cosa mi aiuterebbe a fidarmi di più di me e a restare fedele a ciò che sono?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Faccio fatica ad accettare alcuni lati di me. Come posso farci pace?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'In quale ambito della mia vita è il momento di crescere?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Cosa mi dà davvero gioia e come posso farle più spazio?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Tendo a riflettere troppo sulle mie scelte. Come posso decidere con più serenità?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Come posso distinguere l’intuizione dalle mie paure?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Quale pratica di raccoglimento potrebbe calmare di più la mia mente?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'In quale momento della giornata mi sento naturalmente più in equilibrio?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Il mio umore oscilla molto. Cosa può aiutarmi a trovare stabilità ogni giorno?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Ho meno energia per fare le cose. Cosa può riaccendere la mia motivazione?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Mi pesa tutto ciò che devo gestire. Come posso alleggerire il carico?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Ultimamente ho perso la direzione. Quale piccolo passo può aiutarmi a ritrovarla?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Qual è il modo più sano per rilassarmi dopo una giornata tesa?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Quale routine quotidiana mi aiuterebbe a stare meglio?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Cosa c’è davvero alla base del mio rapporto con il denaro?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Cosa dice il mio tema natale dei miei bisogni emotivi?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Come posso trattarmi con più gentilezza quando sbaglio?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Quali abitudini di cura personale si accordano meglio con il mio tema?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Quale fase della mia vita è più favorevole a trovare un amore profondo?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'L’amore potrebbe arrivare nei prossimi mesi?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Cosa mi aspetta in amore nei prossimi dodici mesi?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Cosa potrebbe impedirmi di trovare la persona giusta?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Qualcuno intorno a me potrebbe provare sentimenti che non ho notato?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Ho appena conosciuto una persona che mi interessa. Vale la pena approfondire?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Il mio futuro partner potrebbe già far parte della mia cerchia?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Sto nascondendo ciò che provo per qualcuno. Come potrei aprirmi?';

  @override
  String get conversationSuggestionLoveDate =>
      'Quale tipo di appuntamento mi aiuterebbe a creare un legame autentico?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Quali qualità dovrei cercare in un compagno di vita?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Dove io e il mio partner siamo in sintonia e dove ci scontriamo?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Come possiamo avvicinarci e costruire insieme qualcosa di più profondo?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Quali abitudini potrebbero danneggiare la mia relazione senza che me ne accorga?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Io e il mio partner desideriamo davvero lo stesso futuro?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Ultimamente tra noi qualcosa è cambiato. Come posso ritrovare l’intesa con il mio partner?';

  @override
  String get conversationSuggestionLovePushPull =>
      'La nostra vicinanza va e viene. Cosa c’è dietro questo tira e molla?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Siamo pronti a convivere?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Quando potrebbe arrivare il matrimonio nel mio percorso?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Cosa può insegnarmi la mia ultima relazione sui miei bisogni in amore?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Soffro ancora per una separazione. Cosa può aiutarmi a guarire?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Quali relazioni mi fanno stare bene e quali mi prosciugano?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Gli altri mi deludono spesso. Le mie aspettative sono realistiche?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Come mi vedono gli altri quando mi conoscono?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Mi hanno invitato a un incontro. Vale la pena andarci?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Come posso gestire questioni di denaro con gli amici senza rovinare l’amicizia?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Ho bisogno di sostegno ma faccio fatica a chiederlo. Come posso farmi avanti?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'La mia famiglia ha progetti per me che non mi rispecchiano. Come posso spiegare il mio percorso?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Come posso fare nuove amicizie più facilmente?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Con quali tipi di persone sono più in sintonia come amici?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Come posso essere un amico migliore per le persone a cui tengo?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Ho litigato con un caro amico. Come possiamo fare pace?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Come posso migliorare il rapporto con la mia famiglia?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Come dovrei gestire le tensioni con parenti o suoceri?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Come posso porre dei limiti senza ferire le persone che amo?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Perché a volte mi sento solo anche in mezzo agli altri?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Come posso esprimere più chiaramente agli altri pensieri ed emozioni?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Qualcuno continua a mostrarmi interesse, ma non ricambio. Come posso dirglielo con tatto?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'È un buon momento per entrare in una nuova comunità, associazione o gruppo?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Quando è un buon momento per organizzare un incontro di famiglia o una rimpatriata con vecchi amici?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Come posso ricambiare ciò che ricevo dalle persone e dalla comunità intorno a me?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Cosa posso fare quest’anno per avanzare nella carriera?';

  @override
  String get conversationSuggestionWorkRaise =>
      'È un buon momento per chiedere un aumento?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Il mio ruolo attuale non mi entusiasma più. Quale lavoro potrebbe darmi un senso di realizzazione?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Non so se restare o lasciare il lavoro. Cosa dovrei valutare?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Come posso affrontare al meglio la prossima ricerca di lavoro?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Come posso costruire un rapporto di lavoro migliore con il mio responsabile?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Mi hanno offerto un ruolo più importante, ma temo la reazione del team. Come dovrei affrontarlo?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Qual è il mio stile naturale di leadership e come posso valorizzare il mio team?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Come posso far ascoltare le mie idee al lavoro?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Qual è la direzione generale della mia carriera quest’anno?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Quale tipo di lavoro valorizza i miei talenti naturali?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Ho ciò che serve per lavorare in proprio?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Ho un’idea imprenditoriale. È il momento giusto per avviarla?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Cosa dovrei valutare prima di mettermi in affari con qualcuno che conosco?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'La mia attività attraversa un periodo fiacco. Cosa può aiutarla a ripartire?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Riprendere gli studi darebbe alla mia carriera la spinta che cerco?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Come posso studiare in un modo adatto al mio modo di pensare?';

  @override
  String get conversationSuggestionWorkExam =>
      'Si avvicina un esame importante. Come posso restare calmo e dare il meglio?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Quali passi mi aiuterebbero a sentirmi più sicuro sul piano economico?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Ho messo da parte del denaro. Come dovrei affrontare l’idea di farlo crescere?';

  @override
  String get conversationComposeDescription =>
      'Condividi ciò che hai in mente. The Priest userà il tuo tema per offrirti un contesto e dei consigli.';

  @override
  String get conversationComposePlaceholder => 'Inserisci la tua domanda...';

  @override
  String get conversationComposeQuoteLabel => 'Domanda a The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Rimuovi citazione';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Citazione: $quote';
  }

  @override
  String get conversationListErrorTitle =>
      'Impossibile caricare le conversazioni.';

  @override
  String get conversationListErrorDescription =>
      'Controlla la connessione e riprova.';

  @override
  String get conversationListRetry => 'Riprova';

  @override
  String get conversationComposeLocationUnavailable =>
      'Impossibile rilevare la posizione attuale. Attiva l’accesso alla posizione e riprova.';

  @override
  String get conversationDetailYourLabel => 'Tu';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest sta leggendo';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Esaminiamo il tuo tema per offrirti contesto e consigli';

  @override
  String get conversationWaitingReviewingShared =>
      'Esaminiamo con attenzione ciò che hai condiviso';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Esploriamo ciò che conta per te';

  @override
  String get conversationWaitingConnectingInformation =>
      'Colleghiamo le informazioni che hai fornito';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Consideriamo diverse prospettive sulla tua domanda';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Riuniamo i punti principali';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Prepariamo una risposta per te';

  @override
  String get conversationWaitingReadingChart => 'Leggiamo il tuo tema natale';

  @override
  String get conversationWaitingQuestionInChart =>
      'Esaminiamo la tua domanda nel contesto del tuo tema';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Colleghiamo gli elementi del tuo tema natale';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Cerchiamo i collegamenti pertinenti nel tuo tema';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Esploriamo i temi più evidenti del tuo tema natale';

  @override
  String get conversationWaitingChartAndInterest =>
      'Colleghiamo il tuo tema a ciò che conta per te';

  @override
  String get conversationWaitingChartPerspectives =>
      'Cerchiamo nuove prospettive nel tuo tema natale';

  @override
  String get conversationWaitingChartConsiderations =>
      'Esploriamo il tuo tema per trovare spunti da considerare';

  @override
  String get conversationWaitingDistillingUseful =>
      'Individuiamo ciò che può esserti utile';

  @override
  String get conversationWaitingConnectingContext =>
      'Colleghiamo le prospettive alla tua situazione';

  @override
  String get conversationWaitingClearExplanation =>
      'Cerchiamo un modo chiaro e accessibile per spiegare';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Riuniamo prospettive e suggerimenti per te';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Valutiamo suggerimenti adatti a ciò che hai condiviso';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Organizziamo i punti principali della risposta';

  @override
  String get conversationDetailIncomplete => 'Risposta incompleta';

  @override
  String get conversationDetailGenerationFailed =>
      'Impossibile generare la risposta.';

  @override
  String get conversationDetailRetryGeneration => 'Chiedi di nuovo';

  @override
  String get conversationDetailReconnecting => 'Tentativo di riconnessione...';

  @override
  String get conversationDetailOffline =>
      'Stai visualizzando i messaggi salvati. Riconnettiti per caricare l’ultima risposta.';

  @override
  String get conversationDetailLoadingOlder =>
      'Caricamento dei messaggi precedenti';

  @override
  String get conversationDetailRetryOlder => 'Riprova';

  @override
  String get conversationDetailJumpToLatest => 'Vai all’ultimo messaggio';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Impossibile caricare questa conversazione.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Controlla la connessione e riprova.';

  @override
  String get conversationDetailRetry => 'Riprova';

  @override
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  ) {
    return '$sender, $time: $content';
  }

  @override
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  ) {
    return '$sender: $content';
  }

  @override
  String get settingsAstrologySystemTitle => 'Sistema astrologico';

  @override
  String get settingsNotificationsTitle => 'Notifiche';

  @override
  String get settingsNotificationsStatusChecking => 'Verifica in corso…';

  @override
  String get settingsNotificationsStatusEnabled => 'Attivate';

  @override
  String get settingsNotificationsStatusProvisional => 'Provvisorie';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Non impostate';

  @override
  String get settingsNotificationsStatusDisabled => 'Disattivate';

  @override
  String get settingsNotificationsStatusUnavailable => 'Non disponibili';

  @override
  String get westernDescription =>
      'Astrologia siderale reinterpretata in chiave occidentale. Si concentra sulla personalità, la profondità emotiva, le relazioni e le interazioni planetarie';

  @override
  String get westernSystemName => 'Astrologia siderale';

  @override
  String get vedicDescription =>
      'Astrologia vedica (Jyotish) incentrata su nakshatra, dasha, cicli di vita e tempistiche dei temi significativi';

  @override
  String get settingsReadingVoiceTitle => 'Tono delle letture';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Narratore poetico';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Scegli l’archetipo che guiderà la tua interpretazione astrologica';

  @override
  String get settingsReadingDepthTitle => 'Profondità delle letture';

  @override
  String get settingsReadingDepthBalanced => 'Equilibrata';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Scegli il livello di dettaglio spirituale della tua Mappa della vita';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN di sicurezza del diario';

  @override
  String get settingsJournalSecurityPinCreate => 'Crea PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Cambia PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle =>
      'ABBONAMENTO E PORTAFOGLIO';

  @override
  String get settingsCurrentSubscriptionTitle => 'Abbonamento attuale';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratuito (attivo)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (attivo)';

  @override
  String get settingsRestorePurchasesTitle => 'Ripristina acquisti';

  @override
  String get settingsLegalsSectionTitle => 'NOTE LEGALI';

  @override
  String get settingsTermsAndConditionsTitle => 'Termini e condizioni';

  @override
  String get settingsPrivacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String get settingsLogoutTitle => 'Esci';

  @override
  String get settingsDeleteAccountTitle => 'Elimina account';

  @override
  String get settingsLanguageTitle => 'Lingua';

  @override
  String get settingsLanguageOptionEnglish => 'Inglese';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamita';

  @override
  String get somethingWentWrong => 'Si è verificato un problema. Riprova.';

  @override
  String get updateSuccess => 'Aggiornamento riuscito.';

  @override
  String get logoutConfirmTitle => 'Vuoi uscire per ora?';

  @override
  String get logoutConfirmDescription =>
      'Puoi accedere di nuovo in qualsiasi momento. Il diario, le letture e il tuo percorso resteranno al sicuro.';

  @override
  String get logoutConfirmStay => 'Resta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountConfirmDescription =>
      'Il tuo account verrà disattivato ora ed eliminato definitivamente dopo 30 giorni. Per annullare l’eliminazione, accedi prima di allora e conferma la riattivazione. Dopo 30 giorni perderai:';

  @override
  String get deleteAccountJournalData =>
      'Tutte le voci e le note personali del diario';

  @override
  String get deleteAccountAskHistory =>
      'L’intera cronologia delle domande astrologiche';

  @override
  String get deleteAccountSubscriptionData => 'I dati dell’abbonamento';

  @override
  String get deleteAccountPermanently => 'Elimina account tra 30 giorni';

  @override
  String get reactivateAccountTitle => 'Riattivare il tuo account?';

  @override
  String get reactivateAccountDescription =>
      'L’eliminazione del tuo account è programmata. Continuando, lo riattiverai, annullerai la richiesta di eliminazione e interromperai il conto alla rovescia di 30 giorni. Il diario e le letture resteranno disponibili.';

  @override
  String get reactivateAccountConfirm => 'Riattiva e accedi';

  @override
  String get reactivateAccountCancel => 'Mantieni l’eliminazione programmata';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get deleteAccountSuccess =>
      'Il tuo account è disattivato e verrà eliminato tra 30 giorni.';

  @override
  String get logoutSuccess => 'Hai effettuato la disconnessione.';

  @override
  String get conversationLocationPermissionTitle =>
      'Consenti la posizione per chiedere a The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'La tua posizione aiuta The Priest a offrirti consigli per il luogo in cui ti trovi. La domanda e la descrizione restano salvate qui e non verranno inviate finché non consentirai l’accesso alla posizione.';

  @override
  String get conversationLocationPermissionAction => 'Consenti posizione';

  @override
  String get conversationLocationSettingsDescription =>
      'L’accesso alla posizione è disattivato per Astara. Attivalo nelle Impostazioni, poi torna per continuare. La domanda e la descrizione resteranno qui finché non avrai concesso l’accesso.';

  @override
  String get onboardingLocationTitle => 'Prima di iniziare';

  @override
  String get onboardingLocationDescription =>
      'Potremmo chiederti occasionalmente la posizione per rendere le letture più accurate. Non condivideremo né venderemo mai la tua posizione a terzi.';

  @override
  String get onboardingLocationAllow => 'Consenti';

  @override
  String get onboardingLocationSkip => 'Salta per ora';

  @override
  String get locationPermissionSettingsTitle =>
      'Attiva l’accesso alla posizione';

  @override
  String get locationPermissionSettingsDescription =>
      'La posizione è disattivata per Astara. Attivala nelle Impostazioni per adattare le letture al luogo in cui ti trovi.';

  @override
  String get locationPermissionSettingsOpenAction => 'Apri Impostazioni';

  @override
  String get locationPermissionSettingsDismiss => 'Non ora';

  @override
  String get notificationPermissionSettingsTitle => 'Attiva le notifiche';

  @override
  String get notificationPermissionSettingsDescription =>
      'Le notifiche sono disattivate per Astara. Attivale nelle Impostazioni per ricevere gli aggiornamenti.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Apri Impostazioni';

  @override
  String get rectificationScreenTitle => 'Rettifica dell’ora di nascita';

  @override
  String get rectificationIntroParagraph1 =>
      'Un’ora di nascita accurata aiuta a rendere più precisi il tema natale e la Mappa della vita.';

  @override
  String get rectificationIntroParagraph2 =>
      'La nostra IA confronta eventi importanti del tuo passato per stimare l’ora di nascita più coerente con le informazioni disponibili.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'La prima rettifica è completamente gratuita.';

  @override
  String get rectificationIntroStartButton => 'Inizia';

  @override
  String get rectificationScreeningStepLabel =>
      'PASSAGGIO 1/2: VERIFICA INIZIALE';

  @override
  String get rectificationScreeningTitle => 'Conosci la tua ora di nascita?';

  @override
  String get rectificationScreeningSubtitle =>
      'Queste informazioni aiutano l’IA a scegliere la direzione dell’analisi.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Conosco solo una fascia oraria';

  @override
  String get rectificationScreeningRangeFromLabel => 'Dalle';

  @override
  String get rectificationScreeningRangeToLabel => 'Alle';

  @override
  String get rectificationScreeningRangeError =>
      'L’intervallo deve essere maggiore di zero e non superare le 4 ore.';

  @override
  String get rectificationScreeningNoteAdd => 'Aggiungi nota';

  @override
  String get rectificationScreeningNoteHide => 'Nascondi nota';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Es.: mia madre dice che sono nato verso l’ora di pranzo, tra le 11 e le 13 circa.';

  @override
  String get rectificationScreeningContinueButton => 'Continua';

  @override
  String get rectificationQaStepLabel => 'PASSAGGIO 2/2: INFORMAZIONI';

  @override
  String rectificationQaScreeningSummaryRange(
    String caseLabel,
    String start,
    String end,
  ) {
    return '$caseLabel · $start – $end';
  }

  @override
  String get rectificationQaPriestName => 'The Priest';

  @override
  String get rectificationQaPriestSubtitle => 'Analisi del tuo tema natale';

  @override
  String get rectificationQaComposerPlaceholder =>
      'Inserisci la tua risposta...';

  @override
  String get rectificationQaWaitingLabel =>
      'The Priest sta leggendo il tuo tema';

  @override
  String get rectificationQaQuotaExhausted =>
      'Hai usato la rettifica di questo mese. Torna il mese prossimo per affinare di nuovo l’ora di nascita.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Hai già usato la rettifica gratuita per questo account. Passa a Pro per affinare di nuovo l’ora di nascita.';

  @override
  String get rectificationQaResultLabel => 'Risultato preliminare';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendente / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Applica';

  @override
  String get rectificationQaResultSkipButton => 'Salta';

  @override
  String get rectificationApplySheetTimeLabel => 'Ora di nascita selezionata';

  @override
  String get rectificationApplySheetWarning =>
      'Puoi cambiare l’ora selezionata entro 2 giorni. Dopo, il tema verrà bloccato e dovrai avviare una nuova rettifica per affinarlo.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 giorni';

  @override
  String get rectificationApplySheetConfirmButton => 'Conferma e applica';

  @override
  String get rectificationApplySheetBackButton => 'Indietro';

  @override
  String get rectificationApplyToastSuccess =>
      'Mappa della vita sbloccata! Hai 2 giorni per scegliere gratuitamente un’altra opzione.';

  @override
  String get rectificationSwapCountdownLabel => 'Tempo rimasto per modificare';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days g';
  }

  @override
  String get rectificationSwapExplanation =>
      'Sei ancora nei 2 giorni in cui puoi cambiare gratuitamente. Se vuoi affinare ulteriormente l’ora, scegli un’altra opzione qui sotto:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'Attendibilità: $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Applica nuova opzione';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'Oppure vuoi ricominciare?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Esegui una nuova rettifica';

  @override
  String get currentSubscriptionTitle => 'Il tuo abbonamento';

  @override
  String get currentSubscriptionSubtitle =>
      'Gestisci il piano e scopri cosa include';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro mensile';

  @override
  String get currentSubscriptionPlanYearly => 'Pro annuale';

  @override
  String get currentSubscriptionStatusActive => 'ATTIVO';

  @override
  String get currentSubscriptionStatusGracePeriod => 'PERIODO DI TOLLERANZA';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'NUOVO TENTATIVO DI ADDEBITO';

  @override
  String get currentSubscriptionStatusExpired => 'SCADUTO';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Prossimo rinnovo: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Scade il: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ mese';

  @override
  String get currentSubscriptionPerYear => '/ anno';

  @override
  String get currentSubscriptionThanks =>
      'Il tuo accesso Pro è pienamente attivo. Grazie di far parte di Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'FUNZIONI PRO INCLUSE';

  @override
  String get currentSubscriptionPurchased =>
      'Hai Pro. Tutte le funzioni premium sono sbloccate.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Letture audio Jyotishi illimitate';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Letture approfondite del tema natale';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Assistenza e consigli prioritari dell’astrologo';

  @override
  String get vedicProAdFreeEnvironment => 'Esperienza senza pubblicità';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Backup offline cifrato e sincronizzazione del diario';

  @override
  String get journalSignInToReset => 'Accedi per reimpostare';

  @override
  String get journalResetSuccessTitle => 'Il tuo PIN è stato reimpostato';

  @override
  String get journalResetSuccessDescription =>
      'Il nuovo PIN è pronto. Ora puoi usarlo per aprire il diario.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Il PIN del diario è stato aggiornato. Usa il nuovo PIN al prossimo sblocco.';

  @override
  String get journalBackToSettings => 'Torna alle Impostazioni';

  @override
  String get userNotAuthenticated => 'Utente non autenticato';

  @override
  String get commonSendFailedRetry => 'Invio non riuscito, riprova';

  @override
  String get commonSending => 'Invio in corso';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Recupera il tuo accesso astrologico';

  @override
  String get recoverCosmicAccessDescription =>
      'Hai già acquistato Pro con questo account App Store o su un dispositivo precedente? Tocca qui sotto per ripristinare e verificare gli acquisti.';

  @override
  String get synastryWindowOneYear => 'Prossimo anno';

  @override
  String get synastryWindowThreeYears => '± 3 anni';

  @override
  String get synastryWindowSevenYears => 'Prossimi 7 anni';

  @override
  String get synastryEmptyProfiles =>
      'Aggiungi una persona per scoprire la vostra compatibilità.';

  @override
  String get synastryAddProfile => 'Aggiungi persona';

  @override
  String get synastryIntentLabel => 'Tipo di relazione';

  @override
  String get synastryIntentLove => 'Amore';

  @override
  String get synastryIntentFriendship => 'Amicizia';

  @override
  String get synastryIntentPartnership => 'Collaborazione';

  @override
  String get synastrySubmit => 'Esplora la compatibilità';

  @override
  String synastryRemaining(int count) {
    return 'Letture rimanenti: $count';
  }

  @override
  String get synastryScreenTitle => 'Compatibilità dei temi';

  @override
  String get synastryScreenSubtitle =>
      'Confronta due temi natali secondo i principi del Kundli Milan per esplorare gli schemi della vostra compatibilità.';

  @override
  String get synastryOwnChartLabel => 'Il tuo tema';

  @override
  String get synastryPartnerChartLabel => 'Il suo tema';

  @override
  String get synastryAddChartAction => 'Aggiungi';

  @override
  String get synastryFeatureCompatibilityPoints => 'Punti di compatibilità';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Congiunzioni planetarie';

  @override
  String get synastryFeatureKarmicBonding =>
      'Indicatori di legame spirituale e karmico';

  @override
  String get synastryFeatureSealedRemedies =>
      'Rimedi astrologici sigillati di The Priest';

  @override
  String get synastryHistoryTitle => 'Persone già confrontate';

  @override
  String synastryProfileCapFree(int count) {
    return 'Hai raggiunto il limite di $count profili del piano gratuito.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Passa a Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Hai raggiunto il limite di $count profili del piano Pro.';
  }

  @override
  String get synastryReadingPendingLabel => 'Caricamento';

  @override
  String get synastryBirthDateHint => 'GG / MM / AAAA';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Periodo della lettura';

  @override
  String get synastrySheetTitle => 'Aggiungi una nuova persona';

  @override
  String get synastrySheetSubtitle =>
      'Inserisci dati di nascita accurati per calcoli precisi della compatibilità Ashtakoota.';

  @override
  String get synastryBirthDateLabel => 'Data di nascita';

  @override
  String get synastryBirthTimeLabel => 'Ora di nascita';

  @override
  String get synastrySaveProfile => 'Salva persona';

  @override
  String get synastryPendingTitle => 'Analisi della compatibilità...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest sta leggendo e collegando i dettagli per preparare una lettura personale per te. Potrebbero volerci alcuni minuti!';

  @override
  String get synastryPendingPreparationTitle => 'Raccogliamo i dettagli';

  @override
  String get synastryPendingPreparationDescription =>
      'Confrontiamo i vostri dati di compatibilità';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Organizziamo i dati di entrambi';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Mettiamo a confronto i due temi';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Prepariamo i dati per la lettura';

  @override
  String get synastryPendingNarrativeTitle =>
      'Leggiamo la vostra compatibilità';

  @override
  String get synastryPendingNarrativeDescription =>
      'Colleghiamo gli elementi della lettura';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Esploriamo i vostri punti d’incontro';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Esaminiamo somiglianze e differenze';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Consideriamo il vostro modo di relazionarvi';

  @override
  String get synastryPendingFinalizationTitle => 'Ultimi ritocchi';

  @override
  String get synastryPendingFinalizationDescription =>
      'Il risultato verrà salvato nelle Notifiche';

  @override
  String get synastryPendingLeaveHint =>
      'Puoi lasciare questa pagina e tornare più tardi.';

  @override
  String get welcomeToPro => 'Benvenuto in Astara Pro';

  @override
  String get synastryViewLabel => 'Vedi sinastria';

  @override
  String get lifeAspectUnlockReadingButton => 'Sblocca la lettura completa';

  @override
  String get synastryLockedUnlockButton => 'Sblocca la lettera completa';

  @override
  String get synastryLettersScreenTitle => 'Lettere';

  @override
  String get synastryLettersEmpty =>
      'Non ci sono ancora lettere di compatibilità. Esplora la Sinastria per crearne una.';

  @override
  String get synastryLettersErrorTitle =>
      'Impossibile caricare le tue lettere.';

  @override
  String get synastryLettersErrorDescription =>
      'Controlla la connessione e riprova.';

  @override
  String get synastryLettersRetry => 'Riprova';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Lettera di compatibilità — $intent con $name';
  }

  @override
  String get synastryLetterStateSealed => 'Sigillata';

  @override
  String get synastryLetterStateOpened => 'Aperta';

  @override
  String get synastryLetterStateLocked =>
      'Il tuo piano è scaduto. Rinnova per sbloccare questa lettera.';

  @override
  String get synastryResultScreenTitle => 'Risultato della sinastria';

  @override
  String get synastryResultSealedTitle => 'Tocca per aprire la lettura';

  @override
  String get synastryResultSealedSubtitle =>
      'Scopri cosa rivelano le stelle sul vostro legame.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Impossibile aprire questa lettera.';

  @override
  String get synastryReadingScreenTitle => 'Lettera di compatibilità sigillata';

  @override
  String get synastryReadingTabOverview => 'Panoramica';

  @override
  String get synastryReadingTabScore => 'Punteggio di compatibilità';

  @override
  String get synastryReadingHighlightsHeading =>
      'Punti principali della lettura';

  @override
  String get synastryReadingKootaHeading => 'Dettagli Ashta Koota (8 Koota)';

  @override
  String get synastryReadingLockedTitle => 'Questa lettera è bloccata';

  @override
  String get synastryReadingLockedDescription =>
      'Passa a Pro per rileggere questa lettera di compatibilità.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Congiunzioni strette';

  @override
  String get synastryReadingOverviewLabel =>
      'Panoramica della sinastria astrologica';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Il tuo ascendente è in $signA\nL’ascendente di $partnerName è in $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Rapporto tra i governatori dell’ascendente con $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Stesso governatore';

  @override
  String get synastryLordRelationshipFriend => 'Governatori amici';

  @override
  String get synastryLordRelationshipEnemy => 'Governatori nemici';

  @override
  String get synastryLordRelationshipNeutral => 'Governatori neutrali';

  @override
  String get synastryReadingLagnaSameSign => 'Stesso segno ascendente';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Percorso delle dimore lunari';

  @override
  String get synastryDashaTagSupportive => 'Favorevole';

  @override
  String get synastryDashaTagNeutral => 'Neutro';

  @override
  String get synastryDashaTagCaution => 'Cautela';

  @override
  String get synastryDashaJourneyThisYear =>
      'Il percorso della vostra relazione quest’anno';

  @override
  String get synastryDashaLevelMajor => 'Principale';

  @override
  String get synastryDashaLevelSub => 'Sottoperiodo';

  @override
  String get synastryDashaLevelSubSub => 'Sottosottoperiodo';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Eccezionalmente forte';

  @override
  String get synastryConjunctionStrengthStrong => 'Forte attrazione';

  @override
  String get synastryConjunctionStrengthModerate => 'Influenza costante';

  @override
  String get synastrySubmissionSuccess => 'Profilo creato';

  @override
  String get synastryKootaSocialArchetype => 'Archetipo sociale';

  @override
  String get synastryKootaMutualAttractionType =>
      'Tipo di attrazione reciproca';

  @override
  String get synastryKootaLunarFortuneCycle => 'Ciclo della fortuna lunare';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Tipo di compatibilità istintiva';

  @override
  String get synastryKootaMentalRapport => 'Intesa mentale';

  @override
  String get synastryKootaTemperamentGroup => 'Gruppo di temperamento';

  @override
  String get synastryKootaMoonSignHarmony => 'Armonia dei segni lunari';

  @override
  String get synastryKootaElementalChannel => 'Canale elementale';

  @override
  String get synastryKootaUnknown => 'Fattore di compatibilità';

  @override
  String get contentReadingLoadFailedTitle =>
      'Impossibile caricare la tua lettura';

  @override
  String get contentReadingLoadFailedDescription =>
      'Si è verificato un problema. Riprova.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get calendarPersonalPhases => 'Fasi personali';

  @override
  String get calendarPersonalIntervals => 'Intervalli personali originali';

  @override
  String get calendarMuhurtaWindows => 'Orari specifici per attività';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count fasce orarie omesse dalla citazione.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count intervalli omessi dalla citazione.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Continuare senza l’ora di nascita?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Puoi continuare ora. In seguito, trova e applica la tua ora di nascita in Cicli per sbloccare la tua Mappa della Vita.';

  @override
  String get onboardingUnknownTimeAgree => 'Accetto';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Trova l’ora di nascita';

  @override
  String get nakshatraAshwini => 'Ashwini (Guarigione & Rinnovamento)';

  @override
  String get nakshatraBharani => 'Bharani (Sostegno & Trasformazione)';

  @override
  String get nakshatraKrittika => 'Krittika (Taglio & Purificazione)';

  @override
  String get nakshatraRohini => 'Rohini (Crescita & Fertilità)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Ricerca & Scoperta)';

  @override
  String get nakshatraArdra => 'Ardra (Tempesta & Trasformazione)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Rinnovamento & Ritorno)';

  @override
  String get nakshatraPushya => 'Pushya (Nutrimento & Crescita)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Abbraccio & Legame)';

  @override
  String get nakshatraMagha => 'Magha (Regalità & Ascendenza)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Piacere & Creatività)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Collaborazione & Impegno)';

  @override
  String get nakshatraHasta => 'Hasta (Abilità & Maestria)';

  @override
  String get nakshatraChitra => 'Chitra (Bellezza & Splendore)';

  @override
  String get nakshatraSwati => 'Swati (Indipendenza & Libertà)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambizione & Realizzazione)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Amicizia & Devozione)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Leadership & Autorità)';

  @override
  String get nakshatraMula => 'Mula (Radici & Origini)';

  @override
  String get nakshatraPurvaAshadha =>
      'Purva Ashadha (Determinazione & Vittoria)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Resistenza & Trionfo)';

  @override
  String get nakshatraShravana => 'Shravana (Ascolto & Apprendimento)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Ricchezza & Ritmo)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Guarigione & Mistero)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Profondità & Saggezza)';

  @override
  String get nakshatraRevati => 'Revati (Prosperità & Protezione)';

  @override
  String get adsMeasurementTitle => 'Ad measurement';

  @override
  String get adsMeasurementDescription =>
      'Allow Astara to share install, trial and purchase events with Google, Meta and TikTok to measure ads. Your choice does not affect app access. You can change it in Profile.';

  @override
  String get adsMeasurementAllow => 'Allow measurement';

  @override
  String get adsMeasurementDecline => 'Do not allow';
}
