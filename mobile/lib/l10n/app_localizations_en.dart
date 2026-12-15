// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeViewPaywall => 'View Paywall';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name!';
  }

  @override
  String get homeGreetingFallback => 'Hello!';

  @override
  String get homeUpcomingPlay => 'Play';

  @override
  String get homeUpcomingTitle => 'Upcoming Event';

  @override
  String get homeChatWithPriest => 'Chat with The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'No major transits in the next 3 months.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'We couldn\'t load your upcoming transits. Please try again.';

  @override
  String get homeTransitOrbitLabel => 'Transit timeline';

  @override
  String get homeTransitOrbitToday => 'Now';

  @override
  String get homeTransitOrbitTimingPast => 'Past';

  @override
  String get homeTransitOrbitTimingOngoing => 'Ongoing';

  @override
  String get homeTransitOrbitTimingFuture => 'Future';

  @override
  String get homeTransitOrbitViewDetail => 'View detail';

  @override
  String get homeTransitOrbitAsk => 'Ask about this transit';

  @override
  String homeTransitHouseLabel(int house) {
    return 'House $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'ENTRY';

  @override
  String get homeTransitMilestoneExact => 'EXACT';

  @override
  String get homeTransitMilestoneExit => 'EXIT';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Vedic chart',
      'other': 'Sidereal Astrology chart',
    });
    return 'Chart connection · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'an aspect',
      'ingress': 'an event',
      'event': 'an event',
      'other': '$source',
    });
    return '$planet in $sign, linked to house $house through $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Period',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Period',
      'antar': 'Sub-period',
      'praty': 'Minor period',
      'other': 'Period',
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
      other: 'governs houses $houses',
      one: 'governs house $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'natal placement: house $house';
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
      'other': 'Chart',
    });
    return '$_temp0 link through $lord ($tier) as $planet moves through $sign, house $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'House $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Period';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'Why this matters to you';

  @override
  String get copy => 'Copy';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Active at $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Ask The Priest';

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
    return '$planet moved from $fromSign to $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet entered $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet turned retrograde in $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet resumed direct motion in $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet is in $sign and moving through a new phase of the transit.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is currently in $sign, bringing the themes of $focus into the context of this sign.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet moved from $fromPosition to $toPosition, showing the transit shifting from one context into another.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet is now moving through $nakshatra. This position adds another layer to how the themes of $focus are expressed.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra is ruled by $ruler, so the influence of $ruler adds another layer to the transit of $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet is in Pada $division of $nakshatra, further refining how this influence is expressed within the nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet moved from nakshatra $fromNakshatra to $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet entered nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet moved from $fromNakshatra to $toNakshatra in $sign. The transit remains within the same sign, while the themes of $focus now take on the tone of $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet is now in $toNakshatra within $sign. The themes of $focus are therefore being expressed through the tone of this nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra is ruled by $ruler, so the influence of $ruler adds another layer to how this transit is expressed.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet is now in Pada $pada of $toNakshatra, refining how the influence of this nakshatra is expressed.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet moved from Pada $fromPada to Pada $toPada of $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet entered Pada $toPada of $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet changed Pada within $nakshatra.';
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
    return '$planet moved from Pada $fromPada to Pada $toPada of $nakshatra in $sign. This is a subtler shift within the same nakshatra, changing how the themes of $focus are expressed.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet is now in a new Pada of $nakshatra in $sign. This position further refines how the themes of $focus are expressed without changing the nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Use this change as a point of reflection on the themes this planet is bringing into focus.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign casts its $house Drishti toward $aspected in $aspectedSign. This casting places the themes of $aspecting in direct relationship with the themes of $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Active next ${count}h';
  }

  @override
  String get transitDetailClose => 'Close transit detail';

  @override
  String get transitDetailWesternNorthNode => 'North Node';

  @override
  String get transitDetailWesternSouthNode => 'South Node';

  @override
  String get transitDetailFocusSun => 'purpose, vitality, and self-expression';

  @override
  String get transitDetailFocusMoon =>
      'emotions, security, and how you respond';

  @override
  String get transitDetailFocusMercury =>
      'thinking, communication, and how you process information';

  @override
  String get transitDetailFocusVenus =>
      'relationships, harmony, and what you value';

  @override
  String get transitDetailFocusMars =>
      'drive, action, and how you use your energy';

  @override
  String get transitDetailFocusJupiter =>
      'growth, beliefs, and how you search for meaning';

  @override
  String get transitDetailFocusSaturn =>
      'responsibility, limits, and what needs to be built with care';

  @override
  String get transitDetailFocusRahu =>
      'ambition, attention, and experiences you feel drawn toward';

  @override
  String get transitDetailFocusKetu =>
      'release, detachment, and what has become familiar';

  @override
  String get transitDetailFocusUranus =>
      'change, freedom, and the need to do things differently';

  @override
  String get transitDetailFocusNeptune =>
      'intuition, ideals, and what is not yet fully clear';

  @override
  String get transitDetailFocusPluto =>
      'transformation, power, and deeper change';

  @override
  String get transitDetailFocusUnknown =>
      'the themes this planet is bringing into focus';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet continues through $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has entered $sign, bringing the themes of $focus into a new context.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has entered $sign, opening a new context for the themes of $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has turned retrograde in $sign, bringing the themes of $focus back into closer review.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has turned retrograde in $sign, bringing the themes of $focus back into focus for closer review.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has resumed direct motion in $sign, marking a new phase for the themes of $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet has resumed direct motion in $sign, moving the themes of $focus into a new phase.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet is still moving through $sign. The themes of $focus remain in the same sign context, while the transit shifts in emphasis.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Is there something within this theme that is worth revisiting more carefully right now?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Is there something within this theme that now feels ready to move forward?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Do you notice any subtle shift within the same overall theme?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Notice how the emphasis changes as the planet moves into a new nakshatra.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Which smaller detail within this theme deserves a little more attention?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Notice how the themes of $focus may be showing up differently during this phase.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign is reaching toward $aspected in $aspectedSign. The themes of growth, belief, and meaning carried by $aspecting meet the emotions and inner responses represented by $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign casts its ninth Drishti toward $aspected in $aspectedSign. The themes of growth, belief, and meaning carried by $aspecting are directed toward the emotions and inner responses represented by $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'The themes of $castingFocus are interacting with the themes of $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Could a wider perspective help you understand what you are feeling more clearly?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign are bringing their influences together. This connection makes the themes of both planets more prominent at the same time.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign form a supportive connection. The themes of the two planets tend to cooperate and create room for constructive movement.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign form a more tense connection. Differences between the themes of the two planets become clearer and may call for a more active response.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign form a harmonious connection. The themes of the two planets tend to support one another more naturally.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign place two influences on opposite sides. This connection highlights the need to see both sides clearly and find balance between their themes.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign and $aspected in $aspectedSign form a connection that does not fit together easily. The themes of the two planets may need adjustment to work together more effectively.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting in $aspectingSign is connected with $aspected in $aspectedSign. This relationship brings the themes of both planets into focus at the same time.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'As the influence of $aspecting reaches toward $aspected, which theme feels most emphasized right now?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'As the themes of $aspecting and $aspected come into focus together, what deserves more of your attention?';
  }

  @override
  String get transitDetailReadingLabel => 'What this transit means';

  @override
  String get transitDetailGuidanceLabel => 'A gentle suggestion';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Active next ${count}m';
  }

  @override
  String get homeTransitTimingEnded => 'Just ended';

  @override
  String get astrologyPlanetSun => 'Sun';

  @override
  String get astrologyPlanetMoon => 'Moon';

  @override
  String get astrologyPlanetMercury => 'Mercury';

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
  String get astrologyPlanetNeptune => 'Neptune';

  @override
  String get astrologyPlanetPluto => 'Pluto';

  @override
  String get astrologyPlanetUnknown => 'A body';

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
  String get vedicZodiacSignUnknown => 'their Rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensity & Transformation)';

  @override
  String get zodiacSignAries => 'Aries';

  @override
  String get zodiacSignTaurus => 'Taurus';

  @override
  String get zodiacSignGemini => 'Gemini';

  @override
  String get zodiacSignCancer => 'Cancer';

  @override
  String get zodiacSignLeo => 'Leo';

  @override
  String get zodiacSignVirgo => 'Virgo';

  @override
  String get zodiacSignLibra => 'Libra';

  @override
  String get zodiacSignScorpio => 'Scorpio';

  @override
  String get zodiacSignSagittarius => 'Sagittarius';

  @override
  String get zodiacSignCapricorn => 'Capricorn';

  @override
  String get zodiacSignAquarius => 'Aquarius';

  @override
  String get zodiacSignPisces => 'Pisces';

  @override
  String get zodiacSignUnknown => 'their sign';

  @override
  String get homeRectificationCtaTitle => 'Rectification';

  @override
  String get homeRectificationCtaSubtitle => 'Update your birth time';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'No rectifications left this month';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'You\'ve used your rectification for this month. You can refine your birth time again at $time $date.';
  }

  @override
  String get notificationScreenTitle => 'Sealed Reply';

  @override
  String get notificationScreenEmpty => 'No sealed replies yet';

  @override
  String get notificationNew => 'New';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count hr';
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
    return '$count mo';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count yr';
  }

  @override
  String get notificationDetailBannerLabel => 'Notification details';

  @override
  String get notificationDetailClose => 'Close';

  @override
  String routeNotFound(String route) {
    return 'Not found: $route';
  }

  @override
  String get lifeMap => 'Life Map';

  @override
  String lifeMapHouseNumber(int number) {
    return 'House $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Life cycles';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Period',
      'antar': 'Sub-Period',
      'other': 'Minor-Period',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'No life cycle data is available yet.';

  @override
  String get chartCycleLevelUnavailable =>
      'No data is available for this cycle level.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return '$duration remaining';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Starts in $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Ask The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Ask about this life cycle and receive guidance from The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Period',
      'antar': 'Sub-Period',
      'other': 'Minor-Period',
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
    return 'How does $period from $dateRange affect me?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'How does $period from $dateRange in $majorPeriod affect me?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'How does $period from $dateRange in $subPeriod, in $majorPeriod affect me?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Starts in $count days',
      one: 'Starts in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Ended';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Elapsed $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Remaining $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 houses';

  @override
  String get chartLifeMapPlanetsTab => '9 planets';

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
    return 'Lunar mansion: $name (Quarter $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'No planetary placements are available yet.';

  @override
  String get lifeMapChartEmpty => 'No chart details are available yet.';

  @override
  String get lifeMapChartFailure => 'We couldn\'t load your chart details.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'We couldn\'t load this explanation. Please try again.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'YOUR FIRST HOUSE',
      '2': 'YOUR SECOND HOUSE',
      '3': 'YOUR THIRD HOUSE',
      '4': 'YOUR FOURTH HOUSE',
      '5': 'YOUR FIFTH HOUSE',
      '6': 'YOUR SIXTH HOUSE',
      '7': 'YOUR SEVENTH HOUSE',
      '8': 'YOUR EIGHTH HOUSE',
      '9': 'YOUR NINTH HOUSE',
      '10': 'YOUR TENTH HOUSE',
      '11': 'YOUR ELEVENTH HOUSE',
      '12': 'YOUR TWELFTH HOUSE',
      'other': 'YOUR HOUSE',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Zodiac sign';

  @override
  String get houseDetailPlanets => 'Planets in this house';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Ask about $house in your chart and receive guidance from The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identity · Appearance · Life Path',
      '2': 'Values · Resources · Security',
      '3': 'Communication · Learning · Connections',
      '4': 'Roots · Home · Belonging',
      '5': 'Creativity · Romance · Joy',
      '6': 'Routines · Work · Wellbeing',
      '7': 'Partnerships · Cooperation · Commitment',
      '8': 'Transformation · Intimacy · Shared resources',
      '9': 'Beliefs · Exploration · Higher learning',
      '10': 'Direction · Career · Responsibility',
      '11': 'Friendships · Community · Aspirations',
      '12': 'Inner life · Solitude · Letting go',
      'other': 'Your personal birth chart',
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
      'populated': 'with the planets $planets',
      'empty': 'with no resident planets',
      'other': 'with planetary data unavailable',
    });
    return 'What is $house in $sign, $_temp0, highlighting in my birth chart?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'There are no planets in this house.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Planet data for this house is not available yet.';

  @override
  String get houseDetailUnknownHouse => 'House details';

  @override
  String get houseDetailDirect => 'Direct';

  @override
  String get houseDetailRetrograde => 'Retrograde';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identity and how\nyou meet the world',
      '2': 'Values and the resources you build',
      '3': 'Communication and everyday connections',
      '4': 'Roots and your inner home',
      '5': 'Creativity and what brings you joy',
      '6': 'Daily rhythms and caring for yourself',
      '7': 'Partnerships and meaningful connection',
      '8': 'Transformation and what lies beneath',
      '9': 'Beliefs and expanding your horizons',
      '10': 'Direction and your place in the world',
      '11': 'Community and hopes for the future',
      '12': 'Inner life and letting go',
      'other': 'A closer look at your birth chart',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'The first house explores identity, presence and the way you begin. It invites you to notice how you express yourself and approach new experiences.',
      '2':
          'The second house concerns personal resources, values and a sense of security. It offers a way to reflect on what you build, keep and consider worthwhile.',
      '3':
          'The third house relates to learning, communication and nearby connections. It draws attention to how you exchange ideas and find your voice in daily life.',
      '4':
          'The fourth house concerns home, roots and emotional foundations. It invites reflection on belonging and the private space in which you feel supported.',
      '5':
          'The fifth house explores creativity, affection and enjoyment. It offers a lens on how you express yourself, play and connect with what feels meaningful.',
      '6':
          'The sixth house concerns daily routines, work and care. It invites you to notice how small habits support your wellbeing and responsibilities.',
      '7':
          'The seventh house explores close partnerships and cooperation. It draws attention to how you meet others, make agreements and balance different needs.',
      '8':
          'The eighth house concerns deep change, shared resources and what is hidden. It offers a space to reflect on trust, intimacy and the ways you grow through transition.',
      '9':
          'The ninth house explores beliefs, higher learning and broader horizons. It invites you to consider how experience shapes your outlook and sense of meaning.',
      '10':
          'The tenth house concerns direction, responsibility and public life. It offers a lens on what you contribute and the path you choose to develop over time.',
      '11':
          'The eleventh house explores friendships, community and shared aspirations. It invites reflection on the people and hopes that connect you to a wider world.',
      '12':
          'The twelfth house concerns solitude, inner life and letting go. It offers a quiet space to reflect on rest, unfinished feelings and patterns beneath awareness.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'This sign brings themes of initiative, courage and direct expression. In this house, it invites reflection on how you begin and act on what matters.',
      'taurus':
          'This sign brings themes of steadiness, patience and tangible values. In this house, it invites reflection on what helps you feel grounded.',
      'gemini':
          'This sign brings themes of curiosity, exchange and adaptability. In this house, it invites reflection on the ideas and conversations you explore.',
      'cancer':
          'This sign brings themes of care, belonging and emotional memory. In this house, it invites reflection on how you create safety and connection.',
      'leo':
          'This sign brings themes of creativity, warmth and self-expression. In this house, it invites reflection on what you share with confidence and heart.',
      'virgo':
          'This sign brings themes of discernment, practical care and improvement. In this house, it invites reflection on the details and habits that support you.',
      'libra':
          'This sign brings themes of balance, cooperation and fairness. In this house, it invites reflection on how you make room for different perspectives.',
      'scorpio':
          'This sign brings themes of depth, trust and transformation. In this house, it invites reflection on what you are ready to understand more honestly.',
      'sagittarius':
          'This sign brings themes of exploration, belief and a wider perspective. In this house, it invites reflection on what helps you grow beyond familiar limits.',
      'capricorn':
          'This sign brings themes of responsibility, structure and patient growth. In this house, it invites reflection on how you build lasting foundations without losing touch with your needs.',
      'aquarius':
          'This sign brings themes of independence, community and fresh perspectives. In this house, it invites reflection on how your individuality connects with a larger whole.',
      'pisces':
          'This sign brings themes of imagination, sensitivity and compassion. In this house, it invites reflection on how you listen to subtle feelings while keeping healthy boundaries.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitality • Identity • Purpose',
      'moon': 'Emotions • Instinct • Nurture',
      'mercury': 'Mind • Communication • Learning',
      'venus': 'Harmony • Love • Values',
      'mars': 'Drive • Courage • Action',
      'jupiter': 'Growth • Wisdom • Abundance',
      'saturn': 'Discipline • Structure • Responsibility',
      'rahu': 'Desire • Ambition • New paths',
      'ketu': 'Release • Insight • Past lessons',
      'uranus': 'Change • Originality • Awakening',
      'neptune': 'Imagination • Intuition • Dreams',
      'pluto': 'Transformation • Power • Rebirth',
      'other': 'Your personal birth chart',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'About $planet';
  }

  @override
  String get planetDetailPlacements => 'Your placement';

  @override
  String get planetDetailSign => 'Zodiac sign';

  @override
  String get planetDetailDegree => 'Degree';

  @override
  String get planetDetailHouse => 'House';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Lunar mansion';

  @override
  String get planetDetailQuarter => 'Quarter';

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
    return 'How is $planet in $sign in $house, at $mansion, $quarter, influencing my birth chart?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Explore how $planet’s placement influences your chart and receive guidance from The Priest';
  }

  @override
  String get overview => 'Overview';

  @override
  String get bottomNavHome => 'Home';

  @override
  String get bottomNavAsk => 'Ask';

  @override
  String get bottomNavCalendar => 'Calendar';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarSubtitle => 'Vedic counsel inbox';

  @override
  String get calendarTabPersonalized => 'Personalized Calendar';

  @override
  String get calendarTabJournal => 'Journal';

  @override
  String get calendarWindowVeryLucky => 'Very lucky hour';

  @override
  String get calendarWindowLucky => 'Lucky hour';

  @override
  String get calendarWindowNeutral => 'Neutral hour';

  @override
  String get calendarWindowCaution => 'Caution hour';

  @override
  String get calendarWindowBadLuck => 'Less suitable hour';

  @override
  String get calendarAskPriest => 'Ask The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Ask about your Personalized Calendar and receive guidance from The Priest';

  @override
  String get calendarStatusSupportive => 'Supportive';

  @override
  String get calendarStatusNeutral => 'Neutral';

  @override
  String get calendarStatusCaution => 'Caution';

  @override
  String get calendarMonthLoadFailed =>
      'We couldn\'t load this month\'s daily guidance. Please try again.';

  @override
  String get calendarPurposeContract => 'Contract';

  @override
  String get calendarPurposeConstruction => 'Construction';

  @override
  String get calendarPurposeBusiness => 'Business';

  @override
  String get calendarPurposeProperty => 'Property';

  @override
  String get calendarPurposeWeddings => 'Weddings';

  @override
  String get calendarPurposeGrandOpening => 'Grand opening';

  @override
  String get calendarPurposeLongTravel => 'Long travel';

  @override
  String get calendarPurposeLitigation => 'Litigation';

  @override
  String get calendarPurposeMedicalTreatment => 'Medical treatment';

  @override
  String get calendarPurposeStudy => 'Study';

  @override
  String get calendarPurposeFinance => 'Finance';

  @override
  String get calendarPurposeOther => 'Other';

  @override
  String get calendarMuhurtaLoadFailed =>
      'We couldn\'t load your hours for this day. Please try again.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Turn on location so we can work out your hours where you are.';

  @override
  String get calendarMuhurtaEmpty => 'No hours to show for this day.';

  @override
  String get journalWriteCta => 'Write your journal';

  @override
  String get bottomNavChart => 'Cycles';

  @override
  String get chartTitle => 'Life Cycles';

  @override
  String get chartSubtitle => 'Explore Your Life Chart';

  @override
  String get chartRectificationHint =>
      'For more accurate insights, update your birth time!';

  @override
  String get chartRectificationRequiredHint =>
      'Update your birth time to see Life Map and Life Aspects';

  @override
  String get chartSynastryTitle => 'Synastry';

  @override
  String get chartSynastrySubtitle => 'Couple chart';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Exploring themes of energy and well-being in your chart',
      'career': 'Exploring your strengths and career direction',
      'finance': 'Exploring how you relate to money and resources',
      'love': 'Exploring emotional themes and relationships in your chart',
      'spiritual': 'Exploring themes of meaning and inner growth',
      'other': 'Exploring the overall picture in your birth chart',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Connecting chart patterns with your everyday balance',
      'career': 'Connecting chart patterns with opportunities to grow at work',
      'finance': 'Connecting chart patterns with your financial priorities',
      'love': 'Connecting chart patterns with how you build relationships',
      'spiritual': 'Connecting chart patterns with your path of self-discovery',
      'other': 'Bringing together the main themes in your chart',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Gathering perspectives on caring for your well-being',
      'career': 'Gathering perspectives for your career journey',
      'finance': 'Gathering perspectives on managing your resources',
      'love': 'Gathering perspectives on connection and understanding',
      'spiritual': 'Gathering perspectives for your inner journey',
      'other': 'Gathering perspectives for your personal reading',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Life Aspects';

  @override
  String get bottomNavProfile => 'Profile';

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
      'We couldn\'t load your chart film. Please try again.';

  @override
  String get filmChartUnavailable =>
      'Your chart isn\'t available for Film yet.';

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
  String get askPriestTitle => 'Ask The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return '$remaining of $limit remaining today';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max characters';
  }

  @override
  String get loadingHide => 'Hide loading';

  @override
  String get paywallStartWithPro => 'Start with Pro';

  @override
  String get paywallPlanWeekly => 'Weekly';

  @override
  String get paywallPlanMonthly => 'Monthly';

  @override
  String get paywallPlanAnnual => 'Annual';

  @override
  String get paywallAnnualTrial => '3-day free trial';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeSubtitle => 'Everything you need, in one simple app.';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get welcomeAlreadyHaveAccount => 'Already have an account?';

  @override
  String get welcomeLogIn => 'Log in';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSlide1Title => 'Meet The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest delivers ancient insights in an approachable voice. You don\'t need to know about astrology or Vedic to fully understand the messages.';

  @override
  String get onboardingSlide2Title => 'Discover Your Destiny';

  @override
  String get onboardingSlide2Description =>
      'Be aware of cosmic movement and strategize your life, career and love life';

  @override
  String get onboardingSlide3Title => 'Sacred Letters';

  @override
  String get onboardingSlide3Description =>
      'Answers tailored to your questions and your favorite tone.';

  @override
  String get onboardingSlide4Title => 'Find Your True Birth Time';

  @override
  String get onboardingSlide4Description =>
      '\"Why doesn\'t astrology seem accurate to me?\"\nYour birth time could be one factor—explore how.';

  @override
  String get onboardingSlide5Title => 'See How Your Fate Aligns';

  @override
  String get onboardingSlide5Description =>
      'Explore your cosmic chemistry, emotional patterns, and long-term potential with someone special.';

  @override
  String get onboardingSlide6Title => 'Time It With the Stars';

  @override
  String get onboardingSlide6Description =>
      'Always be confident enough to act at the right moment and seize the best opportunity with Vedic guidance.';

  @override
  String get onboardingAstrologyAlignment => 'Astrology Alignment';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingProfileTitle => 'Tell us about yourself';

  @override
  String get onboardingYourName => 'Your Name *';

  @override
  String get onboardingNamePlaceholder => 'Enter your name';

  @override
  String get onboardingGender => 'Gender *';

  @override
  String get onboardingGenderFemale => 'Female';

  @override
  String get onboardingGenderMale => 'Male';

  @override
  String get onboardingGenderOther => 'Other';

  @override
  String get onboardingGenderPreferNotToSay => 'Prefer not to say';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingCreateBirthChart => 'Create your birth chart';

  @override
  String get onboardingCompleteFailed =>
      'We couldn\'t complete your profile. Please check your connection and try again.';

  @override
  String get onboardingConsentTitle => 'Before we begin';

  @override
  String get onboardingConsentCardTitle => 'Vedic Wisdom & Guidance';

  @override
  String get onboardingConsentDescription =>
      'Astara provides astrological calculations and interpretations based on the Sidereal Astrology system.\n\nThis content is intended for self-reflection and personal exploration only. Astrology is not a substitute for medical, legal, or financial advice.';

  @override
  String get onboardingConsentAcknowledgement =>
      'I understand how these calculations are used and agree to the terms for personalized spiritual guidance.';

  @override
  String get onboardingConsentReadOur => 'Read our ';

  @override
  String get onboardingTermsOfService => 'Terms of Service';

  @override
  String get onboardingConsentAnd => ' and ';

  @override
  String get onboardingPrivacyPolicy => 'Privacy Policy';

  @override
  String get ahaMomentEyebrow => 'Your Free Celestial Reading';

  @override
  String get ahaMomentTitle => 'Your First Glimpse';

  @override
  String get ahaMomentQuestionPrefix => 'Q:';

  @override
  String get ahaMomentEmpty =>
      'Your first insights aren’t available yet. You can continue and explore Astara.';

  @override
  String get ahaMomentCardTitle => 'Astrology Interpretation';

  @override
  String get ahaMomentContent =>
      'At the exact moment of your birth, the cosmic alignment initiated a powerful spiritual path in the house of relationships and devotion.\n\nThe Priest shares this wisdom: \"That which you seek is also seeking you with the speed of light.\"';

  @override
  String get onboardingBirthDateTitle => 'When were you born?';

  @override
  String get onboardingBirthDateCardTitle => 'The Book of Birth Days';

  @override
  String get onboardingAddressTitle => 'Where were you born?';

  @override
  String get onboardingAddressCityLabel => 'City of Birth';

  @override
  String get onboardingAddressSearchHint => 'Search city';

  @override
  String get onboardingAddressSelect => 'Select';

  @override
  String get onboardingAddressSearchLoading => 'Searching...';

  @override
  String get onboardingAddressSearchEmpty => 'No cities found';

  @override
  String get onboardingAddressSearchError => 'Unable to load cities';

  @override
  String get onboardingBirthTimeTitle => 'Do you know your exact birth time?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Yes, I know my birth time';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'A precise birth time helps calculate your ascendant, Nakshatras, and unlock the full interactive Life Map.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'No, I don\'t know my time';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'You can continue now. Find and apply your birth time in Cycles later to unlock your Life Map.';

  @override
  String get onboardingBirthTimePickerTitle => 'What time were you born?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'STEP 1/2: SCREENING';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Your birth time affects your ascendant (Lagna) and other chart calculations. More accurate data leads to more precise readings.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'I don\'t know my birth time';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'You can continue now and refine your birth time later through rectification.';

  @override
  String get onboardingInterestsTitle => 'What draws you most?';

  @override
  String get onboardingInterestsDescription =>
      'Choose the areas of life you want to focus on. These choices will shape your first free reading.';

  @override
  String get onboardingInterestsPrompt =>
      'This will be your main focus on Home.';

  @override
  String get onboardingInterestHealth => 'Health';

  @override
  String get onboardingInterestCareer => 'Career';

  @override
  String get onboardingInterestFinance => 'Finance';

  @override
  String get onboardingInterestSpirituality => 'Spirituality';

  @override
  String get onboardingInterestLovePartnership => 'Love/Partnership';

  @override
  String get onboardingInterestFamily => 'Family';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Lifestyle';

  @override
  String get onboardingReadingVoiceTitle => 'Choose your reading voice';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'Digital Soulmate';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitive, warm & empathetic';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Warm Friend';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Conversational & supportive';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Practical Coach';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Action-oriented & direct';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Classic Jyotishi';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Grounded in traditional Vedic interpretation';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Poetic Storyteller';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narrative, rich & symbolic';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Beginner Friendly';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Clear, simple explanation';

  @override
  String get onboardingReadingLengthTitle => 'How detailed should readings be?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Brief';

  @override
  String get onboardingReadingLengthBriefDescription => 'Quick overview';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Balanced';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Deeper context';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'In-Depth Reading';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'More detail and nuance';

  @override
  String get onboardingTimePickerHour => 'Hour';

  @override
  String get onboardingTimePickerMinute => 'Minute';

  @override
  String get onboardingTimePickerPeriod => 'Period';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'January';

  @override
  String get onboardingMonthFebruary => 'February';

  @override
  String get onboardingMonthMarch => 'March';

  @override
  String get onboardingMonthApril => 'April';

  @override
  String get onboardingMonthMay => 'May';

  @override
  String get onboardingMonthJune => 'June';

  @override
  String get onboardingMonthJuly => 'July';

  @override
  String get onboardingMonthAugust => 'August';

  @override
  String get onboardingMonthSeptember => 'September';

  @override
  String get onboardingMonthOctober => 'October';

  @override
  String get onboardingMonthNovember => 'November';

  @override
  String get onboardingMonthDecember => 'December';

  @override
  String get onboardingDatePickerDay => 'Day';

  @override
  String get onboardingDatePickerMonth => 'Month';

  @override
  String get onboardingDatePickerYear => 'Year';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Choose a way to continue.';

  @override
  String get loginWelcomeSubtitle => 'Understand yourself at such level  that';

  @override
  String get loginWelcomeSubtitleEmphasis => 'you have never been experienced';

  @override
  String get loginSignUpWithApple => 'Sign up with Apple';

  @override
  String get loginSignUpWithGoogle => 'Sign up with Google';

  @override
  String get loginSignUpWithFacebook => 'Sign up with Facebook';

  @override
  String get loginContinueWithGoogle => 'Continue with Google';

  @override
  String get loginContinueWithFacebook => 'Continue with Facebook';

  @override
  String get loginContinueWithApple => 'Continue with Apple';

  @override
  String get loginTermsAgreement =>
      'I agree to the Terms of Service and Privacy Policy';

  @override
  String get loginTermsRequired => 'Please accept the Terms to continue';

  @override
  String get loginFailedGeneric => 'Sign-in failed. Please try again.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Deepen Your Cosmic Journey';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Unlock deep metaphysical calculations and daily horoscopes.';

  @override
  String get proAskPriestDaily => 'Ask The Priest 8× every day';

  @override
  String get proExplorePersonalProfiles =>
      'Save 4 Synastry profiles total (1 free + 3 with Pro)';

  @override
  String get proDiscoverSynastry =>
      'Discover relationship dynamics with Synastry';

  @override
  String get proFreeBirthChartRectification =>
      'Refine your birth chart with free rectification';

  @override
  String get lifetimeAskPriestDaily => 'Ask The Priest 10× every day';

  @override
  String get lifetimeExploreProfiles => 'Explore up to 8 profiles';

  @override
  String get lifetimePayOnceForever => 'Pay once. Keep exploring forever.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Discover deeper connections with Synastry';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Refine your birth chart with free rectification';

  @override
  String get planTypeMonthly => 'Monthly';

  @override
  String get planTypeAnnual => 'Yearly';

  @override
  String get billedMonthly => 'Billed monthly';

  @override
  String get billedAnnual => 'Billed annually';

  @override
  String get proAstrologer => 'Pro Astrologer';

  @override
  String startWithProTrial(int days) {
    return 'Start with Pro ($days-Day Trial)';
  }

  @override
  String get trialCancelAnytime =>
      'No commitment. Cancel trial anytime in settings.';

  @override
  String get continueWithFree => 'Continue with Free';

  @override
  String get paywallTitle => 'Deepen Your Cosmic Journey';

  @override
  String get paywallBenefit1Title => 'Unlimited access';

  @override
  String get paywallBenefit1Description => 'Use every feature without limits.';

  @override
  String get paywallBenefit2Title => 'No ads';

  @override
  String get paywallBenefit2Description =>
      'Enjoy a distraction-free experience.';

  @override
  String get paywallBenefit3Title => 'Priority support';

  @override
  String get paywallBenefit3Description => 'Get help faster when you need it.';

  @override
  String get paywallBenefit4Title => 'Early access';

  @override
  String get paywallBenefit4Description =>
      'Try new features before anyone else.';

  @override
  String get paywallCta => 'Subscribe';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Save $amount';
  }

  @override
  String get paywallRestore => 'Restore';

  @override
  String get paywallPurchaseSuccess => 'You\'re all set!';

  @override
  String get paywallPurchaseFailed => 'Purchase failed. Please try again.';

  @override
  String get paywallNoPurchases => 'No purchases to restore.';

  @override
  String get apiErrorNetwork => 'No internet connection.';

  @override
  String get apiErrorTimeout => 'The request timed out. Please try again.';

  @override
  String get apiErrorServer => 'Something went wrong on our end.';

  @override
  String get apiErrorUnauthorized => 'Please sign in again.';

  @override
  String get apiErrorForbidden => 'You do not have access to do that.';

  @override
  String get apiErrorNotFound => 'We could not find what you were looking for.';

  @override
  String get apiErrorValidation => 'Please check the highlighted fields.';

  @override
  String get apiErrorRateLimited =>
      'Too many requests. Please try again shortly.';

  @override
  String get apiErrorGeneric => 'Something went wrong.';

  @override
  String get welcomeGivingJourneyTitle => 'Start Your Giving Journey';

  @override
  String get apiErrorConflict =>
      'This action conflicts with the current state. Please refresh and try again.';

  @override
  String get apiErrorLocked =>
      'This action is temporarily locked. Please try again later.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Your session has ended. Please sign in again.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'This account is being deleted. Please try again later.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'This sign-in method is already linked to another account.';

  @override
  String get apiErrorAuthInvalidSession =>
      'This session is no longer valid. Please try again.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'This sign-in method is already associated with another account.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Your account currently cannot access this feature.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Your journal is temporarily locked after too many incorrect attempts. Please try again later.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'We couldn\'t verify your social sign-in. Please sign in again.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Your session is no longer available. Please sign in again.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'This social account is already linked to another account.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'You can\'t remove your only sign-in method. Add another sign-in method first.';

  @override
  String get apiErrorNoPurchases => 'You have no purchases to restore.';

  @override
  String get apiErrorPaymentUnsupported =>
      'This payment method is not supported.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'We couldn\'t verify this purchase. Please try again.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'This purchase is no longer active.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'The purchased product does not match the selected plan.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'We couldn\'t find the subscription plan for this purchase.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Too many purchase verification attempts. Please try again later.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'The payment service is temporarily unavailable. Please try again later.';

  @override
  String get apiErrorPaymentInvalid =>
      'We couldn\'t validate the payment information.';

  @override
  String get apiErrorPaymentPending =>
      'Your purchase is still being processed. Please try again shortly.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'We couldn\'t activate your purchase. Please try again.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'This subscription is already linked to another account.';

  @override
  String get apiErrorAffirmationLimit =>
      'You\'ve reached today\'s affirmation regeneration limit.';

  @override
  String get apiErrorPremiumRequired =>
      'This feature requires a Premium subscription.';

  @override
  String get apiErrorQuotaExceeded =>
      'You\'ve reached the current usage limit. Please try again later.';

  @override
  String get apiErrorStoryQuotaExceeded => 'You\'ve reached your story limit.';

  @override
  String get apiErrorResourceNotFound =>
      'This item could not be found or is no longer available.';

  @override
  String get apiErrorInvalidResourceState =>
      'This action isn\'t available in the item\'s current state.';

  @override
  String get apiErrorTooManyGoals => 'You can select up to 3 goals.';

  @override
  String get apiErrorGoalTooLong => 'This goal is too long. Please shorten it.';

  @override
  String get apiErrorContentTooShort => 'Please enter at least 50 characters.';

  @override
  String get apiErrorStorage =>
      'We couldn\'t upload or access this file. Please try again.';

  @override
  String get apiErrorAiUnavailable =>
      'The reading service is temporarily unavailable. Please try again later.';

  @override
  String get apiErrorJobDispatch =>
      'We couldn\'t start this request. Please try again.';

  @override
  String get journalPinSetupTitle => 'Create a new PIN';

  @override
  String get journalPinSetupDescription =>
      'Choose a 6-digit PIN to keep your journal private.';

  @override
  String get journalPinConfirmTitle => 'Confirm your PIN';

  @override
  String get journalPinConfirmDescription =>
      'Enter your PIN again to make sure it\'s correct.';

  @override
  String get journalPinRequiredHint =>
      'Your PIN is required each time you open Journal.';

  @override
  String get journalPinMismatchError => 'PINs don’t match. Please try again.';

  @override
  String get journalPinSetupFailedError =>
      'Unable to set your PIN. Please try again.';

  @override
  String get journalPinDeleteSemantics => 'Delete digit';

  @override
  String get journalEnterPinTitle => 'Enter Your PIN';

  @override
  String get journalEnterPinDescription =>
      'Enter your PIN to unlock your journal';

  @override
  String get journalSecureLedgerTitle => 'Journal Security';

  @override
  String get journalProtectedTitle => 'Your Journal Is Protected';

  @override
  String get journalProtectedDescription =>
      'Your PIN has been created. Your private reflections are now protected.';

  @override
  String get journalProtectedCta => 'View Journal';

  @override
  String get journalLockedAppBarTitle => 'Access Suspended';

  @override
  String get journalLockedTitle => 'Journal Locked';

  @override
  String get journalLockedCountdownLabel =>
      'Too many incorrect attempts. Please wait:';

  @override
  String get journalLockedDescription =>
      'For security, journal access is temporarily locked.';

  @override
  String get journalLockedBackHome => 'Back to home';

  @override
  String get journalForgotPin => 'Forgot PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Reset Journal PIN';

  @override
  String get journalResetPinTitle => 'Reset Your PIN';

  @override
  String get journalResetPinDescription =>
      'Sign in again to create a new PIN. Your current PIN will be replaced.';

  @override
  String get journalResetPinWarning =>
      'For your privacy, your old PIN cannot be recovered once it has been replaced.';

  @override
  String get journalPinWrongError => 'Incorrect PIN. Please try again.';

  @override
  String get journalReauthAccountMismatchError =>
      'That sign-in belongs to a different account. Sign in with the account whose journal you want to unlock.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString attempts left',
      one: '1 attempt left',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Let The Priest read your journal';

  @override
  String get journalAiOptinSubtitle =>
      'Personalizes readings with what you write.';

  @override
  String get journalAiOptinConsentTitle => 'Let The Priest read your journal?';

  @override
  String get journalAiOptinConsentDescription =>
      'Allow The Priest to read your journal to personalize your readings? You can turn this off at any time.';

  @override
  String get journalAiOptinConsentAccept => 'Allow';

  @override
  String get journalAiOptinConsentDecline => 'Not now';

  @override
  String get journalChangePinTitle => 'Change journal PIN';

  @override
  String get journalChangePinCurrentStep => 'Enter your current PIN';

  @override
  String get journalChangePinCurrentDescription =>
      'Confirm it\'s you before choosing a new PIN.';

  @override
  String get journalChangePinUpdatedTitle => 'Journal PIN Updated';

  @override
  String get journalChangePinUpdatedDescription =>
      'Your journal is now protected with your new PIN.';

  @override
  String get journalChangePinUpdatedCta => 'Done';

  @override
  String get journalChangePinMismatchError =>
      'Those PINs do not match. Enter the new PIN again.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Your current PIN is incorrect.';

  @override
  String get journalChangePinSuccess => 'Your journal PIN has been changed.';

  @override
  String get journalChangePinForgotCta => 'Forgot your PIN?';

  @override
  String get journalReauthExpiredError =>
      'That sign-in took too long to confirm. Sign in again to reset your PIN.';

  @override
  String get journalEmptyTitle => 'Your journal is waiting.';

  @override
  String get journalEmptyDescription =>
      'Capture your thoughts, emotions, dreams, or reflections. Every entry becomes part of your personal journey.';

  @override
  String get journalEmptyCta => 'Write your first journal';

  @override
  String get journalCalendarDayEmpty => 'No entries on this day.';

  @override
  String get journalLockedPromptMessage =>
      'Please enter your PIN to access this feature.';

  @override
  String get journalLockedPromptCta => 'Enter PIN';

  @override
  String get journalLoadFailedMessage => 'We couldn\'t load your journal.';

  @override
  String get journalRetryCta => 'Try again';

  @override
  String get journalCalendarWeekdaySu => 'Su';

  @override
  String get journalCalendarWeekdayMo => 'Mo';

  @override
  String get journalCalendarWeekdayTu => 'Tu';

  @override
  String get journalCalendarWeekdayWe => 'We';

  @override
  String get journalCalendarWeekdayTh => 'Th';

  @override
  String get journalCalendarWeekdayFr => 'Fr';

  @override
  String get journalCalendarWeekdaySa => 'Sa';

  @override
  String get journalCalendarDayEntriesEmpty => 'No entries for this day.';

  @override
  String get journalComposeWriteTitle => 'Write Journal';

  @override
  String get journalComposeEditTitle => 'Edit Journal';

  @override
  String get journalComposeSave => 'Save';

  @override
  String get journalComposeTitlePlaceholder => 'Title';

  @override
  String get journalComposeBodyPlaceholder => 'Write what\'s on your mind...';

  @override
  String get journalDetailTitle => 'View Journal';

  @override
  String get journalDetailEditCta => 'Edit journal';

  @override
  String get journalDeleteConfirmTitle => 'Delete Entry?';

  @override
  String get journalDeleteConfirmDescription =>
      'This entry will be permanently deleted from your journal. This can\'t be undone.';

  @override
  String get journalDeleteConfirmCancelCta => 'Cancel';

  @override
  String get journalDeleteConfirmCta => 'Delete';

  @override
  String get journalSaveConfirmTitle => 'Journal saved';

  @override
  String get journalSaveConfirmDescription =>
      'Your reflection is ready whenever you\'d like to revisit it.';

  @override
  String get journalSaveConfirmSaveCta => 'View Journal';

  @override
  String get journalSaveConfirmDiscardCta => 'Back to list';

  @override
  String get journalCancelTitle => 'Discard this journal entry?';

  @override
  String get journalCancelDescription =>
      'If you discard this entry, your unsaved changes will be lost.';

  @override
  String get journalCancelKeepWritingCta => 'Keep Writing';

  @override
  String get journalCancelDiscardCta => 'Discard entry';

  @override
  String get journalSaveSuccessMessage =>
      'Your journal has been saved successfully.';

  @override
  String get journalBodyCannotBeEmpty => 'Journal body cannot be empty.';

  @override
  String get journalTitleCannotBeEmpty => 'Journal title cannot be empty.';

  @override
  String get deleteJournalLabel => 'Delete Journal';

  @override
  String get conversationAskTitle => 'Ask The Priest';

  @override
  String get conversationAskDescription =>
      'Share what you’re wondering about. The Priest will look to your chart for insight and guidance.';

  @override
  String get conversationAskPlaceholder => 'Ask your question...';

  @override
  String get conversationAskQuotaExhausted =>
      'You\'ve used all your questions for today. Please come back tomorrow.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'You’ve used all your questions for The Priest today';

  @override
  String get conversationAskQuotaUpgrade =>
      'Upgrade to Astara Pro to talk with The Priest and receive guidance just for you.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return '$remaining/$total questions remaining today';
  }

  @override
  String get conversationAskSuggestions => 'Don’t know what to ask?';

  @override
  String get conversationAskSendSemantics => 'Send question';

  @override
  String get conversationAskHistoryUnreadSemantics => 'History, unread reply';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Should I text or meet in person today to achieve my goal?';

  @override
  String get conversationGuideTravelOrSave =>
      'Should I travel/save money in the near future?';

  @override
  String get conversationGuideExReturn => 'Could my ex come back?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'History';

  @override
  String get conversationQuestionsTitle => 'Question';

  @override
  String get askLetterListTitle => 'Your Letters';

  @override
  String get askLetterListSubtitle => 'Vedic counsel inbox';

  @override
  String get askLetterListToday => 'Today';

  @override
  String get askLetterListYesterday => 'Yesterday';

  @override
  String get askLetterListEmpty => 'Your letters will appear here.';

  @override
  String get askLetterListComposeSemantics => 'Ask The Priest';

  @override
  String get conversationListEmptyTitle => 'Your mailbox is quiet.';

  @override
  String get conversationListEmptyDescription =>
      'Send your first question to receive a response from The Priest.';

  @override
  String get conversationListStartAsking => 'Start Asking';

  @override
  String get conversationSuggestionTopicGeneral => 'General';

  @override
  String get conversationSuggestionTopicSelf => 'Self';

  @override
  String get conversationSuggestionTopicLove => 'Love';

  @override
  String get conversationSuggestionTopicSocial => 'Social';

  @override
  String get conversationSuggestionTopicWork => 'Work';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'What unexpected turns might show up in my week, and how can I prepare for them?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'I have something important on my plate today. What energy is on my side?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'How should I plan my week to make the most of my best days?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'What one thing should I focus on to make tomorrow go well?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'What theme is running through my week, and where should my attention go?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Looking at the rest of this year, where are my turning points?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'I\'m weighing a major life choice. When will I have the clearest head for it?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'I\'m craving a getaway. Which part of the year is best for a trip?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'I\'m thinking about starting fresh in a new city. Is my timing right?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'What should I consider before putting down roots in a home of my own?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'I\'ve been eyeing a big purchase. Should I go ahead or hold off for now?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'I want to refresh my look. Is this a good moment for a change?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Which chapter of my life holds the most growth and reward?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'I keep running into the same situation. What pattern am I meant to break?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'I\'ve been in a rough patch. What will help me turn the corner?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'So much in my life is shifting right now. What can anchor me?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Things are going well for me. How do I protect this good season?';

  @override
  String get conversationSuggestionGeneralDream =>
      'A dream from last night is still on my mind. What message could it hold?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'What small rituals or lucky symbols could lift my energy this week?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'What is this year asking me to learn?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Who am I at my core, beneath the roles I play every day?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Which of my natural gifts am I underusing, and what habits hold me back?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'What would help me trust myself more and stand firm in who I am?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'There are parts of me I struggle to like. How can I make peace with them?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Which area of my life is ready for me to grow next?';

  @override
  String get conversationSuggestionSelfJoy =>
      'What truly brings me joy, and how can I make more room for it?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'I tend to overthink my choices. How can I decide with more ease?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'How can I tell the difference between my intuition and my fears?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'What kind of quiet practice would calm my mind the most?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'When during the day do I naturally feel most centered?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'My mood swings from high to low. What can keep me steady day to day?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'My energy for getting things done has dipped. What can reignite my drive?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'I feel weighed down by everything I have to handle. How can I lighten the load?';

  @override
  String get conversationSuggestionSelfDirection =>
      'I\'ve lost my sense of direction lately. What small step could help me find it again?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'What\'s the healthiest way for me to unwind after a tense day?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'What daily routine would help me feel my best?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'What is my relationship with money really about, deep down?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'What does my birth chart say about my emotional needs?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'How can I be kinder to myself when I make mistakes?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Which self-care habits match my chart best?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'What season of my life is most open to finding deep love?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Is love on its way to me in the coming months?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'What\'s in store for my heart over the next twelve months?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'What might be keeping me from finding the right person?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Could someone around me have feelings I haven\'t noticed?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'I just met someone who caught my attention. Is this worth exploring?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Could my future partner already be part of my circle?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'I\'ve been holding back my feelings for someone. How should I open up?';

  @override
  String get conversationSuggestionLoveDate =>
      'What kind of date would help me make a real connection?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'What qualities should I look for in a life partner?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Where do my partner and I naturally click, and where do we clash?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'How can we grow closer and build something deeper together?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'What habits could quietly hurt my relationship?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Do my partner and I share the kind of future we both want?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Things feel different between us lately. How can I reconnect with my partner?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Our closeness seems to come and go. What\'s behind this push and pull?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Are we ready to share a home together?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'When might marriage become part of my path?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'What can my last relationship teach me about what I need in love?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'My heart is still hurting from a breakup. What will help me heal?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Which relationships in my life lift me up, and which ones wear me down?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'I often feel let down by others. Are my expectations realistic?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'How do others see me when they first meet me?';

  @override
  String get conversationSuggestionSocialGathering =>
      'I\'ve been invited to a gathering. Will it be worth showing up?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'How can I handle money matters with friends without hurting the friendship?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'I need support but find it hard to ask. How should I reach out?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'My family has plans for me that don\'t fit who I am. How can I share my own path with them?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'How can I make new friends more easily?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'What kind of people am I most compatible with as friends?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'How can I be a better friend to the people I care about?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'A close friend and I had a falling out. How can we make things right?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'How can I improve my relationship with my family?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'How should I handle tension with relatives or in-laws?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'How can I set boundaries without hurting the people I love?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Why do I sometimes feel lonely even when I\'m surrounded by people?';

  @override
  String get conversationSuggestionSocialExpression =>
      'How can I express my thoughts and feelings more clearly to others?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Someone keeps showing interest in me, but I don\'t feel the same. How can I let them down gently?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Is now a good time to join a new community, club, or group?';

  @override
  String get conversationSuggestionSocialReunion =>
      'When is a good time to plan a family gathering or reunion with old friends?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'How can I give back to the people and community around me?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'What can I do this year to move up in my career?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Is this a good time to ask for a raise?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'My current role doesn\'t excite me anymore. What kind of work would feel meaningful?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'I\'m torn between staying and leaving my job. What should I weigh?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'How can I make my next job search go smoothly?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'How can I build a better working relationship with my boss?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'I\'ve been offered a bigger role but worry about how my team will react. How should I approach it?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'What kind of leader am I naturally, and how can I bring out the best in my team?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'How can I get my ideas heard at work?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'What\'s the overall direction of my career this year?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'What kind of work fits my natural talents?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Do I have what it takes to be my own boss?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'I have a business idea. Is the timing right to launch it?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'What should I think through before going into business with someone I know?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'My business is going through a slow period. What can help it bounce back?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Would going back to school give my career the boost I\'m looking for?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'How can I study in a way that suits how my mind works?';

  @override
  String get conversationSuggestionWorkExam =>
      'A big test is coming up. How can I stay calm and do my best?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'What steps would help me feel more secure with money?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'I\'ve put some money aside. How should I approach growing it?';

  @override
  String get conversationComposeDescription =>
      'Share what\'s on your mind. The Priest will use your chart to offer context and guidance.';

  @override
  String get conversationComposePlaceholder => 'Enter your question...';

  @override
  String get conversationComposeQuoteLabel => 'Asking The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Remove quote';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Quoted: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Unable to load conversations.';

  @override
  String get conversationListErrorDescription =>
      'Check your connection and try again.';

  @override
  String get conversationListRetry => 'Try again';

  @override
  String get conversationComposeLocationUnavailable =>
      'We couldn\'t determine your current location. Turn on location access and try again.';

  @override
  String get conversationDetailYourLabel => 'You';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest is reading';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Reviewing your chart for context and guidance';

  @override
  String get conversationWaitingReviewingShared =>
      'Taking a closer look at what you\'ve shared';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Exploring what matters to you';

  @override
  String get conversationWaitingConnectingInformation =>
      'Connecting the information you\'ve provided';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Considering different perspectives on your question';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Bringing together the key points';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Preparing a response for you';

  @override
  String get conversationWaitingReadingChart => 'Reading your birth chart';

  @override
  String get conversationWaitingQuestionInChart =>
      'Looking at your question in the context of your chart';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Connecting the elements in your birth chart';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Finding relevant connections in your chart';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Exploring the prominent themes in your birth chart';

  @override
  String get conversationWaitingChartAndInterest =>
      'Connecting your chart with what matters to you';

  @override
  String get conversationWaitingChartPerspectives =>
      'Finding more perspectives in your birth chart';

  @override
  String get conversationWaitingChartConsiderations =>
      'Exploring your chart for things you might consider';

  @override
  String get conversationWaitingDistillingUseful =>
      'Drawing out what may be useful to you';

  @override
  String get conversationWaitingConnectingContext =>
      'Connecting perspectives with your situation';

  @override
  String get conversationWaitingClearExplanation =>
      'Finding a clear and approachable way to explain';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Bringing together perspectives and suggestions for you';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Considering suggestions that fit what you\'ve shared';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Organizing the key points for your answer';

  @override
  String get conversationDetailIncomplete => 'Incomplete response';

  @override
  String get conversationDetailGenerationFailed =>
      'The answer couldn\'t be generated.';

  @override
  String get conversationDetailRetryGeneration => 'Ask again';

  @override
  String get conversationDetailReconnecting => 'Trying to reconnect...';

  @override
  String get conversationDetailOffline =>
      'You\'re viewing saved messages. Reconnect to load the latest response.';

  @override
  String get conversationDetailLoadingOlder => 'Loading older messages';

  @override
  String get conversationDetailRetryOlder => 'Try again';

  @override
  String get conversationDetailJumpToLatest => 'Jump to latest';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Unable to load this conversation.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Check your connection and try again.';

  @override
  String get conversationDetailRetry => 'Try again';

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
  String get settingsAstrologySystemTitle => 'Astrology System';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsStatusChecking => 'Checking…';

  @override
  String get settingsNotificationsStatusEnabled => 'Enabled';

  @override
  String get settingsNotificationsStatusProvisional => 'Provisional';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Not set';

  @override
  String get settingsNotificationsStatusDisabled => 'Disabled';

  @override
  String get settingsNotificationsStatusUnavailable => 'Unavailable';

  @override
  String get westernDescription =>
      'Sidereal Astrology modernized through a Western lens. Focusing on individual personality, emotional depth, relationships, and planetary interactions';

  @override
  String get westernSystemName => 'Sidereal Astrology';

  @override
  String get vedicDescription =>
      'Vedic astrology (Jyotish) focused on Nakshatras, Dashas, life cycles, and the timing of significant themes';

  @override
  String get settingsReadingVoiceTitle => 'Reading Voice';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Poetic Storyteller';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Select the archetype that guides your cosmic interpretation';

  @override
  String get settingsReadingDepthTitle => 'Reading Depth';

  @override
  String get settingsReadingDepthBalanced => 'Balanced';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Decide the spiritual detail level of your Life Map generation';

  @override
  String get settingsJournalSecurityPinTitle => 'Journal Security PIN';

  @override
  String get settingsJournalSecurityPinCreate => 'Create PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Change PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'SUBSCRIPTION & WALLET';

  @override
  String get settingsCurrentSubscriptionTitle => 'Current Subscription';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Free (Active)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (Active)';

  @override
  String get settingsRestorePurchasesTitle => 'Restore Purchases';

  @override
  String get settingsLegalsSectionTitle => 'LEGAL';

  @override
  String get settingsTermsAndConditionsTitle => 'Terms & Conditions';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsLogoutTitle => 'Log Out';

  @override
  String get settingsDeleteAccountTitle => 'Delete Account';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageOptionEnglish => 'English';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamese';

  @override
  String get somethingWentWrong => 'Something went wrong, please try again.';

  @override
  String get updateSuccess => 'Updated successfully.';

  @override
  String get logoutConfirmTitle => 'Leave for now?';

  @override
  String get logoutConfirmDescription =>
      'You can sign back in anytime. Your journal, readings, and journey will remain safe.';

  @override
  String get logoutConfirmStay => 'Stay';

  @override
  String get deleteAccountConfirmTitle => 'Delete Your Account?';

  @override
  String get deleteAccountConfirmDescription =>
      'Your account will be deactivated now and permanently deleted after 30 days. Sign in before then and confirm reactivation to cancel deletion. After 30 days, you will lose:';

  @override
  String get deleteAccountJournalData => 'All custom journal logs & notes';

  @override
  String get deleteAccountAskHistory => 'Complete Astrological Ask history';

  @override
  String get deleteAccountSubscriptionData => 'Subscription data';

  @override
  String get deleteAccountPermanently => 'Delete Account in 30 Days';

  @override
  String get reactivateAccountTitle => 'Reactivate your account?';

  @override
  String get reactivateAccountDescription =>
      'Your account is scheduled for deletion. Continuing will reactivate it, cancel the deletion request, and stop the 30-day countdown. Your journal and readings will remain available.';

  @override
  String get reactivateAccountConfirm => 'Reactivate and sign in';

  @override
  String get reactivateAccountCancel => 'Keep deletion scheduled';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get deleteAccountSuccess =>
      'Your account is deactivated and scheduled for deletion in 30 days.';

  @override
  String get logoutSuccess => 'You have been successfully logged out.';

  @override
  String get conversationLocationPermissionTitle =>
      'Allow location to ask The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Your location helps The Priest give guidance for where you are. Your question and its description are saved here and will not be sent until you allow location access.';

  @override
  String get conversationLocationPermissionAction => 'Allow location';

  @override
  String get conversationLocationSettingsDescription =>
      'Location access is turned off for Astara. Enable it in Settings, then return to continue. Your question and its description will stay here until access is granted.';

  @override
  String get onboardingLocationTitle => 'Before we begin';

  @override
  String get onboardingLocationDescription =>
      'We may occasionally ask for your location to make your readings more accurate. We will never share or sell your location to any third party.';

  @override
  String get onboardingLocationAllow => 'Allow';

  @override
  String get onboardingLocationSkip => 'Skip for now';

  @override
  String get locationPermissionSettingsTitle => 'Turn on location access';

  @override
  String get locationPermissionSettingsDescription =>
      'Location is off for Astara. Turn it on in Settings so your readings reflect where you are.';

  @override
  String get locationPermissionSettingsOpenAction => 'Open Settings';

  @override
  String get locationPermissionSettingsDismiss => 'Not now';

  @override
  String get notificationPermissionSettingsTitle => 'Turn on notifications';

  @override
  String get notificationPermissionSettingsDescription =>
      'Notifications are off for Astara. Turn them on in Settings to stay up to date.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Open Settings';

  @override
  String get rectificationScreenTitle => 'Birth Time Rectification';

  @override
  String get rectificationIntroParagraph1 =>
      'An accurate birth time helps improve the precision of your birth chart and Life Map.';

  @override
  String get rectificationIntroParagraph2 =>
      'Our AI compares important past life events to estimate the birth time that best fits the available information.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Your first rectification is completely free.';

  @override
  String get rectificationIntroStartButton => 'Start';

  @override
  String get rectificationScreeningStepLabel => 'STEP 1/2: SCREENING';

  @override
  String get rectificationScreeningTitle => 'Do you know your birth time?';

  @override
  String get rectificationScreeningSubtitle =>
      'This information helps AI determine the right analysis direction.';

  @override
  String get rectificationScreeningRangeTitle => 'Only know a time range';

  @override
  String get rectificationScreeningRangeFromLabel => 'From';

  @override
  String get rectificationScreeningRangeToLabel => 'To';

  @override
  String get rectificationScreeningRangeError =>
      'The range must be longer than 0 and at most 4 hours.';

  @override
  String get rectificationScreeningNoteAdd => 'Add note';

  @override
  String get rectificationScreeningNoteHide => 'Hide note';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'E.g., my mom said I was born around lunchtime, approximately 11 a.m. to 1 p.m.';

  @override
  String get rectificationScreeningContinueButton => 'Continue';

  @override
  String get rectificationQaStepLabel => 'STEP 2/2: INFORMATION';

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
  String get rectificationQaPriestSubtitle => 'Analyzing your birth chart';

  @override
  String get rectificationQaComposerPlaceholder => 'Enter your answer...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest is reading your chart';

  @override
  String get rectificationQaQuotaExhausted =>
      'You\'ve used your rectification for this month. Please come back next month to refine your birth time again.';

  @override
  String get rectificationQaUpgradeRequired =>
      'You\'ve already used the free rectification for this account. Upgrade to Pro to refine your birth time again.';

  @override
  String get rectificationQaResultLabel => 'Preliminary result';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendant / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Apply';

  @override
  String get rectificationQaResultSkipButton => 'Skip';

  @override
  String get rectificationApplySheetTimeLabel => 'Selected Birth Time';

  @override
  String get rectificationApplySheetWarning =>
      'You can change your selected time within 2 days. After that, your chart will be locked and you\'ll need to start a new rectification to refine it.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 days';

  @override
  String get rectificationApplySheetConfirmButton => 'Confirm & Apply';

  @override
  String get rectificationApplySheetBackButton => 'Go Back';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 Life Map unlocked! You have 2 days to switch to another option for free.';

  @override
  String get rectificationSwapCountdownLabel => 'Time remaining to edit';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '${days}d';
  }

  @override
  String get rectificationSwapExplanation =>
      'You\'re still within the 2-day free-swap window. Please pick another option below if you\'d like to adjust further:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% Confidence';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Apply new option';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'Or want to start over?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Rectify again';

  @override
  String get currentSubscriptionTitle => 'Your Subscription';

  @override
  String get currentSubscriptionSubtitle =>
      'Manage your plan and see what\'s included';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro Monthly';

  @override
  String get currentSubscriptionPlanYearly => 'Pro Yearly';

  @override
  String get currentSubscriptionStatusActive => 'ACTIVE';

  @override
  String get currentSubscriptionStatusGracePeriod => 'GRACE PERIOD';

  @override
  String get currentSubscriptionStatusBillingRetry => 'BILLING RETRY';

  @override
  String get currentSubscriptionStatusExpired => 'EXPIRED';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Next renewal: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Expires on: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ month';

  @override
  String get currentSubscriptionPerYear => '/ year';

  @override
  String get currentSubscriptionThanks =>
      'Your Pro access is fully active. Thanks for being part of Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'INCLUDED PRO FEATURES';

  @override
  String get currentSubscriptionPurchased =>
      'You\'re Pro. Every premium feature is unlocked.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Unlimited Jyotishi audio readings';

  @override
  String get vedicProDeepBirthChartInsights => 'In-depth birth chart readings';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Priority astrologer support and guidance';

  @override
  String get vedicProAdFreeEnvironment => 'Ad-free experience';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Encrypted offline journal backup & sync';

  @override
  String get journalSignInToReset => 'Sign In to Reset';

  @override
  String get journalResetSuccessTitle => 'Your PIN Has Been Reset';

  @override
  String get journalResetSuccessDescription =>
      'Your new PIN is ready. You can now open your journal with it.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Your journal PIN has been updated. Use your new PIN the next time you unlock your journal.';

  @override
  String get journalBackToSettings => 'Back to Settings';

  @override
  String get userNotAuthenticated => 'User not authenticated';

  @override
  String get commonSendFailedRetry => 'Send failed, retry';

  @override
  String get commonSending => 'Sending';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Recover Cosmic Access';

  @override
  String get recoverCosmicAccessDescription =>
      'Already purchased Pro on this App Store account or a previous device? Tap below to restore and verify your purchases.';

  @override
  String get synastryWindowOneYear => 'Next 1 year';

  @override
  String get synastryWindowThreeYears => '± 3 years';

  @override
  String get synastryWindowSevenYears => 'Next 7 years';

  @override
  String get synastryEmptyProfiles =>
      'Add a partner to discover your compatibility.';

  @override
  String get synastryAddProfile => 'Add partner';

  @override
  String get synastryIntentLabel => 'Relationship intention';

  @override
  String get synastryIntentLove => 'Love';

  @override
  String get synastryIntentFriendship => 'Friendship';

  @override
  String get synastryIntentPartnership => 'Partnership';

  @override
  String get synastrySubmit => 'Explore compatibility';

  @override
  String synastryRemaining(int count) {
    return 'Readings remaining: $count';
  }

  @override
  String get synastryScreenTitle => 'Chart Compatibility';

  @override
  String get synastryScreenSubtitle =>
      'Compare two birth charts using Kundli Milan principles to explore patterns of compatibility between you.';

  @override
  String get synastryOwnChartLabel => 'Your chart';

  @override
  String get synastryPartnerChartLabel => 'Their chart';

  @override
  String get synastryAddChartAction => 'Add';

  @override
  String get synastryFeatureCompatibilityPoints => 'Compatibility points';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Planetary conjunctions';

  @override
  String get synastryFeatureKarmicBonding =>
      'Spiritual and karmic bonding indicators';

  @override
  String get synastryFeatureSealedRemedies =>
      'Sealed astrological remedies from The Priest';

  @override
  String get synastryHistoryTitle => 'Partners you\'ve checked';

  @override
  String synastryProfileCapFree(int count) {
    return 'You\'ve reached the $count-profile limit (Free).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Upgrade to Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'You\'ve reached the $count-profile limit (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'Loading';

  @override
  String get synastryBirthDateHint => 'DD / MM / YYYY';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Reading window';

  @override
  String get synastrySheetTitle => 'Add a new person';

  @override
  String get synastrySheetSubtitle =>
      'Enter birth details accurately for precise Ashtakoota compatibility calculations.';

  @override
  String get synastryBirthDateLabel => 'Date of birth';

  @override
  String get synastryBirthTimeLabel => 'Time of birth';

  @override
  String get synastrySaveProfile => 'Save partner';

  @override
  String get synastryPendingTitle => 'Analyzing compatibility...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest is reading and connecting the details to prepare a personal reading for you. This may take a few minutes!';

  @override
  String get synastryPendingPreparationTitle => 'Gathering the details';

  @override
  String get synastryPendingPreparationDescription =>
      'Comparing your compatibility data';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Organizing both of your details';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Bringing both charts together';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Preparing the data for your reading';

  @override
  String get synastryPendingNarrativeTitle => 'Reading your compatibility';

  @override
  String get synastryPendingNarrativeDescription =>
      'Connecting the elements of your reading';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Exploring where you connect';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Looking at similarities and differences';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Considering how you relate';

  @override
  String get synastryPendingFinalizationTitle => 'Finishing up';

  @override
  String get synastryPendingFinalizationDescription =>
      'Your result will be saved in Notifications';

  @override
  String get synastryPendingLeaveHint =>
      'You can leave this page and come back later.';

  @override
  String get welcomeToPro => 'Welcome to Astara Pro';

  @override
  String get synastryViewLabel => 'View synastry';

  @override
  String get lifeAspectUnlockReadingButton => 'Unlock the full reading';

  @override
  String get synastryLockedUnlockButton => 'Unlock the full letter';

  @override
  String get synastryLettersScreenTitle => 'Letters';

  @override
  String get synastryLettersEmpty =>
      'No compatibility letters yet. Explore Synastry to start one.';

  @override
  String get synastryLettersErrorTitle => 'Unable to load your letters.';

  @override
  String get synastryLettersErrorDescription =>
      'Check your connection and try again.';

  @override
  String get synastryLettersRetry => 'Try again';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Compatibility letter — $intent with $name';
  }

  @override
  String get synastryLetterStateSealed => 'Sealed';

  @override
  String get synastryLetterStateOpened => 'Opened';

  @override
  String get synastryLetterStateLocked =>
      'Your access has expired. Renew or reactivate an eligible plan to unlock this letter.';

  @override
  String get synastryResultScreenTitle => 'Synastry Result';

  @override
  String get synastryResultSealedTitle => 'Tap to open your reading';

  @override
  String get synastryResultSealedSubtitle =>
      'Discover what the stars reveal about your connection.';

  @override
  String get synastryResultOpenErrorTitle => 'Unable to open this letter.';

  @override
  String get synastryReadingScreenTitle => 'Sealed Compatibility Letter';

  @override
  String get synastryReadingTabOverview => 'Overview';

  @override
  String get synastryReadingTabScore => 'Compatibility Score';

  @override
  String get synastryReadingHighlightsHeading => 'Reading Highlights';

  @override
  String get synastryReadingKootaHeading => 'Ashta Koota Details (8 Kootas)';

  @override
  String get synastryReadingLockedTitle => 'This letter is locked';

  @override
  String get synastryReadingLockedDescription =>
      'To read this compatibility letter again, renew or reactivate an eligible subscription.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Tight Conjunctions';

  @override
  String get synastryReadingOverviewLabel => 'Astrological Synastry Overview';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Your Ascendant is in $signA\n$partnerName\'s Ascendant is in $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Ascendant lord relationship with $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Same lord';

  @override
  String get synastryLordRelationshipFriend => 'Friendly lords';

  @override
  String get synastryLordRelationshipEnemy => 'Adversarial lords';

  @override
  String get synastryLordRelationshipNeutral => 'Neutral lords';

  @override
  String get synastryReadingLagnaSameSign => 'Same Ascendant sign';

  @override
  String get synastryReadingLunarMansionsHeading => 'Lunar Mansions Path';

  @override
  String get synastryDashaTagSupportive => 'Favorable';

  @override
  String get synastryDashaTagNeutral => 'Neutral';

  @override
  String get synastryDashaTagCaution => 'Caution';

  @override
  String get synastryDashaJourneyThisYear =>
      'Your relationship journey this year';

  @override
  String get synastryDashaLevelMajor => 'Major';

  @override
  String get synastryDashaLevelSub => 'Sub';

  @override
  String get synastryDashaLevelSubSub => 'Sub-sub';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Exceptionally strong';

  @override
  String get synastryConjunctionStrengthStrong => 'Strong pull';

  @override
  String get synastryConjunctionStrengthModerate => 'Steady influence';

  @override
  String get synastrySubmissionSuccess => 'Profile created successfully';

  @override
  String get synastryKootaSocialArchetype => 'Social Archetype';

  @override
  String get synastryKootaMutualAttractionType => 'Mutual Attraction Type';

  @override
  String get synastryKootaLunarFortuneCycle => 'Lunar Fortune Cycle';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Instinctive Compatibility Type';

  @override
  String get synastryKootaMentalRapport => 'Mental Rapport';

  @override
  String get synastryKootaTemperamentGroup => 'Temperament Group';

  @override
  String get synastryKootaMoonSignHarmony => 'Moon-Sign Harmony';

  @override
  String get synastryKootaElementalChannel => 'Elemental Channel';

  @override
  String get synastryKootaUnknown => 'Compatibility Factor';

  @override
  String get contentReadingLoadFailedTitle => 'Unable to load your reading';

  @override
  String get contentReadingLoadFailedDescription =>
      'Something went wrong. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get calendarPersonalPhases => 'Personal phases';

  @override
  String get calendarPersonalIntervals => 'Original personal intervals';

  @override
  String get calendarMuhurtaWindows => 'Purpose-specific hours';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count time windows omitted from quote.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count intervals omitted from quote.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Continue without your birth time?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'You can continue now. Find and apply your birth time in Cycles later to unlock your Life Map.';

  @override
  String get onboardingUnknownTimeAgree => 'Agree';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Find birth time';

  @override
  String get nakshatraAshwini => 'Ashwini (Healing & Renewal)';

  @override
  String get nakshatraBharani => 'Bharani (Bearing & Transformation)';

  @override
  String get nakshatraKrittika => 'Krittika (Cutting & Purification)';

  @override
  String get nakshatraRohini => 'Rohini (Growth & Fertility)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Seeking & Discovery)';

  @override
  String get nakshatraArdra => 'Ardra (Storm & Transformation)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Renewal & Return)';

  @override
  String get nakshatraPushya => 'Pushya (Nourishment & Growth)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Embrace & Binding)';

  @override
  String get nakshatraMagha => 'Magha (Royalty & Ancestry)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Pleasure & Creativity)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Partnership & Commitment)';

  @override
  String get nakshatraHasta => 'Hasta (Skill & Craftsmanship)';

  @override
  String get nakshatraChitra => 'Chitra (Beauty & Brilliance)';

  @override
  String get nakshatraSwati => 'Swati (Independence & Freedom)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambition & Achievement)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Friendship & Devotion)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Leadership & Authority)';

  @override
  String get nakshatraMula => 'Mula (Roots & Origins)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Determination & Victory)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Endurance & Triumph)';

  @override
  String get nakshatraShravana => 'Shravana (Listening & Learning)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Wealth & Rhythm)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Healing & Mystery)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (Depth & Wisdom)';

  @override
  String get nakshatraRevati => 'Revati (Prosperity & Protection)';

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
