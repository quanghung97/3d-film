// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get homeViewPaywall => 'Voir les offres';

  @override
  String homeGreeting(String name) {
    return 'Bonjour, $name !';
  }

  @override
  String get homeGreetingFallback => 'Bonjour !';

  @override
  String get homeUpcomingPlay => 'Lire';

  @override
  String get homeUpcomingTitle => 'Événement à venir';

  @override
  String get homeChatWithPriest => 'Discuter avec The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Aucun transit majeur dans les 3 prochains mois.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Impossible de charger vos prochains transits. Veuillez réessayer.';

  @override
  String get homeTransitOrbitLabel => 'Chronologie des transits';

  @override
  String get homeTransitOrbitToday => 'En cours';

  @override
  String get homeTransitOrbitTimingPast => 'Passé';

  @override
  String get homeTransitOrbitTimingOngoing => 'En cours';

  @override
  String get homeTransitOrbitTimingFuture => 'À venir';

  @override
  String get homeTransitOrbitViewDetail => 'Voir le détail';

  @override
  String get homeTransitOrbitAsk => 'Poser une question sur ce transit';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Maison $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'ENTRÉE';

  @override
  String get homeTransitMilestoneExact => 'EXACT';

  @override
  String get homeTransitMilestoneExit => 'SORTIE';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Thème védique',
      'other': 'Thème sidéral',
    });
    return 'Lien avec le thème · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'un aspect',
      'ingress': 'une entrée',
      'event': 'un événement',
      'other': '$source',
    });
    return '$planet en $sign, en lien avec la maison $house par $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Période',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Période',
      'antar': 'Sous-période',
      'praty': 'Période mineure',
      'other': 'Période',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String homeTransitChartPeriod(String tier, String lord) {
    return '$tier : $lord';
  }

  @override
  String homeTransitChartGovernedHouses(int count, String houses) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gouverne les maisons $houses',
      one: 'gouverne la maison $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'position natale : maison $house';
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
      'direct': 'direct',
      'indirect': 'indirect',
      'other': 'avec le thème',
    });
    return 'Lien $_temp0 par $lord ($tier), tandis que $planet traverse $sign, en maison $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Maison $house : $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Période';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Ce que cela signifie pour vous';

  @override
  String get copy => 'Copier';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Moment du transit : $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Consulter The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet en $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet : passage de $fromSign à $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet : entrée en $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet : début de rétrogradation en $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet a repris son mouvement direct en $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet se trouve en $sign et entre dans une nouvelle phase du transit.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet se trouve actuellement en $sign, où s’expriment les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet est passé de $fromPosition à $toPosition : le transit change de contexte.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet traverse maintenant $nakshatra. Cette position nuance l’expression des thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra est gouverné par $ruler ; l’influence de $ruler vient donc nuancer le transit de $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet se trouve dans le pada $division de $nakshatra, ce qui précise l’expression de cette influence au sein du nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet : passage du nakshatra $fromNakshatra à $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet : entrée dans le nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet : passage de $fromNakshatra à $toNakshatra en $sign. Le transit reste dans le même signe, mais les thèmes suivants prennent la tonalité de $toNakshatra : $focus.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet se trouve maintenant dans $toNakshatra, en $sign. Les thèmes suivants s’expriment donc à travers ce nakshatra : $focus.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra est gouverné par $ruler ; l’influence de $ruler vient donc nuancer l’expression de ce transit.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet se trouve maintenant dans le pada $pada de $toNakshatra, ce qui précise l’expression de ce nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet : passage du pada $fromPada au pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet : entrée dans le pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet a changé de pada au sein de $nakshatra.';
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
    return '$planet : passage du pada $fromPada au pada $toPada de $nakshatra, en $sign. Ce changement plus subtil, au sein du même nakshatra, modifie l’expression des thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet se trouve maintenant dans un nouveau pada de $nakshatra, en $sign. Cette position précise l’expression des thèmes suivants sans changer de nakshatra : $focus.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Prenez ce changement comme une occasion de réfléchir aux thèmes mis en lumière par cette planète.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting, en $aspectingSign, projette son Drishti vers $aspected, en $aspectedSign, à la position $house en comptant depuis $aspecting. Cette projection relie directement les thèmes de $aspecting et ceux de $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Actif pendant encore $count h';
  }

  @override
  String get transitDetailClose => 'Fermer le détail du transit';

  @override
  String get transitDetailWesternNorthNode => 'Nœud nord';

  @override
  String get transitDetailWesternSouthNode => 'Nœud sud';

  @override
  String get transitDetailFocusSun =>
      'le sens de votre vie, la vitalité et l’expression de soi';

  @override
  String get transitDetailFocusMoon =>
      'les émotions, la sécurité et vos réactions';

  @override
  String get transitDetailFocusMercury =>
      'la pensée, la communication et votre façon de traiter l’information';

  @override
  String get transitDetailFocusVenus =>
      'les relations, l’harmonie et ce qui compte pour vous';

  @override
  String get transitDetailFocusMars =>
      'la motivation, l’action et votre façon d’utiliser votre énergie';

  @override
  String get transitDetailFocusJupiter =>
      'le développement, les croyances et votre quête de sens';

  @override
  String get transitDetailFocusSaturn =>
      'les responsabilités, les limites et ce qui demande une construction attentive';

  @override
  String get transitDetailFocusRahu =>
      'l’ambition, l’attention et les expériences qui vous attirent';

  @override
  String get transitDetailFocusKetu =>
      'le lâcher-prise, le détachement et ce qui vous est devenu familier';

  @override
  String get transitDetailFocusUranus =>
      'le changement, la liberté et le besoin de faire autrement';

  @override
  String get transitDetailFocusNeptune =>
      'l’intuition, les idéaux et ce qui reste encore flou';

  @override
  String get transitDetailFocusPluto =>
      'la transformation, le pouvoir et les changements profonds';

  @override
  String get transitDetailFocusUnknown =>
      'les thèmes mis en lumière par cette planète';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet poursuit sa traversée de $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet en $sign : ce changement de signe place les thèmes suivants dans un nouveau contexte : $focus.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet en $sign : ce changement de signe ouvre un nouveau contexte pour les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet en $sign : ce début de rétrogradation invite à réexaminer les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet en $sign : ce début de rétrogradation invite à regarder de plus près les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet a repris son mouvement direct en $sign, marquant une nouvelle phase pour les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet a repris son mouvement direct en $sign, ouvrant une nouvelle phase pour les thèmes suivants : $focus.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet traverse toujours $sign. Les thèmes suivants restent liés au même signe, mais leur importance évolue : $focus.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Y a-t-il un aspect de ce thème qui mérite d’être réexaminé plus attentivement en ce moment ?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Y a-t-il un aspect de ce thème qui semble maintenant prêt à avancer ?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Percevez-vous un changement subtil au sein du même thème général ?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Observez ce qui change lorsque la planète entre dans un nouveau nakshatra.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Quel petit détail de ce thème mérite un peu plus d’attention ?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Observez comment les thèmes suivants peuvent s’exprimer différemment durant cette phase : $focus.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign entre en relation avec $aspected en $aspectedSign. Le développement, les croyances et la quête de sens portés par $aspecting rencontrent les émotions et les réactions intérieures représentées par $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign porte son neuvième Drishti sur $aspected en $aspectedSign. Le développement, les croyances et la quête de sens portés par $aspecting se dirigent vers les émotions et les réactions intérieures représentées par $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Les thèmes de $castingFocus interagissent avec ceux de $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Prendre du recul pourrait-il vous aider à mieux comprendre ce que vous ressentez ?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign unissent leurs influences. Ce lien met en lumière les thèmes des deux planètes en même temps.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign forment un lien favorable. Leurs thèmes tendent à se compléter et à faciliter des avancées constructives.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign forment un lien plus tendu. Les différences entre leurs thèmes deviennent plus nettes et peuvent demander une réponse plus active.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign forment un lien harmonieux. Leurs thèmes tendent à se soutenir plus naturellement.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign placent deux influences face à face. Ce lien invite à bien voir les deux côtés et à trouver un équilibre entre leurs thèmes.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign et $aspected en $aspectedSign forment un lien difficile à accorder. Leurs thèmes peuvent demander des ajustements pour mieux fonctionner ensemble.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign est en lien avec $aspected en $aspectedSign. Cette relation met en lumière les thèmes des deux planètes en même temps.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Quand l’influence de $aspecting atteint $aspected, quel thème vous semble le plus présent ?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Quand les thèmes de $aspecting et de $aspected se rejoignent, qu’est-ce qui mérite davantage votre attention ?';
  }

  @override
  String get transitDetailReadingLabel => 'Le sens de ce transit';

  @override
  String get transitDetailGuidanceLabel => 'Une piste de réflexion';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Actif pendant encore $count min';
  }

  @override
  String get homeTransitTimingEnded => 'Vient de se terminer';

  @override
  String get astrologyPlanetSun => 'Soleil';

  @override
  String get astrologyPlanetMoon => 'Lune';

  @override
  String get astrologyPlanetMercury => 'Mercure';

  @override
  String get astrologyPlanetVenus => 'Vénus';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jupiter';

  @override
  String get astrologyPlanetSaturn => 'Saturne';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uranus';

  @override
  String get astrologyPlanetNeptune => 'Neptune';

  @override
  String get astrologyPlanetPluto => 'Pluton';

  @override
  String get astrologyPlanetUnknown => 'Un astre';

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
  String get vedicZodiacSignUnknown => 'son rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensité & Transformation)';

  @override
  String get zodiacSignAries => 'Bélier';

  @override
  String get zodiacSignTaurus => 'Taureau';

  @override
  String get zodiacSignGemini => 'Gémeaux';

  @override
  String get zodiacSignCancer => 'Cancer';

  @override
  String get zodiacSignLeo => 'Lion';

  @override
  String get zodiacSignVirgo => 'Vierge';

  @override
  String get zodiacSignLibra => 'Balance';

  @override
  String get zodiacSignScorpio => 'Scorpion';

  @override
  String get zodiacSignSagittarius => 'Sagittaire';

  @override
  String get zodiacSignCapricorn => 'Capricorne';

  @override
  String get zodiacSignAquarius => 'Verseau';

  @override
  String get zodiacSignPisces => 'Poissons';

  @override
  String get zodiacSignUnknown => 'son signe';

  @override
  String get homeRectificationCtaTitle => 'Rectification';

  @override
  String get homeRectificationCtaSubtitle =>
      'Préciser votre heure de naissance';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Plus de rectification disponible ce mois-ci';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Vous avez utilisé votre rectification de ce mois. Vous pourrez à nouveau préciser votre heure de naissance le $date à $time.';
  }

  @override
  String get notificationScreenTitle => 'Réponse scellée';

  @override
  String get notificationScreenEmpty => 'Aucune réponse scellée pour le moment';

  @override
  String get notificationNew => 'Nouveau';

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
    return '$count j';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count sem.';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count mois';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count ans';
  }

  @override
  String get notificationDetailBannerLabel => 'Détails de la notification';

  @override
  String get notificationDetailClose => 'Fermer';

  @override
  String routeNotFound(String route) {
    return 'Introuvable : $route';
  }

  @override
  String get lifeMap => 'Carte de vie';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Maison $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Cycles de vie';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Période',
      'antar': 'Sous-période',
      'other': 'Période mineure',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'Aucune donnée sur les cycles de vie pour le moment.';

  @override
  String get chartCycleLevelUnavailable =>
      'Aucune donnée disponible pour ce niveau de cycle.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Encore $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Début dans $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Consulter The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Posez une question sur ce cycle de vie et recevez les conseils de The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Période',
      'antar': 'Sous-période',
      'other': 'Période mineure',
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
    return 'Quel effet la période $period, du $dateRange, a-t-elle sur moi ?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Quel effet la période $period, du $dateRange, au sein de $majorPeriod, a-t-elle sur moi ?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Quel effet la période $period, du $dateRange, au sein de $subPeriod, dans $majorPeriod, a-t-elle sur moi ?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jours',
      one: 'Encore 1 jour',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Début dans $count jours',
      one: 'Début dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Terminé';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent % écoulés';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent % restants';
  }

  @override
  String get chartLifeMapHousesTab => '12 maisons';

  @override
  String get chartLifeMapPlanetsTab => '9 planètes';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'Nakshatra : $name (pada $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Demeure lunaire : $name (quart $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Aucune position planétaire disponible pour le moment.';

  @override
  String get lifeMapChartEmpty =>
      'Aucun détail du thème disponible pour le moment.';

  @override
  String get lifeMapChartFailure =>
      'Impossible de charger les détails de votre thème.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Impossible de charger cette explication. Veuillez réessayer.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'VOTRE PREMIÈRE MAISON',
      '2': 'VOTRE DEUXIÈME MAISON',
      '3': 'VOTRE TROISIÈME MAISON',
      '4': 'VOTRE QUATRIÈME MAISON',
      '5': 'VOTRE CINQUIÈME MAISON',
      '6': 'VOTRE SIXIÈME MAISON',
      '7': 'VOTRE SEPTIÈME MAISON',
      '8': 'VOTRE HUITIÈME MAISON',
      '9': 'VOTRE NEUVIÈME MAISON',
      '10': 'VOTRE DIXIÈME MAISON',
      '11': 'VOTRE ONZIÈME MAISON',
      '12': 'VOTRE DOUZIÈME MAISON',
      'other': 'VOTRE MAISON',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Signe du zodiaque';

  @override
  String get houseDetailPlanets => 'Planètes de cette maison';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Posez une question sur $house dans votre thème et recevez les conseils de The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identité · Apparence · Chemin de vie',
      '2': 'Valeurs · Ressources · Sécurité',
      '3': 'Communication · Apprentissage · Liens',
      '4': 'Racines · Foyer · Appartenance',
      '5': 'Créativité · Amour · Joie',
      '6': 'Habitudes · Travail · Bien-être',
      '7': 'Partenariats · Coopération · Engagement',
      '8': 'Transformation · Intimité · Ressources partagées',
      '9': 'Croyances · Exploration · Études supérieures',
      '10': 'Orientation · Carrière · Responsabilité',
      '11': 'Amitiés · Communauté · Aspirations',
      '12': 'Vie intérieure · Solitude · Lâcher-prise',
      'other': 'Votre thème natal personnel',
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
      'populated': 'avec les planètes $planets',
      'empty': 'sans planète résidente',
      'other': 'dont les données planétaires sont indisponibles',
    });
    return 'Que met en lumière $house en $sign, $_temp0, dans mon thème natal ?';
  }

  @override
  String get houseDetailPlanetsEmpty =>
      'Aucune planète ne se trouve dans cette maison.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Les données planétaires de cette maison ne sont pas encore disponibles.';

  @override
  String get houseDetailUnknownHouse => 'Détails de la maison';

  @override
  String get houseDetailDirect => 'Direct';

  @override
  String get houseDetailRetrograde => 'Rétrograde';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Votre identité et votre façon d’aborder le monde',
      '2': 'Vos valeurs et les ressources que vous construisez',
      '3': 'Communication et liens du quotidien',
      '4': 'Vos racines et votre foyer intérieur',
      '5': 'Créativité et sources de joie',
      '6': 'Rythmes quotidiens et soin de soi',
      '7': 'Partenariats et liens profonds',
      '8': 'Transformation et vie cachée',
      '9': 'Croyances et ouverture des horizons',
      '10': 'Orientation et place dans le monde',
      '11': 'Communauté et espoirs pour l’avenir',
      '12': 'Vie intérieure et lâcher-prise',
      'other': 'Votre thème natal de plus près',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'La première maison explore l’identité, la présence et votre façon de commencer. Elle vous invite à observer comment vous vous exprimez et abordez de nouvelles expériences.',
      '2':
          'La deuxième maison concerne les ressources personnelles, les valeurs et le sentiment de sécurité. Elle permet de réfléchir à ce que vous construisez, préservez et jugez précieux.',
      '3':
          'La troisième maison concerne l’apprentissage, la communication et les liens de proximité. Elle attire l’attention sur votre façon d’échanger des idées et de trouver votre voix au quotidien.',
      '4':
          'La quatrième maison concerne le foyer, les racines et les bases affectives. Elle invite à réfléchir au sentiment d’appartenance et à l’espace privé où vous trouvez du soutien.',
      '5':
          'La cinquième maison explore la créativité, l’affection et le plaisir. Elle éclaire votre façon de vous exprimer, de jouer et de vous rapprocher de ce qui a du sens pour vous.',
      '6':
          'La sixième maison concerne les habitudes quotidiennes, le travail et le soin. Elle invite à observer comment de petites habitudes soutiennent votre bien-être et vos responsabilités.',
      '7':
          'La septième maison explore les partenariats proches et la coopération. Elle attire l’attention sur votre façon de rencontrer les autres, de prendre des engagements et d’équilibrer des besoins différents.',
      '8':
          'La huitième maison concerne les changements profonds, les ressources partagées et ce qui reste caché. Elle offre un espace de réflexion sur la confiance, l’intimité et votre évolution dans les transitions.',
      '9':
          'La neuvième maison explore les croyances, les études supérieures et l’ouverture des horizons. Elle invite à réfléchir à la façon dont l’expérience façonne votre regard et votre quête de sens.',
      '10':
          'La dixième maison concerne l’orientation, la responsabilité et la vie publique. Elle éclaire votre contribution et la voie que vous choisissez de construire au fil du temps.',
      '11':
          'La onzième maison explore les amitiés, la communauté et les aspirations communes. Elle invite à réfléchir aux personnes et aux espoirs qui vous relient au monde.',
      '12':
          'La douzième maison concerne la solitude, la vie intérieure et le lâcher-prise. Elle offre un espace calme pour réfléchir au repos, aux émotions en suspens et aux schémas inconscients.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Ce signe évoque l’initiative, le courage et l’expression directe. Dans cette maison, il invite à réfléchir à votre façon de commencer et d’agir pour ce qui compte.',
      'taurus':
          'Ce signe évoque la stabilité, la patience et les valeurs concrètes. Dans cette maison, il invite à réfléchir à ce qui vous aide à garder vos repères.',
      'gemini':
          'Ce signe évoque la curiosité, l’échange et l’adaptabilité. Dans cette maison, il invite à réfléchir aux idées et aux conversations que vous explorez.',
      'cancer':
          'Ce signe évoque le soin, l’appartenance et la mémoire affective. Dans cette maison, il invite à réfléchir à votre façon de créer de la sécurité et du lien.',
      'leo':
          'Ce signe évoque la créativité, la chaleur et l’expression de soi. Dans cette maison, il invite à réfléchir à ce que vous partagez avec confiance et sincérité.',
      'virgo':
          'Ce signe évoque le discernement, l’attention concrète et l’amélioration. Dans cette maison, il invite à réfléchir aux détails et aux habitudes qui vous soutiennent.',
      'libra':
          'Ce signe évoque l’équilibre, la coopération et l’équité. Dans cette maison, il invite à réfléchir à la place que vous faites aux différents points de vue.',
      'scorpio':
          'Ce signe évoque la profondeur, la confiance et la transformation. Dans cette maison, il invite à réfléchir à ce que vous êtes prêt à comprendre avec plus de sincérité.',
      'sagittarius':
          'Ce signe évoque l’exploration, les croyances et une vision plus large. Dans cette maison, il invite à réfléchir à ce qui vous aide à dépasser vos limites habituelles.',
      'capricorn':
          'Ce signe évoque la responsabilité, la structure et le développement patient. Dans cette maison, il invite à réfléchir à la construction de bases durables sans négliger vos besoins.',
      'aquarius':
          'Ce signe évoque l’indépendance, la communauté et les idées nouvelles. Dans cette maison, il invite à réfléchir au lien entre votre singularité et le collectif.',
      'pisces':
          'Ce signe évoque l’imagination, la sensibilité et la compassion. Dans cette maison, il invite à réfléchir à votre écoute des émotions subtiles tout en préservant des limites saines.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalité • Identité • Sens',
      'moon': 'Émotions • Instinct • Soin',
      'mercury': 'Esprit • Communication • Apprentissage',
      'venus': 'Harmonie • Amour • Valeurs',
      'mars': 'Motivation • Courage • Action',
      'jupiter': 'Développement • Sagesse • Abondance',
      'saturn': 'Discipline • Structure • Responsabilité',
      'rahu': 'Désir • Ambition • Voies nouvelles',
      'ketu': 'Lâcher-prise • Lucidité • Leçons du passé',
      'uranus': 'Changement • Originalité • Éveil',
      'neptune': 'Imagination • Intuition • Rêves',
      'pluto': 'Transformation • Pouvoir • Renaissance',
      'other': 'Votre thème natal personnel',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'À propos de $planet';
  }

  @override
  String get planetDetailPlacements => 'Votre position planétaire';

  @override
  String get planetDetailSign => 'Signe du zodiaque';

  @override
  String get planetDetailDegree => 'Degré';

  @override
  String get planetDetailHouse => 'Maison';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Demeure lunaire';

  @override
  String get planetDetailQuarter => 'Quart';

  @override
  String get planetDetailStatus => 'Statut';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$planet en $sign ($house, $mansion, $quarter) : quelle influence cette position a-t-elle sur mon thème natal ?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Explorez l’influence de la position de $planet sur votre thème et recevez les conseils de The Priest';
  }

  @override
  String get overview => 'Aperçu';

  @override
  String get bottomNavHome => 'Accueil';

  @override
  String get bottomNavAsk => 'Consulter';

  @override
  String get bottomNavCalendar => 'Calendrier';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get calendarSubtitle => 'Votre boîte de conseils védiques';

  @override
  String get calendarTabPersonalized => 'Calendrier personnalisé';

  @override
  String get calendarTabJournal => 'Journal';

  @override
  String get calendarWindowVeryLucky => 'Heure très favorable';

  @override
  String get calendarWindowLucky => 'Heure favorable';

  @override
  String get calendarWindowNeutral => 'Heure neutre';

  @override
  String get calendarWindowCaution => 'Heure de prudence';

  @override
  String get calendarWindowBadLuck => 'Heure moins propice';

  @override
  String get calendarAskPriest => 'Consulter The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Posez une question sur votre calendrier personnalisé et recevez les conseils de The Priest';

  @override
  String get calendarStatusSupportive => 'Favorable';

  @override
  String get calendarStatusNeutral => 'Neutre';

  @override
  String get calendarStatusCaution => 'Prudence';

  @override
  String get calendarMonthLoadFailed =>
      'Impossible de charger les conseils quotidiens de ce mois. Veuillez réessayer.';

  @override
  String get calendarPurposeContract => 'Contrat';

  @override
  String get calendarPurposeConstruction => 'Construction';

  @override
  String get calendarPurposeBusiness => 'Affaires';

  @override
  String get calendarPurposeProperty => 'Immobilier';

  @override
  String get calendarPurposeWeddings => 'Mariage';

  @override
  String get calendarPurposeGrandOpening => 'Inauguration';

  @override
  String get calendarPurposeLongTravel => 'Long voyage';

  @override
  String get calendarPurposeLitigation => 'Litige';

  @override
  String get calendarPurposeMedicalTreatment => 'Traitement médical';

  @override
  String get calendarPurposeStudy => 'Études';

  @override
  String get calendarPurposeFinance => 'Finances';

  @override
  String get calendarPurposeOther => 'Autre';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Impossible de charger vos horaires pour ce jour. Veuillez réessayer.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Activez la localisation pour calculer vos horaires là où vous êtes.';

  @override
  String get calendarMuhurtaEmpty => 'Aucun horaire à afficher pour ce jour.';

  @override
  String get journalWriteCta => 'Écrire dans votre journal';

  @override
  String get bottomNavChart => 'Cycles';

  @override
  String get chartTitle => 'Cycles de vie';

  @override
  String get chartSubtitle => 'Explorez votre thème de vie';

  @override
  String get chartRectificationHint =>
      'Pour des interprétations plus précises, mettez à jour votre heure de naissance !';

  @override
  String get chartRectificationRequiredHint =>
      'Mettez à jour votre heure de naissance pour voir votre carte de vie et vos domaines de vie';

  @override
  String get chartSynastryTitle => 'Synastrie';

  @override
  String get chartSynastrySubtitle => 'Thème de couple';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Exploration de l’énergie et du bien-être dans votre thème',
      'career':
          'Exploration de vos points forts et de votre orientation professionnelle',
      'finance': 'Exploration de votre rapport à l’argent et aux ressources',
      'love': 'Exploration des émotions et des relations dans votre thème',
      'spiritual': 'Exploration du sens et du développement intérieur',
      'other': 'Exploration de l’ensemble de votre thème natal',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Liens entre votre thème et votre équilibre quotidien',
      'career':
          'Liens entre votre thème et vos possibilités d’évolution au travail',
      'finance': 'Liens entre votre thème et vos priorités financières',
      'love': 'Liens entre votre thème et votre façon de nouer des relations',
      'spiritual': 'Liens entre votre thème et votre découverte de vous-même',
      'other': 'Mise en relation des grands thèmes de votre carte',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Préparation de pistes pour prendre soin de votre bien-être',
      'career': 'Préparation de pistes pour votre parcours professionnel',
      'finance': 'Préparation de pistes pour gérer vos ressources',
      'love':
          'Préparation de pistes sur les liens et la compréhension mutuelle',
      'spiritual': 'Préparation de pistes pour votre cheminement intérieur',
      'other': 'Préparation de votre interprétation personnelle',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Domaines de vie';

  @override
  String get bottomNavProfile => 'Profil';

  @override
  String get bottomNavFilm => 'Film';

  @override
  String get filmYourSky => 'VOTRE CIEL';

  @override
  String get filmOverviewTitle => 'Un thème créé à partir de vos données.';

  @override
  String get filmExploreHint =>
      'Touchez ASC ou une planète pour voir sa position. Touchez un signe ou un numéro de maison pour l’ouvrir, ou consultez tous les détails dans Explorer.';

  @override
  String get filmViewAspect => 'Afficher les aspects';

  @override
  String get filmHideAspect => 'Masquer les aspects';

  @override
  String get filmAskNow => 'Poser une question';

  @override
  String get filmViewOverview => 'Voir la vue d’ensemble';

  @override
  String get filmImageInformation => 'Informations sur les images';

  @override
  String get filmExploreMenu => 'Explorer';

  @override
  String get filmSidebarBirthChart => 'Thème natal';

  @override
  String get filmSettingsTitle => 'Paramètres';

  @override
  String get filmSettingsVoice => 'Voix de la vidéo';

  @override
  String get filmSettingsStyle => 'Style vidéo';

  @override
  String get filmLineColor => 'Couleur des lignes';

  @override
  String get filmPreferenceChange => 'Changer';

  @override
  String get filmLineGreen => 'Vert';

  @override
  String get filmLineBlue => 'Bleu';

  @override
  String get filmLineWhite => 'Blanc';

  @override
  String get filmLinePink => 'Rose';

  @override
  String get filmVoiceDownloadStay =>
      'Téléchargement de la voix. Restez sur cet écran.';

  @override
  String get filmVoiceTitle => 'Voix du film';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => 'Vérification du pack vocal…';

  @override
  String filmVoiceDownloadSize(String size) {
    return 'Téléchargez $size Mo pour utiliser cette voix hors ligne.';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return 'Téléchargement… $progress';
  }

  @override
  String get filmVoiceInstalled => 'Prête pour la prochaine lecture du film.';

  @override
  String get filmVoiceDownloadFailed =>
      'Le téléchargement a échoué. Vérifiez la connexion ou l’espace disponible.';

  @override
  String get filmVoicePreviewFailed =>
      'Impossible de lire l’extrait sur cet appareil.';

  @override
  String get filmVoiceRemoveFailed => 'Impossible de supprimer le pack vocal.';

  @override
  String get filmVoiceDownload => 'Télécharger la voix';

  @override
  String get filmVoicePreview => 'Écouter un extrait';

  @override
  String get filmVoiceStopPreview => 'Arrêter l’extrait';

  @override
  String get filmVoiceRemove => 'Supprimer le pack vocal';

  @override
  String get filmVoiceClose => 'Fermer';

  @override
  String get filmVoiceSample =>
      'Chaque thème natal offre un point de vue différent. Le 15 octobre, levez les yeux et cherchez Jupiter dans le ciel nocturne.';

  @override
  String get filmGenerationFailed =>
      'Le service n’a pas pu créer le film de votre thème natal. Veuillez réessayer.';

  @override
  String get filmInvalidManifest =>
      'Les données du film sont illisibles ou ne correspondent pas à votre thème natal. Veuillez réessayer.';

  @override
  String get filmServiceUnavailable =>
      'Le service de film est temporairement indisponible. Veuillez réessayer plus tard.';

  @override
  String get filmLoadFailed =>
      'Impossible de charger le film de votre thème astral. Réessayez.';

  @override
  String get filmChartUnavailable =>
      'Votre thème astral n’est pas encore disponible pour Film.';

  @override
  String get filmNarrationPreparing =>
      'Préparation de la narration. Le film démarrera dès que la voix sera prête.';

  @override
  String get filmGenerating =>
      'Le film est en cours de création. Il démarrera automatiquement dès qu’il sera prêt.';

  @override
  String get filmNarrationFailed =>
      'La narration n’a pas pu être préparée. Touchez Réessayer.';

  @override
  String get askPriestTitle => 'Consulter The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Questions restantes aujourd’hui : $remaining sur $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max caractères';
  }

  @override
  String get loadingHide => 'Masquer le chargement';

  @override
  String get paywallStartWithPro => 'Commencer avec Pro';

  @override
  String get paywallPlanWeekly => 'Hebdomadaire';

  @override
  String get paywallPlanMonthly => 'Mensuel';

  @override
  String get paywallPlanAnnual => 'Annuel';

  @override
  String get paywallAnnualTrial => 'Essai gratuit de 3 jours';

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get welcomeSubtitle =>
      'Tout ce qu’il vous faut, dans une application simple.';

  @override
  String get welcomeGetStarted => 'Commencer';

  @override
  String get welcomeAlreadyHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get welcomeLogIn => 'Se connecter';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String get onboardingSlide1Title => 'Rencontrez The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest partage des savoirs anciens dans un langage accessible. Nul besoin de connaître l’astrologie ou la tradition védique pour comprendre ses messages.';

  @override
  String get onboardingSlide2Title => 'Découvrez votre destinée';

  @override
  String get onboardingSlide2Description =>
      'Suivez les mouvements du cosmos pour mieux orienter votre vie, votre carrière et vos relations amoureuses';

  @override
  String get onboardingSlide3Title => 'Lettres sacrées';

  @override
  String get onboardingSlide3Description =>
      'Des réponses adaptées à vos questions, dans le ton que vous préférez.';

  @override
  String get onboardingSlide4Title =>
      'Trouvez votre véritable heure de naissance';

  @override
  String get onboardingSlide4Description =>
      '« Pourquoi l’astrologie ne semble-t-elle pas me correspondre ? »\nVotre heure de naissance est peut-être inexacte. Vérifions-le !';

  @override
  String get onboardingSlide5Title =>
      'Découvrez comment vos destins se rejoignent';

  @override
  String get onboardingSlide5Description =>
      'Explorez votre alchimie astrologique, vos dynamiques émotionnelles et votre potentiel à long terme avec une personne qui compte pour vous.';

  @override
  String get onboardingSlide6Title => 'Choisissez votre moment avec les astres';

  @override
  String get onboardingSlide6Description =>
      'Agissez au bon moment et saisissez les meilleures occasions avec confiance, grâce aux conseils védiques.';

  @override
  String get onboardingAstrologyAlignment => 'Alignement astrologique';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingProfileTitle => 'Parlez-nous de vous';

  @override
  String get onboardingYourName => 'Votre nom *';

  @override
  String get onboardingNamePlaceholder => 'Saisissez votre nom';

  @override
  String get onboardingGender => 'Genre *';

  @override
  String get onboardingGenderFemale => 'Femme';

  @override
  String get onboardingGenderMale => 'Homme';

  @override
  String get onboardingGenderOther => 'Autre';

  @override
  String get onboardingGenderPreferNotToSay => 'Je préfère ne pas répondre';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingCreateBirthChart => 'Créer votre thème natal';

  @override
  String get onboardingCompleteFailed =>
      'Impossible de terminer votre profil. Vérifiez votre connexion et réessayez.';

  @override
  String get onboardingConsentTitle => 'Avant de commencer';

  @override
  String get onboardingConsentCardTitle => 'Sagesse et conseils védiques';

  @override
  String get onboardingConsentDescription =>
      'Astara propose des calculs et des interprétations astrologiques fondés sur le système de l’astrologie sidérale.\n\nCe contenu est destiné uniquement à la réflexion sur soi et à l’exploration personnelle. L’astrologie ne remplace pas un avis médical, juridique ou financier.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Je comprends l’usage de ces calculs et j’accepte les conditions des conseils spirituels personnalisés.';

  @override
  String get onboardingConsentReadOur => 'Consultez nos ';

  @override
  String get onboardingTermsOfService => 'Conditions d’utilisation';

  @override
  String get onboardingConsentAnd => ' et notre ';

  @override
  String get onboardingPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get ahaMomentEyebrow => 'Votre interprétation astrale gratuite';

  @override
  String get ahaMomentTitle => 'Un premier aperçu';

  @override
  String get ahaMomentQuestionPrefix => 'Q :';

  @override
  String get ahaMomentEmpty =>
      'Vos premières interprétations ne sont pas encore disponibles. Vous pouvez continuer et explorer Astara.';

  @override
  String get ahaMomentCardTitle => 'Interprétation astrologique';

  @override
  String get ahaMomentContent =>
      'À l’instant précis de votre naissance, l’alignement des astres a ouvert un chemin spirituel puissant dans la maison des relations et du dévouement.\n\nSelon la sagesse de The Priest : « Ce que vous cherchez vous cherche aussi, à la vitesse de la lumière. »';

  @override
  String get onboardingBirthDateTitle => 'Quelle est votre date de naissance ?';

  @override
  String get onboardingBirthDateCardTitle => 'Le livre des jours de naissance';

  @override
  String get onboardingAddressTitle => 'Quel est votre lieu de naissance ?';

  @override
  String get onboardingAddressCityLabel => 'Ville de naissance';

  @override
  String get onboardingAddressSearchHint => 'Rechercher une ville';

  @override
  String get onboardingAddressSelect => 'Sélectionner';

  @override
  String get onboardingAddressSearchLoading => 'Recherche…';

  @override
  String get onboardingAddressSearchEmpty => 'Aucune ville trouvée';

  @override
  String get onboardingAddressSearchError => 'Impossible de charger les villes';

  @override
  String get onboardingBirthTimeTitle =>
      'Connaissez-vous votre heure de naissance exacte ?';

  @override
  String get onboardingBirthTimeKnownTitle =>
      'Oui, je connais mon heure de naissance';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Une heure précise aide à calculer votre ascendant et vos nakshatras, et à accéder à toute la carte de vie interactive.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Non, je ne connais pas mon heure';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Vous pouvez continuer. Trouvez et appliquez ensuite votre heure de naissance dans Cycles pour débloquer votre Carte de Vie.';

  @override
  String get onboardingBirthTimePickerTitle =>
      'Quelle est votre heure de naissance ?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'ÉTAPE 1/2 : ÉVALUATION';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Votre heure de naissance influe sur votre ascendant (Lagna) et les autres calculs du thème. Des données plus exactes permettent des interprétations plus précises.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Je ne connais pas mon heure de naissance';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Vous pouvez continuer et préciser votre heure plus tard grâce à la rectification.';

  @override
  String get onboardingInterestsTitle => 'Qu’est-ce qui vous attire le plus ?';

  @override
  String get onboardingInterestsDescription =>
      'Choisissez les domaines de vie sur lesquels vous souhaitez vous concentrer. Ces choix orienteront votre première interprétation gratuite.';

  @override
  String get onboardingInterestsPrompt =>
      'Ce sera votre thème principal sur l’accueil.';

  @override
  String get onboardingInterestHealth => 'Santé';

  @override
  String get onboardingInterestCareer => 'Carrière';

  @override
  String get onboardingInterestFinance => 'Finances';

  @override
  String get onboardingInterestSpirituality => 'Spiritualité';

  @override
  String get onboardingInterestLovePartnership => 'Amour / Couple';

  @override
  String get onboardingInterestFamily => 'Famille';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng shui / Mode de vie';

  @override
  String get onboardingReadingVoiceTitle =>
      'Choisissez le ton de vos interprétations';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'Âme sœur numérique';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitif, chaleureux et empathique';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Ami bienveillant';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Naturel et encourageant';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Coach pragmatique';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Direct et tourné vers l’action';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Jyotishi traditionnel';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Ancré dans l’interprétation védique traditionnelle';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'Conteur poétique';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narratif, imagé et symbolique';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Accessible aux débutants';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Des explications simples et claires';

  @override
  String get onboardingReadingLengthTitle =>
      'Quel niveau de détail souhaitez-vous ?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Bref';

  @override
  String get onboardingReadingLengthBriefDescription => 'Un aperçu rapide';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Équilibré';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'Davantage de contexte';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Lecture approfondie';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Plus de détails et de nuances';

  @override
  String get onboardingTimePickerHour => 'Heure';

  @override
  String get onboardingTimePickerMinute => 'Minute';

  @override
  String get onboardingTimePickerPeriod => 'Période';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Janvier';

  @override
  String get onboardingMonthFebruary => 'Février';

  @override
  String get onboardingMonthMarch => 'Mars';

  @override
  String get onboardingMonthApril => 'Avril';

  @override
  String get onboardingMonthMay => 'Mai';

  @override
  String get onboardingMonthJune => 'Juin';

  @override
  String get onboardingMonthJuly => 'Juillet';

  @override
  String get onboardingMonthAugust => 'Août';

  @override
  String get onboardingMonthSeptember => 'Septembre';

  @override
  String get onboardingMonthOctober => 'Octobre';

  @override
  String get onboardingMonthNovember => 'Novembre';

  @override
  String get onboardingMonthDecember => 'Décembre';

  @override
  String get onboardingDatePickerDay => 'Jour';

  @override
  String get onboardingDatePickerMonth => 'Mois';

  @override
  String get onboardingDatePickerYear => 'Année';

  @override
  String get loginTitle => 'Se connecter';

  @override
  String get loginSubtitle => 'Choisissez comment continuer.';

  @override
  String get loginWelcomeSubtitle => 'Comprenez-vous en profondeur,';

  @override
  String get loginWelcomeSubtitleEmphasis => 'comme jamais auparavant';

  @override
  String get loginSignUpWithApple => 'S’inscrire avec Apple';

  @override
  String get loginSignUpWithGoogle => 'S’inscrire avec Google';

  @override
  String get loginSignUpWithFacebook => 'S’inscrire avec Facebook';

  @override
  String get loginContinueWithGoogle => 'Continuer avec Google';

  @override
  String get loginContinueWithFacebook => 'Continuer avec Facebook';

  @override
  String get loginContinueWithApple => 'Continuer avec Apple';

  @override
  String get loginTermsAgreement =>
      'J’accepte les Conditions d’utilisation et la Politique de confidentialité';

  @override
  String get loginTermsRequired =>
      'Veuillez accepter les conditions pour continuer';

  @override
  String get loginFailedGeneric => 'La connexion a échoué. Veuillez réessayer.';

  @override
  String get deepenYourCosmicJourneyTitle =>
      'Approfondissez votre exploration des astres';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Accédez à des calculs métaphysiques approfondis et aux horoscopes quotidiens.';

  @override
  String get proAskPriestDaily => 'Consultez The Priest 8 fois par jour';

  @override
  String get proExplorePersonalProfiles =>
      'Enregistrez 4 profils de synastrie au total (1 gratuit + 3 de plus avec Pro)';

  @override
  String get proDiscoverSynastry =>
      'Découvrez vos dynamiques relationnelles avec la synastrie';

  @override
  String get proFreeBirthChartRectification =>
      'Précisez votre thème natal grâce à la rectification gratuite';

  @override
  String get lifetimeAskPriestDaily => 'Consultez The Priest 10 fois par jour';

  @override
  String get lifetimeExploreProfiles => 'Explorez jusqu’à 8 profils';

  @override
  String get lifetimePayOnceForever =>
      'Payez une fois. Explorez sans limite de durée.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Découvrez vos liens en profondeur avec la synastrie';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Précisez votre thème natal grâce à la rectification gratuite';

  @override
  String get planTypeMonthly => 'Mensuel';

  @override
  String get planTypeAnnual => 'Annuel';

  @override
  String get billedMonthly => 'Facturation mensuelle';

  @override
  String get billedAnnual => 'Facturation annuelle';

  @override
  String get proAstrologer => 'Astrologue Pro';

  @override
  String startWithProTrial(int days) {
    return 'Essayer Pro ($days jours d’essai)';
  }

  @override
  String get trialCancelAnytime =>
      'Sans engagement. Annulez l’essai à tout moment dans les réglages.';

  @override
  String get continueWithFree => 'Continuer gratuitement';

  @override
  String get paywallTitle => 'Approfondissez votre exploration des astres';

  @override
  String get paywallBenefit1Title => 'Accès illimité';

  @override
  String get paywallBenefit1Description =>
      'Utilisez toutes les fonctionnalités sans limite.';

  @override
  String get paywallBenefit2Title => 'Sans publicité';

  @override
  String get paywallBenefit2Description =>
      'Profitez d’une expérience sans distraction.';

  @override
  String get paywallBenefit3Title => 'Assistance prioritaire';

  @override
  String get paywallBenefit3Description =>
      'Obtenez de l’aide plus rapidement en cas de besoin.';

  @override
  String get paywallBenefit4Title => 'Accès anticipé';

  @override
  String get paywallBenefit4Description =>
      'Essayez les nouveautés avant tout le monde.';

  @override
  String get paywallCta => 'S’abonner';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Économisez $amount';
  }

  @override
  String get paywallRestore => 'Restaurer';

  @override
  String get paywallPurchaseSuccess => 'Tout est prêt !';

  @override
  String get paywallPurchaseFailed => 'L’achat a échoué. Veuillez réessayer.';

  @override
  String get paywallNoPurchases => 'Aucun achat à restaurer.';

  @override
  String get apiErrorNetwork => 'Aucune connexion Internet.';

  @override
  String get apiErrorTimeout => 'La demande a expiré. Veuillez réessayer.';

  @override
  String get apiErrorServer => 'Un problème est survenu de notre côté.';

  @override
  String get apiErrorUnauthorized => 'Veuillez vous reconnecter.';

  @override
  String get apiErrorForbidden =>
      'Vous n’avez pas l’autorisation d’effectuer cette action.';

  @override
  String get apiErrorNotFound =>
      'Nous n’avons pas trouvé ce que vous cherchiez.';

  @override
  String get apiErrorValidation => 'Veuillez vérifier les champs signalés.';

  @override
  String get apiErrorRateLimited =>
      'Trop de demandes. Veuillez réessayer dans un instant.';

  @override
  String get apiErrorGeneric => 'Un problème est survenu.';

  @override
  String get welcomeGivingJourneyTitle =>
      'Commencez votre parcours de générosité';

  @override
  String get apiErrorConflict =>
      'Cette action est incompatible avec l’état actuel. Actualisez et réessayez.';

  @override
  String get apiErrorLocked =>
      'Cette action est temporairement bloquée. Veuillez réessayer plus tard.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Votre session est terminée. Veuillez vous reconnecter.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Ce compte est en cours de suppression. Veuillez réessayer plus tard.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Ce mode de connexion est déjà lié à un autre compte.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Cette session n’est plus valide. Veuillez réessayer.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Ce mode de connexion est déjà associé à un autre compte.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Votre compte n’a pas accès à cette fonctionnalité pour le moment.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Votre journal est temporairement verrouillé après trop de tentatives incorrectes. Veuillez réessayer plus tard.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Impossible de vérifier votre connexion via ce réseau social. Veuillez vous reconnecter.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Votre session n’est plus disponible. Veuillez vous reconnecter.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Ce compte social est déjà lié à un autre compte.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Vous ne pouvez pas supprimer votre seul mode de connexion. Ajoutez-en un autre d’abord.';

  @override
  String get apiErrorNoPurchases => 'Vous n’avez aucun achat à restaurer.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Ce moyen de paiement n’est pas pris en charge.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Impossible de vérifier cet achat. Veuillez réessayer.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'Cet achat n’est plus actif.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Le produit acheté ne correspond pas à la formule choisie.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Impossible de trouver la formule d’abonnement associée à cet achat.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Trop de tentatives de vérification d’achat. Veuillez réessayer plus tard.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Le service de paiement est temporairement indisponible. Veuillez réessayer plus tard.';

  @override
  String get apiErrorPaymentInvalid =>
      'Impossible de valider les informations de paiement.';

  @override
  String get apiErrorPaymentPending =>
      'Votre achat est toujours en cours de traitement. Veuillez réessayer dans un instant.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Impossible d’activer votre achat. Veuillez réessayer.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Cet abonnement est déjà lié à un autre compte.';

  @override
  String get apiErrorAffirmationLimit =>
      'Vous avez atteint la limite quotidienne de renouvellement des affirmations.';

  @override
  String get apiErrorPremiumRequired =>
      'Cette fonctionnalité nécessite un abonnement Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Vous avez atteint la limite d’utilisation actuelle. Veuillez réessayer plus tard.';

  @override
  String get apiErrorStoryQuotaExceeded =>
      'Vous avez atteint votre limite de récits.';

  @override
  String get apiErrorResourceNotFound =>
      'Cet élément est introuvable ou n’est plus disponible.';

  @override
  String get apiErrorInvalidResourceState =>
      'Cette action n’est pas disponible dans l’état actuel de cet élément.';

  @override
  String get apiErrorTooManyGoals => 'Vous pouvez choisir jusqu’à 3 objectifs.';

  @override
  String get apiErrorGoalTooLong =>
      'Cet objectif est trop long. Veuillez le raccourcir.';

  @override
  String get apiErrorContentTooShort =>
      'Veuillez saisir au moins 50 caractères.';

  @override
  String get apiErrorStorage =>
      'Impossible d’envoyer ce fichier ou d’y accéder. Veuillez réessayer.';

  @override
  String get apiErrorAiUnavailable =>
      'Le service d’interprétation est temporairement indisponible. Veuillez réessayer plus tard.';

  @override
  String get apiErrorJobDispatch =>
      'Impossible de lancer cette demande. Veuillez réessayer.';

  @override
  String get journalPinSetupTitle => 'Créer un code PIN';

  @override
  String get journalPinSetupDescription =>
      'Choisissez un code PIN à 6 chiffres pour protéger votre journal.';

  @override
  String get journalPinConfirmTitle => 'Confirmer votre code PIN';

  @override
  String get journalPinConfirmDescription =>
      'Saisissez à nouveau votre code PIN pour le confirmer.';

  @override
  String get journalPinRequiredHint =>
      'Votre code PIN est demandé à chaque ouverture du journal.';

  @override
  String get journalPinMismatchError =>
      'Les codes PIN ne correspondent pas. Veuillez réessayer.';

  @override
  String get journalPinSetupFailedError =>
      'Impossible de définir votre code PIN. Veuillez réessayer.';

  @override
  String get journalPinDeleteSemantics => 'Effacer un chiffre';

  @override
  String get journalEnterPinTitle => 'Saisissez votre code PIN';

  @override
  String get journalEnterPinDescription =>
      'Saisissez votre code PIN pour déverrouiller votre journal';

  @override
  String get journalSecureLedgerTitle => 'Sécurité du journal';

  @override
  String get journalProtectedTitle => 'Votre journal est protégé';

  @override
  String get journalProtectedDescription =>
      'Votre code PIN a été créé. Vos réflexions personnelles sont désormais protégées.';

  @override
  String get journalProtectedCta => 'Voir le journal';

  @override
  String get journalLockedAppBarTitle => 'Accès suspendu';

  @override
  String get journalLockedTitle => 'Journal verrouillé';

  @override
  String get journalLockedCountdownLabel =>
      'Trop de tentatives incorrectes. Veuillez patienter :';

  @override
  String get journalLockedDescription =>
      'Pour votre sécurité, l’accès au journal est temporairement verrouillé.';

  @override
  String get journalLockedBackHome => 'Retour à l’accueil';

  @override
  String get journalForgotPin => 'Code PIN oublié ?';

  @override
  String get journalResetPinAppBarTitle =>
      'Réinitialiser le code PIN du journal';

  @override
  String get journalResetPinTitle => 'Réinitialiser votre code PIN';

  @override
  String get journalResetPinDescription =>
      'Reconnectez-vous pour créer un nouveau code PIN. Votre code actuel sera remplacé.';

  @override
  String get journalResetPinWarning =>
      'Pour protéger votre vie privée, votre ancien code PIN ne pourra pas être récupéré une fois remplacé.';

  @override
  String get journalPinWrongError => 'Code PIN incorrect. Veuillez réessayer.';

  @override
  String get journalReauthAccountMismatchError =>
      'Cette connexion correspond à un autre compte. Connectez-vous au compte dont vous souhaitez déverrouiller le journal.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $countString tentatives',
      one: 'Encore 1 tentative',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Autoriser The Priest à lire votre journal';

  @override
  String get journalAiOptinSubtitle =>
      'Personnalisez vos interprétations grâce à vos écrits.';

  @override
  String get journalAiOptinConsentTitle =>
      'Autoriser The Priest à lire votre journal ?';

  @override
  String get journalAiOptinConsentDescription =>
      'Autorisez-vous The Priest à lire votre journal pour personnaliser vos interprétations ? Vous pouvez désactiver cette option à tout moment.';

  @override
  String get journalAiOptinConsentAccept => 'Autoriser';

  @override
  String get journalAiOptinConsentDecline => 'Pas maintenant';

  @override
  String get journalChangePinTitle => 'Modifier le code PIN du journal';

  @override
  String get journalChangePinCurrentStep => 'Saisissez votre code PIN actuel';

  @override
  String get journalChangePinCurrentDescription =>
      'Confirmez votre identité avant de choisir un nouveau code PIN.';

  @override
  String get journalChangePinUpdatedTitle => 'Code PIN du journal mis à jour';

  @override
  String get journalChangePinUpdatedDescription =>
      'Votre journal est désormais protégé par votre nouveau code PIN.';

  @override
  String get journalChangePinUpdatedCta => 'Terminé';

  @override
  String get journalChangePinMismatchError =>
      'Ces codes PIN ne correspondent pas. Saisissez à nouveau le nouveau code.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Votre code PIN actuel est incorrect.';

  @override
  String get journalChangePinSuccess =>
      'Le code PIN de votre journal a été modifié.';

  @override
  String get journalChangePinForgotCta => 'Code PIN oublié ?';

  @override
  String get journalReauthExpiredError =>
      'La confirmation de cette connexion a pris trop de temps. Reconnectez-vous pour réinitialiser votre code PIN.';

  @override
  String get journalEmptyTitle => 'Votre journal vous attend.';

  @override
  String get journalEmptyDescription =>
      'Notez vos pensées, vos émotions, vos rêves ou vos réflexions. Chaque entrée fait partie de votre parcours personnel.';

  @override
  String get journalEmptyCta => 'Écrire votre première entrée';

  @override
  String get journalCalendarDayEmpty => 'Aucune entrée ce jour-là.';

  @override
  String get journalLockedPromptMessage =>
      'Veuillez saisir votre code PIN pour accéder à cette fonctionnalité.';

  @override
  String get journalLockedPromptCta => 'Saisir le code PIN';

  @override
  String get journalLoadFailedMessage => 'Impossible de charger votre journal.';

  @override
  String get journalRetryCta => 'Réessayer';

  @override
  String get journalCalendarWeekdaySu => 'Di';

  @override
  String get journalCalendarWeekdayMo => 'Lu';

  @override
  String get journalCalendarWeekdayTu => 'Ma';

  @override
  String get journalCalendarWeekdayWe => 'Me';

  @override
  String get journalCalendarWeekdayTh => 'Je';

  @override
  String get journalCalendarWeekdayFr => 'Ve';

  @override
  String get journalCalendarWeekdaySa => 'Sa';

  @override
  String get journalCalendarDayEntriesEmpty => 'Aucune entrée pour ce jour.';

  @override
  String get journalComposeWriteTitle => 'Écrire dans le journal';

  @override
  String get journalComposeEditTitle => 'Modifier l’entrée';

  @override
  String get journalComposeSave => 'Enregistrer';

  @override
  String get journalComposeTitlePlaceholder => 'Titre';

  @override
  String get journalComposeBodyPlaceholder =>
      'Écrivez ce qui vous vient à l’esprit…';

  @override
  String get journalDetailTitle => 'Voir le journal';

  @override
  String get journalDetailEditCta => 'Modifier l’entrée';

  @override
  String get journalDeleteConfirmTitle => 'Supprimer l’entrée ?';

  @override
  String get journalDeleteConfirmDescription =>
      'Cette entrée sera définitivement supprimée de votre journal. Cette action est irréversible.';

  @override
  String get journalDeleteConfirmCancelCta => 'Annuler';

  @override
  String get journalDeleteConfirmCta => 'Supprimer';

  @override
  String get journalSaveConfirmTitle => 'Entrée enregistrée';

  @override
  String get journalSaveConfirmDescription =>
      'Votre réflexion vous attend pour quand vous souhaiterez y revenir.';

  @override
  String get journalSaveConfirmSaveCta => 'Voir le journal';

  @override
  String get journalSaveConfirmDiscardCta => 'Retour à la liste';

  @override
  String get journalCancelTitle => 'Abandonner cette entrée ?';

  @override
  String get journalCancelDescription =>
      'Si vous abandonnez cette entrée, vos modifications non enregistrées seront perdues.';

  @override
  String get journalCancelKeepWritingCta => 'Continuer à écrire';

  @override
  String get journalCancelDiscardCta => 'Abandonner l’entrée';

  @override
  String get journalSaveSuccessMessage =>
      'Votre entrée a bien été enregistrée.';

  @override
  String get journalBodyCannotBeEmpty =>
      'Le contenu de l’entrée ne peut pas être vide.';

  @override
  String get journalTitleCannotBeEmpty =>
      'Le titre de l’entrée ne peut pas être vide.';

  @override
  String get deleteJournalLabel => 'Supprimer l’entrée';

  @override
  String get conversationAskTitle => 'Consulter The Priest';

  @override
  String get conversationAskDescription =>
      'Partagez vos interrogations. The Priest s’appuiera sur votre thème pour vous éclairer et vous conseiller.';

  @override
  String get conversationAskPlaceholder => 'Posez votre question…';

  @override
  String get conversationAskQuotaExhausted =>
      'Vous avez utilisé toutes vos questions pour aujourd’hui. Revenez demain.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Vous avez utilisé toutes vos questions à The Priest pour aujourd’hui';

  @override
  String get conversationAskQuotaUpgrade =>
      'Passez à Astara Pro pour échanger avec The Priest et recevoir des conseils personnalisés.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return '$remaining/$total questions restantes aujourd’hui';
  }

  @override
  String get conversationAskSuggestions => 'Vous ne savez pas quoi demander ?';

  @override
  String get conversationAskSendSemantics => 'Envoyer la question';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Historique, réponse non lue';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Pour atteindre mon objectif, vaut-il mieux écrire ou se voir aujourd’hui ?';

  @override
  String get conversationGuideTravelOrSave =>
      'Devrais-je voyager ou économiser prochainement ?';

  @override
  String get conversationGuideExReturn => 'Mon ex pourrait-il revenir ?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Historique';

  @override
  String get conversationQuestionsTitle => 'Question';

  @override
  String get askLetterListTitle => 'Vos lettres';

  @override
  String get askLetterListSubtitle => 'Votre boîte de conseils védiques';

  @override
  String get askLetterListToday => 'Aujourd’hui';

  @override
  String get askLetterListYesterday => 'Hier';

  @override
  String get askLetterListEmpty => 'Vos lettres apparaîtront ici.';

  @override
  String get askLetterListComposeSemantics => 'Consulter The Priest';

  @override
  String get conversationListEmptyTitle =>
      'Votre boîte aux lettres est encore vide.';

  @override
  String get conversationListEmptyDescription =>
      'Envoyez votre première question pour recevoir une réponse de The Priest.';

  @override
  String get conversationListStartAsking => 'Poser une question';

  @override
  String get conversationSuggestionTopicGeneral => 'Général';

  @override
  String get conversationSuggestionTopicSelf => 'Soi';

  @override
  String get conversationSuggestionTopicLove => 'Amour';

  @override
  String get conversationSuggestionTopicSocial => 'Vie sociale';

  @override
  String get conversationSuggestionTopicWork => 'Travail';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Quels imprévus pourraient survenir cette semaine, et comment m’y préparer ?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'J’ai quelque chose d’important à faire aujourd’hui. Quelles énergies me soutiennent ?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Comment organiser ma semaine pour profiter au mieux de mes meilleurs jours ?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Sur quoi devrais-je me concentrer pour bien vivre la journée de demain ?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Quel thème traverse ma semaine, et où porter mon attention ?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Quels tournants m’attendent d’ici la fin de l’année ?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'J’envisage un grand choix de vie. Quand aurai-je les idées les plus claires pour décider ?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'J’ai envie de m’évader. Quelle période de l’année serait la meilleure pour partir ?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Je pense à repartir de zéro dans une nouvelle ville. Est-ce le bon moment ?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Que devrais-je prendre en compte avant de m’installer dans mon propre logement ?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'J’envisage un achat important. Dois-je me lancer ou attendre encore ?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'J’ai envie de changer de style. Est-ce le bon moment ?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Quelle période de ma vie m’apportera le plus d’évolution et de satisfaction ?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Je me retrouve toujours dans la même situation. Quel schéma devrais-je rompre ?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Je traverse une période difficile. Qu’est-ce qui pourrait m’aider à en sortir ?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Beaucoup de choses changent dans ma vie. Qu’est-ce qui pourrait me servir de repère ?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Tout se passe bien en ce moment. Comment préserver cette période favorable ?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Un rêve de la nuit dernière me reste en tête. Quel message pourrait-il contenir ?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Quels petits rituels ou porte-bonheur pourraient soutenir mon énergie cette semaine ?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Qu’est-ce que cette année m’invite à apprendre ?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Qui suis-je au fond, au-delà des rôles que je joue chaque jour ?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Quels talents naturels est-ce que je sous-exploite, et quelles habitudes me freinent ?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Qu’est-ce qui m’aiderait à me faire davantage confiance et à affirmer qui je suis ?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'J’ai du mal à accepter certaines parts de moi. Comment faire la paix avec elles ?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Dans quel domaine de ma vie le moment est-il venu de franchir une nouvelle étape ?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Qu’est-ce qui me procure vraiment de la joie, et comment lui faire plus de place ?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'J’ai tendance à trop réfléchir à mes choix. Comment décider plus sereinement ?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Comment distinguer mon intuition de mes peurs ?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Quelle pratique de calme intérieur apaiserait le mieux mon esprit ?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'À quel moment de la journée est-ce que je me sens naturellement le plus en équilibre ?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Mon humeur passe d’un extrême à l’autre. Qu’est-ce qui pourrait me stabiliser au quotidien ?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'J’ai moins d’énergie pour agir. Comment retrouver ma motivation ?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Tout ce que je dois gérer me pèse. Comment alléger cette charge ?';

  @override
  String get conversationSuggestionSelfDirection =>
      'J’ai perdu mes repères dernièrement. Quel petit pas pourrait m’aider à les retrouver ?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Quelle serait pour moi la façon la plus saine de décompresser après une journée tendue ?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Quelle routine quotidienne m’aiderait à me sentir au mieux ?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Que révèle, au fond, mon rapport à l’argent ?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Que dit mon thème natal de mes besoins émotionnels ?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Comment faire preuve de plus de bienveillance envers moi-même quand je fais des erreurs ?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Quelles habitudes pour prendre soin de moi correspondent le mieux à mon thème ?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Quelle période de ma vie est la plus propice à une rencontre amoureuse profonde ?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'L’amour pourrait-il entrer dans ma vie dans les prochains mois ?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Que me réservent les douze prochains mois sur le plan amoureux ?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Qu’est-ce qui pourrait m’empêcher de rencontrer la bonne personne ?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Quelqu’un de mon entourage pourrait-il avoir des sentiments que je n’ai pas remarqués ?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Je viens de rencontrer quelqu’un qui m’attire. Cela vaut-il la peine d’explorer ce lien ?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'La personne avec qui je partagerai ma vie est-elle peut-être déjà dans mon entourage ?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Je retiens mes sentiments pour quelqu’un. Comment les lui exprimer ?';

  @override
  String get conversationSuggestionLoveDate =>
      'Quel type de rendez-vous m’aiderait à créer un vrai lien ?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Quelles qualités devrais-je rechercher chez un partenaire de vie ?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Sur quels points mon partenaire et moi nous accordons-nous naturellement, et où sont nos désaccords ?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Comment nous rapprocher et construire un lien plus profond ?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Quelles habitudes pourraient nuire discrètement à ma relation ?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Mon partenaire et moi souhaitons-nous vraiment le même avenir ?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Les choses semblent différentes entre nous dernièrement. Comment renouer avec mon partenaire ?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Notre proximité va et vient. Qu’est-ce qui explique ces rapprochements et ces distances ?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Sommes-nous prêts à vivre ensemble ?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Quand le mariage pourrait-il faire partie de mon parcours ?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Que peut m’apprendre ma dernière relation sur mes besoins en amour ?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Je souffre encore d’une rupture. Qu’est-ce qui m’aiderait à guérir ?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Quelles relations me font du bien, et lesquelles m’épuisent ?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Les autres me déçoivent souvent. Mes attentes sont-elles réalistes ?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Comment les autres me perçoivent-ils lors d’une première rencontre ?';

  @override
  String get conversationSuggestionSocialGathering =>
      'J’ai reçu une invitation à une rencontre. Cela vaut-il la peine d’y aller ?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Comment aborder les questions d’argent avec mes amis sans abîmer notre amitié ?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'J’ai besoin de soutien, mais j’ai du mal à en demander. Comment faire le premier pas ?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Ma famille a pour moi des projets qui ne me correspondent pas. Comment lui parler de ma propre voie ?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Comment me faire de nouveaux amis plus facilement ?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Avec quel type de personnes ai-je le plus d’affinités en amitié ?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Comment être un meilleur ami pour les personnes qui comptent pour moi ?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Un ami proche et moi nous sommes brouillés. Comment nous réconcilier ?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Comment améliorer ma relation avec ma famille ?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Comment gérer les tensions avec ma famille ou ma belle-famille ?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Comment poser mes limites sans blesser les personnes que j’aime ?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Pourquoi est-ce que je ressens parfois de la solitude, même quand je suis avec d’autres personnes ?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Comment exprimer plus clairement mes pensées et mes émotions aux autres ?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Quelqu’un s’intéresse à moi, mais ce n’est pas réciproque. Comment le lui dire avec douceur ?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Est-ce le bon moment pour rejoindre une communauté, un club ou un groupe ?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Quand serait-il bon d’organiser une réunion de famille ou des retrouvailles entre amis ?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Comment contribuer au bien-être des personnes et de la communauté qui m’entourent ?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Que puis-je faire cette année pour progresser dans ma carrière ?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Est-ce le bon moment pour demander une augmentation ?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Mon poste actuel ne me motive plus. Quel travail aurait du sens pour moi ?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'J’hésite entre rester à mon poste et le quitter. Que devrais-je prendre en compte ?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Comment faciliter ma prochaine recherche d’emploi ?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Comment améliorer ma relation de travail avec mon responsable ?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'On me propose davantage de responsabilités, mais la réaction de mon équipe m’inquiète. Comment aborder cela ?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Quel type de responsable suis-je naturellement, et comment aider mon équipe à donner le meilleur ?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Comment faire entendre mes idées au travail ?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Quelle direction générale prend ma carrière cette année ?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Quel travail correspond à mes talents naturels ?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Ai-je les qualités nécessaires pour travailler à mon compte ?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'J’ai une idée d’entreprise. Est-ce le bon moment pour me lancer ?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'À quoi devrais-je réfléchir avant de m’associer avec une connaissance ?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Mon activité tourne au ralenti. Qu’est-ce qui pourrait l’aider à repartir ?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Reprendre des études donnerait-il à ma carrière l’élan que je cherche ?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Comment étudier d’une façon adaptée à mon fonctionnement ?';

  @override
  String get conversationSuggestionWorkExam =>
      'Un examen important approche. Comment garder mon calme et faire de mon mieux ?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Quelles démarches m’aideraient à me sentir plus en sécurité financièrement ?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'J’ai mis de l’argent de côté. Comment envisager de le faire fructifier ?';

  @override
  String get conversationComposeDescription =>
      'Partagez ce qui vous préoccupe. The Priest s’appuiera sur votre thème pour vous éclairer et vous conseiller.';

  @override
  String get conversationComposePlaceholder => 'Saisissez votre question…';

  @override
  String get conversationComposeQuoteLabel => 'Question à The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Retirer la citation';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Citation : $quote';
  }

  @override
  String get conversationListErrorTitle =>
      'Impossible de charger les conversations.';

  @override
  String get conversationListErrorDescription =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get conversationListRetry => 'Réessayer';

  @override
  String get conversationComposeLocationUnavailable =>
      'Impossible de déterminer votre position actuelle. Activez l’accès à la localisation et réessayez.';

  @override
  String get conversationDetailYourLabel => 'Vous';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel =>
      'The Priest lit votre message';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Étude de votre thème pour vous éclairer et vous conseiller';

  @override
  String get conversationWaitingReviewingShared =>
      'Examen attentif de ce que vous avez partagé';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Exploration de ce qui compte pour vous';

  @override
  String get conversationWaitingConnectingInformation =>
      'Mise en relation des informations fournies';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Examen de différents points de vue sur votre question';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Rassemblement des points essentiels';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Préparation de votre réponse';

  @override
  String get conversationWaitingReadingChart => 'Lecture de votre thème natal';

  @override
  String get conversationWaitingQuestionInChart =>
      'Mise en contexte de votre question dans votre thème';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Mise en relation des éléments de votre thème natal';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Recherche des liens pertinents dans votre thème';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Exploration des thèmes dominants de votre carte natale';

  @override
  String get conversationWaitingChartAndInterest =>
      'Liens entre votre thème et ce qui compte pour vous';

  @override
  String get conversationWaitingChartPerspectives =>
      'Recherche de nouveaux éclairages dans votre thème natal';

  @override
  String get conversationWaitingChartConsiderations =>
      'Exploration de pistes à considérer dans votre thème';

  @override
  String get conversationWaitingDistillingUseful =>
      'Sélection des éléments qui pourraient vous être utiles';

  @override
  String get conversationWaitingConnectingContext =>
      'Liens entre ces éclairages et votre situation';

  @override
  String get conversationWaitingClearExplanation =>
      'Recherche d’une explication claire et accessible';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Rassemblement des éclairages et des suggestions pour vous';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Réflexion sur des suggestions adaptées à votre situation';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Organisation des points essentiels de votre réponse';

  @override
  String get conversationDetailIncomplete => 'Réponse incomplète';

  @override
  String get conversationDetailGenerationFailed =>
      'Impossible de générer la réponse.';

  @override
  String get conversationDetailRetryGeneration => 'Poser à nouveau la question';

  @override
  String get conversationDetailReconnecting => 'Tentative de reconnexion…';

  @override
  String get conversationDetailOffline =>
      'Vous consultez les messages enregistrés. Reconnectez-vous pour charger la dernière réponse.';

  @override
  String get conversationDetailLoadingOlder =>
      'Chargement des messages précédents';

  @override
  String get conversationDetailRetryOlder => 'Réessayer';

  @override
  String get conversationDetailJumpToLatest => 'Aller au dernier message';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Impossible de charger cette conversation.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get conversationDetailRetry => 'Réessayer';

  @override
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  ) {
    return '$sender, $time : $content';
  }

  @override
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  ) {
    return '$sender : $content';
  }

  @override
  String get settingsAstrologySystemTitle => 'Système astrologique';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsStatusChecking => 'Vérification…';

  @override
  String get settingsNotificationsStatusEnabled => 'Activées';

  @override
  String get settingsNotificationsStatusProvisional => 'Provisoires';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Non configurées';

  @override
  String get settingsNotificationsStatusDisabled => 'Désactivées';

  @override
  String get settingsNotificationsStatusUnavailable => 'Indisponibles';

  @override
  String get westernDescription =>
      'L’astrologie sidérale revisitée selon une approche occidentale, centrée sur la personnalité, la profondeur émotionnelle, les relations et les interactions planétaires';

  @override
  String get westernSystemName => 'Astrologie sidérale';

  @override
  String get vedicDescription =>
      'L’astrologie védique (Jyotish), centrée sur les nakshatras, les dashas, les cycles de vie et les périodes où les grands thèmes se manifestent';

  @override
  String get settingsReadingVoiceTitle => 'Ton des interprétations';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Conteur poétique';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Choisissez le style qui guidera votre interprétation astrologique';

  @override
  String get settingsReadingDepthTitle => 'Niveau de détail';

  @override
  String get settingsReadingDepthBalanced => 'Équilibré';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Choisissez le niveau de détail spirituel de votre carte de vie';

  @override
  String get settingsJournalSecurityPinTitle => 'Code PIN du journal';

  @override
  String get settingsJournalSecurityPinCreate => 'Créer un code PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Modifier le code PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle =>
      'ABONNEMENT ET PORTEFEUILLE';

  @override
  String get settingsCurrentSubscriptionTitle => 'Abonnement actuel';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratuit (actif)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (actif)';

  @override
  String get settingsRestorePurchasesTitle => 'Restaurer les achats';

  @override
  String get settingsLegalsSectionTitle => 'INFORMATIONS LÉGALES';

  @override
  String get settingsTermsAndConditionsTitle => 'Conditions générales';

  @override
  String get settingsPrivacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get settingsLogoutTitle => 'Se déconnecter';

  @override
  String get settingsDeleteAccountTitle => 'Supprimer le compte';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageOptionEnglish => 'Anglais';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamien';

  @override
  String get somethingWentWrong =>
      'Un problème est survenu. Veuillez réessayer.';

  @override
  String get updateSuccess => 'Mise à jour effectuée.';

  @override
  String get logoutConfirmTitle => 'Vous partez pour le moment ?';

  @override
  String get logoutConfirmDescription =>
      'Vous pourrez vous reconnecter à tout moment. Votre journal, vos interprétations et votre parcours seront conservés.';

  @override
  String get logoutConfirmStay => 'Rester';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountConfirmDescription =>
      'Votre compte sera désactivé maintenant, puis supprimé définitivement après 30 jours. Pour annuler la suppression, reconnectez-vous avant cette date et confirmez sa réactivation. Après 30 jours, vous perdrez :';

  @override
  String get deleteAccountJournalData =>
      'Toutes vos entrées et notes personnelles du journal';

  @override
  String get deleteAccountAskHistory =>
      'Tout l’historique de vos questions astrologiques';

  @override
  String get deleteAccountSubscriptionData => 'Vos données d’abonnement';

  @override
  String get deleteAccountPermanently => 'Supprimer le compte dans 30 jours';

  @override
  String get reactivateAccountTitle => 'Réactiver votre compte ?';

  @override
  String get reactivateAccountDescription =>
      'La suppression de votre compte est programmée. En continuant, vous le réactiverez, annulerez la demande de suppression et arrêterez le délai de 30 jours. Votre journal et vos interprétations resteront disponibles.';

  @override
  String get reactivateAccountConfirm => 'Réactiver et se connecter';

  @override
  String get reactivateAccountCancel => 'Maintenir la suppression programmée';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get deleteAccountSuccess =>
      'Votre compte est désactivé et sa suppression est programmée dans 30 jours.';

  @override
  String get logoutSuccess => 'Déconnexion réussie.';

  @override
  String get conversationLocationPermissionTitle =>
      'Autoriser la localisation pour consulter The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Votre position aide The Priest à adapter ses conseils à l’endroit où vous êtes. Votre question et sa description sont conservées ici et ne seront pas envoyées avant votre autorisation.';

  @override
  String get conversationLocationPermissionAction =>
      'Autoriser la localisation';

  @override
  String get conversationLocationSettingsDescription =>
      'La localisation est désactivée pour Astara. Activez-la dans les réglages, puis revenez pour continuer. Votre question et sa description resteront ici jusqu’à votre autorisation.';

  @override
  String get onboardingLocationTitle => 'Avant de commencer';

  @override
  String get onboardingLocationDescription =>
      'Nous pourrons parfois vous demander votre position pour rendre vos interprétations plus précises. Nous ne partagerons ni ne vendrons jamais votre position à un tiers.';

  @override
  String get onboardingLocationAllow => 'Autoriser';

  @override
  String get onboardingLocationSkip => 'Passer pour le moment';

  @override
  String get locationPermissionSettingsTitle => 'Activer la localisation';

  @override
  String get locationPermissionSettingsDescription =>
      'La localisation est désactivée pour Astara. Activez-la dans les réglages pour adapter vos interprétations à l’endroit où vous êtes.';

  @override
  String get locationPermissionSettingsOpenAction => 'Ouvrir les réglages';

  @override
  String get locationPermissionSettingsDismiss => 'Pas maintenant';

  @override
  String get notificationPermissionSettingsTitle => 'Activer les notifications';

  @override
  String get notificationPermissionSettingsDescription =>
      'Les notifications sont désactivées pour Astara. Activez-les dans les réglages pour rester informé.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Ouvrir les réglages';

  @override
  String get rectificationScreenTitle =>
      'Rectification de l’heure de naissance';

  @override
  String get rectificationIntroParagraph1 =>
      'Une heure de naissance exacte aide à améliorer la précision de votre thème natal et de votre carte de vie.';

  @override
  String get rectificationIntroParagraph2 =>
      'Notre IA compare les événements importants de votre passé pour estimer l’heure de naissance qui correspond le mieux aux informations disponibles.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Votre première rectification est entièrement gratuite.';

  @override
  String get rectificationIntroStartButton => 'Commencer';

  @override
  String get rectificationScreeningStepLabel => 'ÉTAPE 1/2 : ÉVALUATION';

  @override
  String get rectificationScreeningTitle =>
      'Connaissez-vous votre heure de naissance ?';

  @override
  String get rectificationScreeningSubtitle =>
      'Cette information aide l’IA à choisir l’approche d’analyse adaptée.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Je connais seulement une plage horaire';

  @override
  String get rectificationScreeningRangeFromLabel => 'De';

  @override
  String get rectificationScreeningRangeToLabel => 'À';

  @override
  String get rectificationScreeningRangeError =>
      'La plage horaire doit être supérieure à 0 et ne pas dépasser 4 heures.';

  @override
  String get rectificationScreeningNoteAdd => 'Ajouter une note';

  @override
  String get rectificationScreeningNoteHide => 'Masquer la note';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Ex. : D’après ma mère, ma naissance aurait eu lieu vers midi, entre 11 h et 13 h.';

  @override
  String get rectificationScreeningContinueButton => 'Continuer';

  @override
  String get rectificationQaStepLabel => 'ÉTAPE 2/2 : INFORMATIONS';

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
  String get rectificationQaPriestSubtitle => 'Analyse de votre thème natal';

  @override
  String get rectificationQaComposerPlaceholder => 'Saisissez votre réponse…';

  @override
  String get rectificationQaWaitingLabel => 'The Priest lit votre thème';

  @override
  String get rectificationQaQuotaExhausted =>
      'Vous avez utilisé votre rectification de ce mois. Revenez le mois prochain pour préciser à nouveau votre heure de naissance.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Vous avez déjà utilisé la rectification gratuite de ce compte. Passez à Pro pour préciser à nouveau votre heure de naissance.';

  @override
  String get rectificationQaResultLabel => 'Résultat préliminaire';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendant / Lagna : $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Appliquer';

  @override
  String get rectificationQaResultSkipButton => 'Passer';

  @override
  String get rectificationApplySheetTimeLabel => 'Heure de naissance choisie';

  @override
  String get rectificationApplySheetWarning =>
      'Vous pouvez changer l’heure choisie pendant 2 jours. Ensuite, votre thème sera verrouillé et vous devrez lancer une nouvelle rectification pour le préciser.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 jours';

  @override
  String get rectificationApplySheetConfirmButton => 'Confirmer et appliquer';

  @override
  String get rectificationApplySheetBackButton => 'Revenir';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 Carte de vie débloquée ! Vous avez 2 jours pour choisir gratuitement une autre option.';

  @override
  String get rectificationSwapCountdownLabel => 'Temps restant pour modifier';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days j';
  }

  @override
  String get rectificationSwapExplanation =>
      'Vous êtes encore dans le délai de 2 jours permettant de changer gratuitement. Choisissez une autre option ci-dessous si vous souhaitez ajuster votre heure :';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score % de confiance';
  }

  @override
  String get rectificationSwapApplyNewOptionButton =>
      'Appliquer la nouvelle option';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'Ou souhaitez-vous recommencer ?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Nouvelle rectification';

  @override
  String get currentSubscriptionTitle => 'Votre abonnement';

  @override
  String get currentSubscriptionSubtitle =>
      'Gérez votre formule et découvrez ce qu’elle comprend';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro mensuel';

  @override
  String get currentSubscriptionPlanYearly => 'Pro annuel';

  @override
  String get currentSubscriptionStatusActive => 'ACTIF';

  @override
  String get currentSubscriptionStatusGracePeriod => 'DÉLAI DE GRÂCE';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'NOUVELLE TENTATIVE DE PAIEMENT';

  @override
  String get currentSubscriptionStatusExpired => 'EXPIRÉ';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Prochain renouvellement : $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Expire le : $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ mois';

  @override
  String get currentSubscriptionPerYear => '/ an';

  @override
  String get currentSubscriptionThanks =>
      'Votre accès Pro est pleinement actif. Merci de faire partie d’Astara.';

  @override
  String get currentSubscriptionIncludedFeatures =>
      'FONCTIONNALITÉS PRO INCLUSES';

  @override
  String get currentSubscriptionPurchased =>
      'Vous êtes Pro. Toutes les fonctionnalités premium sont accessibles.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Interprétations audio Jyotishi illimitées';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Interprétations approfondies du thème natal';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Assistance et conseils astrologiques prioritaires';

  @override
  String get vedicProAdFreeEnvironment => 'Expérience sans publicité';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Sauvegarde chiffrée hors ligne et synchronisation du journal';

  @override
  String get journalSignInToReset => 'Se connecter pour réinitialiser';

  @override
  String get journalResetSuccessTitle => 'Votre code PIN a été réinitialisé';

  @override
  String get journalResetSuccessDescription =>
      'Votre nouveau code PIN est prêt. Vous pouvez maintenant l’utiliser pour ouvrir votre journal.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Le code PIN de votre journal a été mis à jour. Utilisez votre nouveau code à la prochaine ouverture.';

  @override
  String get journalBackToSettings => 'Retour aux réglages';

  @override
  String get userNotAuthenticated => 'Utilisateur non authentifié';

  @override
  String get commonSendFailedRetry => 'Échec de l’envoi, réessayer';

  @override
  String get commonSending => 'Envoi en cours';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Retrouvez votre accès aux astres';

  @override
  String get recoverCosmicAccessDescription =>
      'Vous avez déjà acheté Pro avec ce compte App Store ou sur un ancien appareil ? Appuyez ci-dessous pour restaurer et vérifier vos achats.';

  @override
  String get synastryWindowOneYear => 'L’année à venir';

  @override
  String get synastryWindowThreeYears => '± 3 ans';

  @override
  String get synastryWindowSevenYears => 'Les 7 prochaines années';

  @override
  String get synastryEmptyProfiles =>
      'Ajoutez un partenaire pour découvrir votre compatibilité.';

  @override
  String get synastryAddProfile => 'Ajouter un partenaire';

  @override
  String get synastryIntentLabel => 'Intention relationnelle';

  @override
  String get synastryIntentLove => 'Amour';

  @override
  String get synastryIntentFriendship => 'Amitié';

  @override
  String get synastryIntentPartnership => 'Partenariat';

  @override
  String get synastrySubmit => 'Explorer la compatibilité';

  @override
  String synastryRemaining(int count) {
    return 'Interprétations restantes : $count';
  }

  @override
  String get synastryScreenTitle => 'Compatibilité des thèmes';

  @override
  String get synastryScreenSubtitle =>
      'Comparez deux thèmes natals selon les principes du Kundli Milan pour explorer vos affinités.';

  @override
  String get synastryOwnChartLabel => 'Votre thème';

  @override
  String get synastryPartnerChartLabel => 'Son thème';

  @override
  String get synastryAddChartAction => 'Ajouter';

  @override
  String get synastryFeatureCompatibilityPoints => 'Points de compatibilité';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Conjonctions planétaires';

  @override
  String get synastryFeatureKarmicBonding =>
      'Indicateurs de liens spirituels et karmiques';

  @override
  String get synastryFeatureSealedRemedies =>
      'Remèdes astrologiques scellés de The Priest';

  @override
  String get synastryHistoryTitle => 'Partenaires déjà étudiés';

  @override
  String synastryProfileCapFree(int count) {
    return 'Vous avez atteint la limite de $count profils de la formule gratuite.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Passer à Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Vous avez atteint la limite de $count profils de la formule Pro.';
  }

  @override
  String get synastryReadingPendingLabel => 'Chargement';

  @override
  String get synastryBirthDateHint => 'JJ / MM / AAAA';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Période d’interprétation';

  @override
  String get synastrySheetTitle => 'Ajouter une personne';

  @override
  String get synastrySheetSubtitle =>
      'Saisissez les données de naissance avec précision pour des calculs de compatibilité Ashtakoota exacts.';

  @override
  String get synastryBirthDateLabel => 'Date de naissance';

  @override
  String get synastryBirthTimeLabel => 'Heure de naissance';

  @override
  String get synastrySaveProfile => 'Enregistrer le partenaire';

  @override
  String get synastryPendingTitle => 'Analyse de la compatibilité…';

  @override
  String get synastryPendingSubtitle =>
      'The Priest lit et relie les informations pour préparer votre interprétation personnelle. Cela peut prendre quelques minutes !';

  @override
  String get synastryPendingPreparationTitle =>
      'Rassemblement des informations';

  @override
  String get synastryPendingPreparationDescription =>
      'Comparaison de vos données de compatibilité';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Organisation de vos informations respectives';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Mise en relation des deux thèmes';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Préparation des données de votre interprétation';

  @override
  String get synastryPendingNarrativeTitle => 'Lecture de votre compatibilité';

  @override
  String get synastryPendingNarrativeDescription =>
      'Mise en relation des éléments de votre interprétation';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Exploration de vos points communs';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Examen des ressemblances et des différences';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Étude de votre dynamique relationnelle';

  @override
  String get synastryPendingFinalizationTitle => 'Dernières étapes';

  @override
  String get synastryPendingFinalizationDescription =>
      'Votre résultat sera enregistré dans les notifications';

  @override
  String get synastryPendingLeaveHint =>
      'Vous pouvez quitter cette page et revenir plus tard.';

  @override
  String get welcomeToPro => 'Bienvenue dans Astara Pro';

  @override
  String get synastryViewLabel => 'Voir la synastrie';

  @override
  String get lifeAspectUnlockReadingButton =>
      'Accéder à l’interprétation complète';

  @override
  String get synastryLockedUnlockButton => 'Ouvrir la lettre complète';

  @override
  String get synastryLettersScreenTitle => 'Lettres';

  @override
  String get synastryLettersEmpty =>
      'Aucune lettre de compatibilité pour le moment. Explorez la synastrie pour en créer une.';

  @override
  String get synastryLettersErrorTitle => 'Impossible de charger vos lettres.';

  @override
  String get synastryLettersErrorDescription =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get synastryLettersRetry => 'Réessayer';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Lettre de compatibilité — $intent avec $name';
  }

  @override
  String get synastryLetterStateSealed => 'Scellée';

  @override
  String get synastryLetterStateOpened => 'Ouverte';

  @override
  String get synastryLetterStateLocked =>
      'Votre accès a expiré. Renouvelez ou réactivez une formule donnant accès à cette lettre pour la consulter.';

  @override
  String get synastryResultScreenTitle => 'Résultat de synastrie';

  @override
  String get synastryResultSealedTitle =>
      'Appuyez pour ouvrir votre interprétation';

  @override
  String get synastryResultSealedSubtitle =>
      'Découvrez ce que les astres révèlent de votre lien.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Impossible d’ouvrir cette lettre.';

  @override
  String get synastryReadingScreenTitle => 'Lettre de compatibilité scellée';

  @override
  String get synastryReadingTabOverview => 'Aperçu';

  @override
  String get synastryReadingTabScore => 'Score de compatibilité';

  @override
  String get synastryReadingHighlightsHeading =>
      'Points clés de l’interprétation';

  @override
  String get synastryReadingKootaHeading =>
      'Détails de l’Ashta Koota (8 kootas)';

  @override
  String get synastryReadingLockedTitle => 'Cette lettre est verrouillée';

  @override
  String get synastryReadingLockedDescription =>
      'Renouvelez ou réactivez un abonnement donnant accès à cette lettre de compatibilité pour la relire.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Conjonctions étroites';

  @override
  String get synastryReadingOverviewLabel =>
      'Aperçu de la synastrie astrologique';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Votre ascendant est en $signA\nL’ascendant de $partnerName est en $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Relation entre le maître de votre ascendant et celui de $partnerName : $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Même maître';

  @override
  String get synastryLordRelationshipFriend => 'Maîtres amis';

  @override
  String get synastryLordRelationshipEnemy => 'Maîtres ennemis';

  @override
  String get synastryLordRelationshipNeutral => 'Maîtres neutres';

  @override
  String get synastryReadingLagnaSameSign => 'Même signe ascendant';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Parcours des demeures lunaires';

  @override
  String get synastryDashaTagSupportive => 'Favorable';

  @override
  String get synastryDashaTagNeutral => 'Neutre';

  @override
  String get synastryDashaTagCaution => 'Prudence';

  @override
  String get synastryDashaJourneyThisYear =>
      'Votre parcours relationnel cette année';

  @override
  String get synastryDashaLevelMajor => 'Majeure';

  @override
  String get synastryDashaLevelSub => 'Sous-période';

  @override
  String get synastryDashaLevelSubSub => 'Sous-sous-période';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Force exceptionnelle';

  @override
  String get synastryConjunctionStrengthStrong => 'Forte attraction';

  @override
  String get synastryConjunctionStrengthModerate => 'Influence stable';

  @override
  String get synastrySubmissionSuccess => 'Profil créé';

  @override
  String get synastryKootaSocialArchetype => 'Archétype social';

  @override
  String get synastryKootaMutualAttractionType => 'Type d’attraction mutuelle';

  @override
  String get synastryKootaLunarFortuneCycle => 'Cycle de chance lunaire';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Type de compatibilité instinctive';

  @override
  String get synastryKootaMentalRapport => 'Entente mentale';

  @override
  String get synastryKootaTemperamentGroup => 'Groupe de tempérament';

  @override
  String get synastryKootaMoonSignHarmony => 'Harmonie des signes lunaires';

  @override
  String get synastryKootaElementalChannel => 'Canal élémentaire';

  @override
  String get synastryKootaUnknown => 'Facteur de compatibilité';

  @override
  String get contentReadingLoadFailedTitle =>
      'Impossible de charger votre interprétation';

  @override
  String get contentReadingLoadFailedDescription =>
      'Un problème est survenu. Veuillez réessayer.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get calendarPersonalPhases => 'Phases personnelles';

  @override
  String get calendarPersonalIntervals => 'Intervalles personnels d’origine';

  @override
  String get calendarMuhurtaWindows => 'Horaires selon votre objectif';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count plages horaires omises de la citation.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count intervalles omis de la citation.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Continuer sans votre heure de naissance ?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Vous pouvez continuer. Trouvez et appliquez ensuite votre heure de naissance dans Cycles pour débloquer votre Carte de Vie.';

  @override
  String get onboardingUnknownTimeAgree => 'Accepter';

  @override
  String get onboardingChooseLanguage => 'Choisissez votre langue';

  @override
  String get chartFindBirthTimeAction => 'Trouver mon heure de naissance';

  @override
  String get nakshatraAshwini => 'Ashwini (Guérison & Renouveau)';

  @override
  String get nakshatraBharani => 'Bharani (Portage & Transformation)';

  @override
  String get nakshatraKrittika => 'Krittika (Coupe & Purification)';

  @override
  String get nakshatraRohini => 'Rohini (Croissance & Fertilité)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Quête & Découverte)';

  @override
  String get nakshatraArdra => 'Ardra (Tempête & Transformation)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Renouveau & Retour)';

  @override
  String get nakshatraPushya => 'Pushya (Nutrition & Croissance)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Étreinte & Lien)';

  @override
  String get nakshatraMagha => 'Magha (Royauté & Ascendance)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Plaisir & Créativité)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Partenariat & Engagement)';

  @override
  String get nakshatraHasta => 'Hasta (Habileté & Savoir-faire)';

  @override
  String get nakshatraChitra => 'Chitra (Beauté & Éclat)';

  @override
  String get nakshatraSwati => 'Swati (Indépendance & Liberté)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambition & Réussite)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Amitié & Dévotion)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Leadership & Autorité)';

  @override
  String get nakshatraMula => 'Mula (Racines & Origines)';

  @override
  String get nakshatraPurvaAshadha =>
      'Purva Ashadha (Détermination & Victoire)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Endurance & Triomphe)';

  @override
  String get nakshatraShravana => 'Shravana (Écoute & Apprentissage)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Richesse & Rythme)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Guérison & Mystère)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Profondeur & Sagesse)';

  @override
  String get nakshatraRevati => 'Revati (Prospérité & Protection)';

  @override
  String get adsMeasurementTitle => 'Mesure publicitaire';

  @override
  String get adsMeasurementDescription =>
      'Autorisez Astara à partager les événements d’installation, d’essai et d’achat avec Google, Meta et TikTok pour mesurer les publicités. Votre choix ne limite pas l’accès à l’application et peut être modifié dans le profil.';

  @override
  String get adsMeasurementAllow => 'Autoriser la mesure';

  @override
  String get adsMeasurementDecline => 'Ne pas autoriser';
}
