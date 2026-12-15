// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Início';

  @override
  String get homeViewPaywall => 'Ver planos';

  @override
  String homeGreeting(String name) {
    return 'Olá, $name!';
  }

  @override
  String get homeGreetingFallback => 'Olá!';

  @override
  String get homeUpcomingPlay => 'Reproduzir';

  @override
  String get homeUpcomingTitle => 'Próximo evento';

  @override
  String get homeChatWithPriest => 'Converse com The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Não há trânsitos importantes nos próximos 3 meses.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Não foi possível carregar os seus próximos trânsitos. Tente novamente.';

  @override
  String get homeTransitOrbitLabel => 'Linha do tempo dos trânsitos';

  @override
  String get homeTransitOrbitToday => 'Agora';

  @override
  String get homeTransitOrbitTimingPast => 'Passado';

  @override
  String get homeTransitOrbitTimingOngoing => 'Em curso';

  @override
  String get homeTransitOrbitTimingFuture => 'Futuro';

  @override
  String get homeTransitOrbitViewDetail => 'Ver detalhes';

  @override
  String get homeTransitOrbitAsk => 'Perguntar sobre este trânsito';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Casa $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'ENTRADA';

  @override
  String get homeTransitMilestoneExact => 'EXATO';

  @override
  String get homeTransitMilestoneExit => 'SAÍDA';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Mapa védico',
      'other': 'Mapa de astrologia sideral',
    });
    return 'Ligação com o mapa · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'aspecto',
      'ingress': 'evento',
      'event': 'evento',
      'other': '$source',
    });
    return '$planet em $sign, com ligação à casa $house por meio de $_temp0.';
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
      other: 'rege as casas $houses',
      one: 'rege a casa $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'posição natal: casa $house';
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
      'direct': 'direta',
      'indirect': 'indireta',
      'other': 'com o mapa',
    });
    return 'Ligação $_temp0 por meio de $lord ($tier), enquanto $planet transita por $sign, na casa $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Casa $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Período';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Por que isto é relevante para si';

  @override
  String get copy => 'Copiar';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ativo nos próximos $count dias',
      one: 'Ativo no próximo dia',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Ativo às $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Perguntar a The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet em $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet passou de $fromSign para $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet entrou em $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet iniciou o movimento retrógrado em $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet retomou o movimento direto em $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet está em $sign e passa por uma nova fase do trânsito.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet está atualmente em $sign, trazendo os temas de $focus para o contexto deste signo.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet passou de $fromPosition para $toPosition, marcando a passagem do trânsito de um contexto para outro.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet transita agora por $nakshatra. Esta posição acrescenta uma nova dimensão à forma como os temas de $focus se expressam.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra é regido por $ruler, por isso a influência de $ruler acrescenta uma nova dimensão ao trânsito de $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet está no Pada $division de $nakshatra, especificando a forma como esta influência se expressa dentro do nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet passou do nakshatra $fromNakshatra para $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet entrou no nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet passou de $fromNakshatra para $toNakshatra em $sign. O trânsito continua no mesmo signo, mas os temas de $focus assumem agora o tom de $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet está agora em $toNakshatra, dentro de $sign. Os temas de $focus expressam-se, assim, através do tom deste nakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra é regido por $ruler, por isso a influência de $ruler acrescenta uma nova dimensão à forma como este trânsito se expressa.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet está agora no Pada $pada de $toNakshatra, especificando a forma como a influência deste nakshatra se expressa.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet passou do Pada $fromPada para o Pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet entrou no Pada $toPada de $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet mudou de Pada dentro de $nakshatra.';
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
    return '$planet passou do Pada $fromPada para o Pada $toPada de $nakshatra, em $sign. É uma mudança mais subtil dentro do mesmo nakshatra, que altera a forma como os temas de $focus se expressam.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet está agora num novo Pada de $nakshatra, em $sign. Esta posição especifica a forma como os temas de $focus se expressam, sem mudar de nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Use esta mudança como ponto de reflexão sobre os temas que este planeta está a destacar.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign projeta o seu Drishti da casa $house sobre $aspected em $aspectedSign. Esta projeção coloca os temas de $aspecting em relação direta com os temas de $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Ativo nas próximas ${count}h';
  }

  @override
  String get transitDetailClose => 'Fechar detalhes do trânsito';

  @override
  String get transitDetailWesternNorthNode => 'Nodo Norte';

  @override
  String get transitDetailWesternSouthNode => 'Nodo Sul';

  @override
  String get transitDetailFocusSun =>
      'propósito, vitalidade e expressão pessoal';

  @override
  String get transitDetailFocusMoon => 'emoções, segurança e formas de reagir';

  @override
  String get transitDetailFocusMercury =>
      'pensamento, comunicação e processamento de informação';

  @override
  String get transitDetailFocusVenus => 'relações, harmonia e valores pessoais';

  @override
  String get transitDetailFocusMars => 'motivação, ação e uso da energia';

  @override
  String get transitDetailFocusJupiter =>
      'crescimento, crenças e procura de sentido';

  @override
  String get transitDetailFocusSaturn =>
      'responsabilidade, limites e o que precisa de ser construído com cuidado';

  @override
  String get transitDetailFocusRahu =>
      'ambição, atenção e experiências que despertam atração';

  @override
  String get transitDetailFocusKetu =>
      'libertação, desapego e o que se tornou familiar';

  @override
  String get transitDetailFocusUranus =>
      'mudança, liberdade e necessidade de fazer as coisas de outra forma';

  @override
  String get transitDetailFocusNeptune =>
      'intuição, ideais e o que ainda não está totalmente claro';

  @override
  String get transitDetailFocusPluto =>
      'transformação, poder e mudanças profundas';

  @override
  String get transitDetailFocusUnknown =>
      'os temas que este planeta está a destacar';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet continua a transitar por $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet entrou em $sign, trazendo os temas de $focus para um novo contexto.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet entrou em $sign, abrindo um novo contexto para os temas de $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet iniciou o movimento retrógrado em $sign, trazendo os temas de $focus para uma revisão mais atenta.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet iniciou o movimento retrógrado em $sign, voltando a destacar os temas de $focus para uma revisão mais atenta.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet retomou o movimento direto em $sign, marcando uma nova fase para os temas de $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet retomou o movimento direto em $sign, levando os temas de $focus para uma nova fase.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet continua a transitar por $sign. Os temas de $focus permanecem no contexto do mesmo signo, enquanto a ênfase do trânsito muda.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Há algo neste tema que valha a pena rever com mais atenção neste momento?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Há algo neste tema que agora pareça pronto para avançar?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Nota alguma mudança subtil dentro do mesmo tema geral?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Observe como a ênfase muda à medida que o planeta entra num novo nakshatra.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Que pequeno detalhe deste tema merece um pouco mais de atenção?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Observe como os temas de $focus podem estar a manifestar-se de outra forma nesta fase.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign estabelece uma ligação com $aspected em $aspectedSign. Os temas de crescimento, crença e sentido de $aspecting encontram as emoções e reações interiores representadas por $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign projeta o seu nono Drishti sobre $aspected em $aspectedSign. Os temas de crescimento, crença e sentido de $aspecting dirigem-se às emoções e reações interiores representadas por $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Os temas de $castingFocus interagem com os temas de $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Uma perspetiva mais ampla poderia ajudar a compreender melhor o que está a sentir?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign reúnem as suas influências. Esta ligação torna os temas dos dois planetas mais presentes ao mesmo tempo.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign formam uma ligação favorável. Os temas dos dois planetas tendem a cooperar e a abrir espaço para avanços construtivos.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign formam uma ligação mais tensa. As diferenças entre os temas dos dois planetas tornam-se mais claras e podem pedir uma resposta mais ativa.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign formam uma ligação harmoniosa. Os temas dos dois planetas tendem a apoiar-se de forma mais natural.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign colocam duas influências em lados opostos. Esta ligação destaca a necessidade de ver ambos os lados com clareza e encontrar equilíbrio entre os seus temas.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign e $aspected em $aspectedSign formam uma ligação que não se ajusta facilmente. Os temas dos dois planetas podem precisar de ajustes para funcionar melhor em conjunto.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting em $aspectingSign tem uma ligação com $aspected em $aspectedSign. Esta relação destaca os temas dos dois planetas ao mesmo tempo.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'À medida que a influência de $aspecting chega a $aspected, que tema parece mais presente neste momento?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'À medida que os temas de $aspecting e $aspected se destacam em conjunto, o que merece mais atenção?';
  }

  @override
  String get transitDetailReadingLabel => 'O que este trânsito significa';

  @override
  String get transitDetailGuidanceLabel => 'Uma sugestão gentil';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Ativo nos próximos ${count}min';
  }

  @override
  String get homeTransitTimingEnded => 'Terminou agora';

  @override
  String get astrologyPlanetSun => 'Sol';

  @override
  String get astrologyPlanetMoon => 'Lua';

  @override
  String get astrologyPlanetMercury => 'Mercúrio';

  @override
  String get astrologyPlanetVenus => 'Vénus';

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
  String get astrologyPlanetPluto => 'Plutão';

  @override
  String get astrologyPlanetUnknown => 'Um astro';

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
  String get vedicZodiacSignUnknown => 'seu Rashi';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensidade & Transformação)';

  @override
  String get zodiacSignAries => 'Carneiro';

  @override
  String get zodiacSignTaurus => 'Touro';

  @override
  String get zodiacSignGemini => 'Gémeos';

  @override
  String get zodiacSignCancer => 'Caranguejo';

  @override
  String get zodiacSignLeo => 'Leão';

  @override
  String get zodiacSignVirgo => 'Virgem';

  @override
  String get zodiacSignLibra => 'Balança';

  @override
  String get zodiacSignScorpio => 'Escorpião';

  @override
  String get zodiacSignSagittarius => 'Sagitário';

  @override
  String get zodiacSignCapricorn => 'Capricórnio';

  @override
  String get zodiacSignAquarius => 'Aquário';

  @override
  String get zodiacSignPisces => 'Peixes';

  @override
  String get zodiacSignUnknown => 'seu signo';

  @override
  String get homeRectificationCtaTitle => 'Retificação';

  @override
  String get homeRectificationCtaSubtitle =>
      'Atualize a sua hora de nascimento';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Sem retificações disponíveis este mês';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Já usou a sua retificação deste mês. Pode voltar a ajustar a sua hora de nascimento às $time de $date.';
  }

  @override
  String get notificationScreenTitle => 'Resposta selada';

  @override
  String get notificationScreenEmpty => 'Ainda não há respostas seladas';

  @override
  String get notificationNew => 'Nova';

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
    return '$count meses';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count anos';
  }

  @override
  String get notificationDetailBannerLabel => 'Detalhes da notificação';

  @override
  String get notificationDetailClose => 'Fechar';

  @override
  String routeNotFound(String route) {
    return 'Não encontrado: $route';
  }

  @override
  String get lifeMap => 'Mapa da Vida';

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
  String get chartCyclesUnavailable =>
      'Ainda não há dados sobre os ciclos de vida.';

  @override
  String get chartCycleLevelUnavailable =>
      'Não há dados disponíveis para este nível do ciclo.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Restam $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Começa dentro de $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Perguntar a The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Pergunte sobre este ciclo de vida e receba orientação de The Priest.';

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
      'vedic': '$planet $level',
      'other': '$planet $level',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return 'Como me afeta $period, de $dateRange?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Como me afeta $period, de $dateRange, dentro de $majorPeriod?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Como me afeta $period, de $dateRange, dentro de $subPeriod, em $majorPeriod?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count dias',
      one: 'Resta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Começa dentro de $count dias',
      one: 'Começa dentro de 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Terminou';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Decorrido: $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Restante: $percent%';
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
    return 'Nakshatra: $name (Pada $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Mansão lunar: $name (Quarto $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'Ainda não há posições planetárias disponíveis.';

  @override
  String get lifeMapChartEmpty => 'Ainda não há detalhes do mapa disponíveis.';

  @override
  String get lifeMapChartFailure =>
      'Não foi possível carregar os detalhes do seu mapa.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Não foi possível carregar esta explicação. Tente novamente.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'A SUA PRIMEIRA CASA',
      '2': 'A SUA SEGUNDA CASA',
      '3': 'A SUA TERCEIRA CASA',
      '4': 'A SUA QUARTA CASA',
      '5': 'A SUA QUINTA CASA',
      '6': 'A SUA SEXTA CASA',
      '7': 'A SUA SÉTIMA CASA',
      '8': 'A SUA OITAVA CASA',
      '9': 'A SUA NONA CASA',
      '10': 'A SUA DÉCIMA CASA',
      '11': 'A SUA DÉCIMA PRIMEIRA CASA',
      '12': 'A SUA DÉCIMA SEGUNDA CASA',
      'other': 'A SUA CASA',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Signo do zodíaco';

  @override
  String get houseDetailPlanets => 'Planetas nesta casa';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Pergunte sobre $house no seu mapa e receba orientação de The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identidade · Aparência · Caminho de vida',
      '2': 'Valores · Recursos · Segurança',
      '3': 'Comunicação · Aprendizagem · Ligações',
      '4': 'Raízes · Lar · Pertença',
      '5': 'Criatividade · Romance · Alegria',
      '6': 'Rotinas · Trabalho · Bem-estar',
      '7': 'Parcerias · Cooperação · Compromisso',
      '8': 'Transformação · Intimidade · Recursos partilhados',
      '9': 'Crenças · Exploração · Estudos superiores',
      '10': 'Direção · Carreira · Responsabilidade',
      '11': 'Amizades · Comunidade · Aspirações',
      '12': 'Vida interior · Solitude · Desapego',
      'other': 'O seu mapa natal pessoal',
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
      'populated': 'com os planetas $planets',
      'empty': 'sem planetas residentes',
      'other': 'sem dados planetários disponíveis',
    });
    return 'O que destaca $house em $sign, $_temp0, no meu mapa natal?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Não há planetas nesta casa.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Ainda não há dados planetários disponíveis para esta casa.';

  @override
  String get houseDetailUnknownHouse => 'Detalhes da casa';

  @override
  String get houseDetailDirect => 'Direto';

  @override
  String get houseDetailRetrograde => 'Retrógrado';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identidade e a forma como\nse apresenta ao mundo',
      '2': 'Valores e os recursos que constrói',
      '3': 'Comunicação e ligações do dia a dia',
      '4': 'Raízes e o seu lar interior',
      '5': 'Criatividade e o que lhe traz alegria',
      '6': 'Ritmos diários e cuidados pessoais',
      '7': 'Parcerias e ligações significativas',
      '8': 'Transformação e o que está por trás das aparências',
      '9': 'Crenças e expansão de horizontes',
      '10': 'Direção e o seu lugar no mundo',
      '11': 'Comunidade e esperanças para o futuro',
      '12': 'Vida interior e desapego',
      'other': 'Um olhar mais atento ao seu mapa natal',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'A primeira casa explora a identidade, a presença e a forma como começa. Convida a observar como se expressa e aborda novas experiências.',
      '2':
          'A segunda casa trata dos recursos pessoais, dos valores e da sensação de segurança. Oferece uma forma de refletir sobre o que constrói, conserva e considera valioso.',
      '3':
          'A terceira casa relaciona-se com a aprendizagem, a comunicação e as ligações próximas. Destaca a forma como troca ideias e encontra a sua voz no dia a dia.',
      '4':
          'A quarta casa trata do lar, das raízes e das bases emocionais. Convida a refletir sobre a pertença e o espaço privado onde encontra apoio.',
      '5':
          'A quinta casa explora a criatividade, o afeto e o prazer. Oferece uma perspetiva sobre como se expressa, se diverte e se liga ao que tem significado.',
      '6':
          'A sexta casa trata das rotinas diárias, do trabalho e dos cuidados. Convida a observar como pequenos hábitos apoiam o seu bem-estar e as suas responsabilidades.',
      '7':
          'A sétima casa explora as parcerias próximas e a cooperação. Destaca a forma como se relaciona, faz acordos e equilibra diferentes necessidades.',
      '8':
          'A oitava casa trata de mudanças profundas, recursos partilhados e do que está oculto. Oferece espaço para refletir sobre confiança, intimidade e crescimento durante as transições.',
      '9':
          'A nona casa explora crenças, estudos superiores e horizontes mais amplos. Convida a considerar como a experiência molda a sua visão e o seu sentido de significado.',
      '10':
          'A décima casa trata de direção, responsabilidade e vida pública. Oferece uma perspetiva sobre o que tem para contribuir e o caminho que escolhe desenvolver ao longo do tempo.',
      '11':
          'A décima primeira casa explora amizades, comunidade e aspirações partilhadas. Convida a refletir sobre as pessoas e esperanças que o ligam a um mundo mais amplo.',
      '12':
          'A décima segunda casa trata da solitude, da vida interior e do desapego. Oferece um espaço tranquilo para refletir sobre descanso, sentimentos por resolver e padrões inconscientes.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Este signo traz temas de iniciativa, coragem e expressão direta. Nesta casa, convida a refletir sobre como começa e age em relação ao que importa.',
      'taurus':
          'Este signo traz temas de estabilidade, paciência e valores concretos. Nesta casa, convida a refletir sobre o que lhe dá uma base firme.',
      'gemini':
          'Este signo traz temas de curiosidade, troca e adaptação. Nesta casa, convida a refletir sobre as ideias e conversas que explora.',
      'cancer':
          'Este signo traz temas de cuidado, pertença e memória emocional. Nesta casa, convida a refletir sobre como cria segurança e ligação.',
      'leo':
          'Este signo traz temas de criatividade, afeto e expressão pessoal. Nesta casa, convida a refletir sobre o que partilha com confiança e de coração.',
      'virgo':
          'Este signo traz temas de discernimento, cuidados práticos e aperfeiçoamento. Nesta casa, convida a refletir sobre os detalhes e hábitos que lhe dão apoio.',
      'libra':
          'Este signo traz temas de equilíbrio, cooperação e justiça. Nesta casa, convida a refletir sobre como abre espaço a diferentes perspetivas.',
      'scorpio':
          'Este signo traz temas de profundidade, confiança e transformação. Nesta casa, convida a refletir sobre o que está pronto para compreender com mais honestidade.',
      'sagittarius':
          'Este signo traz temas de exploração, crença e uma perspetiva mais ampla. Nesta casa, convida a refletir sobre o que ajuda a crescer para além dos limites conhecidos.',
      'capricorn':
          'Este signo traz temas de responsabilidade, estrutura e crescimento paciente. Nesta casa, convida a refletir sobre como constrói bases duradouras sem perder de vista as suas necessidades.',
      'aquarius':
          'Este signo traz temas de independência, comunidade e novas perspetivas. Nesta casa, convida a refletir sobre como a sua individualidade se liga a um todo maior.',
      'pisces':
          'Este signo traz temas de imaginação, sensibilidade e compaixão. Nesta casa, convida a refletir sobre como escuta sentimentos subtis, mantendo limites saudáveis.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalidade • Identidade • Propósito',
      'moon': 'Emoções • Instinto • Cuidado',
      'mercury': 'Mente • Comunicação • Aprendizagem',
      'venus': 'Harmonia • Amor • Valores',
      'mars': 'Motivação • Coragem • Ação',
      'jupiter': 'Crescimento • Sabedoria • Abundância',
      'saturn': 'Disciplina • Estrutura • Responsabilidade',
      'rahu': 'Desejo • Ambição • Novos caminhos',
      'ketu': 'Desapego • Compreensão • Lições do passado',
      'uranus': 'Mudança • Originalidade • Despertar',
      'neptune': 'Imaginação • Intuição • Sonhos',
      'pluto': 'Transformação • Poder • Renascimento',
      'other': 'O seu mapa natal pessoal',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Sobre $planet';
  }

  @override
  String get planetDetailPlacements => 'A sua posição';

  @override
  String get planetDetailSign => 'Signo do zodíaco';

  @override
  String get planetDetailDegree => 'Grau';

  @override
  String get planetDetailHouse => 'Casa';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Mansão lunar';

  @override
  String get planetDetailQuarter => 'Quarto';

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
    return 'Como influencia $planet em $sign, na $house, em $mansion, $quarter, o meu mapa natal?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Explore como a posição de $planet influencia o seu mapa e receba orientação de The Priest';
  }

  @override
  String get overview => 'Visão geral';

  @override
  String get bottomNavHome => 'Início';

  @override
  String get bottomNavAsk => 'Perguntar';

  @override
  String get bottomNavCalendar => 'Calendário';

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get calendarSubtitle => 'Caixa de orientação védica';

  @override
  String get calendarTabPersonalized => 'Calendário personalizado';

  @override
  String get calendarTabJournal => 'Diário';

  @override
  String get calendarWindowVeryLucky => 'Hora muito favorável';

  @override
  String get calendarWindowLucky => 'Hora favorável';

  @override
  String get calendarWindowNeutral => 'Hora neutra';

  @override
  String get calendarWindowCaution => 'Hora de cautela';

  @override
  String get calendarWindowBadLuck => 'Hora menos adequada';

  @override
  String get calendarAskPriest => 'Perguntar a The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Pergunte sobre o seu Calendário personalizado e receba orientação de The Priest';

  @override
  String get calendarStatusSupportive => 'Favorável';

  @override
  String get calendarStatusNeutral => 'Neutro';

  @override
  String get calendarStatusCaution => 'Cautela';

  @override
  String get calendarMonthLoadFailed =>
      'Não foi possível carregar a orientação diária deste mês. Tente novamente.';

  @override
  String get calendarPurposeContract => 'Contrato';

  @override
  String get calendarPurposeConstruction => 'Construção';

  @override
  String get calendarPurposeBusiness => 'Negócios';

  @override
  String get calendarPurposeProperty => 'Imóveis';

  @override
  String get calendarPurposeWeddings => 'Casamentos';

  @override
  String get calendarPurposeGrandOpening => 'Inauguração';

  @override
  String get calendarPurposeLongTravel => 'Viagem longa';

  @override
  String get calendarPurposeLitigation => 'Litígio';

  @override
  String get calendarPurposeMedicalTreatment => 'Tratamento médico';

  @override
  String get calendarPurposeStudy => 'Estudo';

  @override
  String get calendarPurposeFinance => 'Finanças';

  @override
  String get calendarPurposeOther => 'Outro';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Não foi possível carregar os seus horários para este dia. Tente novamente.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Ative a localização para calcularmos os horários do local onde está.';

  @override
  String get calendarMuhurtaEmpty => 'Não há horários para mostrar neste dia.';

  @override
  String get journalWriteCta => 'Escreva no seu diário';

  @override
  String get bottomNavChart => 'Ciclos';

  @override
  String get chartTitle => 'Ciclos de vida';

  @override
  String get chartSubtitle => 'Explore o seu mapa de vida';

  @override
  String get chartRectificationHint =>
      'Para interpretações mais precisas, atualize a sua hora de nascimento!';

  @override
  String get chartRectificationRequiredHint =>
      'Atualize a sua hora de nascimento para ver o Mapa da Vida e os Aspetos da Vida';

  @override
  String get chartSynastryTitle => 'Sinastria';

  @override
  String get chartSynastrySubtitle => 'Mapa do casal';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'A explorar temas de energia e bem-estar no seu mapa',
      'career': 'A explorar os seus pontos fortes e a direção da sua carreira',
      'finance': 'A explorar a sua relação com o dinheiro e os recursos',
      'love': 'A explorar temas emocionais e relações no seu mapa',
      'spiritual': 'A explorar temas de sentido e crescimento interior',
      'other': 'A explorar a visão geral do seu mapa natal',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'A relacionar os padrões do mapa com o seu equilíbrio diário',
      'career':
          'A relacionar os padrões do mapa com oportunidades de crescimento no trabalho',
      'finance':
          'A relacionar os padrões do mapa com as suas prioridades financeiras',
      'love':
          'A relacionar os padrões do mapa com a forma como constrói relações',
      'spiritual':
          'A relacionar os padrões do mapa com o seu caminho de autoconhecimento',
      'other': 'A reunir os principais temas do seu mapa',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'A reunir perspetivas sobre como cuidar do seu bem-estar',
      'career': 'A reunir perspetivas para o seu percurso profissional',
      'finance': 'A reunir perspetivas sobre a gestão dos seus recursos',
      'love': 'A reunir perspetivas sobre ligação e compreensão',
      'spiritual': 'A reunir perspetivas para o seu percurso interior',
      'other': 'A reunir perspetivas para a sua leitura pessoal',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Aspetos da Vida';

  @override
  String get bottomNavProfile => 'Perfil';

  @override
  String get bottomNavFilm => 'Filme';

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
      'Não foi possível carregar o filme do seu mapa astral. Tente novamente.';

  @override
  String get filmChartUnavailable =>
      'Seu mapa astral ainda não está disponível no Film.';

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
  String get askPriestTitle => 'Perguntar a The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Restam $remaining de $limit hoje';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max caracteres';
  }

  @override
  String get loadingHide => 'Ocultar carregamento';

  @override
  String get paywallStartWithPro => 'Começar com Pro';

  @override
  String get paywallPlanWeekly => 'Semanal';

  @override
  String get paywallPlanMonthly => 'Mensal';

  @override
  String get paywallPlanAnnual => 'Anual';

  @override
  String get paywallAnnualTrial => '3 dias de teste gratuito';

  @override
  String get welcomeTitle => 'Boas-vindas';

  @override
  String get welcomeSubtitle => 'Tudo o que precisa, numa aplicação simples.';

  @override
  String get welcomeGetStarted => 'Começar';

  @override
  String get welcomeAlreadyHaveAccount => 'Já tem conta?';

  @override
  String get welcomeLogIn => 'Entrar';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Seguinte';

  @override
  String get onboardingGetStarted => 'Começar';

  @override
  String get onboardingSlide1Title => 'Conheça The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest partilha conhecimentos antigos numa linguagem acessível. Não precisa de conhecer astrologia ou a tradição védica para compreender as mensagens.';

  @override
  String get onboardingSlide2Title => 'Descubra o seu destino';

  @override
  String get onboardingSlide2Description =>
      'Acompanhe os movimentos cósmicos e planeie a sua vida, carreira e vida amorosa';

  @override
  String get onboardingSlide3Title => 'Cartas sagradas';

  @override
  String get onboardingSlide3Description =>
      'Respostas adaptadas às suas perguntas e ao tom que prefere.';

  @override
  String get onboardingSlide4Title =>
      'Encontre a sua verdadeira hora de nascimento';

  @override
  String get onboardingSlide4Description =>
      '“Por que parece a astrologia não acertar no meu caso?”\nTalvez a sua hora de nascimento não esteja correta. Descubra!';

  @override
  String get onboardingSlide5Title => 'Veja como os vossos destinos se alinham';

  @override
  String get onboardingSlide5Description =>
      'Explore a vossa química cósmica, padrões emocionais e potencial a longo prazo com alguém especial.';

  @override
  String get onboardingSlide6Title =>
      'Encontre o momento certo com as estrelas';

  @override
  String get onboardingSlide6Description =>
      'Ganhe confiança para agir no momento certo e aproveitar a melhor oportunidade com orientação védica.';

  @override
  String get onboardingAstrologyAlignment => 'Alinhamento astrológico';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get onboardingProfileTitle => 'Conte-nos sobre si';

  @override
  String get onboardingYourName => 'O seu nome *';

  @override
  String get onboardingNamePlaceholder => 'Introduza o seu nome';

  @override
  String get onboardingGender => 'Género *';

  @override
  String get onboardingGenderFemale => 'Feminino';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderOther => 'Outro';

  @override
  String get onboardingGenderPreferNotToSay => 'Prefiro não dizer';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingCreateBirthChart => 'Crie o seu mapa natal';

  @override
  String get onboardingCompleteFailed =>
      'Não foi possível concluir o seu perfil. Verifique a ligação e tente novamente.';

  @override
  String get onboardingConsentTitle => 'Antes de começarmos';

  @override
  String get onboardingConsentCardTitle => 'Sabedoria e orientação védica';

  @override
  String get onboardingConsentDescription =>
      'A Astara fornece cálculos e interpretações astrológicas com base no sistema de astrologia sideral.\n\nEste conteúdo destina-se apenas à reflexão e à exploração pessoal. A astrologia não substitui aconselhamento médico, jurídico ou financeiro.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Compreendo como estes cálculos são utilizados e aceito os termos da orientação espiritual personalizada.';

  @override
  String get onboardingConsentReadOur => 'Leia os nossos';

  @override
  String get onboardingTermsOfService => 'Termos de Serviço';

  @override
  String get onboardingConsentAnd => ' e a';

  @override
  String get onboardingPrivacyPolicy => 'Política de Privacidade';

  @override
  String get ahaMomentEyebrow => 'A sua leitura celestial gratuita';

  @override
  String get ahaMomentTitle => 'O seu primeiro vislumbre';

  @override
  String get ahaMomentQuestionPrefix => 'P:';

  @override
  String get ahaMomentEmpty =>
      'As suas primeiras interpretações ainda não estão disponíveis. Pode continuar e explorar a Astara.';

  @override
  String get ahaMomentCardTitle => 'Interpretação astrológica';

  @override
  String get ahaMomentContent =>
      'No momento exato do seu nascimento, o alinhamento cósmico deu início a um poderoso caminho espiritual na casa das relações e da devoção.\n\nA sabedoria de The Priest diz: “Aquilo que procura também o procura à velocidade da luz.”';

  @override
  String get onboardingBirthDateTitle => 'Quando nasceu?';

  @override
  String get onboardingBirthDateCardTitle => 'O livro dos dias de nascimento';

  @override
  String get onboardingAddressTitle => 'Onde nasceu?';

  @override
  String get onboardingAddressCityLabel => 'Cidade de nascimento';

  @override
  String get onboardingAddressSearchHint => 'Procurar cidade';

  @override
  String get onboardingAddressSelect => 'Selecionar';

  @override
  String get onboardingAddressSearchLoading => 'A procurar...';

  @override
  String get onboardingAddressSearchEmpty => 'Nenhuma cidade encontrada';

  @override
  String get onboardingAddressSearchError =>
      'Não foi possível carregar as cidades';

  @override
  String get onboardingBirthTimeTitle => 'Sabe a sua hora exata de nascimento?';

  @override
  String get onboardingBirthTimeKnownTitle =>
      'Sim, sei a minha hora de nascimento';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Uma hora de nascimento precisa ajuda a calcular o seu ascendente e os Nakshatras, e a desbloquear o Mapa da Vida interativo completo.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'Não, não sei a minha hora';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Você pode continuar agora. Depois, encontre e aplique sua hora de nascimento em Ciclos para desbloquear seu Mapa da Vida.';

  @override
  String get onboardingBirthTimePickerTitle => 'A que horas nasceu?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'PASSO 1/2: TRIAGEM';

  @override
  String get onboardingBirthTimePickerDescription =>
      'A sua hora de nascimento afeta o ascendente (Lagna) e outros cálculos do mapa. Dados mais exatos permitem leituras mais precisas.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Não sei a minha hora de nascimento';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Pode continuar agora e ajustar a sua hora de nascimento mais tarde através da retificação.';

  @override
  String get onboardingInterestsTitle => 'O que mais lhe interessa?';

  @override
  String get onboardingInterestsDescription =>
      'Escolha as áreas da vida em que quer concentrar-se. Estas escolhas vão orientar a sua primeira leitura gratuita.';

  @override
  String get onboardingInterestsPrompt =>
      'Este será o seu foco principal no Início.';

  @override
  String get onboardingInterestHealth => 'Saúde';

  @override
  String get onboardingInterestCareer => 'Carreira';

  @override
  String get onboardingInterestFinance => 'Finanças';

  @override
  String get onboardingInterestSpirituality => 'Espiritualidade';

  @override
  String get onboardingInterestLovePartnership => 'Amor/Parceria';

  @override
  String get onboardingInterestFamily => 'Família';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Estilo de vida';

  @override
  String get onboardingReadingVoiceTitle => 'Escolha a voz das suas leituras';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'Alma gémea digital';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitiva, calorosa e empática';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Amizade acolhedora';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Próxima e solidária';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Orientação prática';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Direta e voltada para a ação';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Jyotishi clássico';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Com base na interpretação védica tradicional';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'Narrador poético';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Narrativa rica e simbólica';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Para principiantes';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Explicação clara e simples';

  @override
  String get onboardingReadingLengthTitle =>
      'Que nível de detalhe prefere nas leituras?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Breve';

  @override
  String get onboardingReadingLengthBriefDescription => 'Visão geral rápida';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Equilibrado';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'Contexto mais aprofundado';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Orientação prática';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Direta e voltada para a ação';

  @override
  String get onboardingTimePickerHour => 'Hora';

  @override
  String get onboardingTimePickerMinute => 'Minuto';

  @override
  String get onboardingTimePickerPeriod => 'Período';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Janeiro';

  @override
  String get onboardingMonthFebruary => 'Fevereiro';

  @override
  String get onboardingMonthMarch => 'Março';

  @override
  String get onboardingMonthApril => 'Abril';

  @override
  String get onboardingMonthMay => 'Maio';

  @override
  String get onboardingMonthJune => 'Junho';

  @override
  String get onboardingMonthJuly => 'Julho';

  @override
  String get onboardingMonthAugust => 'Agosto';

  @override
  String get onboardingMonthSeptember => 'Setembro';

  @override
  String get onboardingMonthOctober => 'Outubro';

  @override
  String get onboardingMonthNovember => 'Novembro';

  @override
  String get onboardingMonthDecember => 'Dezembro';

  @override
  String get onboardingDatePickerDay => 'Dia';

  @override
  String get onboardingDatePickerMonth => 'Mês';

  @override
  String get onboardingDatePickerYear => 'Ano';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get loginSubtitle => 'Escolha como quer continuar.';

  @override
  String get loginWelcomeSubtitle => 'Compreenda-se mais profundamente';

  @override
  String get loginWelcomeSubtitleEmphasis => 'do que nunca';

  @override
  String get loginSignUpWithApple => 'Cadastre-se com a Apple';

  @override
  String get loginSignUpWithGoogle => 'Cadastre-se com o Google';

  @override
  String get loginSignUpWithFacebook => 'Cadastre-se com o Facebook';

  @override
  String get loginContinueWithGoogle => 'Continuar com Google';

  @override
  String get loginContinueWithFacebook => 'Continuar com Facebook';

  @override
  String get loginContinueWithApple => 'Continuar com Apple';

  @override
  String get loginTermsAgreement =>
      'Aceito os Termos de Serviço e a Política de Privacidade';

  @override
  String get loginTermsRequired => 'Aceite os Termos para continuar';

  @override
  String get loginFailedGeneric => 'Não foi possível entrar. Tente novamente.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Aprofunde a sua jornada cósmica';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Desbloqueie cálculos metafísicos aprofundados e horóscopos diários.';

  @override
  String get proAskPriestDaily => 'Pergunte a The Priest 8 vezes por dia';

  @override
  String get proExplorePersonalProfiles =>
      'Guarde 4 perfis de Sinastria no total (1 grátis + 3 adicionais com Pro)';

  @override
  String get proDiscoverSynastry =>
      'Descubra a dinâmica das relações com a Sinastria';

  @override
  String get proFreeBirthChartRectification =>
      'Ajuste o seu mapa natal com retificação gratuita';

  @override
  String get lifetimeAskPriestDaily => 'Pergunte a The Priest 10 vezes por dia';

  @override
  String get lifetimeExploreProfiles => 'Explore até 8 perfis';

  @override
  String get lifetimePayOnceForever =>
      'Pague uma vez. Continue a explorar para sempre.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Descubra ligações mais profundas com a Sinastria';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Ajuste o seu mapa natal com retificação gratuita';

  @override
  String get planTypeMonthly => 'Mensal';

  @override
  String get planTypeAnnual => 'Anual';

  @override
  String get billedMonthly => 'Cobrança mensal';

  @override
  String get billedAnnual => 'Cobrança anual';

  @override
  String get proAstrologer => 'Astrólogo Pro';

  @override
  String startWithProTrial(int days) {
    return 'Começar com Pro (teste de $days dias)';
  }

  @override
  String get trialCancelAnytime =>
      'Sem compromisso. Cancele o teste a qualquer momento nas definições.';

  @override
  String get continueWithFree => 'Continuar com o plano gratuito';

  @override
  String get paywallTitle => 'Aprofunde a sua jornada cósmica';

  @override
  String get paywallBenefit1Title => 'Acesso ilimitado';

  @override
  String get paywallBenefit1Description =>
      'Use todas as funcionalidades sem limites.';

  @override
  String get paywallBenefit2Title => 'Sem anúncios';

  @override
  String get paywallBenefit2Description =>
      'Desfrute de uma experiência sem distrações.';

  @override
  String get paywallBenefit3Title => 'Apoio prioritário';

  @override
  String get paywallBenefit3Description =>
      'Receba ajuda mais depressa quando precisar.';

  @override
  String get paywallBenefit4Title => 'Acesso antecipado';

  @override
  String get paywallBenefit4Description =>
      'Experimente novas funcionalidades antes de todos.';

  @override
  String get paywallCta => 'Subscrever';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Poupe $amount';
  }

  @override
  String get paywallRestore => 'Restaurar';

  @override
  String get paywallPurchaseSuccess => 'Tudo pronto!';

  @override
  String get paywallPurchaseFailed => 'A compra falhou. Tente novamente.';

  @override
  String get paywallNoPurchases => 'Não há compras para restaurar.';

  @override
  String get apiErrorNetwork => 'Sem ligação à Internet.';

  @override
  String get apiErrorTimeout =>
      'O pedido excedeu o tempo limite. Tente novamente.';

  @override
  String get apiErrorServer => 'Ocorreu um problema do nosso lado.';

  @override
  String get apiErrorUnauthorized => 'Entre novamente na sua conta.';

  @override
  String get apiErrorForbidden => 'Não tem permissão para fazer isso.';

  @override
  String get apiErrorNotFound => 'Não foi possível encontrar o que procura.';

  @override
  String get apiErrorValidation => 'Verifique os campos assinalados.';

  @override
  String get apiErrorRateLimited =>
      'Demasiados pedidos. Tente novamente dentro de instantes.';

  @override
  String get apiErrorGeneric => 'Ocorreu um problema.';

  @override
  String get welcomeGivingJourneyTitle =>
      'Comece a sua jornada de generosidade';

  @override
  String get apiErrorConflict =>
      'Esta ação entra em conflito com o estado atual. Atualize e tente novamente.';

  @override
  String get apiErrorLocked =>
      'Esta ação está temporariamente bloqueada. Tente novamente mais tarde.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'A sua sessão terminou. Entre novamente.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Esta conta está a ser eliminada. Tente novamente mais tarde.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Este método de acesso já está associado a outra conta.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Esta sessão já não é válida. Tente novamente.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Este método de acesso já está associado a outra conta.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'A sua conta não pode aceder a esta funcionalidade neste momento.';

  @override
  String get apiErrorAuthJournalLocked =>
      'O seu diário está temporariamente bloqueado após demasiadas tentativas incorretas. Tente novamente mais tarde.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Não foi possível verificar o acesso com a sua conta social. Entre novamente.';

  @override
  String get apiErrorAuthSessionExpired =>
      'A sua sessão expirou. Entre novamente.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'A sua sessão já não está disponível. Entre novamente.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Esta conta social já está associada a outra conta.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Não pode remover o seu único método de acesso. Adicione primeiro outro método.';

  @override
  String get apiErrorNoPurchases => 'Não tem compras para restaurar.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Este método de pagamento não é suportado.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Não foi possível verificar esta compra. Tente novamente.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'Esta compra já não está ativa.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'O produto comprado não corresponde ao plano selecionado.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Não foi possível encontrar o plano de subscrição desta compra.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Demasiadas tentativas de verificação de compra. Tente novamente mais tarde.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'O serviço de pagamentos está temporariamente indisponível. Tente novamente mais tarde.';

  @override
  String get apiErrorPaymentInvalid =>
      'Não foi possível validar os dados de pagamento.';

  @override
  String get apiErrorPaymentPending =>
      'A sua compra ainda está a ser processada. Tente novamente dentro de instantes.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Não foi possível ativar a sua compra. Tente novamente.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Esta subscrição já está associada a outra conta.';

  @override
  String get apiErrorAffirmationLimit =>
      'Atingiu o limite de regeneração de afirmações de hoje.';

  @override
  String get apiErrorPremiumRequired =>
      'Esta funcionalidade requer uma subscrição Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Atingiu o limite de utilização atual. Tente novamente mais tarde.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Atingiu o seu limite de histórias.';

  @override
  String get apiErrorResourceNotFound =>
      'Este item não foi encontrado ou já não está disponível.';

  @override
  String get apiErrorInvalidResourceState =>
      'Esta ação não está disponível no estado atual do item.';

  @override
  String get apiErrorTooManyGoals => 'Pode selecionar até 3 objetivos.';

  @override
  String get apiErrorGoalTooLong =>
      'Este objetivo é demasiado longo. Encurte-o.';

  @override
  String get apiErrorContentTooShort => 'Introduza pelo menos 50 caracteres.';

  @override
  String get apiErrorStorage =>
      'Não foi possível enviar ou aceder a este ficheiro. Tente novamente.';

  @override
  String get apiErrorAiUnavailable =>
      'O serviço de leituras está temporariamente indisponível. Tente novamente mais tarde.';

  @override
  String get apiErrorJobDispatch =>
      'Não foi possível iniciar este pedido. Tente novamente.';

  @override
  String get journalPinSetupTitle => 'Crie um novo PIN';

  @override
  String get journalPinSetupDescription =>
      'Escolha um PIN de 6 dígitos para manter o seu diário privado.';

  @override
  String get journalPinConfirmTitle => 'Confirme o seu PIN';

  @override
  String get journalPinConfirmDescription =>
      'Introduza novamente o seu PIN para confirmar que está correto.';

  @override
  String get journalPinRequiredHint =>
      'O seu PIN é necessário sempre que abrir o Diário.';

  @override
  String get journalPinMismatchError =>
      'Os PINs não coincidem. Tente novamente.';

  @override
  String get journalPinSetupFailedError =>
      'Não foi possível definir o seu PIN. Tente novamente.';

  @override
  String get journalPinDeleteSemantics => 'Apagar dígito';

  @override
  String get journalEnterPinTitle => 'Introduza o seu PIN';

  @override
  String get journalEnterPinDescription =>
      'Introduza o seu PIN para desbloquear o diário';

  @override
  String get journalSecureLedgerTitle => 'Segurança do diário';

  @override
  String get journalProtectedTitle => 'O seu diário está protegido';

  @override
  String get journalProtectedDescription =>
      'O seu PIN foi criado. As suas reflexões privadas estão agora protegidas.';

  @override
  String get journalProtectedCta => 'Ver diário';

  @override
  String get journalLockedAppBarTitle => 'Acesso suspenso';

  @override
  String get journalLockedTitle => 'Diário bloqueado';

  @override
  String get journalLockedCountdownLabel =>
      'Demasiadas tentativas incorretas. Aguarde:';

  @override
  String get journalLockedDescription =>
      'Por segurança, o acesso ao diário está temporariamente bloqueado.';

  @override
  String get journalLockedBackHome => 'Voltar ao início';

  @override
  String get journalForgotPin => 'Esqueceu-se do PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Redefinir PIN do diário';

  @override
  String get journalResetPinTitle => 'Redefina o seu PIN';

  @override
  String get journalResetPinDescription =>
      'Entre novamente para criar um novo PIN. O seu PIN atual será substituído.';

  @override
  String get journalResetPinWarning =>
      'Para sua privacidade, o PIN antigo não pode ser recuperado depois de ser substituído.';

  @override
  String get journalPinWrongError => 'PIN incorreto. Tente novamente.';

  @override
  String get journalReauthAccountMismatchError =>
      'Esse acesso pertence a outra conta. Entre na conta cujo diário pretende desbloquear.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $countString tentativas',
      one: 'Resta 1 tentativa',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Deixe The Priest ler o seu diário';

  @override
  String get journalAiOptinSubtitle =>
      'Personaliza as leituras com o que escreve.';

  @override
  String get journalAiOptinConsentTitle =>
      'Permitir que The Priest leia o seu diário?';

  @override
  String get journalAiOptinConsentDescription =>
      'Permite que The Priest leia o seu diário para personalizar as leituras? Pode desativar esta opção a qualquer momento.';

  @override
  String get journalAiOptinConsentAccept => 'Permitir';

  @override
  String get journalAiOptinConsentDecline => 'Agora não';

  @override
  String get journalChangePinTitle => 'Alterar PIN do diário';

  @override
  String get journalChangePinCurrentStep => 'Introduza o seu PIN atual';

  @override
  String get journalChangePinCurrentDescription =>
      'Confirme a sua identidade antes de escolher um novo PIN.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN do diário atualizado';

  @override
  String get journalChangePinUpdatedDescription =>
      'O seu diário está agora protegido com o novo PIN.';

  @override
  String get journalChangePinUpdatedCta => 'Concluir';

  @override
  String get journalChangePinMismatchError =>
      'Os PINs não coincidem. Introduza novamente o novo PIN.';

  @override
  String get journalChangePinWrongCurrentError =>
      'O seu PIN atual está incorreto.';

  @override
  String get journalChangePinSuccess => 'O PIN do seu diário foi alterado.';

  @override
  String get journalChangePinForgotCta => 'Esqueceu-se do seu PIN?';

  @override
  String get journalReauthExpiredError =>
      'Esse acesso demorou demasiado tempo a ser confirmado. Entre novamente para redefinir o seu PIN.';

  @override
  String get journalEmptyTitle => 'O seu diário espera por si.';

  @override
  String get journalEmptyDescription =>
      'Registe os seus pensamentos, emoções, sonhos ou reflexões. Cada entrada passa a fazer parte do seu percurso pessoal.';

  @override
  String get journalEmptyCta => 'Escreva a sua primeira entrada';

  @override
  String get journalCalendarDayEmpty => 'Não há entradas neste dia.';

  @override
  String get journalLockedPromptMessage =>
      'Introduza o seu PIN para aceder a esta funcionalidade.';

  @override
  String get journalLockedPromptCta => 'Introduzir PIN';

  @override
  String get journalLoadFailedMessage =>
      'Não foi possível carregar o seu diário.';

  @override
  String get journalRetryCta => 'Tentar novamente';

  @override
  String get journalCalendarWeekdaySu => 'Dom';

  @override
  String get journalCalendarWeekdayMo => 'Seg';

  @override
  String get journalCalendarWeekdayTu => 'Ter';

  @override
  String get journalCalendarWeekdayWe => 'Qua';

  @override
  String get journalCalendarWeekdayTh => 'Qui';

  @override
  String get journalCalendarWeekdayFr => 'Sex';

  @override
  String get journalCalendarWeekdaySa => 'Sáb';

  @override
  String get journalCalendarDayEntriesEmpty => 'Não há entradas para este dia.';

  @override
  String get journalComposeWriteTitle => 'Escrever no diário';

  @override
  String get journalComposeEditTitle => 'Editar diário';

  @override
  String get journalComposeSave => 'Guardar';

  @override
  String get journalComposeTitlePlaceholder => 'Título';

  @override
  String get journalComposeBodyPlaceholder =>
      'Escreva o que lhe vai na mente...';

  @override
  String get journalDetailTitle => 'Ver diário';

  @override
  String get journalDetailEditCta => 'Editar diário';

  @override
  String get journalDeleteConfirmTitle => 'Eliminar entrada?';

  @override
  String get journalDeleteConfirmDescription =>
      'Esta entrada será eliminada permanentemente do seu diário. Esta ação não pode ser anulada.';

  @override
  String get journalDeleteConfirmCancelCta => 'Cancelar';

  @override
  String get journalDeleteConfirmCta => 'Eliminar';

  @override
  String get journalSaveConfirmTitle => 'Diário guardado';

  @override
  String get journalSaveConfirmDescription =>
      'A sua reflexão está disponível sempre que quiser voltar a ela.';

  @override
  String get journalSaveConfirmSaveCta => 'Ver diário';

  @override
  String get journalSaveConfirmDiscardCta => 'Voltar à lista';

  @override
  String get journalCancelTitle => 'Descartar esta entrada do diário?';

  @override
  String get journalCancelDescription =>
      'Se descartar esta entrada, as alterações não guardadas serão perdidas.';

  @override
  String get journalCancelKeepWritingCta => 'Continuar a escrever';

  @override
  String get journalCancelDiscardCta => 'Descartar entrada';

  @override
  String get journalSaveSuccessMessage =>
      'O seu diário foi guardado com sucesso.';

  @override
  String get journalBodyCannotBeEmpty =>
      'O texto do diário não pode estar vazio.';

  @override
  String get journalTitleCannotBeEmpty =>
      'O título do diário não pode estar vazio.';

  @override
  String get deleteJournalLabel => 'Eliminar diário';

  @override
  String get conversationAskTitle => 'Perguntar a The Priest';

  @override
  String get conversationAskDescription =>
      'Partilhe as suas dúvidas. The Priest irá consultar o seu mapa para oferecer compreensão e orientação.';

  @override
  String get conversationAskPlaceholder => 'Faça a sua pergunta...';

  @override
  String get conversationAskQuotaExhausted =>
      'Já usou todas as suas perguntas de hoje. Volte amanhã.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Já usou todas as suas perguntas a The Priest de hoje';

  @override
  String get conversationAskQuotaUpgrade =>
      'Passe para Astara Pro para falar com The Priest e receber orientação só para si.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Restam $remaining/$total perguntas hoje';
  }

  @override
  String get conversationAskSuggestions => 'Não sabe o que perguntar?';

  @override
  String get conversationAskSendSemantics => 'Enviar pergunta';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Histórico, resposta não lida';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Para alcançar meu objetivo, devo mandar uma mensagem ou me encontrar pessoalmente hoje?';

  @override
  String get conversationGuideTravelOrSave =>
      'Devo viajar ou poupar dinheiro em breve?';

  @override
  String get conversationGuideExReturn => 'Meu ex pode voltar?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Histórico';

  @override
  String get conversationQuestionsTitle => 'Pergunta';

  @override
  String get askLetterListTitle => 'As suas cartas';

  @override
  String get askLetterListSubtitle => 'Caixa de orientação védica';

  @override
  String get askLetterListToday => 'Hoje';

  @override
  String get askLetterListYesterday => 'Ontem';

  @override
  String get askLetterListEmpty => 'As suas cartas aparecerão aqui.';

  @override
  String get askLetterListComposeSemantics => 'Perguntar a The Priest';

  @override
  String get conversationListEmptyTitle =>
      'A sua caixa de correio está tranquila.';

  @override
  String get conversationListEmptyDescription =>
      'Envie a sua primeira pergunta para receber uma resposta de The Priest.';

  @override
  String get conversationListStartAsking => 'Começar a perguntar';

  @override
  String get conversationSuggestionTopicGeneral => 'Geral';

  @override
  String get conversationSuggestionTopicSelf => 'Eu';

  @override
  String get conversationSuggestionTopicLove => 'Amor';

  @override
  String get conversationSuggestionTopicSocial => 'Social';

  @override
  String get conversationSuggestionTopicWork => 'Trabalho';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Que imprevistos podem surgir na minha semana e como me posso preparar?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Tenho algo importante para fazer hoje. Que energia está a meu favor?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Como devo planear a semana para aproveitar os meus melhores dias?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Em que devo concentrar-me para que o dia de amanhã corra bem?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Que tema atravessa a minha semana e onde devo concentrar a atenção?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Olhando para o resto deste ano, onde estão os meus pontos de viragem?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Estou a ponderar uma escolha importante na vida. Quando terei mais clareza para decidir?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Preciso de uma escapadinha. Qual é a melhor altura do ano para viajar?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Penso em recomeçar numa nova cidade. Será o momento certo?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'O que devo considerar antes de criar raízes numa casa própria?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Estou a pensar numa compra importante. Devo avançar ou esperar por agora?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Quero renovar a minha aparência. É uma boa altura para mudar?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Que fase da minha vida traz mais crescimento e recompensas?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Continuo a deparar-me com a mesma situação. Que padrão preciso de quebrar?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Tenho passado por uma fase difícil. O que me pode ajudar a dar a volta?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Há tantas mudanças na minha vida neste momento. O que me pode dar estabilidade?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'As coisas estão a correr bem. Como posso preservar esta boa fase?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Um sonho da noite passada não me sai da cabeça. Que mensagem poderá trazer?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Que pequenos rituais ou símbolos de sorte podem melhorar a minha energia esta semana?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'O que me pede este ano para aprender?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Quem sou na essência, para além dos papéis que desempenho todos os dias?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Que dons naturais estou a aproveitar pouco e que hábitos me limitam?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'O que me ajudaria a confiar mais em mim e a afirmar quem sou?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Há partes de mim que tenho dificuldade em aceitar. Como posso fazer as pazes com elas?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Em que área da minha vida está na altura de crescer?';

  @override
  String get conversationSuggestionSelfJoy =>
      'O que me traz verdadeira alegria e como posso dar-lhe mais espaço?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Tendo a pensar demasiado nas minhas escolhas. Como posso decidir com mais tranquilidade?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Como posso distinguir a minha intuição dos meus medos?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Que prática de recolhimento acalmaria mais a minha mente?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Em que altura do dia sinto naturalmente mais equilíbrio interior?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'O meu humor oscila muito. O que me pode dar estabilidade no dia a dia?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'A minha vontade de fazer as coisas diminuiu. O que pode reacender a minha motivação?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Sinto o peso de tudo o que tenho de gerir. Como posso aliviar esta carga?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Ultimamente, perdi o sentido de direção. Que pequeno passo me pode ajudar a recuperá-lo?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Qual é a forma mais saudável de descontrair depois de um dia tenso?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Que rotina diária me ajudaria a sentir-me melhor?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'O que está, no fundo, por trás da minha relação com o dinheiro?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'O que diz o meu mapa natal sobre as minhas necessidades emocionais?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Como posso tratar-me com mais gentileza quando cometo erros?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Que hábitos de autocuidado combinam melhor com o meu mapa?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Que fase da minha vida é mais propícia a encontrar um amor profundo?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'O amor está a caminho nos próximos meses?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'O que reservam os próximos doze meses para a minha vida amorosa?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'O que me poderá estar a impedir de encontrar a pessoa certa?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Será que alguém à minha volta tem sentimentos que ainda não percebi?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Acabei de conhecer alguém que me chamou a atenção. Vale a pena explorar esta ligação?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Será que a pessoa com quem vou partilhar a vida já faz parte do meu círculo?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Tenho guardado os meus sentimentos por alguém. Como devo abrir-me?';

  @override
  String get conversationSuggestionLoveDate =>
      'Que tipo de encontro me ajudaria a criar uma ligação verdadeira?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Que qualidades devo procurar numa pessoa com quem partilhar a vida?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Em que pontos temos uma ligação natural e em quais entramos em conflito?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Como podemos aproximar-nos e construir algo mais profundo em conjunto?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Que hábitos podem prejudicar silenciosamente a minha relação?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Será que os dois queremos o mesmo tipo de futuro?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Ultimamente, as coisas parecem diferentes entre nós. Como posso recuperar a ligação na minha relação?';

  @override
  String get conversationSuggestionLovePushPull =>
      'A nossa proximidade parece ir e vir. O que está por trás desta oscilação?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Estamos prontos para viver juntos?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Quando poderá o casamento fazer parte do meu caminho?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'O que me pode ensinar a minha última relação sobre o que preciso no amor?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Ainda sofro com uma separação. O que me ajudará a recuperar?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Que relações na minha vida me fazem bem e quais me desgastam?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Muitas vezes, as pessoas desiludem-me. As minhas expectativas são realistas?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Como me veem os outros quando me conhecem?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Recebi um convite para um encontro de grupo. Valerá a pena ir?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Como posso lidar com questões de dinheiro entre amigos sem prejudicar a amizade?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Preciso de apoio, mas tenho dificuldade em pedi-lo. Como devo fazê-lo?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'A minha família tem planos para mim que não combinam com quem sou. Como posso partilhar o meu próprio caminho?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Como posso fazer novas amizades com mais facilidade?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Com que tipo de pessoas tenho mais afinidade para uma amizade?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Como posso ser uma presença mais amiga para as pessoas de quem gosto?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Tive um desentendimento com uma amizade próxima. Como podemos resolver as coisas?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Como posso melhorar a relação com a minha família?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Como devo lidar com tensões com familiares ou com a família da pessoa com quem estou?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Como posso estabelecer limites sem magoar as pessoas que amo?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Por que sinto, por vezes, solidão mesmo com pessoas à minha volta?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Como posso expressar os meus pensamentos e sentimentos com mais clareza?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Alguém continua a mostrar interesse por mim, mas não sinto o mesmo. Como posso dizer isso com delicadeza?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'É uma boa altura para me juntar a uma nova comunidade, clube ou grupo?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Qual é uma boa altura para organizar uma reunião de família ou um reencontro com velhos amigos?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Como posso contribuir para as pessoas e a comunidade à minha volta?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'O que posso fazer este ano para progredir na carreira?';

  @override
  String get conversationSuggestionWorkRaise =>
      'É uma boa altura para pedir um aumento?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'A minha função atual já não me entusiasma. Que trabalho teria mais significado para mim?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Estou entre ficar no emprego ou sair. O que devo ponderar?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Como posso tornar a minha próxima procura de emprego mais tranquila?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Como posso melhorar a relação de trabalho com a minha chefia?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Propuseram-me uma função de maior responsabilidade, mas preocupa-me a reação da equipa. Como devo abordar a situação?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Qual é o meu estilo natural de liderança e como posso trazer ao de cima o melhor da minha equipa?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Como posso fazer com que as minhas ideias sejam ouvidas no trabalho?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Qual é a direção geral da minha carreira este ano?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Que tipo de trabalho combina com os meus talentos naturais?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Tenho o que é preciso para trabalhar por conta própria?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Tenho uma ideia de negócio. É o momento certo para a lançar?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'O que devo ponderar antes de abrir um negócio com alguém que conheço?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'O meu negócio atravessa uma fase lenta. O que pode ajudar a recuperá-lo?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Voltar a estudar daria à minha carreira o impulso que procuro?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Como posso estudar de uma forma adequada ao meu modo de pensar?';

  @override
  String get conversationSuggestionWorkExam =>
      'Aproxima-se uma prova importante. Como posso manter a calma e dar o meu melhor?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Que passos me ajudariam a sentir mais segurança financeira?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Tenho algum dinheiro de parte. Como devo pensar em fazê-lo crescer?';

  @override
  String get conversationComposeDescription =>
      'Partilhe o que lhe vai na mente. The Priest usará o seu mapa para oferecer contexto e orientação.';

  @override
  String get conversationComposePlaceholder => 'Introduza a sua pergunta...';

  @override
  String get conversationComposeQuoteLabel => 'A perguntar a The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Remover citação';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Citação: $quote';
  }

  @override
  String get conversationListErrorTitle =>
      'Não foi possível carregar as conversas.';

  @override
  String get conversationListErrorDescription =>
      'Verifique a ligação e tente novamente.';

  @override
  String get conversationListRetry => 'Tentar novamente';

  @override
  String get conversationComposeLocationUnavailable =>
      'Não foi possível determinar a sua localização atual. Ative o acesso à localização e tente novamente.';

  @override
  String get conversationDetailYourLabel => 'Eu';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest está a ler';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'A consultar o seu mapa para oferecer contexto e orientação';

  @override
  String get conversationWaitingReviewingShared =>
      'A analisar com mais atenção o que partilhou';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'A explorar o que é importante para si';

  @override
  String get conversationWaitingConnectingInformation =>
      'A relacionar as informações que forneceu';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'A considerar diferentes perspetivas sobre a sua pergunta';

  @override
  String get conversationWaitingGatheringHighlights =>
      'A reunir os pontos principais';

  @override
  String get conversationWaitingPreparingAnswer =>
      'A preparar uma resposta para si';

  @override
  String get conversationWaitingReadingChart => 'A ler o seu mapa natal';

  @override
  String get conversationWaitingQuestionInChart =>
      'A considerar a sua pergunta no contexto do seu mapa';

  @override
  String get conversationWaitingConnectingChartElements =>
      'A relacionar os elementos do seu mapa natal';

  @override
  String get conversationWaitingFindingChartConnections =>
      'A encontrar ligações relevantes no seu mapa';

  @override
  String get conversationWaitingExploringChartThemes =>
      'A explorar os temas de destaque no seu mapa natal';

  @override
  String get conversationWaitingChartAndInterest =>
      'A relacionar o seu mapa com o que é importante para si';

  @override
  String get conversationWaitingChartPerspectives =>
      'A encontrar outras perspetivas no seu mapa natal';

  @override
  String get conversationWaitingChartConsiderations =>
      'A explorar o seu mapa em busca de pontos a considerar';

  @override
  String get conversationWaitingDistillingUseful =>
      'A destacar o que lhe pode ser útil';

  @override
  String get conversationWaitingConnectingContext =>
      'A relacionar perspetivas com a sua situação';

  @override
  String get conversationWaitingClearExplanation =>
      'A encontrar uma forma clara e acessível de explicar';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'A reunir perspetivas e sugestões para si';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'A considerar sugestões adequadas ao que partilhou';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'A organizar os pontos principais da sua resposta';

  @override
  String get conversationDetailIncomplete => 'Resposta incompleta';

  @override
  String get conversationDetailGenerationFailed =>
      'Não foi possível gerar a resposta.';

  @override
  String get conversationDetailRetryGeneration => 'Perguntar novamente';

  @override
  String get conversationDetailReconnecting =>
      'A tentar restabelecer a ligação...';

  @override
  String get conversationDetailOffline =>
      'Está a ver mensagens guardadas. Restabeleça a ligação para carregar a resposta mais recente.';

  @override
  String get conversationDetailLoadingOlder =>
      'A carregar mensagens mais antigas';

  @override
  String get conversationDetailRetryOlder => 'Tentar novamente';

  @override
  String get conversationDetailJumpToLatest => 'Ir para a mais recente';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Não foi possível carregar esta conversa.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Verifique a ligação e tente novamente.';

  @override
  String get conversationDetailRetry => 'Tentar novamente';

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
  String get settingsNotificationsTitle => 'Notificações';

  @override
  String get settingsNotificationsStatusChecking => 'A verificar…';

  @override
  String get settingsNotificationsStatusEnabled => 'Ativadas';

  @override
  String get settingsNotificationsStatusProvisional => 'Provisórias';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Não definido';

  @override
  String get settingsNotificationsStatusDisabled => 'Desativadas';

  @override
  String get settingsNotificationsStatusUnavailable => 'Indisponíveis';

  @override
  String get westernDescription =>
      'Astrologia sideral modernizada através de uma perspetiva ocidental. Centra-se na personalidade individual, na profundidade emocional, nas relações e nas interações planetárias';

  @override
  String get westernSystemName => 'Astrologia sideral';

  @override
  String get vedicDescription =>
      'Astrologia védica (Jyotish) centrada nos Nakshatras, Dashas, ciclos de vida e nos momentos de maior relevância dos temas';

  @override
  String get settingsReadingVoiceTitle => 'Voz das leituras';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Narrador poético';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Selecione o arquétipo que orienta a sua interpretação cósmica';

  @override
  String get settingsReadingDepthTitle => 'Profundidade das leituras';

  @override
  String get settingsReadingDepthBalanced => 'Equilibrado';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Decida o nível de detalhe espiritual da criação do seu Mapa da Vida';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN de segurança do diário';

  @override
  String get settingsJournalSecurityPinCreate => 'Criar PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Alterar PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'SUBSCRIÇÃO E CARTEIRA';

  @override
  String get settingsCurrentSubscriptionTitle => 'Subscrição atual';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratuito (Ativo)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (Ativo)';

  @override
  String get settingsRestorePurchasesTitle => 'Restaurar compras';

  @override
  String get settingsLegalsSectionTitle => 'INFORMAÇÃO LEGAL';

  @override
  String get settingsTermsAndConditionsTitle => 'Termos e Condições';

  @override
  String get settingsPrivacyPolicyTitle => 'Política de Privacidade';

  @override
  String get settingsLogoutTitle => 'Sair';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar conta';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageOptionEnglish => 'Inglês';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamita';

  @override
  String get somethingWentWrong => 'Ocorreu um problema. Tente novamente.';

  @override
  String get updateSuccess => 'Atualizado com sucesso.';

  @override
  String get logoutConfirmTitle => 'Sair por agora?';

  @override
  String get logoutConfirmDescription =>
      'Pode voltar a entrar a qualquer momento. O seu diário, as suas leituras e o seu percurso continuarão em segurança.';

  @override
  String get logoutConfirmStay => 'Ficar';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar a sua conta?';

  @override
  String get deleteAccountConfirmDescription =>
      'A sua conta será desativada agora e eliminada permanentemente após 30 dias. Entre antes desse prazo e confirme a reativação para cancelar a eliminação. Após 30 dias, perderá:';

  @override
  String get deleteAccountJournalData =>
      'Todos os registos e notas pessoais do diário';

  @override
  String get deleteAccountAskHistory =>
      'Todo o histórico de perguntas astrológicas';

  @override
  String get deleteAccountSubscriptionData => 'Dados da subscrição';

  @override
  String get deleteAccountPermanently => 'Eliminar conta dentro de 30 dias';

  @override
  String get reactivateAccountTitle => 'Reativar a sua conta?';

  @override
  String get reactivateAccountDescription =>
      'A sua conta tem eliminação agendada. Ao continuar, irá reativá-la, cancelar o pedido de eliminação e interromper a contagem de 30 dias. O seu diário e as suas leituras continuarão disponíveis.';

  @override
  String get reactivateAccountConfirm => 'Reativar e entrar';

  @override
  String get reactivateAccountCancel => 'Manter eliminação agendada';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get deleteAccountSuccess =>
      'A sua conta foi desativada e será eliminada dentro de 30 dias.';

  @override
  String get logoutSuccess => 'Saiu da sua conta com sucesso.';

  @override
  String get conversationLocationPermissionTitle =>
      'Permita a localização para perguntar a The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'A sua localização ajuda The Priest a oferecer orientação para o local onde está. A sua pergunta e a descrição ficam guardadas aqui e só serão enviadas quando permitir o acesso à localização.';

  @override
  String get conversationLocationPermissionAction => 'Permitir localização';

  @override
  String get conversationLocationSettingsDescription =>
      'O acesso à localização está desativado para a Astara. Ative-o nas Definições e volte para continuar. A sua pergunta e a descrição permanecerão aqui até conceder o acesso.';

  @override
  String get onboardingLocationTitle => 'Antes de começarmos';

  @override
  String get onboardingLocationDescription =>
      'Podemos pedir ocasionalmente a sua localização para tornar as leituras mais precisas. Nunca partilharemos nem venderemos a sua localização a terceiros.';

  @override
  String get onboardingLocationAllow => 'Permitir';

  @override
  String get onboardingLocationSkip => 'Saltar por agora';

  @override
  String get locationPermissionSettingsTitle => 'Ativar acesso à localização';

  @override
  String get locationPermissionSettingsDescription =>
      'A localização está desativada para a Astara. Ative-a nas Definições para que as suas leituras tenham em conta o local onde está.';

  @override
  String get locationPermissionSettingsOpenAction => 'Abrir Definições';

  @override
  String get locationPermissionSettingsDismiss => 'Agora não';

  @override
  String get notificationPermissionSettingsTitle => 'Ativar notificações';

  @override
  String get notificationPermissionSettingsDescription =>
      'As notificações estão desativadas para a Astara. Ative-as nas Definições para se manter a par das novidades.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Abrir Definições';

  @override
  String get rectificationScreenTitle => 'Retificação da hora de nascimento';

  @override
  String get rectificationIntroParagraph1 =>
      'Uma hora de nascimento exata ajuda a melhorar a precisão do seu mapa natal e do Mapa da Vida.';

  @override
  String get rectificationIntroParagraph2 =>
      'A nossa IA compara acontecimentos importantes do seu passado para estimar a hora de nascimento que melhor se ajusta às informações disponíveis.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'A sua primeira retificação é totalmente gratuita.';

  @override
  String get rectificationIntroStartButton => 'Começar';

  @override
  String get rectificationScreeningStepLabel => 'PASSO 1/2: TRIAGEM';

  @override
  String get rectificationScreeningTitle => 'Sabe a sua hora de nascimento?';

  @override
  String get rectificationScreeningSubtitle =>
      'Esta informação ajuda a IA a determinar a direção adequada para a análise.';

  @override
  String get rectificationScreeningRangeTitle => 'Só sei um intervalo de tempo';

  @override
  String get rectificationScreeningRangeFromLabel => 'De';

  @override
  String get rectificationScreeningRangeToLabel => 'Até';

  @override
  String get rectificationScreeningRangeError =>
      'O intervalo deve ser superior a 0 e não pode exceder 4 horas.';

  @override
  String get rectificationScreeningNoteAdd => 'Adicionar nota';

  @override
  String get rectificationScreeningNoteHide => 'Ocultar nota';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Ex.: A minha mãe disse que nasci por volta da hora de almoço, aproximadamente entre as 11h e as 13h.';

  @override
  String get rectificationScreeningContinueButton => 'Continuar';

  @override
  String get rectificationQaStepLabel => 'PASSO 2/2: INFORMAÇÕES';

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
  String get rectificationQaPriestSubtitle => 'A analisar o seu mapa natal';

  @override
  String get rectificationQaComposerPlaceholder =>
      'Introduza a sua resposta...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest está a ler o seu mapa';

  @override
  String get rectificationQaQuotaExhausted =>
      'Já usou a sua retificação deste mês. Volte no próximo mês para ajustar novamente a sua hora de nascimento.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Já usou a retificação gratuita desta conta. Passe para Pro para ajustar novamente a sua hora de nascimento.';

  @override
  String get rectificationQaResultLabel => 'Resultado preliminar';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Ascendente / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Aplicar';

  @override
  String get rectificationQaResultSkipButton => 'Saltar';

  @override
  String get rectificationApplySheetTimeLabel =>
      'Hora de nascimento selecionada';

  @override
  String get rectificationApplySheetWarning =>
      'Pode alterar a hora selecionada no prazo de 2 dias. Depois disso, o seu mapa ficará bloqueado e terá de iniciar uma nova retificação para o ajustar.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 dias';

  @override
  String get rectificationApplySheetConfirmButton => 'Confirmar e aplicar';

  @override
  String get rectificationApplySheetBackButton => 'Voltar';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 Mapa da Vida desbloqueado! Tem 2 dias para mudar gratuitamente para outra opção.';

  @override
  String get rectificationSwapCountdownLabel => 'Tempo restante para editar';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '${days}d';
  }

  @override
  String get rectificationSwapExplanation =>
      'Ainda está dentro do prazo de 2 dias para trocar gratuitamente. Escolha outra opção abaixo se quiser fazer mais ajustes:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% de confiança';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Aplicar nova opção';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'Ou prefere recomeçar?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Retificar novamente';

  @override
  String get currentSubscriptionTitle => 'A sua subscrição';

  @override
  String get currentSubscriptionSubtitle =>
      'Faça a gestão do seu plano e veja o que está incluído';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro Mensal';

  @override
  String get currentSubscriptionPlanYearly => 'Pro Anual';

  @override
  String get currentSubscriptionStatusActive => 'ATIVA';

  @override
  String get currentSubscriptionStatusGracePeriod => 'PERÍODO DE TOLERÂNCIA';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'NOVA TENTATIVA DE COBRANÇA';

  @override
  String get currentSubscriptionStatusExpired => 'EXPIRADA';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Próxima renovação: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Expira em: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ mês';

  @override
  String get currentSubscriptionPerYear => '/ ano';

  @override
  String get currentSubscriptionThanks =>
      'O seu acesso Pro está totalmente ativo. Obrigado por fazer parte da Astara.';

  @override
  String get currentSubscriptionIncludedFeatures =>
      'FUNCIONALIDADES PRO INCLUÍDAS';

  @override
  String get currentSubscriptionPurchased =>
      'Tem acesso Pro. Todas as funcionalidades premium estão desbloqueadas.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Leituras de áudio Jyotishi ilimitadas';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Leituras aprofundadas do mapa natal';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Apoio e orientação prioritários de astrólogos';

  @override
  String get vedicProAdFreeEnvironment => 'Experiência sem anúncios';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Cópia de segurança e sincronização encriptadas do diário offline';

  @override
  String get journalSignInToReset => 'Entrar para redefinir';

  @override
  String get journalResetSuccessTitle => 'O seu PIN foi redefinido';

  @override
  String get journalResetSuccessDescription =>
      'O seu novo PIN está pronto. Já pode usá-lo para abrir o diário.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'O PIN do seu diário foi atualizado. Use o novo PIN da próxima vez que desbloquear o diário.';

  @override
  String get journalBackToSettings => 'Voltar às Definições';

  @override
  String get userNotAuthenticated => 'Utilizador não autenticado';

  @override
  String get commonSendFailedRetry => 'O envio falhou. Tentar novamente';

  @override
  String get commonSending => 'A enviar';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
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
  String get recoverCosmicAccessTitle => 'Recuperar acesso cósmico';

  @override
  String get recoverCosmicAccessDescription =>
      'Já comprou Pro com esta conta da App Store ou num dispositivo anterior? Toque abaixo para restaurar e verificar as suas compras.';

  @override
  String get synastryWindowOneYear => 'Próximo ano';

  @override
  String get synastryWindowThreeYears => '± 3 anos';

  @override
  String get synastryWindowSevenYears => 'Próximos 7 anos';

  @override
  String get synastryEmptyProfiles =>
      'Adicione uma pessoa para descobrir a vossa compatibilidade.';

  @override
  String get synastryAddProfile => 'Adicionar pessoa';

  @override
  String get synastryIntentLabel => 'Intenção da relação';

  @override
  String get synastryIntentLove => 'Amor';

  @override
  String get synastryIntentFriendship => 'Amizade';

  @override
  String get synastryIntentPartnership => 'Parceria';

  @override
  String get synastrySubmit => 'Explorar compatibilidade';

  @override
  String synastryRemaining(int count) {
    return 'Leituras restantes: $count';
  }

  @override
  String get synastryScreenTitle => 'Compatibilidade de mapas';

  @override
  String get synastryScreenSubtitle =>
      'Compare dois mapas natais com os princípios de Kundli Milan para explorar padrões de compatibilidade entre ambos.';

  @override
  String get synastryOwnChartLabel => 'O seu mapa';

  @override
  String get synastryPartnerChartLabel => 'O outro mapa';

  @override
  String get synastryAddChartAction => 'Adicionar';

  @override
  String get synastryFeatureCompatibilityPoints => 'Pontos de compatibilidade';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Conjunções planetárias';

  @override
  String get synastryFeatureKarmicBonding =>
      'Indicadores de ligação espiritual e cármica';

  @override
  String get synastryFeatureSealedRemedies =>
      'Recomendações astrológicas seladas de The Priest';

  @override
  String get synastryHistoryTitle => 'Pessoas já consultadas';

  @override
  String synastryProfileCapFree(int count) {
    return 'Atingiu o limite de $count perfis (Gratuito).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Passar para Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Atingiu o limite de $count perfis (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'A carregar';

  @override
  String get synastryBirthDateHint => 'DD / MM / AAAA';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Período da leitura';

  @override
  String get synastrySheetTitle => 'Adicionar uma nova pessoa';

  @override
  String get synastrySheetSubtitle =>
      'Introduza os dados de nascimento com exatidão para obter cálculos precisos de compatibilidade Ashtakoota.';

  @override
  String get synastryBirthDateLabel => 'Data de nascimento';

  @override
  String get synastryBirthTimeLabel => 'Hora de nascimento';

  @override
  String get synastrySaveProfile => 'Guardar pessoa';

  @override
  String get synastryPendingTitle => 'A analisar a compatibilidade...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest está a ler e a relacionar os detalhes para preparar uma leitura pessoal para si. Isto pode demorar alguns minutos!';

  @override
  String get synastryPendingPreparationTitle => 'A reunir os detalhes';

  @override
  String get synastryPendingPreparationDescription =>
      'A comparar os vossos dados de compatibilidade';

  @override
  String get synastryPendingPreparationDescription2 =>
      'A organizar os dados de ambos';

  @override
  String get synastryPendingPreparationDescription3 => 'A reunir os dois mapas';

  @override
  String get synastryPendingPreparationDescription4 =>
      'A preparar os dados para a sua leitura';

  @override
  String get synastryPendingNarrativeTitle => 'A ler a vossa compatibilidade';

  @override
  String get synastryPendingNarrativeDescription =>
      'A relacionar os elementos da sua leitura';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'A explorar os pontos de ligação entre ambos';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'A observar semelhanças e diferenças';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'A considerar a forma como se relacionam';

  @override
  String get synastryPendingFinalizationTitle => 'A concluir';

  @override
  String get synastryPendingFinalizationDescription =>
      'O seu resultado ficará guardado nas Notificações';

  @override
  String get synastryPendingLeaveHint =>
      'Pode sair desta página e voltar mais tarde.';

  @override
  String get welcomeToPro => 'Boas-vindas à Astara Pro';

  @override
  String get synastryViewLabel => 'Ver sinastria';

  @override
  String get lifeAspectUnlockReadingButton => 'Desbloquear a leitura completa';

  @override
  String get synastryLockedUnlockButton => 'Desbloquear a carta completa';

  @override
  String get synastryLettersScreenTitle => 'Cartas';

  @override
  String get synastryLettersEmpty =>
      'Ainda não há cartas de compatibilidade. Explore a Sinastria para criar uma.';

  @override
  String get synastryLettersErrorTitle =>
      'Não foi possível carregar as suas cartas.';

  @override
  String get synastryLettersErrorDescription =>
      'Verifique a ligação e tente novamente.';

  @override
  String get synastryLettersRetry => 'Tentar novamente';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Carta de compatibilidade — $intent com $name';
  }

  @override
  String get synastryLetterStateSealed => 'Selada';

  @override
  String get synastryLetterStateOpened => 'Aberta';

  @override
  String get synastryLetterStateLocked =>
      'O seu plano expirou. Renove para desbloquear esta carta.';

  @override
  String get synastryResultScreenTitle => 'Resultado da sinastria';

  @override
  String get synastryResultSealedTitle => 'Toque para abrir a sua leitura';

  @override
  String get synastryResultSealedSubtitle =>
      'Descubra o que as estrelas revelam sobre a vossa ligação.';

  @override
  String get synastryResultOpenErrorTitle =>
      'Não foi possível abrir esta carta.';

  @override
  String get synastryReadingScreenTitle => 'Carta de compatibilidade selada';

  @override
  String get synastryReadingTabOverview => 'Visão geral';

  @override
  String get synastryReadingTabScore => 'Pontuação de compatibilidade';

  @override
  String get synastryReadingHighlightsHeading => 'Destaques da leitura';

  @override
  String get synastryReadingKootaHeading =>
      'Detalhes de Ashta Koota (8 Kootas)';

  @override
  String get synastryReadingLockedTitle => 'Esta carta está bloqueada';

  @override
  String get synastryReadingLockedDescription =>
      'Passe para Pro para voltar a ler esta carta de compatibilidade.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Conjunções próximas';

  @override
  String get synastryReadingOverviewLabel =>
      'Visão geral da sinastria astrológica';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'O seu Ascendente está em $signA\nO Ascendente de $partnerName está em $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Relação entre os regentes dos ascendentes, com $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Mesmo regente';

  @override
  String get synastryLordRelationshipFriend => 'Regentes amigos';

  @override
  String get synastryLordRelationshipEnemy => 'Regentes adversários';

  @override
  String get synastryLordRelationshipNeutral => 'Regentes neutros';

  @override
  String get synastryReadingLagnaSameSign => 'Mesmo signo ascendente';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Percurso das mansões lunares';

  @override
  String get synastryDashaTagSupportive => 'Favorável';

  @override
  String get synastryDashaTagNeutral => 'Neutro';

  @override
  String get synastryDashaTagCaution => 'Cautela';

  @override
  String get synastryDashaJourneyThisYear =>
      'O percurso da vossa relação este ano';

  @override
  String get synastryDashaLevelMajor => 'Principal';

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
  String get synastryConjunctionStrengthExact => 'Excecionalmente forte';

  @override
  String get synastryConjunctionStrengthStrong => 'Forte atração';

  @override
  String get synastryConjunctionStrengthModerate => 'Influência estável';

  @override
  String get synastrySubmissionSuccess => 'Perfil criado com sucesso';

  @override
  String get synastryKootaSocialArchetype => 'Arquétipo social';

  @override
  String get synastryKootaMutualAttractionType => 'Tipo de atração mútua';

  @override
  String get synastryKootaLunarFortuneCycle => 'Ciclo lunar de fortuna';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Tipo de compatibilidade instintiva';

  @override
  String get synastryKootaMentalRapport => 'Afinidade mental';

  @override
  String get synastryKootaTemperamentGroup => 'Grupo de temperamento';

  @override
  String get synastryKootaMoonSignHarmony => 'Harmonia dos signos lunares';

  @override
  String get synastryKootaElementalChannel => 'Canal elemental';

  @override
  String get synastryKootaUnknown => 'Fator de compatibilidade';

  @override
  String get contentReadingLoadFailedTitle =>
      'Não foi possível carregar a sua leitura';

  @override
  String get contentReadingLoadFailedDescription =>
      'Ocorreu um problema. Tente novamente.';

  @override
  String get tryAgain => 'Tentar novamente';

  @override
  String get calendarPersonalPhases => 'Fases pessoais';

  @override
  String get calendarPersonalIntervals => 'Intervalos pessoais originais';

  @override
  String get calendarMuhurtaWindows => 'Horários por finalidade';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count períodos omitidos da citação.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count intervalos omitidos da citação.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Continuar sem a sua hora de nascimento?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Você pode continuar agora. Depois, encontre e aplique sua hora de nascimento em Ciclos para desbloquear seu Mapa da Vida.';

  @override
  String get onboardingUnknownTimeAgree => 'Concordar';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Encontrar hora de nascimento';

  @override
  String get nakshatraAshwini => 'Ashwini (Cura & Renovação)';

  @override
  String get nakshatraBharani => 'Bharani (Sustentação & Transformação)';

  @override
  String get nakshatraKrittika => 'Krittika (Corte & Purificação)';

  @override
  String get nakshatraRohini => 'Rohini (Crescimento & Fertilidade)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Busca & Descoberta)';

  @override
  String get nakshatraArdra => 'Ardra (Tempestade & Transformação)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Renovação & Retorno)';

  @override
  String get nakshatraPushya => 'Pushya (Nutrição & Crescimento)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Abraço & Vínculo)';

  @override
  String get nakshatraMagha => 'Magha (Realeza & Ancestralidade)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Prazer & Criatividade)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Parceria & Compromisso)';

  @override
  String get nakshatraHasta => 'Hasta (Habilidade & Artesanato)';

  @override
  String get nakshatraChitra => 'Chitra (Beleza & Brilho)';

  @override
  String get nakshatraSwati => 'Swati (Independência & Liberdade)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambição & Realização)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Amizade & Devoção)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Liderança & Autoridade)';

  @override
  String get nakshatraMula => 'Mula (Raízes & Origens)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Determinação & Vitória)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Resistência & Triunfo)';

  @override
  String get nakshatraShravana => 'Shravana (Escuta & Aprendizagem)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Riqueza & Ritmo)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Cura & Mistério)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Profundidade & Sabedoria)';

  @override
  String get nakshatraRevati => 'Revati (Prosperidade & Proteção)';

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
