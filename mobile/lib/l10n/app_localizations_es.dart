// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get homeViewPaywall => 'Ver suscripciones';

  @override
  String homeGreeting(String name) {
    return '¡Hola, $name!';
  }

  @override
  String get homeGreetingFallback => '¡Hola!';

  @override
  String get homeUpcomingPlay => 'Reproducir';

  @override
  String get homeUpcomingTitle => 'Próximo evento';

  @override
  String get homeChatWithPriest => 'Chatea con The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'No hay tránsitos importantes en los próximos 3 meses.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'No pudimos cargar tus próximos tránsitos. Inténtalo de nuevo.';

  @override
  String get homeTransitOrbitLabel => 'Cronología de tránsitos';

  @override
  String get homeTransitOrbitToday => 'Ahora';

  @override
  String get homeTransitOrbitTimingPast => 'Pasado';

  @override
  String get homeTransitOrbitTimingOngoing => 'En curso';

  @override
  String get homeTransitOrbitTimingFuture => 'Futuro';

  @override
  String get homeTransitOrbitViewDetail => 'Ver detalles';

  @override
  String get homeTransitOrbitAsk => 'Preguntar sobre este tránsito';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Casa $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'ENTRADA';

  @override
  String get homeTransitMilestoneExact => 'EXACTO';

  @override
  String get homeTransitMilestoneExit => 'SALIDA';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Carta védica',
      'other': 'Carta de astrología sideral',
    });
    return 'Conexión con tu carta · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'un aspecto',
      'ingress': 'un ingreso',
      'event': 'un evento',
      'other': '$source',
    });
    return '$planet en $sign, con conexión a la casa $house mediante $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Período',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Período',
      'antar': 'Subperíodo',
      'praty': 'Período menor',
      'other': 'Período',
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
      other: 'rige las casas $houses',
      one: 'rige la casa $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'posición natal: casa $house';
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
      'direct': 'directo',
      'indirect': 'indirecto',
      'other': 'con la carta',
    });
    return 'Vínculo $_temp0 a través de $lord ($tier) mientras $planet recorre $sign, casa $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Casa $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Período';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Por qué es importante para ti';

  @override
  String get copy => 'Copiar';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'En 1 día',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Activo: $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Preguntar a The Priest';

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
    return '$planet pasó de $fromSign a $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet entró en $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet comenzó a retrogradar en $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet retomó el movimiento directo en $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet está en $sign y atraviesa una nueva fase del tránsito.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet está en $sign, donde los temas de $focus se expresan en el contexto de este signo.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet pasó de $fromPosition a $toPosition, lo que marca un cambio de contexto en el tránsito.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet recorre ahora $nakshatra. Esta posición añade un matiz a la forma en que se expresan los temas de $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra está regido por $ruler, por lo que la influencia de $ruler añade un matiz al tránsito de $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet está en el pada $division de $nakshatra, lo que precisa cómo se expresa esta influencia dentro del nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet pasó del nakshatra $fromNakshatra a $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet entró en el nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet pasó de $fromNakshatra a $toNakshatra en $sign. El tránsito sigue en el mismo signo, pero los temas de $focus adquieren ahora el tono de $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet está ahora en $toNakshatra, dentro de $sign. Por eso, los temas de $focus se expresan con el tono de este nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra está regido por $ruler, por lo que la influencia de $ruler añade un matiz a la expresión de este tránsito.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet está ahora en el pada $pada de $toNakshatra, lo que precisa cómo se expresa la influencia de este nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet pasó del pada $fromPada al pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet entró en el pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet cambió de pada dentro de $nakshatra.';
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
    return '$planet pasó del pada $fromPada al pada $toPada de $nakshatra en $sign. Es un cambio más sutil dentro del mismo nakshatra, que modifica cómo se expresan los temas de $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet está ahora en un nuevo pada de $nakshatra en $sign. Esta posición precisa cómo se expresan los temas de $focus, sin cambiar de nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Aprovecha este cambio para reflexionar sobre los temas que este planeta pone de relieve.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign proyecta su drishti hacia $aspected en $aspectedSign, que ocupa la posición $house contando desde $aspecting. Así, los temas de $aspecting se relacionan directamente con los de $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Activo durante las próximas $count h';
  }

  @override
  String get transitDetailClose => 'Cerrar detalles del tránsito';

  @override
  String get transitDetailWesternNorthNode => 'Nodo norte';

  @override
  String get transitDetailWesternSouthNode => 'Nodo sur';

  @override
  String get transitDetailFocusSun =>
      'propósito, vitalidad y expresión personal';

  @override
  String get transitDetailFocusMoon =>
      'emociones, seguridad y tu forma de responder';

  @override
  String get transitDetailFocusMercury =>
      'pensamiento, comunicación y tu forma de procesar la información';

  @override
  String get transitDetailFocusVenus => 'relaciones, armonía y lo que valoras';

  @override
  String get transitDetailFocusMars =>
      'impulso, acción y tu forma de usar la energía';

  @override
  String get transitDetailFocusJupiter =>
      'crecimiento, creencias y tu búsqueda de sentido';

  @override
  String get transitDetailFocusSaturn =>
      'responsabilidad, límites y lo que requiere una construcción cuidadosa';

  @override
  String get transitDetailFocusRahu =>
      'ambición, atención y experiencias que te atraen';

  @override
  String get transitDetailFocusKetu =>
      'soltar, desapego y lo que ya te resulta familiar';

  @override
  String get transitDetailFocusUranus =>
      'cambio, libertad y la necesidad de hacer las cosas de otra manera';

  @override
  String get transitDetailFocusNeptune =>
      'intuición, ideales y lo que aún no está del todo claro';

  @override
  String get transitDetailFocusPluto =>
      'transformación, poder y cambios profundos';

  @override
  String get transitDetailFocusUnknown =>
      'los temas que este planeta pone de relieve';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet sigue recorriendo $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet entró en $sign, lo que sitúa los temas de $focus en un nuevo contexto.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet entró en $sign, lo que abre un nuevo contexto para los temas de $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet comenzó a retrogradar en $sign, invitando a revisar con más atención los temas de $focus.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet comenzó a retrogradar en $sign, y los temas de $focus vuelven a requerir una revisión más atenta.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet retomó el movimiento directo en $sign, marcando una nueva fase para los temas de $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet retomó el movimiento directo en $sign, y los temas de $focus pasan a una nueva fase.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet sigue recorriendo $sign. Los temas de $focus permanecen en el contexto del mismo signo, aunque cambia el énfasis del tránsito.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      '¿Hay algo relacionado con este tema que valga la pena revisar con más atención ahora?';

  @override
  String get transitDetailEventGuidanceDirect =>
      '¿Hay algo relacionado con este tema que ya sientas listo para avanzar?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      '¿Notas algún cambio sutil dentro del mismo tema general?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Observa cómo cambia el énfasis cuando el planeta entra en un nuevo nakshatra.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      '¿Qué pequeño detalle de este tema merece un poco más de atención?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Observa cómo los temas de $focus pueden manifestarse de otra manera en esta fase.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign se conecta con $aspected en $aspectedSign. Los temas de crecimiento, creencias y sentido de $aspecting se encuentran con las emociones y respuestas internas que representa $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign proyecta su noveno drishti hacia $aspected en $aspectedSign. Los temas de crecimiento, creencias y sentido de $aspecting se dirigen hacia las emociones y respuestas internas que representa $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Los temas de $castingFocus interactúan con los de $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      '¿Una perspectiva más amplia podría ayudarte a entender mejor lo que sientes?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign unen sus influencias. Esta conexión pone de relieve los temas de ambos planetas al mismo tiempo.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign forman una conexión favorable. Los temas de ambos planetas tienden a colaborar y a facilitar avances constructivos.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign forman una conexión más tensa. Las diferencias entre los temas de ambos planetas se hacen más claras y pueden requerir una respuesta más activa.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign forman una conexión armoniosa. Los temas de ambos planetas tienden a apoyarse de forma más natural.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign sitúan dos influencias en lados opuestos. Esta conexión destaca la necesidad de ver ambos lados con claridad y encontrar un equilibrio entre sus temas.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign y $aspected en $aspectedSign forman una conexión que no encaja fácilmente. Los temas de ambos planetas pueden necesitar ajustes para funcionar mejor juntos.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting en $aspectingSign se conecta con $aspected en $aspectedSign. Esta relación pone de relieve los temas de ambos planetas al mismo tiempo.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Cuando la influencia de $aspecting llega a $aspected, ¿qué tema notas más presente ahora?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Al hacerse presentes los temas de $aspecting y $aspected, ¿qué merece más atención?';
  }

  @override
  String get transitDetailReadingLabel => 'Qué significa este tránsito';

  @override
  String get transitDetailGuidanceLabel => 'Una sugerencia amable';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Activo durante los próximos $count min';
  }

  @override
  String get homeTransitTimingEnded => 'Acaba de terminar';

  @override
  String get astrologyPlanetSun => 'Sol';

  @override
  String get astrologyPlanetMoon => 'Luna';

  @override
  String get astrologyPlanetMercury => 'Mercurio';

  @override
  String get astrologyPlanetVenus => 'Venus';

  @override
  String get astrologyPlanetMars => 'Marte';

  @override
  String get astrologyPlanetJupiter => 'Júpiter';

  @override
  String get astrologyPlanetSaturn => 'Saturno';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Urano';

  @override
  String get astrologyPlanetNeptune => 'Neptuno';

  @override
  String get astrologyPlanetPluto => 'Plutón';

  @override
  String get astrologyPlanetUnknown => 'Un astro';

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
  String get vedicZodiacSignUnknown => 'su rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensidad & Transformación)';

  @override
  String get zodiacSignAries => 'Aries';

  @override
  String get zodiacSignTaurus => 'Tauro';

  @override
  String get zodiacSignGemini => 'Géminis';

  @override
  String get zodiacSignCancer => 'Cáncer';

  @override
  String get zodiacSignLeo => 'Leo';

  @override
  String get zodiacSignVirgo => 'Virgo';

  @override
  String get zodiacSignLibra => 'Libra';

  @override
  String get zodiacSignScorpio => 'Escorpio';

  @override
  String get zodiacSignSagittarius => 'Sagitario';

  @override
  String get zodiacSignCapricorn => 'Capricornio';

  @override
  String get zodiacSignAquarius => 'Acuario';

  @override
  String get zodiacSignPisces => 'Piscis';

  @override
  String get zodiacSignUnknown => 'su signo';

  @override
  String get homeRectificationCtaTitle => 'Rectificación';

  @override
  String get homeRectificationCtaSubtitle => 'Actualiza tu hora de nacimiento';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'No te quedan rectificaciones este mes';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Ya usaste tu rectificación de este mes. Podrás ajustar tu hora de nacimiento de nuevo el $date a las $time.';
  }

  @override
  String get notificationScreenTitle => 'Respuesta sellada';

  @override
  String get notificationScreenEmpty => 'Aún no hay respuestas selladas';

  @override
  String get notificationNew => 'Nuevo';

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
    return '$count d';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count sem';
  }

  @override
  String notificationElapsedMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count a';
  }

  @override
  String get notificationDetailBannerLabel => 'Detalles de la notificación';

  @override
  String get notificationDetailClose => 'Cerrar';

  @override
  String routeNotFound(String route) {
    return 'No se encontró: $route';
  }

  @override
  String get lifeMap => 'Mapa de vida';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Casa $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Ciclos de vida';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Período',
      'antar': 'Subperíodo',
      'other': 'Período menor',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'Aún no hay datos de ciclos de vida.';

  @override
  String get chartCycleLevelUnavailable =>
      'No hay datos para este nivel del ciclo.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$level de $planet';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Quedan $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Empieza en $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Preguntar a The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Pregunta sobre este ciclo de vida y recibe orientación de The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Período',
      'antar': 'Subperíodo',
      'other': 'Período menor',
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
      'vedic': '$level de $planet',
      'other': '$level de $planet',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return '¿Cómo me afecta $period del $dateRange?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '¿Cómo me afecta $period del $dateRange dentro de $majorPeriod?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '¿Cómo me afecta $period del $dateRange dentro de $subPeriod, en $majorPeriod?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Empieza en $count días',
      one: 'Empieza en 1 día',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Finalizado';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent% transcurrido';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent% restante';
  }

  @override
  String get chartLifeMapHousesTab => '12 casas';

  @override
  String get chartLifeMapPlanetsTab => '9 planetas';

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
    return 'Mansión lunar: $name (cuarto $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Aún no hay posiciones planetarias disponibles.';

  @override
  String get lifeMapChartEmpty => 'Aún no hay detalles de la carta.';

  @override
  String get lifeMapChartFailure =>
      'No pudimos cargar los detalles de tu carta.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'No pudimos cargar esta explicación. Inténtalo de nuevo.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'TU PRIMERA CASA',
      '2': 'TU SEGUNDA CASA',
      '3': 'TU TERCERA CASA',
      '4': 'TU CUARTA CASA',
      '5': 'TU QUINTA CASA',
      '6': 'TU SEXTA CASA',
      '7': 'TU SÉPTIMA CASA',
      '8': 'TU OCTAVA CASA',
      '9': 'TU NOVENA CASA',
      '10': 'TU DÉCIMA CASA',
      '11': 'TU UNDÉCIMA CASA',
      '12': 'TU DUODÉCIMA CASA',
      'other': 'TU CASA',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Signo del zodiaco';

  @override
  String get houseDetailPlanets => 'Planetas en esta casa';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Pregunta sobre $house en tu carta y recibe orientación de The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identidad · Apariencia · Camino de vida',
      '2': 'Valores · Recursos · Seguridad',
      '3': 'Comunicación · Aprendizaje · Vínculos',
      '4': 'Raíces · Hogar · Pertenencia',
      '5': 'Creatividad · Romance · Alegría',
      '6': 'Rutinas · Trabajo · Bienestar',
      '7': 'Relaciones · Cooperación · Compromiso',
      '8': 'Transformación · Intimidad · Recursos compartidos',
      '9': 'Creencias · Exploración · Estudios superiores',
      '10': 'Rumbo · Carrera · Responsabilidad',
      '11': 'Amistades · Comunidad · Aspiraciones',
      '12': 'Vida interior · Soledad · Soltar',
      'other': 'Tu carta natal personal',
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
      'populated': 'con los planetas $planets',
      'empty': 'sin planetas residentes',
      'other': 'sin datos planetarios disponibles',
    });
    return '¿Qué destaca $house en $sign, $_temp0, en mi carta natal?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'No hay planetas en esta casa.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Aún no hay datos planetarios de esta casa.';

  @override
  String get houseDetailUnknownHouse => 'Detalles de la casa';

  @override
  String get houseDetailDirect => 'Directo';

  @override
  String get houseDetailRetrograde => 'Retrógrado';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Tu identidad y cómo\nte relacionas con el mundo',
      '2': 'Tus valores y los recursos que construyes',
      '3': 'La comunicación y tus vínculos cotidianos',
      '4': 'Tus raíces y tu hogar interior',
      '5': 'Tu creatividad y lo que te alegra',
      '6': 'Tus ritmos diarios y el cuidado personal',
      '7': 'Las relaciones y los vínculos significativos',
      '8': 'La transformación y lo que hay debajo',
      '9': 'Tus creencias y la ampliación de horizontes',
      '10': 'Tu rumbo y tu lugar en el mundo',
      '11': 'La comunidad y tus esperanzas para el futuro',
      '12': 'La vida interior y aprender a soltar',
      'other': 'Una mirada más cercana a tu carta natal',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'La primera casa explora la identidad, la presencia y tu forma de empezar. Te invita a observar cómo te expresas y afrontas las experiencias nuevas.',
      '2':
          'La segunda casa trata de los recursos personales, los valores y la seguridad. Permite reflexionar sobre lo que construyes, conservas y consideras valioso.',
      '3':
          'La tercera casa se relaciona con el aprendizaje, la comunicación y los vínculos cercanos. Pone el foco en cómo intercambias ideas y encuentras tu voz en la vida diaria.',
      '4':
          'La cuarta casa trata del hogar, las raíces y las bases emocionales. Invita a reflexionar sobre la pertenencia y el espacio privado donde encuentras apoyo.',
      '5':
          'La quinta casa explora la creatividad, el afecto y el disfrute. Ayuda a observar cómo te expresas, juegas y conectas con lo que tiene sentido para ti.',
      '6':
          'La sexta casa trata de las rutinas, el trabajo y el cuidado. Te invita a observar cómo los pequeños hábitos sostienen tu bienestar y tus responsabilidades.',
      '7':
          'La séptima casa explora las relaciones cercanas y la cooperación. Pone el foco en cómo te relacionas, llegas a acuerdos y equilibras distintas necesidades.',
      '8':
          'La octava casa trata de los cambios profundos, los recursos compartidos y lo oculto. Ofrece un espacio para reflexionar sobre la confianza, la intimidad y el crecimiento durante las transiciones.',
      '9':
          'La novena casa explora las creencias, los estudios superiores y los horizontes amplios. Invita a considerar cómo la experiencia forma tu perspectiva y tu sentido de la vida.',
      '10':
          'La décima casa trata del rumbo, la responsabilidad y la vida pública. Ayuda a observar lo que aportas y el camino que eliges desarrollar con el tiempo.',
      '11':
          'La undécima casa explora las amistades, la comunidad y las aspiraciones compartidas. Invita a reflexionar sobre las personas y esperanzas que te conectan con un mundo más amplio.',
      '12':
          'La duodécima casa trata de la soledad, la vida interior y aprender a soltar. Ofrece un espacio tranquilo para reflexionar sobre el descanso, las emociones pendientes y los patrones inconscientes.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Este signo aporta iniciativa, valentía y expresión directa. En esta casa, invita a reflexionar sobre cómo empiezas y actúas en lo que te importa.',
      'taurus':
          'Este signo aporta constancia, paciencia y valores tangibles. En esta casa, invita a reflexionar sobre lo que te da estabilidad.',
      'gemini':
          'Este signo aporta curiosidad, intercambio y adaptabilidad. En esta casa, invita a reflexionar sobre las ideas y conversaciones que exploras.',
      'cancer':
          'Este signo aporta cuidado, pertenencia y memoria emocional. En esta casa, invita a reflexionar sobre cómo creas seguridad y vínculos.',
      'leo':
          'Este signo aporta creatividad, calidez y expresión personal. En esta casa, invita a reflexionar sobre lo que compartes con confianza y de corazón.',
      'virgo':
          'Este signo aporta criterio, cuidado práctico y mejora. En esta casa, invita a reflexionar sobre los detalles y hábitos que te ayudan.',
      'libra':
          'Este signo aporta equilibrio, cooperación y justicia. En esta casa, invita a reflexionar sobre cómo das cabida a distintas perspectivas.',
      'scorpio':
          'Este signo aporta profundidad, confianza y transformación. En esta casa, invita a reflexionar sobre lo que puedes comprender con más sinceridad.',
      'sagittarius':
          'Este signo aporta exploración, creencias y una mirada amplia. En esta casa, invita a reflexionar sobre lo que te ayuda a crecer más allá de tus límites habituales.',
      'capricorn':
          'Este signo aporta responsabilidad, estructura y crecimiento paciente. En esta casa, invita a reflexionar sobre cómo construir bases duraderas sin descuidar tus necesidades.',
      'aquarius':
          'Este signo aporta independencia, comunidad y perspectivas nuevas. En esta casa, invita a reflexionar sobre cómo tu individualidad conecta con un conjunto mayor.',
      'pisces':
          'Este signo aporta imaginación, sensibilidad y compasión. En esta casa, invita a reflexionar sobre cómo escuchar las emociones sutiles sin perder unos límites saludables.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalidad • Identidad • Propósito',
      'moon': 'Emociones • Instinto • Cuidado',
      'mercury': 'Mente • Comunicación • Aprendizaje',
      'venus': 'Armonía • Amor • Valores',
      'mars': 'Impulso • Valentía • Acción',
      'jupiter': 'Crecimiento • Sabiduría • Abundancia',
      'saturn': 'Disciplina • Estructura • Responsabilidad',
      'rahu': 'Deseo • Ambición • Nuevos caminos',
      'ketu': 'Soltar • Comprensión • Lecciones del pasado',
      'uranus': 'Cambio • Originalidad • Despertar',
      'neptune': 'Imaginación • Intuición • Sueños',
      'pluto': 'Transformación • Poder • Renacimiento',
      'other': 'Tu carta natal personal',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Acerca de $planet';
  }

  @override
  String get planetDetailPlacements => 'Tu posición';

  @override
  String get planetDetailSign => 'Signo del zodiaco';

  @override
  String get planetDetailDegree => 'Grado';

  @override
  String get planetDetailHouse => 'Casa';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Mansión lunar';

  @override
  String get planetDetailQuarter => 'Cuarto';

  @override
  String get planetDetailStatus => 'Estado';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '¿Cómo influye $planet en $sign, en $house, en $mansion, $quarter, en mi carta natal?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Explora cómo la posición de $planet influye en tu carta y recibe orientación de The Priest';
  }

  @override
  String get overview => 'Resumen';

  @override
  String get bottomNavHome => 'Inicio';

  @override
  String get bottomNavAsk => 'Preguntar';

  @override
  String get bottomNavCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarSubtitle => 'Bandeja de orientación védica';

  @override
  String get calendarTabPersonalized => 'Calendario personal';

  @override
  String get calendarTabJournal => 'Diario';

  @override
  String get calendarWindowVeryLucky => 'Hora muy favorable';

  @override
  String get calendarWindowLucky => 'Hora favorable';

  @override
  String get calendarWindowNeutral => 'Hora neutra';

  @override
  String get calendarWindowCaution => 'Hora de cautela';

  @override
  String get calendarWindowBadLuck => 'Hora menos adecuada';

  @override
  String get calendarAskPriest => 'Preguntar a The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Pregunta sobre tu calendario personal y recibe orientación de The Priest';

  @override
  String get calendarStatusSupportive => 'Favorable';

  @override
  String get calendarStatusNeutral => 'Neutro';

  @override
  String get calendarStatusCaution => 'Cautela';

  @override
  String get calendarMonthLoadFailed =>
      'No pudimos cargar la orientación diaria de este mes. Inténtalo de nuevo.';

  @override
  String get calendarPurposeContract => 'Contrato';

  @override
  String get calendarPurposeConstruction => 'Construcción';

  @override
  String get calendarPurposeBusiness => 'Negocios';

  @override
  String get calendarPurposeProperty => 'Inmuebles';

  @override
  String get calendarPurposeWeddings => 'Bodas';

  @override
  String get calendarPurposeGrandOpening => 'Inauguración';

  @override
  String get calendarPurposeLongTravel => 'Viajes largos';

  @override
  String get calendarPurposeLitigation => 'Litigios';

  @override
  String get calendarPurposeMedicalTreatment => 'Tratamiento médico';

  @override
  String get calendarPurposeStudy => 'Estudios';

  @override
  String get calendarPurposeFinance => 'Finanzas';

  @override
  String get calendarPurposeOther => 'Otro';

  @override
  String get calendarMuhurtaLoadFailed =>
      'No pudimos cargar tus horas para este día. Inténtalo de nuevo.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Activa la ubicación para que podamos calcular las horas según dónde estés.';

  @override
  String get calendarMuhurtaEmpty => 'No hay horas para mostrar en este día.';

  @override
  String get journalWriteCta => 'Escribe en tu diario';

  @override
  String get bottomNavChart => 'Ciclos';

  @override
  String get chartTitle => 'Ciclos de vida';

  @override
  String get chartSubtitle => 'Explora tu carta de vida';

  @override
  String get chartRectificationHint =>
      '¡Actualiza tu hora de nacimiento para obtener interpretaciones más precisas!';

  @override
  String get chartRectificationRequiredHint =>
      'Actualiza tu hora de nacimiento para ver el mapa de vida y los ámbitos de vida';

  @override
  String get chartSynastryTitle => 'Sinastría';

  @override
  String get chartSynastrySubtitle => 'Carta de pareja';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Explorando temas de energía y bienestar en tu carta',
      'career': 'Explorando tus fortalezas y tu rumbo profesional',
      'finance': 'Explorando tu relación con el dinero y los recursos',
      'love': 'Explorando los temas emocionales y las relaciones en tu carta',
      'spiritual': 'Explorando temas de sentido y crecimiento interior',
      'other': 'Explorando la visión general de tu carta natal',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health':
          'Relacionando los patrones de tu carta con tu equilibrio cotidiano',
      'career':
          'Relacionando los patrones de tu carta con oportunidades de crecimiento laboral',
      'finance':
          'Relacionando los patrones de tu carta con tus prioridades financieras',
      'love':
          'Relacionando los patrones de tu carta con tu forma de crear vínculos',
      'spiritual':
          'Relacionando los patrones de tu carta con tu camino de autoconocimiento',
      'other': 'Reuniendo los temas principales de tu carta',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Reuniendo perspectivas para cuidar tu bienestar',
      'career': 'Reuniendo perspectivas para tu trayectoria profesional',
      'finance': 'Reuniendo perspectivas para gestionar tus recursos',
      'love': 'Reuniendo perspectivas sobre los vínculos y el entendimiento',
      'spiritual': 'Reuniendo perspectivas para tu camino interior',
      'other': 'Reuniendo perspectivas para tu lectura personal',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Ámbitos de vida';

  @override
  String get bottomNavProfile => 'Perfil';

  @override
  String get bottomNavFilm => 'Cine';

  @override
  String get filmYourSky => 'TU CIELO';

  @override
  String get filmOverviewTitle => 'Una carta creada con tus datos.';

  @override
  String get filmExploreHint =>
      'Toca ASC o un planeta para ver su posición. Toca un signo o un número de casa para abrirla, o consulta todos los detalles en Explorar.';

  @override
  String get filmViewAspect => 'Ver aspectos';

  @override
  String get filmHideAspect => 'Ocultar aspectos';

  @override
  String get filmAskNow => 'Preguntar ahora';

  @override
  String get filmViewOverview => 'Ver resumen';

  @override
  String get filmImageInformation => 'Información de la imagen';

  @override
  String get filmExploreMenu => 'Explorar';

  @override
  String get filmSidebarBirthChart => 'Carta natal';

  @override
  String get filmSettingsTitle => 'Ajustes';

  @override
  String get filmSettingsVoice => 'Voz del vídeo';

  @override
  String get filmSettingsStyle => 'Estilo del vídeo';

  @override
  String get filmLineColor => 'Color de línea';

  @override
  String get filmPreferenceChange => 'Cambiar';

  @override
  String get filmLineGreen => 'Verde';

  @override
  String get filmLineBlue => 'Azul';

  @override
  String get filmLineWhite => 'Blanco';

  @override
  String get filmLinePink => 'Rosa';

  @override
  String get filmVoiceDownloadStay =>
      'Descargando la voz. Permanece en esta pantalla.';

  @override
  String get filmVoiceTitle => 'Voz de la película';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => 'Comprobando el paquete de voz…';

  @override
  String filmVoiceDownloadSize(String size) {
    return 'Descarga $size MB para usar esta voz sin conexión.';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return 'Descargando… $progress';
  }

  @override
  String get filmVoiceInstalled => 'Lista para la próxima reproducción.';

  @override
  String get filmVoiceDownloadFailed =>
      'No se pudo completar la descarga. Revisa la conexión o el espacio disponible.';

  @override
  String get filmVoicePreviewFailed =>
      'No se pudo reproducir la muestra en este dispositivo.';

  @override
  String get filmVoiceRemoveFailed => 'No se pudo eliminar el paquete de voz.';

  @override
  String get filmVoiceDownload => 'Descargar voz';

  @override
  String get filmVoicePreview => 'Escuchar muestra';

  @override
  String get filmVoiceStopPreview => 'Detener muestra';

  @override
  String get filmVoiceRemove => 'Eliminar paquete de voz';

  @override
  String get filmVoiceClose => 'Cerrar';

  @override
  String get filmVoiceSample =>
      'Cada carta natal ofrece una perspectiva distinta. El 15 de octubre, busca Júpiter en el cielo nocturno.';

  @override
  String get filmGenerationFailed =>
      'El servicio no pudo generar la película de tu carta natal. Inténtalo de nuevo.';

  @override
  String get filmInvalidManifest =>
      'Los datos de la película no se pudieron leer o no coinciden con tu carta natal. Inténtalo de nuevo.';

  @override
  String get filmServiceUnavailable =>
      'El servicio de películas no está disponible temporalmente. Inténtalo más tarde.';

  @override
  String get filmLoadFailed =>
      'No pudimos cargar la película de tu carta astral. Inténtalo de nuevo.';

  @override
  String get filmChartUnavailable =>
      'Tu carta aún no está disponible para Film.';

  @override
  String get filmNarrationPreparing =>
      'Preparando la narración. La película se reproducirá cuando la voz esté lista.';

  @override
  String get filmGenerating =>
      'Se está creando la película. Se reproducirá automáticamente cuando esté lista.';

  @override
  String get filmNarrationFailed =>
      'No se pudo preparar la narración. Toca Volver a intentar.';

  @override
  String get askPriestTitle => 'Preguntar a The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Te quedan $remaining de $limit hoy';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max caracteres';
  }

  @override
  String get loadingHide => 'Ocultar carga';

  @override
  String get paywallStartWithPro => 'Empezar con Pro';

  @override
  String get paywallPlanWeekly => 'Semanal';

  @override
  String get paywallPlanMonthly => 'Mensual';

  @override
  String get paywallPlanAnnual => 'Anual';

  @override
  String get paywallAnnualTrial => 'Prueba gratuita de 3 días';

  @override
  String get welcomeTitle => 'Te damos la bienvenida';

  @override
  String get welcomeSubtitle => 'Todo lo que necesitas en una app sencilla.';

  @override
  String get welcomeGetStarted => 'Empezar';

  @override
  String get welcomeAlreadyHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get welcomeLogIn => 'Iniciar sesión';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingGetStarted => 'Empezar';

  @override
  String get onboardingSlide1Title => 'Conoce a The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest comparte conocimientos antiguos con un lenguaje cercano. No necesitas saber astrología ni tradición védica para entender sus mensajes.';

  @override
  String get onboardingSlide2Title => 'Descubre tu destino';

  @override
  String get onboardingSlide2Description =>
      'Conoce los movimientos del cosmos y planifica tu vida, tu carrera y tus relaciones';

  @override
  String get onboardingSlide3Title => 'Cartas sagradas';

  @override
  String get onboardingSlide3Description =>
      'Respuestas adaptadas a tus preguntas y al tono que prefieras.';

  @override
  String get onboardingSlide4Title =>
      'Encuentra tu verdadera hora de nacimiento';

  @override
  String get onboardingSlide4Description =>
      '«¿Por qué la astrología no parece acertar conmigo?»\nQuizá tu hora de nacimiento no sea correcta. ¡Descúbrelo!';

  @override
  String get onboardingSlide5Title => 'Descubre cómo encajan sus destinos';

  @override
  String get onboardingSlide5Description =>
      'Explora tu química, tus patrones emocionales y el potencial a largo plazo con alguien especial.';

  @override
  String get onboardingSlide6Title => 'Elige el momento con las estrellas';

  @override
  String get onboardingSlide6Description =>
      'Actúa con confianza en el momento adecuado y aprovecha las mejores oportunidades con orientación védica.';

  @override
  String get onboardingAstrologyAlignment => 'Orientación astrológica';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get onboardingProfileTitle => 'Cuéntanos sobre ti';

  @override
  String get onboardingYourName => 'Tu nombre *';

  @override
  String get onboardingNamePlaceholder => 'Escribe tu nombre';

  @override
  String get onboardingGender => 'Género *';

  @override
  String get onboardingGenderFemale => 'Mujer';

  @override
  String get onboardingGenderMale => 'Hombre';

  @override
  String get onboardingGenderOther => 'Otro';

  @override
  String get onboardingGenderPreferNotToSay => 'Prefiero no decirlo';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingCreateBirthChart => 'Crea tu carta natal';

  @override
  String get onboardingCompleteFailed =>
      'No pudimos completar tu perfil. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get onboardingConsentTitle => 'Antes de empezar';

  @override
  String get onboardingConsentCardTitle => 'Sabiduría y orientación védica';

  @override
  String get onboardingConsentDescription =>
      'Astara ofrece cálculos e interpretaciones astrológicas basados en el sistema de astrología sideral.\n\nEste contenido está destinado únicamente a la reflexión y la exploración personal. La astrología no sustituye el asesoramiento médico, legal ni financiero.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Entiendo cómo se usan estos cálculos y acepto los términos de la orientación espiritual personalizada.';

  @override
  String get onboardingConsentReadOur => 'Lee nuestros ';

  @override
  String get onboardingTermsOfService => 'Términos del servicio';

  @override
  String get onboardingConsentAnd => ' y nuestra ';

  @override
  String get onboardingPrivacyPolicy => 'Política de privacidad';

  @override
  String get ahaMomentEyebrow => 'Tu lectura celestial gratuita';

  @override
  String get ahaMomentTitle => 'Tu primera mirada';

  @override
  String get ahaMomentQuestionPrefix => 'P:';

  @override
  String get ahaMomentEmpty =>
      'Tus primeras interpretaciones aún no están disponibles. Puedes continuar y explorar Astara.';

  @override
  String get ahaMomentCardTitle => 'Interpretación astrológica';

  @override
  String get ahaMomentContent =>
      'En el instante exacto de tu nacimiento, la alineación cósmica inició un intenso camino espiritual en la casa de las relaciones y la devoción.\n\nLa sabiduría de The Priest dice: «Lo que buscas también te busca a la velocidad de la luz».';

  @override
  String get onboardingBirthDateTitle => '¿Cuándo naciste?';

  @override
  String get onboardingBirthDateCardTitle => 'El libro de los nacimientos';

  @override
  String get onboardingAddressTitle => '¿Dónde naciste?';

  @override
  String get onboardingAddressCityLabel => 'Ciudad de nacimiento';

  @override
  String get onboardingAddressSearchHint => 'Buscar ciudad';

  @override
  String get onboardingAddressSelect => 'Seleccionar';

  @override
  String get onboardingAddressSearchLoading => 'Buscando...';

  @override
  String get onboardingAddressSearchEmpty => 'No se encontraron ciudades';

  @override
  String get onboardingAddressSearchError =>
      'No se pudieron cargar las ciudades';

  @override
  String get onboardingBirthTimeTitle => '¿Sabes tu hora exacta de nacimiento?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Sí, sé mi hora de nacimiento';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Una hora precisa ayuda a calcular tu ascendente y tus nakshatras, y desbloquea el mapa de vida interactivo completo.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'No, no sé mi hora';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Puedes continuar ahora. Más adelante, encuentra y aplica tu hora de nacimiento en Ciclos para desbloquear tu Mapa de Vida.';

  @override
  String get onboardingBirthTimePickerTitle => '¿A qué hora naciste?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'PASO 1/2: EVALUACIÓN';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Tu hora de nacimiento influye en tu ascendente (Lagna) y en otros cálculos de la carta. Cuanto más precisos sean los datos, más precisas serán las lecturas.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'No sé mi hora de nacimiento';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Puedes continuar y ajustar tu hora de nacimiento más adelante mediante la rectificación.';

  @override
  String get onboardingInterestsTitle => '¿Qué te interesa más?';

  @override
  String get onboardingInterestsDescription =>
      'Elige los ámbitos de vida en los que quieres centrarte. Tus elecciones darán forma a tu primera lectura gratuita.';

  @override
  String get onboardingInterestsPrompt =>
      'Este será tu enfoque principal en Inicio.';

  @override
  String get onboardingInterestHealth => 'Salud';

  @override
  String get onboardingInterestCareer => 'Carrera';

  @override
  String get onboardingInterestFinance => 'Finanzas';

  @override
  String get onboardingInterestSpirituality => 'Espiritualidad';

  @override
  String get onboardingInterestLovePartnership => 'Amor/Pareja';

  @override
  String get onboardingInterestFamily => 'Familia';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng shui/Estilo de vida';

  @override
  String get onboardingReadingVoiceTitle => 'Elige la voz de tus lecturas';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Alma gemela digital';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitiva, cálida y empática';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Amigo cercano';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Conversación y apoyo';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Guía práctico';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Directo y orientado a la acción';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Jyotishi clásico';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Basado en la interpretación védica tradicional';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'Narrador poético';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narrativo, expresivo y simbólico';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Ideal para principiantes';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Explicaciones claras y sencillas';

  @override
  String get onboardingReadingLengthTitle =>
      '¿Cuánto detalle quieres en tus lecturas?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Breve';

  @override
  String get onboardingReadingLengthBriefDescription => 'Resumen rápido';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Equilibrado';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Más contexto';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Lectura en profundidad';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Más detalles y matices';

  @override
  String get onboardingTimePickerHour => 'Hora';

  @override
  String get onboardingTimePickerMinute => 'Minuto';

  @override
  String get onboardingTimePickerPeriod => 'Franja horaria';

  @override
  String get onboardingTimePickerAm => 'a. m.';

  @override
  String get onboardingTimePickerPm => 'p. m.';

  @override
  String get onboardingMonthJanuary => 'Enero';

  @override
  String get onboardingMonthFebruary => 'Febrero';

  @override
  String get onboardingMonthMarch => 'Marzo';

  @override
  String get onboardingMonthApril => 'Abril';

  @override
  String get onboardingMonthMay => 'Mayo';

  @override
  String get onboardingMonthJune => 'Junio';

  @override
  String get onboardingMonthJuly => 'Julio';

  @override
  String get onboardingMonthAugust => 'Agosto';

  @override
  String get onboardingMonthSeptember => 'Septiembre';

  @override
  String get onboardingMonthOctober => 'Octubre';

  @override
  String get onboardingMonthNovember => 'Noviembre';

  @override
  String get onboardingMonthDecember => 'Diciembre';

  @override
  String get onboardingDatePickerDay => 'Día';

  @override
  String get onboardingDatePickerMonth => 'Mes';

  @override
  String get onboardingDatePickerYear => 'Año';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginSubtitle => 'Elige cómo continuar.';

  @override
  String get loginWelcomeSubtitle => 'Compréndete mejor';

  @override
  String get loginWelcomeSubtitleEmphasis => 'que nunca';

  @override
  String get loginSignUpWithApple => 'Regístrate con Apple';

  @override
  String get loginSignUpWithGoogle => 'Regístrate con Google';

  @override
  String get loginSignUpWithFacebook => 'Regístrate con Facebook';

  @override
  String get loginContinueWithGoogle => 'Continuar con Google';

  @override
  String get loginContinueWithFacebook => 'Continuar con Facebook';

  @override
  String get loginContinueWithApple => 'Continuar con Apple';

  @override
  String get loginTermsAgreement =>
      'Acepto los Términos del servicio y la Política de privacidad';

  @override
  String get loginTermsRequired => 'Acepta los términos para continuar';

  @override
  String get loginFailedGeneric =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Profundiza en tu viaje cósmico';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Accede a cálculos metafísicos detallados y horóscopos diarios.';

  @override
  String get proAskPriestDaily => 'Pregunta a The Priest 8 veces al día';

  @override
  String get proExplorePersonalProfiles =>
      'Guarda 4 perfiles de Sinastría en total (1 gratis + 3 adicionales con Pro)';

  @override
  String get proDiscoverSynastry =>
      'Descubre la dinámica de tus relaciones con la sinastría';

  @override
  String get proFreeBirthChartRectification =>
      'Ajusta tu carta natal con rectificación gratuita';

  @override
  String get lifetimeAskPriestDaily => 'Pregunta a The Priest 10 veces al día';

  @override
  String get lifetimeExploreProfiles => 'Explora hasta 8 perfiles';

  @override
  String get lifetimePayOnceForever => 'Paga una vez. Explora para siempre.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Descubre conexiones más profundas con la sinastría';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Ajusta tu carta natal con rectificación gratuita';

  @override
  String get planTypeMonthly => 'Mensual';

  @override
  String get planTypeAnnual => 'Anual';

  @override
  String get billedMonthly => 'Facturación mensual';

  @override
  String get billedAnnual => 'Facturación anual';

  @override
  String get proAstrologer => 'Astrólogo Pro';

  @override
  String startWithProTrial(int days) {
    return 'Empieza con Pro (prueba de $days días)';
  }

  @override
  String get trialCancelAnytime =>
      'Sin compromiso. Cancela la prueba cuando quieras desde ajustes.';

  @override
  String get continueWithFree => 'Continuar gratis';

  @override
  String get paywallTitle => 'Profundiza en tu viaje cósmico';

  @override
  String get paywallBenefit1Title => 'Acceso ilimitado';

  @override
  String get paywallBenefit1Description =>
      'Usa todas las funciones sin límites.';

  @override
  String get paywallBenefit2Title => 'Sin anuncios';

  @override
  String get paywallBenefit2Description => 'Disfruta sin distracciones.';

  @override
  String get paywallBenefit3Title => 'Asistencia prioritaria';

  @override
  String get paywallBenefit3Description =>
      'Recibe ayuda más rápido cuando la necesites.';

  @override
  String get paywallBenefit4Title => 'Acceso anticipado';

  @override
  String get paywallBenefit4Description =>
      'Prueba las nuevas funciones antes que nadie.';

  @override
  String get paywallCta => 'Suscribirme';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Ahorra $amount';
  }

  @override
  String get paywallRestore => 'Restaurar';

  @override
  String get paywallPurchaseSuccess => '¡Todo listo!';

  @override
  String get paywallPurchaseFailed =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get paywallNoPurchases => 'No hay compras para restaurar.';

  @override
  String get apiErrorNetwork => 'Sin conexión a internet.';

  @override
  String get apiErrorTimeout =>
      'La solicitud tardó demasiado. Inténtalo de nuevo.';

  @override
  String get apiErrorServer => 'Hubo un problema de nuestro lado.';

  @override
  String get apiErrorUnauthorized => 'Vuelve a iniciar sesión.';

  @override
  String get apiErrorForbidden => 'No tienes permiso para hacer eso.';

  @override
  String get apiErrorNotFound => 'No encontramos lo que buscabas.';

  @override
  String get apiErrorValidation => 'Revisa los campos marcados.';

  @override
  String get apiErrorRateLimited =>
      'Demasiadas solicitudes. Inténtalo de nuevo en unos momentos.';

  @override
  String get apiErrorGeneric => 'Algo salió mal.';

  @override
  String get welcomeGivingJourneyTitle => 'Empieza tu camino de generosidad';

  @override
  String get apiErrorConflict =>
      'Esta acción no es compatible con el estado actual. Actualiza e inténtalo de nuevo.';

  @override
  String get apiErrorLocked =>
      'Esta acción está bloqueada temporalmente. Inténtalo más tarde.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Tu sesión ha terminado. Vuelve a iniciar sesión.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Esta cuenta se está eliminando. Inténtalo más tarde.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Este método de inicio de sesión ya está vinculado a otra cuenta.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Esta sesión ya no es válida. Inténtalo de nuevo.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Este método de inicio de sesión ya está asociado a otra cuenta.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Tu cuenta no puede acceder a esta función en este momento.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Tu diario está bloqueado temporalmente por demasiados intentos incorrectos. Inténtalo más tarde.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'No pudimos verificar tu inicio de sesión con la cuenta social. Vuelve a iniciar sesión.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Tu sesión ya no está disponible. Vuelve a iniciar sesión.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Esta cuenta social ya está vinculada a otra cuenta.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'No puedes eliminar tu único método de inicio de sesión. Añade otro primero.';

  @override
  String get apiErrorNoPurchases => 'No tienes compras para restaurar.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Este método de pago no es compatible.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'No pudimos verificar esta compra. Inténtalo de nuevo.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'Esta compra ya no está activa.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'El producto comprado no coincide con el plan seleccionado.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'No encontramos el plan de suscripción de esta compra.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Demasiados intentos de verificación de compra. Inténtalo más tarde.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'El servicio de pago no está disponible temporalmente. Inténtalo más tarde.';

  @override
  String get apiErrorPaymentInvalid => 'No pudimos validar los datos de pago.';

  @override
  String get apiErrorPaymentPending =>
      'Tu compra sigue en proceso. Inténtalo de nuevo en unos momentos.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'No pudimos activar tu compra. Inténtalo de nuevo.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Esta suscripción ya está vinculada a otra cuenta.';

  @override
  String get apiErrorAffirmationLimit =>
      'Alcanzaste el límite de regeneración de afirmaciones de hoy.';

  @override
  String get apiErrorPremiumRequired =>
      'Esta función requiere una suscripción Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Alcanzaste el límite de uso actual. Inténtalo más tarde.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Alcanzaste tu límite de historias.';

  @override
  String get apiErrorResourceNotFound =>
      'Este elemento no se encontró o ya no está disponible.';

  @override
  String get apiErrorInvalidResourceState =>
      'Esta acción no está disponible en el estado actual del elemento.';

  @override
  String get apiErrorTooManyGoals => 'Puedes seleccionar hasta 3 objetivos.';

  @override
  String get apiErrorGoalTooLong =>
      'Este objetivo es demasiado largo. Acórtalo.';

  @override
  String get apiErrorContentTooShort => 'Escribe al menos 50 caracteres.';

  @override
  String get apiErrorStorage =>
      'No pudimos subir este archivo o acceder a él. Inténtalo de nuevo.';

  @override
  String get apiErrorAiUnavailable =>
      'El servicio de lecturas no está disponible temporalmente. Inténtalo más tarde.';

  @override
  String get apiErrorJobDispatch =>
      'No pudimos iniciar esta solicitud. Inténtalo de nuevo.';

  @override
  String get journalPinSetupTitle => 'Crea un PIN nuevo';

  @override
  String get journalPinSetupDescription =>
      'Elige un PIN de 6 dígitos para mantener tu diario privado.';

  @override
  String get journalPinConfirmTitle => 'Confirma tu PIN';

  @override
  String get journalPinConfirmDescription =>
      'Vuelve a introducir tu PIN para comprobar que sea correcto.';

  @override
  String get journalPinRequiredHint =>
      'Necesitarás tu PIN cada vez que abras el diario.';

  @override
  String get journalPinMismatchError =>
      'Los PIN no coinciden. Inténtalo de nuevo.';

  @override
  String get journalPinSetupFailedError =>
      'No se pudo crear el PIN. Inténtalo de nuevo.';

  @override
  String get journalPinDeleteSemantics => 'Borrar dígito';

  @override
  String get journalEnterPinTitle => 'Introduce tu PIN';

  @override
  String get journalEnterPinDescription =>
      'Introduce tu PIN para desbloquear tu diario';

  @override
  String get journalSecureLedgerTitle => 'Seguridad del diario';

  @override
  String get journalProtectedTitle => 'Tu diario está protegido';

  @override
  String get journalProtectedDescription =>
      'Tu PIN ya está creado. Tus reflexiones privadas están protegidas.';

  @override
  String get journalProtectedCta => 'Ver diario';

  @override
  String get journalLockedAppBarTitle => 'Acceso suspendido';

  @override
  String get journalLockedTitle => 'Diario bloqueado';

  @override
  String get journalLockedCountdownLabel =>
      'Demasiados intentos incorrectos. Espera:';

  @override
  String get journalLockedDescription =>
      'Por seguridad, el acceso al diario está bloqueado temporalmente.';

  @override
  String get journalLockedBackHome => 'Volver a Inicio';

  @override
  String get journalForgotPin => '¿Olvidaste tu PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Restablecer PIN del diario';

  @override
  String get journalResetPinTitle => 'Restablece tu PIN';

  @override
  String get journalResetPinDescription =>
      'Vuelve a iniciar sesión para crear un PIN nuevo. Se reemplazará tu PIN actual.';

  @override
  String get journalResetPinWarning =>
      'Por tu privacidad, tu PIN anterior no podrá recuperarse una vez reemplazado.';

  @override
  String get journalPinWrongError => 'PIN incorrecto. Inténtalo de nuevo.';

  @override
  String get journalReauthAccountMismatchError =>
      'Ese inicio de sesión pertenece a otra cuenta. Inicia sesión con la cuenta del diario que quieres desbloquear.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $countString intentos',
      one: 'Queda 1 intento',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Permite que The Priest lea tu diario';

  @override
  String get journalAiOptinSubtitle =>
      'Personaliza tus lecturas con lo que escribes.';

  @override
  String get journalAiOptinConsentTitle =>
      '¿Permitir que The Priest lea tu diario?';

  @override
  String get journalAiOptinConsentDescription =>
      '¿Quieres permitir que The Priest lea tu diario para personalizar tus lecturas? Puedes desactivarlo cuando quieras.';

  @override
  String get journalAiOptinConsentAccept => 'Permitir';

  @override
  String get journalAiOptinConsentDecline => 'Ahora no';

  @override
  String get journalChangePinTitle => 'Cambiar PIN del diario';

  @override
  String get journalChangePinCurrentStep => 'Introduce tu PIN actual';

  @override
  String get journalChangePinCurrentDescription =>
      'Confirma tu identidad antes de elegir un PIN nuevo.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN del diario actualizado';

  @override
  String get journalChangePinUpdatedDescription =>
      'Tu diario ya está protegido con tu PIN nuevo.';

  @override
  String get journalChangePinUpdatedCta => 'Listo';

  @override
  String get journalChangePinMismatchError =>
      'Los PIN no coinciden. Vuelve a introducir el PIN nuevo.';

  @override
  String get journalChangePinWrongCurrentError =>
      'Tu PIN actual es incorrecto.';

  @override
  String get journalChangePinSuccess => 'Se cambió el PIN de tu diario.';

  @override
  String get journalChangePinForgotCta => '¿Olvidaste tu PIN?';

  @override
  String get journalReauthExpiredError =>
      'Se agotó el tiempo para confirmar ese inicio de sesión. Vuelve a iniciar sesión para restablecer tu PIN.';

  @override
  String get journalEmptyTitle => 'Tu diario te espera.';

  @override
  String get journalEmptyDescription =>
      'Guarda tus pensamientos, emociones, sueños o reflexiones. Cada entrada forma parte de tu camino personal.';

  @override
  String get journalEmptyCta => 'Escribe tu primera entrada';

  @override
  String get journalCalendarDayEmpty => 'No hay entradas en este día.';

  @override
  String get journalLockedPromptMessage =>
      'Introduce tu PIN para acceder a esta función.';

  @override
  String get journalLockedPromptCta => 'Introducir PIN';

  @override
  String get journalLoadFailedMessage => 'No pudimos cargar tu diario.';

  @override
  String get journalRetryCta => 'Intentar de nuevo';

  @override
  String get journalCalendarWeekdaySu => 'Do';

  @override
  String get journalCalendarWeekdayMo => 'Lu';

  @override
  String get journalCalendarWeekdayTu => 'Ma';

  @override
  String get journalCalendarWeekdayWe => 'Mi';

  @override
  String get journalCalendarWeekdayTh => 'Ju';

  @override
  String get journalCalendarWeekdayFr => 'Vi';

  @override
  String get journalCalendarWeekdaySa => 'Sá';

  @override
  String get journalCalendarDayEntriesEmpty => 'No hay entradas para este día.';

  @override
  String get journalComposeWriteTitle => 'Escribir en el diario';

  @override
  String get journalComposeEditTitle => 'Editar entrada';

  @override
  String get journalComposeSave => 'Guardar';

  @override
  String get journalComposeTitlePlaceholder => 'Título';

  @override
  String get journalComposeBodyPlaceholder =>
      'Escribe lo que tienes en mente...';

  @override
  String get journalDetailTitle => 'Ver diario';

  @override
  String get journalDetailEditCta => 'Editar entrada';

  @override
  String get journalDeleteConfirmTitle => '¿Eliminar entrada?';

  @override
  String get journalDeleteConfirmDescription =>
      'Esta entrada se eliminará de tu diario de forma permanente. No se puede deshacer.';

  @override
  String get journalDeleteConfirmCancelCta => 'Cancelar';

  @override
  String get journalDeleteConfirmCta => 'Eliminar';

  @override
  String get journalSaveConfirmTitle => 'Entrada guardada';

  @override
  String get journalSaveConfirmDescription =>
      'Tu reflexión estará aquí cuando quieras volver a leerla.';

  @override
  String get journalSaveConfirmSaveCta => 'Ver diario';

  @override
  String get journalSaveConfirmDiscardCta => 'Volver a la lista';

  @override
  String get journalCancelTitle => '¿Descartar esta entrada?';

  @override
  String get journalCancelDescription =>
      'Si descartas esta entrada, perderás los cambios sin guardar.';

  @override
  String get journalCancelKeepWritingCta => 'Seguir escribiendo';

  @override
  String get journalCancelDiscardCta => 'Descartar entrada';

  @override
  String get journalSaveSuccessMessage => 'Tu entrada se guardó correctamente.';

  @override
  String get journalBodyCannotBeEmpty =>
      'El contenido de la entrada no puede estar vacío.';

  @override
  String get journalTitleCannotBeEmpty =>
      'El título de la entrada no puede estar vacío.';

  @override
  String get deleteJournalLabel => 'Eliminar entrada';

  @override
  String get conversationAskTitle => 'Preguntar a The Priest';

  @override
  String get conversationAskDescription =>
      'Comparte tus dudas. The Priest consultará tu carta para ofrecerte perspectiva y orientación.';

  @override
  String get conversationAskPlaceholder => 'Escribe tu pregunta...';

  @override
  String get conversationAskQuotaExhausted =>
      'Ya usaste todas tus preguntas de hoy. Vuelve mañana.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Ya usaste todas tus preguntas a The Priest de hoy';

  @override
  String get conversationAskQuotaUpgrade =>
      'Pásate a Astara Pro para hablar con The Priest y recibir orientación personalizada.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Te quedan $remaining/$total preguntas hoy';
  }

  @override
  String get conversationAskSuggestions => '¿No sabes qué preguntar?';

  @override
  String get conversationAskSendSemantics => 'Enviar pregunta';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Historial, respuesta sin leer';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      '¿Debería enviar un mensaje o reunirme en persona hoy para lograr mi objetivo?';

  @override
  String get conversationGuideTravelOrSave =>
      '¿Me conviene viajar o ahorrar dinero pronto?';

  @override
  String get conversationGuideExReturn => '¿Podría volver mi ex?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Historial';

  @override
  String get conversationQuestionsTitle => 'Pregunta';

  @override
  String get askLetterListTitle => 'Tus cartas';

  @override
  String get askLetterListSubtitle => 'Bandeja de orientación védica';

  @override
  String get askLetterListToday => 'Hoy';

  @override
  String get askLetterListYesterday => 'Ayer';

  @override
  String get askLetterListEmpty => 'Tus cartas aparecerán aquí.';

  @override
  String get askLetterListComposeSemantics => 'Preguntar a The Priest';

  @override
  String get conversationListEmptyTitle => 'Tu buzón está en silencio.';

  @override
  String get conversationListEmptyDescription =>
      'Envía tu primera pregunta para recibir una respuesta de The Priest.';

  @override
  String get conversationListStartAsking => 'Empezar a preguntar';

  @override
  String get conversationSuggestionTopicGeneral => 'General';

  @override
  String get conversationSuggestionTopicSelf => 'Sobre mí';

  @override
  String get conversationSuggestionTopicLove => 'Amor';

  @override
  String get conversationSuggestionTopicSocial => 'Vida social';

  @override
  String get conversationSuggestionTopicWork => 'Trabajo';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      '¿Qué giros inesperados podría traer esta semana y cómo puedo prepararme?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Hoy tengo algo importante entre manos. ¿Qué energía me acompaña?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      '¿Cómo puedo organizar mi semana para aprovechar mis mejores días?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      '¿En qué debería centrarme para que mañana vaya bien?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      '¿Qué tema marca mi semana y a qué debería prestar atención?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      '¿Qué momentos decisivos me esperan en lo que queda del año?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Estoy valorando una decisión importante. ¿Cuándo tendré más claridad para tomarla?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Me apetece una escapada. ¿Qué época del año es mejor para viajar?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Estoy pensando en empezar de cero en otra ciudad. ¿Es buen momento?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      '¿Qué debería tener en cuenta antes de establecerme en una casa propia?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Quiero hacer una compra importante. ¿Me conviene hacerla ahora o esperar?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Quiero renovar mi imagen. ¿Es buen momento para un cambio?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      '¿Qué etapa de mi vida me traerá más crecimiento y satisfacción?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Siempre acabo en situaciones parecidas. ¿Qué patrón necesito romper?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Estoy pasando por una mala racha. ¿Qué me ayudará a salir adelante?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Mi vida está cambiando mucho. ¿Qué puede darme estabilidad?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Las cosas me van bien. ¿Cómo puedo cuidar esta buena etapa?';

  @override
  String get conversationSuggestionGeneralDream =>
      'No dejo de pensar en un sueño de anoche. ¿Qué mensaje podría tener?';

  @override
  String get conversationSuggestionGeneralRituals =>
      '¿Qué pequeños rituales o símbolos de buena suerte podrían animarme esta semana?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      '¿Qué me está pidiendo aprender este año?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      '¿Quién soy en el fondo, más allá de los papeles que desempeño cada día?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      '¿Qué talentos naturales estoy desaprovechando y qué hábitos me frenan?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      '¿Qué me ayudaría a confiar más en mí y a mantenerme fiel a quien soy?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Hay partes de mí que me cuesta aceptar. ¿Cómo puedo hacer las paces con ellas?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      '¿En qué ámbito de mi vida es momento de seguir creciendo?';

  @override
  String get conversationSuggestionSelfJoy =>
      '¿Qué me da alegría de verdad y cómo puedo hacerle más espacio?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Suelo darle demasiadas vueltas a mis decisiones. ¿Cómo puedo decidir con más tranquilidad?';

  @override
  String get conversationSuggestionSelfIntuition =>
      '¿Cómo puedo distinguir mi intuición de mis miedos?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      '¿Qué práctica tranquila me ayudaría más a calmar la mente?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      '¿En qué momento del día suelo sentir más equilibrio?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Mi ánimo sube y baja. ¿Qué puede ayudarme a mantener la estabilidad cada día?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Me faltan ganas de hacer las cosas. ¿Cómo puedo recuperar la motivación?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Siento que todo lo que tengo que afrontar me pesa. ¿Cómo puedo aliviar la carga?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Últimamente he perdido el rumbo. ¿Qué pequeño paso me ayudaría a recuperarlo?';

  @override
  String get conversationSuggestionSelfUnwind =>
      '¿Cuál es la forma más saludable de relajarme después de un día tenso?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      '¿Qué rutina diaria me ayudaría a sentirme mejor?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      '¿Qué hay en el fondo de mi relación con el dinero?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      '¿Qué dice mi carta natal sobre mis necesidades emocionales?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      '¿Cómo puedo tratarme con más amabilidad cuando cometo errores?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      '¿Qué hábitos de cuidado personal encajan mejor con mi carta?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      '¿Qué etapa de mi vida es más favorable para encontrar un amor profundo?';

  @override
  String get conversationSuggestionLoveComingLove =>
      '¿Llegará el amor a mi vida en los próximos meses?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      '¿Qué me espera en el amor durante los próximos doce meses?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      '¿Qué podría estar impidiendo que encuentre a la persona adecuada?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      '¿Podría alguien de mi entorno sentir algo por mí sin que me haya dado cuenta?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Acabo de conocer a alguien que me interesa. ¿Vale la pena explorar esta conexión?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      '¿Podría mi futura pareja estar ya en mi círculo?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Me he guardado lo que siento por alguien. ¿Cómo puedo abrirme?';

  @override
  String get conversationSuggestionLoveDate =>
      '¿Qué tipo de cita me ayudaría a conectar de verdad?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      '¿Qué cualidades debería buscar en una pareja de vida?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      '¿En qué conectamos de forma natural mi pareja y yo, y en qué chocamos?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      '¿Cómo podemos acercarnos y construir una relación más profunda?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      '¿Qué hábitos podrían estar dañando mi relación sin que lo note?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      '¿Mi pareja y yo queremos el mismo tipo de futuro?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Últimamente las cosas se sienten distintas entre nosotros. ¿Cómo puedo reconectar con mi pareja?';

  @override
  String get conversationSuggestionLovePushPull =>
      'A veces estamos muy cerca y otras nos distanciamos. ¿Qué hay detrás de este vaivén?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      '¿Estamos preparados para vivir juntos?';

  @override
  String get conversationSuggestionLoveMarriage =>
      '¿Cuándo podría llegar el matrimonio a mi vida?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      '¿Qué puede enseñarme mi última relación sobre lo que necesito en el amor?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Aún me duele una ruptura. ¿Qué me ayudará a sanar?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      '¿Qué relaciones me hacen bien y cuáles me desgastan?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'A menudo me decepcionan los demás. ¿Son realistas mis expectativas?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      '¿Cómo me ven los demás cuando me conocen?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Me han invitado a una reunión. ¿Valdrá la pena ir?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      '¿Cómo puedo tratar temas de dinero con amigos sin dañar la amistad?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Necesito apoyo, pero me cuesta pedirlo. ¿Cómo puedo acercarme a los demás?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Mi familia tiene planes para mí que no encajan conmigo. ¿Cómo puedo hablarles de mi propio camino?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      '¿Cómo puedo hacer nuevas amistades con más facilidad?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      '¿Con qué tipo de personas tengo más afinidad en una amistad?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      '¿Cómo puedo cuidar mejor mis amistades con las personas que me importan?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Me distancié de un buen amigo tras una discusión. ¿Cómo podemos arreglar las cosas?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      '¿Cómo puedo mejorar la relación con mi familia?';

  @override
  String get conversationSuggestionSocialRelatives =>
      '¿Cómo puedo manejar las tensiones con familiares o con mi familia política?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      '¿Cómo puedo poner límites sin herir a las personas que quiero?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      '¿Por qué a veces siento soledad incluso cuando hay gente a mi alrededor?';

  @override
  String get conversationSuggestionSocialExpression =>
      '¿Cómo puedo expresar mis pensamientos y sentimientos con más claridad?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Alguien muestra interés en mí, pero no siento lo mismo. ¿Cómo puedo decírselo con tacto?';

  @override
  String get conversationSuggestionSocialCommunity =>
      '¿Es buen momento para unirme a una comunidad, un club o un grupo nuevo?';

  @override
  String get conversationSuggestionSocialReunion =>
      '¿Cuándo es buen momento para organizar una reunión familiar o un reencuentro con viejos amigos?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      '¿Cómo puedo aportar a las personas y a la comunidad que me rodean?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      '¿Qué puedo hacer este año para avanzar en mi carrera?';

  @override
  String get conversationSuggestionWorkRaise =>
      '¿Es buen momento para pedir un aumento de sueldo?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Mi trabajo ya no me ilusiona. ¿Qué tipo de trabajo me resultaría significativo?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'No sé si quedarme en mi trabajo o irme. ¿Qué debería valorar?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      '¿Cómo puedo facilitar mi próxima búsqueda de empleo?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      '¿Cómo puedo mejorar mi relación laboral con mi jefe?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Me han ofrecido un puesto de más responsabilidad, pero me preocupa cómo reaccionará mi equipo. ¿Cómo debería afrontarlo?';

  @override
  String get conversationSuggestionWorkLeadership =>
      '¿Qué tipo de líder soy por naturaleza y cómo puedo sacar lo mejor de mi equipo?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      '¿Cómo puedo conseguir que escuchen mis ideas en el trabajo?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      '¿Qué rumbo general tomará mi carrera este año?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      '¿Qué tipo de trabajo encaja con mis talentos naturales?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      '¿Tengo lo necesario para trabajar por mi cuenta?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Tengo una idea de negocio. ¿Es buen momento para ponerla en marcha?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      '¿Qué debería valorar antes de emprender con alguien que conozco?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Mi negocio pasa por una época floja. ¿Qué puede ayudarlo a recuperarse?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      '¿Volver a estudiar le daría a mi carrera el impulso que busco?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      '¿Cómo puedo estudiar de una manera que encaje con mi forma de pensar?';

  @override
  String get conversationSuggestionWorkExam =>
      'Tengo un examen importante pronto. ¿Cómo puedo mantener la calma y dar lo mejor de mí?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      '¿Qué pasos me ayudarían a sentir más seguridad económica?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'He ahorrado algo de dinero. ¿Cómo debería plantearme hacerlo crecer?';

  @override
  String get conversationComposeDescription =>
      'Comparte lo que tienes en mente. The Priest usará tu carta para darte contexto y orientación.';

  @override
  String get conversationComposePlaceholder => 'Escribe tu pregunta...';

  @override
  String get conversationComposeQuoteLabel => 'Preguntando a The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Quitar cita';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Cita: $quote';
  }

  @override
  String get conversationListErrorTitle =>
      'No se pudieron cargar las conversaciones.';

  @override
  String get conversationListErrorDescription =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get conversationListRetry => 'Intentar de nuevo';

  @override
  String get conversationComposeLocationUnavailable =>
      'No pudimos determinar tu ubicación actual. Activa el acceso a la ubicación e inténtalo de nuevo.';

  @override
  String get conversationDetailYourLabel => 'Tú';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest está leyendo';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Revisando tu carta para ofrecerte contexto y orientación';

  @override
  String get conversationWaitingReviewingShared =>
      'Mirando más de cerca lo que compartiste';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Explorando lo que te importa';

  @override
  String get conversationWaitingConnectingInformation =>
      'Relacionando la información que proporcionaste';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Considerando distintas perspectivas sobre tu pregunta';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Reuniendo los puntos clave';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Preparando una respuesta para ti';

  @override
  String get conversationWaitingReadingChart => 'Leyendo tu carta natal';

  @override
  String get conversationWaitingQuestionInChart =>
      'Observando tu pregunta en el contexto de tu carta';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Relacionando los elementos de tu carta natal';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Buscando conexiones relevantes en tu carta';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Explorando los temas destacados de tu carta natal';

  @override
  String get conversationWaitingChartAndInterest =>
      'Relacionando tu carta con lo que te importa';

  @override
  String get conversationWaitingChartPerspectives =>
      'Buscando más perspectivas en tu carta natal';

  @override
  String get conversationWaitingChartConsiderations =>
      'Explorando tu carta para encontrar aspectos que podrías considerar';

  @override
  String get conversationWaitingDistillingUseful =>
      'Identificando lo que puede serte útil';

  @override
  String get conversationWaitingConnectingContext =>
      'Relacionando perspectivas con tu situación';

  @override
  String get conversationWaitingClearExplanation =>
      'Buscando una explicación clara y cercana';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Reuniendo perspectivas y sugerencias para ti';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Considerando sugerencias acordes con lo que compartiste';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Organizando los puntos clave de tu respuesta';

  @override
  String get conversationDetailIncomplete => 'Respuesta incompleta';

  @override
  String get conversationDetailGenerationFailed =>
      'No se pudo generar la respuesta.';

  @override
  String get conversationDetailRetryGeneration => 'Preguntar de nuevo';

  @override
  String get conversationDetailReconnecting => 'Intentando reconectar...';

  @override
  String get conversationDetailOffline =>
      'Estás viendo mensajes guardados. Reconéctate para cargar la respuesta más reciente.';

  @override
  String get conversationDetailLoadingOlder => 'Cargando mensajes anteriores';

  @override
  String get conversationDetailRetryOlder => 'Intentar de nuevo';

  @override
  String get conversationDetailJumpToLatest => 'Ir al último mensaje';

  @override
  String get conversationDetailLoadErrorTitle =>
      'No se pudo cargar esta conversación.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get conversationDetailRetry => 'Intentar de nuevo';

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
  String get settingsAstrologySystemTitle => 'Sistema astrológico';

  @override
  String get settingsNotificationsTitle => 'Notificaciones';

  @override
  String get settingsNotificationsStatusChecking => 'Comprobando…';

  @override
  String get settingsNotificationsStatusEnabled => 'Activadas';

  @override
  String get settingsNotificationsStatusProvisional => 'Provisionales';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Sin configurar';

  @override
  String get settingsNotificationsStatusDisabled => 'Desactivadas';

  @override
  String get settingsNotificationsStatusUnavailable => 'No disponibles';

  @override
  String get westernDescription =>
      'Astrología sideral modernizada desde una perspectiva occidental. Se centra en la personalidad, la profundidad emocional, las relaciones y las interacciones planetarias';

  @override
  String get westernSystemName => 'Astrología sideral';

  @override
  String get vedicDescription =>
      'Astrología védica (Jyotish) centrada en los nakshatras, los dashas, los ciclos de vida y el momento en que aparecen temas importantes';

  @override
  String get settingsReadingVoiceTitle => 'Voz de lectura';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Narrador poético';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Elige el arquetipo que guiará tu interpretación cósmica';

  @override
  String get settingsReadingDepthTitle => 'Profundidad de lectura';

  @override
  String get settingsReadingDepthBalanced => 'Equilibrada';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Elige el nivel de detalle espiritual de tu mapa de vida';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN de seguridad del diario';

  @override
  String get settingsJournalSecurityPinCreate => 'Crear PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Cambiar PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'SUSCRIPCIÓN Y CARTERA';

  @override
  String get settingsCurrentSubscriptionTitle => 'Suscripción actual';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratis (activa)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (activa)';

  @override
  String get settingsRestorePurchasesTitle => 'Restaurar compras';

  @override
  String get settingsLegalsSectionTitle => 'INFORMACIÓN LEGAL';

  @override
  String get settingsTermsAndConditionsTitle => 'Términos y condiciones';

  @override
  String get settingsPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get settingsLogoutTitle => 'Cerrar sesión';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar cuenta';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageOptionEnglish => 'Inglés';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamita';

  @override
  String get somethingWentWrong => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get updateSuccess => 'Se actualizó correctamente.';

  @override
  String get logoutConfirmTitle => '¿Te vas por ahora?';

  @override
  String get logoutConfirmDescription =>
      'Puedes volver a iniciar sesión cuando quieras. Tu diario, tus lecturas y tu recorrido seguirán a salvo.';

  @override
  String get logoutConfirmStay => 'Quedarme';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmDescription =>
      'Tu cuenta se desactivará ahora y se eliminará de forma permanente dentro de 30 días. Inicia sesión antes de esa fecha y confirma la reactivación para cancelar la eliminación. Después de 30 días perderás:';

  @override
  String get deleteAccountJournalData =>
      'Todas tus entradas y notas del diario';

  @override
  String get deleteAccountAskHistory =>
      'Todo tu historial de consultas astrológicas';

  @override
  String get deleteAccountSubscriptionData => 'Los datos de suscripción';

  @override
  String get deleteAccountPermanently => 'Eliminar cuenta en 30 días';

  @override
  String get reactivateAccountTitle => '¿Reactivar tu cuenta?';

  @override
  String get reactivateAccountDescription =>
      'Tu cuenta está programada para eliminarse. Si continúas, se reactivará, se cancelará la solicitud de eliminación y se detendrá la cuenta atrás de 30 días. Tu diario y tus lecturas seguirán disponibles.';

  @override
  String get reactivateAccountConfirm => 'Reactivar e iniciar sesión';

  @override
  String get reactivateAccountCancel => 'Mantener la eliminación programada';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get deleteAccountSuccess =>
      'Tu cuenta está desactivada y se eliminará dentro de 30 días.';

  @override
  String get logoutSuccess => 'Cerraste sesión correctamente.';

  @override
  String get conversationLocationPermissionTitle =>
      'Permite la ubicación para preguntar a The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Tu ubicación ayuda a The Priest a orientarte según dónde estés. Tu pregunta y su descripción se guardan aquí y no se enviarán hasta que permitas el acceso a la ubicación.';

  @override
  String get conversationLocationPermissionAction => 'Permitir ubicación';

  @override
  String get conversationLocationSettingsDescription =>
      'El acceso a la ubicación está desactivado para Astara. Actívalo en Ajustes y vuelve para continuar. Tu pregunta y su descripción permanecerán aquí hasta que concedas el acceso.';

  @override
  String get onboardingLocationTitle => 'Antes de empezar';

  @override
  String get onboardingLocationDescription =>
      'Podemos pedirte tu ubicación de vez en cuando para mejorar la precisión de tus lecturas. Nunca compartiremos ni venderemos tu ubicación a terceros.';

  @override
  String get onboardingLocationAllow => 'Permitir';

  @override
  String get onboardingLocationSkip => 'Omitir por ahora';

  @override
  String get locationPermissionSettingsTitle =>
      'Activa el acceso a la ubicación';

  @override
  String get locationPermissionSettingsDescription =>
      'La ubicación está desactivada para Astara. Actívala en Ajustes para que tus lecturas tengan en cuenta dónde estás.';

  @override
  String get locationPermissionSettingsOpenAction => 'Abrir Ajustes';

  @override
  String get locationPermissionSettingsDismiss => 'Ahora no';

  @override
  String get notificationPermissionSettingsTitle => 'Activa las notificaciones';

  @override
  String get notificationPermissionSettingsDescription =>
      'Las notificaciones están desactivadas para Astara. Actívalas en Ajustes para estar al día.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Abrir Ajustes';

  @override
  String get rectificationScreenTitle =>
      'Rectificación de la hora de nacimiento';

  @override
  String get rectificationIntroParagraph1 =>
      'Una hora de nacimiento precisa ayuda a mejorar la exactitud de tu carta natal y tu mapa de vida.';

  @override
  String get rectificationIntroParagraph2 =>
      'Nuestra IA compara acontecimientos importantes de tu pasado para estimar la hora de nacimiento que mejor encaja con la información disponible.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Tu primera rectificación es totalmente gratuita.';

  @override
  String get rectificationIntroStartButton => 'Empezar';

  @override
  String get rectificationScreeningStepLabel => 'PASO 1/2: EVALUACIÓN';

  @override
  String get rectificationScreeningTitle => '¿Sabes tu hora de nacimiento?';

  @override
  String get rectificationScreeningSubtitle =>
      'Esta información ayuda a la IA a orientar el análisis.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Solo conozco una franja horaria';

  @override
  String get rectificationScreeningRangeFromLabel => 'Desde';

  @override
  String get rectificationScreeningRangeToLabel => 'Hasta';

  @override
  String get rectificationScreeningRangeError =>
      'La franja debe ser mayor que 0 y no superar las 4 horas.';

  @override
  String get rectificationScreeningNoteAdd => 'Añadir nota';

  @override
  String get rectificationScreeningNoteHide => 'Ocultar nota';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Por ejemplo: Mi madre dice que nací a la hora de comer, aproximadamente entre las 11 y las 13 h.';

  @override
  String get rectificationScreeningContinueButton => 'Continuar';

  @override
  String get rectificationQaStepLabel => 'PASO 2/2: INFORMACIÓN';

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
  String get rectificationQaPriestSubtitle => 'Analizando tu carta natal';

  @override
  String get rectificationQaComposerPlaceholder => 'Escribe tu respuesta...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest está leyendo tu carta';

  @override
  String get rectificationQaQuotaExhausted =>
      'Ya usaste tu rectificación de este mes. Vuelve el próximo mes para ajustar tu hora de nacimiento de nuevo.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Ya usaste la rectificación gratuita de esta cuenta. Pásate a Pro para ajustar tu hora de nacimiento de nuevo.';

  @override
  String get rectificationQaResultLabel => 'Resultado preliminar';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendente / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Aplicar';

  @override
  String get rectificationQaResultSkipButton => 'Omitir';

  @override
  String get rectificationApplySheetTimeLabel =>
      'Hora de nacimiento seleccionada';

  @override
  String get rectificationApplySheetWarning =>
      'Puedes cambiar la hora seleccionada durante 2 días. Después, tu carta quedará bloqueada y tendrás que iniciar una nueva rectificación para ajustarla.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 días';

  @override
  String get rectificationApplySheetConfirmButton => 'Confirmar y aplicar';

  @override
  String get rectificationApplySheetBackButton => 'Volver';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 ¡Mapa de vida desbloqueado! Tienes 2 días para cambiar a otra opción gratis.';

  @override
  String get rectificationSwapCountdownLabel => 'Tiempo restante para editar';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days d';
  }

  @override
  String get rectificationSwapExplanation =>
      'Aún estás dentro del plazo de 2 días para cambiar gratis. Si quieres ajustar más la hora, elige otra opción:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% de confianza';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Aplicar nueva opción';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      '¿O prefieres empezar de nuevo?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Rectificar de nuevo';

  @override
  String get currentSubscriptionTitle => 'Tu suscripción';

  @override
  String get currentSubscriptionSubtitle =>
      'Gestiona tu plan y consulta qué incluye';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro mensual';

  @override
  String get currentSubscriptionPlanYearly => 'Pro anual';

  @override
  String get currentSubscriptionStatusActive => 'ACTIVA';

  @override
  String get currentSubscriptionStatusGracePeriod => 'PERÍODO DE GRACIA';

  @override
  String get currentSubscriptionStatusBillingRetry => 'REINTENTO DE COBRO';

  @override
  String get currentSubscriptionStatusExpired => 'CADUCADA';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Próxima renovación: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Caduca el: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ mes';

  @override
  String get currentSubscriptionPerYear => '/ año';

  @override
  String get currentSubscriptionThanks =>
      'Tu acceso Pro está activo. Gracias por formar parte de Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'FUNCIONES PRO INCLUIDAS';

  @override
  String get currentSubscriptionPurchased =>
      'Tienes Pro. Todas las funciones premium están desbloqueadas.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Lecturas de audio Jyotishi ilimitadas';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Lecturas detalladas de tu carta natal';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Asistencia y orientación astrológica prioritarias';

  @override
  String get vedicProAdFreeEnvironment => 'Experiencia sin anuncios';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Copia cifrada del diario sin conexión y sincronización';

  @override
  String get journalSignInToReset => 'Iniciar sesión para restablecer';

  @override
  String get journalResetSuccessTitle => 'Tu PIN se ha restablecido';

  @override
  String get journalResetSuccessDescription =>
      'Tu PIN nuevo está listo. Ya puedes usarlo para abrir tu diario.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'El PIN de tu diario se ha actualizado. Usa el PIN nuevo la próxima vez que lo desbloquees.';

  @override
  String get journalBackToSettings => 'Volver a Ajustes';

  @override
  String get userNotAuthenticated => 'Usuario no autenticado';

  @override
  String get commonSendFailedRetry => 'No se pudo enviar. Reintentar';

  @override
  String get commonSending => 'Enviando';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Recupera tu acceso cósmico';

  @override
  String get recoverCosmicAccessDescription =>
      '¿Ya compraste Pro con esta cuenta de App Store o en otro dispositivo? Toca abajo para restaurar y verificar tus compras.';

  @override
  String get synastryWindowOneYear => 'Próximos 12 meses';

  @override
  String get synastryWindowThreeYears => '± 3 años';

  @override
  String get synastryWindowSevenYears => 'Próximos 7 años';

  @override
  String get synastryEmptyProfiles =>
      'Añade a otra persona para descubrir su compatibilidad.';

  @override
  String get synastryAddProfile => 'Añadir persona';

  @override
  String get synastryIntentLabel => 'Tipo de relación';

  @override
  String get synastryIntentLove => 'Amor';

  @override
  String get synastryIntentFriendship => 'Amistad';

  @override
  String get synastryIntentPartnership => 'Colaboración';

  @override
  String get synastrySubmit => 'Explorar compatibilidad';

  @override
  String synastryRemaining(int count) {
    return 'Lecturas restantes: $count';
  }

  @override
  String get synastryScreenTitle => 'Compatibilidad de cartas';

  @override
  String get synastryScreenSubtitle =>
      'Compara dos cartas natales con los principios de Kundli Milan para explorar sus patrones de compatibilidad.';

  @override
  String get synastryOwnChartLabel => 'Tu carta';

  @override
  String get synastryPartnerChartLabel => 'Su carta';

  @override
  String get synastryAddChartAction => 'Añadir';

  @override
  String get synastryFeatureCompatibilityPoints => 'Puntos de compatibilidad';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Conjunciones planetarias';

  @override
  String get synastryFeatureKarmicBonding =>
      'Indicadores de vínculo espiritual y kármico';

  @override
  String get synastryFeatureSealedRemedies =>
      'Remedios astrológicos sellados de The Priest';

  @override
  String get synastryHistoryTitle => 'Personas que has consultado';

  @override
  String synastryProfileCapFree(int count) {
    return 'Alcanzaste el límite de $count perfiles del plan Gratis.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Pasar a Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Alcanzaste el límite de $count perfiles del plan Pro.';
  }

  @override
  String get synastryReadingPendingLabel => 'Cargando';

  @override
  String get synastryBirthDateHint => 'DD / MM / AAAA';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Período de lectura';

  @override
  String get synastrySheetTitle => 'Añade una persona nueva';

  @override
  String get synastrySheetSubtitle =>
      'Introduce los datos de nacimiento con precisión para calcular la compatibilidad Ashtakoota.';

  @override
  String get synastryBirthDateLabel => 'Fecha de nacimiento';

  @override
  String get synastryBirthTimeLabel => 'Hora de nacimiento';

  @override
  String get synastrySaveProfile => 'Guardar persona';

  @override
  String get synastryPendingTitle => 'Analizando la compatibilidad...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest está leyendo y relacionando los detalles para preparar una lectura personal. ¡Puede tardar unos minutos!';

  @override
  String get synastryPendingPreparationTitle => 'Reuniendo los detalles';

  @override
  String get synastryPendingPreparationDescription =>
      'Comparando sus datos de compatibilidad';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Organizando los datos de ambos';

  @override
  String get synastryPendingPreparationDescription3 => 'Uniendo ambas cartas';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Preparando los datos para tu lectura';

  @override
  String get synastryPendingNarrativeTitle => 'Leyendo su compatibilidad';

  @override
  String get synastryPendingNarrativeDescription =>
      'Relacionando los elementos de tu lectura';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Explorando sus puntos de conexión';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Observando semejanzas y diferencias';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Considerando cómo se relacionan';

  @override
  String get synastryPendingFinalizationTitle => 'Terminando';

  @override
  String get synastryPendingFinalizationDescription =>
      'Tu resultado se guardará en Notificaciones';

  @override
  String get synastryPendingLeaveHint =>
      'Puedes salir de esta página y volver más tarde.';

  @override
  String get welcomeToPro => 'Te damos la bienvenida a Astara Pro';

  @override
  String get synastryViewLabel => 'Ver sinastría';

  @override
  String get lifeAspectUnlockReadingButton => 'Desbloquear la lectura completa';

  @override
  String get synastryLockedUnlockButton => 'Desbloquear la carta completa';

  @override
  String get synastryLettersScreenTitle => 'Cartas';

  @override
  String get synastryLettersEmpty =>
      'Aún no hay cartas de compatibilidad. Explora Sinastría para crear una.';

  @override
  String get synastryLettersErrorTitle => 'No se pudieron cargar tus cartas.';

  @override
  String get synastryLettersErrorDescription =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get synastryLettersRetry => 'Intentar de nuevo';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Carta de compatibilidad: $intent con $name';
  }

  @override
  String get synastryLetterStateSealed => 'Sellada';

  @override
  String get synastryLetterStateOpened => 'Abierta';

  @override
  String get synastryLetterStateLocked =>
      'Tu acceso ha caducado. Reactiva un plan para desbloquear esta carta.';

  @override
  String get synastryResultScreenTitle => 'Resultado de sinastría';

  @override
  String get synastryResultSealedTitle => 'Toca para abrir tu lectura';

  @override
  String get synastryResultSealedSubtitle =>
      'Descubre qué revelan las estrellas sobre su conexión.';

  @override
  String get synastryResultOpenErrorTitle => 'No se pudo abrir esta carta.';

  @override
  String get synastryReadingScreenTitle => 'Carta de compatibilidad sellada';

  @override
  String get synastryReadingTabOverview => 'Resumen';

  @override
  String get synastryReadingTabScore => 'Puntuación de compatibilidad';

  @override
  String get synastryReadingHighlightsHeading =>
      'Lo más destacado de la lectura';

  @override
  String get synastryReadingKootaHeading =>
      'Detalles de Ashta Koota (8 kootas)';

  @override
  String get synastryReadingLockedTitle => 'Esta carta está bloqueada';

  @override
  String get synastryReadingLockedDescription =>
      'Renueva o reactiva una suscripción que dé acceso a esta carta de compatibilidad para volver a leerla.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Conjunciones cercanas';

  @override
  String get synastryReadingOverviewLabel => 'Resumen astrológico de sinastría';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Tu ascendente está en $signA\nEl ascendente de $partnerName está en $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Relación entre el regente de tu ascendente y el de $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Mismo regente';

  @override
  String get synastryLordRelationshipFriend => 'Regentes amigos';

  @override
  String get synastryLordRelationshipEnemy => 'Regentes enemigos';

  @override
  String get synastryLordRelationshipNeutral => 'Regentes neutros';

  @override
  String get synastryReadingLagnaSameSign => 'Mismo signo ascendente';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Recorrido de las mansiones lunares';

  @override
  String get synastryDashaTagSupportive => 'Favorable';

  @override
  String get synastryDashaTagNeutral => 'Neutro';

  @override
  String get synastryDashaTagCaution => 'Cautela';

  @override
  String get synastryDashaJourneyThisYear =>
      'El camino de su relación este año';

  @override
  String get synastryDashaLevelMajor => 'Mayor';

  @override
  String get synastryDashaLevelSub => 'Subperíodo';

  @override
  String get synastryDashaLevelSubSub => 'Sub-subperíodo';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Excepcionalmente fuerte';

  @override
  String get synastryConjunctionStrengthStrong => 'Atracción fuerte';

  @override
  String get synastryConjunctionStrengthModerate => 'Influencia constante';

  @override
  String get synastrySubmissionSuccess => 'Perfil creado correctamente';

  @override
  String get synastryKootaSocialArchetype => 'Arquetipo social';

  @override
  String get synastryKootaMutualAttractionType => 'Tipo de atracción mutua';

  @override
  String get synastryKootaLunarFortuneCycle => 'Ciclo lunar de fortuna';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Tipo de compatibilidad instintiva';

  @override
  String get synastryKootaMentalRapport => 'Afinidad mental';

  @override
  String get synastryKootaTemperamentGroup => 'Grupo de temperamento';

  @override
  String get synastryKootaMoonSignHarmony => 'Armonía de signos lunares';

  @override
  String get synastryKootaElementalChannel => 'Canal elemental';

  @override
  String get synastryKootaUnknown => 'Factor de compatibilidad';

  @override
  String get contentReadingLoadFailedTitle => 'No se pudo cargar tu lectura';

  @override
  String get contentReadingLoadFailedDescription =>
      'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get calendarPersonalPhases => 'Fases personales';

  @override
  String get calendarPersonalIntervals => 'Intervalos personales originales';

  @override
  String get calendarMuhurtaWindows => 'Horas según el propósito';

  @override
  String calendarQuoteOmittedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omitieron $count franjas horarias de la cita.',
      one: 'Se omitió 1 franja horaria de la cita.',
    );
    return '$_temp0';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omitieron $count intervalos de la cita.',
      one: 'Se omitió 1 intervalo de la cita.',
    );
    return '$_temp0';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      '¿Continuar sin tu hora de nacimiento?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Puedes continuar ahora. Más adelante, encuentra y aplica tu hora de nacimiento en Ciclos para desbloquear tu Mapa de Vida.';

  @override
  String get onboardingUnknownTimeAgree => 'Aceptar';

  @override
  String get onboardingChooseLanguage => 'Elige tu idioma';

  @override
  String get chartFindBirthTimeAction => 'Encontrar hora de nacimiento';

  @override
  String get nakshatraAshwini => 'Ashwini (Sanación & Renovación)';

  @override
  String get nakshatraBharani => 'Bharani (Sostén & Transformación)';

  @override
  String get nakshatraKrittika => 'Krittika (Corte & Purificación)';

  @override
  String get nakshatraRohini => 'Rohini (Crecimiento & Fertilidad)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Búsqueda & Descubrimiento)';

  @override
  String get nakshatraArdra => 'Ardra (Tormenta & Transformación)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Renovación & Retorno)';

  @override
  String get nakshatraPushya => 'Pushya (Nutrición & Crecimiento)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Abrazo & Vínculo)';

  @override
  String get nakshatraMagha => 'Magha (Realeza & Linaje)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Placer & Creatividad)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Alianza & Compromiso)';

  @override
  String get nakshatraHasta => 'Hasta (Habilidad & Artesanía)';

  @override
  String get nakshatraChitra => 'Chitra (Belleza & Brillo)';

  @override
  String get nakshatraSwati => 'Swati (Independencia & Libertad)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambición & Logro)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Amistad & Devoción)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Liderazgo & Autoridad)';

  @override
  String get nakshatraMula => 'Mula (Raíces & Orígenes)';

  @override
  String get nakshatraPurvaAshadha =>
      'Purva Ashadha (Determinación & Victoria)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Resistencia & Triunfo)';

  @override
  String get nakshatraShravana => 'Shravana (Escucha & Aprendizaje)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Riqueza & Ritmo)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Sanación & Misterio)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Profundidad & Sabiduría)';

  @override
  String get nakshatraRevati => 'Revati (Prosperidad & Protección)';

  @override
  String get adsMeasurementTitle => 'Medición de anuncios';

  @override
  String get adsMeasurementDescription =>
      'Permite que Astara comparta eventos de instalación, prueba y compra con Google, Meta y TikTok para medir anuncios. Tu elección no afecta al acceso a la aplicación y puedes cambiarla en Perfil.';

  @override
  String get adsMeasurementAllow => 'Permitir la medición';

  @override
  String get adsMeasurementDecline => 'No permitir';
}
