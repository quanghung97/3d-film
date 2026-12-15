// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => '首页';

  @override
  String get homeViewPaywall => '查看订阅页面';

  @override
  String homeGreeting(String name) {
    return '你好，$name！';
  }

  @override
  String get homeGreetingFallback => '你好！';

  @override
  String get homeUpcomingPlay => '播放';

  @override
  String get homeUpcomingTitle => '即将发生的事件';

  @override
  String get homeChatWithPriest => '与The Priest聊天';

  @override
  String get homeUpcomingTransitsEmpty => '未来 3 个月没有重要行运。';

  @override
  String get homeUpcomingTransitsLoadFailed => '无法加载即将到来的行运，请重试。';

  @override
  String get homeTransitOrbitLabel => '行运时间线';

  @override
  String get homeTransitOrbitToday => '当前';

  @override
  String get homeTransitOrbitTimingPast => '过去';

  @override
  String get homeTransitOrbitTimingOngoing => '进行中';

  @override
  String get homeTransitOrbitTimingFuture => '未来';

  @override
  String get homeTransitOrbitViewDetail => '查看详情';

  @override
  String get homeTransitOrbitAsk => '询问这次行运';

  @override
  String homeTransitHouseLabel(int house) {
    return '第$house宫';
  }

  @override
  String get homeTransitMilestoneEntry => '进入';

  @override
  String get homeTransitMilestoneExact => '精确时刻';

  @override
  String get homeTransitMilestoneExit => '离开';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': '吠陀星盘',
      'other': '恒星黄道星盘',
    });
    return '星盘关联 · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': '相位',
      'ingress': '事件',
      'event': '事件',
      'other': '$source',
    });
    return '$planet位于$sign，通过$_temp0与第$house宫相关联。';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '大运',
      'antar': '分运',
      'praty': '次分运',
      'other': '周期',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主周期',
      'antar': '子周期',
      'praty': '次级周期',
      'other': '周期',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String homeTransitChartPeriod(String tier, String lord) {
    return '$tier：$lord';
  }

  @override
  String homeTransitChartGovernedHouses(int count, String houses) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '掌管第$houses宫',
      one: '掌管第$houses宫',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return '本命位置：第$house宫';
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
      'direct': '直接',
      'indirect': '间接',
      'other': '星盘',
    });
    return '$planet行经$sign、第$house宫时，通过$lord（$tier）形成$_temp0关联。';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return '第$house宫：$theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => '周期';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => '这与你有什么关系';

  @override
  String get copy => '复制';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后发生',
      one: '1 天后发生',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return '发生于$time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => '向The Priest提问';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet位于$position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet从$fromSign进入了$toSign。';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet进入了$toSign。';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet在$sign开始逆行。';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet在$sign恢复顺行。';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet位于$sign，行运进入了新阶段。';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet目前位于$sign，让$focus的主题在这个星座的背景下展开。';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet从$fromPosition移至$toPosition，行运的背景随之改变。';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet正在行经$nakshatra。这一位置让$focus的主题有了更细致的表达。';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra由$ruler掌管，因此$ruler的影响为$planet的行运增添了另一层含义。';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet位于$nakshatra的第$division宿足，进一步细化了这一影响在月宿中的表达。';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet从$fromNakshatra月宿进入了$toNakshatra。';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet进入了$toNakshatra月宿。';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet在$sign内从$fromNakshatra移至$toNakshatra。行运仍在同一星座中，但$focus的主题现在带有$toNakshatra的特点。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet现在位于$sign内的$toNakshatra。因此，$focus的主题会通过这个月宿的特点表达。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra由$ruler掌管，因此$ruler的影响让这次行运的表达多了一层含义。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet现在位于$toNakshatra的第$pada宿足，进一步细化了这个月宿的影响。';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet从$nakshatra的第$fromPada宿足移至第$toPada宿足。';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet进入了$nakshatra的第$toPada宿足。';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet在$nakshatra内进入了新的宿足。';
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
    return '$planet在$sign内，从$nakshatra的第$fromPada宿足移至第$toPada宿足。这是同一月宿内更细微的变化，改变了$focus主题的表达方式。';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet现在位于$sign内$nakshatra的新宿足。月宿没有改变，但这一位置进一步细化了$focus主题的表达。';
  }

  @override
  String get transitDetailEventGuidance => '可以借这次变化，想一想这颗行星所突出呈现的主题。';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting，以自身所在星座为起点，对位于$aspectedSign的$aspected形成第$house宫位照射（Drishti）。这使$aspecting与$aspected所代表的主题直接关联。';
  }

  @override
  String homeTransitTimingHours(int count) {
    return '$count 小时后发生';
  }

  @override
  String get transitDetailClose => '关闭行运详情';

  @override
  String get transitDetailWesternNorthNode => '北交点';

  @override
  String get transitDetailWesternSouthNode => '南交点';

  @override
  String get transitDetailFocusSun => '目标、生命力与自我表达';

  @override
  String get transitDetailFocusMoon => '情绪、安全感与回应方式';

  @override
  String get transitDetailFocusMercury => '思考、沟通与处理信息的方式';

  @override
  String get transitDetailFocusVenus => '关系、和谐与你重视的事物';

  @override
  String get transitDetailFocusMars => '动力、行动与运用精力的方式';

  @override
  String get transitDetailFocusJupiter => '成长、信念与寻找意义的方式';

  @override
  String get transitDetailFocusSaturn => '责任、界限与需要用心建立的事物';

  @override
  String get transitDetailFocusRahu => '抱负、关注点与你向往的经历';

  @override
  String get transitDetailFocusKetu => '放下、超脱与已经熟悉的事物';

  @override
  String get transitDetailFocusUranus => '改变、自由与尝试不同方式的需求';

  @override
  String get transitDetailFocusNeptune => '直觉、理想与尚未完全明朗的事物';

  @override
  String get transitDetailFocusPluto => '转化、力量与深层改变';

  @override
  String get transitDetailFocusUnknown => '这颗行星所突出呈现的主题';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet继续行经$sign。';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已进入$sign，让$focus的主题进入新的背景。';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已进入$sign，为$focus的主题展开新的背景。';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已在$sign开始逆行，提醒你重新细看$focus的主题。';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已在$sign开始逆行，让$focus的主题再次成为值得细看的重点。';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已在$sign恢复顺行，标志着$focus的主题进入新阶段。';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet已在$sign恢复顺行，让$focus的主题进入新阶段。';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet仍在行经$sign。$focus的主题仍处于同一星座背景中，但行运的侧重点有所变化。';
  }

  @override
  String get transitDetailEventGuidanceRetrograde => '在这个主题中，现在有什么值得你重新认真审视？';

  @override
  String get transitDetailEventGuidanceDirect => '在这个主题中，有什么让你觉得已经可以向前推进？';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      '在同一个整体主题中，你是否注意到了细微变化？';

  @override
  String get transitDetailEventGuidanceVedicNakshatra => '留意行星进入新月宿后，侧重点如何改变。';

  @override
  String get transitDetailEventGuidanceVedicPada => '这个主题中的哪个小细节值得多一点关注？';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return '留意在这一阶段，$focus的主题可能以哪些不同方式出现。';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting正与位于$aspectedSign的$aspected产生联系。$aspecting所代表的成长、信念与意义，与$aspected所代表的情绪和内在回应相遇。';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting对位于$aspectedSign的$aspected形成第九位照射（Drishti）。$aspecting所代表的成长、信念与意义，指向$aspected所代表的情绪和内在回应。';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return '$castingFocus的主题正在与$receivingFocus的主题相互作用。';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      '更开阔的视角，能否帮你更清楚地理解自己的感受？';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected汇聚了各自的影响，让两颗行星所代表的主题同时更加突出。';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected形成支持性的联系。两颗行星的主题倾向于相互配合，为积极进展留出空间。';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected形成较紧张的联系。两颗行星主题间的差异更明显，可能需要更主动地回应。';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected形成和谐的联系。两颗行星的主题倾向于更自然地相互支持。';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected呈现相对的影响。这种联系提醒你看清双方，并在各自的主题之间寻找平衡。';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected形成不易协调的联系。两颗行星的主题可能需要调整，才能更好地配合。';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '位于$aspectingSign的$aspecting与位于$aspectedSign的$aspected产生联系，让两颗行星所代表的主题同时受到关注。';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return '当$aspecting的影响指向$aspected时，你觉得哪个主题现在最突出？';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return '当$aspecting与$aspected的主题同时浮现时，有什么值得你多关注？';
  }

  @override
  String get transitDetailReadingLabel => '这次行运意味着什么';

  @override
  String get transitDetailGuidanceLabel => '一个小建议';

  @override
  String homeTransitTimingMinutes(int count) {
    return '$count 分钟后发生';
  }

  @override
  String get homeTransitTimingEnded => '刚刚结束';

  @override
  String get astrologyPlanetSun => '太阳';

  @override
  String get astrologyPlanetMoon => '月亮';

  @override
  String get astrologyPlanetMercury => '水星';

  @override
  String get astrologyPlanetVenus => '金星';

  @override
  String get astrologyPlanetMars => '火星';

  @override
  String get astrologyPlanetJupiter => '木星';

  @override
  String get astrologyPlanetSaturn => '土星';

  @override
  String get astrologyPlanetRahu => '罗睺';

  @override
  String get astrologyPlanetKetu => '计都';

  @override
  String get astrologyPlanetUranus => '天王星';

  @override
  String get astrologyPlanetNeptune => '海王星';

  @override
  String get astrologyPlanetPluto => '冥王星';

  @override
  String get astrologyPlanetUnknown => '天体';

  @override
  String get vedicZodiacSignMesha => '白羊座';

  @override
  String get vedicZodiacSignVrishabha => '金牛座';

  @override
  String get vedicZodiacSignMithuna => '双子座';

  @override
  String get vedicZodiacSignKarka => '巨蟹座';

  @override
  String get vedicZodiacSignSimha => '狮子座';

  @override
  String get vedicZodiacSignKanya => '处女座';

  @override
  String get vedicZodiacSignTula => '天秤座';

  @override
  String get vedicZodiacSignVrishchika => '天蝎座';

  @override
  String get vedicZodiacSignDhanu => '射手座';

  @override
  String get vedicZodiacSignMakara => '摩羯座';

  @override
  String get vedicZodiacSignKumbha => '水瓶座';

  @override
  String get vedicZodiacSignMeena => '双鱼座';

  @override
  String get vedicZodiacSignUnknown => '其星座';

  @override
  String get purvaBhadrapadaNakshatra => 'Purva Bhadrapada (强烈 & 蜕变)';

  @override
  String get zodiacSignAries => '白羊座';

  @override
  String get zodiacSignTaurus => '金牛座';

  @override
  String get zodiacSignGemini => '双子座';

  @override
  String get zodiacSignCancer => '巨蟹座';

  @override
  String get zodiacSignLeo => '狮子座';

  @override
  String get zodiacSignVirgo => '处女座';

  @override
  String get zodiacSignLibra => '天秤座';

  @override
  String get zodiacSignScorpio => '天蝎座';

  @override
  String get zodiacSignSagittarius => '射手座';

  @override
  String get zodiacSignCapricorn => '摩羯座';

  @override
  String get zodiacSignAquarius => '水瓶座';

  @override
  String get zodiacSignPisces => '双鱼座';

  @override
  String get zodiacSignUnknown => '其星座';

  @override
  String get homeRectificationCtaTitle => '生时校正';

  @override
  String get homeRectificationCtaSubtitle => '更新你的出生时间';

  @override
  String get homeRectificationQuotaBlockedTitle => '本月校正次数已用完';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return '你已用完本月的校正次数。可于$date $time再次校正出生时间。';
  }

  @override
  String get notificationScreenTitle => '密封回信';

  @override
  String get notificationScreenEmpty => '暂无密封回信';

  @override
  String get notificationNew => '新消息';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count 小时';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count 天';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count 周';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count 个月';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count 年';
  }

  @override
  String get notificationDetailBannerLabel => '通知详情';

  @override
  String get notificationDetailClose => '关闭';

  @override
  String routeNotFound(String route) {
    return '未找到：$route';
  }

  @override
  String get lifeMap => '人生地图';

  @override
  String lifeMapHouseNumber(int number) {
    return '第$number宫';
  }

  @override
  String get chartLifeCyclesTitle => '人生周期';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '大运',
      'antar': '分运',
      'other': '次分运',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主周期',
      'antar': '子周期',
      'other': '次级周期',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => '暂无人生周期数据。';

  @override
  String get chartCycleLevelUnavailable => '暂无此层级的周期数据。';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return '还剩$duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return '$duration后开始';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '1 年',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月',
      one: '1 个月',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => '向The Priest提问';

  @override
  String get chartCycleAskPriestDescription => '询问这个人生周期，获取The Priest的指引。';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': '大运',
      'antar': '分运',
      'other': '次分运',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主周期',
      'antar': '子周期',
      'other': '次级周期',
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
    return '$dateRange的$period对我有什么影响？';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$majorPeriod中$dateRange的$period对我有什么影响？';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$majorPeriod的$subPeriod中，$dateRange的$period对我有什么影响？';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 天',
      one: '还剩 1 天',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后开始',
      one: '1 天后开始',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => '已结束';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '已过 $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '剩余 $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 宫位';

  @override
  String get chartLifeMapPlanetsTab => '9 颗行星';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return '月宿：$name（第$pada宿足）';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return '月宿：$name（第$quarter区段）';
  }

  @override
  String get chartLifeMapPlanetsEmpty => '暂无行星位置数据。';

  @override
  String get lifeMapChartEmpty => '暂无星盘详情。';

  @override
  String get lifeMapChartFailure => '无法加载你的星盘详情。';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure => '无法加载此说明，请重试。';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '你的第一宫',
      '2': '你的第二宫',
      '3': '你的第三宫',
      '4': '你的第四宫',
      '5': '你的第五宫',
      '6': '你的第六宫',
      '7': '你的第七宫',
      '8': '你的第八宫',
      '9': '你的第九宫',
      '10': '你的第十宫',
      '11': '你的第十一宫',
      '12': '你的第十二宫',
      'other': '你的宫位',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => '星座';

  @override
  String get houseDetailPlanets => '本宫行星';

  @override
  String houseDetailAskPriestDescription(String house) {
    return '询问你星盘中的$house，获取The Priest的指引';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '自我认同 · 外在形象 · 人生方向',
      '2': '价值观 · 资源 · 安全感',
      '3': '沟通 · 学习 · 联系',
      '4': '根源 · 家庭 · 归属感',
      '5': '创造力 · 恋爱 · 快乐',
      '6': '日常习惯 · 工作 · 身心健康',
      '7': '伴侣关系 · 合作 · 承诺',
      '8': '转化 · 亲密关系 · 共享资源',
      '9': '信念 · 探索 · 高等学习',
      '10': '方向 · 事业 · 责任',
      '11': '友谊 · 社群 · 理想',
      '12': '内心世界 · 独处 · 放下',
      'other': '你的本命星盘',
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
      'populated': '有$planets落入',
      'empty': '没有行星落入',
      'other': '行星数据暂不可用',
    });
    return '我的本命星盘中，位于$sign的$house，$_temp0，突出了哪些主题？';
  }

  @override
  String get houseDetailPlanetsEmpty => '本宫没有行星。';

  @override
  String get houseDetailPlanetsUnavailable => '暂无本宫行星数据。';

  @override
  String get houseDetailUnknownHouse => '宫位详情';

  @override
  String get houseDetailDirect => '顺行';

  @override
  String get houseDetailRetrograde => '逆行';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '自我认同与面对世界的方式',
      '2': '价值观与你积累的资源',
      '3': '沟通与日常联系',
      '4': '根源与内心的家',
      '5': '创造力与你的快乐来源',
      '6': '日常节奏与自我照顾',
      '7': '伴侣关系与有意义的联结',
      '8': '转化与表象之下的事物',
      '9': '信念与拓展视野',
      '10': '方向与你在世界中的位置',
      '11': '社群与对未来的期望',
      '12': '内心世界与放下',
      'other': '进一步了解你的本命星盘',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '第一宫关注自我认同、存在感和开始新事物的方式。你可以留意自己如何表达自我、面对新的经历。',
      '2': '第二宫关注个人资源、价值观和安全感。你可以思考自己积累和保留什么，以及什么对你有价值。',
      '3': '第三宫与学习、沟通和身边的联系有关。它关注你在日常生活中如何交流想法、表达自己的声音。',
      '4': '第四宫关注家庭、根源和情感基础。你可以思考归属感，以及让你感到被支持的私人空间。',
      '5': '第五宫关注创造力、情感和乐趣。它帮助你观察自己如何表达、玩乐，以及与有意义的事物建立联系。',
      '6': '第六宫关注日常习惯、工作和照顾。你可以留意小习惯如何支持身心健康和日常责任。',
      '7': '第七宫关注亲密的伴侣关系与合作。它关注你如何与他人相处、达成共识，以及平衡不同需求。',
      '8': '第八宫关注深层改变、共享资源和隐藏的事物。你可以思考信任、亲密关系，以及自己如何在转变中成长。',
      '9': '第九宫关注信念、高等学习和更广阔的视野。你可以思考经历如何塑造自己的观念和对意义的理解。',
      '10': '第十宫关注方向、责任和公共生活。它帮助你观察自己的贡献，以及希望长期发展的道路。',
      '11': '第十一宫关注友谊、社群和共同理想。你可以思考哪些人和期望让自己与更广阔的世界相连。',
      '12': '第十二宫关注独处、内心世界和放下。你可以静下来思考休息、未了的情绪，以及意识深处的模式。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries': '这个星座强调主动、勇气和直接表达。在这个宫位中，你可以思考自己如何开始行动、投入重要的事。',
      'taurus': '这个星座强调稳定、耐心和切实的价值。在这个宫位中，你可以思考什么让自己感到踏实。',
      'gemini': '这个星座强调好奇、交流和适应力。在这个宫位中，你可以思考自己探索的想法和对话。',
      'cancer': '这个星座强调照顾、归属感和情感记忆。在这个宫位中，你可以思考自己如何建立安全感与联系。',
      'leo': '这个星座强调创造力、温暖和自我表达。在这个宫位中，你可以思考自己如何自信、真诚地分享。',
      'virgo': '这个星座强调分辨力、实际的照顾和改进。在这个宫位中，你可以思考哪些细节和习惯能支持自己。',
      'libra': '这个星座强调平衡、合作和公平。在这个宫位中，你可以思考如何容纳不同观点。',
      'scorpio': '这个星座强调深度、信任和转化。在这个宫位中，你可以思考自己准备更坦诚地理解什么。',
      'sagittarius': '这个星座强调探索、信念和更广阔的视角。在这个宫位中，你可以思考什么能帮助自己突破熟悉的界限。',
      'capricorn': '这个星座强调责任、结构和耐心成长。在这个宫位中，你可以思考如何在照顾自身需求的同时，建立稳固的基础。',
      'aquarius': '这个星座强调独立、社群和新视角。在这个宫位中，你可以思考自己的独特性如何与更大的群体相连。',
      'pisces': '这个星座强调想象力、敏感和同理心。在这个宫位中，你可以思考如何聆听细微的感受，同时保持健康的界限。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': '生命力 • 自我认同 • 目标',
      'moon': '情绪 • 本能 • 滋养',
      'mercury': '思维 • 沟通 • 学习',
      'venus': '和谐 • 爱 • 价值观',
      'mars': '动力 • 勇气 • 行动',
      'jupiter': '成长 • 智慧 • 丰盛',
      'saturn': '自律 • 结构 • 责任',
      'rahu': '欲望 • 抱负 • 新方向',
      'ketu': '放下 • 洞察 • 过往教训',
      'uranus': '改变 • 原创性 • 觉醒',
      'neptune': '想象力 • 直觉 • 梦想',
      'pluto': '转化 • 力量 • 重生',
      'other': '你的本命星盘',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return '关于$planet';
  }

  @override
  String get planetDetailPlacements => '你的行星位置';

  @override
  String get planetDetailSign => '星座';

  @override
  String get planetDetailDegree => '度数';

  @override
  String get planetDetailHouse => '宫位';

  @override
  String get planetDetailNakshatra => '月宿';

  @override
  String get planetDetailPada => '宿足';

  @override
  String get planetDetailLunarMansion => '月宿';

  @override
  String get planetDetailQuarter => '区段';

  @override
  String get planetDetailStatus => '状态';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '位于$sign、$house、$mansion、$quarter的$planet，对我的本命星盘有什么影响？';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return '了解$planet的位置如何影响你的星盘，获取The Priest的指引';
  }

  @override
  String get overview => '概览';

  @override
  String get bottomNavHome => '首页';

  @override
  String get bottomNavAsk => '提问';

  @override
  String get bottomNavCalendar => '日历';

  @override
  String get calendarTitle => '日历';

  @override
  String get calendarSubtitle => '吠陀指引收件箱';

  @override
  String get calendarTabPersonalized => '专属日历';

  @override
  String get calendarTabJournal => '日记';

  @override
  String get calendarWindowVeryLucky => '大吉时段';

  @override
  String get calendarWindowLucky => '吉利时段';

  @override
  String get calendarWindowNeutral => '平常时段';

  @override
  String get calendarWindowCaution => '谨慎时段';

  @override
  String get calendarWindowBadLuck => '较不适宜的时段';

  @override
  String get calendarAskPriest => '向The Priest提问';

  @override
  String get calendarAskPriestCaption => '询问你的专属日历，获取The Priest的指引';

  @override
  String get calendarStatusSupportive => '有利';

  @override
  String get calendarStatusNeutral => '平常';

  @override
  String get calendarStatusCaution => '谨慎';

  @override
  String get calendarMonthLoadFailed => '无法加载本月的每日指引，请重试。';

  @override
  String get calendarPurposeContract => '签约';

  @override
  String get calendarPurposeConstruction => '动工';

  @override
  String get calendarPurposeBusiness => '商务';

  @override
  String get calendarPurposeProperty => '房产';

  @override
  String get calendarPurposeWeddings => '婚礼';

  @override
  String get calendarPurposeGrandOpening => '开业';

  @override
  String get calendarPurposeLongTravel => '远行';

  @override
  String get calendarPurposeLitigation => '诉讼';

  @override
  String get calendarPurposeMedicalTreatment => '就医';

  @override
  String get calendarPurposeStudy => '学习';

  @override
  String get calendarPurposeFinance => '财务';

  @override
  String get calendarPurposeOther => '其他';

  @override
  String get calendarMuhurtaLoadFailed => '无法加载当天的时段，请重试。';

  @override
  String get calendarMuhurtaNoLocation => '请开启定位，以便计算你所在地的适宜时段。';

  @override
  String get calendarMuhurtaEmpty => '当天暂无可显示的时段。';

  @override
  String get journalWriteCta => '写日记';

  @override
  String get bottomNavChart => '周期';

  @override
  String get chartTitle => '人生周期';

  @override
  String get chartSubtitle => '探索你的人生星盘';

  @override
  String get chartRectificationHint => '更新出生时间，让解读更准确！';

  @override
  String get chartRectificationRequiredHint => '更新出生时间，查看人生地图与人生主题';

  @override
  String get chartSynastryTitle => '合盘';

  @override
  String get chartSynastrySubtitle => '双人星盘';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '正在探索星盘中与精力和身心健康有关的主题',
      'career': '正在探索你的优势与职业方向',
      'finance': '正在探索你与金钱和资源的关系',
      'love': '正在探索星盘中的情感与关系主题',
      'spiritual': '正在探索意义与内在成长的主题',
      'other': '正在探索本命星盘的整体情况',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '正在结合星盘模式，了解你的日常平衡',
      'career': '正在结合星盘模式，了解工作中的成长机会',
      'finance': '正在结合星盘模式，了解你的财务重点',
      'love': '正在结合星盘模式，了解你建立关系的方式',
      'spiritual': '正在结合星盘模式，了解你的自我探索之路',
      'other': '正在整合星盘中的主要主题',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '正在整理照顾身心健康的不同视角',
      'career': '正在整理职业发展方面的不同视角',
      'finance': '正在整理资源管理方面的不同视角',
      'love': '正在整理联结与理解方面的不同视角',
      'spiritual': '正在整理内在探索方面的不同视角',
      'other': '正在为你的个人解读整理不同视角',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => '人生主题';

  @override
  String get bottomNavProfile => '我的';

  @override
  String get bottomNavFilm => '影片';

  @override
  String get filmYourSky => '你的星空';

  @override
  String get filmOverviewTitle => '按你的资料绘制的出生星盘。';

  @override
  String get filmExploreHint => '轻点上升点或行星查看位置，轻点星座或宫位编号打开对应宫位，也可以在探索中浏览详情。';

  @override
  String get filmViewAspect => '显示相位';

  @override
  String get filmHideAspect => '隐藏相位';

  @override
  String get filmAskNow => '立即提问';

  @override
  String get filmViewOverview => '查看概览';

  @override
  String get filmImageInformation => '图片信息';

  @override
  String get filmExploreMenu => '探索';

  @override
  String get filmSidebarBirthChart => '出生星盘';

  @override
  String get filmSettingsTitle => '设置';

  @override
  String get filmSettingsVoice => '视频语音';

  @override
  String get filmSettingsStyle => '视频风格';

  @override
  String get filmLineColor => '线条颜色';

  @override
  String get filmPreferenceChange => '更改';

  @override
  String get filmLineGreen => '绿色';

  @override
  String get filmLineBlue => '蓝色';

  @override
  String get filmLineWhite => '白色';

  @override
  String get filmLinePink => '粉色';

  @override
  String get filmVoiceDownloadStay => '正在下载语音，请停留在此页面。';

  @override
  String get filmVoiceTitle => '影片旁白';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => '正在检查语音包…';

  @override
  String filmVoiceDownloadSize(String size) {
    return '下载 $size MB，即可离线使用此语音。';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return '正在下载… $progress';
  }

  @override
  String get filmVoiceInstalled => '下次播放影片时即可使用。';

  @override
  String get filmVoiceDownloadFailed => '下载未完成。请检查网络连接或可用存储空间。';

  @override
  String get filmVoicePreviewFailed => '此设备无法播放语音样本。';

  @override
  String get filmVoiceRemoveFailed => '无法删除语音包。';

  @override
  String get filmVoiceDownload => '下载语音';

  @override
  String get filmVoicePreview => '试听';

  @override
  String get filmVoiceStopPreview => '停止试听';

  @override
  String get filmVoiceRemove => '删除语音包';

  @override
  String get filmVoiceClose => '关闭';

  @override
  String get filmVoiceSample => '每张星盘都能带来一个不同的视角。10月15日，抬头在夜空中寻找木星。';

  @override
  String get filmGenerationFailed => '影片服务无法生成你的星盘影片，请重试。';

  @override
  String get filmInvalidManifest => '影片数据无法读取，或与星盘不符，请重试。';

  @override
  String get filmServiceUnavailable => '影片服务暂时无法使用，请稍后再试。';

  @override
  String get filmLoadFailed => '无法加载您的星盘影片。请重试。';

  @override
  String get filmChartUnavailable => 'Film 暂无可用的星盘数据。';

  @override
  String get filmNarrationPreparing => '正在准备旁白。语音准备好后将播放影片。';

  @override
  String get filmGenerating => '正在生成影片。准备好后将自动播放。';

  @override
  String get filmNarrationFailed => '无法准备旁白。请点按重试。';

  @override
  String get askPriestTitle => '向The Priest提问';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return '今日剩余 $remaining 次，共 $limit 次';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max 字符';
  }

  @override
  String get loadingHide => '隐藏加载提示';

  @override
  String get paywallStartWithPro => '开始使用 Pro';

  @override
  String get paywallPlanWeekly => '周订阅';

  @override
  String get paywallPlanMonthly => '月订阅';

  @override
  String get paywallPlanAnnual => '年订阅';

  @override
  String get paywallAnnualTrial => '免费试用 3 天';

  @override
  String get welcomeTitle => '欢迎';

  @override
  String get welcomeSubtitle => '一个简单的应用，满足你的所需。';

  @override
  String get welcomeGetStarted => '开始使用';

  @override
  String get welcomeAlreadyHaveAccount => '已有账号？';

  @override
  String get welcomeLogIn => '登录';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingGetStarted => '开始使用';

  @override
  String get onboardingSlide1Title => '认识The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest用亲切易懂的语言分享古老智慧。即使不了解占星或吠陀，你也能读懂这些解读。';

  @override
  String get onboardingSlide2Title => '探索你的命运';

  @override
  String get onboardingSlide2Description => '了解天体运行，为生活、事业和感情做好规划';

  @override
  String get onboardingSlide3Title => '神圣来信';

  @override
  String get onboardingSlide3Description => '根据你的问题和喜欢的语气，提供专属回答。';

  @override
  String get onboardingSlide4Title => '找到真实的出生时间';

  @override
  String get onboardingSlide4Description =>
      '“为什么占星对我似乎不准？”\n也许是出生时间不准确，一起来找出答案！';

  @override
  String get onboardingSlide5Title => '了解你们的缘分';

  @override
  String get onboardingSlide5Description => '探索你与特别之人之间的吸引力、情感模式和长期发展潜力。';

  @override
  String get onboardingSlide6Title => '跟随星象，把握时机';

  @override
  String get onboardingSlide6Description => '借助吠陀指引，更有信心地在合适的时刻行动，把握最佳机会。';

  @override
  String get onboardingAstrologyAlignment => '占星校准';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get onboardingProfileTitle => '介绍一下你自己';

  @override
  String get onboardingYourName => '你的姓名 *';

  @override
  String get onboardingNamePlaceholder => '输入姓名';

  @override
  String get onboardingGender => '性别 *';

  @override
  String get onboardingGenderFemale => '女';

  @override
  String get onboardingGenderMale => '男';

  @override
  String get onboardingGenderOther => '其他';

  @override
  String get onboardingGenderPreferNotToSay => '不愿透露';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingCreateBirthChart => '创建你的本命星盘';

  @override
  String get onboardingCompleteFailed => '无法完成个人资料，请检查网络连接后重试。';

  @override
  String get onboardingConsentTitle => '开始之前';

  @override
  String get onboardingConsentCardTitle => '吠陀智慧与指引';

  @override
  String get onboardingConsentDescription =>
      'Astara 基于恒星黄道占星体系提供占星计算和解读。\n\n这些内容仅供自我反思和个人探索。占星不能替代医疗、法律或财务建议。';

  @override
  String get onboardingConsentAcknowledgement => '我了解这些计算的用途，并同意个性化心灵指引的相关条款。';

  @override
  String get onboardingConsentReadOur => '阅读我们的';

  @override
  String get onboardingTermsOfService => '服务条款';

  @override
  String get onboardingConsentAnd => '和';

  @override
  String get onboardingPrivacyPolicy => '隐私政策';

  @override
  String get ahaMomentEyebrow => '你的免费星盘解读';

  @override
  String get ahaMomentTitle => '初次了解自己';

  @override
  String get ahaMomentQuestionPrefix => '问：';

  @override
  String get ahaMomentEmpty => '你的首次解读暂未就绪。你可以继续探索 Astara。';

  @override
  String get ahaMomentCardTitle => '占星解读';

  @override
  String get ahaMomentContent =>
      '在你出生的那一刻，天体的排列在关系与奉献的宫位中开启了一段重要的心灵旅程。\n\nThe Priest的智慧如是说：“你所追寻的，也正以光速奔向你。”';

  @override
  String get onboardingBirthDateTitle => '你的出生日期是？';

  @override
  String get onboardingBirthDateCardTitle => '生日之书';

  @override
  String get onboardingAddressTitle => '你出生在哪里？';

  @override
  String get onboardingAddressCityLabel => '出生城市';

  @override
  String get onboardingAddressSearchHint => '搜索城市';

  @override
  String get onboardingAddressSelect => '选择';

  @override
  String get onboardingAddressSearchLoading => '搜索中……';

  @override
  String get onboardingAddressSearchEmpty => '未找到城市';

  @override
  String get onboardingAddressSearchError => '无法加载城市';

  @override
  String get onboardingBirthTimeTitle => '你知道准确的出生时间吗？';

  @override
  String get onboardingBirthTimeKnownTitle => '是的，我知道出生时间';

  @override
  String get onboardingBirthTimeKnownDescription =>
      '准确的出生时间有助于计算上升星座、月宿，并解锁完整的互动人生地图。';

  @override
  String get onboardingBirthTimeUnknownTitle => '不，我不知道出生时间';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      '你可以先继续，稍后在“周期”中推算并应用出生时间，即可解锁人生地图。';

  @override
  String get onboardingBirthTimePickerTitle => '你几点出生？';

  @override
  String get onboardingBirthTimePickerEyebrow => '第 1/2 步：初步了解';

  @override
  String get onboardingBirthTimePickerDescription =>
      '出生时间会影响上升星座（Lagna）及其他星盘计算。资料越准确，解读就越精准。';

  @override
  String get onboardingBirthTimePickerUnknownTitle => '我不知道出生时间';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      '你可以先继续，之后通过生时校正来调整出生时间。';

  @override
  String get onboardingInterestsTitle => '你最关注什么？';

  @override
  String get onboardingInterestsDescription => '选择你想重点了解的人生领域。这些选择将用于你的首次免费解读。';

  @override
  String get onboardingInterestsPrompt => '这将成为首页的主要关注主题。';

  @override
  String get onboardingInterestHealth => '健康';

  @override
  String get onboardingInterestCareer => '事业';

  @override
  String get onboardingInterestFinance => '财务';

  @override
  String get onboardingInterestSpirituality => '心灵成长';

  @override
  String get onboardingInterestLovePartnership => '爱情／伴侣关系';

  @override
  String get onboardingInterestFamily => '家庭';

  @override
  String get onboardingInterestFengShuiLifestyle => '风水／生活方式';

  @override
  String get onboardingReadingVoiceTitle => '选择解读风格';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => '数字灵魂伴侣';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      '直觉敏锐、温暖且富有同理心';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => '暖心朋友';

  @override
  String get onboardingReadingVoiceWarmFriendDescription => '亲切交流，给予支持';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => '务实教练';

  @override
  String get onboardingReadingVoicePracticalCoachDescription => '注重行动，直接明了';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => '传统吠陀占星师';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription => '以传统吠陀占星解读为基础';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => '诗意叙述者';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      '叙事生动，富有象征意味';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => '新手友好';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription => '解释清晰简单';

  @override
  String get onboardingReadingLengthTitle => '你希望解读有多详细？';

  @override
  String get onboardingReadingLengthBriefTitle => '简短';

  @override
  String get onboardingReadingLengthBriefDescription => '快速概览';

  @override
  String get onboardingReadingLengthBalancedTitle => '适中';

  @override
  String get onboardingReadingLengthBalancedDescription => '更深入的背景说明';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => '深度解读';

  @override
  String get onboardingReadingLengthPracticalCoachDescription => '更深入、更细致的解读';

  @override
  String get onboardingTimePickerHour => '时';

  @override
  String get onboardingTimePickerMinute => '分';

  @override
  String get onboardingTimePickerPeriod => '时段';

  @override
  String get onboardingTimePickerAm => '上午';

  @override
  String get onboardingTimePickerPm => '下午';

  @override
  String get onboardingMonthJanuary => '一月';

  @override
  String get onboardingMonthFebruary => '二月';

  @override
  String get onboardingMonthMarch => '三月';

  @override
  String get onboardingMonthApril => '四月';

  @override
  String get onboardingMonthMay => '五月';

  @override
  String get onboardingMonthJune => '六月';

  @override
  String get onboardingMonthJuly => '七月';

  @override
  String get onboardingMonthAugust => '八月';

  @override
  String get onboardingMonthSeptember => '九月';

  @override
  String get onboardingMonthOctober => '十月';

  @override
  String get onboardingMonthNovember => '十一月';

  @override
  String get onboardingMonthDecember => '十二月';

  @override
  String get onboardingDatePickerDay => '日';

  @override
  String get onboardingDatePickerMonth => '月';

  @override
  String get onboardingDatePickerYear => '年';

  @override
  String get loginTitle => '登录';

  @override
  String get loginSubtitle => '选择一种方式继续。';

  @override
  String get loginWelcomeSubtitle => '深入了解自己';

  @override
  String get loginWelcomeSubtitleEmphasis => '达到前所未有的深度';

  @override
  String get loginSignUpWithApple => '使用 Apple 注册';

  @override
  String get loginSignUpWithGoogle => '使用 Google 注册';

  @override
  String get loginSignUpWithFacebook => '使用 Facebook 注册';

  @override
  String get loginContinueWithGoogle => '使用 Google 继续';

  @override
  String get loginContinueWithFacebook => '使用 Facebook 继续';

  @override
  String get loginContinueWithApple => '使用 Apple 继续';

  @override
  String get loginTermsAgreement => '我同意服务条款和隐私政策';

  @override
  String get loginTermsRequired => '请同意条款后继续';

  @override
  String get loginFailedGeneric => '登录失败，请重试。';

  @override
  String get deepenYourCosmicJourneyTitle => '深入探索你的星象之旅';

  @override
  String get deepenYourCosmicJourneyDescription => '解锁深入的玄学计算与每日运势。';

  @override
  String get proAskPriestDaily => '每天向The Priest提问 8 次';

  @override
  String get proExplorePersonalProfiles => '共可保存 4 份合盘档案（免费 1 份，Pro 额外增加 3 份）';

  @override
  String get proDiscoverSynastry => '通过合盘了解关系互动';

  @override
  String get proFreeBirthChartRectification => '通过免费生时校正完善本命星盘';

  @override
  String get lifetimeAskPriestDaily => '每天向The Priest提问 10 次';

  @override
  String get lifetimeExploreProfiles => '探索最多 8 份档案';

  @override
  String get lifetimePayOnceForever => '一次付费，永久探索。';

  @override
  String get lifetimeDiscoverSynastry => '通过合盘探索更深的联结';

  @override
  String get lifetimeFreeBirthChartRectification => '通过免费生时校正完善本命星盘';

  @override
  String get planTypeMonthly => '月订阅';

  @override
  String get planTypeAnnual => '年订阅';

  @override
  String get billedMonthly => '按月计费';

  @override
  String get billedAnnual => '按年计费';

  @override
  String get proAstrologer => '专业占星师';

  @override
  String startWithProTrial(int days) {
    return '开启 Pro（试用 $days 天）';
  }

  @override
  String get trialCancelAnytime => '无需承诺，可随时在设置中取消试用。';

  @override
  String get continueWithFree => '继续使用免费版';

  @override
  String get paywallTitle => '深入探索你的星象之旅';

  @override
  String get paywallBenefit1Title => '无限使用';

  @override
  String get paywallBenefit1Description => '不限次数使用全部功能。';

  @override
  String get paywallBenefit2Title => '无广告';

  @override
  String get paywallBenefit2Description => '享受不受打扰的体验。';

  @override
  String get paywallBenefit3Title => '优先支持';

  @override
  String get paywallBenefit3Description => '需要时更快获得帮助。';

  @override
  String get paywallBenefit4Title => '抢先体验';

  @override
  String get paywallBenefit4Description => '提前试用新功能。';

  @override
  String get paywallCta => '订阅';

  @override
  String paywallAnnualSavings(String amount) {
    return '节省 $amount';
  }

  @override
  String get paywallRestore => '恢复购买';

  @override
  String get paywallPurchaseSuccess => '一切就绪！';

  @override
  String get paywallPurchaseFailed => '购买失败，请重试。';

  @override
  String get paywallNoPurchases => '没有可恢复的购买记录。';

  @override
  String get apiErrorNetwork => '无网络连接。';

  @override
  String get apiErrorTimeout => '请求超时，请重试。';

  @override
  String get apiErrorServer => '服务器出现问题。';

  @override
  String get apiErrorUnauthorized => '请重新登录。';

  @override
  String get apiErrorForbidden => '你没有执行此操作的权限。';

  @override
  String get apiErrorNotFound => '未找到你要查找的内容。';

  @override
  String get apiErrorValidation => '请检查标出的字段。';

  @override
  String get apiErrorRateLimited => '请求过多，请稍后重试。';

  @override
  String get apiErrorGeneric => '出现了问题。';

  @override
  String get welcomeGivingJourneyTitle => '开启你的奉献之旅';

  @override
  String get apiErrorConflict => '此操作与当前状态冲突，请刷新后重试。';

  @override
  String get apiErrorLocked => '此操作已暂时锁定，请稍后重试。';

  @override
  String get apiErrorAuthSessionRevoked => '登录会话已结束，请重新登录。';

  @override
  String get apiErrorAuthDeletionInProgress => '此账号正在删除中，请稍后重试。';

  @override
  String get apiErrorAuthQuotaIdentityConflict => '此登录方式已关联其他账号。';

  @override
  String get apiErrorAuthInvalidSession => '登录会话已失效，请重试。';

  @override
  String get apiErrorAuthIdentityConflict => '此登录方式已关联其他账号。';

  @override
  String get apiErrorAuthAccessRestricted => '你的账号目前无法使用此功能。';

  @override
  String get apiErrorAuthJournalLocked => '错误尝试次数过多，日记已暂时锁定，请稍后重试。';

  @override
  String get apiErrorAuthInvalidSocialCredential => '无法验证你的社交账号登录，请重新登录。';

  @override
  String get apiErrorAuthSessionExpired => '登录会话已过期，请重新登录。';

  @override
  String get apiErrorAuthSessionUnavailable => '登录会话已不可用，请重新登录。';

  @override
  String get apiErrorAuthProviderAlreadyLinked => '此社交账号已关联其他账号。';

  @override
  String get apiErrorAuthLastSignInMethod => '无法移除唯一的登录方式，请先添加另一种登录方式。';

  @override
  String get apiErrorNoPurchases => '没有可恢复的购买记录。';

  @override
  String get apiErrorPaymentUnsupported => '不支持此付款方式。';

  @override
  String get apiErrorPaymentInvalidReceipt => '无法验证此次购买，请重试。';

  @override
  String get apiErrorPaymentExpiredReceipt => '此次购买已失效。';

  @override
  String get apiErrorPaymentProductMismatch => '购买的产品与所选方案不符。';

  @override
  String get apiErrorPaymentPlanNotFound => '未找到此次购买对应的订阅方案。';

  @override
  String get apiErrorPaymentVerificationLimit => '购买验证次数过多，请稍后重试。';

  @override
  String get apiErrorPaymentGatewayUnavailable => '支付服务暂不可用，请稍后重试。';

  @override
  String get apiErrorPaymentInvalid => '无法验证付款信息。';

  @override
  String get apiErrorPaymentPending => '购买仍在处理中，请稍后重试。';

  @override
  String get apiErrorPaymentEntitlementFailed => '无法激活此次购买，请重试。';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount => '此订阅已关联其他账号。';

  @override
  String get apiErrorAffirmationLimit => '今日肯定语重新生成次数已用完。';

  @override
  String get apiErrorPremiumRequired => '此功能需要 Premium 订阅。';

  @override
  String get apiErrorQuotaExceeded => '已达到当前使用上限，请稍后重试。';

  @override
  String get apiErrorStoryQuotaExceeded => '已达到故事数量上限。';

  @override
  String get apiErrorResourceNotFound => '未找到此内容，或内容已不可用。';

  @override
  String get apiErrorInvalidResourceState => '此内容的当前状态不支持该操作。';

  @override
  String get apiErrorTooManyGoals => '最多可选择 3 个目标。';

  @override
  String get apiErrorGoalTooLong => '目标内容过长，请缩短。';

  @override
  String get apiErrorContentTooShort => '请输入至少 50 个字符。';

  @override
  String get apiErrorStorage => '无法上传或访问此文件，请重试。';

  @override
  String get apiErrorAiUnavailable => '解读服务暂不可用，请稍后重试。';

  @override
  String get apiErrorJobDispatch => '无法发起此请求，请重试。';

  @override
  String get journalPinSetupTitle => '创建新 PIN 码';

  @override
  String get journalPinSetupDescription => '设置 6 位 PIN 码，保护你的日记隐私。';

  @override
  String get journalPinConfirmTitle => '确认 PIN 码';

  @override
  String get journalPinConfirmDescription => '再次输入 PIN 码，确认无误。';

  @override
  String get journalPinRequiredHint => '每次打开日记都需要输入 PIN 码。';

  @override
  String get journalPinMismatchError => '两次输入的 PIN 码不一致，请重试。';

  @override
  String get journalPinSetupFailedError => '无法设置 PIN 码，请重试。';

  @override
  String get journalPinDeleteSemantics => '删除一位数字';

  @override
  String get journalEnterPinTitle => '输入 PIN 码';

  @override
  String get journalEnterPinDescription => '输入 PIN 码，解锁日记';

  @override
  String get journalSecureLedgerTitle => '日记安全';

  @override
  String get journalProtectedTitle => '你的日记已受保护';

  @override
  String get journalProtectedDescription => 'PIN 码已创建，你的私人记录现已受到保护。';

  @override
  String get journalProtectedCta => '查看日记';

  @override
  String get journalLockedAppBarTitle => '访问已暂停';

  @override
  String get journalLockedTitle => '日记已锁定';

  @override
  String get journalLockedCountdownLabel => '错误尝试次数过多，请等待：';

  @override
  String get journalLockedDescription => '为保障安全，日记访问已暂时锁定。';

  @override
  String get journalLockedBackHome => '返回首页';

  @override
  String get journalForgotPin => '忘记 PIN 码？';

  @override
  String get journalResetPinAppBarTitle => '重置日记 PIN 码';

  @override
  String get journalResetPinTitle => '重置 PIN 码';

  @override
  String get journalResetPinDescription => '请重新登录以创建新 PIN 码。当前 PIN 码将被替换。';

  @override
  String get journalResetPinWarning => '为保护隐私，旧 PIN 码一经替换便无法恢复。';

  @override
  String get journalPinWrongError => 'PIN 码错误，请重试。';

  @override
  String get journalReauthAccountMismatchError => '此登录属于其他账号。请使用你要解锁日记的账号登录。';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还可尝试 $countString 次',
      one: '还可尝试 1 次',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => '允许The Priest阅读你的日记';

  @override
  String get journalAiOptinSubtitle => '根据你的记录提供个性化解读。';

  @override
  String get journalAiOptinConsentTitle => '允许The Priest阅读你的日记吗？';

  @override
  String get journalAiOptinConsentDescription =>
      '是否允许The Priest阅读日记，为你提供个性化解读？你可以随时关闭。';

  @override
  String get journalAiOptinConsentAccept => '允许';

  @override
  String get journalAiOptinConsentDecline => '暂不';

  @override
  String get journalChangePinTitle => '更改日记 PIN 码';

  @override
  String get journalChangePinCurrentStep => '输入当前 PIN 码';

  @override
  String get journalChangePinCurrentDescription => '选择新 PIN 码前，请先确认身份。';

  @override
  String get journalChangePinUpdatedTitle => '日记 PIN 码已更新';

  @override
  String get journalChangePinUpdatedDescription => '你的日记现已由新 PIN 码保护。';

  @override
  String get journalChangePinUpdatedCta => '完成';

  @override
  String get journalChangePinMismatchError => '两次输入的 PIN 码不一致，请重新输入新 PIN 码。';

  @override
  String get journalChangePinWrongCurrentError => '当前 PIN 码错误。';

  @override
  String get journalChangePinSuccess => '日记 PIN 码已更改。';

  @override
  String get journalChangePinForgotCta => '忘记 PIN 码？';

  @override
  String get journalReauthExpiredError => '此次登录确认耗时过长，请重新登录以重置 PIN 码。';

  @override
  String get journalEmptyTitle => '你的日记，等你落笔。';

  @override
  String get journalEmptyDescription => '记下想法、情绪、梦境或感悟。每篇记录都是你个人旅程的一部分。';

  @override
  String get journalEmptyCta => '写下第一篇日记';

  @override
  String get journalCalendarDayEmpty => '当天没有日记。';

  @override
  String get journalLockedPromptMessage => '请输入 PIN 码以使用此功能。';

  @override
  String get journalLockedPromptCta => '输入 PIN 码';

  @override
  String get journalLoadFailedMessage => '无法加载你的日记。';

  @override
  String get journalRetryCta => '重试';

  @override
  String get journalCalendarWeekdaySu => '日';

  @override
  String get journalCalendarWeekdayMo => '一';

  @override
  String get journalCalendarWeekdayTu => '二';

  @override
  String get journalCalendarWeekdayWe => '三';

  @override
  String get journalCalendarWeekdayTh => '四';

  @override
  String get journalCalendarWeekdayFr => '五';

  @override
  String get journalCalendarWeekdaySa => '六';

  @override
  String get journalCalendarDayEntriesEmpty => '当天没有日记。';

  @override
  String get journalComposeWriteTitle => '写日记';

  @override
  String get journalComposeEditTitle => '编辑日记';

  @override
  String get journalComposeSave => '保存';

  @override
  String get journalComposeTitlePlaceholder => '标题';

  @override
  String get journalComposeBodyPlaceholder => '写下此刻的想法……';

  @override
  String get journalDetailTitle => '查看日记';

  @override
  String get journalDetailEditCta => '编辑日记';

  @override
  String get journalDeleteConfirmTitle => '删除这篇日记？';

  @override
  String get journalDeleteConfirmDescription => '这篇日记将被永久删除，此操作无法撤销。';

  @override
  String get journalDeleteConfirmCancelCta => '取消';

  @override
  String get journalDeleteConfirmCta => '删除';

  @override
  String get journalSaveConfirmTitle => '日记已保存';

  @override
  String get journalSaveConfirmDescription => '想再回顾时，随时都可以回来阅读。';

  @override
  String get journalSaveConfirmSaveCta => '查看日记';

  @override
  String get journalSaveConfirmDiscardCta => '返回列表';

  @override
  String get journalCancelTitle => '放弃这篇日记？';

  @override
  String get journalCancelDescription => '放弃后，未保存的修改将丢失。';

  @override
  String get journalCancelKeepWritingCta => '继续写';

  @override
  String get journalCancelDiscardCta => '放弃日记';

  @override
  String get journalSaveSuccessMessage => '日记已成功保存。';

  @override
  String get journalBodyCannotBeEmpty => '日记正文不能为空。';

  @override
  String get journalTitleCannotBeEmpty => '日记标题不能为空。';

  @override
  String get deleteJournalLabel => '删除日记';

  @override
  String get conversationAskTitle => '向The Priest提问';

  @override
  String get conversationAskDescription => '说说你的疑问。The Priest会参考你的星盘，提供见解与指引。';

  @override
  String get conversationAskPlaceholder => '输入你的问题……';

  @override
  String get conversationAskQuotaExhausted => '今日提问次数已用完，请明天再来。';

  @override
  String get conversationAskQuotaFreeExhausted => '你今天向The Priest提问的次数已用完';

  @override
  String get conversationAskQuotaUpgrade =>
      '升级 Astara Pro，与The Priest交流，获取专属指引。';

  @override
  String conversationAskQuota(int remaining, int total) {
    return '今日剩余 $remaining/$total 次提问';
  }

  @override
  String get conversationAskSuggestions => '不知道问什么？';

  @override
  String get conversationAskSendSemantics => '发送问题';

  @override
  String get conversationAskHistoryUnreadSemantics => '历史记录，有未读回信';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet => '为了实现目标，我今天该发消息还是当面见面？';

  @override
  String get conversationGuideTravelOrSave => '近期我该去旅行还是存钱？';

  @override
  String get conversationGuideExReturn => '前任有可能回来吗？';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => '历史记录';

  @override
  String get conversationQuestionsTitle => '问题';

  @override
  String get askLetterListTitle => '你的来信';

  @override
  String get askLetterListSubtitle => '吠陀指引收件箱';

  @override
  String get askLetterListToday => '今天';

  @override
  String get askLetterListYesterday => '昨天';

  @override
  String get askLetterListEmpty => '你的来信将显示在这里。';

  @override
  String get askLetterListComposeSemantics => '向The Priest提问';

  @override
  String get conversationListEmptyTitle => '你的信箱暂时很安静。';

  @override
  String get conversationListEmptyDescription => '发送第一个问题，获取The Priest的回答。';

  @override
  String get conversationListStartAsking => '开始提问';

  @override
  String get conversationSuggestionTopicGeneral => '综合';

  @override
  String get conversationSuggestionTopicSelf => '自我';

  @override
  String get conversationSuggestionTopicLove => '爱情';

  @override
  String get conversationSuggestionTopicSocial => '社交';

  @override
  String get conversationSuggestionTopicWork => '工作';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      '这周可能有哪些意外变化，我该如何准备？';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      '今天有件重要的事要处理，有哪些有利于我的能量？';

  @override
  String get conversationSuggestionGeneralPlanWeek => '我该如何安排这一周，充分利用状态最好的日子？';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      '为了让明天更顺利，我最该专注哪一件事？';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      '这一周的主要主题是什么，我该把注意力放在哪里？';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      '今年接下来的时间里，我的转折点在哪里？';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      '我正在考虑一个重要的人生选择。什么时候我能最清醒地做决定？';

  @override
  String get conversationSuggestionGeneralGetaway => '我很想出去走走。今年哪个时段最适合旅行？';

  @override
  String get conversationSuggestionGeneralNewCity => '我想换个城市重新开始，现在时机合适吗？';

  @override
  String get conversationSuggestionGeneralOwnHome => '在拥有自己的家、安定下来之前，我该考虑什么？';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      '我看中了一件大额商品，现在该买还是先等等？';

  @override
  String get conversationSuggestionGeneralRefreshLook => '我想换个形象，现在适合做改变吗？';

  @override
  String get conversationSuggestionGeneralGrowthChapter => '人生的哪个阶段最有成长和收获？';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      '我总遇到相同的情况，有什么模式是我需要打破的？';

  @override
  String get conversationSuggestionGeneralRoughPatch => '我最近过得不太顺，什么能帮我走出低谷？';

  @override
  String get conversationSuggestionGeneralAnchor => '生活中有太多变化，什么能让我稳住自己？';

  @override
  String get conversationSuggestionGeneralGoodSeason => '最近一切顺利，我该如何维持这段好时光？';

  @override
  String get conversationSuggestionGeneralDream => '昨晚的梦让我一直在意，它可能有什么含义？';

  @override
  String get conversationSuggestionGeneralRituals => '这周有哪些小仪式或幸运象征能让我更有精神？';

  @override
  String get conversationSuggestionGeneralYearLesson => '今年我需要学会什么？';

  @override
  String get conversationSuggestionSelfTrueSelf => '抛开每天扮演的角色，真正的我是什么样的？';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      '我有哪些天赋还没充分发挥，又有哪些习惯阻碍了我？';

  @override
  String get conversationSuggestionSelfSelfTrust => '什么能帮助我更相信自己，坚定地做自己？';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      '我有些不喜欢自己的地方，该如何与它们和解？';

  @override
  String get conversationSuggestionSelfNextGrowth => '我接下来最适合在哪个人生领域成长？';

  @override
  String get conversationSuggestionSelfJoy => '什么真正让我快乐，我该如何为它留出更多空间？';

  @override
  String get conversationSuggestionSelfOverthinking => '我做选择时总想太多，怎样才能更轻松地决定？';

  @override
  String get conversationSuggestionSelfIntuition => '我该如何分辨直觉和恐惧？';

  @override
  String get conversationSuggestionSelfQuietPractice => '哪种安静的练习最能让我平静下来？';

  @override
  String get conversationSuggestionSelfCenteredTime => '一天中什么时候，我最容易感到内心安定？';

  @override
  String get conversationSuggestionSelfSteadyMood => '我的情绪时高时低，什么能让我每天更稳定？';

  @override
  String get conversationSuggestionSelfMotivation => '最近做事没什么动力，怎样才能重新找回干劲？';

  @override
  String get conversationSuggestionSelfLighterLoad => '要处理的事情让我压力很大，怎样才能减轻负担？';

  @override
  String get conversationSuggestionSelfDirection => '最近我失去了方向感，迈出哪一小步能帮我找回来？';

  @override
  String get conversationSuggestionSelfUnwind => '紧张的一天过后，什么是最适合我的健康放松方式？';

  @override
  String get conversationSuggestionSelfDailyRoutine => '怎样的日常安排能让我状态最好？';

  @override
  String get conversationSuggestionSelfMoneyRelationship => '从更深层看，我与金钱的关系是什么？';

  @override
  String get conversationSuggestionSelfEmotionalNeeds => '我的本命星盘如何描述我的情感需求？';

  @override
  String get conversationSuggestionSelfSelfKindness => '犯错时，我该如何更善待自己？';

  @override
  String get conversationSuggestionSelfSelfCare => '哪些自我照顾的习惯最适合我的星盘？';

  @override
  String get conversationSuggestionLoveDeepLove => '人生的哪个阶段最容易遇到深刻的爱情？';

  @override
  String get conversationSuggestionLoveComingLove => '未来几个月，爱情会来到我身边吗？';

  @override
  String get conversationSuggestionLoveYearAhead => '未来一年，我的感情生活会怎样？';

  @override
  String get conversationSuggestionLoveRightPerson => '什么可能阻碍我遇见合适的人？';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      '身边是否有人对我有好感，只是我还没察觉？';

  @override
  String get conversationSuggestionLoveNewConnection =>
      '我刚认识一个让我心动的人，值得进一步了解吗？';

  @override
  String get conversationSuggestionLoveFuturePartner => '未来的伴侣是否已经在我的社交圈里？';

  @override
  String get conversationSuggestionLoveOpenUp => '我一直没向喜欢的人表达感情，该如何开口？';

  @override
  String get conversationSuggestionLoveDate => '什么样的约会能帮我建立真正的联结？';

  @override
  String get conversationSuggestionLovePartnerQualities => '选择人生伴侣时，我该关注哪些品质？';

  @override
  String get conversationSuggestionLoveCompatibility =>
      '我和伴侣在哪些方面合拍，在哪些方面容易冲突？';

  @override
  String get conversationSuggestionLoveGrowCloser => '我们怎样才能更亲近，一起建立更深的关系？';

  @override
  String get conversationSuggestionLoveHarmfulHabits => '哪些习惯可能在不知不觉中伤害我的感情？';

  @override
  String get conversationSuggestionLoveSharedFuture => '我和伴侣想要的是同一种未来吗？';

  @override
  String get conversationSuggestionLoveReconnect => '最近我们之间有些不同，我该如何重新拉近距离？';

  @override
  String get conversationSuggestionLovePushPull => '我们时而亲近、时而疏远，背后是什么原因？';

  @override
  String get conversationSuggestionLoveSharedHome => '我们准备好一起生活了吗？';

  @override
  String get conversationSuggestionLoveMarriage => '婚姻可能在什么时候进入我的人生？';

  @override
  String get conversationSuggestionLovePastRelationship =>
      '上一段感情能让我了解自己在爱情中需要什么？';

  @override
  String get conversationSuggestionLoveBreakupHealing => '分手的伤痛还在，什么能帮我慢慢恢复？';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      '哪些关系给我支持，哪些关系让我疲惫？';

  @override
  String get conversationSuggestionSocialExpectations => '我常对别人失望，是不是我的期待不太现实？';

  @override
  String get conversationSuggestionSocialFirstImpression => '别人初次见我时，会怎样看我？';

  @override
  String get conversationSuggestionSocialGathering => '我受邀参加一个聚会，值得去吗？';

  @override
  String get conversationSuggestionSocialFriendMoney => '我该如何处理与朋友的金钱往来，又不伤感情？';

  @override
  String get conversationSuggestionSocialAskSupport => '我需要支持，却很难开口，该如何求助？';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      '家人对我的安排不适合我，我该如何向他们表达自己的选择？';

  @override
  String get conversationSuggestionSocialNewFriends => '怎样才能更轻松地交到新朋友？';

  @override
  String get conversationSuggestionSocialCompatibleFriends => '什么样的人最适合与我成为朋友？';

  @override
  String get conversationSuggestionSocialBetterFriend => '我该如何成为更好的朋友，善待我在乎的人？';

  @override
  String get conversationSuggestionSocialMakeAmends => '我和一位好友闹翻了，该如何修复关系？';

  @override
  String get conversationSuggestionSocialFamilyRelationship => '我该如何改善与家人的关系？';

  @override
  String get conversationSuggestionSocialRelatives => '我该如何应对与亲戚或伴侣家人的紧张关系？';

  @override
  String get conversationSuggestionSocialBoundaries => '怎样设立界限，才不会伤害我爱的人？';

  @override
  String get conversationSuggestionSocialLoneliness => '为什么有时身边有很多人，我还是感到孤独？';

  @override
  String get conversationSuggestionSocialExpression => '我该如何向别人更清楚地表达想法和感受？';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      '有人一直向我示好，但我没有同样的感觉，该如何温和拒绝？';

  @override
  String get conversationSuggestionSocialCommunity => '现在适合加入新的社群、俱乐部或团体吗？';

  @override
  String get conversationSuggestionSocialReunion => '什么时候适合安排家庭聚会或与老友重聚？';

  @override
  String get conversationSuggestionSocialGiveBack => '我该如何回馈身边的人和社区？';

  @override
  String get conversationSuggestionWorkCareerGrowth => '今年我能做些什么来推动职业发展？';

  @override
  String get conversationSuggestionWorkRaise => '现在适合提出加薪吗？';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      '现在的工作已让我提不起兴趣，什么工作会更有意义？';

  @override
  String get conversationSuggestionWorkStayOrLeave => '我在留下和离职之间犹豫，该权衡什么？';

  @override
  String get conversationSuggestionWorkJobSearch => '怎样才能让下一次求职更顺利？';

  @override
  String get conversationSuggestionWorkBossRelationship => '我该如何与上司建立更好的工作关系？';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      '我获得了更重要的职位机会，却担心团队的反应，该如何应对？';

  @override
  String get conversationSuggestionWorkLeadership => '我天生是什么样的领导者，怎样才能激发团队的潜力？';

  @override
  String get conversationSuggestionWorkHeardIdeas => '怎样才能让我的想法在工作中被听见？';

  @override
  String get conversationSuggestionWorkCareerDirection => '今年我的职业发展整体会走向哪里？';

  @override
  String get conversationSuggestionWorkNaturalTalents => '什么工作适合我的天赋？';

  @override
  String get conversationSuggestionWorkOwnBoss => '我适合自己创业吗？';

  @override
  String get conversationSuggestionWorkBusinessLaunch => '我有一个创业想法，现在适合开始吗？';

  @override
  String get conversationSuggestionWorkBusinessPartner => '与熟人合伙做生意之前，我该想清楚什么？';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      '我的生意正处于低谷，什么能帮助它恢复？';

  @override
  String get conversationSuggestionWorkBackToSchool => '重新学习能为我的职业带来想要的提升吗？';

  @override
  String get conversationSuggestionWorkStudyStyle => '我该如何找到适合自己思维方式的学习方法？';

  @override
  String get conversationSuggestionWorkExam => '重要考试快到了，怎样才能保持冷静、发挥水平？';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      '采取哪些行动，能让我在金钱上更有安全感？';

  @override
  String get conversationSuggestionWorkGrowSavings => '我存下了一些钱，该如何看待让它增值这件事？';

  @override
  String get conversationComposeDescription =>
      '说说你的想法。The Priest会参考你的星盘，提供背景说明与指引。';

  @override
  String get conversationComposePlaceholder => '输入你的问题……';

  @override
  String get conversationComposeQuoteLabel => '向The Priest提问';

  @override
  String get conversationComposeQuoteDismiss => '移除引用';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return '引用：$quote';
  }

  @override
  String get conversationListErrorTitle => '无法加载对话。';

  @override
  String get conversationListErrorDescription => '请检查网络连接后重试。';

  @override
  String get conversationListRetry => '重试';

  @override
  String get conversationComposeLocationUnavailable => '无法获取你当前的位置，请开启定位权限后重试。';

  @override
  String get conversationDetailYourLabel => '你';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest正在阅读';

  @override
  String get conversationDetailChartGuidanceLabel => '正在查看星盘，整理背景与指引';

  @override
  String get conversationWaitingReviewingShared => '正在仔细阅读你分享的内容';

  @override
  String get conversationWaitingUnderstandingInterest => '正在了解你关心的事';

  @override
  String get conversationWaitingConnectingInformation => '正在整合你提供的信息';

  @override
  String get conversationWaitingConsideringPerspectives => '正在从不同角度思考你的问题';

  @override
  String get conversationWaitingGatheringHighlights => '正在整理重点';

  @override
  String get conversationWaitingPreparingAnswer => '正在为你准备回答';

  @override
  String get conversationWaitingReadingChart => '正在阅读你的本命星盘';

  @override
  String get conversationWaitingQuestionInChart => '正在结合星盘理解你的问题';

  @override
  String get conversationWaitingConnectingChartElements => '正在联系本命星盘中的各个要素';

  @override
  String get conversationWaitingFindingChartConnections => '正在寻找星盘中的相关联系';

  @override
  String get conversationWaitingExploringChartThemes => '正在探索本命星盘中的突出主题';

  @override
  String get conversationWaitingChartAndInterest => '正在结合星盘了解你关心的事';

  @override
  String get conversationWaitingChartPerspectives => '正在从本命星盘寻找更多视角';

  @override
  String get conversationWaitingChartConsiderations => '正在探索星盘中值得你考虑的内容';

  @override
  String get conversationWaitingDistillingUseful => '正在提炼可能对你有帮助的信息';

  @override
  String get conversationWaitingConnectingContext => '正在结合你的情况整理不同视角';

  @override
  String get conversationWaitingClearExplanation => '正在寻找清晰易懂的表达方式';

  @override
  String get conversationWaitingSummarizingGuidance => '正在为你汇总观点与建议';

  @override
  String get conversationWaitingConsideringSuggestions => '正在考虑适合你所述情况的建议';

  @override
  String get conversationWaitingOrganizingAnswer => '正在整理回答的重点';

  @override
  String get conversationDetailIncomplete => '回答未完成';

  @override
  String get conversationDetailGenerationFailed => '无法生成回答。';

  @override
  String get conversationDetailRetryGeneration => '重新提问';

  @override
  String get conversationDetailReconnecting => '正在尝试重新连接……';

  @override
  String get conversationDetailOffline => '当前显示的是已保存的消息。请重新连接网络，加载最新回答。';

  @override
  String get conversationDetailLoadingOlder => '正在加载较早的消息';

  @override
  String get conversationDetailRetryOlder => '重试';

  @override
  String get conversationDetailJumpToLatest => '跳至最新消息';

  @override
  String get conversationDetailLoadErrorTitle => '无法加载此对话。';

  @override
  String get conversationDetailLoadErrorDescription => '请检查网络连接后重试。';

  @override
  String get conversationDetailRetry => '重试';

  @override
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  ) {
    return '$sender，$time：$content';
  }

  @override
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  ) {
    return '$sender：$content';
  }

  @override
  String get settingsAstrologySystemTitle => '占星体系';

  @override
  String get settingsNotificationsTitle => '通知';

  @override
  String get settingsNotificationsStatusChecking => '检查中……';

  @override
  String get settingsNotificationsStatusEnabled => '已开启';

  @override
  String get settingsNotificationsStatusProvisional => '临时授权';

  @override
  String get settingsNotificationsStatusNotDetermined => '未设置';

  @override
  String get settingsNotificationsStatusDisabled => '已关闭';

  @override
  String get settingsNotificationsStatusUnavailable => '不可用';

  @override
  String get westernDescription => '以现代西方视角解读恒星黄道占星，关注个人性格、深层情感、人际关系与行星互动';

  @override
  String get westernSystemName => '恒星黄道占星';

  @override
  String get vedicDescription => '吠陀占星（Jyotish）着重于月宿、行星运期、人生周期和重要主题出现的时机';

  @override
  String get settingsReadingVoiceTitle => '解读风格';

  @override
  String get settingsReadingVoicePoeticStoryteller => '诗意叙述者';

  @override
  String get onboardingReadingVoiceArchetypeDescription => '选择引导星象解读的角色风格';

  @override
  String get settingsReadingDepthTitle => '解读深度';

  @override
  String get settingsReadingDepthBalanced => '适中';

  @override
  String get onboardingLifeMapDetailLevelDescription => '选择人生地图解读的详细程度';

  @override
  String get settingsJournalSecurityPinTitle => '日记安全 PIN 码';

  @override
  String get settingsJournalSecurityPinCreate => '创建 PIN 码';

  @override
  String get settingsJournalSecurityPinChange => '更改 PIN 码';

  @override
  String get settingsSubscriptionWalletSectionTitle => '订阅与钱包';

  @override
  String get settingsCurrentSubscriptionTitle => '当前订阅';

  @override
  String get settingsCurrentSubscriptionFreeActive => '免费版（使用中）';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO（使用中）';

  @override
  String get settingsRestorePurchasesTitle => '恢复购买';

  @override
  String get settingsLegalsSectionTitle => '法律信息';

  @override
  String get settingsTermsAndConditionsTitle => '条款与条件';

  @override
  String get settingsPrivacyPolicyTitle => '隐私政策';

  @override
  String get settingsLogoutTitle => '退出登录';

  @override
  String get settingsDeleteAccountTitle => '删除账号';

  @override
  String get settingsLanguageTitle => '语言';

  @override
  String get settingsLanguageOptionEnglish => '英语';

  @override
  String get settingsLanguageOptionVietnamese => '越南语';

  @override
  String get somethingWentWrong => '出现了问题，请重试。';

  @override
  String get updateSuccess => '更新成功。';

  @override
  String get logoutConfirmTitle => '暂时离开吗？';

  @override
  String get logoutConfirmDescription => '你可以随时重新登录。日记、解读和旅程记录都会安全保留。';

  @override
  String get logoutConfirmStay => '留下';

  @override
  String get deleteAccountConfirmTitle => '删除账号？';

  @override
  String get deleteAccountConfirmDescription =>
      '账号将立即停用，并在 30 天后永久删除。在此之前登录并确认恢复账号，即可取消删除。30 天后，你将失去：';

  @override
  String get deleteAccountJournalData => '所有自定义日记与笔记';

  @override
  String get deleteAccountAskHistory => '全部占星问答历史记录';

  @override
  String get deleteAccountSubscriptionData => '订阅数据';

  @override
  String get deleteAccountPermanently => '30 天后删除账号';

  @override
  String get reactivateAccountTitle => '恢复账号？';

  @override
  String get reactivateAccountDescription =>
      '你的账号已安排删除。继续将恢复账号、取消删除请求并停止 30 天倒计时。你的日记和解读仍可使用。';

  @override
  String get reactivateAccountConfirm => '恢复账号并登录';

  @override
  String get reactivateAccountCancel => '保留删除安排';

  @override
  String get commonCancel => '取消';

  @override
  String get deleteAccountSuccess => '账号已停用，并计划在 30 天后删除。';

  @override
  String get logoutSuccess => '已成功退出登录。';

  @override
  String get conversationLocationPermissionTitle => '允许定位以向The Priest提问';

  @override
  String get conversationLocationPermissionDescription =>
      '你的位置有助于The Priest提供符合所在地的指引。你的问题和描述会保留在这里，获得定位权限后才会发送。';

  @override
  String get conversationLocationPermissionAction => '允许定位';

  @override
  String get conversationLocationSettingsDescription =>
      'Astara 的定位权限已关闭。请在设置中开启后返回继续。你的问题和描述会保留在这里，直到获得权限。';

  @override
  String get onboardingLocationTitle => '开始之前';

  @override
  String get onboardingLocationDescription =>
      '我们可能偶尔请求你的位置，让解读更准确。我们绝不会向任何第三方分享或出售你的位置。';

  @override
  String get onboardingLocationAllow => '允许';

  @override
  String get onboardingLocationSkip => '暂时跳过';

  @override
  String get locationPermissionSettingsTitle => '开启定位权限';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara 的定位已关闭。请在设置中开启，让解读与你的所在地相符。';

  @override
  String get locationPermissionSettingsOpenAction => '打开设置';

  @override
  String get locationPermissionSettingsDismiss => '暂不';

  @override
  String get notificationPermissionSettingsTitle => '开启通知';

  @override
  String get notificationPermissionSettingsDescription =>
      'Astara 的通知已关闭。请在设置中开启，以便及时获取更新。';

  @override
  String get notificationPermissionSettingsOpenAction => '打开设置';

  @override
  String get rectificationScreenTitle => '出生时间校正';

  @override
  String get rectificationIntroParagraph1 => '准确的出生时间有助于提高本命星盘和人生地图的精确度。';

  @override
  String get rectificationIntroParagraph2 =>
      '我们的 AI 会对照你过去的重要人生事件，估算最符合现有信息的出生时间。';

  @override
  String get rectificationIntroPromoFirstFree => '首次生时校正完全免费。';

  @override
  String get rectificationIntroStartButton => '开始';

  @override
  String get rectificationScreeningStepLabel => '第 1/2 步：初步了解';

  @override
  String get rectificationScreeningTitle => '你知道自己的出生时间吗？';

  @override
  String get rectificationScreeningSubtitle => '这些信息有助于 AI 确定合适的分析方向。';

  @override
  String get rectificationScreeningRangeTitle => '只知道一个时间范围';

  @override
  String get rectificationScreeningRangeFromLabel => '从';

  @override
  String get rectificationScreeningRangeToLabel => '到';

  @override
  String get rectificationScreeningRangeError => '时间范围须大于 0，且不超过 4 小时。';

  @override
  String get rectificationScreeningNoteAdd => '添加备注';

  @override
  String get rectificationScreeningNoteHide => '隐藏备注';

  @override
  String get rectificationScreeningNotePlaceholder =>
      '例如：妈妈说我大概在午饭前后出生，约上午 11 点到下午 1 点。';

  @override
  String get rectificationScreeningContinueButton => '继续';

  @override
  String get rectificationQaStepLabel => '第 2/2 步：收集信息';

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
  String get rectificationQaPriestSubtitle => '正在分析你的本命星盘';

  @override
  String get rectificationQaComposerPlaceholder => '输入你的回答……';

  @override
  String get rectificationQaWaitingLabel => 'The Priest正在阅读你的星盘';

  @override
  String get rectificationQaQuotaExhausted => '本月校正次数已用完，请下个月再来调整出生时间。';

  @override
  String get rectificationQaUpgradeRequired =>
      '此账号的免费校正次数已用完。升级 Pro，即可再次校正出生时间。';

  @override
  String get rectificationQaResultLabel => '初步结果';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return '上升星座／Lagna：$ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => '应用';

  @override
  String get rectificationQaResultSkipButton => '跳过';

  @override
  String get rectificationApplySheetTimeLabel => '选定的出生时间';

  @override
  String get rectificationApplySheetWarning =>
      '你可在 2 天内更改所选时间。之后星盘将锁定，如需调整，须重新进行生时校正。';

  @override
  String get rectificationApplySheetWarningHighlight => '2 天';

  @override
  String get rectificationApplySheetConfirmButton => '确认并应用';

  @override
  String get rectificationApplySheetBackButton => '返回';

  @override
  String get rectificationApplyToastSuccess => '人生地图已解锁！你可在 2 天内免费切换其他选项。';

  @override
  String get rectificationSwapCountdownLabel => '剩余修改时间';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days 天';
  }

  @override
  String get rectificationSwapExplanation =>
      '你仍处于 2 天免费调整期内。如需进一步调整，请在下方选择其他选项：';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '置信度 $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => '应用新选项';

  @override
  String get rectificationSwapRectifyAgainPrompt => '还是想重新开始？';

  @override
  String get rectificationSwapRectifyAgainLink => '重新校正';

  @override
  String get currentSubscriptionTitle => '你的订阅';

  @override
  String get currentSubscriptionSubtitle => '管理方案，查看所含权益';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro 月订阅';

  @override
  String get currentSubscriptionPlanYearly => 'Pro 年订阅';

  @override
  String get currentSubscriptionStatusActive => '生效中';

  @override
  String get currentSubscriptionStatusGracePeriod => '宽限期';

  @override
  String get currentSubscriptionStatusBillingRetry => '正在重试扣款';

  @override
  String get currentSubscriptionStatusExpired => '已过期';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return '下次续订：$date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return '到期日期：$date';
  }

  @override
  String get currentSubscriptionPerMonth => '／月';

  @override
  String get currentSubscriptionPerYear => '／年';

  @override
  String get currentSubscriptionThanks => '你的 Pro 权限已全面生效。感谢你加入 Astara。';

  @override
  String get currentSubscriptionIncludedFeatures => '包含的 PRO 功能';

  @override
  String get currentSubscriptionPurchased => '你已成为 Pro 用户，全部高级功能已解锁。';

  @override
  String get vedicProUnlimitedAudioReadings => '不限次数的吠陀占星语音解读';

  @override
  String get vedicProDeepBirthChartInsights => '深入的本命星盘解读';

  @override
  String get vedicProPriorityAstrologerSupport => '占星师优先支持与指引';

  @override
  String get vedicProAdFreeEnvironment => '无广告体验';

  @override
  String get vedicProEncryptedJournalBackup => '加密的离线日记备份与同步';

  @override
  String get journalSignInToReset => '登录以重置';

  @override
  String get journalResetSuccessTitle => 'PIN 码已重置';

  @override
  String get journalResetSuccessDescription => '新 PIN 码已设置好，现在可以用它打开日记。';

  @override
  String get journalResetSuccessSettingsDescription =>
      '日记 PIN 码已更新，下次解锁时请使用新 PIN 码。';

  @override
  String get journalBackToSettings => '返回设置';

  @override
  String get userNotAuthenticated => '用户未验证身份';

  @override
  String get commonSendFailedRetry => '发送失败，重试';

  @override
  String get commonSending => '发送中';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时',
      one: '1 小时',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => '恢复访问权限';

  @override
  String get recoverCosmicAccessDescription =>
      '已在此 App Store 账号或以前的设备上购买 Pro？点击下方恢复并验证购买记录。';

  @override
  String get synastryWindowOneYear => '未来 1 年';

  @override
  String get synastryWindowThreeYears => '前后 3 年';

  @override
  String get synastryWindowSevenYears => '未来 7 年';

  @override
  String get synastryEmptyProfiles => '添加伴侣，探索你们的契合度。';

  @override
  String get synastryAddProfile => '添加伴侣';

  @override
  String get synastryIntentLabel => '关系意向';

  @override
  String get synastryIntentLove => '爱情';

  @override
  String get synastryIntentFriendship => '友谊';

  @override
  String get synastryIntentPartnership => '合作关系';

  @override
  String get synastrySubmit => '探索契合度';

  @override
  String synastryRemaining(int count) {
    return '剩余解读次数：$count';
  }

  @override
  String get synastryScreenTitle => '星盘契合度';

  @override
  String get synastryScreenSubtitle =>
      '按照印度合婚（Kundli Milan）原则比较两张本命星盘，探索你们的契合模式。';

  @override
  String get synastryOwnChartLabel => '你的星盘';

  @override
  String get synastryPartnerChartLabel => '对方的星盘';

  @override
  String get synastryAddChartAction => '添加';

  @override
  String get synastryFeatureCompatibilityPoints => '契合度评分';

  @override
  String get synastryFeaturePlanetaryConjunctions => '行星合相';

  @override
  String get synastryFeatureKarmicBonding => '心灵与业力联结指标';

  @override
  String get synastryFeatureSealedRemedies => 'The Priest密封的占星调和建议';

  @override
  String get synastryHistoryTitle => '已查看的伴侣';

  @override
  String synastryProfileCapFree(int count) {
    return '已达到免费版的 $count 份档案上限。';
  }

  @override
  String get synastryProfileCapUpgrade => '升级 Pro';

  @override
  String synastryProfileCapPro(int count) {
    return '已达到 Pro 的 $count 份档案上限。';
  }

  @override
  String get synastryReadingPendingLabel => '加载中';

  @override
  String get synastryBirthDateHint => '日／月／年';

  @override
  String get synastryBirthTimeHint => '时 : 分';

  @override
  String get synastryWindowLabel => '解读时间范围';

  @override
  String get synastrySheetTitle => '添加新对象';

  @override
  String get synastrySheetSubtitle => '请准确填写出生信息，以便进行精确的八项合婚（Ashtakoota）计算。';

  @override
  String get synastryBirthDateLabel => '出生日期';

  @override
  String get synastryBirthTimeLabel => '出生时间';

  @override
  String get synastrySaveProfile => '保存伴侣';

  @override
  String get synastryPendingTitle => '正在分析契合度……';

  @override
  String get synastryPendingSubtitle =>
      'The Priest正在阅读并整合信息，为你准备专属解读。这可能需要几分钟！';

  @override
  String get synastryPendingPreparationTitle => '正在收集信息';

  @override
  String get synastryPendingPreparationDescription => '正在比较你们的契合度数据';

  @override
  String get synastryPendingPreparationDescription2 => '正在整理双方资料';

  @override
  String get synastryPendingPreparationDescription3 => '正在结合两张星盘';

  @override
  String get synastryPendingPreparationDescription4 => '正在准备解读所需数据';

  @override
  String get synastryPendingNarrativeTitle => '正在解读你们的契合度';

  @override
  String get synastryPendingNarrativeDescription => '正在串联解读中的各项要素';

  @override
  String get synastryPendingNarrativeDescription2 => '正在探索你们的联结之处';

  @override
  String get synastryPendingNarrativeDescription3 => '正在查看相似与不同之处';

  @override
  String get synastryPendingNarrativeDescription4 => '正在分析你们的相处方式';

  @override
  String get synastryPendingFinalizationTitle => '即将完成';

  @override
  String get synastryPendingFinalizationDescription => '结果将保存在通知中';

  @override
  String get synastryPendingLeaveHint => '你可以先离开此页面，稍后再回来。';

  @override
  String get welcomeToPro => '欢迎加入 Astara Pro';

  @override
  String get synastryViewLabel => '查看合盘';

  @override
  String get lifeAspectUnlockReadingButton => '解锁完整解读';

  @override
  String get synastryLockedUnlockButton => '解锁完整来信';

  @override
  String get synastryLettersScreenTitle => '来信';

  @override
  String get synastryLettersEmpty => '暂无契合度来信，先进行一次合盘探索吧。';

  @override
  String get synastryLettersErrorTitle => '无法加载你的来信。';

  @override
  String get synastryLettersErrorDescription => '请检查网络连接后重试。';

  @override
  String get synastryLettersRetry => '重试';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return '契合度来信——与$name的$intent';
  }

  @override
  String get synastryLetterStateSealed => '未拆封';

  @override
  String get synastryLetterStateOpened => '已拆封';

  @override
  String get synastryLetterStateLocked =>
      '你的阅读权限已到期。续订或重新开通支持此功能的套餐，即可再次阅读这封信。';

  @override
  String get synastryResultScreenTitle => '合盘结果';

  @override
  String get synastryResultSealedTitle => '点击打开你的解读';

  @override
  String get synastryResultSealedSubtitle => '了解星象如何描述你们的联结。';

  @override
  String get synastryResultOpenErrorTitle => '无法打开此信。';

  @override
  String get synastryReadingScreenTitle => '密封的契合度来信';

  @override
  String get synastryReadingTabOverview => '概览';

  @override
  String get synastryReadingTabScore => '契合度评分';

  @override
  String get synastryReadingHighlightsHeading => '解读要点';

  @override
  String get synastryReadingKootaHeading => '八项合婚详情（8 项）';

  @override
  String get synastryReadingLockedTitle => '此信已锁定';

  @override
  String get synastryReadingLockedDescription =>
      '续订或重新激活符合条件的订阅后，可再次阅读这封契合度来信。';

  @override
  String get synastryReadingTightConjunctionsHeading => '紧密合相';

  @override
  String get synastryReadingOverviewLabel => '占星合盘概览';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return '你的上升星座为$signA\n$partnerName的上升星座为$signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return '你与$partnerName的上升宫主星关系：$relationship';
  }

  @override
  String get synastryLordRelationshipSame => '同一宫主星';

  @override
  String get synastryLordRelationshipFriend => '友好宫主星';

  @override
  String get synastryLordRelationshipEnemy => '敌对宫主星';

  @override
  String get synastryLordRelationshipNeutral => '中立宫主星';

  @override
  String get synastryReadingLagnaSameSign => '相同上升星座';

  @override
  String get synastryReadingLunarMansionsHeading => '月宿轨迹';

  @override
  String get synastryDashaTagSupportive => '有利';

  @override
  String get synastryDashaTagNeutral => '平常';

  @override
  String get synastryDashaTagCaution => '谨慎';

  @override
  String get synastryDashaJourneyThisYear => '你们今年的关系历程';

  @override
  String get synastryDashaLevelMajor => '大运';

  @override
  String get synastryDashaLevelSub => '分运';

  @override
  String get synastryDashaLevelSubSub => '次分运';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个事件',
      one: '1 个事件',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => '格外强烈';

  @override
  String get synastryConjunctionStrengthStrong => '强烈吸引';

  @override
  String get synastryConjunctionStrengthModerate => '稳定影响';

  @override
  String get synastrySubmissionSuccess => '档案创建成功';

  @override
  String get synastryKootaSocialArchetype => '社会原型';

  @override
  String get synastryKootaMutualAttractionType => '相互吸引类型';

  @override
  String get synastryKootaLunarFortuneCycle => '月亮运势周期';

  @override
  String get synastryKootaInstinctiveCompatibilityType => '本能契合类型';

  @override
  String get synastryKootaMentalRapport => '心智默契';

  @override
  String get synastryKootaTemperamentGroup => '气质类型';

  @override
  String get synastryKootaMoonSignHarmony => '月亮星座和谐度';

  @override
  String get synastryKootaElementalChannel => '元素通道';

  @override
  String get synastryKootaUnknown => '契合因素';

  @override
  String get contentReadingLoadFailedTitle => '无法加载你的解读';

  @override
  String get contentReadingLoadFailedDescription => '出现了问题，请重试。';

  @override
  String get tryAgain => '重试';

  @override
  String get calendarPersonalPhases => '个人阶段';

  @override
  String get calendarPersonalIntervals => '原始个人区间';

  @override
  String get calendarMuhurtaWindows => '特定事项的适宜时段';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '引用中已省略 $count 个时段。';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '引用中已省略 $count 个区间。';
  }

  @override
  String get onboardingUnknownTimeWarningTitle => '不填写出生时间，继续吗？';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      '你可以先继续，稍后在“周期”中推算并应用出生时间，即可解锁人生地图。';

  @override
  String get onboardingUnknownTimeAgree => '同意';

  @override
  String get onboardingChooseLanguage => '选择你的语言';

  @override
  String get chartFindBirthTimeAction => '推算出生时间';

  @override
  String get nakshatraAshwini => 'Ashwini (疗愈 & 新生)';

  @override
  String get nakshatraBharani => 'Bharani (承载 & 蜕变)';

  @override
  String get nakshatraKrittika => 'Krittika (切割 & 净化)';

  @override
  String get nakshatraRohini => 'Rohini (成长 & 丰饶)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (探寻 & 发现)';

  @override
  String get nakshatraArdra => 'Ardra (风暴 & 蜕变)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (新生 & 回归)';

  @override
  String get nakshatraPushya => 'Pushya (滋养 & 成长)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (拥抱 & 联结)';

  @override
  String get nakshatraMagha => 'Magha (王权 & 祖先)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (愉悦 & 创造力)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (伙伴关系 & 承诺)';

  @override
  String get nakshatraHasta => 'Hasta (技艺 & 匠心)';

  @override
  String get nakshatraChitra => 'Chitra (美丽 & 光辉)';

  @override
  String get nakshatraSwati => 'Swati (独立 & 自由)';

  @override
  String get nakshatraVishakha => 'Vishakha (雄心 & 成就)';

  @override
  String get nakshatraAnuradha => 'Anuradha (友谊 & 奉献)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (领导力 & 权威)';

  @override
  String get nakshatraMula => 'Mula (根基 & 起源)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (决心 & 胜利)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (坚韧 & 凯旋)';

  @override
  String get nakshatraShravana => 'Shravana (倾听 & 学习)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (财富 & 节奏)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (疗愈 & 神秘)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (深度 & 智慧)';

  @override
  String get nakshatraRevati => 'Revati (繁荣 & 守护)';

  @override
  String get adsMeasurementTitle => '广告衡量';

  @override
  String get adsMeasurementDescription =>
      '允许 Astara 将安装、试用和购买事件分享给 Google、Meta 和 TikTok，用于衡量广告效果。此选择不影响使用应用，可在个人资料中更改。';

  @override
  String get adsMeasurementAllow => '允许衡量';

  @override
  String get adsMeasurementDecline => '不允许';
}
