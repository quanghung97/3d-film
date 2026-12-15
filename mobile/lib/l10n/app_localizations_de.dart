// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Start';

  @override
  String get homeViewPaywall => 'Abos ansehen';

  @override
  String homeGreeting(String name) {
    return 'Hallo, $name!';
  }

  @override
  String get homeGreetingFallback => 'Hallo!';

  @override
  String get homeUpcomingPlay => 'Abspielen';

  @override
  String get homeUpcomingTitle => 'Bevorstehendes Ereignis';

  @override
  String get homeChatWithPriest => 'Mit The Priest chatten';

  @override
  String get homeUpcomingTransitsEmpty =>
      'In den nächsten 3 Monaten gibt es keine größeren Transite.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Deine kommenden Transite konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get homeTransitOrbitLabel => 'Transit-Zeitachse';

  @override
  String get homeTransitOrbitToday => 'Aktuell';

  @override
  String get homeTransitOrbitTimingPast => 'Vergangen';

  @override
  String get homeTransitOrbitTimingOngoing => 'Aktuell';

  @override
  String get homeTransitOrbitTimingFuture => 'Bevorstehend';

  @override
  String get homeTransitOrbitViewDetail => 'Details ansehen';

  @override
  String get homeTransitOrbitAsk => 'Zu diesem Transit fragen';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Haus $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'EINTRITT';

  @override
  String get homeTransitMilestoneExact => 'EXAKT';

  @override
  String get homeTransitMilestoneExit => 'AUSTRITT';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Vedisches Horoskop',
      'other': 'Siderisches Horoskop',
    });
    return 'Horoskopbezug · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'einen Aspekt',
      'ingress': 'ein Ereignis',
      'event': 'ein Ereignis',
      'other': '$source',
    });
    return '$planet in $sign, verbunden mit Haus $house durch $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Periode',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Unterperiode',
      'praty': 'Kleinperiode',
      'other': 'Periode',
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
      other: 'herrscht über die Häuser $houses',
      one: 'herrscht über Haus $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'Geburtsposition: Haus $house';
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
      'direct': 'Direkte',
      'indirect': 'Indirekte',
      'other': 'Astrologische',
    });
    return '$_temp0 Verbindung über $lord ($tier), während $planet durch $sign in Haus $house zieht.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Haus $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Periode';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Warum das für dich wichtig ist';

  @override
  String get copy => 'Kopieren';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage aktiv',
      one: 'Noch 1 Tag aktiv',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Aktiv um $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'The Priest fragen';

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
    return '$planet ist von $fromSign in $toSign gewechselt.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet ist in $toSign eingetreten.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet ist in $sign rückläufig geworden.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet ist in $sign wieder direktläufig geworden.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet steht in $sign und durchläuft eine neue Transitphase.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet steht derzeit in $sign. Damit treten die Themen $focus im Kontext dieses Zeichens hervor.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet ist von $fromPosition zu $toPosition gewechselt. Der Transit findet damit in einem neuen Kontext statt.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet zieht jetzt durch $nakshatra. Diese Position prägt zusätzlich, wie sich die Themen $focus ausdrücken.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return 'Über $nakshatra herrscht $ruler. Der Einfluss von $ruler prägt dadurch den Transit von $planet zusätzlich.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet steht in Pada $division von $nakshatra. Das verfeinert, wie sich dieser Einfluss innerhalb des Nakshatras ausdrückt.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet ist vom Nakshatra $fromNakshatra in $toNakshatra gewechselt.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet ist in das Nakshatra $toNakshatra eingetreten.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign von $fromNakshatra zu $toNakshatra gewechselt. Der Transit bleibt im selben Zeichen, doch die Themen $focus nehmen nun die Färbung von $toNakshatra an.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet steht jetzt in $toNakshatra innerhalb von $sign. Die Themen $focus werden dadurch von diesem Nakshatra geprägt.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return 'Über $toNakshatra herrscht $ruler. Der Einfluss von $ruler prägt dadurch zusätzlich, wie sich dieser Transit ausdrückt.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet steht jetzt in Pada $pada von $toNakshatra. Das verfeinert den Ausdruck dieses Nakshatras.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ist in $nakshatra von Pada $fromPada zu Pada $toPada gewechselt.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ist in Pada $toPada von $nakshatra eingetreten.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet hat innerhalb von $nakshatra das Pada gewechselt.';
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
    return '$planet ist in $nakshatra im Zeichen $sign von Pada $fromPada zu Pada $toPada gewechselt. Dieser feinere Wechsel innerhalb desselben Nakshatras verändert, wie sich die Themen $focus ausdrücken.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet steht jetzt in einem neuen Pada von $nakshatra im Zeichen $sign. Diese Position verfeinert den Ausdruck der Themen $focus, ohne dass das Nakshatra wechselt.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Nimm diesen Wechsel zum Anlass, über die Themen nachzudenken, die dieser Planet in den Vordergrund rückt.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign richtet den $house. Drishti auf $aspected in $aspectedSign. Dadurch treten die Themen von $aspecting in direkte Beziehung zu den Themen von $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Noch $count Std. aktiv';
  }

  @override
  String get transitDetailClose => 'Transitdetails schließen';

  @override
  String get transitDetailWesternNorthNode => 'Aufsteigender Mondknoten';

  @override
  String get transitDetailWesternSouthNode => 'Absteigender Mondknoten';

  @override
  String get transitDetailFocusSun =>
      'Lebenssinn, Vitalität und Selbstausdruck';

  @override
  String get transitDetailFocusMoon =>
      'Gefühle, Sicherheit und deine Reaktionen';

  @override
  String get transitDetailFocusMercury =>
      'Denken, Kommunikation und Informationsverarbeitung';

  @override
  String get transitDetailFocusVenus => 'Beziehungen, Harmonie und deine Werte';

  @override
  String get transitDetailFocusMars =>
      'Antrieb, Handeln und dein Umgang mit Energie';

  @override
  String get transitDetailFocusJupiter =>
      'Wachstum, Überzeugungen und deine Suche nach Sinn';

  @override
  String get transitDetailFocusSaturn =>
      'Verantwortung, Grenzen und der sorgfältige Aufbau von Strukturen';

  @override
  String get transitDetailFocusRahu =>
      'Ehrgeiz, Aufmerksamkeit und Erfahrungen, die dich anziehen';

  @override
  String get transitDetailFocusKetu =>
      'Loslassen, innere Distanz und Vertrautes';

  @override
  String get transitDetailFocusUranus =>
      'Veränderung, Freiheit und das Bedürfnis nach neuen Wegen';

  @override
  String get transitDetailFocusNeptune => 'Intuition, Ideale und noch Unklares';

  @override
  String get transitDetailFocusPluto =>
      'Wandlung, Macht und tiefgreifende Veränderung';

  @override
  String get transitDetailFocusUnknown =>
      'die Themen, die dieser Planet in den Vordergrund rückt';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet zieht weiter durch $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign eingetreten. Dadurch erhalten die Themen $focus einen neuen Kontext.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign eingetreten. Für die Themen $focus eröffnet sich damit ein neuer Kontext.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign rückläufig geworden. Das lädt dazu ein, die Themen $focus erneut genauer zu betrachten.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign rückläufig geworden. Die Themen $focus rücken damit erneut zur genaueren Betrachtung in den Fokus.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign wieder direktläufig geworden. Damit beginnt eine neue Phase für die Themen $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ist in $sign wieder direktläufig geworden und führt die Themen $focus in eine neue Phase.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet zieht weiterhin durch $sign. Die Themen $focus bleiben im selben Zeichen verankert, während sich die Schwerpunkte des Transits verschieben.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Gibt es bei diesem Thema etwas, das du gerade noch einmal genauer betrachten möchtest?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Gibt es bei diesem Thema etwas, das sich jetzt bereit für den nächsten Schritt anfühlt?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Bemerkst du innerhalb desselben übergeordneten Themas eine feine Veränderung?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Achte darauf, wie sich der Schwerpunkt mit dem Eintritt des Planeten in ein neues Nakshatra verändert.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Welches kleine Detail dieses Themas verdient etwas mehr Aufmerksamkeit?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Achte darauf, wie sich die Themen $focus in dieser Phase anders zeigen könnten.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign wirkt auf $aspected in $aspectedSign. Die Themen Wachstum, Überzeugungen und Sinn von $aspecting treffen auf die Gefühle und inneren Reaktionen, für die $aspected steht.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign richtet den neunten Drishti auf $aspected in $aspectedSign. Die Themen Wachstum, Überzeugungen und Sinn von $aspecting wirken auf die Gefühle und inneren Reaktionen, für die $aspected steht.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Die Themen $castingFocus stehen in Wechselwirkung mit den Themen $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Könnte dir ein weiter gefasster Blick helfen, deine Gefühle klarer zu verstehen?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign bündeln ihre Einflüsse. Diese Verbindung hebt die Themen beider Planeten gleichzeitig hervor.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign bilden eine unterstützende Verbindung. Die Themen beider Planeten ergänzen sich tendenziell und schaffen Raum für konstruktive Entwicklung.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign bilden eine spannungsreiche Verbindung. Unterschiede zwischen den Themen beider Planeten werden deutlicher und können aktives Handeln erfordern.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign bilden eine harmonische Verbindung. Die Themen beider Planeten unterstützen sich tendenziell auf natürliche Weise.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign stehen einander gegenüber. Diese Verbindung betont, wie wichtig es ist, beide Seiten klar zu sehen und ihre Themen ins Gleichgewicht zu bringen.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign und $aspected in $aspectedSign bilden eine Verbindung, deren Einflüsse nicht leicht zusammenpassen. Die Themen beider Planeten können Anpassungen brauchen, um besser zusammenzuwirken.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign steht in Verbindung mit $aspected in $aspectedSign. Dadurch rücken die Themen beider Planeten gleichzeitig in den Fokus.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Welches Thema tritt gerade am stärksten hervor, während der Einfluss von $aspecting auf $aspected wirkt?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Was verdient mehr Aufmerksamkeit, wenn die Themen von $aspecting und $aspected gemeinsam hervortreten?';
  }

  @override
  String get transitDetailReadingLabel => 'Was dieser Transit bedeutet';

  @override
  String get transitDetailGuidanceLabel => 'Ein behutsamer Impuls';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Noch $count Min. aktiv';
  }

  @override
  String get homeTransitTimingEnded => 'Gerade beendet';

  @override
  String get astrologyPlanetSun => 'Sonne';

  @override
  String get astrologyPlanetMoon => 'Mond';

  @override
  String get astrologyPlanetMercury => 'Merkur';

  @override
  String get astrologyPlanetVenus => 'Venus';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jupiter';

  @override
  String get astrologyPlanetSaturn => 'Saturn';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uranus';

  @override
  String get astrologyPlanetNeptune => 'Neptun';

  @override
  String get astrologyPlanetPluto => 'Pluto';

  @override
  String get astrologyPlanetUnknown => 'Ein Himmelskörper';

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
  String get vedicZodiacSignUnknown => 'dem zugehörigen Rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensität & Wandlung)';

  @override
  String get zodiacSignAries => 'Widder';

  @override
  String get zodiacSignTaurus => 'Stier';

  @override
  String get zodiacSignGemini => 'Zwillinge';

  @override
  String get zodiacSignCancer => 'Krebs';

  @override
  String get zodiacSignLeo => 'Löwe';

  @override
  String get zodiacSignVirgo => 'Jungfrau';

  @override
  String get zodiacSignLibra => 'Waage';

  @override
  String get zodiacSignScorpio => 'Skorpion';

  @override
  String get zodiacSignSagittarius => 'Schütze';

  @override
  String get zodiacSignCapricorn => 'Steinbock';

  @override
  String get zodiacSignAquarius => 'Wassermann';

  @override
  String get zodiacSignPisces => 'Fische';

  @override
  String get zodiacSignUnknown => 'dem zugehörigen Zeichen';

  @override
  String get homeRectificationCtaTitle => 'Geburtszeitkorrektur';

  @override
  String get homeRectificationCtaSubtitle => 'Präzisiere deine Geburtszeit';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Diesen Monat keine Geburtszeitkorrektur mehr verfügbar';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Du hast deine Geburtszeitkorrektur für diesen Monat genutzt. Ab dem $date um $time kannst du deine Geburtszeit erneut präzisieren.';
  }

  @override
  String get notificationScreenTitle => 'Versiegelte Antwort';

  @override
  String get notificationScreenEmpty => 'Noch keine versiegelten Antworten';

  @override
  String get notificationNew => 'Neu';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count Min.';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count Std.';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count T.';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count Wo.';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count Mon.';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count J.';
  }

  @override
  String get notificationDetailBannerLabel => 'Mitteilungsdetails';

  @override
  String get notificationDetailClose => 'Schließen';

  @override
  String routeNotFound(String route) {
    return 'Nicht gefunden: $route';
  }

  @override
  String get lifeMap => 'Lebenskarte';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Haus $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Lebenszyklen';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Unterperiode',
      'other': 'Kleinperiode',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'Noch keine Daten zu Lebenszyklen verfügbar.';

  @override
  String get chartCycleLevelUnavailable =>
      'Für diese Zyklusebene sind keine Daten verfügbar.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Noch $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Beginnt in $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'The Priest fragen';

  @override
  String get chartCycleAskPriestDescription =>
      'Frage zu diesem Lebenszyklus und erhalte Orientierung von The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Unterperiode',
      'other': 'Kleinperiode',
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
    return 'Wie wirkt sich $period im Zeitraum $dateRange auf mich aus?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Wie wirkt sich $period im Zeitraum $dateRange innerhalb von $majorPeriod auf mich aus?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Wie wirkt sich $period im Zeitraum $dateRange innerhalb von $subPeriod und $majorPeriod auf mich aus?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Beginnt in $count Tagen',
      one: 'Beginnt in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Beendet';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent% vergangen';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent% verbleibend';
  }

  @override
  String get chartLifeMapHousesTab => '12 Häuser';

  @override
  String get chartLifeMapPlanetsTab => '9 Planeten';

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
    return 'Mondhaus: $name (Viertel $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Noch keine Planetenpositionen verfügbar.';

  @override
  String get lifeMapChartEmpty => 'Noch keine Horoskopdetails verfügbar.';

  @override
  String get lifeMapChartFailure =>
      'Deine Horoskopdetails konnten nicht geladen werden.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Diese Erklärung konnte nicht geladen werden. Bitte versuche es erneut.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'DEIN ERSTES HAUS',
      '2': 'DEIN ZWEITES HAUS',
      '3': 'DEIN DRITTES HAUS',
      '4': 'DEIN VIERTES HAUS',
      '5': 'DEIN FÜNFTES HAUS',
      '6': 'DEIN SECHSTES HAUS',
      '7': 'DEIN SIEBTES HAUS',
      '8': 'DEIN ACHTES HAUS',
      '9': 'DEIN NEUNTES HAUS',
      '10': 'DEIN ZEHNTES HAUS',
      '11': 'DEIN ELFTES HAUS',
      '12': 'DEIN ZWÖLFTES HAUS',
      'other': 'DEIN HAUS',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Tierkreiszeichen';

  @override
  String get houseDetailPlanets => 'Planeten in diesem Haus';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Frage zu $house in deinem Horoskop und erhalte Orientierung von The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identität · Erscheinungsbild · Lebensweg',
      '2': 'Werte · Ressourcen · Sicherheit',
      '3': 'Kommunikation · Lernen · Kontakte',
      '4': 'Wurzeln · Zuhause · Zugehörigkeit',
      '5': 'Kreativität · Romantik · Freude',
      '6': 'Routinen · Arbeit · Wohlbefinden',
      '7': 'Partnerschaften · Zusammenarbeit · Verbindlichkeit',
      '8': 'Wandlung · Intimität · Gemeinsame Ressourcen',
      '9': 'Überzeugungen · Entdeckungen · Höhere Bildung',
      '10': 'Ausrichtung · Beruf · Verantwortung',
      '11': 'Freundschaften · Gemeinschaft · Wünsche',
      '12': 'Innenleben · Rückzug · Loslassen',
      'other': 'Dein persönliches Geburtshoroskop',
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
      'populated': 'mit den Planeten $planets',
      'empty': 'ohne Planeten darin',
      'other': 'bei nicht verfügbaren Planetendaten',
    });
    return 'Was hebt $house in $sign, $_temp0, in meinem Geburtshoroskop hervor?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'In diesem Haus stehen keine Planeten.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Für dieses Haus sind noch keine Planetendaten verfügbar.';

  @override
  String get houseDetailUnknownHouse => 'Hausdetails';

  @override
  String get houseDetailDirect => 'Direktläufig';

  @override
  String get houseDetailRetrograde => 'Rückläufig';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identität und wie du\\nder Welt begegnest',
      '2': 'Werte und die Ressourcen, die du aufbaust',
      '3': 'Kommunikation und alltägliche Kontakte',
      '4': 'Wurzeln und dein inneres Zuhause',
      '5': 'Kreativität und das, was dir Freude bringt',
      '6': 'Alltagsrhythmen und Selbstfürsorge',
      '7': 'Partnerschaften und tiefe Verbundenheit',
      '8': 'Wandlung und das, was darunter liegt',
      '9': 'Überzeugungen und neue Horizonte',
      '10': 'Ausrichtung und dein Platz in der Welt',
      '11': 'Gemeinschaft und Zukunftshoffnungen',
      '12': 'Innenleben und Loslassen',
      'other': 'Dein Geburtshoroskop näher betrachtet',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Das erste Haus beleuchtet Identität, Präsenz und die Art, wie du Neues beginnst. Es lädt dich ein, deinen Selbstausdruck und deinen Umgang mit neuen Erfahrungen wahrzunehmen.',
      '2':
          'Das zweite Haus betrifft persönliche Ressourcen, Werte und Sicherheit. Es hilft dir, darüber nachzudenken, was du aufbaust, bewahrst und als wertvoll empfindest.',
      '3':
          'Das dritte Haus steht für Lernen, Kommunikation und Kontakte im nahen Umfeld. Es lenkt den Blick darauf, wie du Ideen austauschst und im Alltag deine Stimme findest.',
      '4':
          'Das vierte Haus betrifft Zuhause, Wurzeln und emotionale Grundlagen. Es lädt dazu ein, über Zugehörigkeit und den privaten Raum nachzudenken, der dir Halt gibt.',
      '5':
          'Das fünfte Haus beleuchtet Kreativität, Zuneigung und Freude. Es zeigt, wie du dich ausdrückst, spielerisch bist und mit dem in Verbindung kommst, was dir etwas bedeutet.',
      '6':
          'Das sechste Haus betrifft Alltagsroutinen, Arbeit und Fürsorge. Es lädt dich ein, wahrzunehmen, wie kleine Gewohnheiten dein Wohlbefinden und deine Aufgaben unterstützen.',
      '7':
          'Das siebte Haus beleuchtet enge Partnerschaften und Zusammenarbeit. Es lenkt den Blick darauf, wie du anderen begegnest, Vereinbarungen triffst und unterschiedliche Bedürfnisse ausgleichst.',
      '8':
          'Das achte Haus betrifft tiefgreifende Veränderung, gemeinsame Ressourcen und Verborgenes. Es bietet Raum, über Vertrauen, Intimität und dein Wachstum in Übergangszeiten nachzudenken.',
      '9':
          'Das neunte Haus beleuchtet Überzeugungen, höhere Bildung und weitere Horizonte. Es lädt dich ein, zu betrachten, wie Erfahrungen deine Sicht und dein Sinnempfinden prägen.',
      '10':
          'Das zehnte Haus betrifft Ausrichtung, Verantwortung und öffentliches Leben. Es beleuchtet deinen Beitrag und den Weg, den du im Laufe der Zeit entwickelst.',
      '11':
          'Das elfte Haus beleuchtet Freundschaften, Gemeinschaft und gemeinsame Wünsche. Es lädt dazu ein, über die Menschen und Hoffnungen nachzudenken, die dich mit einem größeren Ganzen verbinden.',
      '12':
          'Das zwölfte Haus betrifft Rückzug, Innenleben und Loslassen. Es bietet einen ruhigen Raum, um über Erholung, ungeklärte Gefühle und unbewusste Muster nachzudenken.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Dieses Zeichen steht für Initiative, Mut und direkten Ausdruck. In diesem Haus lädt es dazu ein, darüber nachzudenken, wie du Neues beginnst und für Wichtiges handelst.',
      'taurus':
          'Dieses Zeichen steht für Beständigkeit, Geduld und greifbare Werte. In diesem Haus lädt es dazu ein, darüber nachzudenken, was dir Halt gibt.',
      'gemini':
          'Dieses Zeichen steht für Neugier, Austausch und Anpassungsfähigkeit. In diesem Haus lädt es dazu ein, deine Ideen und Gespräche zu betrachten.',
      'cancer':
          'Dieses Zeichen steht für Fürsorge, Zugehörigkeit und emotionale Erinnerungen. In diesem Haus lädt es dazu ein, darüber nachzudenken, wie du Sicherheit und Nähe schaffst.',
      'leo':
          'Dieses Zeichen steht für Kreativität, Wärme und Selbstausdruck. In diesem Haus lädt es dazu ein, zu betrachten, was du mit Selbstvertrauen und Herz teilst.',
      'virgo':
          'Dieses Zeichen steht für Unterscheidungsvermögen, praktische Fürsorge und Verbesserung. In diesem Haus lädt es dazu ein, die Details und Gewohnheiten zu betrachten, die dich unterstützen.',
      'libra':
          'Dieses Zeichen steht für Ausgleich, Zusammenarbeit und Fairness. In diesem Haus lädt es dazu ein, darüber nachzudenken, wie du verschiedenen Sichtweisen Raum gibst.',
      'scorpio':
          'Dieses Zeichen steht für Tiefe, Vertrauen und Wandlung. In diesem Haus lädt es dazu ein, zu betrachten, was du ehrlicher verstehen möchtest.',
      'sagittarius':
          'Dieses Zeichen steht für Entdeckungen, Überzeugungen und einen weiten Blick. In diesem Haus lädt es dazu ein, darüber nachzudenken, was dich über vertraute Grenzen hinauswachsen lässt.',
      'capricorn':
          'Dieses Zeichen steht für Verantwortung, Struktur und geduldiges Wachstum. In diesem Haus lädt es dazu ein, darüber nachzudenken, wie du beständige Grundlagen schaffst, ohne deine Bedürfnisse aus dem Blick zu verlieren.',
      'aquarius':
          'Dieses Zeichen steht für Unabhängigkeit, Gemeinschaft und neue Perspektiven. In diesem Haus lädt es dazu ein, zu betrachten, wie deine Individualität mit einem größeren Ganzen verbunden ist.',
      'pisces':
          'Dieses Zeichen steht für Fantasie, Sensibilität und Mitgefühl. In diesem Haus lädt es dazu ein, feinen Gefühlen zuzuhören und zugleich gesunde Grenzen zu wahren.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalität • Identität • Lebenssinn',
      'moon': 'Gefühle • Instinkt • Fürsorge',
      'mercury': 'Denken • Kommunikation • Lernen',
      'venus': 'Harmonie • Liebe • Werte',
      'mars': 'Antrieb • Mut • Handeln',
      'jupiter': 'Wachstum • Weisheit • Fülle',
      'saturn': 'Disziplin • Struktur • Verantwortung',
      'rahu': 'Verlangen • Ehrgeiz • Neue Wege',
      'ketu': 'Loslassen • Einsicht • Frühere Lektionen',
      'uranus': 'Veränderung • Originalität • Erwachen',
      'neptune': 'Fantasie • Intuition • Träume',
      'pluto': 'Wandlung • Macht • Wiedergeburt',
      'other': 'Dein persönliches Geburtshoroskop',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Über $planet';
  }

  @override
  String get planetDetailPlacements => 'Deine Position';

  @override
  String get planetDetailSign => 'Tierkreiszeichen';

  @override
  String get planetDetailDegree => 'Grad';

  @override
  String get planetDetailHouse => 'Haus';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Mondhaus';

  @override
  String get planetDetailQuarter => 'Viertel';

  @override
  String get planetDetailStatus => 'Status';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return 'Wie beeinflusst $planet in $sign in $house, bei $mansion, $quarter, mein Geburtshoroskop?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Erkunde den Einfluss der Position von $planet auf dein Horoskop und erhalte Orientierung von The Priest';
  }

  @override
  String get overview => 'Übersicht';

  @override
  String get bottomNavHome => 'Start';

  @override
  String get bottomNavAsk => 'Fragen';

  @override
  String get bottomNavCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarSubtitle => 'Postfach für vedische Beratung';

  @override
  String get calendarTabPersonalized => 'Persönlicher Kalender';

  @override
  String get calendarTabJournal => 'Tagebuch';

  @override
  String get calendarWindowVeryLucky => 'Sehr glückverheißende Stunde';

  @override
  String get calendarWindowLucky => 'Glückverheißende Stunde';

  @override
  String get calendarWindowNeutral => 'Neutrale Stunde';

  @override
  String get calendarWindowCaution => 'Stunde mit Vorsicht';

  @override
  String get calendarWindowBadLuck => 'Weniger geeignete Stunde';

  @override
  String get calendarAskPriest => 'The Priest fragen';

  @override
  String get calendarAskPriestCaption =>
      'Frage zu deinem persönlichen Kalender und erhalte Orientierung von The Priest';

  @override
  String get calendarStatusSupportive => 'Unterstützend';

  @override
  String get calendarStatusNeutral => 'Neutral';

  @override
  String get calendarStatusCaution => 'Vorsicht';

  @override
  String get calendarMonthLoadFailed =>
      'Die Tageshinweise für diesen Monat konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get calendarPurposeContract => 'Vertrag';

  @override
  String get calendarPurposeConstruction => 'Bauvorhaben';

  @override
  String get calendarPurposeBusiness => 'Geschäftliches';

  @override
  String get calendarPurposeProperty => 'Immobilien';

  @override
  String get calendarPurposeWeddings => 'Hochzeiten';

  @override
  String get calendarPurposeGrandOpening => 'Geschäftseröffnung';

  @override
  String get calendarPurposeLongTravel => 'Fernreisen';

  @override
  String get calendarPurposeLitigation => 'Rechtsstreit';

  @override
  String get calendarPurposeMedicalTreatment => 'Medizinische Behandlung';

  @override
  String get calendarPurposeStudy => 'Lernen';

  @override
  String get calendarPurposeFinance => 'Finanzen';

  @override
  String get calendarPurposeOther => 'Sonstiges';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Deine Stunden für diesen Tag konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Aktiviere den Standortzugriff, damit wir die Stunden für deinen Aufenthaltsort berechnen können.';

  @override
  String get calendarMuhurtaEmpty =>
      'Für diesen Tag sind keine Stunden verfügbar.';

  @override
  String get journalWriteCta => 'Tagebuch schreiben';

  @override
  String get bottomNavChart => 'Zyklen';

  @override
  String get chartTitle => 'Lebenszyklen';

  @override
  String get chartSubtitle => 'Erkunde dein Lebenshoroskop';

  @override
  String get chartRectificationHint =>
      'Präzisiere deine Geburtszeit für genauere Einblicke!';

  @override
  String get chartRectificationRequiredHint =>
      'Präzisiere deine Geburtszeit, um Lebenskarte und Lebensbereiche zu sehen';

  @override
  String get chartSynastryTitle => 'Synastrie';

  @override
  String get chartSynastrySubtitle => 'Partnerhoroskop';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health':
          'Themen rund um Energie und Wohlbefinden in deinem Horoskop werden erkundet',
      'career': 'Deine Stärken und berufliche Ausrichtung werden erkundet',
      'finance': 'Dein Umgang mit Geld und Ressourcen wird erkundet',
      'love':
          'Emotionale Themen und Beziehungen in deinem Horoskop werden erkundet',
      'spiritual': 'Themen rund um Sinn und inneres Wachstum werden erkundet',
      'other': 'Das Gesamtbild deines Geburtshoroskops wird erkundet',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health':
          'Horoskopmuster werden mit deinem Gleichgewicht im Alltag verbunden',
      'career':
          'Horoskopmuster werden mit beruflichen Entwicklungsmöglichkeiten verbunden',
      'finance':
          'Horoskopmuster werden mit deinen finanziellen Prioritäten verbunden',
      'love': 'Horoskopmuster werden mit deiner Beziehungsgestaltung verbunden',
      'spiritual':
          'Horoskopmuster werden mit deinem Weg der Selbsterkenntnis verbunden',
      'other': 'Die wichtigsten Themen deines Horoskops werden zusammengeführt',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Perspektiven für dein Wohlbefinden werden gesammelt',
      'career': 'Perspektiven für deinen beruflichen Weg werden gesammelt',
      'finance':
          'Perspektiven zum Umgang mit deinen Ressourcen werden gesammelt',
      'love': 'Perspektiven für Nähe und Verständnis werden gesammelt',
      'spiritual': 'Perspektiven für deinen inneren Weg werden gesammelt',
      'other': 'Perspektiven für deine persönliche Deutung werden gesammelt',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Lebensbereiche';

  @override
  String get bottomNavProfile => 'Profil';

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
      'Der astrologische Film konnte nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get filmChartUnavailable =>
      'Dein Horoskop ist für Film noch nicht verfügbar.';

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
  String get askPriestTitle => 'The Priest fragen';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Heute noch $remaining von $limit übrig';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max Zeichen';
  }

  @override
  String get loadingHide => 'Ladeanzeige ausblenden';

  @override
  String get paywallStartWithPro => 'Mit Pro starten';

  @override
  String get paywallPlanWeekly => 'Wöchentlich';

  @override
  String get paywallPlanMonthly => 'Monatlich';

  @override
  String get paywallPlanAnnual => 'Jährlich';

  @override
  String get paywallAnnualTrial => '3 Tage kostenlos testen';

  @override
  String get welcomeTitle => 'Willkommen';

  @override
  String get welcomeSubtitle =>
      'Alles, was du brauchst, in einer einfachen App.';

  @override
  String get welcomeGetStarted => 'Loslegen';

  @override
  String get welcomeAlreadyHaveAccount => 'Du hast schon ein Konto?';

  @override
  String get welcomeLogIn => 'Anmelden';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingGetStarted => 'Loslegen';

  @override
  String get onboardingSlide1Title => 'Lerne The Priest kennen';

  @override
  String get onboardingSlide1Description =>
      'The Priest vermittelt altes Wissen auf verständliche Weise. Du brauchst keine Kenntnisse der Astrologie oder der vedischen Tradition, um die Botschaften zu verstehen.';

  @override
  String get onboardingSlide2Title => 'Entdecke dein Schicksal';

  @override
  String get onboardingSlide2Description =>
      'Verfolge die kosmischen Bewegungen und plane dein Leben, deinen Beruf und deine Liebe bewusst.';

  @override
  String get onboardingSlide3Title => 'Heilige Briefe';

  @override
  String get onboardingSlide3Description =>
      'Antworten, die auf deine Fragen und deinen bevorzugten Ton abgestimmt sind.';

  @override
  String get onboardingSlide4Title => 'Finde deine wahre Geburtszeit';

  @override
  String get onboardingSlide4Description =>
      '„Warum scheint die Astrologie bei mir nicht zu stimmen?“\\nVielleicht ist deine Geburtszeit ungenau. Finde es heraus!';

  @override
  String get onboardingSlide5Title => 'Entdecke eure Verbindung';

  @override
  String get onboardingSlide5Description =>
      'Erkunde eure kosmische Chemie, emotionalen Muster und langfristigen Möglichkeiten mit einem besonderen Menschen.';

  @override
  String get onboardingSlide6Title => 'Im Einklang mit den Sternen';

  @override
  String get onboardingSlide6Description =>
      'Handle zuversichtlich im richtigen Moment und nutze mit vedischer Orientierung die besten Gelegenheiten.';

  @override
  String get onboardingAstrologyAlignment => 'Astrologische Ausrichtung';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get onboardingProfileTitle => 'Erzähle uns von dir';

  @override
  String get onboardingYourName => 'Dein Name *';

  @override
  String get onboardingNamePlaceholder => 'Gib deinen Namen ein';

  @override
  String get onboardingGender => 'Geschlecht *';

  @override
  String get onboardingGenderFemale => 'Weiblich';

  @override
  String get onboardingGenderMale => 'Männlich';

  @override
  String get onboardingGenderOther => 'Divers';

  @override
  String get onboardingGenderPreferNotToSay => 'Keine Angabe';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingCreateBirthChart => 'Dein Geburtshoroskop erstellen';

  @override
  String get onboardingCompleteFailed =>
      'Dein Profil konnte nicht fertiggestellt werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get onboardingConsentTitle => 'Bevor wir beginnen';

  @override
  String get onboardingConsentCardTitle => 'Vedisches Wissen und Orientierung';

  @override
  String get onboardingConsentDescription =>
      'Astara bietet astrologische Berechnungen und Deutungen auf Grundlage der siderischen Astrologie.\\n\\nDiese Inhalte dienen ausschließlich der Selbstreflexion und persönlichen Erkundung. Astrologie ersetzt keine medizinische, rechtliche oder finanzielle Beratung.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Ich verstehe, wie diese Berechnungen verwendet werden, und stimme den Bedingungen für persönliche spirituelle Orientierung zu.';

  @override
  String get onboardingConsentReadOur => 'Lies unsere';

  @override
  String get onboardingTermsOfService => 'Nutzungsbedingungen';

  @override
  String get onboardingConsentAnd => ' und';

  @override
  String get onboardingPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get ahaMomentEyebrow => 'Deine kostenlose astrologische Deutung';

  @override
  String get ahaMomentTitle => 'Dein erster Einblick';

  @override
  String get ahaMomentQuestionPrefix => 'F:';

  @override
  String get ahaMomentEmpty =>
      'Deine ersten Einblicke sind noch nicht verfügbar. Du kannst fortfahren und Astara erkunden.';

  @override
  String get ahaMomentCardTitle => 'Astrologische Deutung';

  @override
  String get ahaMomentContent =>
      'Im genauen Moment deiner Geburt eröffnete die kosmische Konstellation einen kraftvollen spirituellen Weg im Haus der Beziehungen und Hingabe.\\n\\nDie Weisheit The Priest besagt: „Was du suchst, sucht auch dich mit Lichtgeschwindigkeit.“';

  @override
  String get onboardingBirthDateTitle => 'Wann wurdest du geboren?';

  @override
  String get onboardingBirthDateCardTitle => 'Das Buch der Geburtstage';

  @override
  String get onboardingAddressTitle => 'Wo wurdest du geboren?';

  @override
  String get onboardingAddressCityLabel => 'Geburtsstadt';

  @override
  String get onboardingAddressSearchHint => 'Stadt suchen';

  @override
  String get onboardingAddressSelect => 'Auswählen';

  @override
  String get onboardingAddressSearchLoading => 'Suche läuft …';

  @override
  String get onboardingAddressSearchEmpty => 'Keine Städte gefunden';

  @override
  String get onboardingAddressSearchError =>
      'Städte konnten nicht geladen werden';

  @override
  String get onboardingBirthTimeTitle => 'Kennst du deine genaue Geburtszeit?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Ja, ich kenne meine Geburtszeit';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Eine genaue Geburtszeit hilft bei der Berechnung deines Aszendenten und deiner Nakshatras und schaltet die vollständige interaktive Lebenskarte frei.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Nein, ich kenne meine Geburtszeit nicht';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Du kannst jetzt fortfahren. Ermittle und bestätige später unter Zyklen deine Geburtszeit, um deine Lebenskarte freizuschalten.';

  @override
  String get onboardingBirthTimePickerTitle =>
      'Um wie viel Uhr wurdest du geboren?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'SCHRITT 1/2: VORABFRAGEN';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Deine Geburtszeit beeinflusst deinen Aszendenten (Lagna) und weitere Horoskopberechnungen. Genauere Daten ermöglichen präzisere Deutungen.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Ich kenne meine Geburtszeit nicht';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Du kannst jetzt fortfahren und deine Geburtszeit später durch eine Geburtszeitkorrektur präzisieren.';

  @override
  String get onboardingInterestsTitle => 'Was interessiert dich am meisten?';

  @override
  String get onboardingInterestsDescription =>
      'Wähle die Lebensbereiche, auf die du dich konzentrieren möchtest. Deine Auswahl prägt deine erste kostenlose Deutung.';

  @override
  String get onboardingInterestsPrompt =>
      'Das wird dein Schwerpunkt auf der Startseite.';

  @override
  String get onboardingInterestHealth => 'Gesundheit';

  @override
  String get onboardingInterestCareer => 'Beruf';

  @override
  String get onboardingInterestFinance => 'Finanzen';

  @override
  String get onboardingInterestSpirituality => 'Spiritualität';

  @override
  String get onboardingInterestLovePartnership => 'Liebe/Partnerschaft';

  @override
  String get onboardingInterestFamily => 'Familie';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Lebensstil';

  @override
  String get onboardingReadingVoiceTitle => 'Wähle den Ton deiner Deutungen';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Digitale Seelenverwandtschaft';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitiv, warm und einfühlsam';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Herzliche Freundschaft';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Persönlich und unterstützend';

  @override
  String get onboardingReadingVoicePracticalCoachTitle =>
      'Praktisches Coaching';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Handlungsorientiert und direkt';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Klassischer Jyotishi';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Verwurzelt in der traditionellen vedischen Deutung';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Poetisches Erzählen';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Erzählerisch, bildreich und symbolisch';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Für Einsteiger';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Klare, einfache Erklärungen';

  @override
  String get onboardingReadingLengthTitle =>
      'Wie ausführlich sollen die Deutungen sein?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Kurz';

  @override
  String get onboardingReadingLengthBriefDescription => 'Schneller Überblick';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Ausgewogen';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Mehr Hintergrund';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Praktisches Coaching';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Handlungsorientiert und direkt';

  @override
  String get onboardingTimePickerHour => 'Stunde';

  @override
  String get onboardingTimePickerMinute => 'Minute';

  @override
  String get onboardingTimePickerPeriod => 'Tageshälfte';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Januar';

  @override
  String get onboardingMonthFebruary => 'Februar';

  @override
  String get onboardingMonthMarch => 'März';

  @override
  String get onboardingMonthApril => 'April';

  @override
  String get onboardingMonthMay => 'Mai';

  @override
  String get onboardingMonthJune => 'Juni';

  @override
  String get onboardingMonthJuly => 'Juli';

  @override
  String get onboardingMonthAugust => 'August';

  @override
  String get onboardingMonthSeptember => 'September';

  @override
  String get onboardingMonthOctober => 'Oktober';

  @override
  String get onboardingMonthNovember => 'November';

  @override
  String get onboardingMonthDecember => 'Dezember';

  @override
  String get onboardingDatePickerDay => 'Tag';

  @override
  String get onboardingDatePickerMonth => 'Monat';

  @override
  String get onboardingDatePickerYear => 'Jahr';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get loginSubtitle => 'Wähle, wie du fortfahren möchtest.';

  @override
  String get loginWelcomeSubtitle => 'Verstehe dich selbst so gut';

  @override
  String get loginWelcomeSubtitleEmphasis => 'wie nie zuvor';

  @override
  String get loginSignUpWithApple => 'Mit Apple registrieren';

  @override
  String get loginSignUpWithGoogle => 'Mit Google registrieren';

  @override
  String get loginSignUpWithFacebook => 'Mit Facebook registrieren';

  @override
  String get loginContinueWithGoogle => 'Mit Google fortfahren';

  @override
  String get loginContinueWithFacebook => 'Mit Facebook fortfahren';

  @override
  String get loginContinueWithApple => 'Mit Apple fortfahren';

  @override
  String get loginTermsAgreement =>
      'Ich stimme den Nutzungsbedingungen und der Datenschutzerklärung zu';

  @override
  String get loginTermsRequired =>
      'Bitte akzeptiere die Bedingungen, um fortzufahren';

  @override
  String get loginFailedGeneric =>
      'Anmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Vertiefe deine kosmische Reise';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Schalte tiefgehende metaphysische Berechnungen und tägliche Horoskope frei.';

  @override
  String get proAskPriestDaily => 'Frage The Priest 8-mal täglich';

  @override
  String get proExplorePersonalProfiles =>
      'Insgesamt 4 Synastrie-Profile speichern (1 kostenlos + 3 weitere mit Pro)';

  @override
  String get proDiscoverSynastry =>
      'Entdecke Beziehungsdynamiken mit Synastrie';

  @override
  String get proFreeBirthChartRectification =>
      'Verfeinere dein Geburtshoroskop mit kostenloser Geburtszeitkorrektur';

  @override
  String get lifetimeAskPriestDaily => 'Frage The Priest 10-mal täglich';

  @override
  String get lifetimeExploreProfiles => 'Erkunde bis zu 8 Profile';

  @override
  String get lifetimePayOnceForever =>
      'Einmal zahlen. Für immer weiterentdecken.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Entdecke tiefere Verbindungen mit Synastrie';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Verfeinere dein Geburtshoroskop mit kostenloser Geburtszeitkorrektur';

  @override
  String get planTypeMonthly => 'Monatlich';

  @override
  String get planTypeAnnual => 'Jährlich';

  @override
  String get billedMonthly => 'Monatliche Abrechnung';

  @override
  String get billedAnnual => 'Jährliche Abrechnung';

  @override
  String get proAstrologer => 'Pro-Astrologe';

  @override
  String startWithProTrial(int days) {
    return 'Mit Pro starten ($days Tage testen)';
  }

  @override
  String get trialCancelAnytime =>
      'Ohne Bindung. Du kannst die Testphase jederzeit in den Einstellungen kündigen.';

  @override
  String get continueWithFree => 'Kostenlos fortfahren';

  @override
  String get paywallTitle => 'Vertiefe deine kosmische Reise';

  @override
  String get paywallBenefit1Title => 'Unbegrenzter Zugang';

  @override
  String get paywallBenefit1Description =>
      'Nutze alle Funktionen ohne Einschränkungen.';

  @override
  String get paywallBenefit2Title => 'Keine Werbung';

  @override
  String get paywallBenefit2Description => 'Genieße die App ohne Ablenkung.';

  @override
  String get paywallBenefit3Title => 'Bevorzugter Support';

  @override
  String get paywallBenefit3Description =>
      'Erhalte schneller Hilfe, wenn du sie brauchst.';

  @override
  String get paywallBenefit4Title => 'Früher Zugang';

  @override
  String get paywallBenefit4Description =>
      'Teste neue Funktionen vor allen anderen.';

  @override
  String get paywallCta => 'Abonnieren';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Spare $amount';
  }

  @override
  String get paywallRestore => 'Wiederherstellen';

  @override
  String get paywallPurchaseSuccess => 'Alles bereit!';

  @override
  String get paywallPurchaseFailed =>
      'Kauf fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get paywallNoPurchases =>
      'Keine Käufe zum Wiederherstellen vorhanden.';

  @override
  String get apiErrorNetwork => 'Keine Internetverbindung.';

  @override
  String get apiErrorTimeout =>
      'Die Anfrage hat zu lange gedauert. Bitte versuche es erneut.';

  @override
  String get apiErrorServer => 'Auf unserer Seite ist ein Fehler aufgetreten.';

  @override
  String get apiErrorUnauthorized => 'Bitte melde dich erneut an.';

  @override
  String get apiErrorForbidden => 'Du hast dafür keine Zugriffsberechtigung.';

  @override
  String get apiErrorNotFound => 'Der gesuchte Inhalt wurde nicht gefunden.';

  @override
  String get apiErrorValidation => 'Bitte prüfe die markierten Felder.';

  @override
  String get apiErrorRateLimited =>
      'Zu viele Anfragen. Bitte versuche es in Kürze erneut.';

  @override
  String get apiErrorGeneric => 'Etwas ist schiefgelaufen.';

  @override
  String get welcomeGivingJourneyTitle => 'Beginne deine Reise des Gebens';

  @override
  String get apiErrorConflict =>
      'Diese Aktion passt nicht zum aktuellen Zustand. Bitte aktualisiere die Ansicht und versuche es erneut.';

  @override
  String get apiErrorLocked =>
      'Diese Aktion ist vorübergehend gesperrt. Bitte versuche es später erneut.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Deine Sitzung wurde beendet. Bitte melde dich erneut an.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Dieses Konto wird gerade gelöscht. Bitte versuche es später erneut.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Diese Anmeldemethode ist bereits mit einem anderen Konto verknüpft.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Diese Sitzung ist nicht mehr gültig. Bitte versuche es erneut.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Diese Anmeldemethode ist bereits einem anderen Konto zugeordnet.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Dein Konto hat derzeit keinen Zugriff auf diese Funktion.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Dein Tagebuch wurde nach zu vielen falschen Eingaben vorübergehend gesperrt. Bitte versuche es später erneut.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Deine Anmeldung über das soziale Netzwerk konnte nicht bestätigt werden. Bitte melde dich erneut an.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Deine Sitzung ist nicht mehr verfügbar. Bitte melde dich erneut an.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Dieses Social-Media-Konto ist bereits mit einem anderen Konto verknüpft.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Du kannst deine einzige Anmeldemethode nicht entfernen. Füge zuerst eine weitere hinzu.';

  @override
  String get apiErrorNoPurchases => 'Du hast keine Käufe zum Wiederherstellen.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Diese Zahlungsmethode wird nicht unterstützt.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Dieser Kauf konnte nicht bestätigt werden. Bitte versuche es erneut.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Dieser Kauf ist nicht mehr aktiv.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Das gekaufte Produkt stimmt nicht mit dem ausgewählten Abo überein.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Das Abo für diesen Kauf wurde nicht gefunden.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Zu viele Versuche, den Kauf zu bestätigen. Bitte versuche es später erneut.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Der Zahlungsdienst ist vorübergehend nicht verfügbar. Bitte versuche es später erneut.';

  @override
  String get apiErrorPaymentInvalid =>
      'Die Zahlungsinformationen konnten nicht bestätigt werden.';

  @override
  String get apiErrorPaymentPending =>
      'Dein Kauf wird noch bearbeitet. Bitte versuche es in Kürze erneut.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Dein Kauf konnte nicht aktiviert werden. Bitte versuche es erneut.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Dieses Abo ist bereits mit einem anderen Konto verknüpft.';

  @override
  String get apiErrorAffirmationLimit =>
      'Du hast das heutige Limit für neue Affirmationen erreicht.';

  @override
  String get apiErrorPremiumRequired =>
      'Für diese Funktion ist ein Premium-Abo erforderlich.';

  @override
  String get apiErrorQuotaExceeded =>
      'Du hast das aktuelle Nutzungslimit erreicht. Bitte versuche es später erneut.';

  @override
  String get apiErrorStoryQuotaExceeded =>
      'Du hast dein Limit für Geschichten erreicht.';

  @override
  String get apiErrorResourceNotFound =>
      'Dieser Inhalt wurde nicht gefunden oder ist nicht mehr verfügbar.';

  @override
  String get apiErrorInvalidResourceState =>
      'Diese Aktion ist im aktuellen Zustand des Inhalts nicht verfügbar.';

  @override
  String get apiErrorTooManyGoals => 'Du kannst bis zu 3 Ziele auswählen.';

  @override
  String get apiErrorGoalTooLong => 'Dieses Ziel ist zu lang. Bitte kürze es.';

  @override
  String get apiErrorContentTooShort => 'Bitte gib mindestens 50 Zeichen ein.';

  @override
  String get apiErrorStorage =>
      'Diese Datei konnte nicht hochgeladen oder geöffnet werden. Bitte versuche es erneut.';

  @override
  String get apiErrorAiUnavailable =>
      'Der Deutungsdienst ist vorübergehend nicht verfügbar. Bitte versuche es später erneut.';

  @override
  String get apiErrorJobDispatch =>
      'Diese Anfrage konnte nicht gestartet werden. Bitte versuche es erneut.';

  @override
  String get journalPinSetupTitle => 'Neue PIN erstellen';

  @override
  String get journalPinSetupDescription =>
      'Wähle eine 6-stellige PIN, um dein Tagebuch zu schützen.';

  @override
  String get journalPinConfirmTitle => 'PIN bestätigen';

  @override
  String get journalPinConfirmDescription =>
      'Gib deine PIN erneut ein, um sie zu bestätigen.';

  @override
  String get journalPinRequiredHint =>
      'Deine PIN wird bei jedem Öffnen des Tagebuchs benötigt.';

  @override
  String get journalPinMismatchError =>
      'Die PINs stimmen nicht überein. Bitte versuche es erneut.';

  @override
  String get journalPinSetupFailedError =>
      'Deine PIN konnte nicht eingerichtet werden. Bitte versuche es erneut.';

  @override
  String get journalPinDeleteSemantics => 'Ziffer löschen';

  @override
  String get journalEnterPinTitle => 'Gib deine PIN ein';

  @override
  String get journalEnterPinDescription =>
      'Gib deine PIN ein, um dein Tagebuch zu entsperren';

  @override
  String get journalSecureLedgerTitle => 'Tagebuchsicherheit';

  @override
  String get journalProtectedTitle => 'Dein Tagebuch ist geschützt';

  @override
  String get journalProtectedDescription =>
      'Deine PIN wurde erstellt. Deine persönlichen Gedanken sind jetzt geschützt.';

  @override
  String get journalProtectedCta => 'Tagebuch öffnen';

  @override
  String get journalLockedAppBarTitle => 'Zugriff gesperrt';

  @override
  String get journalLockedTitle => 'Tagebuch gesperrt';

  @override
  String get journalLockedCountdownLabel =>
      'Zu viele falsche Eingaben. Bitte warte:';

  @override
  String get journalLockedDescription =>
      'Aus Sicherheitsgründen ist der Zugriff auf dein Tagebuch vorübergehend gesperrt.';

  @override
  String get journalLockedBackHome => 'Zur Startseite';

  @override
  String get journalForgotPin => 'PIN vergessen?';

  @override
  String get journalResetPinAppBarTitle => 'Tagebuch-PIN zurücksetzen';

  @override
  String get journalResetPinTitle => 'Setze deine PIN zurück';

  @override
  String get journalResetPinDescription =>
      'Melde dich erneut an, um eine neue PIN zu erstellen. Deine aktuelle PIN wird ersetzt.';

  @override
  String get journalResetPinWarning =>
      'Zum Schutz deiner Privatsphäre kann deine alte PIN nach dem Ersetzen nicht wiederhergestellt werden.';

  @override
  String get journalPinWrongError => 'Falsche PIN. Bitte versuche es erneut.';

  @override
  String get journalReauthAccountMismatchError =>
      'Diese Anmeldung gehört zu einem anderen Konto. Melde dich mit dem Konto an, dessen Tagebuch du entsperren möchtest.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $countString Versuche',
      one: 'Noch 1 Versuch',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Lass The Priest dein Tagebuch lesen';

  @override
  String get journalAiOptinSubtitle =>
      'Deine Einträge machen die Deutungen persönlicher.';

  @override
  String get journalAiOptinConsentTitle =>
      'Darf The Priest dein Tagebuch lesen?';

  @override
  String get journalAiOptinConsentDescription =>
      'Darf The Priest dein Tagebuch lesen, um deine Deutungen persönlicher zu gestalten? Du kannst dies jederzeit deaktivieren.';

  @override
  String get journalAiOptinConsentAccept => 'Erlauben';

  @override
  String get journalAiOptinConsentDecline => 'Nicht jetzt';

  @override
  String get journalChangePinTitle => 'Tagebuch-PIN ändern';

  @override
  String get journalChangePinCurrentStep => 'Gib deine aktuelle PIN ein';

  @override
  String get journalChangePinCurrentDescription =>
      'Bestätige deine Identität, bevor du eine neue PIN wählst.';

  @override
  String get journalChangePinUpdatedTitle => 'Tagebuch-PIN aktualisiert';

  @override
  String get journalChangePinUpdatedDescription =>
      'Dein Tagebuch ist jetzt mit deiner neuen PIN geschützt.';

  @override
  String get journalChangePinUpdatedCta => 'Fertig';

  @override
  String get journalChangePinMismatchError =>
      'Diese PINs stimmen nicht überein. Gib die neue PIN erneut ein.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Deine aktuelle PIN ist falsch.';

  @override
  String get journalChangePinSuccess => 'Deine Tagebuch-PIN wurde geändert.';

  @override
  String get journalChangePinForgotCta => 'PIN vergessen?';

  @override
  String get journalReauthExpiredError =>
      'Die Bestätigung dieser Anmeldung hat zu lange gedauert. Melde dich erneut an, um deine PIN zurückzusetzen.';

  @override
  String get journalEmptyTitle => 'Dein Tagebuch wartet auf dich.';

  @override
  String get journalEmptyDescription =>
      'Halte deine Gedanken, Gefühle, Träume oder Überlegungen fest. Jeder Eintrag wird Teil deines persönlichen Weges.';

  @override
  String get journalEmptyCta => 'Schreibe deinen ersten Eintrag';

  @override
  String get journalCalendarDayEmpty => 'Keine Einträge an diesem Tag.';

  @override
  String get journalLockedPromptMessage =>
      'Bitte gib deine PIN ein, um diese Funktion zu nutzen.';

  @override
  String get journalLockedPromptCta => 'PIN eingeben';

  @override
  String get journalLoadFailedMessage =>
      'Dein Tagebuch konnte nicht geladen werden.';

  @override
  String get journalRetryCta => 'Erneut versuchen';

  @override
  String get journalCalendarWeekdaySu => 'So';

  @override
  String get journalCalendarWeekdayMo => 'Mo';

  @override
  String get journalCalendarWeekdayTu => 'Di';

  @override
  String get journalCalendarWeekdayWe => 'Mi';

  @override
  String get journalCalendarWeekdayTh => 'Do';

  @override
  String get journalCalendarWeekdayFr => 'Fr';

  @override
  String get journalCalendarWeekdaySa => 'Sa';

  @override
  String get journalCalendarDayEntriesEmpty => 'Keine Einträge für diesen Tag.';

  @override
  String get journalComposeWriteTitle => 'Tagebuch schreiben';

  @override
  String get journalComposeEditTitle => 'Eintrag bearbeiten';

  @override
  String get journalComposeSave => 'Speichern';

  @override
  String get journalComposeTitlePlaceholder => 'Titel';

  @override
  String get journalComposeBodyPlaceholder =>
      'Schreibe, was dich beschäftigt …';

  @override
  String get journalDetailTitle => 'Tagebuch ansehen';

  @override
  String get journalDetailEditCta => 'Eintrag bearbeiten';

  @override
  String get journalDeleteConfirmTitle => 'Eintrag löschen?';

  @override
  String get journalDeleteConfirmDescription =>
      'Dieser Eintrag wird dauerhaft aus deinem Tagebuch gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String get journalDeleteConfirmCancelCta => 'Abbrechen';

  @override
  String get journalDeleteConfirmCta => 'Löschen';

  @override
  String get journalSaveConfirmTitle => 'Tagebuch gespeichert';

  @override
  String get journalSaveConfirmDescription =>
      'Deine Gedanken sind bereit, wenn du sie wieder lesen möchtest.';

  @override
  String get journalSaveConfirmSaveCta => 'Tagebuch ansehen';

  @override
  String get journalSaveConfirmDiscardCta => 'Zurück zur Liste';

  @override
  String get journalCancelTitle => 'Diesen Tagebucheintrag verwerfen?';

  @override
  String get journalCancelDescription =>
      'Wenn du diesen Eintrag verwirfst, gehen deine ungespeicherten Änderungen verloren.';

  @override
  String get journalCancelKeepWritingCta => 'Weiterschreiben';

  @override
  String get journalCancelDiscardCta => 'Eintrag verwerfen';

  @override
  String get journalSaveSuccessMessage =>
      'Dein Tagebuch wurde erfolgreich gespeichert.';

  @override
  String get journalBodyCannotBeEmpty =>
      'Der Text des Tagebucheintrags darf nicht leer sein.';

  @override
  String get journalTitleCannotBeEmpty =>
      'Der Titel des Tagebucheintrags darf nicht leer sein.';

  @override
  String get deleteJournalLabel => 'Tagebuch löschen';

  @override
  String get conversationAskTitle => 'The Priest fragen';

  @override
  String get conversationAskDescription =>
      'Teile mit, was dich beschäftigt. The Priest nutzt dein Horoskop, um dir Einblicke und Orientierung zu geben.';

  @override
  String get conversationAskPlaceholder => 'Stelle deine Frage …';

  @override
  String get conversationAskQuotaExhausted =>
      'Du hast alle Fragen für heute aufgebraucht. Schau morgen wieder vorbei.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Du hast heute alle deine Fragen an The Priest aufgebraucht';

  @override
  String get conversationAskQuotaUpgrade =>
      'Wechsle zu Astara Pro, um mit The Priest zu sprechen und persönliche Orientierung zu erhalten.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Heute noch $remaining/$total Fragen übrig';
  }

  @override
  String get conversationAskSuggestions =>
      'Du weißt nicht, was du fragen sollst?';

  @override
  String get conversationAskSendSemantics => 'Frage senden';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Verlauf, ungelesene Antwort';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Soll ich heute schreiben oder mich persönlich treffen, um mein Ziel zu erreichen?';

  @override
  String get conversationGuideTravelOrSave =>
      'Soll ich in nächster Zeit verreisen oder Geld sparen?';

  @override
  String get conversationGuideExReturn =>
      'Könnte meine frühere Liebe zurückkommen?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Verlauf';

  @override
  String get conversationQuestionsTitle => 'Frage';

  @override
  String get askLetterListTitle => 'Deine Briefe';

  @override
  String get askLetterListSubtitle => 'Postfach für vedische Beratung';

  @override
  String get askLetterListToday => 'Heute';

  @override
  String get askLetterListYesterday => 'Gestern';

  @override
  String get askLetterListEmpty => 'Deine Briefe erscheinen hier.';

  @override
  String get askLetterListComposeSemantics => 'The Priest fragen';

  @override
  String get conversationListEmptyTitle => 'Dein Postfach ist noch still.';

  @override
  String get conversationListEmptyDescription =>
      'Stelle deine erste Frage, um eine Antwort von The Priest zu erhalten.';

  @override
  String get conversationListStartAsking => 'Erste Frage stellen';

  @override
  String get conversationSuggestionTopicGeneral => 'Allgemein';

  @override
  String get conversationSuggestionTopicSelf => 'Selbst';

  @override
  String get conversationSuggestionTopicLove => 'Liebe';

  @override
  String get conversationSuggestionTopicSocial => 'Soziales';

  @override
  String get conversationSuggestionTopicWork => 'Arbeit';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Welche unerwarteten Wendungen könnten diese Woche auf mich zukommen, und wie kann ich mich darauf vorbereiten?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Heute steht etwas Wichtiges an. Welche Energie unterstützt mich dabei?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Wie kann ich meine Woche planen, um meine besten Tage gut zu nutzen?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Worauf sollte ich mich konzentrieren, damit der morgige Tag gut läuft?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Welches Thema zieht sich durch meine Woche, und worauf sollte ich achten?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Wo liegen meine Wendepunkte im restlichen Jahr?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Ich stehe vor einer wichtigen Lebensentscheidung. Wann habe ich dafür den klarsten Kopf?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Ich sehne mich nach einer Auszeit. Welche Jahreszeit eignet sich am besten für eine Reise?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Ich denke über einen Neuanfang in einer anderen Stadt nach. Ist der Zeitpunkt passend?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Was sollte ich bedenken, bevor ich mir ein eigenes Zuhause schaffe?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Ich überlege schon länger, etwas Größeres zu kaufen. Soll ich es jetzt tun oder noch warten?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Ich möchte mein Aussehen verändern. Ist jetzt ein guter Zeitpunkt dafür?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Welcher Lebensabschnitt bietet mir das größte Wachstum und die größte Erfüllung?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Ich gerate immer wieder in dieselbe Situation. Welches Muster sollte ich durchbrechen?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Ich mache eine schwierige Zeit durch. Was hilft mir, wieder nach vorn zu schauen?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Gerade verändert sich so viel in meinem Leben. Was kann mir Halt geben?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Im Moment läuft es gut für mich. Wie kann ich diese gute Phase bewahren?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Ein Traum von letzter Nacht beschäftigt mich noch. Welche Botschaft könnte darin stecken?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Welche kleinen Rituale oder Glückssymbole könnten mir diese Woche Energie geben?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Was möchte mich dieses Jahr lehren?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Wer bin ich im Innersten, jenseits meiner alltäglichen Rollen?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Welche meiner natürlichen Begabungen nutze ich zu wenig, und welche Gewohnheiten bremsen mich?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Was hilft mir, mir selbst mehr zu vertrauen und zu mir zu stehen?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Manche Seiten an mir mag ich nicht. Wie kann ich Frieden mit ihnen schließen?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'In welchem Lebensbereich bin ich bereit für den nächsten Entwicklungsschritt?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Was macht mir wirklich Freude, und wie kann ich mehr Raum dafür schaffen?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Ich zerdenke meine Entscheidungen oft. Wie kann ich leichter entscheiden?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Wie unterscheide ich meine Intuition von meinen Ängsten?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Welche stille Übung könnte meinen Geist am besten beruhigen?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Zu welcher Tageszeit fühle ich mich von Natur aus am meisten bei mir?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Meine Stimmung schwankt stark. Was kann mir im Alltag Stabilität geben?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Mein Antrieb hat nachgelassen. Was kann meine Motivation neu entfachen?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'All meine Aufgaben belasten mich. Wie kann ich mich entlasten?';

  @override
  String get conversationSuggestionSelfDirection =>
      'In letzter Zeit fehlt mir die Richtung. Welcher kleine Schritt könnte mir helfen, sie wiederzufinden?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Wie kann ich nach einem angespannten Tag am besten gesund abschalten?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Welche tägliche Routine würde mir helfen, mich wohlzufühlen?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Worum geht es in meiner Beziehung zu Geld im Innersten?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Was sagt mein Geburtshoroskop über meine emotionalen Bedürfnisse?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Wie kann ich freundlicher mit mir umgehen, wenn ich Fehler mache?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Welche Formen der Selbstfürsorge passen am besten zu meinem Horoskop?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Welcher Lebensabschnitt ist besonders offen dafür, eine tiefe Liebe zu finden?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Kommt in den nächsten Monaten Liebe auf mich zu?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Was erwartet mein Herz in den nächsten zwölf Monaten?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Was könnte mich daran hindern, den richtigen Menschen zu finden?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Könnte jemand in meinem Umfeld Gefühle haben, die ich noch nicht bemerkt habe?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Ich habe gerade jemanden kennengelernt, der mich interessiert. Lohnt es sich, dem nachzugehen?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Könnte mein zukünftiger Partner schon zu meinem Umfeld gehören?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Ich halte meine Gefühle für jemanden zurück. Wie kann ich mich öffnen?';

  @override
  String get conversationSuggestionLoveDate =>
      'Welche Art von Date würde mir helfen, eine echte Verbindung aufzubauen?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Auf welche Eigenschaften sollte ich bei einem Lebenspartner achten?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Wo harmonieren wir als Paar von selbst, und wo geraten wir aneinander?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Wie können wir uns näherkommen und gemeinsam etwas Tieferes aufbauen?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Welche Gewohnheiten könnten meiner Beziehung unbemerkt schaden?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Wünschen wir uns als Paar dieselbe gemeinsame Zukunft?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'In letzter Zeit fühlt sich vieles zwischen uns anders an. Wie finden wir wieder zueinander?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Unsere Nähe kommt und geht. Was steckt hinter diesem Wechsel?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Sind wir bereit, zusammenzuziehen?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Wann könnte eine Ehe Teil meines Weges werden?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Was kann mich meine letzte Beziehung über meine Bedürfnisse in der Liebe lehren?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Eine Trennung tut mir noch immer weh. Was hilft mir zu heilen?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Welche Beziehungen stärken mich, und welche rauben mir Kraft?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Andere enttäuschen mich oft. Sind meine Erwartungen realistisch?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Wie wirke ich auf andere, wenn sie mich zum ersten Mal treffen?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Ich bin zu einem Treffen eingeladen. Lohnt es sich hinzugehen?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Wie kann ich Geldfragen mit Freunden klären, ohne die Freundschaft zu belasten?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Ich brauche Unterstützung, aber es fällt mir schwer, darum zu bitten. Wie gehe ich es an?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Meine Familie hat Pläne für mich, die nicht zu mir passen. Wie erkläre ich ihr meinen eigenen Weg?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Wie kann ich leichter neue Freundschaften schließen?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Welche Menschen passen als Freunde am besten zu mir?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Wie kann ich für die Menschen, die mir wichtig sind, ein besserer Freund sein?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Ich habe mich mit einem engen Freund zerstritten. Wie können wir uns versöhnen?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Wie kann ich die Beziehung zu meiner Familie verbessern?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Wie gehe ich mit Spannungen unter Verwandten oder in der Schwiegerfamilie um?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Wie setze ich Grenzen, ohne Menschen zu verletzen, die ich liebe?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Warum fühle ich mich manchmal einsam, obwohl Menschen um mich sind?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Wie kann ich anderen meine Gedanken und Gefühle klarer vermitteln?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Jemand zeigt immer wieder Interesse an mir, aber ich empfinde nicht dasselbe. Wie sage ich es behutsam?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Ist jetzt ein guter Zeitpunkt, einer neuen Gemeinschaft, einem Verein oder einer Gruppe beizutreten?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Wann ist ein guter Zeitpunkt für ein Familientreffen oder ein Wiedersehen mit alten Freunden?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Wie kann ich den Menschen und der Gemeinschaft um mich herum etwas zurückgeben?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Was kann ich dieses Jahr tun, um beruflich voranzukommen?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Ist jetzt ein guter Zeitpunkt, nach einer Gehaltserhöhung zu fragen?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Meine aktuelle Tätigkeit begeistert mich nicht mehr. Welche Arbeit würde sich sinnvoll anfühlen?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Ich schwanke zwischen Bleiben und Kündigen. Was sollte ich abwägen?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Wie kann ich meine nächste Jobsuche gut gestalten?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Wie kann ich ein besseres Arbeitsverhältnis zu meiner Führungskraft aufbauen?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Mir wurde mehr Verantwortung angeboten, aber ich mache mir Sorgen über die Reaktion meines Teams. Wie gehe ich damit um?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Welcher Führungsstil liegt mir, und wie kann ich mein Team am besten fördern?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Wie verschaffe ich meinen Ideen bei der Arbeit Gehör?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'In welche Richtung entwickelt sich mein Beruf dieses Jahr insgesamt?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Welche Arbeit passt zu meinen natürlichen Talenten?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Habe ich das Zeug zur Selbstständigkeit?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Ich habe eine Geschäftsidee. Ist jetzt der richtige Zeitpunkt, sie umzusetzen?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Was sollte ich bedenken, bevor ich mit jemandem aus meinem Umfeld ein Unternehmen gründe?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Mein Geschäft läuft gerade schleppend. Was kann ihm wieder Auftrieb geben?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Würde eine weitere Ausbildung meinem Beruf den erhofften Schub geben?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Wie kann ich so lernen, dass es zu meiner Denkweise passt?';

  @override
  String get conversationSuggestionWorkExam =>
      'Eine wichtige Prüfung steht an. Wie bleibe ich ruhig und zeige mein Bestes?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Welche Schritte würden mir mehr finanzielle Sicherheit geben?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Ich habe etwas Geld gespart. Wie sollte ich an dessen Vermehrung herangehen?';

  @override
  String get conversationComposeDescription =>
      'Teile mit, was dich beschäftigt. The Priest nutzt dein Horoskop, um dir Zusammenhänge und Orientierung aufzuzeigen.';

  @override
  String get conversationComposePlaceholder => 'Gib deine Frage ein …';

  @override
  String get conversationComposeQuoteLabel => 'Frage an The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Zitat entfernen';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Zitiert: $quote';
  }

  @override
  String get conversationListErrorTitle =>
      'Gespräche konnten nicht geladen werden.';

  @override
  String get conversationListErrorDescription =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get conversationListRetry => 'Erneut versuchen';

  @override
  String get conversationComposeLocationUnavailable =>
      'Dein aktueller Standort konnte nicht ermittelt werden. Aktiviere den Standortzugriff und versuche es erneut.';

  @override
  String get conversationDetailYourLabel => 'Du';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest liest';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Dein Horoskop wird für Zusammenhänge und Orientierung betrachtet';

  @override
  String get conversationWaitingReviewingShared =>
      'Deine Angaben werden genauer betrachtet';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Was dir wichtig ist, wird erkundet';

  @override
  String get conversationWaitingConnectingInformation =>
      'Deine Angaben werden miteinander verknüpft';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Verschiedene Sichtweisen auf deine Frage werden betrachtet';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Die wichtigsten Punkte werden zusammengeführt';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Deine Antwort wird vorbereitet';

  @override
  String get conversationWaitingReadingChart =>
      'Dein Geburtshoroskop wird gelesen';

  @override
  String get conversationWaitingQuestionInChart =>
      'Deine Frage wird im Zusammenhang mit deinem Horoskop betrachtet';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Die Elemente deines Geburtshoroskops werden verknüpft';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Relevante Verbindungen in deinem Horoskop werden gesucht';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Die prägenden Themen deines Geburtshoroskops werden erkundet';

  @override
  String get conversationWaitingChartAndInterest =>
      'Dein Horoskop wird mit deinen Anliegen verbunden';

  @override
  String get conversationWaitingChartPerspectives =>
      'Weitere Perspektiven in deinem Geburtshoroskop werden gesucht';

  @override
  String get conversationWaitingChartConsiderations =>
      'Mögliche Denkanstöße in deinem Horoskop werden erkundet';

  @override
  String get conversationWaitingDistillingUseful =>
      'Was dir helfen könnte, wird herausgearbeitet';

  @override
  String get conversationWaitingConnectingContext =>
      'Die Perspektiven werden mit deiner Situation verknüpft';

  @override
  String get conversationWaitingClearExplanation =>
      'Eine klare und verständliche Erklärung wird formuliert';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Perspektiven und Impulse für dich werden zusammengeführt';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Passende Impulse zu deinen Angaben werden erwogen';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Die wichtigsten Punkte deiner Antwort werden geordnet';

  @override
  String get conversationDetailIncomplete => 'Unvollständige Antwort';

  @override
  String get conversationDetailGenerationFailed =>
      'Die Antwort konnte nicht erstellt werden.';

  @override
  String get conversationDetailRetryGeneration => 'Erneut fragen';

  @override
  String get conversationDetailReconnecting =>
      'Verbindung wird wiederhergestellt …';

  @override
  String get conversationDetailOffline =>
      'Du siehst gespeicherte Nachrichten. Stelle die Verbindung wieder her, um die neueste Antwort zu laden.';

  @override
  String get conversationDetailLoadingOlder =>
      'Ältere Nachrichten werden geladen';

  @override
  String get conversationDetailRetryOlder => 'Erneut versuchen';

  @override
  String get conversationDetailJumpToLatest => 'Zur neuesten Nachricht';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Dieses Gespräch konnte nicht geladen werden.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get conversationDetailRetry => 'Erneut versuchen';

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
  String get settingsAstrologySystemTitle => 'Astrologisches System';

  @override
  String get settingsNotificationsTitle => 'Mitteilungen';

  @override
  String get settingsNotificationsStatusChecking => 'Wird geprüft …';

  @override
  String get settingsNotificationsStatusEnabled => 'Aktiviert';

  @override
  String get settingsNotificationsStatusProvisional => 'Vorläufig erlaubt';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Nicht festgelegt';

  @override
  String get settingsNotificationsStatusDisabled => 'Deaktiviert';

  @override
  String get settingsNotificationsStatusUnavailable => 'Nicht verfügbar';

  @override
  String get westernDescription =>
      'Siderische Astrologie aus einer modernen westlichen Perspektive. Im Mittelpunkt stehen Persönlichkeit, emotionale Tiefe, Beziehungen und das Zusammenspiel der Planeten';

  @override
  String get westernSystemName => 'Siderische Astrologie';

  @override
  String get vedicDescription =>
      'Vedische Astrologie (Jyotish) mit Schwerpunkt auf Nakshatras, Dashas, Lebenszyklen und dem zeitlichen Auftreten wichtiger Themen';

  @override
  String get settingsReadingVoiceTitle => 'Deutungston';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Poetisches Erzählen';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Wähle den Archetyp, der deine kosmische Deutung begleitet';

  @override
  String get settingsReadingDepthTitle => 'Deutungstiefe';

  @override
  String get settingsReadingDepthBalanced => 'Ausgewogen';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Bestimme, wie ausführlich die spirituellen Details deiner Lebenskarte sein sollen';

  @override
  String get settingsJournalSecurityPinTitle => 'Sicherheits-PIN fürs Tagebuch';

  @override
  String get settingsJournalSecurityPinCreate => 'PIN erstellen';

  @override
  String get settingsJournalSecurityPinChange => 'PIN ändern';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'ABO & GUTHABEN';

  @override
  String get settingsCurrentSubscriptionTitle => 'Aktuelles Abo';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Kostenlos (aktiv)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (aktiv)';

  @override
  String get settingsRestorePurchasesTitle => 'Käufe wiederherstellen';

  @override
  String get settingsLegalsSectionTitle => 'RECHTLICHES';

  @override
  String get settingsTermsAndConditionsTitle => 'Nutzungsbedingungen';

  @override
  String get settingsPrivacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get settingsLogoutTitle => 'Abmelden';

  @override
  String get settingsDeleteAccountTitle => 'Konto löschen';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get settingsLanguageOptionEnglish => 'Englisch';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamesisch';

  @override
  String get somethingWentWrong =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get updateSuccess => 'Erfolgreich aktualisiert.';

  @override
  String get logoutConfirmTitle => 'Für jetzt verabschieden?';

  @override
  String get logoutConfirmDescription =>
      'Du kannst dich jederzeit wieder anmelden. Dein Tagebuch, deine Deutungen und dein persönlicher Weg bleiben erhalten.';

  @override
  String get logoutConfirmStay => 'Bleiben';

  @override
  String get deleteAccountConfirmTitle => 'Dein Konto löschen?';

  @override
  String get deleteAccountConfirmDescription =>
      'Dein Konto wird jetzt deaktiviert und nach 30 Tagen endgültig gelöscht. Melde dich vorher an und bestätige die Reaktivierung, um die Löschung abzubrechen. Nach 30 Tagen verlierst du:';

  @override
  String get deleteAccountJournalData =>
      'Alle eigenen Tagebucheinträge und Notizen';

  @override
  String get deleteAccountAskHistory =>
      'Den gesamten Verlauf deiner astrologischen Fragen';

  @override
  String get deleteAccountSubscriptionData => 'Abodaten';

  @override
  String get deleteAccountPermanently => 'Konto in 30 Tagen löschen';

  @override
  String get reactivateAccountTitle => 'Dein Konto reaktivieren?';

  @override
  String get reactivateAccountDescription =>
      'Dein Konto ist zur Löschung vorgemerkt. Wenn du fortfährst, wird es reaktiviert, die Löschung abgebrochen und der 30-Tage-Countdown beendet. Dein Tagebuch und deine Deutungen bleiben verfügbar.';

  @override
  String get reactivateAccountConfirm => 'Reaktivieren und anmelden';

  @override
  String get reactivateAccountCancel => 'Löschung beibehalten';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get deleteAccountSuccess =>
      'Dein Konto ist deaktiviert und wird in 30 Tagen gelöscht.';

  @override
  String get logoutSuccess => 'Du wurdest erfolgreich abgemeldet.';

  @override
  String get conversationLocationPermissionTitle =>
      'Standortzugriff erlauben, um The Priest zu fragen';

  @override
  String get conversationLocationPermissionDescription =>
      'Dein Standort hilft The Priest, dir Orientierung für deinen Aufenthaltsort zu geben. Deine Frage und ihre Beschreibung bleiben hier gespeichert und werden erst gesendet, wenn du den Standortzugriff erlaubst.';

  @override
  String get conversationLocationPermissionAction => 'Standortzugriff erlauben';

  @override
  String get conversationLocationSettingsDescription =>
      'Der Standortzugriff für Astara ist deaktiviert. Aktiviere ihn in den Einstellungen und kehre dann zurück. Deine Frage und ihre Beschreibung bleiben hier, bis der Zugriff erlaubt ist.';

  @override
  String get onboardingLocationTitle => 'Bevor wir beginnen';

  @override
  String get onboardingLocationDescription =>
      'Wir fragen gelegentlich nach deinem Standort, um deine Deutungen genauer zu gestalten. Wir werden deinen Standort niemals an Dritte weitergeben oder verkaufen.';

  @override
  String get onboardingLocationAllow => 'Erlauben';

  @override
  String get onboardingLocationSkip => 'Vorerst überspringen';

  @override
  String get locationPermissionSettingsTitle => 'Standortzugriff aktivieren';

  @override
  String get locationPermissionSettingsDescription =>
      'Der Standortzugriff für Astara ist deaktiviert. Aktiviere ihn in den Einstellungen, damit deine Deutungen deinen Aufenthaltsort berücksichtigen.';

  @override
  String get locationPermissionSettingsOpenAction => 'Einstellungen öffnen';

  @override
  String get locationPermissionSettingsDismiss => 'Nicht jetzt';

  @override
  String get notificationPermissionSettingsTitle => 'Mitteilungen aktivieren';

  @override
  String get notificationPermissionSettingsDescription =>
      'Mitteilungen für Astara sind deaktiviert. Aktiviere sie in den Einstellungen, um auf dem Laufenden zu bleiben.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Einstellungen öffnen';

  @override
  String get rectificationScreenTitle => 'Geburtszeitkorrektur';

  @override
  String get rectificationIntroParagraph1 =>
      'Eine genaue Geburtszeit hilft, dein Geburtshoroskop und deine Lebenskarte präziser zu berechnen.';

  @override
  String get rectificationIntroParagraph2 =>
      'Unsere KI vergleicht wichtige Ereignisse aus deinem bisherigen Leben, um die Geburtszeit zu schätzen, die am besten zu den verfügbaren Angaben passt.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Deine erste Geburtszeitkorrektur ist völlig kostenlos.';

  @override
  String get rectificationIntroStartButton => 'Starten';

  @override
  String get rectificationScreeningStepLabel => 'SCHRITT 1/2: VORABFRAGEN';

  @override
  String get rectificationScreeningTitle => 'Kennst du deine Geburtszeit?';

  @override
  String get rectificationScreeningSubtitle =>
      'Diese Angabe hilft der KI, die passende Analyserichtung zu bestimmen.';

  @override
  String get rectificationScreeningRangeTitle => 'Ich kenne nur einen Zeitraum';

  @override
  String get rectificationScreeningRangeFromLabel => 'Von';

  @override
  String get rectificationScreeningRangeToLabel => 'Bis';

  @override
  String get rectificationScreeningRangeError =>
      'Der Zeitraum muss länger als 0 und höchstens 4 Stunden sein.';

  @override
  String get rectificationScreeningNoteAdd => 'Notiz hinzufügen';

  @override
  String get rectificationScreeningNoteHide => 'Notiz ausblenden';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Zum Beispiel: Meine Mutter sagte, ich sei gegen Mittag geboren, etwa zwischen 11 und 13 Uhr.';

  @override
  String get rectificationScreeningContinueButton => 'Weiter';

  @override
  String get rectificationQaStepLabel => 'SCHRITT 2/2: ANGABEN';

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
  String get rectificationQaPriestSubtitle =>
      'Dein Geburtshoroskop wird analysiert';

  @override
  String get rectificationQaComposerPlaceholder => 'Gib deine Antwort ein …';

  @override
  String get rectificationQaWaitingLabel => 'The Priest liest dein Horoskop';

  @override
  String get rectificationQaQuotaExhausted =>
      'Du hast deine Geburtszeitkorrektur für diesen Monat genutzt. Komm nächsten Monat wieder, um deine Geburtszeit erneut zu präzisieren.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Du hast die kostenlose Geburtszeitkorrektur für dieses Konto bereits genutzt. Wechsle zu Pro, um deine Geburtszeit erneut zu präzisieren.';

  @override
  String get rectificationQaResultLabel => 'Vorläufiges Ergebnis';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Aszendent / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Übernehmen';

  @override
  String get rectificationQaResultSkipButton => 'Überspringen';

  @override
  String get rectificationApplySheetTimeLabel => 'Ausgewählte Geburtszeit';

  @override
  String get rectificationApplySheetWarning =>
      'Du kannst deine ausgewählte Zeit innerhalb von 2 Tagen ändern. Danach wird dein Horoskop gesperrt. Für weitere Anpassungen musst du eine neue Geburtszeitkorrektur starten.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 Tage';

  @override
  String get rectificationApplySheetConfirmButton => 'Bestätigen & übernehmen';

  @override
  String get rectificationApplySheetBackButton => 'Zurück';

  @override
  String get rectificationApplyToastSuccess =>
      'Lebenskarte freigeschaltet! Du hast 2 Tage Zeit, kostenlos zu einer anderen Option zu wechseln.';

  @override
  String get rectificationSwapCountdownLabel => 'Verbleibende Zeit zum Ändern';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days T.';
  }

  @override
  String get rectificationSwapExplanation =>
      'Du bist noch innerhalb der 2 Tage, in denen du kostenlos wechseln kannst. Wähle unten eine andere Option, wenn du die Zeit weiter anpassen möchtest:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% Konfidenz';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Neue Option übernehmen';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'Oder möchtest du von vorn beginnen?';

  @override
  String get rectificationSwapRectifyAgainLink =>
      'Geburtszeit erneut korrigieren';

  @override
  String get currentSubscriptionTitle => 'Dein Abo';

  @override
  String get currentSubscriptionSubtitle =>
      'Verwalte dein Abo und sieh, was enthalten ist';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro monatlich';

  @override
  String get currentSubscriptionPlanYearly => 'Pro jährlich';

  @override
  String get currentSubscriptionStatusActive => 'AKTIV';

  @override
  String get currentSubscriptionStatusGracePeriod => 'NACHFRIST';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'ERNEUTER ABBUCHUNGSVERSUCH';

  @override
  String get currentSubscriptionStatusExpired => 'ABGELAUFEN';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Nächste Verlängerung: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Läuft ab am: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ Monat';

  @override
  String get currentSubscriptionPerYear => '/ Jahr';

  @override
  String get currentSubscriptionThanks =>
      'Dein Pro-Zugang ist vollständig aktiv. Danke, dass du Teil von Astara bist.';

  @override
  String get currentSubscriptionIncludedFeatures => 'ENTHALTENE PRO-FUNKTIONEN';

  @override
  String get currentSubscriptionPurchased =>
      'Du hast Pro. Alle Premium-Funktionen sind freigeschaltet.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Unbegrenzte Jyotishi-Audiodeutungen';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Ausführliche Deutungen deines Geburtshoroskops';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Bevorzugte astrologische Unterstützung und Beratung';

  @override
  String get vedicProAdFreeEnvironment => 'Werbefreie Nutzung';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Verschlüsselte Offline-Sicherung und Synchronisierung des Tagebuchs';

  @override
  String get journalSignInToReset => 'Zum Zurücksetzen anmelden';

  @override
  String get journalResetSuccessTitle => 'Deine PIN wurde zurückgesetzt';

  @override
  String get journalResetSuccessDescription =>
      'Deine neue PIN ist bereit. Du kannst damit jetzt dein Tagebuch öffnen.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Deine Tagebuch-PIN wurde aktualisiert. Verwende beim nächsten Entsperren deine neue PIN.';

  @override
  String get journalBackToSettings => 'Zurück zu den Einstellungen';

  @override
  String get userNotAuthenticated => 'Nicht angemeldet';

  @override
  String get commonSendFailedRetry => 'Senden fehlgeschlagen, erneut versuchen';

  @override
  String get commonSending => 'Wird gesendet';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Kosmischen Zugang wiederherstellen';

  @override
  String get recoverCosmicAccessDescription =>
      'Du hast Pro bereits mit diesem App-Store-Konto oder auf einem früheren Gerät gekauft? Tippe unten, um deine Käufe wiederherzustellen und zu bestätigen.';

  @override
  String get synastryWindowOneYear => 'Nächstes Jahr';

  @override
  String get synastryWindowThreeYears => '± 3 Jahre';

  @override
  String get synastryWindowSevenYears => 'Nächste 7 Jahre';

  @override
  String get synastryEmptyProfiles =>
      'Füge eine Person hinzu, um eure Kompatibilität zu erkunden.';

  @override
  String get synastryAddProfile => 'Person hinzufügen';

  @override
  String get synastryIntentLabel => 'Art der Beziehung';

  @override
  String get synastryIntentLove => 'Liebe';

  @override
  String get synastryIntentFriendship => 'Freundschaft';

  @override
  String get synastryIntentPartnership => 'Partnerschaft';

  @override
  String get synastrySubmit => 'Kompatibilität erkunden';

  @override
  String synastryRemaining(int count) {
    return 'Verbleibende Deutungen: $count';
  }

  @override
  String get synastryScreenTitle => 'Horoskopvergleich';

  @override
  String get synastryScreenSubtitle =>
      'Vergleiche zwei Geburtshoroskope nach den Prinzipien von Kundli Milan, um eure Kompatibilitätsmuster zu erkunden.';

  @override
  String get synastryOwnChartLabel => 'Dein Horoskop';

  @override
  String get synastryPartnerChartLabel => 'Horoskop der anderen Person';

  @override
  String get synastryAddChartAction => 'Hinzufügen';

  @override
  String get synastryFeatureCompatibilityPoints => 'Kompatibilitätspunkte';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Planetenkonjunktionen';

  @override
  String get synastryFeatureKarmicBonding =>
      'Hinweise auf spirituelle und karmische Verbundenheit';

  @override
  String get synastryFeatureSealedRemedies =>
      'Versiegelte astrologische Hilfsmittel von The Priest';

  @override
  String get synastryHistoryTitle => 'Bereits verglichene Personen';

  @override
  String synastryProfileCapFree(int count) {
    return 'Du hast das Limit von $count Profilen im kostenlosen Tarif erreicht.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Zu Pro wechseln';

  @override
  String synastryProfileCapPro(int count) {
    return 'Du hast das Limit von $count Profilen in Pro erreicht.';
  }

  @override
  String get synastryReadingPendingLabel => 'Wird geladen';

  @override
  String get synastryBirthDateHint => 'TT / MM / JJJJ';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Deutungszeitraum';

  @override
  String get synastrySheetTitle => 'Neue Person hinzufügen';

  @override
  String get synastrySheetSubtitle =>
      'Gib die Geburtsdaten genau ein, damit die Ashtakoota-Kompatibilität präzise berechnet werden kann.';

  @override
  String get synastryBirthDateLabel => 'Geburtsdatum';

  @override
  String get synastryBirthTimeLabel => 'Geburtszeit';

  @override
  String get synastrySaveProfile => 'Person speichern';

  @override
  String get synastryPendingTitle => 'Kompatibilität wird analysiert …';

  @override
  String get synastryPendingSubtitle =>
      'The Priest liest und verknüpft die Angaben, um eine persönliche Deutung für dich vorzubereiten. Das kann einige Minuten dauern!';

  @override
  String get synastryPendingPreparationTitle => 'Angaben werden gesammelt';

  @override
  String get synastryPendingPreparationDescription =>
      'Eure Kompatibilitätsdaten werden verglichen';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Eure Angaben werden geordnet';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Beide Horoskope werden zusammengeführt';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Die Daten für deine Deutung werden vorbereitet';

  @override
  String get synastryPendingNarrativeTitle =>
      'Eure Kompatibilität wird gedeutet';

  @override
  String get synastryPendingNarrativeDescription =>
      'Die Elemente eurer Deutung werden verknüpft';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Eure Gemeinsamkeiten werden erkundet';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Ähnlichkeiten und Unterschiede werden betrachtet';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Euer Umgang miteinander wird betrachtet';

  @override
  String get synastryPendingFinalizationTitle => 'Letzte Schritte';

  @override
  String get synastryPendingFinalizationDescription =>
      'Dein Ergebnis wird unter Mitteilungen gespeichert';

  @override
  String get synastryPendingLeaveHint =>
      'Du kannst diese Seite verlassen und später zurückkommen.';

  @override
  String get welcomeToPro => 'Willkommen bei Astara Pro';

  @override
  String get synastryViewLabel => 'Synastrie ansehen';

  @override
  String get lifeAspectUnlockReadingButton =>
      'Vollständige Deutung freischalten';

  @override
  String get synastryLockedUnlockButton => 'Vollständigen Brief freischalten';

  @override
  String get synastryLettersScreenTitle => 'Briefe';

  @override
  String get synastryLettersEmpty =>
      'Noch keine Kompatibilitätsbriefe. Starte einen über Synastrie.';

  @override
  String get synastryLettersErrorTitle =>
      'Deine Briefe konnten nicht geladen werden.';

  @override
  String get synastryLettersErrorDescription =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get synastryLettersRetry => 'Erneut versuchen';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Kompatibilitätsbrief — $intent mit $name';
  }

  @override
  String get synastryLetterStateSealed => 'Versiegelt';

  @override
  String get synastryLetterStateOpened => 'Geöffnet';

  @override
  String get synastryLetterStateLocked =>
      'Dein Abo ist abgelaufen. Schließe es erneut ab, um diesen Brief freizuschalten.';

  @override
  String get synastryResultScreenTitle => 'Synastrie-Ergebnis';

  @override
  String get synastryResultSealedTitle => 'Tippe, um deine Deutung zu öffnen';

  @override
  String get synastryResultSealedSubtitle =>
      'Entdecke, was die Sterne über eure Verbindung verraten.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Dieser Brief konnte nicht geöffnet werden.';

  @override
  String get synastryReadingScreenTitle => 'Versiegelter Kompatibilitätsbrief';

  @override
  String get synastryReadingTabOverview => 'Übersicht';

  @override
  String get synastryReadingTabScore => 'Kompatibilitätswert';

  @override
  String get synastryReadingHighlightsHeading => 'Wichtigste Erkenntnisse';

  @override
  String get synastryReadingKootaHeading => 'Ashta-Koota-Details (8 Kootas)';

  @override
  String get synastryReadingLockedTitle => 'Dieser Brief ist gesperrt';

  @override
  String get synastryReadingLockedDescription =>
      'Wechsle zu Pro, um diesen Kompatibilitätsbrief wieder zu lesen.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Enge Konjunktionen';

  @override
  String get synastryReadingOverviewLabel =>
      'Astrologische Synastrie-Übersicht';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Dein Aszendent steht in $signA\\nDer Aszendent von $partnerName steht in $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Beziehung der Aszendentenherrscher mit $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Derselbe Herrscher';

  @override
  String get synastryLordRelationshipFriend => 'Befreundete Herrscher';

  @override
  String get synastryLordRelationshipEnemy => 'Verfeindete Herrscher';

  @override
  String get synastryLordRelationshipNeutral => 'Neutrale Herrscher';

  @override
  String get synastryReadingLagnaSameSign => 'Dasselbe Aszendentenzeichen';

  @override
  String get synastryReadingLunarMansionsHeading => 'Weg der Mondhäuser';

  @override
  String get synastryDashaTagSupportive => 'Günstig';

  @override
  String get synastryDashaTagNeutral => 'Neutral';

  @override
  String get synastryDashaTagCaution => 'Vorsicht';

  @override
  String get synastryDashaJourneyThisYear =>
      'Euer Beziehungsweg in diesem Jahr';

  @override
  String get synastryDashaLevelMajor => 'Hauptperiode';

  @override
  String get synastryDashaLevelSub => 'Unterperiode';

  @override
  String get synastryDashaLevelSubSub => 'Kleinperiode';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ereignisse',
      one: '1 Ereignis',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Außergewöhnlich stark';

  @override
  String get synastryConjunctionStrengthStrong => 'Starke Anziehung';

  @override
  String get synastryConjunctionStrengthModerate => 'Beständiger Einfluss';

  @override
  String get synastrySubmissionSuccess => 'Profil erfolgreich erstellt';

  @override
  String get synastryKootaSocialArchetype => 'Sozialer Archetyp';

  @override
  String get synastryKootaMutualAttractionType =>
      'Art der gegenseitigen Anziehung';

  @override
  String get synastryKootaLunarFortuneCycle => 'Mondglückszyklus';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Art der instinktiven Kompatibilität';

  @override
  String get synastryKootaMentalRapport => 'Geistiger Einklang';

  @override
  String get synastryKootaTemperamentGroup => 'Temperamentsgruppe';

  @override
  String get synastryKootaMoonSignHarmony => 'Harmonie der Mondzeichen';

  @override
  String get synastryKootaElementalChannel => 'Elementarer Kanal';

  @override
  String get synastryKootaUnknown => 'Kompatibilitätsfaktor';

  @override
  String get contentReadingLoadFailedTitle =>
      'Deine Deutung konnte nicht geladen werden';

  @override
  String get contentReadingLoadFailedDescription =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get calendarPersonalPhases => 'Persönliche Phasen';

  @override
  String get calendarPersonalIntervals =>
      'Ursprüngliche persönliche Zeitabschnitte';

  @override
  String get calendarMuhurtaWindows => 'Stunden für bestimmte Vorhaben';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count Zeitfenster im Zitat ausgelassen.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count Zeitabschnitte im Zitat ausgelassen.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Ohne Geburtszeit fortfahren?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Du kannst jetzt fortfahren. Ermittle und bestätige später unter Zyklen deine Geburtszeit, um deine Lebenskarte freizuschalten.';

  @override
  String get onboardingUnknownTimeAgree => 'Zustimmen';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Geburtszeit ermitteln';

  @override
  String get nakshatraAshwini => 'Ashwini (Heilung & Erneuerung)';

  @override
  String get nakshatraBharani => 'Bharani (Tragen & Wandlung)';

  @override
  String get nakshatraKrittika => 'Krittika (Schneiden & Reinigung)';

  @override
  String get nakshatraRohini => 'Rohini (Wachstum & Fruchtbarkeit)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Suche & Entdeckung)';

  @override
  String get nakshatraArdra => 'Ardra (Sturm & Wandlung)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Erneuerung & Rückkehr)';

  @override
  String get nakshatraPushya => 'Pushya (Nährung & Wachstum)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Umarmung & Bindung)';

  @override
  String get nakshatraMagha => 'Magha (Königtum & Ahnen)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Freude & Kreativität)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Partnerschaft & Verbindlichkeit)';

  @override
  String get nakshatraHasta => 'Hasta (Geschick & Handwerkskunst)';

  @override
  String get nakshatraChitra => 'Chitra (Schönheit & Glanz)';

  @override
  String get nakshatraSwati => 'Swati (Unabhängigkeit & Freiheit)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ehrgeiz & Erfolg)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Freundschaft & Hingabe)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Führung & Autorität)';

  @override
  String get nakshatraMula => 'Mula (Wurzeln & Ursprung)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Entschlossenheit & Sieg)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Ausdauer & Triumph)';

  @override
  String get nakshatraShravana => 'Shravana (Zuhören & Lernen)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Reichtum & Rhythmus)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Heilung & Geheimnis)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Tiefe & Weisheit)';

  @override
  String get nakshatraRevati => 'Revati (Wohlstand & Schutz)';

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
