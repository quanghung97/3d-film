// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Strona główna';

  @override
  String get homeViewPaywall => 'Zobacz ofertę subskrypcji';

  @override
  String homeGreeting(String name) {
    return 'Cześć, $name!';
  }

  @override
  String get homeGreetingFallback => 'Cześć!';

  @override
  String get homeUpcomingPlay => 'Odtwórz';

  @override
  String get homeUpcomingTitle => 'Nadchodzące wydarzenie';

  @override
  String get homeChatWithPriest => 'Porozmawiaj z The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Brak ważnych tranzytów w najbliższych 3 miesiącach.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Nie udało się wczytać nadchodzących tranzytów. Spróbuj ponownie.';

  @override
  String get homeTransitOrbitLabel => 'Oś czasu tranzytów';

  @override
  String get homeTransitOrbitToday => 'Teraz';

  @override
  String get homeTransitOrbitTimingPast => 'Miniony';

  @override
  String get homeTransitOrbitTimingOngoing => 'Trwający';

  @override
  String get homeTransitOrbitTimingFuture => 'Przyszły';

  @override
  String get homeTransitOrbitViewDetail => 'Zobacz szczegóły';

  @override
  String get homeTransitOrbitAsk => 'Zapytaj o ten tranzyt';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Dom $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'POCZĄTEK';

  @override
  String get homeTransitMilestoneExact => 'DOKŁADNY ASPEKT';

  @override
  String get homeTransitMilestoneExit => 'KONIEC';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Horoskop wedyjski',
      'other': 'Horoskop syderyczny',
    });
    return 'Powiązanie z horoskopem · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'aspekt',
      'ingress': 'ingres',
      'event': 'zdarzenie',
      'other': '$source',
    });
    return '$planet — znak: $sign, powiązanie z domem $house przez $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Okres',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Okres',
      'antar': 'Podokres',
      'praty': 'Mniejszy podokres',
      'other': 'Okres',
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
      other: 'włada domami $houses',
      one: 'włada domem $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'położenie urodzeniowe: dom $house';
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
      'direct': 'Bezpośrednie',
      'indirect': 'Pośrednie',
      'other': 'Horoskopowe',
    });
    return '$_temp0 powiązanie przez $lord ($tier), gdy $planet przemierza znak $sign, dom $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Dom $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Okres';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Dlaczego to jest dla Ciebie ważne';

  @override
  String get copy => 'Kopiuj';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count dnia',
      many: 'Za $count dni',
      few: 'Za $count dni',
      one: 'Za 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Aktywność: $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Zapytaj The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet — $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet — przejście ze znaku $fromSign do znaku $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet — wejście do znaku $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet — początek retrogradacji w znaku $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet — powrót do ruchu prostego w znaku $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet znajduje się w znaku $sign i przechodzi do nowej fazy tranzytu.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet znajduje się obecnie w znaku $sign, wprowadzając w jego kontekst następujące tematy: $focus.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet — przejście z pozycji $fromPosition do pozycji $toPosition oznacza zmianę kontekstu tranzytu.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet przemierza teraz nakszatrę $nakshatra. To położenie nadaje dodatkowy wymiar następującym tematom: $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return 'Władca nakszatry $nakshatra to $ruler, więc wpływ planety $ruler nadaje tranzytowi planety $planet dodatkowy wymiar.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet znajduje się w padzie $division nakszatry $nakshatra, co doprecyzowuje sposób wyrażania się tego wpływu.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet — przejście z nakszatry $fromNakshatra do nakszatry $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet — wejście do nakszatry $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet — przejście z nakszatry $fromNakshatra do nakszatry $toNakshatra w znaku $sign. Tranzyt pozostaje w tym samym znaku, ale nakszatra $toNakshatra nadaje nowy ton następującym tematom: $focus.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet znajduje się teraz w nakszatrze $toNakshatra, w znaku $sign. Jej charakter kształtuje teraz następujące tematy: $focus.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return 'Władca nakszatry $toNakshatra to $ruler, więc wpływ planety $ruler nadaje temu tranzytowi dodatkowy wymiar.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet znajduje się teraz w padzie $pada nakszatry $toNakshatra, co doprecyzowuje sposób wyrażania się jej wpływu.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet — przejście z pady $fromPada do pady $toPada nakszatry $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet — wejście do pady $toPada nakszatry $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet — zmiana pady w nakszatrze $nakshatra.';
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
    return '$planet — przejście z pady $fromPada do pady $toPada nakszatry $nakshatra w znaku $sign. Ta subtelniejsza zmiana w obrębie tej samej nakszatry wpływa na sposób wyrażania się następujących tematów: $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet znajduje się teraz w nowej padzie nakszatry $nakshatra, w znaku $sign. Bez zmiany nakszatry to położenie doprecyzowuje następujące tematy: $focus.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Potraktuj tę zmianę jako okazję do refleksji nad tematami, na które ta planeta zwraca uwagę.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign kieruje swoje driszti domu $house ku planecie $aspected w znaku $aspectedSign. Tematy planety $aspecting wchodzą przez to w bezpośrednią relację z tematami planety $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Za $count godz.';
  }

  @override
  String get transitDetailClose => 'Zamknij szczegóły tranzytu';

  @override
  String get transitDetailWesternNorthNode => 'Węzeł Północny';

  @override
  String get transitDetailWesternSouthNode => 'Węzeł Południowy';

  @override
  String get transitDetailFocusSun => 'cel, witalność i wyrażanie siebie';

  @override
  String get transitDetailFocusMoon =>
      'emocje, bezpieczeństwo i sposób reagowania';

  @override
  String get transitDetailFocusMercury =>
      'myślenie, komunikacja i przetwarzanie informacji';

  @override
  String get transitDetailFocusVenus => 'relacje, harmonia i to, co cenisz';

  @override
  String get transitDetailFocusMars =>
      'motywacja, działanie i wykorzystywanie energii';

  @override
  String get transitDetailFocusJupiter =>
      'rozwój, przekonania i poszukiwanie sensu';

  @override
  String get transitDetailFocusSaturn =>
      'odpowiedzialność, granice i to, co wymaga starannego budowania';

  @override
  String get transitDetailFocusRahu =>
      'ambicja, uwaga i przyciągające Cię doświadczenia';

  @override
  String get transitDetailFocusKetu =>
      'odpuszczanie, dystans i to, co stało się znajome';

  @override
  String get transitDetailFocusUranus =>
      'zmiana, wolność i potrzeba innego podejścia';

  @override
  String get transitDetailFocusNeptune =>
      'intuicja, ideały i to, co nie jest jeszcze jasne';

  @override
  String get transitDetailFocusPluto =>
      'transformacja, władza i głęboka zmiana';

  @override
  String get transitDetailFocusUnknown =>
      'tematy, na które ta planeta zwraca uwagę';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet nadal przemierza znak $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — wejście do znaku $sign nadaje nowy kontekst następującym tematom: $focus.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — wejście do znaku $sign otwiera nowy kontekst dla następujących tematów: $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — początek retrogradacji w znaku $sign skłania do ponownego przyjrzenia się następującym tematom: $focus.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — początek retrogradacji w znaku $sign ponownie kieruje uwagę na następujące tematy: $focus.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — powrót do ruchu prostego w znaku $sign oznacza nową fazę następujących tematów: $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet — powrót do ruchu prostego w znaku $sign wprowadza w nową fazę następujące tematy: $focus.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet nadal przemierza znak $sign. Kontekst znaku pozostaje ten sam, ale zmieniają się akcenty tranzytu dotyczące następujących tematów: $focus.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Czy warto teraz ponownie, uważniej przyjrzeć się czemuś w tym obszarze?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Czy coś w tym obszarze jest już gotowe, by ruszyć naprzód?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Czy dostrzegasz subtelną zmianę w obrębie tego samego ogólnego tematu?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Zauważ, jak zmieniają się akcenty, gdy planeta wchodzi do nowej nakszatry.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Który drobny szczegół w tym obszarze zasługuje na więcej uwagi?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Zauważ, jak w tej fazie mogą się inaczej przejawiać następujące tematy: $focus.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign nawiązuje kontakt z planetą $aspected w znaku $aspectedSign. Rozwój, przekonania i sens związane z planetą $aspecting spotykają się z emocjami i wewnętrznymi reakcjami, które reprezentuje $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign kieruje swoje dziewiąte driszti ku planecie $aspected w znaku $aspectedSign. Rozwój, przekonania i sens związane z planetą $aspecting oddziałują na emocje i wewnętrzne reakcje, które reprezentuje $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Następujące tematy: $castingFocus, oddziałują na tematy: $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Czy szersza perspektywa pomoże Ci lepiej zrozumieć własne uczucia?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign łączą swoje wpływy. Tematy obu planet stają się przez to jednocześnie bardziej wyraźne.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign tworzą wspierające połączenie. Ich tematy sprzyjają współpracy i konstruktywnemu działaniu.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign tworzą napięte połączenie. Różnice między ich tematami stają się wyraźniejsze i mogą wymagać aktywniejszej reakcji.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign tworzą harmonijne połączenie. Ich tematy naturalnie się wspierają.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign reprezentują przeciwstawne wpływy. To połączenie podkreśla potrzebę dostrzeżenia obu stron i znalezienia równowagi.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign i $aspected w znaku $aspectedSign tworzą trudne do pogodzenia połączenie. Ich tematy mogą wymagać dostosowania, by lepiej współdziałać.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting w znaku $aspectingSign ma powiązanie z planetą $aspected w znaku $aspectedSign. Ta relacja jednocześnie uwydatnia tematy obu planet.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Gdy wpływ planety $aspecting dociera do planety $aspected, który temat najbardziej się teraz wyróżnia?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Gdy tematy planet $aspecting i $aspected stają się jednocześnie wyraźniejsze, co zasługuje na więcej Twojej uwagi?';
  }

  @override
  String get transitDetailReadingLabel => 'Co oznacza ten tranzyt';

  @override
  String get transitDetailGuidanceLabel => 'Delikatna wskazówka';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Za $count min';
  }

  @override
  String get homeTransitTimingEnded => 'Właśnie zakończony';

  @override
  String get astrologyPlanetSun => 'Słońce';

  @override
  String get astrologyPlanetMoon => 'Księżyc';

  @override
  String get astrologyPlanetMercury => 'Merkury';

  @override
  String get astrologyPlanetVenus => 'Wenus';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jowisz';

  @override
  String get astrologyPlanetSaturn => 'Saturn';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uran';

  @override
  String get astrologyPlanetNeptune => 'Neptun';

  @override
  String get astrologyPlanetPluto => 'Pluton';

  @override
  String get astrologyPlanetUnknown => 'Ciało niebieskie';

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
  String get vedicZodiacSignUnknown => 'rasi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensywność & Przemiana)';

  @override
  String get zodiacSignAries => 'Baran';

  @override
  String get zodiacSignTaurus => 'Byk';

  @override
  String get zodiacSignGemini => 'Bliźnięta';

  @override
  String get zodiacSignCancer => 'Rak';

  @override
  String get zodiacSignLeo => 'Lew';

  @override
  String get zodiacSignVirgo => 'Panna';

  @override
  String get zodiacSignLibra => 'Waga';

  @override
  String get zodiacSignScorpio => 'Skorpion';

  @override
  String get zodiacSignSagittarius => 'Strzelec';

  @override
  String get zodiacSignCapricorn => 'Koziorożec';

  @override
  String get zodiacSignAquarius => 'Wodnik';

  @override
  String get zodiacSignPisces => 'Ryby';

  @override
  String get zodiacSignUnknown => 'znak zodiaku';

  @override
  String get homeRectificationCtaTitle => 'Rektyfikacja';

  @override
  String get homeRectificationCtaSubtitle => 'Uściślij godzinę urodzenia';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Wykorzystano miesięczny limit rektyfikacji';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Rektyfikacja na ten miesiąc została wykorzystana. Ponownie uściślisz godzinę urodzenia $date o $time.';
  }

  @override
  String get notificationScreenTitle => 'Zapieczętowana odpowiedź';

  @override
  String get notificationScreenEmpty =>
      'Nie masz jeszcze zapieczętowanych odpowiedzi';

  @override
  String get notificationNew => 'Nowe';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count godz.';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count d';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count tyg.';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count mies.';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count r.';
  }

  @override
  String get notificationDetailBannerLabel => 'Szczegóły powiadomienia';

  @override
  String get notificationDetailClose => 'Zamknij';

  @override
  String routeNotFound(String route) {
    return 'Nie znaleziono: $route';
  }

  @override
  String get lifeMap => 'Mapa życia';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Dom $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Cykle życia';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Okres',
      'antar': 'Podokres',
      'other': 'Mniejszy podokres',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'Dane o cyklach życia nie są jeszcze dostępne.';

  @override
  String get chartCycleLevelUnavailable =>
      'Brak danych dla tego poziomu cyklu.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet — $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Pozostało: $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Początek za $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku',
      many: '$count lat',
      few: '$count lata',
      one: '1 rok',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '1 miesiąc',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Zapytaj The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Zapytaj o ten cykl życia i otrzymaj wskazówki od The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Okres',
      'antar': 'Podokres',
      'other': 'Mniejszy podokres',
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
    return 'Jak wpływa na mnie $period w terminie $dateRange?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Jak wpływa na mnie $period w terminie $dateRange, w okresie $majorPeriod?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Jak wpływa na mnie $period w terminie $dateRange, w podokresie $subPeriod, w okresie $majorPeriod?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pozostało $count dnia',
      many: 'Pozostało $count dni',
      few: 'Pozostały $count dni',
      one: 'Pozostał 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Początek za $count dnia',
      many: 'Początek za $count dni',
      few: 'Początek za $count dni',
      one: 'Początek za 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Zakończony';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Upłynęło $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Pozostało $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 domów';

  @override
  String get chartLifeMapPlanetsTab => '9 planet';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'Nakszatra: $name (pada $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Stacja księżycowa: $name (ćwiartka $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Położenia planet nie są jeszcze dostępne.';

  @override
  String get lifeMapChartEmpty =>
      'Szczegóły horoskopu nie są jeszcze dostępne.';

  @override
  String get lifeMapChartFailure =>
      'Nie udało się wczytać szczegółów horoskopu.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Nie udało się wczytać tego objaśnienia. Spróbuj ponownie.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'TWÓJ PIERWSZY DOM',
      '2': 'TWÓJ DRUGI DOM',
      '3': 'TWÓJ TRZECI DOM',
      '4': 'TWÓJ CZWARTY DOM',
      '5': 'TWÓJ PIĄTY DOM',
      '6': 'TWÓJ SZÓSTY DOM',
      '7': 'TWÓJ SIÓDMY DOM',
      '8': 'TWÓJ ÓSMY DOM',
      '9': 'TWÓJ DZIEWIĄTY DOM',
      '10': 'TWÓJ DZIESIĄTY DOM',
      '11': 'TWÓJ JEDENASTY DOM',
      '12': 'TWÓJ DWUNASTY DOM',
      'other': 'TWÓJ DOM',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Znak zodiaku';

  @override
  String get houseDetailPlanets => 'Planety w tym domu';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Zapytaj o $house w swoim horoskopie i otrzymaj wskazówki od The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Tożsamość · Wygląd · Droga życiowa',
      '2': 'Wartości · Zasoby · Bezpieczeństwo',
      '3': 'Komunikacja · Nauka · Kontakty',
      '4': 'Korzenie · Dom · Przynależność',
      '5': 'Twórczość · Romans · Radość',
      '6': 'Codzienność · Praca · Dobrostan',
      '7': 'Związki · Współpraca · Zaangażowanie',
      '8': 'Transformacja · Intymność · Wspólne zasoby',
      '9': 'Przekonania · Odkrywanie · Wyższa nauka',
      '10': 'Kierunek · Kariera · Odpowiedzialność',
      '11': 'Przyjaźnie · Społeczność · Aspiracje',
      '12': 'Życie wewnętrzne · Samotność · Odpuszczanie',
      'other': 'Twój osobisty horoskop urodzeniowy',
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
      'populated': 'z planetami: $planets',
      'empty': 'bez planet',
      'other': 'przy braku danych o planetach',
    });
    return 'Co podkreśla w moim horoskopie urodzeniowym $house w znaku $sign, $_temp0?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'W tym domu nie ma planet.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Dane o planetach w tym domu nie są jeszcze dostępne.';

  @override
  String get houseDetailUnknownHouse => 'Szczegóły domu';

  @override
  String get houseDetailDirect => 'Ruch prosty';

  @override
  String get houseDetailRetrograde => 'Retrogradacja';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Tożsamość i sposób, w jaki poznajesz świat',
      '2': 'Wartości i gromadzone zasoby',
      '3': 'Komunikacja i codzienne kontakty',
      '4': 'Korzenie i Twój wewnętrzny dom',
      '5': 'Twórczość i źródła radości',
      '6': 'Codzienny rytm i troska o siebie',
      '7': 'Związki i głębokie relacje',
      '8': 'Transformacja i to, co ukryte',
      '9': 'Przekonania i poszerzanie horyzontów',
      '10': 'Kierunek i Twoje miejsce w świecie',
      '11': 'Społeczność i nadzieje na przyszłość',
      '12': 'Życie wewnętrzne i odpuszczanie',
      'other': 'Bliższe spojrzenie na Twój horoskop urodzeniowy',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Pierwszy dom dotyczy tożsamości, obecności i sposobu rozpoczynania działań. Zachęca do przyjrzenia się temu, jak wyrażasz siebie i podchodzisz do nowych doświadczeń.',
      '2':
          'Drugi dom dotyczy osobistych zasobów, wartości i poczucia bezpieczeństwa. Pozwala zastanowić się nad tym, co budujesz, zachowujesz i uznajesz za wartościowe.',
      '3':
          'Trzeci dom wiąże się z nauką, komunikacją i kontaktami w najbliższym otoczeniu. Zwraca uwagę na wymianę myśli i odnajdywanie własnego głosu w codzienności.',
      '4':
          'Czwarty dom dotyczy domu, korzeni i emocjonalnych fundamentów. Zachęca do refleksji nad przynależnością i prywatną przestrzenią, w której czujesz wsparcie.',
      '5':
          'Piąty dom dotyczy twórczości, uczuć i przyjemności. Pozwala przyjrzeć się temu, jak wyrażasz siebie, bawisz się i odnajdujesz to, co ma dla Ciebie znaczenie.',
      '6':
          'Szósty dom dotyczy codziennych nawyków, pracy i troski. Zachęca do zauważenia, jak drobne zwyczaje wspierają Twój dobrostan i obowiązki.',
      '7':
          'Siódmy dom dotyczy bliskich związków i współpracy. Zwraca uwagę na relacje z innymi, zawieranie porozumień i równoważenie różnych potrzeb.',
      '8':
          'Ósmy dom dotyczy głębokich zmian, wspólnych zasobów i tego, co ukryte. Daje przestrzeń do refleksji nad zaufaniem, intymnością i rozwojem w okresach przemian.',
      '9':
          'Dziewiąty dom dotyczy przekonań, wyższej nauki i szerszych horyzontów. Zachęca do zastanowienia się, jak doświadczenia kształtują Twój światopogląd i poczucie sensu.',
      '10':
          'Dziesiąty dom dotyczy kierunku, odpowiedzialności i życia publicznego. Pozwala przyjrzeć się temu, co wnosisz do świata, i drodze, którą z czasem rozwijasz.',
      '11':
          'Jedenasty dom dotyczy przyjaźni, społeczności i wspólnych aspiracji. Zachęca do refleksji nad ludźmi i nadziejami, które łączą Cię z szerszym światem.',
      '12':
          'Dwunasty dom dotyczy samotności, życia wewnętrznego i odpuszczania. Daje spokojną przestrzeń do refleksji nad odpoczynkiem, nierozwiązanymi uczuciami i nieświadomymi wzorcami.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Ten znak wnosi inicjatywę, odwagę i bezpośredniość. W tym domu zachęca do refleksji nad tym, jak zaczynasz i działasz w ważnych dla siebie sprawach.',
      'taurus':
          'Ten znak wnosi stałość, cierpliwość i konkretne wartości. W tym domu zachęca do refleksji nad tym, co daje Ci oparcie.',
      'gemini':
          'Ten znak wnosi ciekawość, wymianę myśli i elastyczność. W tym domu zachęca do refleksji nad zgłębianymi pomysłami i rozmowami.',
      'cancer':
          'Ten znak wnosi troskę, przynależność i pamięć emocjonalną. W tym domu zachęca do refleksji nad tworzeniem bezpieczeństwa i bliskości.',
      'leo':
          'Ten znak wnosi twórczość, ciepło i wyrażanie siebie. W tym domu zachęca do refleksji nad tym, czym dzielisz się z sercem i pewnością siebie.',
      'virgo':
          'Ten znak wnosi rozeznanie, praktyczną troskę i doskonalenie. W tym domu zachęca do refleksji nad szczegółami i nawykami, które Ci służą.',
      'libra':
          'Ten znak wnosi równowagę, współpracę i sprawiedliwość. W tym domu zachęca do refleksji nad otwartością na różne punkty widzenia.',
      'scorpio':
          'Ten znak wnosi głębię, zaufanie i transformację. W tym domu zachęca do refleksji nad tym, co chcesz zrozumieć szczerzej.',
      'sagittarius':
          'Ten znak wnosi odkrywanie, wiarę i szerszą perspektywę. W tym domu zachęca do refleksji nad tym, co pozwala Ci wyjść poza znane granice.',
      'capricorn':
          'Ten znak wnosi odpowiedzialność, strukturę i cierpliwy rozwój. W tym domu zachęca do refleksji nad budowaniem trwałych fundamentów bez zaniedbywania własnych potrzeb.',
      'aquarius':
          'Ten znak wnosi niezależność, wspólnotę i świeże spojrzenie. W tym domu zachęca do refleksji nad związkiem Twojej indywidualności z większą całością.',
      'pisces':
          'Ten znak wnosi wyobraźnię, wrażliwość i współczucie. W tym domu zachęca do słuchania subtelnych uczuć przy zachowaniu zdrowych granic.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Witalność • Tożsamość • Cel',
      'moon': 'Emocje • Instynkt • Troska',
      'mercury': 'Umysł • Komunikacja • Nauka',
      'venus': 'Harmonia • Miłość • Wartości',
      'mars': 'Motywacja • Odwaga • Działanie',
      'jupiter': 'Rozwój • Mądrość • Obfitość',
      'saturn': 'Dyscyplina • Struktura • Odpowiedzialność',
      'rahu': 'Pragnienie • Ambicja • Nowe drogi',
      'ketu': 'Odpuszczanie • Wgląd • Lekcje przeszłości',
      'uranus': 'Zmiana • Oryginalność • Przebudzenie',
      'neptune': 'Wyobraźnia • Intuicja • Marzenia',
      'pluto': 'Transformacja • Władza • Odrodzenie',
      'other': 'Twój osobisty horoskop urodzeniowy',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'O planecie: $planet';
  }

  @override
  String get planetDetailPlacements => 'Twoje położenie';

  @override
  String get planetDetailSign => 'Znak zodiaku';

  @override
  String get planetDetailDegree => 'Stopień';

  @override
  String get planetDetailHouse => 'Dom';

  @override
  String get planetDetailNakshatra => 'Nakszatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Stacja księżycowa';

  @override
  String get planetDetailQuarter => 'Ćwiartka';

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
    return 'Jak $planet w znaku $sign, w domu $house, w stacji $mansion, w ćwiartce $quarter, wpływa na mój horoskop urodzeniowy?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Odkryj, jak położenie planety $planet wpływa na Twój horoskop, i otrzymaj wskazówki od The Priest';
  }

  @override
  String get overview => 'Przegląd';

  @override
  String get bottomNavHome => 'Główna';

  @override
  String get bottomNavAsk => 'Zapytaj';

  @override
  String get bottomNavCalendar => 'Kalendarz';

  @override
  String get calendarTitle => 'Kalendarz';

  @override
  String get calendarSubtitle => 'Skrzynka wskazówek wedyjskich';

  @override
  String get calendarTabPersonalized => 'Osobisty kalendarz';

  @override
  String get calendarTabJournal => 'Dziennik';

  @override
  String get calendarWindowVeryLucky => 'Bardzo pomyślna godzina';

  @override
  String get calendarWindowLucky => 'Pomyślna godzina';

  @override
  String get calendarWindowNeutral => 'Neutralna godzina';

  @override
  String get calendarWindowCaution => 'Godzina wymagająca ostrożności';

  @override
  String get calendarWindowBadLuck => 'Mniej sprzyjająca godzina';

  @override
  String get calendarAskPriest => 'Zapytaj The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Zapytaj o swój osobisty kalendarz i otrzymaj wskazówki od The Priest';

  @override
  String get calendarStatusSupportive => 'Sprzyjający';

  @override
  String get calendarStatusNeutral => 'Neutralny';

  @override
  String get calendarStatusCaution => 'Ostrożność';

  @override
  String get calendarMonthLoadFailed =>
      'Nie udało się wczytać codziennych wskazówek na ten miesiąc. Spróbuj ponownie.';

  @override
  String get calendarPurposeContract => 'Umowa';

  @override
  String get calendarPurposeConstruction => 'Budowa';

  @override
  String get calendarPurposeBusiness => 'Biznes';

  @override
  String get calendarPurposeProperty => 'Nieruchomości';

  @override
  String get calendarPurposeWeddings => 'Ślub';

  @override
  String get calendarPurposeGrandOpening => 'Uroczyste otwarcie';

  @override
  String get calendarPurposeLongTravel => 'Daleka podróż';

  @override
  String get calendarPurposeLitigation => 'Postępowanie sądowe';

  @override
  String get calendarPurposeMedicalTreatment => 'Leczenie';

  @override
  String get calendarPurposeStudy => 'Nauka';

  @override
  String get calendarPurposeFinance => 'Finanse';

  @override
  String get calendarPurposeOther => 'Inne';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Nie udało się wczytać godzin na ten dzień. Spróbuj ponownie.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Włącz lokalizację, abyśmy mogli obliczyć godziny dla miejsca, w którym jesteś.';

  @override
  String get calendarMuhurtaEmpty =>
      'Brak godzin do wyświetlenia na ten dzień.';

  @override
  String get journalWriteCta => 'Napisz w dzienniku';

  @override
  String get bottomNavChart => 'Cykle';

  @override
  String get chartTitle => 'Cykle życia';

  @override
  String get chartSubtitle => 'Poznaj swój horoskop życia';

  @override
  String get chartRectificationHint =>
      'Uściślij godzinę urodzenia, aby uzyskać dokładniejsze interpretacje!';

  @override
  String get chartRectificationRequiredHint =>
      'Uzupełnij godzinę urodzenia, aby zobaczyć Mapę życia i Obszary życia';

  @override
  String get chartSynastryTitle => 'Synastria';

  @override
  String get chartSynastrySubtitle => 'Horoskop partnerski';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Analizujemy energię i dobrostan w Twoim horoskopie',
      'career': 'Analizujemy Twoje mocne strony i kierunek kariery',
      'finance': 'Analizujemy Twój stosunek do pieniędzy i zasobów',
      'love': 'Analizujemy emocje i relacje w Twoim horoskopie',
      'spiritual': 'Analizujemy sens i rozwój wewnętrzny',
      'other': 'Analizujemy ogólny obraz Twojego horoskopu urodzeniowego',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Łączymy układy horoskopu z Twoją codzienną równowagą',
      'career': 'Łączymy układy horoskopu z możliwościami rozwoju zawodowego',
      'finance': 'Łączymy układy horoskopu z Twoimi priorytetami finansowymi',
      'love': 'Łączymy układy horoskopu z tym, jak budujesz relacje',
      'spiritual': 'Łączymy układy horoskopu z Twoją drogą samopoznania',
      'other': 'Łączymy główne tematy Twojego horoskopu',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Zbieramy wskazówki dotyczące troski o dobrostan',
      'career': 'Zbieramy wskazówki dotyczące Twojej drogi zawodowej',
      'finance': 'Zbieramy wskazówki dotyczące zarządzania zasobami',
      'love': 'Zbieramy wskazówki dotyczące bliskości i zrozumienia',
      'spiritual': 'Zbieramy wskazówki dotyczące Twojej drogi wewnętrznej',
      'other': 'Zbieramy spostrzeżenia do Twojej interpretacji',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Obszary życia';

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
      'Nie udało się wczytać filmu astrologicznego. Spróbuj ponownie.';

  @override
  String get filmChartUnavailable =>
      'Twój horoskop nie jest jeszcze dostępny w Film.';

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
  String get askPriestTitle => 'Zapytaj The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Dzisiaj pozostało $remaining z $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max znaków';
  }

  @override
  String get loadingHide => 'Ukryj ładowanie';

  @override
  String get paywallStartWithPro => 'Zacznij z Pro';

  @override
  String get paywallPlanWeekly => 'Tygodniowy';

  @override
  String get paywallPlanMonthly => 'Miesięczny';

  @override
  String get paywallPlanAnnual => 'Roczny';

  @override
  String get paywallAnnualTrial => '3 dni bezpłatnego okresu próbnego';

  @override
  String get welcomeTitle => 'Witaj';

  @override
  String get welcomeSubtitle =>
      'Wszystko, czego potrzebujesz, w jednej prostej aplikacji.';

  @override
  String get welcomeGetStarted => 'Rozpocznij';

  @override
  String get welcomeAlreadyHaveAccount => 'Masz już konto?';

  @override
  String get welcomeLogIn => 'Zaloguj się';

  @override
  String get onboardingSkip => 'Pomiń';

  @override
  String get onboardingNext => 'Dalej';

  @override
  String get onboardingGetStarted => 'Rozpocznij';

  @override
  String get onboardingSlide1Title => 'Poznaj The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest przekazuje dawną wiedzę w przystępny sposób. Nie musisz znać astrologii ani tradycji wedyjskiej, aby w pełni zrozumieć jego przesłania.';

  @override
  String get onboardingSlide2Title => 'Odkryj swoje przeznaczenie';

  @override
  String get onboardingSlide2Description =>
      'Śledź ruchy ciał niebieskich i świadomie planuj życie, karierę oraz miłość';

  @override
  String get onboardingSlide3Title => 'Święte listy';

  @override
  String get onboardingSlide3Description =>
      'Odpowiedzi dopasowane do Twoich pytań i ulubionego tonu.';

  @override
  String get onboardingSlide4Title => 'Poznaj prawdziwą godzinę urodzenia';

  @override
  String get onboardingSlide4Description =>
      '„Dlaczego astrologia wydaje się do mnie nie pasować?”\nByć może Twoja godzina urodzenia jest błędna — sprawdź to!';

  @override
  String get onboardingSlide5Title => 'Zobacz, jak splatają się Wasze losy';

  @override
  String get onboardingSlide5Description =>
      'Poznaj Waszą kosmiczną chemię, wzorce emocjonalne i długoterminowy potencjał relacji z kimś wyjątkowym.';

  @override
  String get onboardingSlide6Title => 'Działaj w rytmie gwiazd';

  @override
  String get onboardingSlide6Description =>
      'Dzięki wskazówkom wedyjskim działaj pewnie we właściwym momencie i wykorzystuj najlepsze okazje.';

  @override
  String get onboardingAstrologyAlignment => 'Dopasowanie astrologiczne';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get onboardingProfileTitle => 'Opowiedz nam o sobie';

  @override
  String get onboardingYourName => 'Twoje imię *';

  @override
  String get onboardingNamePlaceholder => 'Wpisz imię';

  @override
  String get onboardingGender => 'Płeć *';

  @override
  String get onboardingGenderFemale => 'Kobieta';

  @override
  String get onboardingGenderMale => 'Mężczyzna';

  @override
  String get onboardingGenderOther => 'Inna';

  @override
  String get onboardingGenderPreferNotToSay => 'Wolę nie podawać';

  @override
  String get onboardingContinue => 'Kontynuuj';

  @override
  String get onboardingCreateBirthChart => 'Utwórz swój horoskop urodzeniowy';

  @override
  String get onboardingCompleteFailed =>
      'Nie udało się uzupełnić profilu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get onboardingConsentTitle => 'Zanim zaczniemy';

  @override
  String get onboardingConsentCardTitle => 'Wedyjska mądrość i wskazówki';

  @override
  String get onboardingConsentDescription =>
      'Astara oferuje obliczenia i interpretacje astrologiczne oparte na astrologii syderycznej.\n\nTreści służą wyłącznie refleksji i poznawaniu siebie. Astrologia nie zastępuje porad medycznych, prawnych ani finansowych.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Rozumiem, do czego służą te obliczenia, i akceptuję warunki spersonalizowanych wskazówek duchowych.';

  @override
  String get onboardingConsentReadOur => 'Przeczytaj nasz ';

  @override
  String get onboardingTermsOfService => 'Regulamin';

  @override
  String get onboardingConsentAnd => ' i ';

  @override
  String get onboardingPrivacyPolicy => 'Politykę prywatności';

  @override
  String get ahaMomentEyebrow => 'Twoja bezpłatna interpretacja astrologiczna';

  @override
  String get ahaMomentTitle => 'Pierwsze spojrzenie';

  @override
  String get ahaMomentQuestionPrefix => 'P:';

  @override
  String get ahaMomentEmpty =>
      'Twoje pierwsze wskazówki nie są jeszcze dostępne. Możesz kontynuować i poznawać Astarę.';

  @override
  String get ahaMomentCardTitle => 'Interpretacja astrologiczna';

  @override
  String get ahaMomentContent =>
      'W chwili Twoich narodzin układ ciał niebieskich zapoczątkował silną ścieżkę duchową w domu relacji i oddania.\n\nMądrość The Priest mówi: „To, czego szukasz, również szuka Ciebie z prędkością światła”.';

  @override
  String get onboardingBirthDateTitle => 'Kiedy przypada Twoja data urodzenia?';

  @override
  String get onboardingBirthDateCardTitle => 'Księga dni narodzin';

  @override
  String get onboardingAddressTitle => 'Gdzie jest Twoje miejsce urodzenia?';

  @override
  String get onboardingAddressCityLabel => 'Miasto urodzenia';

  @override
  String get onboardingAddressSearchHint => 'Wyszukaj miasto';

  @override
  String get onboardingAddressSelect => 'Wybierz';

  @override
  String get onboardingAddressSearchLoading => 'Wyszukiwanie...';

  @override
  String get onboardingAddressSearchEmpty => 'Nie znaleziono miast';

  @override
  String get onboardingAddressSearchError => 'Nie udało się wczytać miast';

  @override
  String get onboardingBirthTimeTitle =>
      'Czy znasz dokładną godzinę urodzenia?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Tak, znam godzinę urodzenia';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Dokładna godzina urodzenia pozwala obliczyć ascendent i nakszatry oraz odblokować pełną interaktywną Mapę życia.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'Nie, nie znam godziny';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Możesz teraz kontynuować. Później ustal i zastosuj godzinę urodzenia w Cyklach, aby odblokować Mapę Życia.';

  @override
  String get onboardingBirthTimePickerTitle =>
      'O której godzinie przypadają Twoje narodziny?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'KROK 1/2: WSTĘPNA OCENA';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Godzina urodzenia wpływa na ascendent (lagnę) i pozostałe obliczenia horoskopu. Dokładniejsze dane oznaczają precyzyjniejsze interpretacje.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Nie znam godziny urodzenia';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Możesz kontynuować, a później uściślić godzinę urodzenia dzięki rektyfikacji.';

  @override
  String get onboardingInterestsTitle => 'Co przyciąga Cię najbardziej?';

  @override
  String get onboardingInterestsDescription =>
      'Wybierz obszary życia, na których chcesz się skupić. Wpłyną one na Twoją pierwszą bezpłatną interpretację.';

  @override
  String get onboardingInterestsPrompt =>
      'Ten temat będzie głównym na stronie głównej.';

  @override
  String get onboardingInterestHealth => 'Zdrowie';

  @override
  String get onboardingInterestCareer => 'Kariera';

  @override
  String get onboardingInterestFinance => 'Finanse';

  @override
  String get onboardingInterestSpirituality => 'Duchowość';

  @override
  String get onboardingInterestLovePartnership => 'Miłość / Związek';

  @override
  String get onboardingInterestFamily => 'Rodzina';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng shui / Styl życia';

  @override
  String get onboardingReadingVoiceTitle => 'Wybierz głos interpretacji';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Cyfrowa bratnia dusza';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuicyjny, ciepły i empatyczny';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Serdeczny przyjaciel';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Swobodny i wspierający';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Praktyczny trener';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Konkretny i nastawiony na działanie';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Tradycyjny dźjotisza';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Oparty na tradycyjnej interpretacji wedyjskiej';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Poetycki gawędziarz';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narracyjny, bogaty i symboliczny';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Dla początkujących';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Jasne, proste objaśnienia';

  @override
  String get onboardingReadingLengthTitle =>
      'Jak szczegółowe mają być interpretacje?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Zwięzłe';

  @override
  String get onboardingReadingLengthBriefDescription => 'Szybki przegląd';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Zrównoważone';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Szerszy kontekst';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Praktyczny trener';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Konkretny i nastawiony na działanie';

  @override
  String get onboardingTimePickerHour => 'Godzina';

  @override
  String get onboardingTimePickerMinute => 'Minuta';

  @override
  String get onboardingTimePickerPeriod => 'Pora dnia';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Styczeń';

  @override
  String get onboardingMonthFebruary => 'Luty';

  @override
  String get onboardingMonthMarch => 'Marzec';

  @override
  String get onboardingMonthApril => 'Kwiecień';

  @override
  String get onboardingMonthMay => 'Maj';

  @override
  String get onboardingMonthJune => 'Czerwiec';

  @override
  String get onboardingMonthJuly => 'Lipiec';

  @override
  String get onboardingMonthAugust => 'Sierpień';

  @override
  String get onboardingMonthSeptember => 'Wrzesień';

  @override
  String get onboardingMonthOctober => 'Październik';

  @override
  String get onboardingMonthNovember => 'Listopad';

  @override
  String get onboardingMonthDecember => 'Grudzień';

  @override
  String get onboardingDatePickerDay => 'Dzień';

  @override
  String get onboardingDatePickerMonth => 'Miesiąc';

  @override
  String get onboardingDatePickerYear => 'Rok';

  @override
  String get loginTitle => 'Zaloguj się';

  @override
  String get loginSubtitle => 'Wybierz sposób kontynuowania.';

  @override
  String get loginWelcomeSubtitle => 'Poznaj siebie głębiej';

  @override
  String get loginWelcomeSubtitleEmphasis => 'niż kiedykolwiek wcześniej';

  @override
  String get loginSignUpWithApple => 'Zarejestruj się przez Apple';

  @override
  String get loginSignUpWithGoogle => 'Zarejestruj się przez Google';

  @override
  String get loginSignUpWithFacebook => 'Zarejestruj się przez Facebook';

  @override
  String get loginContinueWithGoogle => 'Kontynuuj z Google';

  @override
  String get loginContinueWithFacebook => 'Kontynuuj z Facebookiem';

  @override
  String get loginContinueWithApple => 'Kontynuuj z Apple';

  @override
  String get loginTermsAgreement =>
      'Akceptuję Regulamin i Politykę prywatności';

  @override
  String get loginTermsRequired => 'Zaakceptuj Regulamin, aby kontynuować';

  @override
  String get loginFailedGeneric =>
      'Logowanie nie powiodło się. Spróbuj ponownie.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Pogłęb swoją kosmiczną podróż';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Odblokuj zaawansowane obliczenia metafizyczne i codzienne horoskopy.';

  @override
  String get proAskPriestDaily => 'Pytaj The Priest 8 razy dziennie';

  @override
  String get proExplorePersonalProfiles =>
      'Zapisz łącznie 4 profile synastrii (1 bezpłatny + 3 dodatkowe z Pro)';

  @override
  String get proDiscoverSynastry => 'Odkryj dynamikę relacji dzięki synastrii';

  @override
  String get proFreeBirthChartRectification =>
      'Uściślij horoskop urodzeniowy dzięki bezpłatnej rektyfikacji';

  @override
  String get lifetimeAskPriestDaily => 'Pytaj The Priest 10 razy dziennie';

  @override
  String get lifetimeExploreProfiles => 'Poznawaj nawet 8 profili';

  @override
  String get lifetimePayOnceForever => 'Zapłać raz. Odkrywaj bez końca.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Odkryj głębsze więzi dzięki synastrii';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Uściślij horoskop urodzeniowy dzięki bezpłatnej rektyfikacji';

  @override
  String get planTypeMonthly => 'Miesięczny';

  @override
  String get planTypeAnnual => 'Roczny';

  @override
  String get billedMonthly => 'Płatność co miesiąc';

  @override
  String get billedAnnual => 'Płatność co rok';

  @override
  String get proAstrologer => 'Astrolog Pro';

  @override
  String startWithProTrial(int days) {
    return 'Zacznij z Pro (okres próbny: $days dni)';
  }

  @override
  String get trialCancelAnytime =>
      'Bez zobowiązań. Okres próbny możesz anulować w ustawieniach w dowolnym momencie.';

  @override
  String get continueWithFree => 'Kontynuuj bezpłatnie';

  @override
  String get paywallTitle => 'Pogłęb swoją kosmiczną podróż';

  @override
  String get paywallBenefit1Title => 'Nieograniczony dostęp';

  @override
  String get paywallBenefit1Description =>
      'Korzystaj ze wszystkich funkcji bez ograniczeń.';

  @override
  String get paywallBenefit2Title => 'Bez reklam';

  @override
  String get paywallBenefit2Description =>
      'Korzystaj bez rozpraszających reklam.';

  @override
  String get paywallBenefit3Title => 'Priorytetowa pomoc';

  @override
  String get paywallBenefit3Description =>
      'Otrzymuj pomoc szybciej, gdy jej potrzebujesz.';

  @override
  String get paywallBenefit4Title => 'Wczesny dostęp';

  @override
  String get paywallBenefit4Description =>
      'Wypróbuj nowe funkcje przed innymi.';

  @override
  String get paywallCta => 'Subskrybuj';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Oszczędź $amount';
  }

  @override
  String get paywallRestore => 'Przywróć';

  @override
  String get paywallPurchaseSuccess => 'Wszystko gotowe!';

  @override
  String get paywallPurchaseFailed =>
      'Zakup nie powiódł się. Spróbuj ponownie.';

  @override
  String get paywallNoPurchases => 'Brak zakupów do przywrócenia.';

  @override
  String get apiErrorNetwork => 'Brak połączenia z internetem.';

  @override
  String get apiErrorTimeout =>
      'Przekroczono czas oczekiwania. Spróbuj ponownie.';

  @override
  String get apiErrorServer => 'Wystąpił błąd po naszej stronie.';

  @override
  String get apiErrorUnauthorized => 'Zaloguj się ponownie.';

  @override
  String get apiErrorForbidden => 'Nie masz uprawnień do tej czynności.';

  @override
  String get apiErrorNotFound => 'Nie znaleziono szukanego elementu.';

  @override
  String get apiErrorValidation => 'Sprawdź zaznaczone pola.';

  @override
  String get apiErrorRateLimited =>
      'Zbyt wiele żądań. Spróbuj ponownie za chwilę.';

  @override
  String get apiErrorGeneric => 'Coś poszło nie tak.';

  @override
  String get welcomeGivingJourneyTitle =>
      'Rozpocznij swoją drogę dzielenia się';

  @override
  String get apiErrorConflict =>
      'Ta czynność jest niezgodna z obecnym stanem. Odśwież i spróbuj ponownie.';

  @override
  String get apiErrorLocked =>
      'Ta czynność jest tymczasowo zablokowana. Spróbuj ponownie później.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Twoja sesja się zakończyła. Zaloguj się ponownie.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'To konto jest usuwane. Spróbuj ponownie później.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Ta metoda logowania jest już powiązana z innym kontem.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Ta sesja nie jest już ważna. Spróbuj ponownie.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Ta metoda logowania jest już przypisana do innego konta.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Twoje konto nie ma obecnie dostępu do tej funkcji.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Dziennik został tymczasowo zablokowany po zbyt wielu błędnych próbach. Spróbuj ponownie później.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Nie udało się zweryfikować logowania przez konto społecznościowe. Zaloguj się ponownie.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Twoja sesja wygasła. Zaloguj się ponownie.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Twoja sesja nie jest już dostępna. Zaloguj się ponownie.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'To konto społecznościowe jest już powiązane z innym kontem.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Nie możesz usunąć jedynej metody logowania. Najpierw dodaj inną.';

  @override
  String get apiErrorNoPurchases => 'Nie masz zakupów do przywrócenia.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Ta metoda płatności nie jest obsługiwana.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Nie udało się zweryfikować zakupu. Spróbuj ponownie.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'Ten zakup nie jest już aktywny.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Zakupiony produkt nie odpowiada wybranemu planowi.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Nie znaleziono planu subskrypcji dla tego zakupu.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Zbyt wiele prób weryfikacji zakupu. Spróbuj ponownie później.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Usługa płatności jest tymczasowo niedostępna. Spróbuj ponownie później.';

  @override
  String get apiErrorPaymentInvalid =>
      'Nie udało się zweryfikować danych płatności.';

  @override
  String get apiErrorPaymentPending =>
      'Twój zakup jest nadal przetwarzany. Spróbuj ponownie za chwilę.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Nie udało się aktywować zakupu. Spróbuj ponownie.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Ta subskrypcja jest już powiązana z innym kontem.';

  @override
  String get apiErrorAffirmationLimit =>
      'Wykorzystano dzisiejszy limit ponownego tworzenia afirmacji.';

  @override
  String get apiErrorPremiumRequired =>
      'Ta funkcja wymaga subskrypcji Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Osiągnięto bieżący limit użycia. Spróbuj ponownie później.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Osiągnięto limit opowieści.';

  @override
  String get apiErrorResourceNotFound =>
      'Nie znaleziono tego elementu lub nie jest już dostępny.';

  @override
  String get apiErrorInvalidResourceState =>
      'Ta czynność nie jest dostępna w obecnym stanie elementu.';

  @override
  String get apiErrorTooManyGoals => 'Możesz wybrać maksymalnie 3 cele.';

  @override
  String get apiErrorGoalTooLong => 'Ten cel jest zbyt długi. Skróć go.';

  @override
  String get apiErrorContentTooShort => 'Wpisz co najmniej 50 znaków.';

  @override
  String get apiErrorStorage =>
      'Nie udało się przesłać lub otworzyć pliku. Spróbuj ponownie.';

  @override
  String get apiErrorAiUnavailable =>
      'Usługa interpretacji jest tymczasowo niedostępna. Spróbuj ponownie później.';

  @override
  String get apiErrorJobDispatch =>
      'Nie udało się rozpocząć tego żądania. Spróbuj ponownie.';

  @override
  String get journalPinSetupTitle => 'Utwórz nowy PIN';

  @override
  String get journalPinSetupDescription =>
      'Wybierz 6-cyfrowy PIN, aby chronić prywatność dziennika.';

  @override
  String get journalPinConfirmTitle => 'Potwierdź PIN';

  @override
  String get journalPinConfirmDescription =>
      'Wpisz PIN ponownie, aby upewnić się, że jest poprawny.';

  @override
  String get journalPinRequiredHint =>
      'PIN jest wymagany przy każdym otwarciu dziennika.';

  @override
  String get journalPinMismatchError =>
      'Kody PIN nie są zgodne. Spróbuj ponownie.';

  @override
  String get journalPinSetupFailedError =>
      'Nie udało się ustawić PIN-u. Spróbuj ponownie.';

  @override
  String get journalPinDeleteSemantics => 'Usuń cyfrę';

  @override
  String get journalEnterPinTitle => 'Wpisz PIN';

  @override
  String get journalEnterPinDescription => 'Wpisz PIN, aby odblokować dziennik';

  @override
  String get journalSecureLedgerTitle => 'Zabezpieczenia dziennika';

  @override
  String get journalProtectedTitle => 'Twój dziennik jest chroniony';

  @override
  String get journalProtectedDescription =>
      'PIN został utworzony. Twoje prywatne refleksje są teraz chronione.';

  @override
  String get journalProtectedCta => 'Zobacz dziennik';

  @override
  String get journalLockedAppBarTitle => 'Dostęp wstrzymany';

  @override
  String get journalLockedTitle => 'Dziennik zablokowany';

  @override
  String get journalLockedCountdownLabel =>
      'Zbyt wiele błędnych prób. Poczekaj:';

  @override
  String get journalLockedDescription =>
      'Ze względów bezpieczeństwa dostęp do dziennika jest tymczasowo zablokowany.';

  @override
  String get journalLockedBackHome => 'Wróć na stronę główną';

  @override
  String get journalForgotPin => 'Nie pamiętasz PIN-u?';

  @override
  String get journalResetPinAppBarTitle => 'Zresetuj PIN dziennika';

  @override
  String get journalResetPinTitle => 'Zresetuj PIN';

  @override
  String get journalResetPinDescription =>
      'Zaloguj się ponownie, aby utworzyć nowy PIN. Obecny PIN zostanie zastąpiony.';

  @override
  String get journalResetPinWarning =>
      'Ze względu na Twoją prywatność starego PIN-u nie można odzyskać po jego zastąpieniu.';

  @override
  String get journalPinWrongError => 'Nieprawidłowy PIN. Spróbuj ponownie.';

  @override
  String get journalReauthAccountMismatchError =>
      'To logowanie dotyczy innego konta. Zaloguj się na konto, którego dziennik chcesz odblokować.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pozostało $countString próby',
      many: 'Pozostało $countString prób',
      few: 'Pozostały $countString próby',
      one: 'Pozostała 1 próba',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Pozwól The Priest czytać Twój dziennik';

  @override
  String get journalAiOptinSubtitle =>
      'Dopasowuje interpretacje do Twoich wpisów.';

  @override
  String get journalAiOptinConsentTitle =>
      'Pozwolić The Priest czytać dziennik?';

  @override
  String get journalAiOptinConsentDescription =>
      'Czy pozwalasz The Priest czytać Twój dziennik, aby dopasować interpretacje? Możesz wyłączyć tę opcję w dowolnym momencie.';

  @override
  String get journalAiOptinConsentAccept => 'Zezwól';

  @override
  String get journalAiOptinConsentDecline => 'Nie teraz';

  @override
  String get journalChangePinTitle => 'Zmień PIN dziennika';

  @override
  String get journalChangePinCurrentStep => 'Wpisz obecny PIN';

  @override
  String get journalChangePinCurrentDescription =>
      'Potwierdź swoją tożsamość, zanim wybierzesz nowy PIN.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN dziennika został zmieniony';

  @override
  String get journalChangePinUpdatedDescription =>
      'Twój dziennik jest teraz chroniony nowym PIN-em.';

  @override
  String get journalChangePinUpdatedCta => 'Gotowe';

  @override
  String get journalChangePinMismatchError =>
      'Kody PIN nie są zgodne. Wpisz nowy PIN ponownie.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Obecny PIN jest nieprawidłowy.';

  @override
  String get journalChangePinSuccess => 'PIN dziennika został zmieniony.';

  @override
  String get journalChangePinForgotCta => 'Nie pamiętasz PIN-u?';

  @override
  String get journalReauthExpiredError =>
      'Potwierdzanie logowania trwało zbyt długo. Zaloguj się ponownie, aby zresetować PIN.';

  @override
  String get journalEmptyTitle => 'Twój dziennik czeka.';

  @override
  String get journalEmptyDescription =>
      'Zapisuj myśli, emocje, sny i refleksje. Każdy wpis staje się częścią Twojej osobistej drogi.';

  @override
  String get journalEmptyCta => 'Napisz pierwszy wpis';

  @override
  String get journalCalendarDayEmpty => 'Brak wpisów z tego dnia.';

  @override
  String get journalLockedPromptMessage =>
      'Wpisz PIN, aby uzyskać dostęp do tej funkcji.';

  @override
  String get journalLockedPromptCta => 'Wpisz PIN';

  @override
  String get journalLoadFailedMessage => 'Nie udało się wczytać dziennika.';

  @override
  String get journalRetryCta => 'Spróbuj ponownie';

  @override
  String get journalCalendarWeekdaySu => 'Nd';

  @override
  String get journalCalendarWeekdayMo => 'Pn';

  @override
  String get journalCalendarWeekdayTu => 'Wt';

  @override
  String get journalCalendarWeekdayWe => 'Śr';

  @override
  String get journalCalendarWeekdayTh => 'Cz';

  @override
  String get journalCalendarWeekdayFr => 'Pt';

  @override
  String get journalCalendarWeekdaySa => 'So';

  @override
  String get journalCalendarDayEntriesEmpty => 'Brak wpisów z tego dnia.';

  @override
  String get journalComposeWriteTitle => 'Napisz w dzienniku';

  @override
  String get journalComposeEditTitle => 'Edytuj wpis';

  @override
  String get journalComposeSave => 'Zapisz';

  @override
  String get journalComposeTitlePlaceholder => 'Tytuł';

  @override
  String get journalComposeBodyPlaceholder => 'Napisz, co masz na myśli...';

  @override
  String get journalDetailTitle => 'Zobacz wpis';

  @override
  String get journalDetailEditCta => 'Edytuj wpis';

  @override
  String get journalDeleteConfirmTitle => 'Usunąć wpis?';

  @override
  String get journalDeleteConfirmDescription =>
      'Ten wpis zostanie trwale usunięty z dziennika. Tej czynności nie można cofnąć.';

  @override
  String get journalDeleteConfirmCancelCta => 'Anuluj';

  @override
  String get journalDeleteConfirmCta => 'Usuń';

  @override
  String get journalSaveConfirmTitle => 'Wpis zapisany';

  @override
  String get journalSaveConfirmDescription =>
      'Twoja refleksja czeka, gdy zechcesz do niej wrócić.';

  @override
  String get journalSaveConfirmSaveCta => 'Zobacz wpis';

  @override
  String get journalSaveConfirmDiscardCta => 'Wróć do listy';

  @override
  String get journalCancelTitle => 'Odrzucić ten wpis?';

  @override
  String get journalCancelDescription =>
      'Odrzucenie wpisu spowoduje utratę niezapisanych zmian.';

  @override
  String get journalCancelKeepWritingCta => 'Pisz dalej';

  @override
  String get journalCancelDiscardCta => 'Odrzuć wpis';

  @override
  String get journalSaveSuccessMessage => 'Wpis został zapisany.';

  @override
  String get journalBodyCannotBeEmpty => 'Treść wpisu nie może być pusta.';

  @override
  String get journalTitleCannotBeEmpty => 'Tytuł wpisu nie może być pusty.';

  @override
  String get deleteJournalLabel => 'Usuń wpis';

  @override
  String get conversationAskTitle => 'Zapytaj The Priest';

  @override
  String get conversationAskDescription =>
      'Podziel się tym, co Cię nurtuje. The Priest poszuka w Twoim horoskopie wyjaśnień i wskazówek.';

  @override
  String get conversationAskPlaceholder => 'Zadaj pytanie...';

  @override
  String get conversationAskQuotaExhausted =>
      'Wykorzystano wszystkie pytania na dziś. Wróć jutro.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Wykorzystano wszystkie dzisiejsze pytania do The Priest';

  @override
  String get conversationAskQuotaUpgrade =>
      'Przejdź na Astara Pro, aby rozmawiać z The Priest i otrzymywać wskazówki tylko dla Ciebie.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Pozostałe pytania na dziś: $remaining/$total';
  }

  @override
  String get conversationAskSuggestions => 'Nie wiesz, o co zapytać?';

  @override
  String get conversationAskSendSemantics => 'Wyślij pytanie';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Historia, nieprzeczytana odpowiedź';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Czy dziś lepiej napisać wiadomość, czy spotkać się osobiście, by osiągnąć mój cel?';

  @override
  String get conversationGuideTravelOrSave =>
      'Czy w najbliższym czasie lepiej podróżować, czy oszczędzać?';

  @override
  String get conversationGuideExReturn => 'Czy moja dawna miłość może wrócić?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Historia';

  @override
  String get conversationQuestionsTitle => 'Pytanie';

  @override
  String get askLetterListTitle => 'Twoje listy';

  @override
  String get askLetterListSubtitle => 'Skrzynka wskazówek wedyjskich';

  @override
  String get askLetterListToday => 'Dzisiaj';

  @override
  String get askLetterListYesterday => 'Wczoraj';

  @override
  String get askLetterListEmpty => 'Tutaj pojawią się Twoje listy.';

  @override
  String get askLetterListComposeSemantics => 'Zapytaj The Priest';

  @override
  String get conversationListEmptyTitle => 'Twoja skrzynka jest cicha.';

  @override
  String get conversationListEmptyDescription =>
      'Wyślij pierwsze pytanie, aby otrzymać odpowiedź od The Priest.';

  @override
  String get conversationListStartAsking => 'Zadaj pierwsze pytanie';

  @override
  String get conversationSuggestionTopicGeneral => 'Ogólne';

  @override
  String get conversationSuggestionTopicSelf => 'Ja';

  @override
  String get conversationSuggestionTopicLove => 'Miłość';

  @override
  String get conversationSuggestionTopicSocial => 'Relacje społeczne';

  @override
  String get conversationSuggestionTopicWork => 'Praca';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Jakie niespodziewane zwroty mogą pojawić się w tym tygodniu i jak się do nich przygotować?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Mam dziś przed sobą coś ważnego. Jaka energia mi sprzyja?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Jak zaplanować tydzień, aby najlepiej wykorzystać sprzyjające dni?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Na czym jednym warto się skupić, aby jutrzejszy dzień był udany?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Jaki temat przewija się przez mój tydzień i na co warto zwrócić uwagę?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Gdzie czekają mnie punkty zwrotne w pozostałej części tego roku?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Rozważam ważną życiową decyzję. Kiedy najłatwiej będzie mi jasno ją ocenić?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Marzy mi się wyjazd. Która część roku najlepiej sprzyja podróży?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Myślę o nowym początku w innym mieście. Czy to właściwy moment?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Co warto rozważyć, zanim zapuszczę korzenie we własnym domu?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Rozważam duży zakup. Zdecydować się teraz czy jeszcze poczekać?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Chcę odświeżyć swój wygląd. Czy to dobry moment na zmianę?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Który etap mojego życia przyniesie najwięcej rozwoju i satysfakcji?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Ciągle trafiam w tę samą sytuację. Jaki wzorzec mam przełamać?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Przechodzę trudny okres. Co pomoże mi wyjść na prostą?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Tak wiele zmienia się teraz w moim życiu. Co może dać mi oparcie?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Dobrze mi się układa. Jak zadbać o ten pomyślny okres?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Wciąż myślę o dzisiejszym śnie. Jakie przesłanie może zawierać?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Jakie drobne rytuały lub szczęśliwe symbole mogą dodać mi energii w tym tygodniu?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Czego mam nauczyć się w tym roku?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Kim jestem w głębi siebie, poza rolami, które pełnię na co dzień?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Których naturalnych zdolności nie wykorzystuję i jakie nawyki mnie hamują?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Co pomoże mi bardziej sobie ufać i pozostać wiernym własnej tożsamości?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Trudno mi polubić niektóre części siebie. Jak mogę je zaakceptować?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'W którym obszarze życia czas na kolejny krok w rozwoju?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Co naprawdę daje mi radość i jak znaleźć na to więcej miejsca?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Mam skłonność do nadmiernego analizowania wyborów. Jak podejmować decyzje z większą lekkością?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Jak odróżnić intuicję od lęku?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Jaka wyciszająca praktyka najlepiej uspokoi mój umysł?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'O jakiej porze dnia najłatwiej odnajduję wewnętrzną równowagę?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Mój nastrój często się zmienia. Co pomoże mi zachować codzienną równowagę?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Brakuje mi energii do działania. Co może na nowo rozbudzić moją motywację?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Przytłacza mnie wszystko, z czym muszę sobie radzić. Jak mogę zmniejszyć ten ciężar?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Ostatnio brakuje mi poczucia kierunku. Jaki mały krok pomoże je odzyskać?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Jaki sposób odpoczynku po stresującym dniu będzie dla mnie najzdrowszy?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Jaka codzienna rutyna pomoże mi czuć się najlepiej?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Co tak naprawdę kryje się za moim stosunkiem do pieniędzy?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Co mój horoskop urodzeniowy mówi o moich potrzebach emocjonalnych?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Jak okazywać sobie więcej życzliwości, gdy popełniam błędy?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Jakie nawyki dbania o siebie najlepiej pasują do mojego horoskopu?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Który okres mojego życia najbardziej sprzyja znalezieniu głębokiej miłości?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Czy w nadchodzących miesiącach miłość pojawi się w moim życiu?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Co czeka moje serce w ciągu najbliższych dwunastu miesięcy?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Co może utrudniać mi znalezienie właściwej osoby?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Czy ktoś w moim otoczeniu może żywić uczucia, których nie dostrzegam?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Niedawno w moim życiu pojawiła się intrygująca osoba. Czy warto rozwijać tę znajomość?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Czy moja przyszła druga połowa może już należeć do grona moich znajomych?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Ukrywam przed kimś swoje uczucia. Jak się otworzyć?';

  @override
  String get conversationSuggestionLoveDate =>
      'Jaka randka pomoże mi nawiązać prawdziwą więź?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Jakich cech szukać w osobie, z którą chcę dzielić życie?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'W czym naturalnie pasujemy do siebie w związku, a gdzie pojawiają się tarcia?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Jak możemy się do siebie zbliżyć i zbudować coś głębszego?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Jakie nawyki mogą niepostrzeżenie szkodzić mojemu związkowi?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Czy oboje pragniemy podobnej wspólnej przyszłości?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Ostatnio coś się między nami zmieniło. Jak odzyskać bliskość w związku?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Raz jesteśmy blisko, raz się oddalamy. Co kryje się za tym przyciąganiem i odpychaniem?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Czy jesteśmy gotowi razem zamieszkać?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Kiedy na mojej drodze może pojawić się małżeństwo?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Czego poprzedni związek może mnie nauczyć o moich potrzebach w miłości?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Rozstanie wciąż boli. Co pomoże mi odzyskać równowagę?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Które relacje mnie wspierają, a które odbierają mi siły?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Często rozczarowuję się ludźmi. Czy moje oczekiwania są realistyczne?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Jakie pierwsze wrażenie robię na innych?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Mam zaproszenie na spotkanie. Czy warto się pojawić?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Jak rozmawiać o pieniądzach z przyjaciółmi, nie szkodząc przyjaźni?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Potrzebuję wsparcia, ale trudno mi o nie poprosić. Jak to zrobić?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Rodzina ma wobec mnie plany, które do mnie nie pasują. Jak opowiedzieć jej o własnej drodze?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Jak łatwiej nawiązywać nowe przyjaźnie?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Z jakimi ludźmi najłatwiej mi się zaprzyjaźnić?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Jak lepiej wspierać przyjaciół, na których mi zależy?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Między mną a bliską osobą doszło do kłótni. Jak możemy się pogodzić?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Jak poprawić relacje z rodziną?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Jak radzić sobie z napięciami w relacjach z krewnymi lub teściami?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Jak stawiać granice, nie raniąc bliskich?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Dlaczego czasem czuję samotność nawet wśród ludzi?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Jak jaśniej wyrażać innym swoje myśli i uczucia?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Ktoś okazuje mi zainteresowanie, którego nie odwzajemniam. Jak delikatnie odmówić?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Czy to dobry moment, by dołączyć do nowej społeczności, klubu lub grupy?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Kiedy warto zaplanować spotkanie rodzinne lub zjazd dawnych przyjaciół?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Jak mogę odwdzięczyć się ludziom i społeczności wokół mnie?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Co mogę zrobić w tym roku, aby rozwinąć karierę?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Czy to dobry moment, by poprosić o podwyżkę?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Moja obecna praca już mnie nie cieszy. Jaka praca dałaby mi poczucie sensu?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Waham się, czy zostać w pracy, czy odejść. Co warto rozważyć?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Jak sprawić, by kolejne poszukiwanie pracy przebiegło pomyślnie?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Jak zbudować lepszą relację zawodową z przełożonym?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Mam propozycję objęcia wyższego stanowiska, ale martwię się reakcją zespołu. Jak do tego podejść?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Jaki jest mój naturalny styl przywództwa i jak wydobyć z zespołu to, co najlepsze?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Jak sprawić, by moje pomysły były słyszane w pracy?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Jaki jest ogólny kierunek mojej kariery w tym roku?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Jaki rodzaj pracy pasuje do moich naturalnych zdolności?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Czy mam predyspozycje do pracy na własny rachunek?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Mam pomysł na biznes. Czy to dobry moment, by go rozpocząć?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Co warto przemyśleć przed założeniem firmy ze znajomą osobą?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Moja firma przechodzi zastój. Co pomoże jej odzyskać tempo?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Czy powrót do nauki da mojej karierze potrzebny impuls?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Jak uczyć się w sposób zgodny z tym, jak działa mój umysł?';

  @override
  String get conversationSuggestionWorkExam =>
      'Zbliża się ważny egzamin. Jak zachować spokój i dać z siebie wszystko?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Jakie kroki pomogą mi poczuć większe bezpieczeństwo finansowe?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Mam odłożone pieniądze. Jak podejść do pomnażania oszczędności?';

  @override
  String get conversationComposeDescription =>
      'Podziel się tym, co masz na myśli. The Priest wykorzysta Twój horoskop, aby nadać temu kontekst i zaproponować wskazówki.';

  @override
  String get conversationComposePlaceholder => 'Wpisz pytanie...';

  @override
  String get conversationComposeQuoteLabel => 'Pytanie do The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Usuń cytat';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Cytat: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Nie udało się wczytać rozmów.';

  @override
  String get conversationListErrorDescription =>
      'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get conversationListRetry => 'Spróbuj ponownie';

  @override
  String get conversationComposeLocationUnavailable =>
      'Nie udało się ustalić Twojej lokalizacji. Włącz dostęp do lokalizacji i spróbuj ponownie.';

  @override
  String get conversationDetailYourLabel => 'Ty';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest czyta';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Analizujemy Twój horoskop, szukając kontekstu i wskazówek';

  @override
  String get conversationWaitingReviewingShared =>
      'Przyglądamy się bliżej temu, czym się dzielisz';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Poznajemy to, co jest dla Ciebie ważne';

  @override
  String get conversationWaitingConnectingInformation =>
      'Łączymy podane informacje';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Rozważamy różne spojrzenia na Twoje pytanie';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Zbieramy najważniejsze punkty';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Przygotowujemy odpowiedź dla Ciebie';

  @override
  String get conversationWaitingReadingChart =>
      'Odczytujemy Twój horoskop urodzeniowy';

  @override
  String get conversationWaitingQuestionInChart =>
      'Analizujemy pytanie w kontekście Twojego horoskopu';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Łączymy elementy Twojego horoskopu urodzeniowego';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Szukamy istotnych powiązań w Twoim horoskopie';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Analizujemy główne tematy Twojego horoskopu urodzeniowego';

  @override
  String get conversationWaitingChartAndInterest =>
      'Łączymy Twój horoskop z tym, co jest dla Ciebie ważne';

  @override
  String get conversationWaitingChartPerspectives =>
      'Szukamy dodatkowych perspektyw w Twoim horoskopie';

  @override
  String get conversationWaitingChartConsiderations =>
      'Szukamy w horoskopie kwestii wartych rozważenia';

  @override
  String get conversationWaitingDistillingUseful =>
      'Wybieramy to, co może Ci się przydać';

  @override
  String get conversationWaitingConnectingContext =>
      'Łączymy spostrzeżenia z Twoją sytuacją';

  @override
  String get conversationWaitingClearExplanation =>
      'Szukamy jasnego i przystępnego wyjaśnienia';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Zbieramy spostrzeżenia i wskazówki dla Ciebie';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Rozważamy sugestie dopasowane do Twojej sytuacji';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Porządkujemy najważniejsze punkty odpowiedzi';

  @override
  String get conversationDetailIncomplete => 'Niepełna odpowiedź';

  @override
  String get conversationDetailGenerationFailed =>
      'Nie udało się wygenerować odpowiedzi.';

  @override
  String get conversationDetailRetryGeneration => 'Zapytaj ponownie';

  @override
  String get conversationDetailReconnecting => 'Próbujemy ponownie połączyć...';

  @override
  String get conversationDetailOffline =>
      'Oglądasz zapisane wiadomości. Połącz się ponownie, aby wczytać najnowszą odpowiedź.';

  @override
  String get conversationDetailLoadingOlder =>
      'Wczytywanie starszych wiadomości';

  @override
  String get conversationDetailRetryOlder => 'Spróbuj ponownie';

  @override
  String get conversationDetailJumpToLatest => 'Przejdź do najnowszych';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Nie udało się wczytać tej rozmowy.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get conversationDetailRetry => 'Spróbuj ponownie';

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
  String get settingsAstrologySystemTitle => 'System astrologiczny';

  @override
  String get settingsNotificationsTitle => 'Powiadomienia';

  @override
  String get settingsNotificationsStatusChecking => 'Sprawdzanie…';

  @override
  String get settingsNotificationsStatusEnabled => 'Włączone';

  @override
  String get settingsNotificationsStatusProvisional => 'Tymczasowo dozwolone';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Nie ustawiono';

  @override
  String get settingsNotificationsStatusDisabled => 'Wyłączone';

  @override
  String get settingsNotificationsStatusUnavailable => 'Niedostępne';

  @override
  String get westernDescription =>
      'Astrologia syderyczna w nowoczesnym, zachodnim ujęciu. Skupia się na osobowości, głębi emocjonalnej, relacjach i wzajemnym oddziaływaniu planet';

  @override
  String get westernSystemName => 'Astrologia syderyczna';

  @override
  String get vedicDescription =>
      'Astrologia wedyjska (dźjotisz) skupiona na nakszatrach, daszach, cyklach życia i czasie występowania ważnych tematów';

  @override
  String get settingsReadingVoiceTitle => 'Głos interpretacji';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Poetycki gawędziarz';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Wybierz archetyp, który nada ton Twojej interpretacji astrologicznej';

  @override
  String get settingsReadingDepthTitle => 'Szczegółowość interpretacji';

  @override
  String get settingsReadingDepthBalanced => 'Zrównoważona';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Wybierz poziom duchowej szczegółowości tworzonej Mapy życia';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN zabezpieczający dziennik';

  @override
  String get settingsJournalSecurityPinCreate => 'Utwórz PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Zmień PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'SUBSKRYPCJA I PORTFEL';

  @override
  String get settingsCurrentSubscriptionTitle => 'Obecna subskrypcja';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Bezpłatna (aktywna)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (aktywna)';

  @override
  String get settingsRestorePurchasesTitle => 'Przywróć zakupy';

  @override
  String get settingsLegalsSectionTitle => 'INFORMACJE PRAWNE';

  @override
  String get settingsTermsAndConditionsTitle => 'Regulamin';

  @override
  String get settingsPrivacyPolicyTitle => 'Polityka prywatności';

  @override
  String get settingsLogoutTitle => 'Wyloguj się';

  @override
  String get settingsDeleteAccountTitle => 'Usuń konto';

  @override
  String get settingsLanguageTitle => 'Język';

  @override
  String get settingsLanguageOptionEnglish => 'Angielski';

  @override
  String get settingsLanguageOptionVietnamese => 'Wietnamski';

  @override
  String get somethingWentWrong => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get updateSuccess => 'Zaktualizowano.';

  @override
  String get logoutConfirmTitle => 'Wylogować się na teraz?';

  @override
  String get logoutConfirmDescription =>
      'Możesz zalogować się ponownie w dowolnym momencie. Twój dziennik, interpretacje i historia pozostaną bezpieczne.';

  @override
  String get logoutConfirmStay => 'Zostań';

  @override
  String get deleteAccountConfirmTitle => 'Usunąć konto?';

  @override
  String get deleteAccountConfirmDescription =>
      'Twoje konto zostanie teraz dezaktywowane, a po 30 dniach trwale usunięte. Zaloguj się wcześniej i potwierdź reaktywację, aby anulować usunięcie. Po 30 dniach utracisz:';

  @override
  String get deleteAccountJournalData =>
      'Wszystkie własne wpisy i notatki w dzienniku';

  @override
  String get deleteAccountAskHistory => 'Całą historię pytań astrologicznych';

  @override
  String get deleteAccountSubscriptionData => 'Dane subskrypcji';

  @override
  String get deleteAccountPermanently => 'Usuń konto za 30 dni';

  @override
  String get reactivateAccountTitle => 'Reaktywować konto?';

  @override
  String get reactivateAccountDescription =>
      'Zaplanowano usunięcie Twojego konta. Kontynuowanie przywróci jego aktywność, anuluje żądanie usunięcia i zatrzyma odliczanie 30 dni. Twój dziennik i interpretacje pozostaną dostępne.';

  @override
  String get reactivateAccountConfirm => 'Reaktywuj i zaloguj się';

  @override
  String get reactivateAccountCancel => 'Pozostaw zaplanowane usunięcie';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get deleteAccountSuccess =>
      'Konto zostało dezaktywowane i zostanie usunięte za 30 dni.';

  @override
  String get logoutSuccess => 'Wylogowano pomyślnie.';

  @override
  String get conversationLocationPermissionTitle =>
      'Zezwól na lokalizację, aby zapytać The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Twoja lokalizacja pomaga The Priest udzielać wskazówek dopasowanych do miejsca, w którym jesteś. Pytanie i jego opis pozostaną tutaj i nie zostaną wysłane, dopóki nie zezwolisz na dostęp do lokalizacji.';

  @override
  String get conversationLocationPermissionAction => 'Zezwól na lokalizację';

  @override
  String get conversationLocationSettingsDescription =>
      'Dostęp do lokalizacji jest wyłączony dla Astary. Włącz go w Ustawieniach i wróć, aby kontynuować. Pytanie i jego opis pozostaną tutaj do czasu udzielenia dostępu.';

  @override
  String get onboardingLocationTitle => 'Zanim zaczniemy';

  @override
  String get onboardingLocationDescription =>
      'Możemy czasem poprosić o Twoją lokalizację, aby zwiększyć dokładność interpretacji. Nigdy nie udostępnimy ani nie sprzedamy Twojej lokalizacji osobom trzecim.';

  @override
  String get onboardingLocationAllow => 'Zezwól';

  @override
  String get onboardingLocationSkip => 'Pomiń na razie';

  @override
  String get locationPermissionSettingsTitle => 'Włącz dostęp do lokalizacji';

  @override
  String get locationPermissionSettingsDescription =>
      'Lokalizacja jest wyłączona dla Astary. Włącz ją w Ustawieniach, aby interpretacje uwzględniały miejsce, w którym jesteś.';

  @override
  String get locationPermissionSettingsOpenAction => 'Otwórz Ustawienia';

  @override
  String get locationPermissionSettingsDismiss => 'Nie teraz';

  @override
  String get notificationPermissionSettingsTitle => 'Włącz powiadomienia';

  @override
  String get notificationPermissionSettingsDescription =>
      'Powiadomienia są wyłączone dla Astary. Włącz je w Ustawieniach, aby być na bieżąco.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Otwórz Ustawienia';

  @override
  String get rectificationScreenTitle => 'Rektyfikacja godziny urodzenia';

  @override
  String get rectificationIntroParagraph1 =>
      'Dokładna godzina urodzenia zwiększa precyzję horoskopu urodzeniowego i Mapy życia.';

  @override
  String get rectificationIntroParagraph2 =>
      'Nasza sztuczna inteligencja porównuje ważne wydarzenia z Twojej przeszłości, aby oszacować godzinę urodzenia najlepiej pasującą do dostępnych informacji.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Pierwsza rektyfikacja jest całkowicie bezpłatna.';

  @override
  String get rectificationIntroStartButton => 'Rozpocznij';

  @override
  String get rectificationScreeningStepLabel => 'KROK 1/2: WSTĘPNA OCENA';

  @override
  String get rectificationScreeningTitle => 'Czy znasz godzinę urodzenia?';

  @override
  String get rectificationScreeningSubtitle =>
      'Ta informacja pomaga sztucznej inteligencji wybrać właściwy kierunek analizy.';

  @override
  String get rectificationScreeningRangeTitle => 'Znam tylko przedział godzin';

  @override
  String get rectificationScreeningRangeFromLabel => 'Od';

  @override
  String get rectificationScreeningRangeToLabel => 'Do';

  @override
  String get rectificationScreeningRangeError =>
      'Przedział musi być dłuższy niż 0 i nie przekraczać 4 godzin.';

  @override
  String get rectificationScreeningNoteAdd => 'Dodaj notatkę';

  @override
  String get rectificationScreeningNoteHide => 'Ukryj notatkę';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Np.: Mama mówiła, że moje narodziny przypadły w porze obiadu, mniej więcej między 11:00 a 13:00.';

  @override
  String get rectificationScreeningContinueButton => 'Kontynuuj';

  @override
  String get rectificationQaStepLabel => 'KROK 2/2: INFORMACJE';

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
      'Analizuje Twój horoskop urodzeniowy';

  @override
  String get rectificationQaComposerPlaceholder => 'Wpisz odpowiedź...';

  @override
  String get rectificationQaWaitingLabel =>
      'The Priest odczytuje Twój horoskop';

  @override
  String get rectificationQaQuotaExhausted =>
      'Rektyfikacja na ten miesiąc została wykorzystana. Wróć w przyszłym miesiącu, aby ponownie uściślić godzinę urodzenia.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Bezpłatna rektyfikacja dla tego konta została już wykorzystana. Przejdź na Pro, aby ponownie uściślić godzinę urodzenia.';

  @override
  String get rectificationQaResultLabel => 'Wstępny wynik';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendent / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Zastosuj';

  @override
  String get rectificationQaResultSkipButton => 'Pomiń';

  @override
  String get rectificationApplySheetTimeLabel => 'Wybrana godzina urodzenia';

  @override
  String get rectificationApplySheetWarning =>
      'Wybraną godzinę możesz zmienić w ciągu 2 dni. Później horoskop zostanie zablokowany, a uściślenie godziny będzie wymagało nowej rektyfikacji.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 dni';

  @override
  String get rectificationApplySheetConfirmButton => 'Potwierdź i zastosuj';

  @override
  String get rectificationApplySheetBackButton => 'Wróć';

  @override
  String get rectificationApplyToastSuccess =>
      'Mapa życia odblokowana! Masz 2 dni na bezpłatny wybór innej opcji.';

  @override
  String get rectificationSwapCountdownLabel => 'Pozostały czas na zmianę';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days d';
  }

  @override
  String get rectificationSwapExplanation =>
      'Nadal trwa 2-dniowy okres bezpłatnej zmiany. Jeśli chcesz wprowadzić korektę, wybierz poniżej inną opcję:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'Pewność: $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Zastosuj nową opcję';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'A może chcesz zacząć od nowa?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Powtórz rektyfikację';

  @override
  String get currentSubscriptionTitle => 'Twoja subskrypcja';

  @override
  String get currentSubscriptionSubtitle =>
      'Zarządzaj planem i sprawdź, co obejmuje';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro miesięcznie';

  @override
  String get currentSubscriptionPlanYearly => 'Pro rocznie';

  @override
  String get currentSubscriptionStatusActive => 'AKTYWNA';

  @override
  String get currentSubscriptionStatusGracePeriod => 'OKRES KARENCJI';

  @override
  String get currentSubscriptionStatusBillingRetry => 'PONOWIENIE PŁATNOŚCI';

  @override
  String get currentSubscriptionStatusExpired => 'WYGASŁA';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Następne odnowienie: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Wygasa: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ miesiąc';

  @override
  String get currentSubscriptionPerYear => '/ rok';

  @override
  String get currentSubscriptionThanks =>
      'Twój dostęp Pro jest w pełni aktywny. Dziękujemy, że jesteś częścią Astary.';

  @override
  String get currentSubscriptionIncludedFeatures => 'FUNKCJE ZAWARTE W PRO';

  @override
  String get currentSubscriptionPurchased =>
      'Masz Pro. Wszystkie funkcje premium są odblokowane.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Nielimitowane interpretacje dźjotiszy w wersji audio';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Dogłębne interpretacje horoskopu urodzeniowego';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Priorytetowa pomoc i wskazówki astrologa';

  @override
  String get vedicProAdFreeEnvironment => 'Bez reklam';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Szyfrowana kopia zapasowa i synchronizacja dziennika offline';

  @override
  String get journalSignInToReset => 'Zaloguj się, aby zresetować';

  @override
  String get journalResetSuccessTitle => 'PIN został zresetowany';

  @override
  String get journalResetSuccessDescription =>
      'Nowy PIN jest gotowy. Możesz nim teraz otworzyć dziennik.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'PIN dziennika został zmieniony. Przy następnym odblokowaniu użyj nowego PIN-u.';

  @override
  String get journalBackToSettings => 'Wróć do ustawień';

  @override
  String get userNotAuthenticated => 'Użytkownik nie jest uwierzytelniony';

  @override
  String get commonSendFailedRetry => 'Nie udało się wysłać, ponów próbę';

  @override
  String get commonSending => 'Wysyłanie';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny',
      many: '$count godzin',
      few: '$count godziny',
      one: '1 godzina',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Przywróć dostęp';

  @override
  String get recoverCosmicAccessDescription =>
      'Masz już zakup Pro na tym koncie App Store lub poprzednim urządzeniu? Dotknij poniżej, aby przywrócić i zweryfikować zakupy.';

  @override
  String get synastryWindowOneYear => 'Najbliższy rok';

  @override
  String get synastryWindowThreeYears => '± 3 lata';

  @override
  String get synastryWindowSevenYears => 'Najbliższe 7 lat';

  @override
  String get synastryEmptyProfiles =>
      'Dodaj drugą osobę, aby odkryć Wasze dopasowanie.';

  @override
  String get synastryAddProfile => 'Dodaj drugą osobę';

  @override
  String get synastryIntentLabel => 'Cel relacji';

  @override
  String get synastryIntentLove => 'Miłość';

  @override
  String get synastryIntentFriendship => 'Przyjaźń';

  @override
  String get synastryIntentPartnership => 'Partnerstwo';

  @override
  String get synastrySubmit => 'Sprawdź dopasowanie';

  @override
  String synastryRemaining(int count) {
    return 'Pozostałe interpretacje: $count';
  }

  @override
  String get synastryScreenTitle => 'Zgodność horoskopów';

  @override
  String get synastryScreenSubtitle =>
      'Porównaj dwa horoskopy urodzeniowe według zasad Kundli Milan, aby poznać wzorce Waszego dopasowania.';

  @override
  String get synastryOwnChartLabel => 'Twój horoskop';

  @override
  String get synastryPartnerChartLabel => 'Horoskop drugiej osoby';

  @override
  String get synastryAddChartAction => 'Dodaj';

  @override
  String get synastryFeatureCompatibilityPoints => 'Punkty zgodności';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Koniunkcje planetarne';

  @override
  String get synastryFeatureKarmicBonding =>
      'Wskaźniki więzi duchowej i karmicznej';

  @override
  String get synastryFeatureSealedRemedies =>
      'Zapieczętowane zalecenia astrologiczne od The Priest';

  @override
  String get synastryHistoryTitle => 'Sprawdzone osoby';

  @override
  String synastryProfileCapFree(int count) {
    return 'Osiągnięto limit $count profili w planie bezpłatnym.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Przejdź na Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Osiągnięto limit $count profili w planie Pro.';
  }

  @override
  String get synastryReadingPendingLabel => 'Ładowanie';

  @override
  String get synastryBirthDateHint => 'DD / MM / RRRR';

  @override
  String get synastryBirthTimeHint => 'GG : MM';

  @override
  String get synastryWindowLabel => 'Zakres interpretacji';

  @override
  String get synastrySheetTitle => 'Dodaj nową osobę';

  @override
  String get synastrySheetSubtitle =>
      'Podaj dokładne dane urodzenia, aby uzyskać precyzyjne obliczenia zgodności Ashtakoota.';

  @override
  String get synastryBirthDateLabel => 'Data urodzenia';

  @override
  String get synastryBirthTimeLabel => 'Godzina urodzenia';

  @override
  String get synastrySaveProfile => 'Zapisz osobę';

  @override
  String get synastryPendingTitle => 'Analizujemy dopasowanie...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest odczytuje i łączy szczegóły, aby przygotować osobistą interpretację. Może to potrwać kilka minut!';

  @override
  String get synastryPendingPreparationTitle => 'Zbieramy szczegóły';

  @override
  String get synastryPendingPreparationDescription =>
      'Porównujemy dane o Waszym dopasowaniu';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Porządkujemy dane obu osób';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Zestawiamy oba horoskopy';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Przygotowujemy dane do interpretacji';

  @override
  String get synastryPendingNarrativeTitle => 'Odczytujemy Wasze dopasowanie';

  @override
  String get synastryPendingNarrativeDescription =>
      'Łączymy elementy interpretacji';

  @override
  String get synastryPendingNarrativeDescription2 => 'Sprawdzamy, co Was łączy';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Analizujemy podobieństwa i różnice';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Przyglądamy się Waszej relacji';

  @override
  String get synastryPendingFinalizationTitle => 'Kończymy';

  @override
  String get synastryPendingFinalizationDescription =>
      'Wynik zostanie zapisany w Powiadomieniach';

  @override
  String get synastryPendingLeaveHint =>
      'Możesz opuścić tę stronę i wrócić później.';

  @override
  String get welcomeToPro => 'Witaj w Astara Pro';

  @override
  String get synastryViewLabel => 'Zobacz synastrię';

  @override
  String get lifeAspectUnlockReadingButton => 'Odblokuj pełną interpretację';

  @override
  String get synastryLockedUnlockButton => 'Odblokuj pełny list';

  @override
  String get synastryLettersScreenTitle => 'Listy';

  @override
  String get synastryLettersEmpty =>
      'Nie masz jeszcze listów o dopasowaniu. Zacznij od synastrii.';

  @override
  String get synastryLettersErrorTitle => 'Nie udało się wczytać listów.';

  @override
  String get synastryLettersErrorDescription =>
      'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get synastryLettersRetry => 'Spróbuj ponownie';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'List o dopasowaniu — $intent, osoba: $name';
  }

  @override
  String get synastryLetterStateSealed => 'Zapieczętowany';

  @override
  String get synastryLetterStateOpened => 'Otwarty';

  @override
  String get synastryLetterStateLocked =>
      'Twój plan wygasł. Odnów go, aby odblokować ten list.';

  @override
  String get synastryResultScreenTitle => 'Wynik synastrii';

  @override
  String get synastryResultSealedTitle => 'Dotknij, aby otworzyć interpretację';

  @override
  String get synastryResultSealedSubtitle =>
      'Odkryj, co gwiazdy mówią o Waszej więzi.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Nie udało się otworzyć tego listu.';

  @override
  String get synastryReadingScreenTitle => 'Zapieczętowany list o dopasowaniu';

  @override
  String get synastryReadingTabOverview => 'Przegląd';

  @override
  String get synastryReadingTabScore => 'Wynik zgodności';

  @override
  String get synastryReadingHighlightsHeading => 'Najważniejsze wnioski';

  @override
  String get synastryReadingKootaHeading =>
      'Szczegóły Ashta Koota (8 kryteriów)';

  @override
  String get synastryReadingLockedTitle => 'Ten list jest zablokowany';

  @override
  String get synastryReadingLockedDescription =>
      'Przejdź na Pro, aby ponownie przeczytać ten list o dopasowaniu.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Ścisłe koniunkcje';

  @override
  String get synastryReadingOverviewLabel => 'Astrologiczny przegląd synastrii';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Twój ascendent jest w znaku $signA\nAscendent drugiej osoby ($partnerName) jest w znaku $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Relacja władców ascendentów, druga osoba: $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Ten sam władca';

  @override
  String get synastryLordRelationshipFriend => 'Przyjazne planety władające';

  @override
  String get synastryLordRelationshipEnemy => 'Wrogie planety władające';

  @override
  String get synastryLordRelationshipNeutral => 'Neutralne planety władające';

  @override
  String get synastryReadingLagnaSameSign => 'Ten sam znak ascendentu';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Ścieżka stacji księżycowych';

  @override
  String get synastryDashaTagSupportive => 'Sprzyjający';

  @override
  String get synastryDashaTagNeutral => 'Neutralny';

  @override
  String get synastryDashaTagCaution => 'Ostrożność';

  @override
  String get synastryDashaJourneyThisYear => 'Droga Waszej relacji w tym roku';

  @override
  String get synastryDashaLevelMajor => 'Główny';

  @override
  String get synastryDashaLevelSub => 'Podokres';

  @override
  String get synastryDashaLevelSubSub => 'Dalszy podokres';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdarzenia',
      many: '$count zdarzeń',
      few: '$count zdarzenia',
      one: '1 zdarzenie',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Wyjątkowo silna';

  @override
  String get synastryConjunctionStrengthStrong => 'Silne przyciąganie';

  @override
  String get synastryConjunctionStrengthModerate => 'Stały wpływ';

  @override
  String get synastrySubmissionSuccess => 'Profil został utworzony';

  @override
  String get synastryKootaSocialArchetype => 'Archetyp społeczny';

  @override
  String get synastryKootaMutualAttractionType => 'Typ wzajemnego przyciągania';

  @override
  String get synastryKootaLunarFortuneCycle => 'Księżycowy cykl pomyślności';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Typ zgodności instynktownej';

  @override
  String get synastryKootaMentalRapport => 'Porozumienie umysłowe';

  @override
  String get synastryKootaTemperamentGroup => 'Grupa temperamentu';

  @override
  String get synastryKootaMoonSignHarmony => 'Harmonia znaków Księżyca';

  @override
  String get synastryKootaElementalChannel => 'Kanał żywiołu';

  @override
  String get synastryKootaUnknown => 'Czynnik zgodności';

  @override
  String get contentReadingLoadFailedTitle =>
      'Nie udało się wczytać interpretacji';

  @override
  String get contentReadingLoadFailedDescription =>
      'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get calendarPersonalPhases => 'Osobiste fazy';

  @override
  String get calendarPersonalIntervals => 'Pierwotne osobiste przedziały';

  @override
  String get calendarMuhurtaWindows => 'Godziny dla wybranego celu';

  @override
  String calendarQuoteOmittedHours(int count) {
    return 'W cytacie pominięto okna czasowe: $count.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return 'W cytacie pominięto przedziały: $count.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Kontynuować bez godziny urodzenia?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Możesz teraz kontynuować. Później ustal i zastosuj godzinę urodzenia w Cyklach, aby odblokować Mapę Życia.';

  @override
  String get onboardingUnknownTimeAgree => 'Zgadzam się';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Ustal godzinę urodzenia';

  @override
  String get nakshatraAshwini => 'Ashwini (Uzdrawianie & Odnowa)';

  @override
  String get nakshatraBharani => 'Bharani (Dźwiganie & Przemiana)';

  @override
  String get nakshatraKrittika => 'Krittika (Cięcie & Oczyszczenie)';

  @override
  String get nakshatraRohini => 'Rohini (Wzrost & Płodność)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Poszukiwanie & Odkrywanie)';

  @override
  String get nakshatraArdra => 'Ardra (Burza & Przemiana)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Odnowa & Powrót)';

  @override
  String get nakshatraPushya => 'Pushya (Odżywianie & Wzrost)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Uścisk & Więź)';

  @override
  String get nakshatraMagha => 'Magha (Królewskość & Przodkowie)';

  @override
  String get nakshatraPurvaPhalguni =>
      'Purva Phalguni (Przyjemność & Kreatywność)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Partnerstwo & Zaangażowanie)';

  @override
  String get nakshatraHasta => 'Hasta (Umiejętności & Rzemiosło)';

  @override
  String get nakshatraChitra => 'Chitra (Piękno & Blask)';

  @override
  String get nakshatraSwati => 'Swati (Niezależność & Wolność)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambicja & Osiągnięcie)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Przyjaźń & Oddanie)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Przywództwo & Autorytet)';

  @override
  String get nakshatraMula => 'Mula (Korzenie & Początki)';

  @override
  String get nakshatraPurvaAshadha =>
      'Purva Ashadha (Determinacja & Zwycięstwo)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Wytrwałość & Triumf)';

  @override
  String get nakshatraShravana => 'Shravana (Słuchanie & Nauka)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Bogactwo & Rytm)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Uzdrawianie & Tajemnica)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Głębia & Mądrość)';

  @override
  String get nakshatraRevati => 'Revati (Dobrobyt & Ochrona)';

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
