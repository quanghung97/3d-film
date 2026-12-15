// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => '홈';

  @override
  String get homeViewPaywall => '구독 안내 보기';

  @override
  String homeGreeting(String name) {
    return '$name님, 안녕하세요!';
  }

  @override
  String get homeGreetingFallback => '안녕하세요!';

  @override
  String get homeUpcomingPlay => '재생';

  @override
  String get homeUpcomingTitle => '다가오는 이벤트';

  @override
  String get homeChatWithPriest => 'The Priest와 대화하기';

  @override
  String get homeUpcomingTransitsEmpty => '앞으로 3개월간 주요 트랜짓이 없어요.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      '다가오는 트랜짓을 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String get homeTransitOrbitLabel => '트랜짓 타임라인';

  @override
  String get homeTransitOrbitToday => '현재';

  @override
  String get homeTransitOrbitTimingPast => '지난 트랜짓';

  @override
  String get homeTransitOrbitTimingOngoing => '진행 중';

  @override
  String get homeTransitOrbitTimingFuture => '다가올 트랜짓';

  @override
  String get homeTransitOrbitViewDetail => '자세히 보기';

  @override
  String get homeTransitOrbitAsk => '이 트랜짓에 대해 질문하기';

  @override
  String homeTransitHouseLabel(int house) {
    return '$house하우스';
  }

  @override
  String get homeTransitMilestoneEntry => '진입';

  @override
  String get homeTransitMilestoneExact => '정확한 시점';

  @override
  String get homeTransitMilestoneExit => '이탈';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': '베다 차트',
      'other': '항성 황도 점성술 차트',
    });
    return '차트와의 연결 · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': '애스펙트',
      'ingress': '진입 이벤트',
      'event': '이벤트',
      'other': '$source',
    });
    return '$sign의 $planet: $_temp0를 통해 $house하우스와 연결돼요.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '마하다샤',
      'antar': '안타르다샤',
      'praty': '프라티안타르다샤',
      'other': '시기',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '주기',
      'antar': '하위 주기',
      'praty': '세부 주기',
      'other': '주기',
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
      other: '$houses하우스를 관장해요',
      one: '$houses하우스를 관장해요',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return '출생 차트 위치: $house하우스';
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
      'direct': '직접적으로',
      'indirect': '간접적으로',
      'other': '차트상으로',
    });
    return '$planet의 $sign 내 $house하우스 통과는 $lord($tier)를 통해 $_temp0 연결돼요.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return '$house하우스: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => '시기';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => '나에게 중요한 이유';

  @override
  String get copy => '복사';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 후 시작',
      one: '1일 후 시작',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return '$time에 시작';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'The Priest에게 질문하기';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$position의 $planet';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet: $fromSign에서 $toSign로 이동했어요.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet: $toSign에 진입했어요.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet: $sign에서 역행을 시작했어요.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet: $sign에서 순행을 재개했어요.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet: $sign에서 트랜짓의 새로운 국면으로 이동 중이에요.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: 현재 $sign에 있으며, 이 별자리의 맥락에서 $focus의 주제를 드러내요.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet: $fromPosition에서 $toPosition로 이동하며 트랜짓의 맥락이 바뀌고 있어요.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet: 현재 $nakshatra를 통과하고 있어요. 이 위치는 $focus의 주제가 표현되는 방식에 또 다른 결을 더해요.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra: $ruler의 지배를 받아요. $ruler의 영향이 $planet의 트랜짓에 또 다른 결을 더해요.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet: $nakshatra의 $division파다에 있어요. 이 영향이 나크샤트라 안에서 표현되는 방식이 더 세밀해져요.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet: $fromNakshatra 나크샤트라에서 $toNakshatra로 이동했어요.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet: $toNakshatra 나크샤트라에 진입했어요.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet: $sign 안에서 $fromNakshatra에서 $toNakshatra로 이동했어요. 별자리는 그대로지만 $focus의 주제에 $toNakshatra의 특성이 더해져요.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet: 현재 $sign 안의 $toNakshatra에 있어요. $focus의 주제가 이 나크샤트라의 특성을 통해 표현돼요.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra: $ruler의 지배를 받아요. $ruler의 영향이 이 트랜짓의 표현에 또 다른 결을 더해요.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet: 현재 $toNakshatra의 $pada파다에 있어요. 이 나크샤트라의 영향이 더 세밀하게 표현돼요.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet: $nakshatra의 $fromPada파다에서 $toPada파다로 이동했어요.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet: $nakshatra의 $toPada파다에 진입했어요.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet: $nakshatra 안에서 파다가 바뀌었어요.';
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
    return '$planet: $sign 내 $nakshatra의 $fromPada파다에서 $toPada파다로 이동했어요. 같은 나크샤트라 안의 미세한 변화로, $focus의 주제가 표현되는 방식이 달라져요.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet: 현재 $sign 내 $nakshatra의 새로운 파다에 있어요. 나크샤트라는 그대로지만 $focus의 주제가 더 세밀하게 표현돼요.';
  }

  @override
  String get transitDetailEventGuidance => '이 변화를 계기로, 이 행성이 부각하는 주제를 돌아보세요.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign에 있는 $aspecting의 $house번째 드리슈티가 $aspectedSign에 있는 $aspected 쪽으로 향해요. 이를 통해 $aspecting의 주제가 $aspected의 주제와 직접 연결돼요.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return '앞으로 $count시간 더 이어져요';
  }

  @override
  String get transitDetailClose => '트랜짓 상세 닫기';

  @override
  String get transitDetailWesternNorthNode => '북쪽 노드';

  @override
  String get transitDetailWesternSouthNode => '남쪽 노드';

  @override
  String get transitDetailFocusSun => '목적, 활력, 자기표현';

  @override
  String get transitDetailFocusMoon => '감정, 안정감, 반응 방식';

  @override
  String get transitDetailFocusMercury => '사고, 소통, 정보 처리 방식';

  @override
  String get transitDetailFocusVenus => '관계, 조화, 소중히 여기는 가치';

  @override
  String get transitDetailFocusMars => '추진력, 행동, 에너지 사용 방식';

  @override
  String get transitDetailFocusJupiter => '성장, 신념, 의미를 찾는 방식';

  @override
  String get transitDetailFocusSaturn => '책임, 한계, 신중히 쌓아야 할 기반';

  @override
  String get transitDetailFocusRahu => '야망, 관심, 끌리는 경험';

  @override
  String get transitDetailFocusKetu => '놓아주기, 집착에서 벗어나기, 익숙해진 것';

  @override
  String get transitDetailFocusUranus => '변화, 자유, 다르게 시도하려는 욕구';

  @override
  String get transitDetailFocusNeptune => '직관, 이상, 아직 분명하지 않은 것';

  @override
  String get transitDetailFocusPluto => '변용, 힘, 깊은 변화';

  @override
  String get transitDetailFocusUnknown => '이 행성이 부각하는 주제';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet: 계속해서 $sign를 통과하고 있어요.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에 진입하며 $focus의 주제가 새로운 맥락으로 이어져요.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에 진입하며 $focus의 주제가 새로운 맥락을 맞이해요.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에서 역행을 시작하며 $focus의 주제를 다시 살펴볼 때가 왔어요.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에서 역행을 시작하며 $focus의 주제를 더 자세히 돌아보게 돼요.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에서 순행을 재개하며 $focus의 주제가 새로운 국면을 맞이해요.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: $sign에서 순행을 재개하며 $focus의 주제가 새로운 국면으로 나아가요.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet: 여전히 $sign를 통과하고 있어요. $focus의 주제는 같은 별자리의 맥락 안에 있지만 강조점이 달라져요.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      '이 주제에서 지금 더 세심하게 돌아볼 부분이 있나요?';

  @override
  String get transitDetailEventGuidanceDirect =>
      '이 주제에서 이제 앞으로 나아갈 준비가 된 부분이 있나요?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      '큰 주제는 같아도 작은 변화가 느껴지나요?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      '행성이 새로운 나크샤트라로 이동하며 강조점이 어떻게 바뀌는지 살펴보세요.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      '이 주제에서 조금 더 관심을 기울일 작은 부분은 무엇인가요?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return '이 시기에 $focus의 주제가 어떻게 다르게 나타나는지 살펴보세요.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting이 $aspectedSign의 $aspected과 연결돼요. $aspecting이 나타내는 성장, 신념, 의미의 주제가 $aspected이 나타내는 감정과 내면의 반응을 만나요.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting이 $aspectedSign의 $aspected을 향해 아홉 번째 드리슈티를 보내요. $aspecting이 나타내는 성장, 신념, 의미의 주제가 $aspected이 나타내는 감정과 내면의 반응을 향해요.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return '$castingFocus의 주제가 $receivingFocus의 주제와 상호작용해요.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      '더 넓은 시각으로 바라보면 지금의 감정을 더 분명히 이해할 수 있을까요?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign에 있는 $aspecting의 영향과 $aspectedSign에 있는 $aspected의 영향이 하나로 모여요. 이 연결로 두 행성의 주제가 동시에 더 두드러져요.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting 및 $aspectedSign의 $aspected 사이에 서로 돕는 관계가 형성돼요. 두 행성의 주제가 협력하며 건설적으로 나아갈 여지를 만드는 경향이 있어요.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting 및 $aspectedSign의 $aspected 사이에 긴장 관계가 형성돼요. 두 행성의 주제 사이의 차이가 뚜렷해지며 더 적극적인 대응이 필요할 수 있어요.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting 및 $aspectedSign의 $aspected 사이에 조화로운 관계가 형성돼요. 두 행성의 주제가 자연스럽게 서로를 뒷받침하는 경향이 있어요.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting의 영향과 $aspectedSign의 $aspected의 영향이 서로 마주해요. 두 영향을 모두 분명히 살피고 주제 사이의 균형을 찾는 일이 중요해져요.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting 및 $aspectedSign의 $aspected 사이에 쉽게 맞물리지 않는 관계가 형성돼요. 두 행성의 주제가 더 잘 어우러지려면 조정이 필요할 수 있어요.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign의 $aspecting 및 $aspectedSign의 $aspected 사이에 연결이 형성돼요. 이 관계는 두 행성의 주제를 동시에 부각해요.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return '$aspecting의 영향이 $aspected 쪽으로 향하는 지금, 어떤 주제가 가장 크게 느껴지나요?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return '$aspecting 및 $aspected의 주제가 함께 드러나는 지금, 어디에 더 관심을 기울이고 싶나요?';
  }

  @override
  String get transitDetailReadingLabel => '이 트랜짓의 의미';

  @override
  String get transitDetailGuidanceLabel => '작은 제안';

  @override
  String homeTransitTimingMinutes(int count) {
    return '앞으로 $count분 더 이어져요';
  }

  @override
  String get homeTransitTimingEnded => '방금 종료';

  @override
  String get astrologyPlanetSun => '태양';

  @override
  String get astrologyPlanetMoon => '달';

  @override
  String get astrologyPlanetMercury => '수성';

  @override
  String get astrologyPlanetVenus => '금성';

  @override
  String get astrologyPlanetMars => '화성';

  @override
  String get astrologyPlanetJupiter => '목성';

  @override
  String get astrologyPlanetSaturn => '토성';

  @override
  String get astrologyPlanetRahu => '라후';

  @override
  String get astrologyPlanetKetu => '케투';

  @override
  String get astrologyPlanetUranus => '천왕성';

  @override
  String get astrologyPlanetNeptune => '해왕성';

  @override
  String get astrologyPlanetPluto => '명왕성';

  @override
  String get astrologyPlanetUnknown => '천체';

  @override
  String get vedicZodiacSignMesha => '메샤';

  @override
  String get vedicZodiacSignVrishabha => '브리샤바';

  @override
  String get vedicZodiacSignMithuna => '미투나';

  @override
  String get vedicZodiacSignKarka => '카르카';

  @override
  String get vedicZodiacSignSimha => '심하';

  @override
  String get vedicZodiacSignKanya => '카니야';

  @override
  String get vedicZodiacSignTula => '툴라';

  @override
  String get vedicZodiacSignVrishchika => '브리슈치카';

  @override
  String get vedicZodiacSignDhanu => '다누';

  @override
  String get vedicZodiacSignMakara => '마카라';

  @override
  String get vedicZodiacSignKumbha => '쿰바';

  @override
  String get vedicZodiacSignMeena => '미나';

  @override
  String get vedicZodiacSignUnknown => '해당 라시';

  @override
  String get purvaBhadrapadaNakshatra => 'Purva Bhadrapada (강렬함 & 변화)';

  @override
  String get zodiacSignAries => '양자리';

  @override
  String get zodiacSignTaurus => '황소자리';

  @override
  String get zodiacSignGemini => '쌍둥이자리';

  @override
  String get zodiacSignCancer => '게자리';

  @override
  String get zodiacSignLeo => '사자자리';

  @override
  String get zodiacSignVirgo => '처녀자리';

  @override
  String get zodiacSignLibra => '천칭자리';

  @override
  String get zodiacSignScorpio => '전갈자리';

  @override
  String get zodiacSignSagittarius => '사수자리';

  @override
  String get zodiacSignCapricorn => '염소자리';

  @override
  String get zodiacSignAquarius => '물병자리';

  @override
  String get zodiacSignPisces => '물고기자리';

  @override
  String get zodiacSignUnknown => '해당 별자리';

  @override
  String get homeRectificationCtaTitle => '출생 시간 보정';

  @override
  String get homeRectificationCtaSubtitle => '출생 시간을 수정해 보세요';

  @override
  String get homeRectificationQuotaBlockedTitle => '이번 달 보정 횟수를 모두 사용했어요';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return '이번 달 보정 횟수를 사용했어요. $date $time에 출생 시간을 다시 보정할 수 있어요.';
  }

  @override
  String get notificationScreenTitle => '봉인된 답장';

  @override
  String get notificationScreenEmpty => '아직 봉인된 답장이 없어요';

  @override
  String get notificationNew => '새 알림';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count분 전';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count시간 전';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count일 전';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count주 전';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count개월 전';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count년 전';
  }

  @override
  String get notificationDetailBannerLabel => '알림 상세';

  @override
  String get notificationDetailClose => '닫기';

  @override
  String routeNotFound(String route) {
    return '찾을 수 없어요: $route';
  }

  @override
  String get lifeMap => '라이프 맵';

  @override
  String lifeMapHouseNumber(int number) {
    return '$number하우스';
  }

  @override
  String get chartLifeCyclesTitle => '인생 주기';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '마하다샤',
      'antar': '안타르다샤',
      'other': '프라티안타르다샤',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '주기',
      'antar': '하위 주기',
      'other': '세부 주기',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => '아직 인생 주기 데이터가 없어요.';

  @override
  String get chartCycleLevelUnavailable => '이 단계의 주기 데이터가 없어요.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return '$duration 남음';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return '$duration 후 시작';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
      one: '1년',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월',
      one: '1개월',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'The Priest에게 질문하기';

  @override
  String get chartCycleAskPriestDescription =>
      '이 인생 주기에 대해 질문하고 The Priest의 조언을 받아보세요.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '마하다샤',
      'antar': '안타르다샤',
      'other': '프라티안타르다샤',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '주기',
      'antar': '하위 주기',
      'other': '세부 주기',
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
    return '$dateRange의 $period는 저에게 어떤 영향을 주나요?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$majorPeriod 안에서 $dateRange의 $period는 저에게 어떤 영향을 주나요?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$majorPeriod의 $subPeriod 안에서 $dateRange의 $period는 저에게 어떤 영향을 주나요?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 남음',
      one: '1일 남음',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 후 시작',
      one: '1일 후 시작',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => '종료';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent% 경과';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent% 남음';
  }

  @override
  String get chartLifeMapHousesTab => '12하우스';

  @override
  String get chartLifeMapPlanetsTab => '9행성';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return '나크샤트라: $name ($pada파다)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return '달의 구역: $name ($quarter분구)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => '아직 행성 배치 정보가 없어요.';

  @override
  String get lifeMapChartEmpty => '아직 차트 상세 정보가 없어요.';

  @override
  String get lifeMapChartFailure => '차트 상세 정보를 불러오지 못했어요.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure => '설명을 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '나의 1하우스',
      '2': '나의 2하우스',
      '3': '나의 3하우스',
      '4': '나의 4하우스',
      '5': '나의 5하우스',
      '6': '나의 6하우스',
      '7': '나의 7하우스',
      '8': '나의 8하우스',
      '9': '나의 9하우스',
      '10': '나의 10하우스',
      '11': '나의 11하우스',
      '12': '나의 12하우스',
      'other': '나의 하우스',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => '별자리';

  @override
  String get houseDetailPlanets => '이 하우스의 행성';

  @override
  String houseDetailAskPriestDescription(String house) {
    return '차트의 $house에 대해 질문하고 The Priest의 조언을 받아보세요';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '정체성 · 외모 · 삶의 방향',
      '2': '가치관 · 자원 · 안정감',
      '3': '소통 · 배움 · 교류',
      '4': '뿌리 · 가정 · 소속감',
      '5': '창의성 · 연애 · 기쁨',
      '6': '일상 · 일 · 건강',
      '7': '동반자 관계 · 협력 · 약속',
      '8': '변용 · 친밀감 · 공유 자원',
      '9': '신념 · 탐구 · 고등 학습',
      '10': '방향 · 커리어 · 책임',
      '11': '우정 · 공동체 · 포부',
      '12': '내면 · 고독 · 놓아주기',
      'other': '나만의 출생 차트',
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
      'populated': '$planets 행성이 있는 상태에서',
      'empty': '머무는 행성이 없는 상태에서',
      'other': '행성 정보를 알 수 없는 상태에서',
    });
    return '$sign의 $house는 $_temp0 제 출생 차트의 무엇을 부각하나요?';
  }

  @override
  String get houseDetailPlanetsEmpty => '이 하우스에는 행성이 없어요.';

  @override
  String get houseDetailPlanetsUnavailable => '이 하우스의 행성 정보가 아직 없어요.';

  @override
  String get houseDetailUnknownHouse => '하우스 상세';

  @override
  String get houseDetailDirect => '순행';

  @override
  String get houseDetailRetrograde => '역행';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '정체성과 세상을\n마주하는 방식',
      '2': '가치관과 쌓아가는 자원',
      '3': '소통과 일상의 관계',
      '4': '뿌리와 마음속 안식처',
      '5': '창의성과 기쁨을 주는 것',
      '6': '일상의 리듬과 자기 돌봄',
      '7': '동반자 관계와 의미 있는 연결',
      '8': '변용과 그 이면',
      '9': '신념과 시야의 확장',
      '10': '방향과 세상 속 나의 자리',
      '11': '공동체와 미래에 대한 희망',
      '12': '내면과 놓아주기',
      'other': '출생 차트 자세히 살펴보기',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '1하우스는 정체성, 존재감, 시작하는 방식을 다뤄요. 자신을 표현하고 새로운 경험에 다가가는 모습을 살펴보세요.',
      '2': '2하우스는 개인의 자원, 가치관, 안정감을 다뤄요. 무엇을 쌓고 지키며 가치 있게 여기는지 돌아볼 수 있어요.',
      '3': '3하우스는 배움, 소통, 가까운 관계를 다뤄요. 일상에서 생각을 나누고 자신의 목소리를 찾는 방식에 주목해 보세요.',
      '4': '4하우스는 가정, 뿌리, 정서적 기반을 다뤄요. 소속감과 지지받는 느낌을 주는 사적인 공간을 돌아보세요.',
      '5': '5하우스는 창의성, 애정, 즐거움을 다뤄요. 자신을 표현하고 놀이를 즐기며 의미 있는 것과 연결되는 방식을 살펴보세요.',
      '6': '6하우스는 일상 습관, 일, 돌봄을 다뤄요. 작은 습관이 건강과 책임을 어떻게 뒷받침하는지 살펴보세요.',
      '7':
          '7하우스는 가까운 동반자 관계와 협력을 다뤄요. 타인을 만나고 약속하며 서로 다른 필요의 균형을 맞추는 방식에 주목해 보세요.',
      '8':
          '8하우스는 깊은 변화, 공유 자원, 드러나지 않은 것을 다뤄요. 신뢰, 친밀감, 전환기를 거치며 성장하는 방식을 돌아볼 수 있어요.',
      '9': '9하우스는 신념, 고등 학습, 넓은 시야를 다뤄요. 경험이 관점과 의미에 대한 감각을 어떻게 빚는지 생각해 보세요.',
      '10': '10하우스는 방향, 책임, 사회생활을 다뤄요. 자신이 기여하는 바와 오랜 시간 발전시키고 싶은 길을 살펴보세요.',
      '11': '11하우스는 우정, 공동체, 함께하는 포부를 다뤄요. 더 넓은 세상과 연결해 주는 사람들과 희망을 돌아보세요.',
      '12':
          '12하우스는 고독, 내면, 놓아주기를 다뤄요. 휴식, 정리되지 않은 감정, 의식 아래의 패턴을 차분히 돌아볼 수 있어요.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries': '주도성, 용기, 솔직한 표현이 두드러져요. 이 하우스에서 중요한 일을 시작하고 행동에 옮기는 방식을 돌아보세요.',
      'taurus': '꾸준함, 인내, 실질적인 가치가 두드러져요. 이 하우스에서 안정을 느끼게 해주는 것이 무엇인지 돌아보세요.',
      'gemini': '호기심, 교류, 적응력이 두드러져요. 이 하우스에서 탐구하는 생각과 대화를 돌아보세요.',
      'cancer': '돌봄, 소속감, 감정의 기억이 두드러져요. 이 하우스에서 안전함과 유대감을 만드는 방식을 돌아보세요.',
      'leo': '창의성, 따뜻함, 자기표현이 두드러져요. 이 하우스에서 자신감과 진심을 담아 나누는 것이 무엇인지 돌아보세요.',
      'virgo': '분별력, 실질적인 돌봄, 개선이 두드러져요. 이 하우스에서 자신을 뒷받침하는 세부 사항과 습관을 돌아보세요.',
      'libra': '균형, 협력, 공정함이 두드러져요. 이 하우스에서 다양한 관점을 받아들이는 방식을 돌아보세요.',
      'scorpio': '깊이, 신뢰, 변용이 두드러져요. 이 하우스에서 더 솔직하게 이해할 준비가 된 것이 무엇인지 돌아보세요.',
      'sagittarius':
          '탐구, 신념, 넓은 시각이 두드러져요. 이 하우스에서 익숙한 한계를 넘어 성장하도록 돕는 것을 돌아보세요.',
      'capricorn':
          '책임, 체계, 꾸준한 성장이 두드러져요. 이 하우스에서 자신의 필요를 놓치지 않으며 오래갈 기반을 다지는 방식을 돌아보세요.',
      'aquarius':
          '독립성, 공동체, 새로운 시각이 두드러져요. 이 하우스에서 개성이 더 큰 전체와 연결되는 방식을 돌아보세요.',
      'pisces':
          '상상력, 섬세함, 연민이 두드러져요. 이 하우스에서 건강한 경계를 지키면서 미묘한 감정에 귀 기울이는 방식을 돌아보세요.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': '활력 • 정체성 • 목적',
      'moon': '감정 • 본능 • 돌봄',
      'mercury': '사고 • 소통 • 배움',
      'venus': '조화 • 사랑 • 가치관',
      'mars': '추진력 • 용기 • 행동',
      'jupiter': '성장 • 지혜 • 풍요',
      'saturn': '절제 • 체계 • 책임',
      'rahu': '욕망 • 야망 • 새로운 길',
      'ketu': '놓아주기 • 통찰 • 과거의 배움',
      'uranus': '변화 • 독창성 • 각성',
      'neptune': '상상력 • 직관 • 꿈',
      'pluto': '변용 • 힘 • 재탄생',
      'other': '나만의 출생 차트',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return '$planet 알아보기';
  }

  @override
  String get planetDetailPlacements => '나의 배치';

  @override
  String get planetDetailSign => '별자리';

  @override
  String get planetDetailDegree => '도수';

  @override
  String get planetDetailHouse => '하우스';

  @override
  String get planetDetailNakshatra => '나크샤트라';

  @override
  String get planetDetailPada => '파다';

  @override
  String get planetDetailLunarMansion => '달의 구역';

  @override
  String get planetDetailQuarter => '분구';

  @override
  String get planetDetailStatus => '상태';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$sign의 $house, $mansion, $quarter에 있는 $planet의 위치는 제 출생 차트에 어떤 영향을 주나요?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return '$planet의 배치가 차트에 주는 영향을 살펴보고 The Priest의 조언을 받아보세요';
  }

  @override
  String get overview => '요약';

  @override
  String get bottomNavHome => '홈';

  @override
  String get bottomNavAsk => '질문';

  @override
  String get bottomNavCalendar => '달력';

  @override
  String get calendarTitle => '달력';

  @override
  String get calendarSubtitle => '베다 점성술 조언함';

  @override
  String get calendarTabPersonalized => '맞춤 달력';

  @override
  String get calendarTabJournal => '일기';

  @override
  String get calendarWindowVeryLucky => '매우 좋은 시간';

  @override
  String get calendarWindowLucky => '좋은 시간';

  @override
  String get calendarWindowNeutral => '무난한 시간';

  @override
  String get calendarWindowCaution => '주의할 시간';

  @override
  String get calendarWindowBadLuck => '덜 적합한 시간';

  @override
  String get calendarAskPriest => 'The Priest에게 질문하기';

  @override
  String get calendarAskPriestCaption => '맞춤 달력에 대해 질문하고 The Priest의 조언을 받아보세요';

  @override
  String get calendarStatusSupportive => '도움이 되는 흐름';

  @override
  String get calendarStatusNeutral => '무난함';

  @override
  String get calendarStatusCaution => '주의';

  @override
  String get calendarMonthLoadFailed => '이번 달의 일별 조언을 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String get calendarPurposeContract => '계약';

  @override
  String get calendarPurposeConstruction => '건설';

  @override
  String get calendarPurposeBusiness => '사업';

  @override
  String get calendarPurposeProperty => '부동산';

  @override
  String get calendarPurposeWeddings => '결혼식';

  @override
  String get calendarPurposeGrandOpening => '개업';

  @override
  String get calendarPurposeLongTravel => '장거리 여행';

  @override
  String get calendarPurposeLitigation => '소송';

  @override
  String get calendarPurposeMedicalTreatment => '치료';

  @override
  String get calendarPurposeStudy => '학업';

  @override
  String get calendarPurposeFinance => '재정';

  @override
  String get calendarPurposeOther => '기타';

  @override
  String get calendarMuhurtaLoadFailed => '이날의 시간대를 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String get calendarMuhurtaNoLocation => '현재 위치에 맞는 시간대를 계산하려면 위치를 켜주세요.';

  @override
  String get calendarMuhurtaEmpty => '이날 표시할 시간대가 없어요.';

  @override
  String get journalWriteCta => '일기 쓰기';

  @override
  String get bottomNavChart => '주기';

  @override
  String get chartTitle => '인생 주기';

  @override
  String get chartSubtitle => '나의 인생 차트 살펴보기';

  @override
  String get chartRectificationHint => '더 정확한 해석을 위해 출생 시간을 수정해 보세요!';

  @override
  String get chartRectificationRequiredHint =>
      '라이프 맵과 삶의 영역을 보려면 출생 시간을 수정해 주세요';

  @override
  String get chartSynastryTitle => '시너스트리';

  @override
  String get chartSynastrySubtitle => '두 사람의 차트';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '차트에서 에너지와 건강의 주제를 살펴보고 있어요',
      'career': '강점과 커리어 방향을 살펴보고 있어요',
      'finance': '돈과 자원을 대하는 방식을 살펴보고 있어요',
      'love': '차트의 감정과 관계 주제를 살펴보고 있어요',
      'spiritual': '의미와 내면의 성장에 관한 주제를 살펴보고 있어요',
      'other': '출생 차트의 전체적인 모습을 살펴보고 있어요',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '차트의 패턴을 일상의 균형과 연결하고 있어요',
      'career': '차트의 패턴을 직장에서 성장할 기회와 연결하고 있어요',
      'finance': '차트의 패턴을 재정적 우선순위와 연결하고 있어요',
      'love': '차트의 패턴을 관계를 맺는 방식과 연결하고 있어요',
      'spiritual': '차트의 패턴을 자신을 알아가는 여정과 연결하고 있어요',
      'other': '차트의 주요 주제를 한데 모으고 있어요',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '건강을 돌보는 데 도움이 될 관점을 모으고 있어요',
      'career': '커리어 여정에 도움이 될 관점을 모으고 있어요',
      'finance': '자원 관리에 도움이 될 관점을 모으고 있어요',
      'love': '유대감과 이해에 관한 관점을 모으고 있어요',
      'spiritual': '내면의 여정에 도움이 될 관점을 모으고 있어요',
      'other': '맞춤 해석에 담을 관점을 모으고 있어요',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => '삶의 영역';

  @override
  String get bottomNavProfile => '프로필';

  @override
  String get bottomNavFilm => '영화';

  @override
  String get filmYourSky => '나의 하늘';

  @override
  String get filmOverviewTitle => '나의 정보로 만든 출생 차트.';

  @override
  String get filmExploreHint =>
      'ASC나 행성을 탭해 위치를 확인하세요. 별자리 기호나 하우스 번호를 탭하거나 탐색에서 모든 정보를 확인할 수 있어요.';

  @override
  String get filmViewAspect => '각 관계 보기';

  @override
  String get filmHideAspect => '각 관계 숨기기';

  @override
  String get filmAskNow => '지금 질문하기';

  @override
  String get filmViewOverview => '개요 보기';

  @override
  String get filmImageInformation => '이미지 정보';

  @override
  String get filmExploreMenu => '탐색';

  @override
  String get filmSidebarBirthChart => '출생 차트';

  @override
  String get filmSettingsTitle => '설정';

  @override
  String get filmSettingsVoice => '영상 음성';

  @override
  String get filmSettingsStyle => '영상 스타일';

  @override
  String get filmLineColor => '선 색상';

  @override
  String get filmPreferenceChange => '변경';

  @override
  String get filmLineGreen => '초록';

  @override
  String get filmLineBlue => '파랑';

  @override
  String get filmLineWhite => '흰색';

  @override
  String get filmLinePink => '분홍';

  @override
  String get filmVoiceDownloadStay => '음성을 다운로드 중입니다. 이 화면에서 기다려 주세요.';

  @override
  String get filmVoiceTitle => '필름 음성';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => '음성 팩을 확인하는 중…';

  @override
  String filmVoiceDownloadSize(String size) {
    return '$size MB를 다운로드하면 이 음성을 오프라인에서 사용할 수 있습니다.';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return '다운로드 중… $progress';
  }

  @override
  String get filmVoiceInstalled => '다음 필름 재생부터 사용할 수 있습니다.';

  @override
  String get filmVoiceDownloadFailed =>
      '다운로드를 완료하지 못했습니다. 연결 상태나 남은 저장 공간을 확인해 주세요.';

  @override
  String get filmVoicePreviewFailed => '이 기기에서 음성 샘플을 재생할 수 없습니다.';

  @override
  String get filmVoiceRemoveFailed => '음성 팩을 삭제할 수 없습니다.';

  @override
  String get filmVoiceDownload => '음성 다운로드';

  @override
  String get filmVoicePreview => '샘플 듣기';

  @override
  String get filmVoiceStopPreview => '샘플 중지';

  @override
  String get filmVoiceRemove => '음성 팩 삭제';

  @override
  String get filmVoiceClose => '닫기';

  @override
  String get filmVoiceSample =>
      '출생 차트마다 다른 관점을 보여 줍니다. 10월 15일, 밤하늘을 올려다보며 목성을 찾아보세요.';

  @override
  String get filmGenerationFailed => '출생 차트의 영상을 생성할 수 없어요. 다시 시도해 주세요.';

  @override
  String get filmInvalidManifest =>
      '영상 데이터를 읽을 수 없거나 출생 차트와 일치하지 않아요. 다시 시도해 주세요.';

  @override
  String get filmServiceUnavailable => '영상 서비스가 일시적으로 중단되었어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get filmLoadFailed => '차트 필름을 불러오지 못했습니다. 다시 시도해 주세요.';

  @override
  String get filmChartUnavailable => 'Film에 사용할 차트가 아직 없습니다.';

  @override
  String get filmNarrationPreparing => '내레이션을 준비하고 있어요. 음성이 준비되면 영상이 재생됩니다.';

  @override
  String get filmGenerating => '영상을 만들고 있어요. 준비되면 자동으로 재생됩니다.';

  @override
  String get filmNarrationFailed => '내레이션을 준비하지 못했어요. 다시 시도를 눌러 주세요.';

  @override
  String get askPriestTitle => 'The Priest에게 질문하기';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return '오늘 $limit회 중 $remaining회 남음';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max자';
  }

  @override
  String get loadingHide => '로딩 숨기기';

  @override
  String get paywallStartWithPro => 'Pro로 시작';

  @override
  String get paywallPlanWeekly => '주간';

  @override
  String get paywallPlanMonthly => '월간';

  @override
  String get paywallPlanAnnual => '연간';

  @override
  String get paywallAnnualTrial => '3일 무료 체험';

  @override
  String get welcomeTitle => '환영해요';

  @override
  String get welcomeSubtitle => '필요한 모든 것을 하나의 간편한 앱에서 만나보세요.';

  @override
  String get welcomeGetStarted => '시작하기';

  @override
  String get welcomeAlreadyHaveAccount => '이미 계정이 있나요?';

  @override
  String get welcomeLogIn => '로그인';

  @override
  String get onboardingSkip => '건너뛰기';

  @override
  String get onboardingNext => '다음';

  @override
  String get onboardingGetStarted => '시작하기';

  @override
  String get onboardingSlide1Title => 'The Priest를 만나보세요';

  @override
  String get onboardingSlide1Description =>
      'The Priest는 오래된 지혜를 친근한 말로 전해요. 점성술이나 베다 지식이 없어도 내용을 쉽게 이해할 수 있어요.';

  @override
  String get onboardingSlide2Title => '나의 운명을 알아보세요';

  @override
  String get onboardingSlide2Description => '천체의 움직임을 살피며 삶과 커리어, 연애를 계획해 보세요';

  @override
  String get onboardingSlide3Title => '별이 전하는 편지';

  @override
  String get onboardingSlide3Description => '질문과 선호하는 말투에 맞춘 답변을 받아보세요.';

  @override
  String get onboardingSlide4Title => '정확한 출생 시간 찾기';

  @override
  String get onboardingSlide4Description =>
      '“왜 점성술 해석이 저와 맞지 않을까요?”\n출생 시간이 다를 수도 있어요. 함께 찾아보세요!';

  @override
  String get onboardingSlide5Title => '두 사람의 인연 알아보기';

  @override
  String get onboardingSlide5Description =>
      '특별한 사람과의 끌림, 감정 패턴, 장기적인 가능성을 살펴보세요.';

  @override
  String get onboardingSlide6Title => '별의 흐름에 맞는 타이밍';

  @override
  String get onboardingSlide6Description =>
      '베다 점성술의 조언을 바탕으로 자신 있게 때에 맞춰 행동하고 좋은 기회를 잡아보세요.';

  @override
  String get onboardingAstrologyAlignment => '점성술 설정';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get onboardingProfileTitle => '자신에 대해 알려주세요';

  @override
  String get onboardingYourName => '이름 *';

  @override
  String get onboardingNamePlaceholder => '이름을 입력해 주세요';

  @override
  String get onboardingGender => '성별 *';

  @override
  String get onboardingGenderFemale => '여성';

  @override
  String get onboardingGenderMale => '남성';

  @override
  String get onboardingGenderOther => '기타';

  @override
  String get onboardingGenderPreferNotToSay => '응답하지 않음';

  @override
  String get onboardingContinue => '계속';

  @override
  String get onboardingCreateBirthChart => '출생 차트 만들기';

  @override
  String get onboardingCompleteFailed =>
      '프로필을 완성하지 못했어요. 연결 상태를 확인하고 다시 시도해 주세요.';

  @override
  String get onboardingConsentTitle => '시작하기 전에';

  @override
  String get onboardingConsentCardTitle => '베다의 지혜와 조언';

  @override
  String get onboardingConsentDescription =>
      'Astara는 항성 황도 점성술 체계를 바탕으로 점성술 계산과 해석을 제공해요.\n\n이 콘텐츠는 자기 성찰과 개인적인 탐구를 위한 것이에요. 점성술은 의학, 법률, 재정에 관한 전문적인 조언을 대신할 수 없어요.';

  @override
  String get onboardingConsentAcknowledgement =>
      '계산 결과가 어떻게 사용되는지 이해했으며, 맞춤형 영적 조언에 관한 약관에 동의해요.';

  @override
  String get onboardingConsentReadOur => '다음을 읽어주세요: ';

  @override
  String get onboardingTermsOfService => '이용약관';

  @override
  String get onboardingConsentAnd => ' 및 ';

  @override
  String get onboardingPrivacyPolicy => '개인정보 처리방침';

  @override
  String get ahaMomentEyebrow => '무료 맞춤 별자리 해석';

  @override
  String get ahaMomentTitle => '처음 만나는 나의 이야기';

  @override
  String get ahaMomentQuestionPrefix => '질문:';

  @override
  String get ahaMomentEmpty => '아직 첫 해석이 준비되지 않았어요. 계속해서 Astara를 둘러볼 수 있어요.';

  @override
  String get ahaMomentCardTitle => '점성술 해석';

  @override
  String get ahaMomentContent =>
      '태어난 바로 그 순간, 천체의 배치는 관계와 헌신의 하우스에서 깊은 영적 여정을 열었어요.\n\nThe Priest의 지혜는 이렇게 전해요. “당신이 찾는 것 역시 빛의 속도로 당신을 찾고 있어요.”';

  @override
  String get onboardingBirthDateTitle => '언제 태어났나요?';

  @override
  String get onboardingBirthDateCardTitle => '탄생일의 책';

  @override
  String get onboardingAddressTitle => '어디에서 태어났나요?';

  @override
  String get onboardingAddressCityLabel => '태어난 도시';

  @override
  String get onboardingAddressSearchHint => '도시 검색';

  @override
  String get onboardingAddressSelect => '선택';

  @override
  String get onboardingAddressSearchLoading => '검색 중...';

  @override
  String get onboardingAddressSearchEmpty => '검색된 도시가 없어요';

  @override
  String get onboardingAddressSearchError => '도시를 불러올 수 없어요';

  @override
  String get onboardingBirthTimeTitle => '정확한 출생 시간을 알고 있나요?';

  @override
  String get onboardingBirthTimeKnownTitle => '네, 출생 시간을 알아요';

  @override
  String get onboardingBirthTimeKnownDescription =>
      '정확한 출생 시간은 상승점과 나크샤트라를 계산하고 라이프 맵의 모든 기능을 여는 데 도움이 돼요.';

  @override
  String get onboardingBirthTimeUnknownTitle => '아니요, 출생 시간을 몰라요';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      '지금 계속할 수 있습니다. 나중에 주기에서 출생 시간을 찾아 적용하면 라이프 맵이 열립니다.';

  @override
  String get onboardingBirthTimePickerTitle => '몇 시에 태어났나요?';

  @override
  String get onboardingBirthTimePickerEyebrow => '1/2단계: 사전 확인';

  @override
  String get onboardingBirthTimePickerDescription =>
      '출생 시간은 상승점(라그나)과 다른 차트 계산에 영향을 줘요. 정보가 정확할수록 해석도 더 정밀해져요.';

  @override
  String get onboardingBirthTimePickerUnknownTitle => '출생 시간을 몰라요';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      '지금 계속 진행하고 나중에 출생 시간을 보정할 수 있어요.';

  @override
  String get onboardingInterestsTitle => '어떤 분야에 가장 관심이 있나요?';

  @override
  String get onboardingInterestsDescription =>
      '집중하고 싶은 삶의 영역을 골라주세요. 선택한 내용을 바탕으로 첫 무료 해석이 만들어져요.';

  @override
  String get onboardingInterestsPrompt => '홈에서 이 분야를 중심으로 살펴볼 거예요.';

  @override
  String get onboardingInterestHealth => '건강';

  @override
  String get onboardingInterestCareer => '커리어';

  @override
  String get onboardingInterestFinance => '재정';

  @override
  String get onboardingInterestSpirituality => '영성';

  @override
  String get onboardingInterestLovePartnership => '사랑/동반자 관계';

  @override
  String get onboardingInterestFamily => '가족';

  @override
  String get onboardingInterestFengShuiLifestyle => '풍수/라이프스타일';

  @override
  String get onboardingReadingVoiceTitle => '해석의 말투를 선택해 주세요';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => '디지털 소울메이트';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      '직관적이고 따뜻하며 공감하는 말투';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => '다정한 친구';

  @override
  String get onboardingReadingVoiceWarmFriendDescription => '편안하게 대화하며 응원하는 말투';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => '실용적인 코치';

  @override
  String get onboardingReadingVoicePracticalCoachDescription => '행동 중심의 솔직한 말투';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => '전통 조티시';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      '전통 베다 점성술 해석에 충실한 말투';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => '시적인 이야기꾼';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      '이야기가 풍부하고 상징적인 말투';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => '입문자 맞춤';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription => '명확하고 쉬운 설명';

  @override
  String get onboardingReadingLengthTitle => '얼마나 자세한 해석을 원하나요?';

  @override
  String get onboardingReadingLengthBriefTitle => '간결하게';

  @override
  String get onboardingReadingLengthBriefDescription => '핵심만 빠르게';

  @override
  String get onboardingReadingLengthBalancedTitle => '균형 있게';

  @override
  String get onboardingReadingLengthBalancedDescription => '맥락을 더 깊이';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => '심층 해석';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      '더 자세하고 깊이 있는 해석';

  @override
  String get onboardingTimePickerHour => '시';

  @override
  String get onboardingTimePickerMinute => '분';

  @override
  String get onboardingTimePickerPeriod => '오전/오후';

  @override
  String get onboardingTimePickerAm => '오전';

  @override
  String get onboardingTimePickerPm => '오후';

  @override
  String get onboardingMonthJanuary => '1월';

  @override
  String get onboardingMonthFebruary => '2월';

  @override
  String get onboardingMonthMarch => '3월';

  @override
  String get onboardingMonthApril => '4월';

  @override
  String get onboardingMonthMay => '5월';

  @override
  String get onboardingMonthJune => '6월';

  @override
  String get onboardingMonthJuly => '7월';

  @override
  String get onboardingMonthAugust => '8월';

  @override
  String get onboardingMonthSeptember => '9월';

  @override
  String get onboardingMonthOctober => '10월';

  @override
  String get onboardingMonthNovember => '11월';

  @override
  String get onboardingMonthDecember => '12월';

  @override
  String get onboardingDatePickerDay => '일';

  @override
  String get onboardingDatePickerMonth => '월';

  @override
  String get onboardingDatePickerYear => '년';

  @override
  String get loginTitle => '로그인';

  @override
  String get loginSubtitle => '계속할 방법을 선택해 주세요.';

  @override
  String get loginWelcomeSubtitle => '자신을 깊이 이해하세요';

  @override
  String get loginWelcomeSubtitleEmphasis => '그 어느 때보다 깊이';

  @override
  String get loginSignUpWithApple => 'Apple로 가입';

  @override
  String get loginSignUpWithGoogle => 'Google로 가입';

  @override
  String get loginSignUpWithFacebook => 'Facebook으로 가입';

  @override
  String get loginContinueWithGoogle => 'Google로 계속';

  @override
  String get loginContinueWithFacebook => 'Facebook으로 계속';

  @override
  String get loginContinueWithApple => 'Apple로 계속';

  @override
  String get loginTermsAgreement => '이용약관과 개인정보 처리방침에 동의해요';

  @override
  String get loginTermsRequired => '계속하려면 약관에 동의해 주세요';

  @override
  String get loginFailedGeneric => '로그인하지 못했어요. 다시 시도해 주세요.';

  @override
  String get deepenYourCosmicJourneyTitle => '별과 함께 더 깊이 알아보세요';

  @override
  String get deepenYourCosmicJourneyDescription => '심층 형이상학 계산과 매일의 운세를 만나보세요.';

  @override
  String get proAskPriestDaily => '매일 The Priest에게 8회 질문';

  @override
  String get proExplorePersonalProfiles =>
      '시너스트리 프로필 총 4개 저장 (무료 1개 + Pro로 3개 추가)';

  @override
  String get proDiscoverSynastry => '시너스트리로 관계의 흐름 알아보기';

  @override
  String get proFreeBirthChartRectification => '무료 보정으로 출생 차트 정밀하게 맞추기';

  @override
  String get lifetimeAskPriestDaily => '매일 The Priest에게 10회 질문';

  @override
  String get lifetimeExploreProfiles => '최대 8개의 프로필 살펴보기';

  @override
  String get lifetimePayOnceForever => '한 번 결제하고 평생 탐색하세요.';

  @override
  String get lifetimeDiscoverSynastry => '시너스트리로 더 깊은 유대 알아보기';

  @override
  String get lifetimeFreeBirthChartRectification => '무료 보정으로 출생 차트 정밀하게 맞추기';

  @override
  String get planTypeMonthly => '월간';

  @override
  String get planTypeAnnual => '연간';

  @override
  String get billedMonthly => '매월 결제';

  @override
  String get billedAnnual => '매년 결제';

  @override
  String get proAstrologer => '프로 점성가';

  @override
  String startWithProTrial(int days) {
    return 'Pro 시작하기 ($days일 체험)';
  }

  @override
  String get trialCancelAnytime => '부담 없이 시작하세요. 설정에서 언제든 체험을 취소할 수 있어요.';

  @override
  String get continueWithFree => '무료로 계속';

  @override
  String get paywallTitle => '별과 함께 더 깊이 알아보세요';

  @override
  String get paywallBenefit1Title => '무제한 이용';

  @override
  String get paywallBenefit1Description => '모든 기능을 제한 없이 이용하세요.';

  @override
  String get paywallBenefit2Title => '광고 없음';

  @override
  String get paywallBenefit2Description => '방해 없이 편안하게 이용하세요.';

  @override
  String get paywallBenefit3Title => '우선 지원';

  @override
  String get paywallBenefit3Description => '도움이 필요할 때 더 빠르게 지원받으세요.';

  @override
  String get paywallBenefit4Title => '새 기능 먼저 이용';

  @override
  String get paywallBenefit4Description => '새로운 기능을 누구보다 먼저 체험하세요.';

  @override
  String get paywallCta => '구독하기';

  @override
  String paywallAnnualSavings(String amount) {
    return '$amount 절약';
  }

  @override
  String get paywallRestore => '복원';

  @override
  String get paywallPurchaseSuccess => '준비가 끝났어요!';

  @override
  String get paywallPurchaseFailed => '구매하지 못했어요. 다시 시도해 주세요.';

  @override
  String get paywallNoPurchases => '복원할 구매 내역이 없어요.';

  @override
  String get apiErrorNetwork => '인터넷에 연결되어 있지 않아요.';

  @override
  String get apiErrorTimeout => '요청 시간이 초과됐어요. 다시 시도해 주세요.';

  @override
  String get apiErrorServer => '서버에 문제가 발생했어요.';

  @override
  String get apiErrorUnauthorized => '다시 로그인해 주세요.';

  @override
  String get apiErrorForbidden => '이 작업을 수행할 권한이 없어요.';

  @override
  String get apiErrorNotFound => '요청한 항목을 찾을 수 없어요.';

  @override
  String get apiErrorValidation => '표시된 입력란을 확인해 주세요.';

  @override
  String get apiErrorRateLimited => '요청이 너무 많아요. 잠시 후 다시 시도해 주세요.';

  @override
  String get apiErrorGeneric => '문제가 발생했어요.';

  @override
  String get welcomeGivingJourneyTitle => '나눔의 여정을 시작하세요';

  @override
  String get apiErrorConflict => '현재 상태에서는 이 작업을 수행할 수 없어요. 새로고침 후 다시 시도해 주세요.';

  @override
  String get apiErrorLocked => '이 작업은 잠시 잠겨 있어요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorAuthSessionRevoked => '세션이 종료됐어요. 다시 로그인해 주세요.';

  @override
  String get apiErrorAuthDeletionInProgress => '삭제 중인 계정이에요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorAuthQuotaIdentityConflict => '이미 다른 계정에 연결된 로그인 방법이에요.';

  @override
  String get apiErrorAuthInvalidSession => '더 이상 유효하지 않은 세션이에요. 다시 시도해 주세요.';

  @override
  String get apiErrorAuthIdentityConflict => '이미 다른 계정에 연결된 로그인 방법이에요.';

  @override
  String get apiErrorAuthAccessRestricted => '현재 이 계정으로는 이 기능을 이용할 수 없어요.';

  @override
  String get apiErrorAuthJournalLocked =>
      'PIN 입력 오류가 많아 일기가 잠시 잠겼어요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      '소셜 로그인을 확인하지 못했어요. 다시 로그인해 주세요.';

  @override
  String get apiErrorAuthSessionExpired => '세션이 만료됐어요. 다시 로그인해 주세요.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      '세션을 더 이상 사용할 수 없어요. 다시 로그인해 주세요.';

  @override
  String get apiErrorAuthProviderAlreadyLinked => '이미 다른 계정에 연결된 소셜 계정이에요.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      '유일한 로그인 방법은 삭제할 수 없어요. 먼저 다른 로그인 방법을 추가해 주세요.';

  @override
  String get apiErrorNoPurchases => '복원할 구매 내역이 없어요.';

  @override
  String get apiErrorPaymentUnsupported => '지원하지 않는 결제 방법이에요.';

  @override
  String get apiErrorPaymentInvalidReceipt => '구매를 확인하지 못했어요. 다시 시도해 주세요.';

  @override
  String get apiErrorPaymentExpiredReceipt => '더 이상 유효하지 않은 구매예요.';

  @override
  String get apiErrorPaymentProductMismatch => '구매한 상품이 선택한 요금제와 일치하지 않아요.';

  @override
  String get apiErrorPaymentPlanNotFound => '이 구매에 해당하는 구독 요금제를 찾을 수 없어요.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      '구매 확인 시도가 너무 많아요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      '결제 서비스를 일시적으로 이용할 수 없어요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorPaymentInvalid => '결제 정보를 확인하지 못했어요.';

  @override
  String get apiErrorPaymentPending => '아직 구매 처리 중이에요. 잠시 후 다시 시도해 주세요.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      '구매한 항목을 활성화하지 못했어요. 다시 시도해 주세요.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      '이미 다른 계정에 연결된 구독이에요.';

  @override
  String get apiErrorAffirmationLimit => '오늘의 확언 재생성 한도에 도달했어요.';

  @override
  String get apiErrorPremiumRequired => 'Premium 구독이 필요한 기능이에요.';

  @override
  String get apiErrorQuotaExceeded => '현재 이용 한도에 도달했어요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorStoryQuotaExceeded => '이야기 이용 한도에 도달했어요.';

  @override
  String get apiErrorResourceNotFound => '항목을 찾을 수 없거나 더 이상 이용할 수 없어요.';

  @override
  String get apiErrorInvalidResourceState => '현재 항목 상태에서는 이 작업을 수행할 수 없어요.';

  @override
  String get apiErrorTooManyGoals => '목표는 최대 3개까지 선택할 수 있어요.';

  @override
  String get apiErrorGoalTooLong => '목표가 너무 길어요. 짧게 줄여주세요.';

  @override
  String get apiErrorContentTooShort => '50자 이상 입력해 주세요.';

  @override
  String get apiErrorStorage => '파일을 업로드하거나 열지 못했어요. 다시 시도해 주세요.';

  @override
  String get apiErrorAiUnavailable =>
      '해석 서비스를 일시적으로 이용할 수 없어요. 나중에 다시 시도해 주세요.';

  @override
  String get apiErrorJobDispatch => '요청을 시작하지 못했어요. 다시 시도해 주세요.';

  @override
  String get journalPinSetupTitle => '새 PIN 만들기';

  @override
  String get journalPinSetupDescription => '일기를 보호할 6자리 PIN을 정해 주세요.';

  @override
  String get journalPinConfirmTitle => 'PIN 확인';

  @override
  String get journalPinConfirmDescription => '정확한지 확인할 수 있도록 PIN을 다시 입력해 주세요.';

  @override
  String get journalPinRequiredHint => '일기를 열 때마다 PIN이 필요해요.';

  @override
  String get journalPinMismatchError => 'PIN이 일치하지 않아요. 다시 시도해 주세요.';

  @override
  String get journalPinSetupFailedError => 'PIN을 설정하지 못했어요. 다시 시도해 주세요.';

  @override
  String get journalPinDeleteSemantics => '숫자 지우기';

  @override
  String get journalEnterPinTitle => 'PIN 입력';

  @override
  String get journalEnterPinDescription => 'PIN을 입력해 일기 잠금을 해제해 주세요';

  @override
  String get journalSecureLedgerTitle => '일기 보안';

  @override
  String get journalProtectedTitle => '일기가 보호되고 있어요';

  @override
  String get journalProtectedDescription => 'PIN을 만들었어요. 이제 나만의 기록이 안전하게 보호돼요.';

  @override
  String get journalProtectedCta => '일기 보기';

  @override
  String get journalLockedAppBarTitle => '접근 일시 중지';

  @override
  String get journalLockedTitle => '일기가 잠겼어요';

  @override
  String get journalLockedCountdownLabel => '입력 오류가 많아요. 잠시 기다려 주세요:';

  @override
  String get journalLockedDescription => '보안을 위해 일기 접근이 잠시 잠겼어요.';

  @override
  String get journalLockedBackHome => '홈으로 돌아가기';

  @override
  String get journalForgotPin => 'PIN을 잊었나요?';

  @override
  String get journalResetPinAppBarTitle => '일기 PIN 재설정';

  @override
  String get journalResetPinTitle => 'PIN 재설정';

  @override
  String get journalResetPinDescription =>
      '다시 로그인해 새 PIN을 만들어 주세요. 기존 PIN은 새 PIN으로 바뀌어요.';

  @override
  String get journalResetPinWarning => '개인정보 보호를 위해 교체된 기존 PIN은 복구할 수 없어요.';

  @override
  String get journalPinWrongError => 'PIN이 올바르지 않아요. 다시 시도해 주세요.';

  @override
  String get journalReauthAccountMismatchError =>
      '다른 계정의 로그인이에요. 잠금을 해제할 일기가 있는 계정으로 로그인해 주세요.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString회 남음',
      one: '1회 남음',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'The Priest에게 일기 읽기 허용';

  @override
  String get journalAiOptinSubtitle => '일기 내용을 바탕으로 맞춤 해석을 제공해요.';

  @override
  String get journalAiOptinConsentTitle => 'The Priest가 일기를 읽도록 허용할까요?';

  @override
  String get journalAiOptinConsentDescription =>
      '맞춤 해석을 위해 The Priest가 일기를 읽도록 허용할까요? 언제든 끌 수 있어요.';

  @override
  String get journalAiOptinConsentAccept => '허용';

  @override
  String get journalAiOptinConsentDecline => '나중에';

  @override
  String get journalChangePinTitle => '일기 PIN 변경';

  @override
  String get journalChangePinCurrentStep => '현재 PIN을 입력해 주세요';

  @override
  String get journalChangePinCurrentDescription => '새 PIN을 정하기 전에 본인인지 확인할게요.';

  @override
  String get journalChangePinUpdatedTitle => '일기 PIN이 변경됐어요';

  @override
  String get journalChangePinUpdatedDescription => '이제 새 PIN으로 일기를 보호해요.';

  @override
  String get journalChangePinUpdatedCta => '완료';

  @override
  String get journalChangePinMismatchError =>
      'PIN이 일치하지 않아요. 새 PIN을 다시 입력해 주세요.';

  @override
  String get journalChangePinWrongCurrentError => '현재 PIN이 올바르지 않아요.';

  @override
  String get journalChangePinSuccess => '일기 PIN이 변경됐어요.';

  @override
  String get journalChangePinForgotCta => 'PIN을 잊었나요?';

  @override
  String get journalReauthExpiredError =>
      '로그인 확인 시간이 초과됐어요. PIN을 재설정하려면 다시 로그인해 주세요.';

  @override
  String get journalEmptyTitle => '일기에 이야기를 남겨보세요';

  @override
  String get journalEmptyDescription =>
      '생각, 감정, 꿈, 돌아보고 싶은 일을 기록해 보세요. 모든 기록이 나만의 여정이 돼요.';

  @override
  String get journalEmptyCta => '첫 일기 쓰기';

  @override
  String get journalCalendarDayEmpty => '이날 작성한 일기가 없어요.';

  @override
  String get journalLockedPromptMessage => '이 기능을 이용하려면 PIN을 입력해 주세요.';

  @override
  String get journalLockedPromptCta => 'PIN 입력';

  @override
  String get journalLoadFailedMessage => '일기를 불러오지 못했어요.';

  @override
  String get journalRetryCta => '다시 시도';

  @override
  String get journalCalendarWeekdaySu => '일';

  @override
  String get journalCalendarWeekdayMo => '월';

  @override
  String get journalCalendarWeekdayTu => '화';

  @override
  String get journalCalendarWeekdayWe => '수';

  @override
  String get journalCalendarWeekdayTh => '목';

  @override
  String get journalCalendarWeekdayFr => '금';

  @override
  String get journalCalendarWeekdaySa => '토';

  @override
  String get journalCalendarDayEntriesEmpty => '이날 작성한 일기가 없어요.';

  @override
  String get journalComposeWriteTitle => '일기 쓰기';

  @override
  String get journalComposeEditTitle => '일기 수정';

  @override
  String get journalComposeSave => '저장';

  @override
  String get journalComposeTitlePlaceholder => '제목';

  @override
  String get journalComposeBodyPlaceholder => '마음속 이야기를 적어보세요...';

  @override
  String get journalDetailTitle => '일기 보기';

  @override
  String get journalDetailEditCta => '일기 수정';

  @override
  String get journalDeleteConfirmTitle => '일기를 삭제할까요?';

  @override
  String get journalDeleteConfirmDescription => '이 일기는 영구 삭제되며 되돌릴 수 없어요.';

  @override
  String get journalDeleteConfirmCancelCta => '취소';

  @override
  String get journalDeleteConfirmCta => '삭제';

  @override
  String get journalSaveConfirmTitle => '일기가 저장됐어요';

  @override
  String get journalSaveConfirmDescription => '다시 돌아보고 싶을 때 언제든 열어보세요.';

  @override
  String get journalSaveConfirmSaveCta => '일기 보기';

  @override
  String get journalSaveConfirmDiscardCta => '목록으로 돌아가기';

  @override
  String get journalCancelTitle => '이 일기를 버릴까요?';

  @override
  String get journalCancelDescription => '버리면 저장하지 않은 내용이 사라져요.';

  @override
  String get journalCancelKeepWritingCta => '계속 쓰기';

  @override
  String get journalCancelDiscardCta => '일기 버리기';

  @override
  String get journalSaveSuccessMessage => '일기가 저장됐어요.';

  @override
  String get journalBodyCannotBeEmpty => '일기 내용을 입력해 주세요.';

  @override
  String get journalTitleCannotBeEmpty => '일기 제목을 입력해 주세요.';

  @override
  String get deleteJournalLabel => '일기 삭제';

  @override
  String get conversationAskTitle => 'The Priest에게 질문하기';

  @override
  String get conversationAskDescription =>
      '궁금한 이야기를 들려주세요. The Priest가 차트를 살펴보고 통찰과 조언을 전해요.';

  @override
  String get conversationAskPlaceholder => '질문을 입력해 주세요...';

  @override
  String get conversationAskQuotaExhausted =>
      '오늘의 질문 횟수를 모두 사용했어요. 내일 다시 찾아주세요.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      '오늘 The Priest에게 할 수 있는 질문을 모두 사용했어요';

  @override
  String get conversationAskQuotaUpgrade =>
      'Astara Pro로 업그레이드하고 The Priest와 대화하며 나만을 위한 조언을 받아보세요.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return '오늘 질문 $remaining/$total회 남음';
  }

  @override
  String get conversationAskSuggestions => '무엇을 물어볼지 고민되나요?';

  @override
  String get conversationAskSendSemantics => '질문 보내기';

  @override
  String get conversationAskHistoryUnreadSemantics => '이전 대화, 읽지 않은 답장 있음';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet => '목표를 이루려면 오늘 메시지를 보낼까요, 직접 만날까요?';

  @override
  String get conversationGuideTravelOrSave => '가까운 시일에 여행을 갈까요, 돈을 모을까요?';

  @override
  String get conversationGuideExReturn => '헤어진 연인이 돌아올 수 있을까요?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => '이전 대화';

  @override
  String get conversationQuestionsTitle => '질문';

  @override
  String get askLetterListTitle => '나의 편지';

  @override
  String get askLetterListSubtitle => '베다 점성술 조언함';

  @override
  String get askLetterListToday => '오늘';

  @override
  String get askLetterListYesterday => '어제';

  @override
  String get askLetterListEmpty => '편지가 여기에 표시돼요.';

  @override
  String get askLetterListComposeSemantics => 'The Priest에게 질문하기';

  @override
  String get conversationListEmptyTitle => '아직 받은 편지가 없어요';

  @override
  String get conversationListEmptyDescription =>
      '첫 질문을 보내고 The Priest의 답변을 받아보세요.';

  @override
  String get conversationListStartAsking => '질문 시작하기';

  @override
  String get conversationSuggestionTopicGeneral => '일반';

  @override
  String get conversationSuggestionTopicSelf => '나 자신';

  @override
  String get conversationSuggestionTopicLove => '사랑';

  @override
  String get conversationSuggestionTopicSocial => '인간관계';

  @override
  String get conversationSuggestionTopicWork => '일';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      '이번 주에 어떤 예상치 못한 변화가 있을 수 있고, 어떻게 준비하면 좋을까요?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      '오늘 중요한 일이 있어요. 어떤 기운이 저를 도와줄까요?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      '좋은 날을 잘 활용하려면 이번 주를 어떻게 계획하면 좋을까요?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      '내일을 잘 보내려면 어떤 한 가지에 집중하면 좋을까요?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      '이번 주를 관통하는 주제는 무엇이고, 어디에 관심을 두면 좋을까요?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      '올해 남은 기간에 제 전환점은 언제인가요?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      '인생의 중요한 선택을 고민 중이에요. 언제 가장 맑은 정신으로 결정할 수 있을까요?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      '어디론가 떠나고 싶어요. 올해 여행하기 좋은 시기는 언제인가요?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      '새로운 도시에서 다시 시작하려고 해요. 지금이 적절한 때일까요?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      '제 집에 정착하기 전에 무엇을 고려하면 좋을까요?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      '큰돈이 드는 물건을 눈여겨보고 있어요. 지금 사도 될까요, 더 기다릴까요?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      '외모에 변화를 주고 싶어요. 지금이 좋은 때일까요?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      '제 삶에서 가장 큰 성장과 보람이 기다리는 시기는 언제인가요?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      '같은 상황이 자꾸 반복돼요. 어떤 패턴에서 벗어나야 할까요?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      '힘든 시기를 보내고 있어요. 무엇이 전환점을 만드는 데 도움이 될까요?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      '요즘 삶의 많은 것이 바뀌고 있어요. 무엇을 중심으로 삼으면 좋을까요?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      '요즘 일이 잘 풀려요. 이 좋은 흐름을 어떻게 지킬 수 있을까요?';

  @override
  String get conversationSuggestionGeneralDream =>
      '어젯밤 꿈이 계속 마음에 남아요. 어떤 메시지가 담겨 있을까요?';

  @override
  String get conversationSuggestionGeneralRituals =>
      '이번 주에 제 기운을 북돋아 줄 작은 의식이나 행운의 상징이 있을까요?';

  @override
  String get conversationSuggestionGeneralYearLesson => '올해 제가 배워야 할 것은 무엇인가요?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      '매일 맡는 역할을 넘어, 본래의 저는 어떤 사람인가요?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      '타고난 재능 중 충분히 쓰지 못하는 것은 무엇이고, 어떤 습관이 저를 막고 있나요?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      '저 자신을 더 믿고 제 모습 그대로 당당해지려면 무엇이 필요할까요?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      '제 모습 중 좋아하기 어려운 부분이 있어요. 어떻게 받아들일 수 있을까요?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      '다음으로 성장할 준비가 된 삶의 영역은 어디인가요?';

  @override
  String get conversationSuggestionSelfJoy =>
      '제게 진정한 기쁨을 주는 것은 무엇이고, 어떻게 더 누릴 수 있을까요?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      '선택할 때 생각이 너무 많아요. 어떻게 더 편안하게 결정할 수 있을까요?';

  @override
  String get conversationSuggestionSelfIntuition => '직관과 두려움을 어떻게 구별할 수 있을까요?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      '어떤 고요한 수련이 제 마음을 가장 편안하게 해줄까요?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      '하루 중 언제 가장 자연스럽게 마음의 중심을 잡을 수 있나요?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      '기분이 크게 오르내려요. 일상에서 안정을 유지하려면 무엇이 도움이 될까요?';

  @override
  String get conversationSuggestionSelfMotivation =>
      '일할 의욕이 줄었어요. 어떻게 다시 동기를 찾을 수 있을까요?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      '감당할 일이 너무 많아 버거워요. 어떻게 부담을 덜 수 있을까요?';

  @override
  String get conversationSuggestionSelfDirection =>
      '요즘 방향을 잃은 것 같아요. 다시 길을 찾는 데 어떤 작은 발걸음이 도움이 될까요?';

  @override
  String get conversationSuggestionSelfUnwind =>
      '긴장된 하루를 보낸 뒤 가장 건강하게 긴장을 푸는 방법은 무엇일까요?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      '어떤 일상 습관이 제 컨디션을 가장 좋게 해줄까요?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      '깊이 들여다보면, 돈과 저의 관계는 어떤 모습인가요?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      '출생 차트는 제 정서적 필요에 대해 무엇을 말해주나요?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      '실수했을 때 어떻게 저 자신을 더 다정하게 대할 수 있을까요?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      '제 차트에 가장 잘 맞는 자기 돌봄 습관은 무엇인가요?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      '제 인생에서 깊은 사랑을 만나기 좋은 시기는 언제인가요?';

  @override
  String get conversationSuggestionLoveComingLove => '앞으로 몇 달 안에 사랑이 찾아올까요?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      '앞으로 1년간 제 사랑에는 어떤 일이 기다리고 있나요?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      '좋은 인연을 만나지 못하게 하는 것은 무엇일까요?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      '주변에 제가 눈치채지 못한 마음을 가진 사람이 있을까요?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      '최근 마음이 가는 사람을 만났어요. 더 알아가 볼 만한 인연일까요?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      '미래의 동반자가 이미 제 주변에 있을까요?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      '누군가를 향한 마음을 숨기고 있어요. 어떻게 마음을 전하면 좋을까요?';

  @override
  String get conversationSuggestionLoveDate => '진정한 교감을 나누려면 어떤 데이트가 좋을까요?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      '인생의 동반자에게서 어떤 자질을 찾아야 할까요?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      '저와 연인은 어떤 점에서 잘 맞고, 어떤 점에서 부딪히나요?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      '어떻게 더 가까워지고 함께 깊은 관계를 만들 수 있을까요?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      '우리 관계를 서서히 해칠 수 있는 습관은 무엇인가요?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      '저와 연인은 서로 원하는 미래를 함께 그리고 있나요?';

  @override
  String get conversationSuggestionLoveReconnect =>
      '요즘 우리 사이가 예전과 달라요. 어떻게 다시 가까워질 수 있을까요?';

  @override
  String get conversationSuggestionLovePushPull =>
      '가까워졌다 멀어지기를 반복해요. 이런 밀고 당김의 이유는 무엇일까요?';

  @override
  String get conversationSuggestionLoveSharedHome => '우리는 함께 살 준비가 됐을까요?';

  @override
  String get conversationSuggestionLoveMarriage => '제 삶에서 결혼은 언제쯤 찾아올까요?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      '지난 연애를 통해 사랑에서 제게 필요한 것이 무엇인지 배울 수 있을까요?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      '이별의 아픔이 아직 남아 있어요. 어떻게 회복할 수 있을까요?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      '제 삶에서 어떤 관계가 힘이 되고, 어떤 관계가 저를 지치게 하나요?';

  @override
  String get conversationSuggestionSocialExpectations =>
      '다른 사람에게 자주 실망해요. 제 기대가 현실적인가요?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      '사람들은 저를 처음 만났을 때 어떻게 보나요?';

  @override
  String get conversationSuggestionSocialGathering =>
      '모임에 초대받았어요. 참석할 만한 자리일까요?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      '우정을 해치지 않고 친구와 돈 문제를 어떻게 다루면 좋을까요?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      '도움이 필요한데 부탁하기 어려워요. 어떻게 말을 꺼내면 좋을까요?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      '가족이 바라는 제 모습이 저와 맞지 않아요. 제가 원하는 길을 어떻게 전하면 좋을까요?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      '어떻게 하면 새로운 친구를 더 쉽게 사귈 수 있을까요?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      '어떤 사람이 저와 친구로 가장 잘 맞나요?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      '소중한 사람들에게 어떻게 더 좋은 친구가 될 수 있을까요?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      '친한 친구와 다퉜어요. 어떻게 관계를 회복하면 좋을까요?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      '가족과의 관계를 어떻게 개선할 수 있을까요?';

  @override
  String get conversationSuggestionSocialRelatives =>
      '친척이나 배우자 가족과의 갈등을 어떻게 다루면 좋을까요?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      '사랑하는 사람들에게 상처 주지 않고 어떻게 선을 그을 수 있을까요?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      '사람들 속에 있어도 가끔 외로운 이유는 무엇일까요?';

  @override
  String get conversationSuggestionSocialExpression =>
      '제 생각과 감정을 다른 사람에게 어떻게 더 분명히 전할 수 있을까요?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      '계속 호감을 보이는 사람이 있지만 제 마음은 달라요. 어떻게 부드럽게 거절할 수 있을까요?';

  @override
  String get conversationSuggestionSocialCommunity =>
      '새로운 공동체나 동아리, 모임에 들어가기 좋은 때인가요?';

  @override
  String get conversationSuggestionSocialReunion =>
      '가족 모임이나 옛 친구들과의 재회를 계획하기 좋은 때는 언제인가요?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      '주변 사람들과 지역사회에 어떻게 보답할 수 있을까요?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      '올해 커리어에서 한 단계 나아가려면 무엇을 하면 좋을까요?';

  @override
  String get conversationSuggestionWorkRaise => '지금 연봉 인상을 요청해도 좋을까요?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      '지금 하는 일에 더 이상 설레지 않아요. 어떤 일이 제게 의미 있을까요?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      '회사를 계속 다닐지 떠날지 고민돼요. 무엇을 따져봐야 할까요?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      '다음 구직 활동을 순조롭게 하려면 어떻게 하면 좋을까요?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      '상사와 더 좋은 업무 관계를 만들려면 어떻게 하면 좋을까요?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      '더 큰 역할을 제안받았지만 팀의 반응이 걱정돼요. 어떻게 접근하면 좋을까요?';

  @override
  String get conversationSuggestionWorkLeadership =>
      '저는 본래 어떤 리더이고, 팀의 장점을 어떻게 이끌어낼 수 있을까요?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      '직장에서 제 아이디어에 귀 기울이게 하려면 어떻게 하면 좋을까요?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      '올해 제 커리어의 전반적인 방향은 어떤가요?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      '타고난 재능에 잘 맞는 일은 무엇인가요?';

  @override
  String get conversationSuggestionWorkOwnBoss => '제 일을 직접 이끌어갈 역량이 있을까요?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      '사업 아이디어가 있어요. 지금 시작하기 좋은 때일까요?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      '아는 사람과 동업하기 전에 무엇을 충분히 생각해 봐야 할까요?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      '사업이 침체기를 겪고 있어요. 회복에 무엇이 도움이 될까요?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      '다시 공부하면 바라는 만큼 커리어에 도움이 될까요?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      '제 사고방식에 맞게 공부하려면 어떻게 하면 좋을까요?';

  @override
  String get conversationSuggestionWorkExam =>
      '중요한 시험을 앞두고 있어요. 어떻게 침착하게 실력을 발휘할 수 있을까요?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      '돈에 대한 불안을 줄이려면 어떤 단계를 밟으면 좋을까요?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      '모아둔 돈이 조금 있어요. 이 돈을 불리려면 어떤 관점에서 접근하면 좋을까요?';

  @override
  String get conversationComposeDescription =>
      '마음속 이야기를 들려주세요. The Priest가 차트를 바탕으로 맥락과 조언을 전해요.';

  @override
  String get conversationComposePlaceholder => '질문을 입력해 주세요...';

  @override
  String get conversationComposeQuoteLabel => 'The Priest에게 질문';

  @override
  String get conversationComposeQuoteDismiss => '인용 삭제';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return '인용: $quote';
  }

  @override
  String get conversationListErrorTitle => '대화를 불러올 수 없어요.';

  @override
  String get conversationListErrorDescription => '연결 상태를 확인하고 다시 시도해 주세요.';

  @override
  String get conversationListRetry => '다시 시도';

  @override
  String get conversationComposeLocationUnavailable =>
      '현재 위치를 확인하지 못했어요. 위치 접근을 켜고 다시 시도해 주세요.';

  @override
  String get conversationDetailYourLabel => '나';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest가 읽고 있어요';

  @override
  String get conversationDetailChartGuidanceLabel => '차트를 살펴보며 맥락과 조언을 찾고 있어요';

  @override
  String get conversationWaitingReviewingShared => '들려주신 이야기를 자세히 살펴보고 있어요';

  @override
  String get conversationWaitingUnderstandingInterest => '소중하게 여기는 것을 살펴보고 있어요';

  @override
  String get conversationWaitingConnectingInformation => '알려주신 정보를 연결하고 있어요';

  @override
  String get conversationWaitingConsideringPerspectives =>
      '질문을 여러 관점에서 살펴보고 있어요';

  @override
  String get conversationWaitingGatheringHighlights => '핵심 내용을 모으고 있어요';

  @override
  String get conversationWaitingPreparingAnswer => '답변을 준비하고 있어요';

  @override
  String get conversationWaitingReadingChart => '출생 차트를 읽고 있어요';

  @override
  String get conversationWaitingQuestionInChart => '차트의 맥락에서 질문을 살펴보고 있어요';

  @override
  String get conversationWaitingConnectingChartElements =>
      '출생 차트의 요소들을 연결하고 있어요';

  @override
  String get conversationWaitingFindingChartConnections =>
      '차트에서 관련된 연결점을 찾고 있어요';

  @override
  String get conversationWaitingExploringChartThemes =>
      '출생 차트에서 두드러지는 주제를 살펴보고 있어요';

  @override
  String get conversationWaitingChartAndInterest => '차트와 관심사를 연결하고 있어요';

  @override
  String get conversationWaitingChartPerspectives => '출생 차트에서 다양한 관점을 찾고 있어요';

  @override
  String get conversationWaitingChartConsiderations => '차트에서 참고할 점을 살펴보고 있어요';

  @override
  String get conversationWaitingDistillingUseful => '도움이 될 내용을 추리고 있어요';

  @override
  String get conversationWaitingConnectingContext => '여러 관점을 현재 상황과 연결하고 있어요';

  @override
  String get conversationWaitingClearExplanation => '쉽고 명확하게 설명할 방법을 찾고 있어요';

  @override
  String get conversationWaitingSummarizingGuidance => '관점과 조언을 한데 모으고 있어요';

  @override
  String get conversationWaitingConsideringSuggestions =>
      '들려주신 이야기에 맞는 제안을 생각하고 있어요';

  @override
  String get conversationWaitingOrganizingAnswer => '답변의 핵심 내용을 정리하고 있어요';

  @override
  String get conversationDetailIncomplete => '완성되지 않은 답변';

  @override
  String get conversationDetailGenerationFailed => '답변을 생성하지 못했어요.';

  @override
  String get conversationDetailRetryGeneration => '다시 질문하기';

  @override
  String get conversationDetailReconnecting => '다시 연결하는 중...';

  @override
  String get conversationDetailOffline =>
      '저장된 메시지를 보고 있어요. 최신 답변을 불러오려면 다시 연결해 주세요.';

  @override
  String get conversationDetailLoadingOlder => '이전 메시지 불러오는 중';

  @override
  String get conversationDetailRetryOlder => '다시 시도';

  @override
  String get conversationDetailJumpToLatest => '최신 메시지로 이동';

  @override
  String get conversationDetailLoadErrorTitle => '이 대화를 불러올 수 없어요.';

  @override
  String get conversationDetailLoadErrorDescription =>
      '연결 상태를 확인하고 다시 시도해 주세요.';

  @override
  String get conversationDetailRetry => '다시 시도';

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
  String get settingsAstrologySystemTitle => '점성술 체계';

  @override
  String get settingsNotificationsTitle => '알림';

  @override
  String get settingsNotificationsStatusChecking => '확인 중…';

  @override
  String get settingsNotificationsStatusEnabled => '켜짐';

  @override
  String get settingsNotificationsStatusProvisional => '임시 허용';

  @override
  String get settingsNotificationsStatusNotDetermined => '설정 안 됨';

  @override
  String get settingsNotificationsStatusDisabled => '꺼짐';

  @override
  String get settingsNotificationsStatusUnavailable => '이용 불가';

  @override
  String get westernDescription =>
      '항성 황도 점성술을 서양적 관점으로 재해석해요. 개인의 성격, 감정의 깊이, 관계, 행성 간 상호작용에 초점을 맞춰요';

  @override
  String get westernSystemName => '항성 황도 점성술';

  @override
  String get vedicDescription =>
      '나크샤트라, 다샤, 인생 주기, 주요 주제가 나타나는 시기에 초점을 맞추는 베다 점성술(조티시)';

  @override
  String get settingsReadingVoiceTitle => '해석 말투';

  @override
  String get settingsReadingVoicePoeticStoryteller => '시적인 이야기꾼';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      '별의 해석을 이끌어갈 화자 유형을 선택해 주세요';

  @override
  String get settingsReadingDepthTitle => '해석 깊이';

  @override
  String get settingsReadingDepthBalanced => '균형 있게';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      '라이프 맵 해석의 영적 깊이를 정해 주세요';

  @override
  String get settingsJournalSecurityPinTitle => '일기 보안 PIN';

  @override
  String get settingsJournalSecurityPinCreate => 'PIN 만들기';

  @override
  String get settingsJournalSecurityPinChange => 'PIN 변경';

  @override
  String get settingsSubscriptionWalletSectionTitle => '구독 및 지갑';

  @override
  String get settingsCurrentSubscriptionTitle => '현재 구독';

  @override
  String get settingsCurrentSubscriptionFreeActive => '무료 (이용 중)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (이용 중)';

  @override
  String get settingsRestorePurchasesTitle => '구매 복원';

  @override
  String get settingsLegalsSectionTitle => '법적 정보';

  @override
  String get settingsTermsAndConditionsTitle => '이용약관';

  @override
  String get settingsPrivacyPolicyTitle => '개인정보 처리방침';

  @override
  String get settingsLogoutTitle => '로그아웃';

  @override
  String get settingsDeleteAccountTitle => '계정 삭제';

  @override
  String get settingsLanguageTitle => '언어';

  @override
  String get settingsLanguageOptionEnglish => '영어';

  @override
  String get settingsLanguageOptionVietnamese => '베트남어';

  @override
  String get somethingWentWrong => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get updateSuccess => '수정됐어요.';

  @override
  String get logoutConfirmTitle => '잠시 떠나실 건가요?';

  @override
  String get logoutConfirmDescription =>
      '언제든 다시 로그인할 수 있어요. 일기와 해석, 지금까지의 여정은 안전하게 보관돼요.';

  @override
  String get logoutConfirmStay => '머무르기';

  @override
  String get deleteAccountConfirmTitle => '계정을 삭제할까요?';

  @override
  String get deleteAccountConfirmDescription =>
      '계정은 지금 비활성화되고 30일 후 영구 삭제돼요. 그전에 로그인하고 재활성화를 확인하면 삭제를 취소할 수 있어요. 30일 후에는 다음 정보를 잃게 돼요:';

  @override
  String get deleteAccountJournalData => '모든 개인 일기와 메모';

  @override
  String get deleteAccountAskHistory => '모든 점성술 질문 내역';

  @override
  String get deleteAccountSubscriptionData => '구독 데이터';

  @override
  String get deleteAccountPermanently => '30일 후 계정 삭제';

  @override
  String get reactivateAccountTitle => '계정을 다시 활성화할까요?';

  @override
  String get reactivateAccountDescription =>
      '계정이 삭제 예정이에요. 계속하면 계정이 다시 활성화되고 삭제 요청과 30일 대기가 취소돼요. 일기와 해석을 계속 이용할 수 있어요.';

  @override
  String get reactivateAccountConfirm => '재활성화 후 로그인';

  @override
  String get reactivateAccountCancel => '삭제 예약 유지';

  @override
  String get commonCancel => '취소';

  @override
  String get deleteAccountSuccess => '계정이 비활성화됐으며 30일 후 삭제될 예정이에요.';

  @override
  String get logoutSuccess => '로그아웃됐어요.';

  @override
  String get conversationLocationPermissionTitle =>
      'The Priest에게 질문하려면 위치를 허용해 주세요';

  @override
  String get conversationLocationPermissionDescription =>
      '위치는 The Priest가 현재 장소에 맞는 조언을 전하는 데 도움이 돼요. 질문과 설명은 여기에 보관되며 위치 접근을 허용하기 전에는 전송되지 않아요.';

  @override
  String get conversationLocationPermissionAction => '위치 허용';

  @override
  String get conversationLocationSettingsDescription =>
      'Astara의 위치 접근이 꺼져 있어요. 설정에서 켠 뒤 돌아와 계속해 주세요. 접근이 허용될 때까지 질문과 설명은 여기에 보관돼요.';

  @override
  String get onboardingLocationTitle => '시작하기 전에';

  @override
  String get onboardingLocationDescription =>
      '더 정확한 해석을 위해 가끔 위치를 요청할 수 있어요. 위치 정보를 제3자에게 공유하거나 판매하지 않아요.';

  @override
  String get onboardingLocationAllow => '허용';

  @override
  String get onboardingLocationSkip => '지금은 건너뛰기';

  @override
  String get locationPermissionSettingsTitle => '위치 접근 켜기';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara의 위치 접근이 꺼져 있어요. 현재 장소에 맞는 해석을 받으려면 설정에서 켜주세요.';

  @override
  String get locationPermissionSettingsOpenAction => '설정 열기';

  @override
  String get locationPermissionSettingsDismiss => '나중에';

  @override
  String get notificationPermissionSettingsTitle => '알림 켜기';

  @override
  String get notificationPermissionSettingsDescription =>
      'Astara 알림이 꺼져 있어요. 소식을 놓치지 않으려면 설정에서 켜주세요.';

  @override
  String get notificationPermissionSettingsOpenAction => '설정 열기';

  @override
  String get rectificationScreenTitle => '출생 시간 보정';

  @override
  String get rectificationIntroParagraph1 =>
      '정확한 출생 시간은 출생 차트와 라이프 맵의 정밀도를 높여줘요.';

  @override
  String get rectificationIntroParagraph2 =>
      'AI가 과거의 주요 사건을 비교해, 주어진 정보에 가장 잘 맞는 출생 시간을 추정해요.';

  @override
  String get rectificationIntroPromoFirstFree => '첫 보정은 무료예요.';

  @override
  String get rectificationIntroStartButton => '시작';

  @override
  String get rectificationScreeningStepLabel => '1/2단계: 사전 확인';

  @override
  String get rectificationScreeningTitle => '출생 시간을 알고 있나요?';

  @override
  String get rectificationScreeningSubtitle => '이 정보는 AI가 분석 방향을 정하는 데 도움이 돼요.';

  @override
  String get rectificationScreeningRangeTitle => '대략적인 시간대만 알아요';

  @override
  String get rectificationScreeningRangeFromLabel => '시작';

  @override
  String get rectificationScreeningRangeToLabel => '종료';

  @override
  String get rectificationScreeningRangeError => '시간 범위는 0시간보다 길고 4시간 이하여야 해요.';

  @override
  String get rectificationScreeningNoteAdd => '메모 추가';

  @override
  String get rectificationScreeningNoteHide => '메모 숨기기';

  @override
  String get rectificationScreeningNotePlaceholder =>
      '예: 어머니가 점심 무렵인 오전 11시에서 오후 1시 사이에 태어났다고 하셨어요.';

  @override
  String get rectificationScreeningContinueButton => '계속';

  @override
  String get rectificationQaStepLabel => '2/2단계: 정보 입력';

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
  String get rectificationQaPriestSubtitle => '출생 차트를 분석하고 있어요';

  @override
  String get rectificationQaComposerPlaceholder => '답변을 입력해 주세요...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest가 차트를 읽고 있어요';

  @override
  String get rectificationQaQuotaExhausted =>
      '이번 달 보정 횟수를 모두 사용했어요. 다음 달에 출생 시간을 다시 보정해 주세요.';

  @override
  String get rectificationQaUpgradeRequired =>
      '이 계정의 무료 보정을 이미 사용했어요. 다시 보정하려면 Pro로 업그레이드해 주세요.';

  @override
  String get rectificationQaResultLabel => '예비 결과';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return '상승점 / 라그나: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => '적용';

  @override
  String get rectificationQaResultSkipButton => '건너뛰기';

  @override
  String get rectificationApplySheetTimeLabel => '선택한 출생 시간';

  @override
  String get rectificationApplySheetWarning =>
      '선택한 시간은 2일 안에 변경할 수 있어요. 이후에는 차트가 잠기며, 시간을 조정하려면 새 보정을 시작해야 해요.';

  @override
  String get rectificationApplySheetWarningHighlight => '2일';

  @override
  String get rectificationApplySheetConfirmButton => '확인 후 적용';

  @override
  String get rectificationApplySheetBackButton => '돌아가기';

  @override
  String get rectificationApplyToastSuccess =>
      '라이프 맵이 열렸어요! 2일 동안 다른 선택지로 무료 변경할 수 있어요.';

  @override
  String get rectificationSwapCountdownLabel => '수정 가능 시간';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days일';
  }

  @override
  String get rectificationSwapExplanation =>
      '아직 2일간의 무료 변경 기간이에요. 더 조정하고 싶다면 아래에서 다른 선택지를 골라주세요:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '신뢰도 $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => '새 선택지 적용';

  @override
  String get rectificationSwapRectifyAgainPrompt => '처음부터 다시 해볼까요?';

  @override
  String get rectificationSwapRectifyAgainLink => '다시 보정하기';

  @override
  String get currentSubscriptionTitle => '나의 구독';

  @override
  String get currentSubscriptionSubtitle => '요금제를 관리하고 포함된 혜택을 확인하세요';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro 월간';

  @override
  String get currentSubscriptionPlanYearly => 'Pro 연간';

  @override
  String get currentSubscriptionStatusActive => '이용 중';

  @override
  String get currentSubscriptionStatusGracePeriod => '유예 기간';

  @override
  String get currentSubscriptionStatusBillingRetry => '결제 재시도 중';

  @override
  String get currentSubscriptionStatusExpired => '만료';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return '다음 갱신일: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return '만료일: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ 월';

  @override
  String get currentSubscriptionPerYear => '/ 년';

  @override
  String get currentSubscriptionThanks =>
      'Pro를 정상적으로 이용 중이에요. Astara와 함께해 주셔서 감사해요.';

  @override
  String get currentSubscriptionIncludedFeatures => '포함된 PRO 기능';

  @override
  String get currentSubscriptionPurchased => 'Pro 회원이에요. 모든 프리미엄 기능이 열렸어요.';

  @override
  String get vedicProUnlimitedAudioReadings => '조티시 오디오 해석 무제한';

  @override
  String get vedicProDeepBirthChartInsights => '심층 출생 차트 해석';

  @override
  String get vedicProPriorityAstrologerSupport => '점성가의 우선 지원 및 조언';

  @override
  String get vedicProAdFreeEnvironment => '광고 없는 이용';

  @override
  String get vedicProEncryptedJournalBackup => '암호화된 오프라인 일기 백업 및 동기화';

  @override
  String get journalSignInToReset => '로그인 후 재설정';

  @override
  String get journalResetSuccessTitle => 'PIN이 재설정됐어요';

  @override
  String get journalResetSuccessDescription =>
      '새 PIN이 준비됐어요. 이제 새 PIN으로 일기를 열 수 있어요.';

  @override
  String get journalResetSuccessSettingsDescription =>
      '일기 PIN이 변경됐어요. 다음에 일기 잠금을 해제할 때 새 PIN을 사용해 주세요.';

  @override
  String get journalBackToSettings => '설정으로 돌아가기';

  @override
  String get userNotAuthenticated => '사용자 인증이 필요해요';

  @override
  String get commonSendFailedRetry => '전송하지 못했어요. 다시 시도해 주세요';

  @override
  String get commonSending => '전송 중';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간',
      one: '1시간',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => '구매 혜택 복원';

  @override
  String get recoverCosmicAccessDescription =>
      '이 App Store 계정이나 이전 기기에서 Pro를 구매했나요? 아래를 눌러 구매 내역을 복원하고 확인해 주세요.';

  @override
  String get synastryWindowOneYear => '앞으로 1년';

  @override
  String get synastryWindowThreeYears => '전후 3년';

  @override
  String get synastryWindowSevenYears => '앞으로 7년';

  @override
  String get synastryEmptyProfiles => '상대를 추가하고 두 사람의 궁합을 알아보세요.';

  @override
  String get synastryAddProfile => '상대 추가';

  @override
  String get synastryIntentLabel => '살펴볼 관계';

  @override
  String get synastryIntentLove => '사랑';

  @override
  String get synastryIntentFriendship => '우정';

  @override
  String get synastryIntentPartnership => '동반자 관계';

  @override
  String get synastrySubmit => '궁합 살펴보기';

  @override
  String synastryRemaining(int count) {
    return '남은 해석 횟수: $count';
  }

  @override
  String get synastryScreenTitle => '차트 궁합';

  @override
  String get synastryScreenSubtitle =>
      '쿤들리 밀란 원칙으로 두 출생 차트를 비교해 궁합의 패턴을 살펴보세요.';

  @override
  String get synastryOwnChartLabel => '나의 차트';

  @override
  String get synastryPartnerChartLabel => '상대의 차트';

  @override
  String get synastryAddChartAction => '추가';

  @override
  String get synastryFeatureCompatibilityPoints => '궁합 점수';

  @override
  String get synastryFeaturePlanetaryConjunctions => '행성의 합';

  @override
  String get synastryFeatureKarmicBonding => '영적 유대와 카르마적 인연 지표';

  @override
  String get synastryFeatureSealedRemedies => 'The Priest가 봉인해 전하는 점성술 처방';

  @override
  String get synastryHistoryTitle => '확인한 상대';

  @override
  String synastryProfileCapFree(int count) {
    return '무료 요금제의 프로필 $count개 한도에 도달했어요.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Pro로 업그레이드';

  @override
  String synastryProfileCapPro(int count) {
    return 'Pro 요금제의 프로필 $count개 한도에 도달했어요.';
  }

  @override
  String get synastryReadingPendingLabel => '불러오는 중';

  @override
  String get synastryBirthDateHint => '일 / 월 / 년';

  @override
  String get synastryBirthTimeHint => '시 : 분';

  @override
  String get synastryWindowLabel => '해석 기간';

  @override
  String get synastrySheetTitle => '새로운 사람 추가';

  @override
  String get synastrySheetSubtitle => '정확한 아슈타쿠타 궁합 계산을 위해 출생 정보를 정확히 입력해 주세요.';

  @override
  String get synastryBirthDateLabel => '생년월일';

  @override
  String get synastryBirthTimeLabel => '출생 시간';

  @override
  String get synastrySaveProfile => '상대 저장';

  @override
  String get synastryPendingTitle => '궁합 분석 중...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest가 정보를 읽고 연결하며 맞춤 해석을 준비하고 있어요. 몇 분 정도 걸릴 수 있어요.';

  @override
  String get synastryPendingPreparationTitle => '정보 모으기';

  @override
  String get synastryPendingPreparationDescription => '궁합 데이터를 비교하고 있어요';

  @override
  String get synastryPendingPreparationDescription2 => '두 사람의 정보를 정리하고 있어요';

  @override
  String get synastryPendingPreparationDescription3 => '두 차트를 함께 살펴보고 있어요';

  @override
  String get synastryPendingPreparationDescription4 => '해석에 필요한 데이터를 준비하고 있어요';

  @override
  String get synastryPendingNarrativeTitle => '궁합 해석 중';

  @override
  String get synastryPendingNarrativeDescription => '해석의 요소들을 연결하고 있어요';

  @override
  String get synastryPendingNarrativeDescription2 => '두 사람의 연결점을 살펴보고 있어요';

  @override
  String get synastryPendingNarrativeDescription3 => '공통점과 차이점을 살펴보고 있어요';

  @override
  String get synastryPendingNarrativeDescription4 => '서로 관계 맺는 방식을 살펴보고 있어요';

  @override
  String get synastryPendingFinalizationTitle => '마무리 중';

  @override
  String get synastryPendingFinalizationDescription => '결과는 알림에 저장돼요';

  @override
  String get synastryPendingLeaveHint => '이 페이지를 나갔다가 나중에 돌아와도 돼요.';

  @override
  String get welcomeToPro => 'Astara Pro에 오신 것을 환영해요';

  @override
  String get synastryViewLabel => '시너스트리 보기';

  @override
  String get lifeAspectUnlockReadingButton => '전체 해석 열기';

  @override
  String get synastryLockedUnlockButton => '편지 전체 열기';

  @override
  String get synastryLettersScreenTitle => '편지';

  @override
  String get synastryLettersEmpty => '아직 궁합 편지가 없어요. 시너스트리에서 시작해 보세요.';

  @override
  String get synastryLettersErrorTitle => '편지를 불러올 수 없어요.';

  @override
  String get synastryLettersErrorDescription => '연결 상태를 확인하고 다시 시도해 주세요.';

  @override
  String get synastryLettersRetry => '다시 시도';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return '궁합 편지 — $name님과의 $intent';
  }

  @override
  String get synastryLetterStateSealed => '봉인됨';

  @override
  String get synastryLetterStateOpened => '열어봄';

  @override
  String get synastryLetterStateLocked =>
      '요금제가 만료됐어요. 이 편지를 열 수 있는 요금제를 갱신하거나 다시 구독해 주세요.';

  @override
  String get synastryResultScreenTitle => '시너스트리 결과';

  @override
  String get synastryResultSealedTitle => '눌러서 해석 열기';

  @override
  String get synastryResultSealedSubtitle => '별이 전하는 두 사람의 인연을 알아보세요.';

  @override
  String get synastryResultOpenErrorTitle => '이 편지를 열 수 없어요.';

  @override
  String get synastryReadingScreenTitle => '봉인된 궁합 편지';

  @override
  String get synastryReadingTabOverview => '요약';

  @override
  String get synastryReadingTabScore => '궁합 점수';

  @override
  String get synastryReadingHighlightsHeading => '해석의 핵심';

  @override
  String get synastryReadingKootaHeading => '아슈타쿠타 상세 (8쿠타)';

  @override
  String get synastryReadingLockedTitle => '이 편지는 잠겨 있어요';

  @override
  String get synastryReadingLockedDescription =>
      '이 궁합 편지를 다시 읽으려면 해당 편지를 볼 수 있는 구독을 갱신하거나 다시 활성화해 주세요.';

  @override
  String get synastryReadingTightConjunctionsHeading => '근접한 합';

  @override
  String get synastryReadingOverviewLabel => '점성술 시너스트리 요약';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return '나의 상승점은 $signA\n$partnerName님의 상승점은 $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return '$partnerName님과 상승점 주인 행성의 관계: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => '같은 주인 행성';

  @override
  String get synastryLordRelationshipFriend => '우호적인 주인 행성';

  @override
  String get synastryLordRelationshipEnemy => '적대적인 주인 행성';

  @override
  String get synastryLordRelationshipNeutral => '중립적인 주인 행성';

  @override
  String get synastryReadingLagnaSameSign => '같은 상승점 별자리';

  @override
  String get synastryReadingLunarMansionsHeading => '달의 구역이 잇는 길';

  @override
  String get synastryDashaTagSupportive => '유리함';

  @override
  String get synastryDashaTagNeutral => '무난함';

  @override
  String get synastryDashaTagCaution => '주의';

  @override
  String get synastryDashaJourneyThisYear => '올해 두 사람의 관계 여정';

  @override
  String get synastryDashaLevelMajor => '대주기';

  @override
  String get synastryDashaLevelSub => '하위 주기';

  @override
  String get synastryDashaLevelSubSub => '세부 주기';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이벤트 $count개',
      one: '이벤트 1개',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => '매우 강함';

  @override
  String get synastryConjunctionStrengthStrong => '강한 끌림';

  @override
  String get synastryConjunctionStrengthModerate => '꾸준한 영향';

  @override
  String get synastrySubmissionSuccess => '프로필이 생성됐어요';

  @override
  String get synastryKootaSocialArchetype => '사회적 유형';

  @override
  String get synastryKootaMutualAttractionType => '상호 끌림 유형';

  @override
  String get synastryKootaLunarFortuneCycle => '달의 운세 주기';

  @override
  String get synastryKootaInstinctiveCompatibilityType => '본능적 궁합 유형';

  @override
  String get synastryKootaMentalRapport => '정신적 교감';

  @override
  String get synastryKootaTemperamentGroup => '기질 유형';

  @override
  String get synastryKootaMoonSignHarmony => '달 별자리의 조화';

  @override
  String get synastryKootaElementalChannel => '원소의 통로';

  @override
  String get synastryKootaUnknown => '궁합 요소';

  @override
  String get contentReadingLoadFailedTitle => '해석을 불러올 수 없어요';

  @override
  String get contentReadingLoadFailedDescription => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get tryAgain => '다시 시도';

  @override
  String get calendarPersonalPhases => '개인별 국면';

  @override
  String get calendarPersonalIntervals => '원래의 개인별 구간';

  @override
  String get calendarMuhurtaWindows => '목적별 시간대';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '인용에서 시간대 $count개가 생략됐어요.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '인용에서 구간 $count개가 생략됐어요.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle => '출생 시간 없이 계속할까요?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      '지금 계속할 수 있습니다. 나중에 주기에서 출생 시간을 찾아 적용하면 라이프 맵이 열립니다.';

  @override
  String get onboardingUnknownTimeAgree => '동의';

  @override
  String get onboardingChooseLanguage => '언어를 선택하세요';

  @override
  String get chartFindBirthTimeAction => '출생 시간 찾기';

  @override
  String get nakshatraAshwini => 'Ashwini (치유 & 새로움)';

  @override
  String get nakshatraBharani => 'Bharani (품음 & 변화)';

  @override
  String get nakshatraKrittika => 'Krittika (절단 & 정화)';

  @override
  String get nakshatraRohini => 'Rohini (성장 & 풍요)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (탐색 & 발견)';

  @override
  String get nakshatraArdra => 'Ardra (폭풍 & 변화)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (새로움 & 귀환)';

  @override
  String get nakshatraPushya => 'Pushya (양육 & 성장)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (포옹 & 결속)';

  @override
  String get nakshatraMagha => 'Magha (왕권 & 조상)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (즐거움 & 창의성)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (동반자 관계 & 헌신)';

  @override
  String get nakshatraHasta => 'Hasta (기술 & 장인 정신)';

  @override
  String get nakshatraChitra => 'Chitra (아름다움 & 찬란함)';

  @override
  String get nakshatraSwati => 'Swati (독립 & 자유)';

  @override
  String get nakshatraVishakha => 'Vishakha (야망 & 성취)';

  @override
  String get nakshatraAnuradha => 'Anuradha (우정 & 헌신)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (지도력 & 권위)';

  @override
  String get nakshatraMula => 'Mula (뿌리 & 기원)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (결단 & 승리)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (인내 & 개선)';

  @override
  String get nakshatraShravana => 'Shravana (경청 & 배움)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (부 & 리듬)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (치유 & 신비)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (깊이 & 지혜)';

  @override
  String get nakshatraRevati => 'Revati (번영 & 보호)';

  @override
  String get adsMeasurementTitle => '광고 측정';

  @override
  String get adsMeasurementDescription =>
      '광고 효과 측정을 위해 Astara가 설치, 체험, 구매 이벤트를 Google, Meta, TikTok과 공유하도록 허용할 수 있습니다. 앱 사용에는 영향을 주지 않으며 프로필에서 변경할 수 있습니다.';

  @override
  String get adsMeasurementAllow => '측정 허용';

  @override
  String get adsMeasurementDecline => '허용하지 않음';
}
