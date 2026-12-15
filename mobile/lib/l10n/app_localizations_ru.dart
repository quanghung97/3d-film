// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Главная';

  @override
  String get homeViewPaywall => 'Посмотреть подписки';

  @override
  String homeGreeting(String name) {
    return 'Здравствуйте, $name!';
  }

  @override
  String get homeGreetingFallback => 'Здравствуйте!';

  @override
  String get homeUpcomingPlay => 'Воспроизвести';

  @override
  String get homeUpcomingTitle => 'Предстоящее событие';

  @override
  String get homeChatWithPriest => 'Поговорить с The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'В ближайшие 3 месяца значимых транзитов нет.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Не удалось загрузить предстоящие транзиты. Попробуйте ещё раз.';

  @override
  String get homeTransitOrbitLabel => 'Хронология транзитов';

  @override
  String get homeTransitOrbitToday => 'Сейчас';

  @override
  String get homeTransitOrbitTimingPast => 'Прошедшие';

  @override
  String get homeTransitOrbitTimingOngoing => 'Текущие';

  @override
  String get homeTransitOrbitTimingFuture => 'Будущие';

  @override
  String get homeTransitOrbitViewDetail => 'Подробнее';

  @override
  String get homeTransitOrbitAsk => 'Спросить об этом транзите';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Дом $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'ВХОД';

  @override
  String get homeTransitMilestoneExact => 'ТОЧНЫЙ АСПЕКТ';

  @override
  String get homeTransitMilestoneExit => 'ВЫХОД';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Ведическая карта',
      'other': 'Карта сидерической астрологии',
    });
    return 'Связь с картой · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'аспект',
      'ingress': 'ингрессию',
      'event': 'событие',
      'other': '$source',
    });
    return '$planet — знак $sign, связь с домом $house через $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Махадаша',
      'antar': 'Антардаша',
      'praty': 'Пратьянтардаша',
      'other': 'Период',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Период',
      'antar': 'Подпериод',
      'praty': 'Малый период',
      'other': 'Период',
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
      other: 'управляет домами $houses',
      many: 'управляет домами $houses',
      few: 'управляет домами $houses',
      one: 'управляет домом $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'положение в натальной карте: дом $house';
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
      'direct': 'Прямая',
      'indirect': 'Косвенная',
      'other': 'Астрологическая',
    });
    return '$_temp0 связь через управителя $lord ($tier), пока $planet проходит знак $sign, дом $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Дом $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Период';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'Почему это важно для вас';

  @override
  String get copy => 'Копировать';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Действует ещё $count дня',
      many: 'Действует ещё $count дней',
      few: 'Действует ещё $count дня',
      one: 'Действует ещё $count день',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Действует в $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Спросить The Priest';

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
    return '$planet: переход из знака $fromSign в знак $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet: вход в знак $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet: начало ретроградного движения в знаке $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet: возобновление прямого движения в знаке $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet — знак $sign. Начинается новая фаза транзита.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet сейчас проходит знак $sign. Связанные с планетой темы — $focus — проявляются через особенности этого знака.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet: переход из положения $fromPosition в положение $toPosition. Это меняет контекст транзита.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet сейчас проходит накшатру $nakshatra. Она придаёт особый оттенок темам планеты: $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra: управитель — $ruler. Влияние управителя $ruler дополняет транзит планеты $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet: пада $division, накшатра $nakshatra. Пада уточняет проявление влияния этой накшатры.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet: переход из накшатры $fromNakshatra в накшатру $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet: вход в накшатру $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet: переход из накшатры $fromNakshatra в накшатру $toNakshatra, знак $sign. Знак остаётся прежним, но темы планеты — $focus — приобретают оттенок накшатры $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet сейчас проходит накшатру $toNakshatra в знаке $sign. Темы планеты — $focus — проявляются через особенности этой накшатры.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra: управитель — $ruler. Влияние управителя $ruler дополняет проявление этого транзита.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet: пада $pada, накшатра $toNakshatra. Это уточняет характер влияния накшатры.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet: переход из пады $fromPada в паду $toPada накшатры $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet: вход в паду $toPada накшатры $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet: смена пады в накшатре $nakshatra.';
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
    return '$planet: переход из пады $fromPada в паду $toPada накшатры $nakshatra, знак $sign. Это более тонкое изменение в пределах одной накшатры, которое меняет проявление тем планеты: $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet: новая пада накшатры $nakshatra, знак $sign. Накшатра остаётся прежней, а её пада уточняет проявление тем планеты: $focus.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Попробуйте осмыслить это изменение через темы, на которые указывает планета.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign направляет дришти на $house-й дом, к планете $aspected в знаке $aspectedSign. Этот аспект напрямую связывает темы планеты $aspecting с темами планеты $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Действует ещё $count ч';
  }

  @override
  String get transitDetailClose => 'Закрыть сведения о транзите';

  @override
  String get transitDetailWesternNorthNode => 'Северный лунный узел';

  @override
  String get transitDetailWesternSouthNode => 'Южный лунный узел';

  @override
  String get transitDetailFocusSun => 'цель, жизненная сила и самовыражение';

  @override
  String get transitDetailFocusMoon =>
      'эмоции, безопасность и привычные реакции';

  @override
  String get transitDetailFocusMercury =>
      'мышление, общение и восприятие информации';

  @override
  String get transitDetailFocusVenus => 'отношения, гармония и личные ценности';

  @override
  String get transitDetailFocusMars =>
      'стремления, действия и использование энергии';

  @override
  String get transitDetailFocusJupiter => 'развитие, убеждения и поиск смысла';

  @override
  String get transitDetailFocusSaturn =>
      'ответственность, ограничения и то, что требует вдумчивого труда';

  @override
  String get transitDetailFocusRahu =>
      'амбиции, внимание и притягивающий вас опыт';

  @override
  String get transitDetailFocusKetu =>
      'освобождение, непривязанность и привычный опыт';

  @override
  String get transitDetailFocusUranus =>
      'перемены, свобода и потребность действовать иначе';

  @override
  String get transitDetailFocusNeptune =>
      'интуиция, идеалы и то, что пока неясно';

  @override
  String get transitDetailFocusPluto =>
      'трансформация, власть и глубокие перемены';

  @override
  String get transitDetailFocusUnknown =>
      'темы, на которые указывает эта планета';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet продолжает движение по знаку $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: вход в знак $sign. Темы планеты — $focus — получают новый контекст.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: вход в знак $sign. Темы планеты — $focus — раскрываются в новом контексте.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: начало ретроградного движения в знаке $sign. Темы планеты — $focus — вновь требуют внимательного рассмотрения.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: начало ретроградного движения в знаке $sign. Это повод внимательнее пересмотреть темы планеты: $focus.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: возобновление прямого движения в знаке $sign. Для тем планеты — $focus — начинается новая фаза.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: возобновление прямого движения в знаке $sign. Темы планеты — $focus — переходят в новую фазу.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet продолжает движение по знаку $sign. Темы планеты — $focus — остаются в контексте того же знака, но акценты транзита меняются.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Есть ли в этой теме что-то, что сейчас стоит пересмотреть внимательнее?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Есть ли в этой теме что-то, что уже готово к движению вперёд?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Замечаете ли вы тонкие изменения в рамках той же общей темы?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Обратите внимание, как меняются акценты при переходе планеты в новую накшатру.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Какая небольшая деталь в этой теме заслуживает большего внимания?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Обратите внимание, как в этой фазе могут иначе проявляться темы планеты: $focus.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign образует аспект к планете $aspected в знаке $aspectedSign. Рост, убеждения и поиск смысла, связанные с планетой $aspecting, встречаются с эмоциями и внутренними реакциями, которые представляет $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign направляет девятый дришти к планете $aspected в знаке $aspectedSign. Рост, убеждения и поиск смысла, связанные с планетой $aspecting, обращены к эмоциям и внутренним реакциям, которые представляет $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Темы $castingFocus взаимодействуют с темами $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Может ли более широкий взгляд помочь вам яснее понять свои чувства?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign объединяют свои влияния. Это делает темы обеих планет одновременно более заметными.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign образуют поддерживающий аспект. Их темы могут дополнять друг друга и создавать возможности для конструктивных действий.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign образуют напряжённый аспект. Различия между их темами становятся заметнее и могут потребовать активного участия.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign образуют гармоничный аспект. Темы этих планет естественным образом поддерживают друг друга.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign представляют противоположные влияния. Этот аспект предлагает ясно увидеть обе стороны и найти равновесие между их темами.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign и $aspected в знаке $aspectedSign образуют аспект, в котором влияния трудно согласовать. Для более слаженного взаимодействия их тем может потребоваться корректировка.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting в знаке $aspectingSign образует аспект к планете $aspected в знаке $aspectedSign. Эта связь одновременно выделяет темы обеих планет.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Когда влияние планеты $aspecting направлено к планете $aspected, какая тема ощущается наиболее заметно?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Когда темы планет $aspecting и $aspected проявляются вместе, что заслуживает большего внимания?';
  }

  @override
  String get transitDetailReadingLabel => 'Значение этого транзита';

  @override
  String get transitDetailGuidanceLabel => 'Небольшая подсказка';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Действует ещё $count мин';
  }

  @override
  String get homeTransitTimingEnded => 'Только что завершился';

  @override
  String get astrologyPlanetSun => 'Солнце';

  @override
  String get astrologyPlanetMoon => 'Луна';

  @override
  String get astrologyPlanetMercury => 'Меркурий';

  @override
  String get astrologyPlanetVenus => 'Венера';

  @override
  String get astrologyPlanetMars => 'Марс';

  @override
  String get astrologyPlanetJupiter => 'Юпитер';

  @override
  String get astrologyPlanetSaturn => 'Сатурн';

  @override
  String get astrologyPlanetRahu => 'Раху';

  @override
  String get astrologyPlanetKetu => 'Кету';

  @override
  String get astrologyPlanetUranus => 'Уран';

  @override
  String get astrologyPlanetNeptune => 'Нептун';

  @override
  String get astrologyPlanetPluto => 'Плутон';

  @override
  String get astrologyPlanetUnknown => 'Небесное тело';

  @override
  String get vedicZodiacSignMesha => 'Меша';

  @override
  String get vedicZodiacSignVrishabha => 'Вришабха';

  @override
  String get vedicZodiacSignMithuna => 'Митхуна';

  @override
  String get vedicZodiacSignKarka => 'Карка';

  @override
  String get vedicZodiacSignSimha => 'Симха';

  @override
  String get vedicZodiacSignKanya => 'Канья';

  @override
  String get vedicZodiacSignTula => 'Тула';

  @override
  String get vedicZodiacSignVrishchika => 'Вришчика';

  @override
  String get vedicZodiacSignDhanu => 'Дхану';

  @override
  String get vedicZodiacSignMakara => 'Макара';

  @override
  String get vedicZodiacSignKumbha => 'Кумбха';

  @override
  String get vedicZodiacSignMeena => 'Мина';

  @override
  String get vedicZodiacSignUnknown => 'раши';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Интенсивность & Преображение)';

  @override
  String get zodiacSignAries => 'Овен';

  @override
  String get zodiacSignTaurus => 'Телец';

  @override
  String get zodiacSignGemini => 'Близнецы';

  @override
  String get zodiacSignCancer => 'Рак';

  @override
  String get zodiacSignLeo => 'Лев';

  @override
  String get zodiacSignVirgo => 'Дева';

  @override
  String get zodiacSignLibra => 'Весы';

  @override
  String get zodiacSignScorpio => 'Скорпион';

  @override
  String get zodiacSignSagittarius => 'Стрелец';

  @override
  String get zodiacSignCapricorn => 'Козерог';

  @override
  String get zodiacSignAquarius => 'Водолей';

  @override
  String get zodiacSignPisces => 'Рыбы';

  @override
  String get zodiacSignUnknown => 'знак зодиака';

  @override
  String get homeRectificationCtaTitle => 'Ректификация';

  @override
  String get homeRectificationCtaSubtitle => 'Уточните время рождения';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Ректификация в этом месяце уже использована';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Вы уже использовали ректификацию в этом месяце. Уточнить время рождения снова можно будет $date в $time.';
  }

  @override
  String get notificationScreenTitle => 'Запечатанный ответ';

  @override
  String get notificationScreenEmpty => 'Запечатанных ответов пока нет';

  @override
  String get notificationNew => 'Новое';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count мин';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count ч';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count дн.';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count нед.';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count мес.';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count г.';
  }

  @override
  String get notificationDetailBannerLabel => 'Сведения об уведомлении';

  @override
  String get notificationDetailClose => 'Закрыть';

  @override
  String routeNotFound(String route) {
    return 'Не найдено: $route';
  }

  @override
  String get lifeMap => 'Карта жизни';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Дом $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Жизненные циклы';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Махадаша',
      'antar': 'Антардаша',
      'other': 'Пратьянтардаша',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Период',
      'antar': 'Подпериод',
      'other': 'Малый период',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'Данных о жизненных циклах пока нет.';

  @override
  String get chartCycleLevelUnavailable =>
      'Для этого уровня цикла данных пока нет.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet · $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Осталось: $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Начнётся через $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Спросить The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Спросите об этом жизненном цикле и получите совет The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'махадаша',
      'antar': 'антардаша',
      'other': 'пратьянтардаша',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Период',
      'antar': 'Подпериод',
      'other': 'Малый период',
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
      'vedic': '$planet · $level',
      'other': '$planet · $level',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return 'Как период $period ($dateRange) влияет на меня?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Как период $period ($dateRange) в рамках периода $majorPeriod влияет на меня?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Как период $period ($dateRange) в рамках подпериода $subPeriod и периода $majorPeriod влияет на меня?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count дня',
      many: 'Осталось $count дней',
      few: 'Осталось $count дня',
      one: 'Остался $count день',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Начнётся через $count дня',
      many: 'Начнётся через $count дней',
      few: 'Начнётся через $count дня',
      one: 'Начнётся через $count день',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Завершён';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Прошло $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Осталось $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 домов';

  @override
  String get chartLifeMapPlanetsTab => '9 планет';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'Накшатра: $name (пада $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'Лунная стоянка: $name (четверть $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'Данных о положении планет пока нет.';

  @override
  String get lifeMapChartEmpty => 'Подробных данных карты пока нет.';

  @override
  String get lifeMapChartFailure =>
      'Не удалось загрузить подробные данные вашей карты.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Не удалось загрузить это описание. Попробуйте ещё раз.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'ВАШ ПЕРВЫЙ ДОМ',
      '2': 'ВАШ ВТОРОЙ ДОМ',
      '3': 'ВАШ ТРЕТИЙ ДОМ',
      '4': 'ВАШ ЧЕТВЁРТЫЙ ДОМ',
      '5': 'ВАШ ПЯТЫЙ ДОМ',
      '6': 'ВАШ ШЕСТОЙ ДОМ',
      '7': 'ВАШ СЕДЬМОЙ ДОМ',
      '8': 'ВАШ ВОСЬМОЙ ДОМ',
      '9': 'ВАШ ДЕВЯТЫЙ ДОМ',
      '10': 'ВАШ ДЕСЯТЫЙ ДОМ',
      '11': 'ВАШ ОДИННАДЦАТЫЙ ДОМ',
      '12': 'ВАШ ДВЕНАДЦАТЫЙ ДОМ',
      'other': 'ВАШ ДОМ',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Знак зодиака';

  @override
  String get houseDetailPlanets => 'Планеты в этом доме';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Спросите о доме $house в вашей карте и получите совет The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Личность · Внешность · Жизненный путь',
      '2': 'Ценности · Ресурсы · Безопасность',
      '3': 'Общение · Обучение · Связи',
      '4': 'Корни · Дом · Принадлежность',
      '5': 'Творчество · Романтика · Радость',
      '6': 'Привычки · Работа · Благополучие',
      '7': 'Партнёрство · Сотрудничество · Обязательства',
      '8': 'Трансформация · Близость · Общие ресурсы',
      '9': 'Убеждения · Познание · Высшее образование',
      '10': 'Направление · Карьера · Ответственность',
      '11': 'Дружба · Сообщество · Стремления',
      '12': 'Внутренний мир · Уединение · Освобождение',
      'other': 'Ваша натальная карта',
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
      'populated': 'где находятся планеты $planets',
      'empty': 'где нет планет',
      'other': 'для которого пока нет данных о планетах',
    });
    return 'Что подчёркивает в моей натальной карте дом $house в знаке $sign, $_temp0?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'В этом доме нет планет.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Данных о планетах в этом доме пока нет.';

  @override
  String get houseDetailUnknownHouse => 'Сведения о доме';

  @override
  String get houseDetailDirect => 'Прямое движение';

  @override
  String get houseDetailRetrograde => 'Ретроградное движение';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Личность и ваше взаимодействие с миром',
      '2': 'Ценности и ваши ресурсы',
      '3': 'Общение и повседневные связи',
      '4': 'Корни и внутренний дом',
      '5': 'Творчество и источники радости',
      '6': 'Повседневный ритм и забота о себе',
      '7': 'Партнёрство и значимые связи',
      '8': 'Трансформация и скрытые глубины',
      '9': 'Убеждения и расширение горизонтов',
      '10': 'Направление и ваше место в мире',
      '11': 'Сообщество и надежды на будущее',
      '12': 'Внутренний мир и умение отпускать',
      'other': 'Более глубокий взгляд на вашу натальную карту',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Первый дом связан с личностью, самопрезентацией и начинаниями. Он помогает заметить, как вы выражаете себя и подходите к новому опыту.',
      '2':
          'Второй дом связан с личными ресурсами, ценностями и чувством безопасности. Он предлагает задуматься о том, что вы создаёте, сохраняете и считаете ценным.',
      '3':
          'Третий дом связан с обучением, общением и ближайшим окружением. Он обращает внимание на то, как вы обмениваетесь идеями и находите свой голос в повседневной жизни.',
      '4':
          'Четвёртый дом связан с домом, корнями и эмоциональной опорой. Он предлагает задуматься о чувстве принадлежности и личном пространстве, где вы ощущаете поддержку.',
      '5':
          'Пятый дом связан с творчеством, привязанностью и удовольствием. Он помогает понять, как вы выражаете себя, играете и находите связь с тем, что для вас значимо.',
      '6':
          'Шестой дом связан с повседневными привычками, работой и заботой. Он помогает заметить, как небольшие привычки поддерживают ваше благополучие и выполнение обязанностей.',
      '7':
          'Седьмой дом связан с близким партнёрством и сотрудничеством. Он обращает внимание на то, как вы строите отношения, договариваетесь и уравновешиваете разные потребности.',
      '8':
          'Восьмой дом связан с глубокими переменами, общими ресурсами и скрытым. Он предлагает задуматься о доверии, близости и развитии в переходные периоды.',
      '9':
          'Девятый дом связан с убеждениями, высшим образованием и широким кругозором. Он предлагает подумать о том, как опыт формирует ваше мировоззрение и чувство смысла.',
      '10':
          'Десятый дом связан с направлением, ответственностью и общественной жизнью. Он помогает осмыслить ваш вклад и путь, который вы постепенно выстраиваете.',
      '11':
          'Одиннадцатый дом связан с дружбой, сообществом и общими стремлениями. Он предлагает задуматься о людях и надеждах, которые связывают вас с большим миром.',
      '12':
          'Двенадцатый дом связан с уединением, внутренним миром и умением отпускать. Он даёт возможность спокойно осмыслить отдых, неразрешённые чувства и неосознанные привычки.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Этот знак связан с инициативой, смелостью и прямотой. В этом доме он предлагает задуматься о том, как вы начинаете новое и действуете ради важного.',
      'taurus':
          'Этот знак связан с устойчивостью, терпением и осязаемыми ценностями. В этом доме он предлагает задуматься о том, что даёт вам опору.',
      'gemini':
          'Этот знак связан с любознательностью, обменом и гибкостью. В этом доме он предлагает задуматься об идеях и разговорах, которые вас увлекают.',
      'cancer':
          'Этот знак связан с заботой, принадлежностью и эмоциональной памятью. В этом доме он предлагает задуматься о том, как вы создаёте чувство безопасности и близости.',
      'leo':
          'Этот знак связан с творчеством, теплом и самовыражением. В этом доме он предлагает задуматься о том, чем вы делитесь уверенно и от всего сердца.',
      'virgo':
          'Этот знак связан с разборчивостью, практической заботой и улучшениями. В этом доме он предлагает задуматься о деталях и привычках, которые вас поддерживают.',
      'libra':
          'Этот знак связан с равновесием, сотрудничеством и справедливостью. В этом доме он предлагает задуматься о том, как вы учитываете разные точки зрения.',
      'scorpio':
          'Этот знак связан с глубиной, доверием и трансформацией. В этом доме он предлагает задуматься о том, что вы готовы понять честнее.',
      'sagittarius':
          'Этот знак связан с познанием, убеждениями и широким взглядом. В этом доме он предлагает задуматься о том, что помогает вам выйти за привычные рамки.',
      'capricorn':
          'Этот знак связан с ответственностью, порядком и постепенным развитием. В этом доме он предлагает задуматься о том, как создать прочную основу, не забывая о своих потребностях.',
      'aquarius':
          'Этот знак связан с независимостью, сообществом и новыми взглядами. В этом доме он предлагает задуматься о связи вашей индивидуальности с общим целым.',
      'pisces':
          'Этот знак связан с воображением, чувствительностью и состраданием. В этом доме он предлагает задуматься о том, как прислушиваться к тонким чувствам, сохраняя здоровые границы.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Жизненная сила • Личность • Цель',
      'moon': 'Эмоции • Инстинкт • Забота',
      'mercury': 'Ум • Общение • Обучение',
      'venus': 'Гармония • Любовь • Ценности',
      'mars': 'Стремление • Смелость • Действие',
      'jupiter': 'Рост • Мудрость • Изобилие',
      'saturn': 'Дисциплина • Структура • Ответственность',
      'rahu': 'Желание • Амбиции • Новые пути',
      'ketu': 'Освобождение • Прозрение • Уроки прошлого',
      'uranus': 'Перемены • Оригинальность • Пробуждение',
      'neptune': 'Воображение • Интуиция • Мечты',
      'pluto': 'Трансформация • Власть • Возрождение',
      'other': 'Ваша натальная карта',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'О планете $planet';
  }

  @override
  String get planetDetailPlacements => 'Положение в вашей карте';

  @override
  String get planetDetailSign => 'Знак зодиака';

  @override
  String get planetDetailDegree => 'Градус';

  @override
  String get planetDetailHouse => 'Дом';

  @override
  String get planetDetailNakshatra => 'Накшатра';

  @override
  String get planetDetailPada => 'Пада';

  @override
  String get planetDetailLunarMansion => 'Лунная стоянка';

  @override
  String get planetDetailQuarter => 'Четверть';

  @override
  String get planetDetailStatus => 'Статус';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return 'Как положение планеты $planet в знаке $sign, доме $house, стоянке $mansion, четверти $quarter влияет на мою натальную карту?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Узнайте, как положение планеты $planet влияет на вашу карту, и получите совет The Priest';
  }

  @override
  String get overview => 'Обзор';

  @override
  String get bottomNavHome => 'Главная';

  @override
  String get bottomNavAsk => 'Спросить';

  @override
  String get bottomNavCalendar => 'Календарь';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarSubtitle => 'Входящие ведические советы';

  @override
  String get calendarTabPersonalized => 'Личный календарь';

  @override
  String get calendarTabJournal => 'Дневник';

  @override
  String get calendarWindowVeryLucky => 'Очень благоприятный час';

  @override
  String get calendarWindowLucky => 'Благоприятный час';

  @override
  String get calendarWindowNeutral => 'Нейтральный час';

  @override
  String get calendarWindowCaution => 'Час осторожности';

  @override
  String get calendarWindowBadLuck => 'Менее подходящий час';

  @override
  String get calendarAskPriest => 'Спросить The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Спросите о своём личном календаре и получите совет The Priest';

  @override
  String get calendarStatusSupportive => 'Благоприятно';

  @override
  String get calendarStatusNeutral => 'Нейтрально';

  @override
  String get calendarStatusCaution => 'Осторожно';

  @override
  String get calendarMonthLoadFailed =>
      'Не удалось загрузить ежедневные рекомендации на этот месяц. Попробуйте ещё раз.';

  @override
  String get calendarPurposeContract => 'Договор';

  @override
  String get calendarPurposeConstruction => 'Строительство';

  @override
  String get calendarPurposeBusiness => 'Бизнес';

  @override
  String get calendarPurposeProperty => 'Недвижимость';

  @override
  String get calendarPurposeWeddings => 'Свадьба';

  @override
  String get calendarPurposeGrandOpening => 'Торжественное открытие';

  @override
  String get calendarPurposeLongTravel => 'Дальняя поездка';

  @override
  String get calendarPurposeLitigation => 'Судебное разбирательство';

  @override
  String get calendarPurposeMedicalTreatment => 'Лечение';

  @override
  String get calendarPurposeStudy => 'Учёба';

  @override
  String get calendarPurposeFinance => 'Финансы';

  @override
  String get calendarPurposeOther => 'Другое';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Не удалось загрузить часы на этот день. Попробуйте ещё раз.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Включите геолокацию, чтобы рассчитать часы для вашего местоположения.';

  @override
  String get calendarMuhurtaEmpty => 'На этот день нет часов для отображения.';

  @override
  String get journalWriteCta => 'Сделать запись в дневнике';

  @override
  String get bottomNavChart => 'Циклы';

  @override
  String get chartTitle => 'Жизненные циклы';

  @override
  String get chartSubtitle => 'Изучите свою жизненную карту';

  @override
  String get chartRectificationHint =>
      'Для более точных толкований уточните время рождения!';

  @override
  String get chartRectificationRequiredHint =>
      'Уточните время рождения, чтобы открыть Карту жизни и Сферы жизни';

  @override
  String get chartSynastryTitle => 'Синастрия';

  @override
  String get chartSynastrySubtitle => 'Карта пары';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Изучаем темы энергии и благополучия в вашей карте',
      'career': 'Изучаем ваши сильные стороны и карьерное направление',
      'finance': 'Изучаем ваше отношение к деньгам и ресурсам',
      'love': 'Изучаем эмоции и отношения в вашей карте',
      'spiritual': 'Изучаем темы смысла и внутреннего развития',
      'other': 'Изучаем общую картину вашей натальной карты',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Соотносим особенности карты с вашим повседневным равновесием',
      'career':
          'Соотносим особенности карты с возможностями профессионального роста',
      'finance':
          'Соотносим особенности карты с вашими финансовыми приоритетами',
      'love': 'Соотносим особенности карты с тем, как вы строите отношения',
      'spiritual': 'Соотносим особенности карты с вашим путём самопознания',
      'other': 'Объединяем основные темы вашей карты',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Собираем рекомендации по заботе о благополучии',
      'career': 'Собираем идеи для вашего карьерного пути',
      'finance': 'Собираем идеи по управлению вашими ресурсами',
      'love': 'Собираем идеи для близости и взаимопонимания',
      'spiritual': 'Собираем идеи для вашего внутреннего пути',
      'other': 'Собираем материал для вашего личного толкования',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Сферы жизни';

  @override
  String get bottomNavProfile => 'Профиль';

  @override
  String get bottomNavFilm => 'Фильм';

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
      'Не удалось загрузить фильм по натальной карте. Попробуйте ещё раз.';

  @override
  String get filmChartUnavailable => 'Ваша карта пока недоступна для Film.';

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
  String get askPriestTitle => 'Спросить The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Сегодня осталось $remaining из $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max символов';
  }

  @override
  String get loadingHide => 'Скрыть загрузку';

  @override
  String get paywallStartWithPro => 'Начать с Pro';

  @override
  String get paywallPlanWeekly => 'На неделю';

  @override
  String get paywallPlanMonthly => 'На месяц';

  @override
  String get paywallPlanAnnual => 'На год';

  @override
  String get paywallAnnualTrial => '3 дня бесплатно';

  @override
  String get welcomeTitle => 'Добро пожаловать';

  @override
  String get welcomeSubtitle => 'Всё необходимое в одном простом приложении.';

  @override
  String get welcomeGetStarted => 'Начать';

  @override
  String get welcomeAlreadyHaveAccount => 'Уже есть аккаунт?';

  @override
  String get welcomeLogIn => 'Войти';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get onboardingGetStarted => 'Начать';

  @override
  String get onboardingSlide1Title => 'Знакомьтесь: The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest объясняет древние знания понятным языком. Чтобы понять его ответы, не нужно разбираться в астрологии или ведической традиции.';

  @override
  String get onboardingSlide2Title => 'Откройте свою судьбу';

  @override
  String get onboardingSlide2Description =>
      'Следите за движением небесных тел и планируйте жизнь, карьеру и отношения';

  @override
  String get onboardingSlide3Title => 'Сокровенные письма';

  @override
  String get onboardingSlide3Description =>
      'Ответы на ваши вопросы в выбранном вами тоне.';

  @override
  String get onboardingSlide4Title => 'Узнайте точное время рождения';

  @override
  String get onboardingSlide4Description =>
      '«Почему астрология будто не про меня?»\nВозможно, время вашего рождения указано неточно. Давайте проверим!';

  @override
  String get onboardingSlide5Title => 'Узнайте, как сочетаются ваши судьбы';

  @override
  String get onboardingSlide5Description =>
      'Исследуйте притяжение, эмоциональные особенности и долгосрочный потенциал отношений с близким человеком.';

  @override
  String get onboardingSlide6Title => 'Выбирайте время по звёздам';

  @override
  String get onboardingSlide6Description =>
      'Действуйте в подходящий момент и используйте благоприятные возможности с помощью ведических рекомендаций.';

  @override
  String get onboardingAstrologyAlignment => 'Астрологическая настройка';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get onboardingProfileTitle => 'Расскажите о себе';

  @override
  String get onboardingYourName => 'Ваше имя *';

  @override
  String get onboardingNamePlaceholder => 'Введите имя';

  @override
  String get onboardingGender => 'Пол *';

  @override
  String get onboardingGenderFemale => 'Женский';

  @override
  String get onboardingGenderMale => 'Мужской';

  @override
  String get onboardingGenderOther => 'Другой';

  @override
  String get onboardingGenderPreferNotToSay => 'Предпочитаю не указывать';

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingCreateBirthChart => 'Создать натальную карту';

  @override
  String get onboardingCompleteFailed =>
      'Не удалось завершить настройку профиля. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get onboardingConsentTitle => 'Прежде чем начать';

  @override
  String get onboardingConsentCardTitle => 'Ведическая мудрость и советы';

  @override
  String get onboardingConsentDescription =>
      'Astara выполняет астрологические расчёты и предлагает толкования на основе сидерической астрологии.\n\nЭтот материал предназначен только для самоанализа и самопознания. Астрология не заменяет медицинские, юридические или финансовые консультации.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Я понимаю, как используются эти расчёты, и принимаю условия персональных духовных рекомендаций.';

  @override
  String get onboardingConsentReadOur => 'Ознакомьтесь с';

  @override
  String get onboardingTermsOfService => 'Условиями использования';

  @override
  String get onboardingConsentAnd => ' и';

  @override
  String get onboardingPrivacyPolicy => 'Политикой конфиденциальности';

  @override
  String get ahaMomentEyebrow => 'Ваше бесплатное астрологическое толкование';

  @override
  String get ahaMomentTitle => 'Первый взгляд';

  @override
  String get ahaMomentQuestionPrefix => 'Вопрос:';

  @override
  String get ahaMomentEmpty =>
      'Первое толкование пока недоступно. Вы можете продолжить знакомство с Astara.';

  @override
  String get ahaMomentCardTitle => 'Астрологическое толкование';

  @override
  String get ahaMomentContent =>
      'В момент вашего рождения положение небесных тел обозначило важный духовный путь в сфере отношений и преданности.\n\nКак говорит The Priest: «То, что вы ищете, тоже ищет вас — со скоростью света».';

  @override
  String get onboardingBirthDateTitle => 'Когда вы родились?';

  @override
  String get onboardingBirthDateCardTitle => 'Книга дней рождения';

  @override
  String get onboardingAddressTitle => 'Где вы родились?';

  @override
  String get onboardingAddressCityLabel => 'Город рождения';

  @override
  String get onboardingAddressSearchHint => 'Найти город';

  @override
  String get onboardingAddressSelect => 'Выбрать';

  @override
  String get onboardingAddressSearchLoading => 'Поиск…';

  @override
  String get onboardingAddressSearchEmpty => 'Города не найдены';

  @override
  String get onboardingAddressSearchError => 'Не удалось загрузить города';

  @override
  String get onboardingBirthTimeTitle => 'Знаете ли вы точное время рождения?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Да, я знаю время рождения';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Точное время рождения помогает рассчитать асцендент и накшатры и открыть полную интерактивную Карту жизни.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'Нет, я не знаю время';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Вы можете продолжить. Позже определите и примените время рождения в разделе «Циклы», чтобы открыть Карту жизни.';

  @override
  String get onboardingBirthTimePickerTitle => 'В какое время вы родились?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'ШАГ 1/2: УТОЧНЕНИЕ';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Время рождения влияет на асцендент (лагну) и другие расчёты карты. Чем точнее данные, тем точнее толкование.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Я не знаю время рождения';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Вы можете продолжить сейчас, а позже уточнить время рождения с помощью ректификации.';

  @override
  String get onboardingInterestsTitle => 'Что вас больше всего интересует?';

  @override
  String get onboardingInterestsDescription =>
      'Выберите сферы жизни, которым хотите уделить внимание. Они определят тему вашего первого бесплатного толкования.';

  @override
  String get onboardingInterestsPrompt =>
      'Это станет вашей основной темой на главной странице.';

  @override
  String get onboardingInterestHealth => 'Здоровье';

  @override
  String get onboardingInterestCareer => 'Карьера';

  @override
  String get onboardingInterestFinance => 'Финансы';

  @override
  String get onboardingInterestSpirituality => 'Духовность';

  @override
  String get onboardingInterestLovePartnership => 'Любовь и партнёрство';

  @override
  String get onboardingInterestFamily => 'Семья';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Фэншуй и образ жизни';

  @override
  String get onboardingReadingVoiceTitle => 'Выберите стиль толкования';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Цифровая родственная душа';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Чутко, тепло и с сочувствием';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Тёплый друг';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Непринуждённо и с поддержкой';

  @override
  String get onboardingReadingVoicePracticalCoachTitle =>
      'Практичный наставник';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'По делу и с упором на действия';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Традиционный джйотиши';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'На основе традиционной ведической астрологии';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Поэтичный рассказчик';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Образно, насыщенно и символично';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Для начинающих';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Просто и понятно';

  @override
  String get onboardingReadingLengthTitle =>
      'Насколько подробные толкования вам нужны?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Кратко';

  @override
  String get onboardingReadingLengthBriefDescription => 'Короткий обзор';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Сбалансированно';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Больше контекста';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Практичный наставник';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'По делу и с упором на действия';

  @override
  String get onboardingTimePickerHour => 'Час';

  @override
  String get onboardingTimePickerMinute => 'Минута';

  @override
  String get onboardingTimePickerPeriod => 'Время суток';

  @override
  String get onboardingTimePickerAm => 'ДП';

  @override
  String get onboardingTimePickerPm => 'ПП';

  @override
  String get onboardingMonthJanuary => 'Январь';

  @override
  String get onboardingMonthFebruary => 'Февраль';

  @override
  String get onboardingMonthMarch => 'Март';

  @override
  String get onboardingMonthApril => 'Апрель';

  @override
  String get onboardingMonthMay => 'Май';

  @override
  String get onboardingMonthJune => 'Июнь';

  @override
  String get onboardingMonthJuly => 'Июль';

  @override
  String get onboardingMonthAugust => 'Август';

  @override
  String get onboardingMonthSeptember => 'Сентябрь';

  @override
  String get onboardingMonthOctober => 'Октябрь';

  @override
  String get onboardingMonthNovember => 'Ноябрь';

  @override
  String get onboardingMonthDecember => 'Декабрь';

  @override
  String get onboardingDatePickerDay => 'День';

  @override
  String get onboardingDatePickerMonth => 'Месяц';

  @override
  String get onboardingDatePickerYear => 'Год';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Выберите способ входа.';

  @override
  String get loginWelcomeSubtitle => 'Поймите себя глубже,';

  @override
  String get loginWelcomeSubtitleEmphasis => 'чем когда-либо прежде';

  @override
  String get loginSignUpWithApple => 'Регистрация через Apple';

  @override
  String get loginSignUpWithGoogle => 'Регистрация через Google';

  @override
  String get loginSignUpWithFacebook => 'Регистрация через Facebook';

  @override
  String get loginContinueWithGoogle => 'Продолжить с Google';

  @override
  String get loginContinueWithFacebook => 'Продолжить с Facebook';

  @override
  String get loginContinueWithApple => 'Продолжить с Apple';

  @override
  String get loginTermsAgreement =>
      'Я принимаю Условия использования и Политику конфиденциальности';

  @override
  String get loginTermsRequired =>
      'Чтобы продолжить, примите Условия использования';

  @override
  String get loginFailedGeneric => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Узнайте больше о своём пути';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Откройте подробные метафизические расчёты и ежедневные гороскопы.';

  @override
  String get proAskPriestDaily => 'Задавайте The Priest 8 вопроса в день';

  @override
  String get proExplorePersonalProfiles =>
      'Сохраните всего 4 профиля синастрии (1 бесплатно + 3 дополнительных с Pro)';

  @override
  String get proDiscoverSynastry =>
      'Исследуйте динамику отношений с помощью синастрии';

  @override
  String get proFreeBirthChartRectification =>
      'Уточняйте натальную карту с бесплатной ректификацией';

  @override
  String get lifetimeAskPriestDaily =>
      'Задавайте The Priest 10 вопросов в день';

  @override
  String get lifetimeExploreProfiles => 'Изучайте до 8 профилей';

  @override
  String get lifetimePayOnceForever => 'Один платёж — доступ навсегда.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Открывайте более глубокие связи с помощью синастрии';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Уточняйте натальную карту с бесплатной ректификацией';

  @override
  String get planTypeMonthly => 'На месяц';

  @override
  String get planTypeAnnual => 'На год';

  @override
  String get billedMonthly => 'Оплата ежемесячно';

  @override
  String get billedAnnual => 'Оплата ежегодно';

  @override
  String get proAstrologer => 'Профессиональный астролог';

  @override
  String startWithProTrial(int days) {
    return 'Начать с Pro ($days дн. пробного доступа)';
  }

  @override
  String get trialCancelAnytime =>
      'Без обязательств. Пробный период можно отменить в настройках в любое время.';

  @override
  String get continueWithFree => 'Продолжить бесплатно';

  @override
  String get paywallTitle => 'Узнайте больше о своём пути';

  @override
  String get paywallBenefit1Title => 'Неограниченный доступ';

  @override
  String get paywallBenefit1Description =>
      'Пользуйтесь всеми функциями без ограничений.';

  @override
  String get paywallBenefit2Title => 'Без рекламы';

  @override
  String get paywallBenefit2Description => 'Ничто не отвлекает от приложения.';

  @override
  String get paywallBenefit3Title => 'Приоритетная поддержка';

  @override
  String get paywallBenefit3Description =>
      'Получайте помощь быстрее, когда она нужна.';

  @override
  String get paywallBenefit4Title => 'Ранний доступ';

  @override
  String get paywallBenefit4Description =>
      'Пробуйте новые функции раньше других.';

  @override
  String get paywallCta => 'Подписаться';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Экономия $amount';
  }

  @override
  String get paywallRestore => 'Восстановить';

  @override
  String get paywallPurchaseSuccess => 'Всё готово!';

  @override
  String get paywallPurchaseFailed => 'Покупка не удалась. Попробуйте ещё раз.';

  @override
  String get paywallNoPurchases => 'Нет покупок для восстановления.';

  @override
  String get apiErrorNetwork => 'Нет подключения к интернету.';

  @override
  String get apiErrorTimeout => 'Время ожидания истекло. Попробуйте ещё раз.';

  @override
  String get apiErrorServer => 'На нашей стороне произошла ошибка.';

  @override
  String get apiErrorUnauthorized => 'Войдите снова.';

  @override
  String get apiErrorForbidden => 'У вас нет доступа к этому действию.';

  @override
  String get apiErrorNotFound => 'Не удалось найти то, что вы ищете.';

  @override
  String get apiErrorValidation => 'Проверьте выделенные поля.';

  @override
  String get apiErrorRateLimited =>
      'Слишком много запросов. Попробуйте немного позже.';

  @override
  String get apiErrorGeneric => 'Что-то пошло не так.';

  @override
  String get welcomeGivingJourneyTitle => 'Начните свой путь добрых дел';

  @override
  String get apiErrorConflict =>
      'Действие недоступно в текущем состоянии. Обновите данные и попробуйте ещё раз.';

  @override
  String get apiErrorLocked =>
      'Это действие временно заблокировано. Попробуйте позже.';

  @override
  String get apiErrorAuthSessionRevoked => 'Ваш сеанс завершён. Войдите снова.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Этот аккаунт удаляется. Попробуйте позже.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Этот способ входа уже привязан к другому аккаунту.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Этот сеанс больше недействителен. Попробуйте ещё раз.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Этот способ входа уже связан с другим аккаунтом.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Вашему аккаунту сейчас недоступна эта функция.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Дневник временно заблокирован из-за слишком большого числа неверных попыток. Попробуйте позже.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Не удалось подтвердить вход через сторонний сервис. Войдите снова.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Срок действия сеанса истёк. Войдите снова.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Ваш сеанс больше недоступен. Войдите снова.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Этот аккаунт стороннего сервиса уже привязан к другому аккаунту.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Нельзя удалить единственный способ входа. Сначала добавьте другой.';

  @override
  String get apiErrorNoPurchases => 'У вас нет покупок для восстановления.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Этот способ оплаты не поддерживается.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Не удалось подтвердить покупку. Попробуйте ещё раз.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Эта покупка больше не действует.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Купленный продукт не соответствует выбранному тарифу.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Не удалось найти тариф подписки для этой покупки.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Слишком много попыток подтверждения покупки. Попробуйте позже.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Платёжный сервис временно недоступен. Попробуйте позже.';

  @override
  String get apiErrorPaymentInvalid => 'Не удалось проверить платёжные данные.';

  @override
  String get apiErrorPaymentPending =>
      'Ваша покупка ещё обрабатывается. Попробуйте немного позже.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Не удалось активировать покупку. Попробуйте ещё раз.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Эта подписка уже привязана к другому аккаунту.';

  @override
  String get apiErrorAffirmationLimit =>
      'Вы достигли дневного лимита обновлений аффирмации.';

  @override
  String get apiErrorPremiumRequired =>
      'Для этой функции нужна подписка Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Вы достигли текущего лимита использования. Попробуйте позже.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Вы достигли лимита историй.';

  @override
  String get apiErrorResourceNotFound =>
      'Этот объект не найден или больше недоступен.';

  @override
  String get apiErrorInvalidResourceState =>
      'Действие недоступно в текущем состоянии объекта.';

  @override
  String get apiErrorTooManyGoals => 'Можно выбрать не более 3 целей.';

  @override
  String get apiErrorGoalTooLong => 'Цель слишком длинная. Сократите её.';

  @override
  String get apiErrorContentTooShort => 'Введите не менее 50 символов.';

  @override
  String get apiErrorStorage =>
      'Не удалось загрузить или открыть файл. Попробуйте ещё раз.';

  @override
  String get apiErrorAiUnavailable =>
      'Сервис толкований временно недоступен. Попробуйте позже.';

  @override
  String get apiErrorJobDispatch =>
      'Не удалось запустить обработку запроса. Попробуйте ещё раз.';

  @override
  String get journalPinSetupTitle => 'Создайте новый PIN-код';

  @override
  String get journalPinSetupDescription =>
      'Выберите PIN-код из 6 цифр для защиты дневника.';

  @override
  String get journalPinConfirmTitle => 'Подтвердите PIN-код';

  @override
  String get journalPinConfirmDescription =>
      'Введите PIN-код ещё раз, чтобы проверить его.';

  @override
  String get journalPinRequiredHint =>
      'PIN-код нужен при каждом открытии дневника.';

  @override
  String get journalPinMismatchError =>
      'PIN-коды не совпадают. Попробуйте ещё раз.';

  @override
  String get journalPinSetupFailedError =>
      'Не удалось установить PIN-код. Попробуйте ещё раз.';

  @override
  String get journalPinDeleteSemantics => 'Удалить цифру';

  @override
  String get journalEnterPinTitle => 'Введите PIN-код';

  @override
  String get journalEnterPinDescription =>
      'Введите PIN-код, чтобы открыть дневник';

  @override
  String get journalSecureLedgerTitle => 'Защита дневника';

  @override
  String get journalProtectedTitle => 'Ваш дневник защищён';

  @override
  String get journalProtectedDescription =>
      'PIN-код создан. Теперь ваши личные записи защищены.';

  @override
  String get journalProtectedCta => 'Открыть дневник';

  @override
  String get journalLockedAppBarTitle => 'Доступ приостановлен';

  @override
  String get journalLockedTitle => 'Дневник заблокирован';

  @override
  String get journalLockedCountdownLabel =>
      'Слишком много неверных попыток. Подождите:';

  @override
  String get journalLockedDescription =>
      'В целях безопасности доступ к дневнику временно заблокирован.';

  @override
  String get journalLockedBackHome => 'На главную';

  @override
  String get journalForgotPin => 'Забыли PIN-код?';

  @override
  String get journalResetPinAppBarTitle => 'Сброс PIN-кода дневника';

  @override
  String get journalResetPinTitle => 'Сбросьте PIN-код';

  @override
  String get journalResetPinDescription =>
      'Войдите снова, чтобы создать новый PIN-код. Он заменит текущий.';

  @override
  String get journalResetPinWarning =>
      'Для защиты вашей конфиденциальности старый PIN-код нельзя восстановить после замены.';

  @override
  String get journalPinWrongError => 'Неверный PIN-код. Попробуйте ещё раз.';

  @override
  String get journalReauthAccountMismatchError =>
      'Вы вошли в другой аккаунт. Используйте аккаунт, дневник которого хотите открыть.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $countString попытки',
      many: 'Осталось $countString попыток',
      few: 'Осталось $countString попытки',
      one: 'Осталась $countString попытка',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Разрешить The Priest читать дневник';

  @override
  String get journalAiOptinSubtitle =>
      'Ваши записи помогут сделать толкования более личными.';

  @override
  String get journalAiOptinConsentTitle =>
      'Разрешить The Priest читать ваш дневник?';

  @override
  String get journalAiOptinConsentDescription =>
      'Разрешить The Priest читать дневник для персонализации толкований? Это разрешение можно отключить в любое время.';

  @override
  String get journalAiOptinConsentAccept => 'Разрешить';

  @override
  String get journalAiOptinConsentDecline => 'Не сейчас';

  @override
  String get journalChangePinTitle => 'Изменить PIN-код дневника';

  @override
  String get journalChangePinCurrentStep => 'Введите текущий PIN-код';

  @override
  String get journalChangePinCurrentDescription =>
      'Подтвердите, что это вы, прежде чем выбрать новый PIN-код.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN-код дневника обновлён';

  @override
  String get journalChangePinUpdatedDescription =>
      'Теперь ваш дневник защищён новым PIN-кодом.';

  @override
  String get journalChangePinUpdatedCta => 'Готово';

  @override
  String get journalChangePinMismatchError =>
      'PIN-коды не совпадают. Введите новый PIN-код ещё раз.';

  @override
  String get journalChangePinWrongCurrentError => 'Текущий PIN-код неверен.';

  @override
  String get journalChangePinSuccess => 'PIN-код дневника изменён.';

  @override
  String get journalChangePinForgotCta => 'Забыли PIN-код?';

  @override
  String get journalReauthExpiredError =>
      'Время подтверждения входа истекло. Войдите снова, чтобы сбросить PIN-код.';

  @override
  String get journalEmptyTitle => 'Ваш дневник ждёт.';

  @override
  String get journalEmptyDescription =>
      'Записывайте мысли, эмоции, сны и размышления. Каждая запись становится частью вашего личного пути.';

  @override
  String get journalEmptyCta => 'Сделать первую запись';

  @override
  String get journalCalendarDayEmpty => 'В этот день записей нет.';

  @override
  String get journalLockedPromptMessage =>
      'Введите PIN-код для доступа к этой функции.';

  @override
  String get journalLockedPromptCta => 'Ввести PIN-код';

  @override
  String get journalLoadFailedMessage => 'Не удалось загрузить дневник.';

  @override
  String get journalRetryCta => 'Попробовать снова';

  @override
  String get journalCalendarWeekdaySu => 'Вс';

  @override
  String get journalCalendarWeekdayMo => 'Пн';

  @override
  String get journalCalendarWeekdayTu => 'Вт';

  @override
  String get journalCalendarWeekdayWe => 'Ср';

  @override
  String get journalCalendarWeekdayTh => 'Чт';

  @override
  String get journalCalendarWeekdayFr => 'Пт';

  @override
  String get journalCalendarWeekdaySa => 'Сб';

  @override
  String get journalCalendarDayEntriesEmpty => 'За этот день записей нет.';

  @override
  String get journalComposeWriteTitle => 'Новая запись';

  @override
  String get journalComposeEditTitle => 'Редактировать запись';

  @override
  String get journalComposeSave => 'Сохранить';

  @override
  String get journalComposeTitlePlaceholder => 'Заголовок';

  @override
  String get journalComposeBodyPlaceholder => 'Напишите, что у вас на душе…';

  @override
  String get journalDetailTitle => 'Просмотр записи';

  @override
  String get journalDetailEditCta => 'Редактировать запись';

  @override
  String get journalDeleteConfirmTitle => 'Удалить запись?';

  @override
  String get journalDeleteConfirmDescription =>
      'Эта запись будет удалена из дневника навсегда. Отменить удаление нельзя.';

  @override
  String get journalDeleteConfirmCancelCta => 'Отмена';

  @override
  String get journalDeleteConfirmCta => 'Удалить';

  @override
  String get journalSaveConfirmTitle => 'Запись сохранена';

  @override
  String get journalSaveConfirmDescription =>
      'Вы сможете вернуться к своим размышлениям в любое время.';

  @override
  String get journalSaveConfirmSaveCta => 'Открыть дневник';

  @override
  String get journalSaveConfirmDiscardCta => 'К списку';

  @override
  String get journalCancelTitle => 'Отменить эту запись?';

  @override
  String get journalCancelDescription =>
      'Если отменить запись, несохранённые изменения будут потеряны.';

  @override
  String get journalCancelKeepWritingCta => 'Продолжить писать';

  @override
  String get journalCancelDiscardCta => 'Отменить запись';

  @override
  String get journalSaveSuccessMessage => 'Ваша запись сохранена.';

  @override
  String get journalBodyCannotBeEmpty => 'Текст записи не может быть пустым.';

  @override
  String get journalTitleCannotBeEmpty =>
      'Заголовок записи не может быть пустым.';

  @override
  String get deleteJournalLabel => 'Удалить запись';

  @override
  String get conversationAskTitle => 'Спросить The Priest';

  @override
  String get conversationAskDescription =>
      'Расскажите, что вас волнует. The Priest обратится к вашей карте, чтобы предложить объяснение и совет.';

  @override
  String get conversationAskPlaceholder => 'Задайте вопрос…';

  @override
  String get conversationAskQuotaExhausted =>
      'Сегодня вы использовали все вопросы. Возвращайтесь завтра.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Сегодня вы использовали все вопросы к The Priest';

  @override
  String get conversationAskQuotaUpgrade =>
      'Перейдите на Astara Pro, чтобы общаться с The Priest и получать личные рекомендации.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Сегодня осталось $remaining/$total вопросов';
  }

  @override
  String get conversationAskSuggestions => 'Не знаете, что спросить?';

  @override
  String get conversationAskSendSemantics => 'Отправить вопрос';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'История, есть непрочитанный ответ';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Чтобы достичь цели, лучше сегодня написать сообщение или встретиться лично?';

  @override
  String get conversationGuideTravelOrSave =>
      'Стоит ли мне в ближайшее время поехать в путешествие или сберечь деньги?';

  @override
  String get conversationGuideExReturn =>
      'Может ли моя бывшая любовь вернуться?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'История';

  @override
  String get conversationQuestionsTitle => 'Вопрос';

  @override
  String get askLetterListTitle => 'Ваши письма';

  @override
  String get askLetterListSubtitle => 'Входящие ведические советы';

  @override
  String get askLetterListToday => 'Сегодня';

  @override
  String get askLetterListYesterday => 'Вчера';

  @override
  String get askLetterListEmpty => 'Здесь появятся ваши письма.';

  @override
  String get askLetterListComposeSemantics => 'Спросить The Priest';

  @override
  String get conversationListEmptyTitle => 'В вашем почтовом ящике пока тихо.';

  @override
  String get conversationListEmptyDescription =>
      'Задайте первый вопрос, чтобы получить ответ The Priest.';

  @override
  String get conversationListStartAsking => 'Задать вопрос';

  @override
  String get conversationSuggestionTopicGeneral => 'Общее';

  @override
  String get conversationSuggestionTopicSelf => 'О себе';

  @override
  String get conversationSuggestionTopicLove => 'Любовь';

  @override
  String get conversationSuggestionTopicSocial => 'Общение';

  @override
  String get conversationSuggestionTopicWork => 'Работа';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Какие неожиданные повороты могут ждать меня на этой неделе и как к ним подготовиться?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Сегодня у меня важное дело. Какие влияния мне помогают?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Как спланировать неделю, чтобы использовать самые благоприятные дни?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'На чём одном мне стоит сосредоточиться, чтобы завтрашний день прошёл хорошо?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Какая тема проходит через мою неделю и чему стоит уделить внимание?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Какие поворотные моменты ждут меня до конца этого года?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Я обдумываю важный жизненный выбор. Когда мне будет легче принять ясное решение?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Хочется куда-нибудь уехать. Какое время года лучше подходит для поездки?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Я думаю начать новую жизнь в другом городе. Подходящее ли сейчас время?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Что стоит учесть, прежде чем обзавестись собственным домом?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Я присматриваюсь к крупной покупке. Стоит решиться или пока подождать?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Хочу обновить внешность. Подходит ли сейчас время для перемен?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'На каком этапе жизни меня ждут наибольший рост и отдача?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Я постоянно оказываюсь в похожих ситуациях. Какой повторяющийся сценарий мне стоит изменить?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Сейчас у меня непростой период. Что поможет его преодолеть?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'В моей жизни сейчас многое меняется. Что может стать опорой?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Сейчас у меня всё хорошо. Как сохранить этот благоприятный период?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Мне не даёт покоя прошлой ночью приснившийся сон. Какой смысл в нём может быть?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Какие небольшие ритуалы или счастливые символы могут поддержать меня на этой неделе?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Чему этот год предлагает мне научиться?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Кто я на самом деле, если отбросить повседневные роли?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Какие природные способности я использую недостаточно и какие привычки мне мешают?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Что поможет мне больше доверять себе и увереннее оставаться собой?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Некоторые стороны себя мне трудно принять. Как с ними примириться?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'В какой сфере жизни мне пора сделать следующий шаг в развитии?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Что приносит мне настоящую радость и как найти для этого больше места?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Я склоняюсь к бесконечным раздумьям над выбором. Как принимать решения легче?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Как отличить интуицию от страхов?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Какая спокойная практика лучше всего поможет успокоить мой ум?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'В какое время дня мне естественнее всего чувствовать внутреннее равновесие?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Моё настроение то поднимается, то падает. Что поможет сохранять устойчивость каждый день?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Мне стало не хватать сил на дела. Как вернуть желание действовать?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Все обязанности кажутся непосильной ношей. Как облегчить её?';

  @override
  String get conversationSuggestionSelfDirection =>
      'В последнее время я не понимаю, куда двигаться. Какой небольшой шаг поможет вернуть направление?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Как мне лучше всего расслабляться после напряжённого дня без вреда для себя?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Какой распорядок дня поможет мне чувствовать себя лучше?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Что в глубине стоит за моим отношением к деньгам?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Что моя натальная карта говорит о моих эмоциональных потребностях?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Как быть добрее к себе, когда я ошибаюсь?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Какие способы заботы о себе лучше всего подходят моей карте?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Какой период моей жизни наиболее благоприятен для глубокой любви?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Может ли любовь прийти в мою жизнь в ближайшие месяцы?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Что ждёт меня в любви в следующие двенадцать месяцев?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Что может мешать мне встретить подходящего человека?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Может ли кто-то рядом испытывать ко мне чувства, которых я не замечаю?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Недавно в моей жизни появился интересный человек. Стоит ли развивать это знакомство?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Может ли мой будущий партнёр уже быть среди знакомых?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Я скрываю свои чувства к одному человеку. Как лучше открыться?';

  @override
  String get conversationSuggestionLoveDate =>
      'Какое свидание поможет нам по-настоящему сблизиться?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Какие качества мне стоит искать в спутнике жизни?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'В чём мы с партнёром естественно сходимся, а в чём сталкиваемся?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Как нам стать ближе и построить более глубокие отношения?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Какие привычки могут незаметно вредить моим отношениям?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Совпадает ли наше с партнёром представление о желанном будущем?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'В последнее время между нами что-то изменилось. Как восстановить близость с партнёром?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Мы то сближаемся, то отдаляемся. Что стоит за этими колебаниями?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Готовы ли мы жить вместе?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Когда в моей жизни может появиться брак?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Чему прошлые отношения могут научить меня о моих потребностях в любви?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'После расставания мне всё ещё больно. Что поможет восстановиться?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Какие отношения меня поддерживают, а какие истощают?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Другие часто меня разочаровывают. Реалистичны ли мои ожидания?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Какое впечатление я произвожу при первой встрече?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Меня пригласили на встречу. Стоит ли идти?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Как решать денежные вопросы с друзьями, не портя дружбу?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Мне нужна поддержка, но трудно попросить о ней. Как это сделать?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'У семьи есть планы на меня, которые мне не подходят. Как рассказать о собственном пути?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Как мне легче заводить новых друзей?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'С какими людьми мне проще всего дружить?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Как мне лучше поддерживать дружбу с дорогими людьми?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'У нас с близким другом произошла ссора. Как всё исправить?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Как улучшить отношения с семьёй?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Как справиться с напряжением в отношениях с родственниками или семьёй партнёра?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Как обозначать границы, не обижая близких?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Почему иногда я чувствую одиночество даже среди людей?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Как яснее выражать другим свои мысли и чувства?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Кто-то проявляет ко мне интерес, но я не испытываю того же. Как мягко сказать об этом?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Подходит ли сейчас время, чтобы вступить в новое сообщество, клуб или группу?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Когда лучше устроить семейную встречу или собраться со старыми друзьями?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Как я могу принести пользу окружающим людям и своему сообществу?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Что я могу сделать в этом году для карьерного роста?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Подходящее ли сейчас время просить о повышении зарплаты?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Текущая работа меня больше не увлекает. Какая деятельность могла бы дать мне чувство смысла?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Не могу решить, остаться на работе или уйти. Что стоит взвесить?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Как сделать следующий поиск работы более успешным?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Как наладить рабочие отношения с руководителем?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Мне предложили более высокую должность, но я переживаю о реакции команды. Как подойти к этому?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Какой стиль руководства мне ближе и как раскрыть сильные стороны команды?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Как сделать так, чтобы на работе услышали мои идеи?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'В каком направлении в целом движется моя карьера в этом году?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Какая работа соответствует моим природным способностям?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Есть ли у меня качества, необходимые для работы на себя?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'У меня есть бизнес-идея. Подходящее ли сейчас время для запуска?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Что стоит обдумать, прежде чем начинать бизнес со знакомым человеком?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'В моём бизнесе сейчас затишье. Что поможет ему восстановиться?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Поможет ли возвращение к учёбе добиться желаемого карьерного роста?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Как учиться с учётом особенностей моего мышления?';

  @override
  String get conversationSuggestionWorkExam =>
      'Скоро важный экзамен. Как сохранить спокойствие и показать лучший результат?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Какие шаги помогут мне чувствовать себя увереннее в финансовом плане?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'У меня есть сбережения. Как подойти к их приумножению?';

  @override
  String get conversationComposeDescription =>
      'Поделитесь тем, что вас волнует. The Priest обратится к вашей карте, чтобы предложить объяснение и совет.';

  @override
  String get conversationComposePlaceholder => 'Введите вопрос…';

  @override
  String get conversationComposeQuoteLabel => 'Вопрос The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Убрать цитату';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Цитата: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Не удалось загрузить беседы.';

  @override
  String get conversationListErrorDescription =>
      'Проверьте подключение и попробуйте ещё раз.';

  @override
  String get conversationListRetry => 'Попробовать снова';

  @override
  String get conversationComposeLocationUnavailable =>
      'Не удалось определить ваше местоположение. Разрешите доступ к геолокации и попробуйте ещё раз.';

  @override
  String get conversationDetailYourLabel => 'Вы';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest читает';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Изучаем вашу карту, чтобы предложить объяснение и совет';

  @override
  String get conversationWaitingReviewingShared =>
      'Внимательно изучаем то, чем вы поделились';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Выясняем, что для вас важно';

  @override
  String get conversationWaitingConnectingInformation =>
      'Сопоставляем предоставленные вами сведения';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Рассматриваем ваш вопрос с разных сторон';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Собираем основные мысли';

  @override
  String get conversationWaitingPreparingAnswer => 'Готовим ответ для вас';

  @override
  String get conversationWaitingReadingChart => 'Изучаем вашу натальную карту';

  @override
  String get conversationWaitingQuestionInChart =>
      'Рассматриваем ваш вопрос в контексте карты';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Связываем элементы вашей натальной карты';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Ищем значимые связи в вашей карте';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Изучаем основные темы вашей натальной карты';

  @override
  String get conversationWaitingChartAndInterest =>
      'Соотносим вашу карту с тем, что для вас важно';

  @override
  String get conversationWaitingChartPerspectives =>
      'Ищем дополнительные ракурсы в вашей натальной карте';

  @override
  String get conversationWaitingChartConsiderations =>
      'Изучаем карту в поисках того, что стоит учесть';

  @override
  String get conversationWaitingDistillingUseful =>
      'Выделяем то, что может быть вам полезно';

  @override
  String get conversationWaitingConnectingContext =>
      'Соотносим выводы с вашей ситуацией';

  @override
  String get conversationWaitingClearExplanation =>
      'Подбираем ясное и понятное объяснение';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Объединяем выводы и рекомендации для вас';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Подбираем рекомендации с учётом вашего рассказа';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Выстраиваем основные мысли ответа';

  @override
  String get conversationDetailIncomplete => 'Неполный ответ';

  @override
  String get conversationDetailGenerationFailed =>
      'Не удалось подготовить ответ.';

  @override
  String get conversationDetailRetryGeneration => 'Спросить снова';

  @override
  String get conversationDetailReconnecting =>
      'Пытаемся восстановить соединение…';

  @override
  String get conversationDetailOffline =>
      'Вы просматриваете сохранённые сообщения. Подключитесь к интернету, чтобы загрузить последний ответ.';

  @override
  String get conversationDetailLoadingOlder => 'Загружаем предыдущие сообщения';

  @override
  String get conversationDetailRetryOlder => 'Попробовать снова';

  @override
  String get conversationDetailJumpToLatest => 'К последним сообщениям';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Не удалось загрузить эту беседу.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Проверьте подключение и попробуйте ещё раз.';

  @override
  String get conversationDetailRetry => 'Попробовать снова';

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
  String get settingsAstrologySystemTitle => 'Астрологическая система';

  @override
  String get settingsNotificationsTitle => 'Уведомления';

  @override
  String get settingsNotificationsStatusChecking => 'Проверяем…';

  @override
  String get settingsNotificationsStatusEnabled => 'Включены';

  @override
  String get settingsNotificationsStatusProvisional =>
      'Предварительно разрешены';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Не настроены';

  @override
  String get settingsNotificationsStatusDisabled => 'Выключены';

  @override
  String get settingsNotificationsStatusUnavailable => 'Недоступны';

  @override
  String get westernDescription =>
      'Сидерическая астрология в современном западном прочтении. В центре внимания — личность, глубина эмоций, отношения и взаимодействие планет';

  @override
  String get westernSystemName => 'Сидерическая астрология';

  @override
  String get vedicDescription =>
      'Ведическая астрология (джйотиш) с акцентом на накшатрах, дашах, жизненных циклах и времени проявления значимых тем';

  @override
  String get settingsReadingVoiceTitle => 'Стиль толкования';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Поэтичный рассказчик';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Выберите образ рассказчика для вашего астрологического толкования';

  @override
  String get settingsReadingDepthTitle => 'Подробность толкования';

  @override
  String get settingsReadingDepthBalanced => 'Сбалансированно';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Выберите степень духовной детализации вашей Карты жизни';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN-код защиты дневника';

  @override
  String get settingsJournalSecurityPinCreate => 'Создать PIN-код';

  @override
  String get settingsJournalSecurityPinChange => 'Изменить PIN-код';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'ПОДПИСКА И КОШЕЛЁК';

  @override
  String get settingsCurrentSubscriptionTitle => 'Текущая подписка';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Бесплатная (активна)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (активна)';

  @override
  String get settingsRestorePurchasesTitle => 'Восстановить покупки';

  @override
  String get settingsLegalsSectionTitle => 'ПРАВОВАЯ ИНФОРМАЦИЯ';

  @override
  String get settingsTermsAndConditionsTitle => 'Условия использования';

  @override
  String get settingsPrivacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get settingsLogoutTitle => 'Выйти';

  @override
  String get settingsDeleteAccountTitle => 'Удалить аккаунт';

  @override
  String get settingsLanguageTitle => 'Язык';

  @override
  String get settingsLanguageOptionEnglish => 'Английский';

  @override
  String get settingsLanguageOptionVietnamese => 'Вьетнамский';

  @override
  String get somethingWentWrong => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get updateSuccess => 'Обновлено.';

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get logoutConfirmDescription =>
      'Вы сможете войти снова в любое время. Ваш дневник и толкования сохранятся.';

  @override
  String get logoutConfirmStay => 'Остаться';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountConfirmDescription =>
      'Ваш аккаунт будет отключён сейчас и окончательно удалён через 30 дней. Чтобы отменить удаление, войдите до истечения этого срока и подтвердите восстановление. Через 30 дней вы потеряете:';

  @override
  String get deleteAccountJournalData =>
      'Все личные записи и заметки в дневнике';

  @override
  String get deleteAccountAskHistory => 'Всю историю астрологических вопросов';

  @override
  String get deleteAccountSubscriptionData => 'Данные подписки';

  @override
  String get deleteAccountPermanently => 'Удалить аккаунт через 30 дней';

  @override
  String get reactivateAccountTitle => 'Восстановить аккаунт?';

  @override
  String get reactivateAccountDescription =>
      'Ваш аккаунт ожидает удаления. Если продолжить, аккаунт будет восстановлен, запрос на удаление отменён, а 30-дневный отсчёт остановлен. Дневник и толкования останутся доступны.';

  @override
  String get reactivateAccountConfirm => 'Восстановить и войти';

  @override
  String get reactivateAccountCancel => 'Оставить удаление в силе';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get deleteAccountSuccess =>
      'Ваш аккаунт отключён и будет удалён через 30 дней.';

  @override
  String get logoutSuccess => 'Вы вышли из аккаунта.';

  @override
  String get conversationLocationPermissionTitle =>
      'Разрешите геолокацию, чтобы спросить The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Ваше местоположение помогает The Priest давать рекомендации с учётом того, где вы находитесь. Вопрос и его описание сохранены здесь и не будут отправлены, пока вы не разрешите доступ к геолокации.';

  @override
  String get conversationLocationPermissionAction => 'Разрешить геолокацию';

  @override
  String get conversationLocationSettingsDescription =>
      'Доступ к геолокации для Astara отключён. Включите его в настройках и вернитесь, чтобы продолжить. Вопрос и его описание останутся здесь до предоставления доступа.';

  @override
  String get onboardingLocationTitle => 'Прежде чем начать';

  @override
  String get onboardingLocationDescription =>
      'Иногда мы можем запрашивать ваше местоположение для более точных толкований. Мы никогда не передаём и не продаём данные о вашем местоположении третьим лицам.';

  @override
  String get onboardingLocationAllow => 'Разрешить';

  @override
  String get onboardingLocationSkip => 'Пока пропустить';

  @override
  String get locationPermissionSettingsTitle => 'Включите доступ к геолокации';

  @override
  String get locationPermissionSettingsDescription =>
      'Геолокация для Astara отключена. Включите её в настройках, чтобы толкования учитывали ваше местоположение.';

  @override
  String get locationPermissionSettingsOpenAction => 'Открыть настройки';

  @override
  String get locationPermissionSettingsDismiss => 'Не сейчас';

  @override
  String get notificationPermissionSettingsTitle => 'Включите уведомления';

  @override
  String get notificationPermissionSettingsDescription =>
      'Уведомления для Astara отключены. Включите их в настройках, чтобы оставаться в курсе.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Открыть настройки';

  @override
  String get rectificationScreenTitle => 'Ректификация времени рождения';

  @override
  String get rectificationIntroParagraph1 =>
      'Точное время рождения помогает повысить точность натальной карты и Карты жизни.';

  @override
  String get rectificationIntroParagraph2 =>
      'Наш ИИ сопоставляет важные события вашей жизни, чтобы определить время рождения, которое лучше всего соответствует имеющимся данным.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Первая ректификация полностью бесплатна.';

  @override
  String get rectificationIntroStartButton => 'Начать';

  @override
  String get rectificationScreeningStepLabel => 'ШАГ 1/2: УТОЧНЕНИЕ';

  @override
  String get rectificationScreeningTitle => 'Знаете ли вы время рождения?';

  @override
  String get rectificationScreeningSubtitle =>
      'Эти сведения помогают ИИ выбрать подходящее направление анализа.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Знаю только примерный интервал';

  @override
  String get rectificationScreeningRangeFromLabel => 'От';

  @override
  String get rectificationScreeningRangeToLabel => 'До';

  @override
  String get rectificationScreeningRangeError =>
      'Интервал должен быть больше 0, но не превышать 4 часа.';

  @override
  String get rectificationScreeningNoteAdd => 'Добавить примечание';

  @override
  String get rectificationScreeningNoteHide => 'Скрыть примечание';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Например: мама говорила, что я родился в обед, примерно с 11:00 до 13:00.';

  @override
  String get rectificationScreeningContinueButton => 'Продолжить';

  @override
  String get rectificationQaStepLabel => 'ШАГ 2/2: СВЕДЕНИЯ';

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
      'Анализируем вашу натальную карту';

  @override
  String get rectificationQaComposerPlaceholder => 'Введите ответ…';

  @override
  String get rectificationQaWaitingLabel => 'The Priest изучает вашу карту';

  @override
  String get rectificationQaQuotaExhausted =>
      'Вы уже использовали ректификацию в этом месяце. Возвращайтесь в следующем месяце, чтобы снова уточнить время рождения.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Бесплатная ректификация для этого аккаунта уже использована. Перейдите на Pro, чтобы снова уточнить время рождения.';

  @override
  String get rectificationQaResultLabel => 'Предварительный результат';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Асцендент / лагна: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Применить';

  @override
  String get rectificationQaResultSkipButton => 'Пропустить';

  @override
  String get rectificationApplySheetTimeLabel => 'Выбранное время рождения';

  @override
  String get rectificationApplySheetWarning =>
      'Вы можете изменить выбранное время в течение 2 дней. Затем карта будет зафиксирована, и для уточнения понадобится новая ректификация.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 дня';

  @override
  String get rectificationApplySheetConfirmButton => 'Подтвердить и применить';

  @override
  String get rectificationApplySheetBackButton => 'Назад';

  @override
  String get rectificationApplyToastSuccess =>
      'Карта жизни открыта! В течение 2 дней можно бесплатно выбрать другой вариант.';

  @override
  String get rectificationSwapCountdownLabel =>
      'Время до окончания редактирования';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days дн.';
  }

  @override
  String get rectificationSwapExplanation =>
      'Двухдневный период бесплатной замены ещё не закончился. Если хотите уточнить время, выберите другой вариант ниже:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'Уверенность: $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Применить новый вариант';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'Или хотите начать заново?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Повторить ректификацию';

  @override
  String get currentSubscriptionTitle => 'Ваша подписка';

  @override
  String get currentSubscriptionSubtitle =>
      'Управляйте тарифом и узнавайте, что в него входит';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro на месяц';

  @override
  String get currentSubscriptionPlanYearly => 'Pro на год';

  @override
  String get currentSubscriptionStatusActive => 'АКТИВНА';

  @override
  String get currentSubscriptionStatusGracePeriod => 'ЛЬГОТНЫЙ ПЕРИОД';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'ПОВТОРНАЯ ПОПЫТКА ОПЛАТЫ';

  @override
  String get currentSubscriptionStatusExpired => 'ИСТЕКЛА';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Следующее продление: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Действует до: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ месяц';

  @override
  String get currentSubscriptionPerYear => '/ год';

  @override
  String get currentSubscriptionThanks =>
      'Ваш доступ Pro полностью активен. Спасибо, что вы с Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'ЧТО ВХОДИТ В PRO';

  @override
  String get currentSubscriptionPurchased =>
      'У вас Pro. Все премиум-функции открыты.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Неограниченные аудиотолкования джйотиши';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Подробные толкования натальной карты';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Приоритетная поддержка и советы астролога';

  @override
  String get vedicProAdFreeEnvironment => 'Без рекламы';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Зашифрованные резервные копии и синхронизация офлайн-дневника';

  @override
  String get journalSignInToReset => 'Войти для сброса';

  @override
  String get journalResetSuccessTitle => 'Ваш PIN-код сброшен';

  @override
  String get journalResetSuccessDescription =>
      'Новый PIN-код готов. Теперь вы можете открыть с ним дневник.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'PIN-код дневника обновлён. При следующем открытии используйте новый код.';

  @override
  String get journalBackToSettings => 'К настройкам';

  @override
  String get userNotAuthenticated => 'Пользователь не авторизован';

  @override
  String get commonSendFailedRetry => 'Не удалось отправить. Повторить';

  @override
  String get commonSending => 'Отправка';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Восстановите доступ';

  @override
  String get recoverCosmicAccessDescription =>
      'Уже покупали Pro с этим аккаунтом App Store или на другом устройстве? Нажмите ниже, чтобы восстановить и подтвердить покупки.';

  @override
  String get synastryWindowOneYear => 'Ближайший год';

  @override
  String get synastryWindowThreeYears => '± 3 года';

  @override
  String get synastryWindowSevenYears => 'Ближайшие 7 лет';

  @override
  String get synastryEmptyProfiles =>
      'Добавьте партнёра, чтобы узнать о вашей совместимости.';

  @override
  String get synastryAddProfile => 'Добавить партнёра';

  @override
  String get synastryIntentLabel => 'Цель отношений';

  @override
  String get synastryIntentLove => 'Любовь';

  @override
  String get synastryIntentFriendship => 'Дружба';

  @override
  String get synastryIntentPartnership => 'Партнёрство';

  @override
  String get synastrySubmit => 'Изучить совместимость';

  @override
  String synastryRemaining(int count) {
    return 'Осталось толкований: $count';
  }

  @override
  String get synastryScreenTitle => 'Совместимость карт';

  @override
  String get synastryScreenSubtitle =>
      'Сравните две натальные карты по принципам кундли-милан, чтобы изучить особенности вашей совместимости.';

  @override
  String get synastryOwnChartLabel => 'Ваша карта';

  @override
  String get synastryPartnerChartLabel => 'Карта партнёра';

  @override
  String get synastryAddChartAction => 'Добавить';

  @override
  String get synastryFeatureCompatibilityPoints => 'Баллы совместимости';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Соединения планет';

  @override
  String get synastryFeatureKarmicBonding =>
      'Показатели духовной и кармической связи';

  @override
  String get synastryFeatureSealedRemedies =>
      'Запечатанные астрологические рекомендации The Priest';

  @override
  String get synastryHistoryTitle => 'Проверенные партнёры';

  @override
  String synastryProfileCapFree(int count) {
    return 'Достигнут лимит профилей: $count (бесплатный тариф).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Перейти на Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Достигнут лимит профилей: $count (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'Загрузка';

  @override
  String get synastryBirthDateHint => 'ДД / ММ / ГГГГ';

  @override
  String get synastryBirthTimeHint => 'ЧЧ : ММ';

  @override
  String get synastryWindowLabel => 'Период толкования';

  @override
  String get synastrySheetTitle => 'Добавить человека';

  @override
  String get synastrySheetSubtitle =>
      'Точно укажите данные рождения для корректного расчёта совместимости по системе аштакута.';

  @override
  String get synastryBirthDateLabel => 'Дата рождения';

  @override
  String get synastryBirthTimeLabel => 'Время рождения';

  @override
  String get synastrySaveProfile => 'Сохранить партнёра';

  @override
  String get synastryPendingTitle => 'Анализируем совместимость…';

  @override
  String get synastryPendingSubtitle =>
      'The Priest изучает и сопоставляет сведения, чтобы подготовить личное толкование для вас. Это может занять несколько минут!';

  @override
  String get synastryPendingPreparationTitle => 'Собираем сведения';

  @override
  String get synastryPendingPreparationDescription =>
      'Сравниваем данные совместимости';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Упорядочиваем сведения о вас обоих';

  @override
  String get synastryPendingPreparationDescription3 => 'Сопоставляем обе карты';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Готовим данные для толкования';

  @override
  String get synastryPendingNarrativeTitle => 'Изучаем вашу совместимость';

  @override
  String get synastryPendingNarrativeDescription =>
      'Связываем элементы толкования';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Изучаем, что вас связывает';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Рассматриваем сходства и различия';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Изучаем ваше взаимодействие';

  @override
  String get synastryPendingFinalizationTitle => 'Завершаем';

  @override
  String get synastryPendingFinalizationDescription =>
      'Результат сохранится в уведомлениях';

  @override
  String get synastryPendingLeaveHint =>
      'Можно покинуть эту страницу и вернуться позже.';

  @override
  String get welcomeToPro => 'Добро пожаловать в Astara Pro';

  @override
  String get synastryViewLabel => 'Посмотреть синастрию';

  @override
  String get lifeAspectUnlockReadingButton => 'Открыть полное толкование';

  @override
  String get synastryLockedUnlockButton => 'Открыть полное письмо';

  @override
  String get synastryLettersScreenTitle => 'Письма';

  @override
  String get synastryLettersEmpty =>
      'Писем о совместимости пока нет. Начните с синастрии.';

  @override
  String get synastryLettersErrorTitle => 'Не удалось загрузить письма.';

  @override
  String get synastryLettersErrorDescription =>
      'Проверьте подключение и попробуйте ещё раз.';

  @override
  String get synastryLettersRetry => 'Попробовать снова';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Письмо о совместимости — $intent, $name';
  }

  @override
  String get synastryLetterStateSealed => 'Запечатано';

  @override
  String get synastryLetterStateOpened => 'Открыто';

  @override
  String get synastryLetterStateLocked =>
      'Срок вашего тарифа истёк. Обновите подписку, чтобы открыть письмо.';

  @override
  String get synastryResultScreenTitle => 'Результат синастрии';

  @override
  String get synastryResultSealedTitle => 'Нажмите, чтобы открыть толкование';

  @override
  String get synastryResultSealedSubtitle =>
      'Узнайте, что звёзды говорят о вашей связи.';

  @override
  String get synastryResultOpenErrorTitle => 'Не удалось открыть это письмо.';

  @override
  String get synastryReadingScreenTitle =>
      'Запечатанное письмо о совместимости';

  @override
  String get synastryReadingTabOverview => 'Обзор';

  @override
  String get synastryReadingTabScore => 'Оценка совместимости';

  @override
  String get synastryReadingHighlightsHeading => 'Главное в толковании';

  @override
  String get synastryReadingKootaHeading => 'Подробности аштакуты (8 кут)';

  @override
  String get synastryReadingLockedTitle => 'Это письмо заблокировано';

  @override
  String get synastryReadingLockedDescription =>
      'Перейдите на Pro, чтобы снова прочитать это письмо о совместимости.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Тесные соединения';

  @override
  String get synastryReadingOverviewLabel => 'Астрологический обзор синастрии';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Ваш асцендент — знак $signA\nАсцендент партнёра $partnerName — знак $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Отношения управителей асцендентов с партнёром $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Общий управитель';

  @override
  String get synastryLordRelationshipFriend => 'Дружественные управители';

  @override
  String get synastryLordRelationshipEnemy => 'Враждебные управители';

  @override
  String get synastryLordRelationshipNeutral => 'Нейтральные управители';

  @override
  String get synastryReadingLagnaSameSign => 'Одинаковый знак асцендента';

  @override
  String get synastryReadingLunarMansionsHeading => 'Путь лунных стоянок';

  @override
  String get synastryDashaTagSupportive => 'Благоприятно';

  @override
  String get synastryDashaTagNeutral => 'Нейтрально';

  @override
  String get synastryDashaTagCaution => 'Осторожно';

  @override
  String get synastryDashaJourneyThisYear => 'Путь ваших отношений в этом году';

  @override
  String get synastryDashaLevelMajor => 'Основной период';

  @override
  String get synastryDashaLevelSub => 'Подпериод';

  @override
  String get synastryDashaLevelSubSub => 'Подподпериод';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count события',
      many: '$count событий',
      few: '$count события',
      one: '$count событие',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Исключительно сильное';

  @override
  String get synastryConjunctionStrengthStrong => 'Сильное притяжение';

  @override
  String get synastryConjunctionStrengthModerate => 'Устойчивое влияние';

  @override
  String get synastrySubmissionSuccess => 'Профиль создан';

  @override
  String get synastryKootaSocialArchetype => 'Социальный архетип';

  @override
  String get synastryKootaMutualAttractionType => 'Тип взаимного притяжения';

  @override
  String get synastryKootaLunarFortuneCycle => 'Лунный цикл удачи';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Тип инстинктивной совместимости';

  @override
  String get synastryKootaMentalRapport => 'Взаимопонимание';

  @override
  String get synastryKootaTemperamentGroup => 'Группа темперамента';

  @override
  String get synastryKootaMoonSignHarmony => 'Гармония лунных знаков';

  @override
  String get synastryKootaElementalChannel => 'Энергетический канал';

  @override
  String get synastryKootaUnknown => 'Фактор совместимости';

  @override
  String get contentReadingLoadFailedTitle => 'Не удалось загрузить толкование';

  @override
  String get contentReadingLoadFailedDescription =>
      'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get calendarPersonalPhases => 'Личные фазы';

  @override
  String get calendarPersonalIntervals => 'Исходные личные интервалы';

  @override
  String get calendarMuhurtaWindows => 'Часы для выбранной цели';

  @override
  String calendarQuoteOmittedHours(int count) {
    return 'В цитату не вошли временные окна: $count.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return 'В цитату не вошли интервалы: $count.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Продолжить без времени рождения?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Вы можете продолжить. Позже определите и примените время рождения в разделе «Циклы», чтобы открыть Карту жизни.';

  @override
  String get onboardingUnknownTimeAgree => 'Согласен';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Определить время рождения';

  @override
  String get nakshatraAshwini => 'Ashwini (Исцеление & Обновление)';

  @override
  String get nakshatraBharani => 'Bharani (Вынашивание & Преображение)';

  @override
  String get nakshatraKrittika => 'Krittika (Отсечение & Очищение)';

  @override
  String get nakshatraRohini => 'Rohini (Рост & Плодородие)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Поиск & Открытие)';

  @override
  String get nakshatraArdra => 'Ardra (Буря & Преображение)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Обновление & Возвращение)';

  @override
  String get nakshatraPushya => 'Pushya (Питание & Рост)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Объятие & Связь)';

  @override
  String get nakshatraMagha => 'Magha (Царственность & Предки)';

  @override
  String get nakshatraPurvaPhalguni =>
      'Purva Phalguni (Удовольствие & Творчество)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Партнёрство & Преданность)';

  @override
  String get nakshatraHasta => 'Hasta (Умение & Мастерство)';

  @override
  String get nakshatraChitra => 'Chitra (Красота & Сияние)';

  @override
  String get nakshatraSwati => 'Swati (Независимость & Свобода)';

  @override
  String get nakshatraVishakha => 'Vishakha (Амбиции & Достижения)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Дружба & Преданность)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Лидерство & Авторитет)';

  @override
  String get nakshatraMula => 'Mula (Корни & Истоки)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Решимость & Победа)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Выносливость & Триумф)';

  @override
  String get nakshatraShravana => 'Shravana (Слушание & Обучение)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Богатство & Ритм)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Исцеление & Тайна)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Глубина & Мудрость)';

  @override
  String get nakshatraRevati => 'Revati (Процветание & Защита)';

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
