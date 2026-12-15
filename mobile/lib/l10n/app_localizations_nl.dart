// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Start';

  @override
  String get homeViewPaywall => 'Abonnementsscherm bekijken';

  @override
  String homeGreeting(String name) {
    return 'Hallo, $name!';
  }

  @override
  String get homeGreetingFallback => 'Hallo!';

  @override
  String get homeUpcomingPlay => 'Afspelen';

  @override
  String get homeUpcomingTitle => 'Aankomende gebeurtenis';

  @override
  String get homeChatWithPriest => 'Chat met The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Geen belangrijke transits in de komende 3 maanden.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'We konden je komende transits niet laden. Probeer het opnieuw.';

  @override
  String get homeTransitOrbitLabel => 'Tijdlijn van transits';

  @override
  String get homeTransitOrbitToday => 'Nu';

  @override
  String get homeTransitOrbitTimingPast => 'Voorbij';

  @override
  String get homeTransitOrbitTimingOngoing => 'Actief';

  @override
  String get homeTransitOrbitTimingFuture => 'Toekomstig';

  @override
  String get homeTransitOrbitViewDetail => 'Details bekijken';

  @override
  String get homeTransitOrbitAsk => 'Vraag naar deze transit';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Huis $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'BEGIN';

  @override
  String get homeTransitMilestoneExact => 'EXACT';

  @override
  String get homeTransitMilestoneExit => 'EINDE';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Vedische horoscoop',
      'other': 'Siderische horoscoop',
    });
    return 'Verband met je horoscoop · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'een aspect',
      'ingress': 'een intrede',
      'event': 'een gebeurtenis',
      'other': '$source',
    });
    return '$planet in $sign, verbonden met huis $house via $_temp0.';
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
      'antar': 'Subperiode',
      'praty': 'Kleine periode',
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
      other: 'heerst over huizen $houses',
      one: 'heerst over huis $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'geboortepositie: huis $house';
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
      'direct': 'Direct',
      'indirect': 'Indirect',
      'other': 'Horoscoopgerelateerd',
    });
    return '$_temp0 verband via $lord ($tier) terwijl $planet door $sign, huis $house, beweegt.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Huis $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Periode';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Waarom dit voor jou van belang is';

  @override
  String get copy => 'Kopiëren';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count dagen actief',
      one: 'Nog 1 dag actief',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Actief om $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Vraag het aan The Priest';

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
    return '$planet ging van $fromSign naar $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet is $toSign binnengegaan.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet is retrograde gaan lopen in $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet is weer direct gaan lopen in $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet staat in $sign en gaat een nieuwe fase van de transit in.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet staat nu in $sign, waardoor de thema’s $focus binnen dit teken naar voren komen.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet ging van $fromPosition naar $toPosition. Daarmee krijgt de transit een andere context.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet beweegt nu door $nakshatra. Deze positie geeft een extra laag aan de uitwerking van de thema’s $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra wordt beheerst door $ruler. De invloed van $ruler voegt zo een extra laag toe aan de transit van $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet staat in pada $division van $nakshatra. Dit verfijnt hoe deze invloed binnen de nakshatra tot uiting komt.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet ging van nakshatra $fromNakshatra naar $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet is nakshatra $toNakshatra binnengegaan.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet ging van $fromNakshatra naar $toNakshatra in $sign. De transit blijft in hetzelfde teken, maar de thema’s $focus krijgen nu de kleur van $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet staat nu in $toNakshatra, binnen $sign. De thema’s $focus komen daardoor tot uiting op de manier van deze nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra wordt beheerst door $ruler. De invloed van $ruler voegt zo een extra laag toe aan deze transit.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet staat nu in pada $pada van $toNakshatra. Dit verfijnt hoe de invloed van deze nakshatra tot uiting komt.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ging van pada $fromPada naar pada $toPada van $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet is pada $toPada van $nakshatra binnengegaan.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet is binnen $nakshatra naar een andere pada gegaan.';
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
    return '$planet ging van pada $fromPada naar pada $toPada van $nakshatra in $sign. Deze subtielere verschuiving binnen dezelfde nakshatra verandert hoe de thema’s $focus tot uiting komen.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet staat nu in een nieuwe pada van $nakshatra in $sign. Deze positie verfijnt de uitwerking van de thema’s $focus, zonder dat de nakshatra verandert.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Gebruik deze verandering om stil te staan bij de thema’s die deze planeet onder de aandacht brengt.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign werpt zijn $house Drishti op $aspected in $aspectedSign. Zo komen de thema’s van $aspecting rechtstreeks in verband te staan met die van $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Nog $count u actief';
  }

  @override
  String get transitDetailClose => 'Transitdetails sluiten';

  @override
  String get transitDetailWesternNorthNode => 'Noordelijke maansknoop';

  @override
  String get transitDetailWesternSouthNode => 'Zuidelijke maansknoop';

  @override
  String get transitDetailFocusSun => 'zingeving, vitaliteit en zelfexpressie';

  @override
  String get transitDetailFocusMoon =>
      'emoties, geborgenheid en hoe je reageert';

  @override
  String get transitDetailFocusMercury =>
      'denken, communicatie en hoe je informatie verwerkt';

  @override
  String get transitDetailFocusVenus =>
      'relaties, harmonie en wat je waardevol vindt';

  @override
  String get transitDetailFocusMars =>
      'daadkracht, actie en hoe je je energie gebruikt';

  @override
  String get transitDetailFocusJupiter =>
      'groei, overtuigingen en je zoektocht naar betekenis';

  @override
  String get transitDetailFocusSaturn =>
      'verantwoordelijkheid, grenzen en wat zorgvuldig opgebouwd moet worden';

  @override
  String get transitDetailFocusRahu =>
      'ambitie, aandacht en ervaringen die je aantrekken';

  @override
  String get transitDetailFocusKetu =>
      'loslaten, onthechting en wat vertrouwd is geworden';

  @override
  String get transitDetailFocusUranus =>
      'verandering, vrijheid en de behoefte om dingen anders te doen';

  @override
  String get transitDetailFocusNeptune =>
      'intuïtie, idealen en wat nog niet helemaal duidelijk is';

  @override
  String get transitDetailFocusPluto =>
      'transformatie, macht en diepgaande verandering';

  @override
  String get transitDetailFocusUnknown =>
      'de thema’s die deze planeet onder de aandacht brengt';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet beweegt verder door $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is $sign binnengegaan. Daardoor krijgen de thema’s $focus een nieuwe context.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is $sign binnengegaan. Dit biedt een nieuwe context voor de thema’s $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is retrograde gaan lopen in $sign. De thema’s $focus vragen daardoor opnieuw om een nadere blik.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is retrograde gaan lopen in $sign. De thema’s $focus komen daardoor opnieuw naar voren om nader te bekijken.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is weer direct gaan lopen in $sign. Dat markeert een nieuwe fase voor de thema’s $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is weer direct gaan lopen in $sign. De thema’s $focus gaan daarmee een nieuwe fase in.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet beweegt nog steeds door $sign. De thema’s $focus blijven binnen hetzelfde teken, terwijl het accent van de transit verschuift.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Is er binnen dit thema iets dat je nu zorgvuldiger zou willen bekijken?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Voelt er binnen dit thema iets klaar om verder te gaan?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Merk je een subtiele verschuiving binnen hetzelfde overkoepelende thema?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Let op hoe het accent verandert wanneer de planeet een nieuwe nakshatra binnengaat.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Welk klein detail binnen dit thema verdient wat meer aandacht?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Let op hoe de thema’s $focus zich in deze fase misschien anders laten zien.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign maakt contact met $aspected in $aspectedSign. De thema’s groei, overtuiging en betekenis van $aspecting ontmoeten de emoties en innerlijke reacties die $aspected vertegenwoordigt.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign werpt zijn negende Drishti op $aspected in $aspectedSign. De thema’s groei, overtuiging en betekenis van $aspecting richten zich op de emoties en innerlijke reacties die $aspected vertegenwoordigt.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'De thema’s $castingFocus werken samen met de thema’s $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Kan een bredere blik je helpen beter te begrijpen wat je voelt?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign bundelen hun invloeden. Daardoor komen de thema’s van beide planeten tegelijk sterker naar voren.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign vormen een ondersteunende verbinding. De thema’s van de twee planeten werken doorgaans samen en bieden ruimte voor een constructieve stap.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign vormen een spanningsvolle verbinding. Verschillen tussen de thema’s van de twee planeten worden duidelijker en kunnen om een actievere reactie vragen.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign vormen een harmonieuze verbinding. De thema’s van de twee planeten ondersteunen elkaar doorgaans op een natuurlijke manier.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign plaatsen twee invloeden tegenover elkaar. Deze verbinding benadrukt het belang van beide kanten zien en evenwicht vinden tussen hun thema’s.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign en $aspected in $aspectedSign vormen een verbinding die niet vanzelf samengaat. De thema’s van de twee planeten kunnen aanpassing vragen om beter samen te werken.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign is verbonden met $aspected in $aspectedSign. Deze relatie brengt de thema’s van beide planeten tegelijk onder de aandacht.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Welk thema valt je nu het meest op, nu de invloed van $aspecting zich op $aspected richt?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Nu de thema’s van $aspecting en $aspected samen naar voren komen, wat verdient meer aandacht?';
  }

  @override
  String get transitDetailReadingLabel => 'Wat deze transit betekent';

  @override
  String get transitDetailGuidanceLabel => 'Een kleine suggestie';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Nog $count min actief';
  }

  @override
  String get homeTransitTimingEnded => 'Net afgelopen';

  @override
  String get astrologyPlanetSun => 'Zon';

  @override
  String get astrologyPlanetMoon => 'Maan';

  @override
  String get astrologyPlanetMercury => 'Mercurius';

  @override
  String get astrologyPlanetVenus => 'Venus';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jupiter';

  @override
  String get astrologyPlanetSaturn => 'Saturnus';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uranus';

  @override
  String get astrologyPlanetNeptune => 'Neptunus';

  @override
  String get astrologyPlanetPluto => 'Pluto';

  @override
  String get astrologyPlanetUnknown => 'Een hemellichaam';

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
  String get vedicZodiacSignUnknown => 'de bijbehorende Rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensiteit & Transformatie)';

  @override
  String get zodiacSignAries => 'Ram';

  @override
  String get zodiacSignTaurus => 'Stier';

  @override
  String get zodiacSignGemini => 'Tweelingen';

  @override
  String get zodiacSignCancer => 'Kreeft';

  @override
  String get zodiacSignLeo => 'Leeuw';

  @override
  String get zodiacSignVirgo => 'Maagd';

  @override
  String get zodiacSignLibra => 'Weegschaal';

  @override
  String get zodiacSignScorpio => 'Schorpioen';

  @override
  String get zodiacSignSagittarius => 'Boogschutter';

  @override
  String get zodiacSignCapricorn => 'Steenbok';

  @override
  String get zodiacSignAquarius => 'Waterman';

  @override
  String get zodiacSignPisces => 'Vissen';

  @override
  String get zodiacSignUnknown => 'het bijbehorende teken';

  @override
  String get homeRectificationCtaTitle => 'Rectificatie';

  @override
  String get homeRectificationCtaSubtitle => 'Werk je geboortetijd bij';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Geen rectificaties meer deze maand';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Je hebt je rectificatie voor deze maand gebruikt. Je kunt je geboortetijd weer verfijnen op $date om $time.';
  }

  @override
  String get notificationScreenTitle => 'Verzegeld antwoord';

  @override
  String get notificationScreenEmpty => 'Nog geen verzegelde antwoorden';

  @override
  String get notificationNew => 'Nieuw';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count u';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count d';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count wk';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count mnd';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count jr';
  }

  @override
  String get notificationDetailBannerLabel => 'Meldingsdetails';

  @override
  String get notificationDetailClose => 'Sluiten';

  @override
  String routeNotFound(String route) {
    return 'Niet gevonden: $route';
  }

  @override
  String get lifeMap => 'Levenskaart';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Huis $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Levenscycli';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Subperiode',
      'other': 'Kleine periode',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'Er zijn nog geen gegevens over levenscycli beschikbaar.';

  @override
  String get chartCycleLevelUnavailable =>
      'Er zijn geen gegevens voor dit cyclusniveau beschikbaar.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Nog $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Begint over $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar',
      one: '1 jaar',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden',
      one: '1 maand',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Vraag het aan The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Vraag naar deze levenscyclus en ontvang begeleiding van The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Subperiode',
      'other': 'Kleine periode',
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
    return 'Hoe beïnvloedt $period van $dateRange mij?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Hoe beïnvloedt $period van $dateRange binnen $majorPeriod mij?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Hoe beïnvloedt $period van $dateRange binnen $subPeriod, binnen $majorPeriod, mij?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count dagen',
      one: 'Nog 1 dag',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Begint over $count dagen',
      one: 'Begint over 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Afgelopen';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent% verstreken';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent% resterend';
  }

  @override
  String get chartLifeMapHousesTab => '12 huizen';

  @override
  String get chartLifeMapPlanetsTab => '9 planeten';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'Nakshatra: $name (pada $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Maanhuis: $name (kwartier $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Er zijn nog geen planeetposities beschikbaar.';

  @override
  String get lifeMapChartEmpty =>
      'Er zijn nog geen horoscoopdetails beschikbaar.';

  @override
  String get lifeMapChartFailure => 'We konden je horoscoopdetails niet laden.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'We konden deze uitleg niet laden. Probeer het opnieuw.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'JE EERSTE HUIS',
      '2': 'JE TWEEDE HUIS',
      '3': 'JE DERDE HUIS',
      '4': 'JE VIERDE HUIS',
      '5': 'JE VIJFDE HUIS',
      '6': 'JE ZESDE HUIS',
      '7': 'JE ZEVENDE HUIS',
      '8': 'JE ACHTSTE HUIS',
      '9': 'JE NEGENDE HUIS',
      '10': 'JE TIENDE HUIS',
      '11': 'JE ELFDE HUIS',
      '12': 'JE TWAALFDE HUIS',
      'other': 'JE HUIS',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Dierenriemteken';

  @override
  String get houseDetailPlanets => 'Planeten in dit huis';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Vraag naar $house in je horoscoop en ontvang begeleiding van The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identiteit · Uiterlijk · Levenspad',
      '2': 'Waarden · Middelen · Zekerheid',
      '3': 'Communicatie · Leren · Contacten',
      '4': 'Wortels · Thuis · Verbondenheid',
      '5': 'Creativiteit · Romantiek · Plezier',
      '6': 'Routines · Werk · Welzijn',
      '7': 'Partnerschappen · Samenwerking · Verbintenis',
      '8': 'Transformatie · Intimiteit · Gedeelde middelen',
      '9': 'Overtuigingen · Ontdekken · Verdieping',
      '10': 'Richting · Loopbaan · Verantwoordelijkheid',
      '11': 'Vriendschappen · Gemeenschap · Ambities',
      '12': 'Innerlijk leven · Alleen zijn · Loslaten',
      'other': 'Je persoonlijke geboortehoroscoop',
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
      'populated': 'met de planeten $planets',
      'empty': 'zonder planeten in dit huis',
      'other': 'waarvoor planeetgegevens ontbreken',
    });
    return 'Wat benadrukt $house in $sign, $_temp0, in mijn geboortehoroscoop?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Er staan geen planeten in dit huis.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Er zijn nog geen planeetgegevens voor dit huis beschikbaar.';

  @override
  String get houseDetailUnknownHouse => 'Huisdetails';

  @override
  String get houseDetailDirect => 'Direct';

  @override
  String get houseDetailRetrograde => 'Retrograde';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identiteit en hoe je\nde wereld tegemoet treedt',
      '2': 'Waarden en de middelen die je opbouwt',
      '3': 'Communicatie en dagelijkse contacten',
      '4': 'Wortels en je innerlijke thuis',
      '5': 'Creativiteit en wat je plezier geeft',
      '6': 'Dagelijkse ritmes en voor jezelf zorgen',
      '7': 'Partnerschappen en betekenisvolle verbinding',
      '8': 'Transformatie en wat onder de oppervlakte ligt',
      '9': 'Overtuigingen en je horizon verbreden',
      '10': 'Richting en je plek in de wereld',
      '11': 'Gemeenschap en hoop voor de toekomst',
      '12': 'Innerlijk leven en loslaten',
      'other': 'Je geboortehoroscoop nader bekeken',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Het eerste huis gaat over identiteit, uitstraling en hoe je begint. Het nodigt je uit om te kijken hoe je jezelf uit en nieuwe ervaringen tegemoet treedt.',
      '2':
          'Het tweede huis gaat over persoonlijke middelen, waarden en een gevoel van zekerheid. Het biedt ruimte om stil te staan bij wat je opbouwt, bewaart en waardevol vindt.',
      '3':
          'Het derde huis gaat over leren, communicatie en contacten dichtbij. Het vestigt de aandacht op hoe je ideeën uitwisselt en je stem vindt in het dagelijks leven.',
      '4':
          'Het vierde huis gaat over thuis, wortels en je emotionele basis. Het nodigt uit om na te denken over verbondenheid en de eigen plek waar je steun vindt.',
      '5':
          'Het vijfde huis gaat over creativiteit, genegenheid en plezier. Het laat je kijken naar hoe je jezelf uit, speelt en contact maakt met wat betekenisvol voelt.',
      '6':
          'Het zesde huis gaat over dagelijkse routines, werk en zorg. Het nodigt je uit om te zien hoe kleine gewoonten je welzijn en verantwoordelijkheden ondersteunen.',
      '7':
          'Het zevende huis gaat over hechte partnerschappen en samenwerking. Het vestigt de aandacht op hoe je anderen tegemoet treedt, afspraken maakt en verschillende behoeften in evenwicht houdt.',
      '8':
          'Het achtste huis gaat over diepgaande verandering, gedeelde middelen en wat verborgen is. Het biedt ruimte om stil te staan bij vertrouwen, intimiteit en groei tijdens veranderingen.',
      '9':
          'Het negende huis gaat over overtuigingen, verdere ontwikkeling en een bredere horizon. Het nodigt je uit om te kijken hoe ervaringen je wereldbeeld en gevoel van betekenis vormen.',
      '10':
          'Het tiende huis gaat over richting, verantwoordelijkheid en het openbare leven. Het laat je kijken naar je bijdrage en de weg die je gaandeweg kiest te ontwikkelen.',
      '11':
          'Het elfde huis gaat over vriendschappen, gemeenschap en gedeelde ambities. Het nodigt uit om stil te staan bij de mensen en verwachtingen die je met de ruimere wereld verbinden.',
      '12':
          'Het twaalfde huis gaat over alleen zijn, je innerlijke leven en loslaten. Het biedt rust om stil te staan bij herstel, onverwerkte gevoelens en onbewuste patronen.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Dit teken draait om initiatief, moed en directe expressie. In dit huis nodigt het je uit om te kijken hoe je begint en handelt naar wat belangrijk voor je is.',
      'taurus':
          'Dit teken draait om standvastigheid, geduld en tastbare waarden. In dit huis nodigt het je uit om stil te staan bij wat je houvast geeft.',
      'gemini':
          'Dit teken draait om nieuwsgierigheid, uitwisseling en aanpassingsvermogen. In dit huis nodigt het je uit om te kijken naar de ideeën en gesprekken die je verkent.',
      'cancer':
          'Dit teken draait om zorg, verbondenheid en emotionele herinneringen. In dit huis nodigt het je uit om te kijken hoe je veiligheid en verbinding creëert.',
      'leo':
          'Dit teken draait om creativiteit, warmte en zelfexpressie. In dit huis nodigt het je uit om te kijken wat je met vertrouwen en vanuit je hart deelt.',
      'virgo':
          'Dit teken draait om onderscheidingsvermogen, praktische zorg en verbetering. In dit huis nodigt het je uit om stil te staan bij de details en gewoonten die je ondersteunen.',
      'libra':
          'Dit teken draait om evenwicht, samenwerking en rechtvaardigheid. In dit huis nodigt het je uit om te kijken hoe je ruimte maakt voor verschillende perspectieven.',
      'scorpio':
          'Dit teken draait om diepgang, vertrouwen en transformatie. In dit huis nodigt het je uit om te kijken wat je eerlijker wilt begrijpen.',
      'sagittarius':
          'Dit teken draait om ontdekken, overtuiging en een bredere blik. In dit huis nodigt het je uit om te kijken wat je helpt buiten vertrouwde grenzen te groeien.',
      'capricorn':
          'Dit teken draait om verantwoordelijkheid, structuur en geduldige groei. In dit huis nodigt het je uit om te kijken hoe je een duurzame basis legt zonder je eigen behoeften uit het oog te verliezen.',
      'aquarius':
          'Dit teken draait om onafhankelijkheid, gemeenschap en nieuwe perspectieven. In dit huis nodigt het je uit om te kijken hoe je eigenheid aansluit bij een groter geheel.',
      'pisces':
          'Dit teken draait om verbeelding, gevoeligheid en mededogen. In dit huis nodigt het je uit om te luisteren naar subtiele gevoelens en tegelijk gezonde grenzen te bewaren.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitaliteit • Identiteit • Zingeving',
      'moon': 'Emoties • Instinct • Zorg',
      'mercury': 'Denken • Communicatie • Leren',
      'venus': 'Harmonie • Liefde • Waarden',
      'mars': 'Daadkracht • Moed • Actie',
      'jupiter': 'Groei • Wijsheid • Overvloed',
      'saturn': 'Discipline • Structuur • Verantwoordelijkheid',
      'rahu': 'Verlangen • Ambitie • Nieuwe wegen',
      'ketu': 'Loslaten • Inzicht • Eerdere lessen',
      'uranus': 'Verandering • Originaliteit • Ontwaken',
      'neptune': 'Verbeelding • Intuïtie • Dromen',
      'pluto': 'Transformatie • Macht • Wedergeboorte',
      'other': 'Je persoonlijke geboortehoroscoop',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Over $planet';
  }

  @override
  String get planetDetailPlacements => 'Jouw positie';

  @override
  String get planetDetailSign => 'Dierenriemteken';

  @override
  String get planetDetailDegree => 'Graad';

  @override
  String get planetDetailHouse => 'Huis';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Maanhuis';

  @override
  String get planetDetailQuarter => 'Kwartier';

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
    return 'Hoe beïnvloedt $planet in $sign in $house, bij $mansion, $quarter, mijn geboortehoroscoop?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Ontdek hoe de positie van $planet je horoscoop beïnvloedt en ontvang begeleiding van The Priest';
  }

  @override
  String get overview => 'Overzicht';

  @override
  String get bottomNavHome => 'Start';

  @override
  String get bottomNavAsk => 'Vragen';

  @override
  String get bottomNavCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarSubtitle => 'Inbox voor Vedische begeleiding';

  @override
  String get calendarTabPersonalized => 'Persoonlijke kalender';

  @override
  String get calendarTabJournal => 'Dagboek';

  @override
  String get calendarWindowVeryLucky => 'Zeer gunstig uur';

  @override
  String get calendarWindowLucky => 'Gunstig uur';

  @override
  String get calendarWindowNeutral => 'Neutraal uur';

  @override
  String get calendarWindowCaution => 'Uur voor voorzichtigheid';

  @override
  String get calendarWindowBadLuck => 'Minder geschikt uur';

  @override
  String get calendarAskPriest => 'Vraag het aan The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Vraag naar je persoonlijke kalender en ontvang begeleiding van The Priest';

  @override
  String get calendarStatusSupportive => 'Ondersteunend';

  @override
  String get calendarStatusNeutral => 'Neutraal';

  @override
  String get calendarStatusCaution => 'Voorzichtigheid';

  @override
  String get calendarMonthLoadFailed =>
      'We konden de dagelijkse begeleiding voor deze maand niet laden. Probeer het opnieuw.';

  @override
  String get calendarPurposeContract => 'Contract';

  @override
  String get calendarPurposeConstruction => 'Bouw';

  @override
  String get calendarPurposeBusiness => 'Zakendoen';

  @override
  String get calendarPurposeProperty => 'Vastgoed';

  @override
  String get calendarPurposeWeddings => 'Huwelijken';

  @override
  String get calendarPurposeGrandOpening => 'Feestelijke opening';

  @override
  String get calendarPurposeLongTravel => 'Verre reis';

  @override
  String get calendarPurposeLitigation => 'Rechtszaak';

  @override
  String get calendarPurposeMedicalTreatment => 'Medische behandeling';

  @override
  String get calendarPurposeStudy => 'Studie';

  @override
  String get calendarPurposeFinance => 'Financiën';

  @override
  String get calendarPurposeOther => 'Anders';

  @override
  String get calendarMuhurtaLoadFailed =>
      'We konden je uren voor deze dag niet laden. Probeer het opnieuw.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Schakel locatie in, zodat we de uren voor jouw locatie kunnen berekenen.';

  @override
  String get calendarMuhurtaEmpty => 'Geen uren te tonen voor deze dag.';

  @override
  String get journalWriteCta => 'Schrijf in je dagboek';

  @override
  String get bottomNavChart => 'Cycli';

  @override
  String get chartTitle => 'Levenscycli';

  @override
  String get chartSubtitle => 'Verken je levenshoroscoop';

  @override
  String get chartRectificationHint =>
      'Werk je geboortetijd bij voor nauwkeurigere inzichten!';

  @override
  String get chartRectificationRequiredHint =>
      'Werk je geboortetijd bij om je Levenskaart en Levensaspecten te bekijken';

  @override
  String get chartSynastryTitle => 'Synastrie';

  @override
  String get chartSynastrySubtitle => 'Relatiehoroscoop';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Thema’s rond energie en welzijn in je horoscoop verkennen',
      'career': 'Je sterke punten en loopbaanrichting verkennen',
      'finance': 'Je omgang met geld en middelen verkennen',
      'love': 'Emotionele thema’s en relaties in je horoscoop verkennen',
      'spiritual': 'Thema’s rond betekenis en innerlijke groei verkennen',
      'other': 'Het totaalbeeld in je geboortehoroscoop verkennen',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Horoscooppatronen verbinden met je dagelijkse balans',
      'career': 'Horoscooppatronen verbinden met groeikansen op je werk',
      'finance': 'Horoscooppatronen verbinden met je financiële prioriteiten',
      'love': 'Horoscooppatronen verbinden met hoe je relaties opbouwt',
      'spiritual': 'Horoscooppatronen verbinden met je zelfontdekking',
      'other': 'De belangrijkste thema’s in je horoscoop samenbrengen',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Inzichten verzamelen over zorgen voor je welzijn',
      'career': 'Inzichten verzamelen voor je loopbaan',
      'finance': 'Inzichten verzamelen over het beheren van je middelen',
      'love': 'Inzichten verzamelen over verbinding en begrip',
      'spiritual': 'Inzichten verzamelen voor je innerlijke reis',
      'other': 'Inzichten verzamelen voor je persoonlijke duiding',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Levensaspecten';

  @override
  String get bottomNavProfile => 'Profiel';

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
      'De astrologische film kon niet worden geladen. Probeer het opnieuw.';

  @override
  String get filmChartUnavailable =>
      'Je horoscoop is nog niet beschikbaar voor Film.';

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
  String get askPriestTitle => 'Vraag het aan The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Vandaag nog $remaining van $limit over';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max tekens';
  }

  @override
  String get loadingHide => 'Laadindicator verbergen';

  @override
  String get paywallStartWithPro => 'Begin met Pro';

  @override
  String get paywallPlanWeekly => 'Wekelijks';

  @override
  String get paywallPlanMonthly => 'Maandelijks';

  @override
  String get paywallPlanAnnual => 'Jaarlijks';

  @override
  String get paywallAnnualTrial => '3 dagen gratis proberen';

  @override
  String get welcomeTitle => 'Welkom';

  @override
  String get welcomeSubtitle =>
      'Alles wat je nodig hebt, in één eenvoudige app.';

  @override
  String get welcomeGetStarted => 'Aan de slag';

  @override
  String get welcomeAlreadyHaveAccount => 'Heb je al een account?';

  @override
  String get welcomeLogIn => 'Inloggen';

  @override
  String get onboardingSkip => 'Overslaan';

  @override
  String get onboardingNext => 'Volgende';

  @override
  String get onboardingGetStarted => 'Aan de slag';

  @override
  String get onboardingSlide1Title => 'Ontmoet The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest deelt oude inzichten op een toegankelijke manier. Je hoeft niets van astrologie of de Vedische traditie te weten om de berichten te begrijpen.';

  @override
  String get onboardingSlide2Title => 'Ontdek je bestemming';

  @override
  String get onboardingSlide2Description =>
      'Volg de bewegingen in de kosmos en stem je leven, loopbaan en liefdesleven erop af';

  @override
  String get onboardingSlide3Title => 'Heilige brieven';

  @override
  String get onboardingSlide3Description =>
      'Antwoorden op maat, afgestemd op je vragen en favoriete toon.';

  @override
  String get onboardingSlide4Title => 'Vind je werkelijke geboortetijd';

  @override
  String get onboardingSlide4Description =>
      '\"Waarom lijkt astrologie niet bij mij te kloppen?\"\nMisschien klopt je geboortetijd niet. Zoek het uit!';

  @override
  String get onboardingSlide5Title =>
      'Ontdek hoe jullie levenspaden samenkomen';

  @override
  String get onboardingSlide5Description =>
      'Verken jullie kosmische klik, emotionele patronen en mogelijkheden op lange termijn.';

  @override
  String get onboardingSlide6Title => 'Kies je moment met de sterren';

  @override
  String get onboardingSlide6Description =>
      'Handel met vertrouwen op het juiste moment en benut de beste kans met Vedische begeleiding.';

  @override
  String get onboardingAstrologyAlignment => 'Astrologische afstemming';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String get onboardingProfileTitle => 'Vertel iets over jezelf';

  @override
  String get onboardingYourName => 'Je naam *';

  @override
  String get onboardingNamePlaceholder => 'Vul je naam in';

  @override
  String get onboardingGender => 'Geslacht *';

  @override
  String get onboardingGenderFemale => 'Vrouw';

  @override
  String get onboardingGenderMale => 'Man';

  @override
  String get onboardingGenderOther => 'Anders';

  @override
  String get onboardingGenderPreferNotToSay => 'Zeg ik liever niet';

  @override
  String get onboardingContinue => 'Doorgaan';

  @override
  String get onboardingCreateBirthChart => 'Maak je geboortehoroscoop';

  @override
  String get onboardingCompleteFailed =>
      'We konden je profiel niet afronden. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get onboardingConsentTitle => 'Voordat we beginnen';

  @override
  String get onboardingConsentCardTitle => 'Vedische wijsheid en begeleiding';

  @override
  String get onboardingConsentDescription =>
      'Astara biedt astrologische berekeningen en duidingen op basis van siderische astrologie.\n\nDeze inhoud is alleen bedoeld voor zelfreflectie en persoonlijke verkenning. Astrologie vervangt geen medisch, juridisch of financieel advies.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Ik begrijp hoe deze berekeningen worden gebruikt en ga akkoord met de voorwaarden voor persoonlijke spirituele begeleiding.';

  @override
  String get onboardingConsentReadOur => 'Lees onze ';

  @override
  String get onboardingTermsOfService => 'gebruiksvoorwaarden';

  @override
  String get onboardingConsentAnd => ' en ';

  @override
  String get onboardingPrivacyPolicy => 'ons privacybeleid';

  @override
  String get ahaMomentEyebrow => 'Je gratis astrologische duiding';

  @override
  String get ahaMomentTitle => 'Je eerste blik';

  @override
  String get ahaMomentQuestionPrefix => 'V:';

  @override
  String get ahaMomentEmpty =>
      'Je eerste inzichten zijn nog niet beschikbaar. Je kunt doorgaan en Astara verkennen.';

  @override
  String get ahaMomentCardTitle => 'Astrologische duiding';

  @override
  String get ahaMomentContent =>
      'Op het precieze moment van je geboorte zette de kosmische stand een krachtig spiritueel pad in gang in het huis van relaties en toewijding.\n\nDe wijsheid van The Priest luidt: \"Wat jij zoekt, zoekt ook jou, met de snelheid van het licht.\"';

  @override
  String get onboardingBirthDateTitle => 'Wanneer ben je geboren?';

  @override
  String get onboardingBirthDateCardTitle => 'Het boek van geboortedagen';

  @override
  String get onboardingAddressTitle => 'Waar ben je geboren?';

  @override
  String get onboardingAddressCityLabel => 'Geboorteplaats';

  @override
  String get onboardingAddressSearchHint => 'Zoek een plaats';

  @override
  String get onboardingAddressSelect => 'Selecteren';

  @override
  String get onboardingAddressSearchLoading => 'Zoeken...';

  @override
  String get onboardingAddressSearchEmpty => 'Geen plaatsen gevonden';

  @override
  String get onboardingAddressSearchError => 'Plaatsen laden niet gelukt';

  @override
  String get onboardingBirthTimeTitle => 'Weet je je exacte geboortetijd?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Ja, ik weet mijn geboortetijd';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Een exacte geboortetijd helpt je ascendant en nakshatra’s te berekenen en geeft toegang tot de volledige interactieve Levenskaart.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Nee, ik weet mijn geboortetijd niet';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Je kunt nu doorgaan. Zoek en bevestig later je geboortetijd in Cycli om je Levenskaart te ontgrendelen.';

  @override
  String get onboardingBirthTimePickerTitle => 'Hoe laat ben je geboren?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'STAP 1/2: VOORONDERZOEK';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Je geboortetijd beïnvloedt je ascendant (Lagna) en andere horoscoopberekeningen. Nauwkeurigere gegevens zorgen voor preciezere duidingen.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Ik weet mijn geboortetijd niet';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Je kunt nu doorgaan en je geboortetijd later verfijnen via rectificatie.';

  @override
  String get onboardingInterestsTitle => 'Wat spreekt je het meest aan?';

  @override
  String get onboardingInterestsDescription =>
      'Kies de levensgebieden waarop je je wilt richten. Deze keuzes vormen de basis voor je eerste gratis duiding.';

  @override
  String get onboardingInterestsPrompt =>
      'Dit wordt je belangrijkste thema op Start.';

  @override
  String get onboardingInterestHealth => 'Gezondheid';

  @override
  String get onboardingInterestCareer => 'Loopbaan';

  @override
  String get onboardingInterestFinance => 'Financiën';

  @override
  String get onboardingInterestSpirituality => 'Spiritualiteit';

  @override
  String get onboardingInterestLovePartnership => 'Liefde/partnerschap';

  @override
  String get onboardingInterestFamily => 'Familie';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng shui/leefstijl';

  @override
  String get onboardingReadingVoiceTitle => 'Kies de toon van je duiding';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Digitale zielsverwant';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuïtief, warm en meelevend';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Warme vriend';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Ongedwongen en ondersteunend';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Praktische coach';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Actiegericht en direct';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Traditionele Jyotishi';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Gebaseerd op traditionele Vedische duiding';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Poëtische verteller';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Verhalend, rijk en symbolisch';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Voor beginners';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Duidelijke, eenvoudige uitleg';

  @override
  String get onboardingReadingLengthTitle =>
      'Hoe uitgebreid wil je je duidingen?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Kort';

  @override
  String get onboardingReadingLengthBriefDescription => 'Snel overzicht';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Evenwichtig';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Meer achtergrond';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Praktische coach';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Actiegericht en direct';

  @override
  String get onboardingTimePickerHour => 'Uur';

  @override
  String get onboardingTimePickerMinute => 'Minuut';

  @override
  String get onboardingTimePickerPeriod => 'Dagdeel';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'januari';

  @override
  String get onboardingMonthFebruary => 'februari';

  @override
  String get onboardingMonthMarch => 'maart';

  @override
  String get onboardingMonthApril => 'april';

  @override
  String get onboardingMonthMay => 'mei';

  @override
  String get onboardingMonthJune => 'juni';

  @override
  String get onboardingMonthJuly => 'juli';

  @override
  String get onboardingMonthAugust => 'augustus';

  @override
  String get onboardingMonthSeptember => 'september';

  @override
  String get onboardingMonthOctober => 'oktober';

  @override
  String get onboardingMonthNovember => 'november';

  @override
  String get onboardingMonthDecember => 'december';

  @override
  String get onboardingDatePickerDay => 'Dag';

  @override
  String get onboardingDatePickerMonth => 'Maand';

  @override
  String get onboardingDatePickerYear => 'Jaar';

  @override
  String get loginTitle => 'Inloggen';

  @override
  String get loginSubtitle => 'Kies hoe je wilt doorgaan.';

  @override
  String get loginWelcomeSubtitle => 'Leer jezelf beter begrijpen';

  @override
  String get loginWelcomeSubtitleEmphasis => 'dan ooit tevoren';

  @override
  String get loginSignUpWithApple => 'Registreren met Apple';

  @override
  String get loginSignUpWithGoogle => 'Registreren met Google';

  @override
  String get loginSignUpWithFacebook => 'Registreren met Facebook';

  @override
  String get loginContinueWithGoogle => 'Doorgaan met Google';

  @override
  String get loginContinueWithFacebook => 'Doorgaan met Facebook';

  @override
  String get loginContinueWithApple => 'Doorgaan met Apple';

  @override
  String get loginTermsAgreement =>
      'Ik ga akkoord met de gebruiksvoorwaarden en het privacybeleid';

  @override
  String get loginTermsRequired =>
      'Ga akkoord met de voorwaarden om door te gaan';

  @override
  String get loginFailedGeneric => 'Inloggen niet gelukt. Probeer het opnieuw.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Verdiep je kosmische reis';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Krijg toegang tot diepgaande metafysische berekeningen en dagelijkse horoscopen.';

  @override
  String get proAskPriestDaily => 'Stel The Priest elke dag 8 vragen';

  @override
  String get proExplorePersonalProfiles =>
      'Bewaar in totaal 4 synastrieprofielen (1 gratis + 3 extra met Pro)';

  @override
  String get proDiscoverSynastry => 'Ontdek relatiedynamieken met Synastrie';

  @override
  String get proFreeBirthChartRectification =>
      'Verfijn je geboortehoroscoop met gratis rectificatie';

  @override
  String get lifetimeAskPriestDaily => 'Stel The Priest elke dag 10 vragen';

  @override
  String get lifetimeExploreProfiles => 'Verken tot 8 profielen';

  @override
  String get lifetimePayOnceForever =>
      'Betaal één keer. Blijf altijd ontdekken.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Ontdek diepere verbindingen met Synastrie';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Verfijn je geboortehoroscoop met gratis rectificatie';

  @override
  String get planTypeMonthly => 'Maandelijks';

  @override
  String get planTypeAnnual => 'Jaarlijks';

  @override
  String get billedMonthly => 'Maandelijks gefactureerd';

  @override
  String get billedAnnual => 'Jaarlijks gefactureerd';

  @override
  String get proAstrologer => 'Pro-astroloog';

  @override
  String startWithProTrial(int days) {
    return 'Begin met Pro ($days dagen proberen)';
  }

  @override
  String get trialCancelAnytime =>
      'Geen verplichtingen. Stop je proefperiode op elk moment via Instellingen.';

  @override
  String get continueWithFree => 'Doorgaan met Gratis';

  @override
  String get paywallTitle => 'Verdiep je kosmische reis';

  @override
  String get paywallBenefit1Title => 'Onbeperkte toegang';

  @override
  String get paywallBenefit1Description =>
      'Gebruik elke functie zonder beperkingen.';

  @override
  String get paywallBenefit2Title => 'Geen advertenties';

  @override
  String get paywallBenefit2Description => 'Geniet zonder afleiding.';

  @override
  String get paywallBenefit3Title => 'Voorrang bij ondersteuning';

  @override
  String get paywallBenefit3Description =>
      'Krijg sneller hulp wanneer je die nodig hebt.';

  @override
  String get paywallBenefit4Title => 'Eerder toegang';

  @override
  String get paywallBenefit4Description =>
      'Probeer nieuwe functies als eerste.';

  @override
  String get paywallCta => 'Abonneren';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Bespaar $amount';
  }

  @override
  String get paywallRestore => 'Herstellen';

  @override
  String get paywallPurchaseSuccess => 'Je bent er klaar voor!';

  @override
  String get paywallPurchaseFailed =>
      'Aankoop niet gelukt. Probeer het opnieuw.';

  @override
  String get paywallNoPurchases => 'Geen aankopen om te herstellen.';

  @override
  String get apiErrorNetwork => 'Geen internetverbinding.';

  @override
  String get apiErrorTimeout =>
      'Het verzoek duurde te lang. Probeer het opnieuw.';

  @override
  String get apiErrorServer => 'Er ging bij ons iets mis.';

  @override
  String get apiErrorUnauthorized => 'Log opnieuw in.';

  @override
  String get apiErrorForbidden => 'Je hebt hiervoor geen toegang.';

  @override
  String get apiErrorNotFound => 'We konden niet vinden wat je zocht.';

  @override
  String get apiErrorValidation => 'Controleer de gemarkeerde velden.';

  @override
  String get apiErrorRateLimited =>
      'Te veel verzoeken. Probeer het zo opnieuw.';

  @override
  String get apiErrorGeneric => 'Er ging iets mis.';

  @override
  String get welcomeGivingJourneyTitle => 'Begin je reis van geven';

  @override
  String get apiErrorConflict =>
      'Deze actie past niet bij de huidige status. Vernieuw en probeer het opnieuw.';

  @override
  String get apiErrorLocked =>
      'Deze actie is tijdelijk geblokkeerd. Probeer het later opnieuw.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Je sessie is beëindigd. Log opnieuw in.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Dit account wordt verwijderd. Probeer het later opnieuw.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Deze inlogmethode is al aan een ander account gekoppeld.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Deze sessie is niet meer geldig. Probeer het opnieuw.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Deze inlogmethode hoort al bij een ander account.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Je account heeft op dit moment geen toegang tot deze functie.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Je dagboek is tijdelijk geblokkeerd na te veel onjuiste pogingen. Probeer het later opnieuw.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'We konden je inlog via sociale media niet verifiëren. Log opnieuw in.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Je sessie is verlopen. Log opnieuw in.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Je sessie is niet meer beschikbaar. Log opnieuw in.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Dit sociale account is al aan een ander account gekoppeld.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Je kunt je enige inlogmethode niet verwijderen. Voeg eerst een andere toe.';

  @override
  String get apiErrorNoPurchases => 'Je hebt geen aankopen om te herstellen.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Deze betaalmethode wordt niet ondersteund.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'We konden deze aankoop niet verifiëren. Probeer het opnieuw.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Deze aankoop is niet meer actief.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Het gekochte product komt niet overeen met het gekozen abonnement.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'We konden het abonnement voor deze aankoop niet vinden.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Te veel pogingen om je aankoop te verifiëren. Probeer het later opnieuw.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'De betaaldienst is tijdelijk niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get apiErrorPaymentInvalid =>
      'We konden de betaalgegevens niet valideren.';

  @override
  String get apiErrorPaymentPending =>
      'Je aankoop wordt nog verwerkt. Probeer het zo opnieuw.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'We konden je aankoop niet activeren. Probeer het opnieuw.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Dit abonnement is al aan een ander account gekoppeld.';

  @override
  String get apiErrorAffirmationLimit =>
      'Je hebt vandaag het maximale aantal nieuwe affirmaties bereikt.';

  @override
  String get apiErrorPremiumRequired =>
      'Voor deze functie heb je een Premium-abonnement nodig.';

  @override
  String get apiErrorQuotaExceeded =>
      'Je hebt de huidige gebruikslimiet bereikt. Probeer het later opnieuw.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Je hebt je verhalenlimiet bereikt.';

  @override
  String get apiErrorResourceNotFound =>
      'Dit item is niet gevonden of niet meer beschikbaar.';

  @override
  String get apiErrorInvalidResourceState =>
      'Deze actie is niet beschikbaar bij de huidige status van het item.';

  @override
  String get apiErrorTooManyGoals => 'Je kunt maximaal 3 doelen kiezen.';

  @override
  String get apiErrorGoalTooLong => 'Dit doel is te lang. Maak het korter.';

  @override
  String get apiErrorContentTooShort => 'Vul minimaal 50 tekens in.';

  @override
  String get apiErrorStorage =>
      'We konden dit bestand niet uploaden of openen. Probeer het opnieuw.';

  @override
  String get apiErrorAiUnavailable =>
      'De duidingsdienst is tijdelijk niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get apiErrorJobDispatch =>
      'We konden dit verzoek niet starten. Probeer het opnieuw.';

  @override
  String get journalPinSetupTitle => 'Maak een nieuwe pincode';

  @override
  String get journalPinSetupDescription =>
      'Kies een pincode van 6 cijfers om je dagboek privé te houden.';

  @override
  String get journalPinConfirmTitle => 'Bevestig je pincode';

  @override
  String get journalPinConfirmDescription =>
      'Vul je pincode nogmaals in om te controleren of die klopt.';

  @override
  String get journalPinRequiredHint =>
      'Je pincode is nodig telkens als je je dagboek opent.';

  @override
  String get journalPinMismatchError =>
      'De pincodes komen niet overeen. Probeer het opnieuw.';

  @override
  String get journalPinSetupFailedError =>
      'Je pincode instellen is niet gelukt. Probeer het opnieuw.';

  @override
  String get journalPinDeleteSemantics => 'Cijfer verwijderen';

  @override
  String get journalEnterPinTitle => 'Vul je pincode in';

  @override
  String get journalEnterPinDescription =>
      'Vul je pincode in om je dagboek te openen';

  @override
  String get journalSecureLedgerTitle => 'Dagboekbeveiliging';

  @override
  String get journalProtectedTitle => 'Je dagboek is beveiligd';

  @override
  String get journalProtectedDescription =>
      'Je pincode is aangemaakt. Je persoonlijke gedachten zijn nu beveiligd.';

  @override
  String get journalProtectedCta => 'Dagboek bekijken';

  @override
  String get journalLockedAppBarTitle => 'Toegang opgeschort';

  @override
  String get journalLockedTitle => 'Dagboek geblokkeerd';

  @override
  String get journalLockedCountdownLabel =>
      'Te veel onjuiste pogingen. Wacht nog:';

  @override
  String get journalLockedDescription =>
      'Voor je veiligheid is de toegang tot je dagboek tijdelijk geblokkeerd.';

  @override
  String get journalLockedBackHome => 'Terug naar Start';

  @override
  String get journalForgotPin => 'Pincode vergeten?';

  @override
  String get journalResetPinAppBarTitle => 'Dagboekpincode opnieuw instellen';

  @override
  String get journalResetPinTitle => 'Stel je pincode opnieuw in';

  @override
  String get journalResetPinDescription =>
      'Log opnieuw in om een nieuwe pincode te maken. Je huidige pincode wordt vervangen.';

  @override
  String get journalResetPinWarning =>
      'Voor je privacy kan je oude pincode niet worden hersteld zodra deze is vervangen.';

  @override
  String get journalPinWrongError => 'Onjuiste pincode. Probeer het opnieuw.';

  @override
  String get journalReauthAccountMismatchError =>
      'Deze inlog hoort bij een ander account. Log in met het account waarvan je het dagboek wilt openen.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $countString pogingen',
      one: 'Nog 1 poging',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Laat The Priest je dagboek lezen';

  @override
  String get journalAiOptinSubtitle => 'Stemt duidingen af op wat je schrijft.';

  @override
  String get journalAiOptinConsentTitle => 'Mag The Priest je dagboek lezen?';

  @override
  String get journalAiOptinConsentDescription =>
      'Mag The Priest je dagboek lezen om je duidingen persoonlijker te maken? Je kunt dit op elk moment uitschakelen.';

  @override
  String get journalAiOptinConsentAccept => 'Toestaan';

  @override
  String get journalAiOptinConsentDecline => 'Niet nu';

  @override
  String get journalChangePinTitle => 'Dagboekpincode wijzigen';

  @override
  String get journalChangePinCurrentStep => 'Vul je huidige pincode in';

  @override
  String get journalChangePinCurrentDescription =>
      'Bevestig dat jij het bent voordat je een nieuwe pincode kiest.';

  @override
  String get journalChangePinUpdatedTitle => 'Dagboekpincode bijgewerkt';

  @override
  String get journalChangePinUpdatedDescription =>
      'Je dagboek is nu beveiligd met je nieuwe pincode.';

  @override
  String get journalChangePinUpdatedCta => 'Klaar';

  @override
  String get journalChangePinMismatchError =>
      'Deze pincodes komen niet overeen. Vul de nieuwe pincode nogmaals in.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Je huidige pincode is onjuist.';

  @override
  String get journalChangePinSuccess => 'Je dagboekpincode is gewijzigd.';

  @override
  String get journalChangePinForgotCta => 'Pincode vergeten?';

  @override
  String get journalReauthExpiredError =>
      'Het bevestigen van deze inlog duurde te lang. Log opnieuw in om je pincode opnieuw in te stellen.';

  @override
  String get journalEmptyTitle => 'Je dagboek wacht op je.';

  @override
  String get journalEmptyDescription =>
      'Leg je gedachten, emoties, dromen of overpeinzingen vast. Elk bericht wordt deel van je persoonlijke reis.';

  @override
  String get journalEmptyCta => 'Schrijf je eerste dagboekbericht';

  @override
  String get journalCalendarDayEmpty => 'Geen berichten op deze dag.';

  @override
  String get journalLockedPromptMessage =>
      'Vul je pincode in om deze functie te gebruiken.';

  @override
  String get journalLockedPromptCta => 'Pincode invullen';

  @override
  String get journalLoadFailedMessage => 'We konden je dagboek niet laden.';

  @override
  String get journalRetryCta => 'Opnieuw proberen';

  @override
  String get journalCalendarWeekdaySu => 'zo';

  @override
  String get journalCalendarWeekdayMo => 'ma';

  @override
  String get journalCalendarWeekdayTu => 'di';

  @override
  String get journalCalendarWeekdayWe => 'wo';

  @override
  String get journalCalendarWeekdayTh => 'do';

  @override
  String get journalCalendarWeekdayFr => 'vr';

  @override
  String get journalCalendarWeekdaySa => 'za';

  @override
  String get journalCalendarDayEntriesEmpty => 'Geen berichten voor deze dag.';

  @override
  String get journalComposeWriteTitle => 'In dagboek schrijven';

  @override
  String get journalComposeEditTitle => 'Dagboek bewerken';

  @override
  String get journalComposeSave => 'Opslaan';

  @override
  String get journalComposeTitlePlaceholder => 'Titel';

  @override
  String get journalComposeBodyPlaceholder => 'Schrijf wat je bezighoudt...';

  @override
  String get journalDetailTitle => 'Dagboek bekijken';

  @override
  String get journalDetailEditCta => 'Dagboek bewerken';

  @override
  String get journalDeleteConfirmTitle => 'Bericht verwijderen?';

  @override
  String get journalDeleteConfirmDescription =>
      'Dit bericht wordt definitief uit je dagboek verwijderd. Je kunt dit niet ongedaan maken.';

  @override
  String get journalDeleteConfirmCancelCta => 'Annuleren';

  @override
  String get journalDeleteConfirmCta => 'Verwijderen';

  @override
  String get journalSaveConfirmTitle => 'Dagboek opgeslagen';

  @override
  String get journalSaveConfirmDescription =>
      'Je gedachten staan klaar als je ze nog eens wilt teruglezen.';

  @override
  String get journalSaveConfirmSaveCta => 'Dagboek bekijken';

  @override
  String get journalSaveConfirmDiscardCta => 'Terug naar de lijst';

  @override
  String get journalCancelTitle => 'Dit dagboekbericht weggooien?';

  @override
  String get journalCancelDescription =>
      'Als je dit bericht weggooit, gaan je niet-opgeslagen wijzigingen verloren.';

  @override
  String get journalCancelKeepWritingCta => 'Verder schrijven';

  @override
  String get journalCancelDiscardCta => 'Bericht weggooien';

  @override
  String get journalSaveSuccessMessage => 'Je dagboek is opgeslagen.';

  @override
  String get journalBodyCannotBeEmpty =>
      'De tekst van je dagboekbericht mag niet leeg zijn.';

  @override
  String get journalTitleCannotBeEmpty =>
      'De titel van je dagboekbericht mag niet leeg zijn.';

  @override
  String get deleteJournalLabel => 'Dagboek verwijderen';

  @override
  String get conversationAskTitle => 'Vraag het aan The Priest';

  @override
  String get conversationAskDescription =>
      'Deel wat je bezighoudt. The Priest bekijkt je horoscoop voor inzicht en begeleiding.';

  @override
  String get conversationAskPlaceholder => 'Stel je vraag...';

  @override
  String get conversationAskQuotaExhausted =>
      'Je hebt al je vragen voor vandaag gebruikt. Kom morgen terug.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Je hebt vandaag al je vragen aan The Priest gebruikt';

  @override
  String get conversationAskQuotaUpgrade =>
      'Upgrade naar Astara Pro om met The Priest te praten en begeleiding op maat te ontvangen.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Vandaag nog $remaining/$total vragen over';
  }

  @override
  String get conversationAskSuggestions => 'Weet je niet wat je wilt vragen?';

  @override
  String get conversationAskSendSemantics => 'Vraag versturen';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Geschiedenis, ongelezen antwoord';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Kan ik vandaag beter een bericht sturen of afspreken om mijn doel te bereiken?';

  @override
  String get conversationGuideTravelOrSave =>
      'Kan ik binnenkort beter reizen of geld sparen?';

  @override
  String get conversationGuideExReturn => 'Zou mijn ex terug kunnen komen?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Geschiedenis';

  @override
  String get conversationQuestionsTitle => 'Vraag';

  @override
  String get askLetterListTitle => 'Je brieven';

  @override
  String get askLetterListSubtitle => 'Inbox voor Vedische begeleiding';

  @override
  String get askLetterListToday => 'Vandaag';

  @override
  String get askLetterListYesterday => 'Gisteren';

  @override
  String get askLetterListEmpty => 'Je brieven verschijnen hier.';

  @override
  String get askLetterListComposeSemantics => 'Vraag het aan The Priest';

  @override
  String get conversationListEmptyTitle => 'Je brievenbus is nog leeg.';

  @override
  String get conversationListEmptyDescription =>
      'Stuur je eerste vraag om een antwoord van The Priest te ontvangen.';

  @override
  String get conversationListStartAsking => 'Begin met vragen';

  @override
  String get conversationSuggestionTopicGeneral => 'Algemeen';

  @override
  String get conversationSuggestionTopicSelf => 'Jezelf';

  @override
  String get conversationSuggestionTopicLove => 'Liefde';

  @override
  String get conversationSuggestionTopicSocial => 'Sociaal';

  @override
  String get conversationSuggestionTopicWork => 'Werk';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Welke onverwachte wendingen kan mijn week nemen en hoe kan ik me erop voorbereiden?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Ik heb vandaag iets belangrijks te doen. Welke energie werkt in mijn voordeel?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Hoe kan ik mijn week plannen om mijn beste dagen goed te benutten?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Waar kan ik me op richten om morgen goed te laten verlopen?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Welk thema speelt deze week en waar kan ik mijn aandacht op richten?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Waar liggen mijn keerpunten in de rest van dit jaar?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Ik sta voor een grote levenskeuze. Wanneer kan ik er het helderst over nadenken?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Ik heb zin om er even tussenuit te gaan. Welk deel van het jaar is het beste voor een reis?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Ik denk aan een nieuwe start in een andere stad. Is dit het juiste moment?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Waar moet ik over nadenken voordat ik me vestig in een eigen huis?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Ik overweeg een grote aankoop. Zal ik die nu doen of nog even wachten?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Ik wil mijn uiterlijk veranderen. Is dit een goed moment?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Welke fase van mijn leven biedt de meeste groei en voldoening?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Ik beland steeds in dezelfde situatie. Welk patroon moet ik doorbreken?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Ik maak een moeilijke tijd door. Wat kan me helpen er weer uit te komen?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Er verandert nu zoveel in mijn leven. Wat kan me houvast geven?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Het gaat goed met me. Hoe kan ik deze fijne periode koesteren?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Een droom van vannacht blijft me bezighouden. Welke boodschap kan erin zitten?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Welke kleine rituelen of gelukssymbolen kunnen me deze week energie geven?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Wat vraagt dit jaar me te leren?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Wie ben ik in de kern, los van de rollen die ik elke dag vervul?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Welke aangeboren talenten benut ik te weinig en welke gewoonten houden me tegen?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Wat helpt me meer op mezelf te vertrouwen en stevig te staan voor wie ik ben?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Sommige kanten van mezelf vind ik moeilijk te accepteren. Hoe kan ik daar vrede mee sluiten?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Op welk levensgebied ben ik klaar voor een volgende stap in mijn groei?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Wat maakt me echt blij en hoe kan ik daar meer ruimte voor maken?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Ik denk vaak te lang na over mijn keuzes. Hoe kan ik makkelijker beslissen?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Hoe herken ik het verschil tussen mijn intuïtie en mijn angsten?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Welke rustige oefening zou mijn hoofd het meest tot rust brengen?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Op welk moment van de dag voel ik me van nature het meest in balans?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Mijn stemming schommelt sterk. Wat helpt me dagelijks in evenwicht te blijven?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Ik heb minder energie om dingen aan te pakken. Hoe vind ik mijn motivatie terug?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Alles wat ik moet regelen voelt zwaar. Hoe kan ik de last verlichten?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Ik ben de laatste tijd mijn richting kwijt. Welke kleine stap kan me helpen die terug te vinden?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Wat is voor mij de gezondste manier om na een gespannen dag te ontspannen?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Welke dagelijkse routine helpt me me op mijn best te voelen?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Waar draait mijn relatie met geld diep vanbinnen om?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Wat zegt mijn geboortehoroscoop over mijn emotionele behoeften?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Hoe kan ik milder voor mezelf zijn als ik fouten maak?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Welke vormen van zelfzorg passen het beste bij mijn horoscoop?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'In welke levensfase sta ik het meest open voor diepe liefde?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Komt er de komende maanden liefde op mijn pad?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Wat staat mijn hart de komende twaalf maanden te wachten?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Wat houdt me misschien tegen om de juiste persoon te vinden?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Kan iemand in mijn omgeving gevoelens voor me hebben die ik nog niet heb opgemerkt?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Ik heb net iemand ontmoet die me boeit. Is het de moeite waard dit te verkennen?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Zou mijn toekomstige partner al in mijn omgeving kunnen zijn?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Ik houd mijn gevoelens voor iemand al een tijd voor me. Hoe kan ik me uitspreken?';

  @override
  String get conversationSuggestionLoveDate =>
      'Wat voor date helpt me een echte klik te vinden?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Welke eigenschappen kan ik zoeken in een levenspartner?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Waar klikken mijn partner en ik vanzelf en waar botsen we?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Hoe kunnen we dichter bij elkaar komen en samen iets diepgaanders opbouwen?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Welke gewoonten kunnen mijn relatie ongemerkt schaden?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Willen mijn partner en ik dezelfde toekomst?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Het voelt de laatste tijd anders tussen ons. Hoe kan ik weer contact maken met mijn partner?';

  @override
  String get conversationSuggestionLovePushPull =>
      'We lijken afwisselend hecht en afstandelijk. Wat zit er achter dit aantrekken en afstoten?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Zijn we klaar om samen te wonen?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Wanneer zou een huwelijk op mijn pad kunnen komen?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Wat kan mijn vorige relatie me leren over wat ik nodig heb in de liefde?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Ik heb nog verdriet om een relatiebreuk. Wat helpt me te herstellen?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Welke relaties geven me energie en welke putten me uit?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Ik voel me vaak teleurgesteld door anderen. Zijn mijn verwachtingen realistisch?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Hoe zien anderen me als ze me voor het eerst ontmoeten?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Ik ben uitgenodigd voor een bijeenkomst. Is het de moeite waard om te gaan?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Hoe kan ik geldzaken met vrienden regelen zonder de vriendschap te schaden?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Ik heb steun nodig, maar vind het moeilijk om die te vragen. Hoe kan ik dat aanpakken?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Mijn familie heeft plannen voor me die niet bij me passen. Hoe vertel ik over mijn eigen pad?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Hoe kan ik makkelijker nieuwe vrienden maken?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Met wat voor mensen pas ik het beste als vrienden?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Hoe kan ik een betere vriend zijn voor de mensen om wie ik geef?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Een goede vriend en ik hebben ruzie gehad. Hoe kunnen we het goedmaken?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Hoe kan ik mijn band met mijn familie verbeteren?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Hoe kan ik omgaan met spanningen met familie of schoonfamilie?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Hoe kan ik grenzen stellen zonder de mensen van wie ik houd te kwetsen?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Waarom voel ik me soms eenzaam, zelfs als er mensen om me heen zijn?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Hoe kan ik mijn gedachten en gevoelens duidelijker aan anderen overbrengen?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Iemand blijft interesse in me tonen, maar ik voel niet hetzelfde. Hoe wijs ik diegene vriendelijk af?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Is dit een goed moment om me aan te sluiten bij een nieuwe gemeenschap, club of groep?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Wanneer is een goed moment voor een familiebijeenkomst of reünie met oude vrienden?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Hoe kan ik iets terugdoen voor de mensen en de gemeenschap om me heen?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Wat kan ik dit jaar doen om verder te komen in mijn loopbaan?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Is dit een goed moment om salarisverhoging te vragen?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Mijn huidige functie boeit me niet meer. Wat voor werk zou betekenisvol voelen?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Ik twijfel of ik bij mijn baan moet blijven of weggaan. Wat moet ik afwegen?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Hoe kan ik mijn volgende zoektocht naar een baan soepel laten verlopen?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Hoe kan ik een betere werkrelatie met mijn leidinggevende opbouwen?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Ik heb een zwaardere functie aangeboden gekregen, maar maak me zorgen over de reactie van mijn team. Hoe pak ik dit aan?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Wat voor leider ben ik van nature en hoe haal ik het beste in mijn team naar boven?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Hoe zorg ik dat mijn ideeën op het werk gehoord worden?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Welke richting gaat mijn loopbaan dit jaar op?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Wat voor werk past bij mijn aangeboren talenten?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Heb ik het in me om voor mezelf te beginnen?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Ik heb een idee voor een bedrijf. Is dit het juiste moment om te starten?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Waar moet ik goed over nadenken voordat ik met een bekende ga ondernemen?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Mijn bedrijf zit in een rustige periode. Wat kan helpen om weer op te veren?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Zou opnieuw studeren mijn loopbaan de impuls geven die ik zoek?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Hoe kan ik studeren op een manier die bij mijn manier van denken past?';

  @override
  String get conversationSuggestionWorkExam =>
      'Er komt een belangrijke toets aan. Hoe blijf ik rustig en presteer ik zo goed mogelijk?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Welke stappen helpen me meer financiële zekerheid te voelen?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Ik heb wat geld opzijgezet. Hoe kan ik het laten groeien?';

  @override
  String get conversationComposeDescription =>
      'Deel wat je bezighoudt. The Priest gebruikt je horoscoop om context en begeleiding te bieden.';

  @override
  String get conversationComposePlaceholder => 'Vul je vraag in...';

  @override
  String get conversationComposeQuoteLabel => 'Een vraag aan The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Citaat verwijderen';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Geciteerd: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Gesprekken laden niet gelukt.';

  @override
  String get conversationListErrorDescription =>
      'Controleer je verbinding en probeer het opnieuw.';

  @override
  String get conversationListRetry => 'Opnieuw proberen';

  @override
  String get conversationComposeLocationUnavailable =>
      'We konden je huidige locatie niet bepalen. Schakel locatietoegang in en probeer het opnieuw.';

  @override
  String get conversationDetailYourLabel => 'Jij';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest leest';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Je horoscoop bekijken voor context en begeleiding';

  @override
  String get conversationWaitingReviewingShared =>
      'Nader kijken naar wat je hebt gedeeld';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Verkennen wat belangrijk voor je is';

  @override
  String get conversationWaitingConnectingInformation =>
      'De door jou verstrekte informatie samenbrengen';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Je vraag vanuit verschillende kanten bekijken';

  @override
  String get conversationWaitingGatheringHighlights =>
      'De belangrijkste punten samenbrengen';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Een antwoord voor je voorbereiden';

  @override
  String get conversationWaitingReadingChart => 'Je geboortehoroscoop lezen';

  @override
  String get conversationWaitingQuestionInChart =>
      'Je vraag bekijken in de context van je horoscoop';

  @override
  String get conversationWaitingConnectingChartElements =>
      'De elementen in je geboortehoroscoop verbinden';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Relevante verbanden zoeken in je horoscoop';

  @override
  String get conversationWaitingExploringChartThemes =>
      'De opvallende thema’s in je geboortehoroscoop verkennen';

  @override
  String get conversationWaitingChartAndInterest =>
      'Je horoscoop verbinden met wat belangrijk voor je is';

  @override
  String get conversationWaitingChartPerspectives =>
      'Meer invalshoeken zoeken in je geboortehoroscoop';

  @override
  String get conversationWaitingChartConsiderations =>
      'In je horoscoop zoeken naar punten om bij stil te staan';

  @override
  String get conversationWaitingDistillingUseful =>
      'Naar voren halen wat nuttig voor je kan zijn';

  @override
  String get conversationWaitingConnectingContext =>
      'Inzichten verbinden met je situatie';

  @override
  String get conversationWaitingClearExplanation =>
      'Een duidelijke en toegankelijke uitleg voorbereiden';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Inzichten en suggesties voor je samenbrengen';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Suggesties overwegen die passen bij wat je hebt gedeeld';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'De belangrijkste punten voor je antwoord ordenen';

  @override
  String get conversationDetailIncomplete => 'Onvolledig antwoord';

  @override
  String get conversationDetailGenerationFailed =>
      'Het antwoord kon niet worden gemaakt.';

  @override
  String get conversationDetailRetryGeneration => 'Opnieuw vragen';

  @override
  String get conversationDetailReconnecting => 'Opnieuw verbinden...';

  @override
  String get conversationDetailOffline =>
      'Je bekijkt opgeslagen berichten. Maak opnieuw verbinding om het nieuwste antwoord te laden.';

  @override
  String get conversationDetailLoadingOlder => 'Oudere berichten laden';

  @override
  String get conversationDetailRetryOlder => 'Opnieuw proberen';

  @override
  String get conversationDetailJumpToLatest => 'Naar het nieuwste bericht';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Dit gesprek laden is niet gelukt.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Controleer je verbinding en probeer het opnieuw.';

  @override
  String get conversationDetailRetry => 'Opnieuw proberen';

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
  String get settingsAstrologySystemTitle => 'Astrologisch systeem';

  @override
  String get settingsNotificationsTitle => 'Meldingen';

  @override
  String get settingsNotificationsStatusChecking => 'Controleren…';

  @override
  String get settingsNotificationsStatusEnabled => 'Ingeschakeld';

  @override
  String get settingsNotificationsStatusProvisional => 'Voorlopig';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Niet ingesteld';

  @override
  String get settingsNotificationsStatusDisabled => 'Uitgeschakeld';

  @override
  String get settingsNotificationsStatusUnavailable => 'Niet beschikbaar';

  @override
  String get westernDescription =>
      'Siderische astrologie in een modern, westers perspectief. Gericht op persoonlijkheid, emotionele diepgang, relaties en de wisselwerking tussen planeten';

  @override
  String get westernSystemName => 'Siderische astrologie';

  @override
  String get vedicDescription =>
      'Vedische astrologie (Jyotish), gericht op nakshatra’s, dasha’s, levenscycli en de timing van belangrijke thema’s';

  @override
  String get settingsReadingVoiceTitle => 'Toon van de duiding';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Poëtische verteller';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Kies het archetype dat je kosmische duiding begeleidt';

  @override
  String get settingsReadingDepthTitle => 'Diepgang van de duiding';

  @override
  String get settingsReadingDepthBalanced => 'Evenwichtig';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Kies hoe uitgebreid de spirituele duiding van je Levenskaart wordt';

  @override
  String get settingsJournalSecurityPinTitle =>
      'Pincode voor dagboekbeveiliging';

  @override
  String get settingsJournalSecurityPinCreate => 'Pincode maken';

  @override
  String get settingsJournalSecurityPinChange => 'Pincode wijzigen';

  @override
  String get settingsSubscriptionWalletSectionTitle =>
      'ABONNEMENT EN PORTEFEUILLE';

  @override
  String get settingsCurrentSubscriptionTitle => 'Huidig abonnement';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratis (actief)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (actief)';

  @override
  String get settingsRestorePurchasesTitle => 'Aankopen herstellen';

  @override
  String get settingsLegalsSectionTitle => 'JURIDISCH';

  @override
  String get settingsTermsAndConditionsTitle => 'Algemene voorwaarden';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacybeleid';

  @override
  String get settingsLogoutTitle => 'Uitloggen';

  @override
  String get settingsDeleteAccountTitle => 'Account verwijderen';

  @override
  String get settingsLanguageTitle => 'Taal';

  @override
  String get settingsLanguageOptionEnglish => 'Engels';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamees';

  @override
  String get somethingWentWrong => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get updateSuccess => 'Bijgewerkt.';

  @override
  String get logoutConfirmTitle => 'Wil je even weg?';

  @override
  String get logoutConfirmDescription =>
      'Je kunt op elk moment weer inloggen. Je dagboek, duidingen en persoonlijke reis blijven bewaard.';

  @override
  String get logoutConfirmStay => 'Blijven';

  @override
  String get deleteAccountConfirmTitle => 'Je account verwijderen?';

  @override
  String get deleteAccountConfirmDescription =>
      'Je account wordt nu gedeactiveerd en na 30 dagen definitief verwijderd. Log vóór die tijd in en bevestig heractivering om de verwijdering te annuleren. Na 30 dagen verlies je:';

  @override
  String get deleteAccountJournalData =>
      'Alle persoonlijke dagboekberichten en notities';

  @override
  String get deleteAccountAskHistory =>
      'Je volledige geschiedenis van astrologische vragen';

  @override
  String get deleteAccountSubscriptionData => 'Abonnementsgegevens';

  @override
  String get deleteAccountPermanently => 'Account over 30 dagen verwijderen';

  @override
  String get reactivateAccountTitle => 'Je account heractiveren?';

  @override
  String get reactivateAccountDescription =>
      'Je account staat gepland voor verwijdering. Als je doorgaat, wordt het hersteld, wordt het verwijderverzoek geannuleerd en stopt de termijn van 30 dagen. Je dagboek en duidingen blijven beschikbaar.';

  @override
  String get reactivateAccountConfirm => 'Heractiveren en inloggen';

  @override
  String get reactivateAccountCancel => 'Verwijdering laten doorgaan';

  @override
  String get commonCancel => 'Annuleren';

  @override
  String get deleteAccountSuccess =>
      'Je account is gedeactiveerd en wordt over 30 dagen verwijderd.';

  @override
  String get logoutSuccess => 'Je bent uitgelogd.';

  @override
  String get conversationLocationPermissionTitle =>
      'Sta locatie toe om The Priest iets te vragen';

  @override
  String get conversationLocationPermissionDescription =>
      'Je locatie helpt The Priest begeleiding te geven voor de plek waar je bent. Je vraag en de beschrijving blijven hier bewaard en worden pas verstuurd zodra je locatietoegang toestaat.';

  @override
  String get conversationLocationPermissionAction => 'Locatie toestaan';

  @override
  String get conversationLocationSettingsDescription =>
      'Locatietoegang voor Astara staat uit. Schakel dit in via Instellingen en kom terug om door te gaan. Je vraag en de beschrijving blijven hier staan totdat je toegang toestaat.';

  @override
  String get onboardingLocationTitle => 'Voordat we beginnen';

  @override
  String get onboardingLocationDescription =>
      'We kunnen af en toe om je locatie vragen om je duidingen nauwkeuriger te maken. We delen of verkopen je locatie nooit aan derden.';

  @override
  String get onboardingLocationAllow => 'Toestaan';

  @override
  String get onboardingLocationSkip => 'Nu overslaan';

  @override
  String get locationPermissionSettingsTitle => 'Schakel locatietoegang in';

  @override
  String get locationPermissionSettingsDescription =>
      'Locatie staat uit voor Astara. Schakel dit in via Instellingen, zodat je duidingen rekening houden met waar je bent.';

  @override
  String get locationPermissionSettingsOpenAction => 'Instellingen openen';

  @override
  String get locationPermissionSettingsDismiss => 'Niet nu';

  @override
  String get notificationPermissionSettingsTitle => 'Schakel meldingen in';

  @override
  String get notificationPermissionSettingsDescription =>
      'Meldingen staan uit voor Astara. Schakel ze in via Instellingen om op de hoogte te blijven.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Instellingen openen';

  @override
  String get rectificationScreenTitle => 'Rectificatie van je geboortetijd';

  @override
  String get rectificationIntroParagraph1 =>
      'Een nauwkeurige geboortetijd helpt de precisie van je geboortehoroscoop en Levenskaart te verbeteren.';

  @override
  String get rectificationIntroParagraph2 =>
      'Onze AI vergelijkt belangrijke gebeurtenissen uit je verleden om de geboortetijd te schatten die het beste bij de beschikbare informatie past.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Je eerste rectificatie is helemaal gratis.';

  @override
  String get rectificationIntroStartButton => 'Starten';

  @override
  String get rectificationScreeningStepLabel => 'STAP 1/2: VOORONDERZOEK';

  @override
  String get rectificationScreeningTitle => 'Weet je je geboortetijd?';

  @override
  String get rectificationScreeningSubtitle =>
      'Deze informatie helpt AI de juiste richting voor de analyse te bepalen.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Ik weet alleen een tijdsbereik';

  @override
  String get rectificationScreeningRangeFromLabel => 'Van';

  @override
  String get rectificationScreeningRangeToLabel => 'Tot';

  @override
  String get rectificationScreeningRangeError =>
      'Het tijdsbereik moet langer dan 0 en maximaal 4 uur zijn.';

  @override
  String get rectificationScreeningNoteAdd => 'Notitie toevoegen';

  @override
  String get rectificationScreeningNoteHide => 'Notitie verbergen';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Bijv.: Mijn moeder zei dat ik rond lunchtijd ben geboren, ongeveer tussen 11.00 en 13.00 uur.';

  @override
  String get rectificationScreeningContinueButton => 'Doorgaan';

  @override
  String get rectificationQaStepLabel => 'STAP 2/2: INFORMATIE';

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
  String get rectificationQaPriestSubtitle => 'Je geboortehoroscoop analyseren';

  @override
  String get rectificationQaComposerPlaceholder => 'Vul je antwoord in...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest leest je horoscoop';

  @override
  String get rectificationQaQuotaExhausted =>
      'Je hebt je rectificatie voor deze maand gebruikt. Kom volgende maand terug om je geboortetijd verder te verfijnen.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Je hebt de gratis rectificatie voor dit account al gebruikt. Upgrade naar Pro om je geboortetijd opnieuw te verfijnen.';

  @override
  String get rectificationQaResultLabel => 'Voorlopig resultaat';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendant / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Toepassen';

  @override
  String get rectificationQaResultSkipButton => 'Overslaan';

  @override
  String get rectificationApplySheetTimeLabel => 'Gekozen geboortetijd';

  @override
  String get rectificationApplySheetWarning =>
      'Je kunt je gekozen tijd binnen 2 dagen wijzigen. Daarna wordt je horoscoop vergrendeld en moet je een nieuwe rectificatie starten om de tijd te verfijnen.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 dagen';

  @override
  String get rectificationApplySheetConfirmButton => 'Bevestigen en toepassen';

  @override
  String get rectificationApplySheetBackButton => 'Terug';

  @override
  String get rectificationApplyToastSuccess =>
      'Levenskaart ontgrendeld! Je hebt 2 dagen om gratis een andere optie te kiezen.';

  @override
  String get rectificationSwapCountdownLabel =>
      'Resterende tijd om te wijzigen';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days d';
  }

  @override
  String get rectificationSwapExplanation =>
      'Je kunt nog binnen de gratis termijn van 2 dagen wisselen. Kies hieronder een andere optie als je de tijd verder wilt aanpassen:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% betrouwbaarheid';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Nieuwe optie toepassen';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'Of wil je opnieuw beginnen?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Opnieuw rectificeren';

  @override
  String get currentSubscriptionTitle => 'Je abonnement';

  @override
  String get currentSubscriptionSubtitle =>
      'Beheer je abonnement en bekijk wat erbij hoort';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro maandelijks';

  @override
  String get currentSubscriptionPlanYearly => 'Pro jaarlijks';

  @override
  String get currentSubscriptionStatusActive => 'ACTIEF';

  @override
  String get currentSubscriptionStatusGracePeriod => 'RESPIJTTERMIJN';

  @override
  String get currentSubscriptionStatusBillingRetry => 'NIEUWE BETAALPOGING';

  @override
  String get currentSubscriptionStatusExpired => 'VERLOPEN';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Volgende verlenging: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Verloopt op: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ maand';

  @override
  String get currentSubscriptionPerYear => '/ jaar';

  @override
  String get currentSubscriptionThanks =>
      'Je Pro-toegang is volledig actief. Bedankt dat je deel uitmaakt van Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'INBEGREPEN PRO-FUNCTIES';

  @override
  String get currentSubscriptionPurchased =>
      'Je hebt Pro. Alle premiumfuncties zijn ontgrendeld.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Onbeperkte Jyotishi-audioduidingen';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Diepgaande duidingen van je geboortehoroscoop';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Voorrang bij ondersteuning en begeleiding door astrologen';

  @override
  String get vedicProAdFreeEnvironment => 'Zonder advertenties';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Versleutelde offline dagboekback-up en synchronisatie';

  @override
  String get journalSignInToReset => 'Inloggen om opnieuw in te stellen';

  @override
  String get journalResetSuccessTitle => 'Je pincode is opnieuw ingesteld';

  @override
  String get journalResetSuccessDescription =>
      'Je nieuwe pincode is klaar. Je kunt er nu je dagboek mee openen.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Je dagboekpincode is bijgewerkt. Gebruik je nieuwe pincode als je je dagboek de volgende keer opent.';

  @override
  String get journalBackToSettings => 'Terug naar Instellingen';

  @override
  String get userNotAuthenticated => 'Gebruiker niet geverifieerd';

  @override
  String get commonSendFailedRetry => 'Versturen niet gelukt, probeer opnieuw';

  @override
  String get commonSending => 'Versturen';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur',
      one: '1 uur',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Herstel je kosmische toegang';

  @override
  String get recoverCosmicAccessDescription =>
      'Heb je Pro al gekocht met dit App Store-account of op een eerder apparaat? Tik hieronder om je aankopen te herstellen en te verifiëren.';

  @override
  String get synastryWindowOneYear => 'Komend jaar';

  @override
  String get synastryWindowThreeYears => '± 3 jaar';

  @override
  String get synastryWindowSevenYears => 'Komende 7 jaar';

  @override
  String get synastryEmptyProfiles =>
      'Voeg een partner toe om te ontdekken hoe jullie bij elkaar passen.';

  @override
  String get synastryAddProfile => 'Partner toevoegen';

  @override
  String get synastryIntentLabel => 'Doel van de relatie';

  @override
  String get synastryIntentLove => 'Liefde';

  @override
  String get synastryIntentFriendship => 'Vriendschap';

  @override
  String get synastryIntentPartnership => 'Partnerschap';

  @override
  String get synastrySubmit => 'Verken jullie overeenkomsten';

  @override
  String synastryRemaining(int count) {
    return 'Resterende duidingen: $count';
  }

  @override
  String get synastryScreenTitle => 'Horoscopen vergelijken';

  @override
  String get synastryScreenSubtitle =>
      'Vergelijk twee geboortehoroscopen volgens de principes van Kundli Milan om te ontdekken op welke manieren jullie bij elkaar passen.';

  @override
  String get synastryOwnChartLabel => 'Jouw horoscoop';

  @override
  String get synastryPartnerChartLabel => 'Horoscoop van de ander';

  @override
  String get synastryAddChartAction => 'Toevoegen';

  @override
  String get synastryFeatureCompatibilityPoints => 'Compatibiliteitspunten';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Planeetconjuncties';

  @override
  String get synastryFeatureKarmicBonding =>
      'Aanwijzingen voor spirituele en karmische verbondenheid';

  @override
  String get synastryFeatureSealedRemedies =>
      'Verzegelde astrologische remedies van The Priest';

  @override
  String get synastryHistoryTitle => 'Partners die je hebt bekeken';

  @override
  String synastryProfileCapFree(int count) {
    return 'Je hebt de limiet van $count profielen bereikt (Gratis).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Upgraden naar Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Je hebt de limiet van $count profielen bereikt (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'Laden';

  @override
  String get synastryBirthDateHint => 'DD / MM / JJJJ';

  @override
  String get synastryBirthTimeHint => 'UU : MM';

  @override
  String get synastryWindowLabel => 'Periode van de duiding';

  @override
  String get synastrySheetTitle => 'Voeg een nieuwe persoon toe';

  @override
  String get synastrySheetSubtitle =>
      'Vul de geboortegegevens nauwkeurig in voor precieze Ashtakoota-berekeningen van jullie compatibiliteit.';

  @override
  String get synastryBirthDateLabel => 'Geboortedatum';

  @override
  String get synastryBirthTimeLabel => 'Geboortetijd';

  @override
  String get synastrySaveProfile => 'Partner opslaan';

  @override
  String get synastryPendingTitle => 'Compatibiliteit analyseren...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest leest de gegevens en legt verbanden om een persoonlijke duiding voor je te maken. Dit kan een paar minuten duren!';

  @override
  String get synastryPendingPreparationTitle => 'De gegevens verzamelen';

  @override
  String get synastryPendingPreparationDescription =>
      'Jullie compatibiliteitsgegevens vergelijken';

  @override
  String get synastryPendingPreparationDescription2 =>
      'De gegevens van jullie beiden ordenen';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Beide horoscopen samenbrengen';

  @override
  String get synastryPendingPreparationDescription4 =>
      'De gegevens voor je duiding voorbereiden';

  @override
  String get synastryPendingNarrativeTitle => 'Jullie compatibiliteit duiden';

  @override
  String get synastryPendingNarrativeDescription =>
      'De onderdelen van je duiding verbinden';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Verkennen waar jullie elkaar vinden';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Overeenkomsten en verschillen bekijken';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Kijken hoe jullie met elkaar omgaan';

  @override
  String get synastryPendingFinalizationTitle => 'Afronden';

  @override
  String get synastryPendingFinalizationDescription =>
      'Je resultaat wordt opgeslagen bij Meldingen';

  @override
  String get synastryPendingLeaveHint =>
      'Je kunt deze pagina verlaten en later terugkomen.';

  @override
  String get welcomeToPro => 'Welkom bij Astara Pro';

  @override
  String get synastryViewLabel => 'Synastrie bekijken';

  @override
  String get lifeAspectUnlockReadingButton => 'Volledige duiding ontgrendelen';

  @override
  String get synastryLockedUnlockButton => 'Volledige brief ontgrendelen';

  @override
  String get synastryLettersScreenTitle => 'Brieven';

  @override
  String get synastryLettersEmpty =>
      'Nog geen compatibiliteitsbrieven. Verken Synastrie om er een te maken.';

  @override
  String get synastryLettersErrorTitle => 'Je brieven laden is niet gelukt.';

  @override
  String get synastryLettersErrorDescription =>
      'Controleer je verbinding en probeer het opnieuw.';

  @override
  String get synastryLettersRetry => 'Opnieuw proberen';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Compatibiliteitsbrief — $intent met $name';
  }

  @override
  String get synastryLetterStateSealed => 'Verzegeld';

  @override
  String get synastryLetterStateOpened => 'Geopend';

  @override
  String get synastryLetterStateLocked =>
      'Je abonnement is verlopen. Upgrade opnieuw om deze brief te ontgrendelen.';

  @override
  String get synastryResultScreenTitle => 'Synastrieresultaat';

  @override
  String get synastryResultSealedTitle => 'Tik om je duiding te openen';

  @override
  String get synastryResultSealedSubtitle =>
      'Ontdek wat de sterren over jullie band laten zien.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Deze brief openen is niet gelukt.';

  @override
  String get synastryReadingScreenTitle => 'Verzegelde compatibiliteitsbrief';

  @override
  String get synastryReadingTabOverview => 'Overzicht';

  @override
  String get synastryReadingTabScore => 'Compatibiliteitsscore';

  @override
  String get synastryReadingHighlightsHeading => 'Hoofdpunten van de duiding';

  @override
  String get synastryReadingKootaHeading => 'Ashta Koota-details (8 koota’s)';

  @override
  String get synastryReadingLockedTitle => 'Deze brief is vergrendeld';

  @override
  String get synastryReadingLockedDescription =>
      'Upgrade naar Pro om deze compatibiliteitsbrief opnieuw te lezen.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Nauwe conjuncties';

  @override
  String get synastryReadingOverviewLabel => 'Astrologisch synastrieoverzicht';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Je ascendant staat in $signA\nDe ascendant van $partnerName staat in $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Relatie tussen de ascendantheersers van jou en $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Dezelfde heerser';

  @override
  String get synastryLordRelationshipFriend => 'Bevriende heersers';

  @override
  String get synastryLordRelationshipEnemy => 'Vijandige heersers';

  @override
  String get synastryLordRelationshipNeutral => 'Neutrale heersers';

  @override
  String get synastryReadingLagnaSameSign => 'Hetzelfde ascendantteken';

  @override
  String get synastryReadingLunarMansionsHeading => 'Pad van de maanhuizen';

  @override
  String get synastryDashaTagSupportive => 'Gunstig';

  @override
  String get synastryDashaTagNeutral => 'Neutraal';

  @override
  String get synastryDashaTagCaution => 'Voorzichtigheid';

  @override
  String get synastryDashaJourneyThisYear => 'Jullie relatiepad dit jaar';

  @override
  String get synastryDashaLevelMajor => 'Hoofd';

  @override
  String get synastryDashaLevelSub => 'Sub';

  @override
  String get synastryDashaLevelSubSub => 'Sub-sub';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gebeurtenissen',
      one: '1 gebeurtenis',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Uitzonderlijk sterk';

  @override
  String get synastryConjunctionStrengthStrong => 'Sterke aantrekkingskracht';

  @override
  String get synastryConjunctionStrengthModerate => 'Gestage invloed';

  @override
  String get synastrySubmissionSuccess => 'Profiel aangemaakt';

  @override
  String get synastryKootaSocialArchetype => 'Sociaal archetype';

  @override
  String get synastryKootaMutualAttractionType =>
      'Type wederzijdse aantrekkingskracht';

  @override
  String get synastryKootaLunarFortuneCycle => 'Gelukscyclus van de maan';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Type instinctieve compatibiliteit';

  @override
  String get synastryKootaMentalRapport => 'Mentale klik';

  @override
  String get synastryKootaTemperamentGroup => 'Temperamentgroep';

  @override
  String get synastryKootaMoonSignHarmony => 'Harmonie tussen maantekens';

  @override
  String get synastryKootaElementalChannel => 'Elementair kanaal';

  @override
  String get synastryKootaUnknown => 'Compatibiliteitsfactor';

  @override
  String get contentReadingLoadFailedTitle => 'Je duiding laden is niet gelukt';

  @override
  String get contentReadingLoadFailedDescription =>
      'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get calendarPersonalPhases => 'Persoonlijke fasen';

  @override
  String get calendarPersonalIntervals =>
      'Oorspronkelijke persoonlijke intervallen';

  @override
  String get calendarMuhurtaWindows => 'Uren voor een specifiek doel';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count tijdvensters weggelaten uit het citaat.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count intervallen weggelaten uit het citaat.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Doorgaan zonder je geboortetijd?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Je kunt nu doorgaan. Zoek en bevestig later je geboortetijd in Cycli om je Levenskaart te ontgrendelen.';

  @override
  String get onboardingUnknownTimeAgree => 'Akkoord';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Geboortetijd vinden';

  @override
  String get nakshatraAshwini => 'Ashwini (Genezing & Vernieuwing)';

  @override
  String get nakshatraBharani => 'Bharani (Dragen & Transformatie)';

  @override
  String get nakshatraKrittika => 'Krittika (Snijden & Zuivering)';

  @override
  String get nakshatraRohini => 'Rohini (Groei & Vruchtbaarheid)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Zoeken & Ontdekking)';

  @override
  String get nakshatraArdra => 'Ardra (Storm & Transformatie)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Vernieuwing & Terugkeer)';

  @override
  String get nakshatraPushya => 'Pushya (Voeding & Groei)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Omhelzing & Binding)';

  @override
  String get nakshatraMagha => 'Magha (Koningschap & Afkomst)';

  @override
  String get nakshatraPurvaPhalguni =>
      'Purva Phalguni (Plezier & Creativiteit)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Partnerschap & Toewijding)';

  @override
  String get nakshatraHasta => 'Hasta (Vaardigheid & Vakmanschap)';

  @override
  String get nakshatraChitra => 'Chitra (Schoonheid & Schittering)';

  @override
  String get nakshatraSwati => 'Swati (Onafhankelijkheid & Vrijheid)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambitie & Prestatie)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Vriendschap & Toewijding)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Leiderschap & Gezag)';

  @override
  String get nakshatraMula => 'Mula (Wortels & Oorsprong)';

  @override
  String get nakshatraPurvaAshadha =>
      'Purva Ashadha (Vastberadenheid & Overwinning)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Volharding & Triomf)';

  @override
  String get nakshatraShravana => 'Shravana (Luisteren & Leren)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Rijkdom & Ritme)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Genezing & Mysterie)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Diepte & Wijsheid)';

  @override
  String get nakshatraRevati => 'Revati (Welvaart & Bescherming)';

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
