// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'ホーム';

  @override
  String get homeViewPaywall => 'プランを見る';

  @override
  String homeGreeting(String name) {
    return '$nameさん、こんにちは！';
  }

  @override
  String get homeGreetingFallback => 'こんにちは！';

  @override
  String get homeUpcomingPlay => '再生';

  @override
  String get homeUpcomingTitle => '今後のイベント';

  @override
  String get homeChatWithPriest => 'The Priestとチャット';

  @override
  String get homeUpcomingTransitsEmpty => '今後3か月間に主なトランジットはありません。';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      '今後のトランジットを読み込めませんでした。もう一度お試しください。';

  @override
  String get homeTransitOrbitLabel => 'トランジットのタイムライン';

  @override
  String get homeTransitOrbitToday => '現在';

  @override
  String get homeTransitOrbitTimingPast => '過去';

  @override
  String get homeTransitOrbitTimingOngoing => '進行中';

  @override
  String get homeTransitOrbitTimingFuture => '今後';

  @override
  String get homeTransitOrbitViewDetail => '詳しく見る';

  @override
  String get homeTransitOrbitAsk => 'このトランジットについて質問する';

  @override
  String homeTransitHouseLabel(int house) {
    return '第$houseハウス';
  }

  @override
  String get homeTransitMilestoneEntry => '開始';

  @override
  String get homeTransitMilestoneExact => '正確な成立時刻';

  @override
  String get homeTransitMilestoneExit => '終了';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'ヴェーダ占星術のチャート',
      'other': 'サイデリアル占星術のチャート',
    });
    return 'チャートとの関連 · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'アスペクト',
      'ingress': '移動',
      'event': '出来事',
      'other': '$source',
    });
    return '$signの$planetは、$_temp0を通じて第$houseハウスと関連しています。';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'マハーダシャー',
      'antar': 'アンタルダシャー',
      'praty': 'プラティアンタルダシャー',
      'other': '期間',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主要期間',
      'antar': '副期間',
      'praty': '小期間',
      'other': '期間',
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
      other: '第$housesハウスを支配',
      one: '第$housesハウスを支配',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return '出生時の配置：第$houseハウス';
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
      'direct': '直接的な',
      'indirect': '間接的な',
      'other': 'チャート上の',
    });
    return '$planetが$signの第$houseハウスを通過する中で、$lord（$tier）を通じた$_temp0関連があります。';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return '第$houseハウス：$theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => '期間';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'あなたとの関わり';

  @override
  String get copy => 'コピー';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '発生まであと$count日',
      one: '発生まであと1日',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return '$timeに有効';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'The Priestに質問する';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$positionの$planet';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planetが$fromSignから$toSignへ移動しました。';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planetが$toSignに入りました。';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planetが$signで逆行を始めました。';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planetが$signで順行に戻りました。';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planetは$signにあり、トランジットの新しい段階を進んでいます。';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '現在、$planetは$signにあり、$focusというテーマがこの星座の性質を通じて表れています。';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planetが$fromPositionから$toPositionへ移動し、トランジットの背景が変わりました。';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '現在、$planetは$nakshatraを通過しています。この配置によって、$focusというテーマの表れ方に新たな特徴が加わります。';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatraの支配星は$rulerです。そのため、$planetのトランジットには$rulerの影響も加わります。';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planetは$nakshatraの第$divisionパーダにあります。このナクシャトラの影響がどのように表れるかを、さらに詳しく示す配置です。';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planetがナクシャトラの$fromNakshatraから$toNakshatraへ移動しました。';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planetがナクシャトラの$toNakshatraに入りました。';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planetが$signの中で$fromNakshatraから$toNakshatraへ移動しました。星座は変わりませんが、$focusというテーマには$toNakshatraの特徴が表れ始めます。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '現在、$planetは$signの$toNakshatraにあります。$focusというテーマが、このナクシャトラの性質を通じて表れています。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatraの支配星は$rulerです。そのため、このトランジットの表れ方には$rulerの影響も加わります。';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '現在、$planetは$toNakshatraの第$padaパーダにあり、このナクシャトラの影響の表れ方をさらに詳しく示しています。';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planetが$nakshatraの第$fromPadaパーダから第$toPadaパーダへ移動しました。';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planetが$nakshatraの第$toPadaパーダに入りました。';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planetが$nakshatra内でパーダを移りました。';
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
    return '$planetが$signの$nakshatraで、第$fromPadaパーダから第$toPadaパーダへ移動しました。同じナクシャトラ内での小さな変化で、$focusというテーマの表れ方が変わります。';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '現在、$planetは$signの$nakshatraで新しいパーダにあります。ナクシャトラは変わりませんが、$focusというテーマの表れ方がより細かく変化します。';
  }

  @override
  String get transitDetailEventGuidance => 'この変化をきっかけに、この天体が示すテーマを振り返ってみましょう。';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingが、$aspectedSignの$aspectedに第$houseドリシュティを投げかけています。これにより、$aspectingと$aspectedのテーマが直接結びつきます。';
  }

  @override
  String homeTransitTimingHours(int count) {
    return '今後$count時間有効';
  }

  @override
  String get transitDetailClose => 'トランジットの詳細を閉じる';

  @override
  String get transitDetailWesternNorthNode => 'ノースノード';

  @override
  String get transitDetailWesternSouthNode => 'サウスノード';

  @override
  String get transitDetailFocusSun => '目的、活力、自己表現';

  @override
  String get transitDetailFocusMoon => '感情、安心感、物事への反応';

  @override
  String get transitDetailFocusMercury => '思考、コミュニケーション、情報の受け止め方';

  @override
  String get transitDetailFocusVenus => '人間関係、調和、大切にしているもの';

  @override
  String get transitDetailFocusMars => '意欲、行動、エネルギーの使い方';

  @override
  String get transitDetailFocusJupiter => '成長、信念、意味の探求';

  @override
  String get transitDetailFocusSaturn => '責任、限界、丁寧に築くべきもの';

  @override
  String get transitDetailFocusRahu => '野心、関心、心を引かれる経験';

  @override
  String get transitDetailFocusKetu => '手放すこと、執着から離れること、慣れ親しんだもの';

  @override
  String get transitDetailFocusUranus => '変化、自由、これまでと違う方法を求める気持ち';

  @override
  String get transitDetailFocusNeptune => '直感、理想、まだはっきりしないもの';

  @override
  String get transitDetailFocusPluto => '変容、力、根本的な変化';

  @override
  String get transitDetailFocusUnknown => 'この天体が示すテーマ';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planetは引き続き$signを通過しています。';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signに入り、$focusというテーマが新しい背景のもとで表れ始めます。';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signに入り、$focusというテーマが新しい背景のもとで展開します。';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signで逆行を始めました。$focusというテーマを改めて見直す時期です。';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signで逆行を始めました。$focusというテーマに改めて目を向け、丁寧に見直す時期です。';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signで順行に戻り、$focusというテーマが新しい段階に入ります。';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetが$signで順行に戻り、$focusというテーマが次の段階へ進みます。';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planetは引き続き$signを通過しています。$focusというテーマの背景となる星座は同じですが、重点が変化しています。';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'このテーマについて、今もう少し丁寧に見直したいことはありますか？';

  @override
  String get transitDetailEventGuidanceDirect =>
      'このテーマについて、そろそろ前に進めそうだと感じることはありますか？';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      '全体のテーマは同じでも、小さな変化に気づくことはありますか？';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      '天体が新しいナクシャトラへ移ることで、何に重点が置かれるようになるかに目を向けてみましょう。';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'このテーマの中で、もう少し注意を向けたい細かな点はありますか？';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'この段階で、$focusというテーマの表れ方にどのような変化があるかに目を向けてみましょう。';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingが、$aspectedSignの$aspectedと関わり合っています。$aspectingが示す成長、信念、意味の探求が、$aspectedの示す感情や内面の反応と結びつきます。';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingが、$aspectedSignの$aspectedに第9ドリシュティを投げかけています。$aspectingが示す成長、信念、意味の探求が、$aspectedの示す感情や内面の反応に向けられています。';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return '$castingFocusというテーマと、$receivingFocusというテーマが影響し合っています。';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      '少し広い視点から見ることで、今の気持ちをよりはっきり理解できるでしょうか？';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、互いの影響を重ねています。両方の天体のテーマが同時に強調される配置です。';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、支え合う関係を作っています。両天体のテーマが協力し合い、建設的に動く余地が生まれやすくなります。';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、緊張を伴う関係を作っています。両天体のテーマの違いが明確になり、より積極的な対応が求められることがあります。';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、調和的な関係を作っています。両天体のテーマが自然に支え合いやすい配置です。';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、向かい合う位置にあります。両方の影響をよく理解し、テーマのバランスを取ることが大切になります。';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが、かみ合いにくい関係を作っています。両天体のテーマをうまく両立させるには、調整が必要になることがあります。';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSignの$aspectingと$aspectedSignの$aspectedが関連しています。この関係によって、両天体のテーマが同時に注目されます。';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return '$aspectingの影響が$aspectedに向けられる今、どのテーマが特に強く感じられますか？';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return '$aspectingと$aspectedのテーマが同時に表れる今、もっと目を向けたいことは何ですか？';
  }

  @override
  String get transitDetailReadingLabel => 'このトランジットの意味';

  @override
  String get transitDetailGuidanceLabel => 'ちょっとした提案';

  @override
  String homeTransitTimingMinutes(int count) {
    return '今後$count分間有効';
  }

  @override
  String get homeTransitTimingEnded => '終了したばかり';

  @override
  String get astrologyPlanetSun => '太陽';

  @override
  String get astrologyPlanetMoon => '月';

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
  String get astrologyPlanetRahu => 'ラーフ';

  @override
  String get astrologyPlanetKetu => 'ケートゥ';

  @override
  String get astrologyPlanetUranus => '天王星';

  @override
  String get astrologyPlanetNeptune => '海王星';

  @override
  String get astrologyPlanetPluto => '冥王星';

  @override
  String get astrologyPlanetUnknown => '天体';

  @override
  String get vedicZodiacSignMesha => 'メーシャ';

  @override
  String get vedicZodiacSignVrishabha => 'ヴリシャバ';

  @override
  String get vedicZodiacSignMithuna => 'ミトゥナ';

  @override
  String get vedicZodiacSignKarka => 'カルカ';

  @override
  String get vedicZodiacSignSimha => 'シンハ';

  @override
  String get vedicZodiacSignKanya => 'カンニャー';

  @override
  String get vedicZodiacSignTula => 'トゥラー';

  @override
  String get vedicZodiacSignVrishchika => 'ヴリシュチカ';

  @override
  String get vedicZodiacSignDhanu => 'ダヌ';

  @override
  String get vedicZodiacSignMakara => 'マカラ';

  @override
  String get vedicZodiacSignKumbha => 'クンバ';

  @override
  String get vedicZodiacSignMeena => 'ミーナ';

  @override
  String get vedicZodiacSignUnknown => 'ラーシ';

  @override
  String get purvaBhadrapadaNakshatra => 'Purva Bhadrapada (強烈さ & 変容)';

  @override
  String get zodiacSignAries => '牡羊座';

  @override
  String get zodiacSignTaurus => '牡牛座';

  @override
  String get zodiacSignGemini => '双子座';

  @override
  String get zodiacSignCancer => '蟹座';

  @override
  String get zodiacSignLeo => '獅子座';

  @override
  String get zodiacSignVirgo => '乙女座';

  @override
  String get zodiacSignLibra => '天秤座';

  @override
  String get zodiacSignScorpio => '蠍座';

  @override
  String get zodiacSignSagittarius => '射手座';

  @override
  String get zodiacSignCapricorn => '山羊座';

  @override
  String get zodiacSignAquarius => '水瓶座';

  @override
  String get zodiacSignPisces => '魚座';

  @override
  String get zodiacSignUnknown => '星座';

  @override
  String get homeRectificationCtaTitle => '出生時刻の修正';

  @override
  String get homeRectificationCtaSubtitle => '出生時刻を更新する';

  @override
  String get homeRectificationQuotaBlockedTitle => '今月の出生時刻修正は利用済みです';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return '今月の出生時刻修正は利用済みです。$date $timeから再び出生時刻を調整できます。';
  }

  @override
  String get notificationScreenTitle => '封書の返信';

  @override
  String get notificationScreenEmpty => '封書の返信はまだありません';

  @override
  String get notificationNew => '新着';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count分前';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count時間前';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count日前';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count週間前';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$countか月前';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count年前';
  }

  @override
  String get notificationDetailBannerLabel => '通知の詳細';

  @override
  String get notificationDetailClose => '閉じる';

  @override
  String routeNotFound(String route) {
    return '見つかりません：$route';
  }

  @override
  String get lifeMap => 'ライフマップ';

  @override
  String lifeMapHouseNumber(int number) {
    return '第$numberハウス';
  }

  @override
  String get chartLifeCyclesTitle => '人生の周期';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'マハーダシャー',
      'antar': 'アンタルダシャー',
      'other': 'プラティアンタルダシャー',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主要期間',
      'antar': '副期間',
      'other': '小期間',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => '人生の周期のデータはまだありません。';

  @override
  String get chartCycleLevelUnavailable => 'この階層の周期データはありません。';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planetの$level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return '残り$duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return '$duration後に開始';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
      one: '1年',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月',
      one: '1か月',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'The Priestに質問する';

  @override
  String get chartCycleAskPriestDescription =>
      'この人生の周期について質問し、The Priestからアドバイスを受けられます。';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'マハーダシャー',
      'antar': 'アンタルダシャー',
      'other': 'プラティアンタルダシャー',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': '主要期間',
      'antar': '副期間',
      'other': '小期間',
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
      'vedic': '$planetの$level',
      'other': '$planetの$level',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return '$dateRangeの$periodは、私にどのような影響を与えますか？';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$majorPeriodの中の、$dateRangeの$periodは私にどのような影響を与えますか？';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$majorPeriodの$subPeriodの中の、$dateRangeの$periodは私にどのような影響を与えますか？';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$count日',
      one: '残り1日',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日後に開始',
      one: '1日後に開始',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => '終了';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '経過 $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '残り $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12ハウス';

  @override
  String get chartLifeMapPlanetsTab => '9天体';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'ナクシャトラ：$name（第$padaパーダ）';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return '月宿：$name（第$quarter区分）';
  }

  @override
  String get chartLifeMapPlanetsEmpty => '天体の配置データはまだありません。';

  @override
  String get lifeMapChartEmpty => 'チャートの詳細はまだありません。';

  @override
  String get lifeMapChartFailure => 'チャートの詳細を読み込めませんでした。';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure => '解説を読み込めませんでした。もう一度お試しください。';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'あなたの第1ハウス',
      '2': 'あなたの第2ハウス',
      '3': 'あなたの第3ハウス',
      '4': 'あなたの第4ハウス',
      '5': 'あなたの第5ハウス',
      '6': 'あなたの第6ハウス',
      '7': 'あなたの第7ハウス',
      '8': 'あなたの第8ハウス',
      '9': 'あなたの第9ハウス',
      '10': 'あなたの第10ハウス',
      '11': 'あなたの第11ハウス',
      '12': 'あなたの第12ハウス',
      'other': 'あなたのハウス',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => '星座';

  @override
  String get houseDetailPlanets => 'このハウスの天体';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'チャートの$houseについて質問し、The Priestからアドバイスを受けられます';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '自分らしさ · 外見 · 人生の道筋',
      '2': '価値観 · 資源 · 安心感',
      '3': '会話 · 学び · つながり',
      '4': 'ルーツ · 家庭 · 居場所',
      '5': '創造性 · 恋愛 · 喜び',
      '6': '習慣 · 仕事 · 心身の健康',
      '7': 'パートナーシップ · 協力 · 約束',
      '8': '変容 · 親密さ · 共有資産',
      '9': '信念 · 探求 · 高等教育',
      '10': '方向性 · キャリア · 責任',
      '11': '友情 · コミュニティ · 願い',
      '12': '内面 · 一人の時間 · 手放すこと',
      'other': 'あなたの出生チャート',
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
      'populated': 'このハウスには$planetsがあります。',
      'empty': 'このハウスに天体はありません。',
      'other': '天体のデータはありません。',
    });
    return '出生チャートで、$signにある$houseは何を示していますか？$_temp0';
  }

  @override
  String get houseDetailPlanetsEmpty => 'このハウスに天体はありません。';

  @override
  String get houseDetailPlanetsUnavailable => 'このハウスの天体データはまだありません。';

  @override
  String get houseDetailUnknownHouse => 'ハウスの詳細';

  @override
  String get houseDetailDirect => '順行';

  @override
  String get houseDetailRetrograde => '逆行';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '自分らしさと世界への向き合い方',
      '2': '価値観と築いていく資源',
      '3': 'コミュニケーションと日々のつながり',
      '4': 'ルーツと心のよりどころ',
      '5': '創造性と喜びを感じるもの',
      '6': '日々のリズムと自分をいたわること',
      '7': 'パートナーシップと大切なつながり',
      '8': '変容とその奥にあるもの',
      '9': '信念と広がる視野',
      '10': '方向性と社会での役割',
      '11': 'コミュニティと未来への希望',
      '12': '内面と手放すこと',
      'other': '出生チャートを詳しく見る',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': '第1ハウスは、自分らしさ、存在感、物事の始め方に関わります。自分をどう表現し、新しい経験にどう向き合うかを考える手がかりになります。',
      '2': '第2ハウスは、自分の資源、価値観、安心感に関わります。何を築き、保ち、大切だと感じるのかを振り返る手がかりになります。',
      '3':
          '第3ハウスは、学び、コミュニケーション、身近なつながりに関わります。日々の生活での考えの交わし方や、自分の言葉で伝えることに目を向けます。',
      '4': '第4ハウスは、家庭、ルーツ、感情の土台に関わります。居場所や、自分を支えてくれる私的な空間について考える手がかりになります。',
      '5': '第5ハウスは、創造性、愛情、楽しみに関わります。自分を表現し、遊び、意味を感じるものとつながる方法を見つめます。',
      '6': '第6ハウスは、日々の習慣、仕事、ケアに関わります。小さな習慣が心身の健康や責任をどう支えているかに目を向けます。',
      '7': '第7ハウスは、親密なパートナーシップと協力に関わります。他者との向き合い方、合意の作り方、異なるニーズの調整に目を向けます。',
      '8': '第8ハウスは、大きな変化、共有資産、隠れたものに関わります。信頼、親密さ、転機を通じた成長について考える手がかりになります。',
      '9': '第9ハウスは、信念、高等教育、広い視野に関わります。経験が物の見方や意味の感じ方をどう形作るかを考えます。',
      '10': '第10ハウスは、方向性、責任、社会的な活動に関わります。自分の貢献や、時間をかけて育てたい道を見つめます。',
      '11': '第11ハウスは、友情、コミュニティ、共通の願いに関わります。より広い世界とのつながりを生む人々や希望を振り返ります。',
      '12':
          '第12ハウスは、一人の時間、内面、手放すことに関わります。休息、整理しきれていない感情、無意識のパターンを静かに振り返る手がかりになります。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries': '主体性、勇気、率直な表現がテーマの星座です。このハウスでは、大切なことをどう始め、行動に移すかを考えます。',
      'taurus': '安定、忍耐、形ある価値がテーマの星座です。このハウスでは、何が安心できる土台になるかを考えます。',
      'gemini': '好奇心、交流、適応力がテーマの星座です。このハウスでは、探求したい考えや会話に目を向けます。',
      'cancer': 'いたわり、居場所、感情の記憶がテーマの星座です。このハウスでは、安心感とつながりをどう築くかを考えます。',
      'leo': '創造性、温かさ、自己表現がテーマの星座です。このハウスでは、自信と心を込めて何を分かち合うかを考えます。',
      'virgo': '見極め、実際的なケア、改善がテーマの星座です。このハウスでは、自分を支える細かな工夫や習慣に目を向けます。',
      'libra': 'バランス、協力、公平さがテーマの星座です。このハウスでは、異なる視点をどう受け入れるかを考えます。',
      'scorpio': '深さ、信頼、変容がテーマの星座です。このハウスでは、もっと率直に理解したいことに目を向けます。',
      'sagittarius': '探求、信念、広い視野がテーマの星座です。このハウスでは、慣れた範囲を超えて成長するために何が役立つかを考えます。',
      'capricorn':
          '責任、仕組み、着実な成長がテーマの星座です。このハウスでは、自分のニーズを大切にしながら、長く続く土台をどう築くかを考えます。',
      'aquarius':
          '自立、コミュニティ、新しい視点がテーマの星座です。このハウスでは、自分の個性がより大きな全体とどうつながるかを考えます。',
      'pisces': '想像力、感受性、思いやりがテーマの星座です。このハウスでは、健全な境界を保ちながら繊細な感情に耳を傾ける方法を考えます。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': '活力 • 自分らしさ • 目的',
      'moon': '感情 • 本能 • 育むこと',
      'mercury': '思考 • 会話 • 学び',
      'venus': '調和 • 愛 • 価値観',
      'mars': '意欲 • 勇気 • 行動',
      'jupiter': '成長 • 知恵 • 豊かさ',
      'saturn': '規律 • 仕組み • 責任',
      'rahu': '欲求 • 野心 • 新しい道',
      'ketu': '手放すこと • 洞察 • 過去の学び',
      'uranus': '変化 • 独創性 • 目覚め',
      'neptune': '想像力 • 直感 • 夢',
      'pluto': '変容 • 力 • 再生',
      'other': 'あなたの出生チャート',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return '$planetについて';
  }

  @override
  String get planetDetailPlacements => 'あなたの配置';

  @override
  String get planetDetailSign => '星座';

  @override
  String get planetDetailDegree => '度数';

  @override
  String get planetDetailHouse => 'ハウス';

  @override
  String get planetDetailNakshatra => 'ナクシャトラ';

  @override
  String get planetDetailPada => 'パーダ';

  @override
  String get planetDetailLunarMansion => '月宿';

  @override
  String get planetDetailQuarter => '区分';

  @override
  String get planetDetailStatus => '状態';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$houseの$signにある$planetは、$mansionの$quarterという配置から、私の出生チャートにどのような影響を与えていますか？';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return '$planetの配置がチャートに与える影響について、The Priestからアドバイスを受けられます';
  }

  @override
  String get overview => '概要';

  @override
  String get bottomNavHome => 'ホーム';

  @override
  String get bottomNavAsk => '質問';

  @override
  String get bottomNavCalendar => 'カレンダー';

  @override
  String get calendarTitle => 'カレンダー';

  @override
  String get calendarSubtitle => 'ヴェーダ占星術のアドバイス受信箱';

  @override
  String get calendarTabPersonalized => 'あなたのカレンダー';

  @override
  String get calendarTabJournal => '日記';

  @override
  String get calendarWindowVeryLucky => 'とても縁起のよい時間帯';

  @override
  String get calendarWindowLucky => '縁起のよい時間帯';

  @override
  String get calendarWindowNeutral => '中立的な時間帯';

  @override
  String get calendarWindowCaution => '注意が必要な時間帯';

  @override
  String get calendarWindowBadLuck => 'あまり適さない時間帯';

  @override
  String get calendarAskPriest => 'The Priestに質問する';

  @override
  String get calendarAskPriestCaption =>
      'あなたのカレンダーについて質問し、The Priestからアドバイスを受けられます';

  @override
  String get calendarStatusSupportive => '後押しあり';

  @override
  String get calendarStatusNeutral => '中立';

  @override
  String get calendarStatusCaution => '注意';

  @override
  String get calendarMonthLoadFailed => '今月の日々のアドバイスを読み込めませんでした。もう一度お試しください。';

  @override
  String get calendarPurposeContract => '契約';

  @override
  String get calendarPurposeConstruction => '建設';

  @override
  String get calendarPurposeBusiness => '事業';

  @override
  String get calendarPurposeProperty => '不動産';

  @override
  String get calendarPurposeWeddings => '結婚式';

  @override
  String get calendarPurposeGrandOpening => '開業';

  @override
  String get calendarPurposeLongTravel => '長距離の旅行';

  @override
  String get calendarPurposeLitigation => '訴訟';

  @override
  String get calendarPurposeMedicalTreatment => '医療・治療';

  @override
  String get calendarPurposeStudy => '学習';

  @override
  String get calendarPurposeFinance => '財務';

  @override
  String get calendarPurposeOther => 'その他';

  @override
  String get calendarMuhurtaLoadFailed => 'この日の時間帯を読み込めませんでした。もう一度お試しください。';

  @override
  String get calendarMuhurtaNoLocation => '現在地に合った時間帯を計算するため、位置情報をオンにしてください。';

  @override
  String get calendarMuhurtaEmpty => 'この日に表示できる時間帯はありません。';

  @override
  String get journalWriteCta => '日記を書く';

  @override
  String get bottomNavChart => '周期';

  @override
  String get chartTitle => '人生の周期';

  @override
  String get chartSubtitle => '人生のチャートを見てみましょう';

  @override
  String get chartRectificationHint => 'より正確な解釈のために、出生時刻を更新しましょう！';

  @override
  String get chartRectificationRequiredHint =>
      'ライフマップと人生のテーマを見るには、出生時刻を更新してください';

  @override
  String get chartSynastryTitle => 'シナストリー';

  @override
  String get chartSynastrySubtitle => '二人のチャート';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'チャートから活力と心身の健康のテーマを読み解いています',
      'career': 'あなたの強みと仕事の方向性を探っています',
      'finance': 'お金や資源との関わり方を探っています',
      'love': 'チャートから感情と人間関係のテーマを読み解いています',
      'spiritual': '意味の探求と内面の成長について読み解いています',
      'other': '出生チャートの全体像を読み解いています',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'チャートの傾向と日々のバランスを照らし合わせています',
      'career': 'チャートの傾向と仕事での成長の機会を照らし合わせています',
      'finance': 'チャートの傾向とお金に関する優先事項を照らし合わせています',
      'love': 'チャートの傾向と関係の築き方を照らし合わせています',
      'spiritual': 'チャートの傾向と自己探求の道を照らし合わせています',
      'other': 'チャートの主なテーマをまとめています',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': '心身の健康をいたわるための視点をまとめています',
      'career': 'キャリアを考えるための視点をまとめています',
      'finance': '資源の管理に役立つ視点をまとめています',
      'love': 'つながりと理解を深める視点をまとめています',
      'spiritual': '内面を見つめるための視点をまとめています',
      'other': 'あなたのリーディングに役立つ視点をまとめています',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => '人生のテーマ';

  @override
  String get bottomNavProfile => 'プロフィール';

  @override
  String get bottomNavFilm => '映画';

  @override
  String get filmYourSky => 'あなたの空';

  @override
  String get filmOverviewTitle => 'あなたの情報から作った出生図。';

  @override
  String get filmExploreHint =>
      'ASCや惑星をタップすると位置を確認できます。星座やハウス番号をタップするか、探索ですべての詳細を確認できます。';

  @override
  String get filmViewAspect => 'アスペクトを表示';

  @override
  String get filmHideAspect => 'アスペクトを非表示';

  @override
  String get filmAskNow => '今すぐ質問';

  @override
  String get filmViewOverview => '概要を見る';

  @override
  String get filmImageInformation => '画像情報';

  @override
  String get filmExploreMenu => '探索';

  @override
  String get filmSidebarBirthChart => '出生図';

  @override
  String get filmSettingsTitle => '設定';

  @override
  String get filmSettingsVoice => '動画の音声';

  @override
  String get filmSettingsStyle => '動画スタイル';

  @override
  String get filmLineColor => '線の色';

  @override
  String get filmPreferenceChange => '変更';

  @override
  String get filmLineGreen => '緑';

  @override
  String get filmLineBlue => '青';

  @override
  String get filmLineWhite => '白';

  @override
  String get filmLinePink => 'ピンク';

  @override
  String get filmVoiceDownloadStay => '音声のダウンロード中です。この画面のままお待ちください。';

  @override
  String get filmVoiceTitle => 'フィルムの音声';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Vietnamese';

  @override
  String get filmVoiceChecking => '音声パックを確認中…';

  @override
  String filmVoiceDownloadSize(String size) {
    return '$size MB をダウンロードすると、この音声をオフラインで使えます。';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return 'ダウンロード中… $progress';
  }

  @override
  String get filmVoiceInstalled => '次回のフィルム再生から使えます。';

  @override
  String get filmVoiceDownloadFailed => 'ダウンロードできませんでした。接続または空き容量を確認してください。';

  @override
  String get filmVoicePreviewFailed => 'このデバイスで音声サンプルを再生できませんでした。';

  @override
  String get filmVoiceRemoveFailed => '音声パックを削除できませんでした。';

  @override
  String get filmVoiceDownload => '音声をダウンロード';

  @override
  String get filmVoicePreview => 'サンプルを再生';

  @override
  String get filmVoiceStopPreview => 'サンプルを停止';

  @override
  String get filmVoiceRemove => '音声パックを削除';

  @override
  String get filmVoiceClose => '閉じる';

  @override
  String get filmVoiceSample =>
      '出生図は一人ひとりに違った視点をもたらします。10月15日、夜空を見上げて木星を探しましょう。';

  @override
  String get filmGenerationFailed => '出生図のフィルムを生成できませんでした。もう一度お試しください。';

  @override
  String get filmInvalidManifest => 'フィルムのデータを読み取れないか、出生図と一致しません。もう一度お試しください。';

  @override
  String get filmServiceUnavailable => 'フィルムのサービスは一時的に利用できません。時間をおいてお試しください。';

  @override
  String get filmLoadFailed => 'チャートムービーを読み込めませんでした。もう一度お試しください。';

  @override
  String get filmChartUnavailable => 'Film 用のチャートはまだ利用できません。';

  @override
  String get filmNarrationPreparing => 'ナレーションを準備しています。音声の準備ができるとフィルムが再生されます。';

  @override
  String get filmGenerating => 'フィルムを作成しています。準備ができると自動で再生されます。';

  @override
  String get filmNarrationFailed => 'ナレーションを準備できませんでした。再試行をタップしてください。';

  @override
  String get askPriestTitle => 'The Priestに質問する';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return '今日の残り $remaining/$limit回';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max文字';
  }

  @override
  String get loadingHide => '読み込み表示を閉じる';

  @override
  String get paywallStartWithPro => 'Proで始める';

  @override
  String get paywallPlanWeekly => '週額';

  @override
  String get paywallPlanMonthly => '月額';

  @override
  String get paywallPlanAnnual => '年額';

  @override
  String get paywallAnnualTrial => '3日間無料体験';

  @override
  String get welcomeTitle => 'ようこそ';

  @override
  String get welcomeSubtitle => '必要なものを、シンプルなアプリひとつに。';

  @override
  String get welcomeGetStarted => '始める';

  @override
  String get welcomeAlreadyHaveAccount => 'アカウントをお持ちですか？';

  @override
  String get welcomeLogIn => 'ログイン';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingGetStarted => '始める';

  @override
  String get onboardingSlide1Title => 'The Priestに出会う';

  @override
  String get onboardingSlide1Description =>
      'The Priestは、古くから伝わる知恵を親しみやすい言葉でお届けします。占星術やヴェーダの知識がなくても、内容を理解できます。';

  @override
  String get onboardingSlide2Title => '自分の運命を知る';

  @override
  String get onboardingSlide2Description => '天体の動きを知り、暮らし、仕事、恋愛の計画に役立てましょう';

  @override
  String get onboardingSlide3Title => 'あなたへの特別な手紙';

  @override
  String get onboardingSlide3Description => 'あなたの質問に、ご希望の語り口でお答えします。';

  @override
  String get onboardingSlide4Title => '本当の出生時刻を探す';

  @override
  String get onboardingSlide4Description =>
      '「占星術が自分には当てはまらないのはなぜ？」\n出生時刻が違うのかもしれません。一緒に確かめてみましょう。';

  @override
  String get onboardingSlide5Title => '二人の相性を知る';

  @override
  String get onboardingSlide5Description => '大切な相手との星の相性、感情の傾向、長期的な可能性を探ります。';

  @override
  String get onboardingSlide6Title => '星の動きをタイミングに生かす';

  @override
  String get onboardingSlide6Description =>
      'ヴェーダ占星術を参考に、自信を持って行動し、よい機会をつかみましょう。';

  @override
  String get onboardingAstrologyAlignment => '占星術の設定';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'ステップ $step/$total';
  }

  @override
  String get onboardingProfileTitle => 'あなたについて教えてください';

  @override
  String get onboardingYourName => 'お名前 *';

  @override
  String get onboardingNamePlaceholder => '名前を入力';

  @override
  String get onboardingGender => '性別 *';

  @override
  String get onboardingGenderFemale => '女性';

  @override
  String get onboardingGenderMale => '男性';

  @override
  String get onboardingGenderOther => 'その他';

  @override
  String get onboardingGenderPreferNotToSay => '回答しない';

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingCreateBirthChart => '出生チャートを作成する';

  @override
  String get onboardingCompleteFailed =>
      'プロフィールを登録できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get onboardingConsentTitle => '始める前に';

  @override
  String get onboardingConsentCardTitle => 'ヴェーダの知恵とアドバイス';

  @override
  String get onboardingConsentDescription =>
      'Astaraは、サイデリアル占星術に基づく天体計算と解釈を提供します。\n\nこの内容は、自分を振り返り、理解を深めるためのものです。占星術は、医療、法律、金融の専門的な助言に代わるものではありません。';

  @override
  String get onboardingConsentAcknowledgement =>
      'これらの計算の利用方法を理解し、個人に合わせたスピリチュアルなアドバイスの利用条件に同意します。';

  @override
  String get onboardingConsentReadOur => '以下をご確認ください：';

  @override
  String get onboardingTermsOfService => '利用規約';

  @override
  String get onboardingConsentAnd => 'と';

  @override
  String get onboardingPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get ahaMomentEyebrow => '無料の占星術リーディング';

  @override
  String get ahaMomentTitle => 'あなたを知る最初のヒント';

  @override
  String get ahaMomentQuestionPrefix => '質問：';

  @override
  String get ahaMomentEmpty => '最初のリーディングはまだありません。このままAstaraをお楽しみいただけます。';

  @override
  String get ahaMomentCardTitle => '占星術の解釈';

  @override
  String get ahaMomentContent =>
      'あなたが生まれた瞬間の星の配置は、人間関係と献身のハウスに、力強い精神的な道のりを示していました。\n\nThe Priestの言葉：「あなたが求めるものもまた、光の速さであなたを求めています。」';

  @override
  String get onboardingBirthDateTitle => '生年月日を教えてください';

  @override
  String get onboardingBirthDateCardTitle => '誕生日の記録';

  @override
  String get onboardingAddressTitle => 'どこで生まれましたか？';

  @override
  String get onboardingAddressCityLabel => '出生地の都市';

  @override
  String get onboardingAddressSearchHint => '都市を検索';

  @override
  String get onboardingAddressSelect => '選択';

  @override
  String get onboardingAddressSearchLoading => '検索中…';

  @override
  String get onboardingAddressSearchEmpty => '都市が見つかりません';

  @override
  String get onboardingAddressSearchError => '都市を読み込めませんでした';

  @override
  String get onboardingBirthTimeTitle => '正確な出生時刻はわかりますか？';

  @override
  String get onboardingBirthTimeKnownTitle => 'はい、わかります';

  @override
  String get onboardingBirthTimeKnownDescription =>
      '正確な出生時刻があると、アセンダントやナクシャトラを計算でき、ライフマップのすべての機能を利用できます。';

  @override
  String get onboardingBirthTimeUnknownTitle => 'いいえ、わかりません';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'このまま続行できます。後で「サイクル」で出生時刻を調べて適用すると、ライフマップが利用できます。';

  @override
  String get onboardingBirthTimePickerTitle => '何時に生まれましたか？';

  @override
  String get onboardingBirthTimePickerEyebrow => 'ステップ1/2：事前確認';

  @override
  String get onboardingBirthTimePickerDescription =>
      '出生時刻は、アセンダント（ラグナ）などの計算に影響します。情報が正確なほど、リーディングの精度が高まります。';

  @override
  String get onboardingBirthTimePickerUnknownTitle => '出生時刻がわかりません';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'このまま進み、後から出生時刻の修正で調整できます。';

  @override
  String get onboardingInterestsTitle => '特に関心があることは何ですか？';

  @override
  String get onboardingInterestsDescription =>
      '注目したい人生の分野を選んでください。選んだ内容をもとに、最初の無料リーディングを作成します。';

  @override
  String get onboardingInterestsPrompt => 'ホームでは、このテーマを中心に表示します。';

  @override
  String get onboardingInterestHealth => '健康';

  @override
  String get onboardingInterestCareer => '仕事';

  @override
  String get onboardingInterestFinance => 'お金';

  @override
  String get onboardingInterestSpirituality => '精神性';

  @override
  String get onboardingInterestLovePartnership => '恋愛・パートナーシップ';

  @override
  String get onboardingInterestFamily => '家族';

  @override
  String get onboardingInterestFengShuiLifestyle => '風水・暮らし';

  @override
  String get onboardingReadingVoiceTitle => '語り口を選んでください';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => '心に寄り添うパートナー';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      '直感的で、温かく共感する語り口';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => '親しい友人';

  @override
  String get onboardingReadingVoiceWarmFriendDescription => '親しみやすく、支えになる語り口';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => '実践的なコーチ';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      '行動につながる、率直な語り口';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => '伝統的なジョーティシー';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      '伝統的なヴェーダ占星術の解釈に基づく語り口';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => '詩的な語り手';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      '物語のように豊かで、象徴を交えた語り口';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => '初めての方にもわかりやすく';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription => '明快でシンプルな説明';

  @override
  String get onboardingReadingLengthTitle => 'どのくらい詳しい説明がよいですか？';

  @override
  String get onboardingReadingLengthBriefTitle => '短め';

  @override
  String get onboardingReadingLengthBriefDescription => '要点をすばやく確認';

  @override
  String get onboardingReadingLengthBalancedTitle => '標準';

  @override
  String get onboardingReadingLengthBalancedDescription => '背景も含めて理解';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => '詳しいリーディング';

  @override
  String get onboardingReadingLengthPracticalCoachDescription => 'より詳しく、深く読み解く';

  @override
  String get onboardingTimePickerHour => '時';

  @override
  String get onboardingTimePickerMinute => '分';

  @override
  String get onboardingTimePickerPeriod => '午前・午後';

  @override
  String get onboardingTimePickerAm => '午前';

  @override
  String get onboardingTimePickerPm => '午後';

  @override
  String get onboardingMonthJanuary => '1月';

  @override
  String get onboardingMonthFebruary => '2月';

  @override
  String get onboardingMonthMarch => '3月';

  @override
  String get onboardingMonthApril => '4月';

  @override
  String get onboardingMonthMay => '5月';

  @override
  String get onboardingMonthJune => '6月';

  @override
  String get onboardingMonthJuly => '7月';

  @override
  String get onboardingMonthAugust => '8月';

  @override
  String get onboardingMonthSeptember => '9月';

  @override
  String get onboardingMonthOctober => '10月';

  @override
  String get onboardingMonthNovember => '11月';

  @override
  String get onboardingMonthDecember => '12月';

  @override
  String get onboardingDatePickerDay => '日';

  @override
  String get onboardingDatePickerMonth => '月';

  @override
  String get onboardingDatePickerYear => '年';

  @override
  String get loginTitle => 'ログイン';

  @override
  String get loginSubtitle => '続行する方法を選んでください。';

  @override
  String get loginWelcomeSubtitle => '自分自身を理解しましょう';

  @override
  String get loginWelcomeSubtitleEmphasis => '今までにない深さで';

  @override
  String get loginSignUpWithApple => 'Appleで登録';

  @override
  String get loginSignUpWithGoogle => 'Googleで登録';

  @override
  String get loginSignUpWithFacebook => 'Facebookで登録';

  @override
  String get loginContinueWithGoogle => 'Googleで続ける';

  @override
  String get loginContinueWithFacebook => 'Facebookで続ける';

  @override
  String get loginContinueWithApple => 'Appleで続ける';

  @override
  String get loginTermsAgreement => '利用規約とプライバシーポリシーに同意します';

  @override
  String get loginTermsRequired => '続けるには利用規約への同意が必要です';

  @override
  String get loginFailedGeneric => 'ログインできませんでした。もう一度お試しください。';

  @override
  String get deepenYourCosmicJourneyTitle => '星を通じて、もっと深く自分を知る';

  @override
  String get deepenYourCosmicJourneyDescription => 'より詳しい占星術の計算と、毎日の運勢を利用できます。';

  @override
  String get proAskPriestDaily => 'The Priestに毎日8回質問';

  @override
  String get proExplorePersonalProfiles =>
      'シナストリーのプロフィールを合計4人分保存（無料1人分＋Proで3人分追加）';

  @override
  String get proDiscoverSynastry => 'シナストリーで二人の関係を理解';

  @override
  String get proFreeBirthChartRectification => '無料の出生時刻修正でチャートを調整';

  @override
  String get lifetimeAskPriestDaily => 'The Priestに毎日10回質問';

  @override
  String get lifetimeExploreProfiles => '最大8人分のプロフィールを確認';

  @override
  String get lifetimePayOnceForever => '一度のお支払いで、ずっと利用できます。';

  @override
  String get lifetimeDiscoverSynastry => 'シナストリーでつながりを深く理解';

  @override
  String get lifetimeFreeBirthChartRectification => '無料の出生時刻修正でチャートを調整';

  @override
  String get planTypeMonthly => '月額';

  @override
  String get planTypeAnnual => '年額';

  @override
  String get billedMonthly => '毎月のお支払い';

  @override
  String get billedAnnual => '毎年のお支払い';

  @override
  String get proAstrologer => 'Pro占星術師';

  @override
  String startWithProTrial(int days) {
    return 'Proを始める（$days日間お試し）';
  }

  @override
  String get trialCancelAnytime => '継続の義務はありません。設定からいつでも体験をキャンセルできます。';

  @override
  String get continueWithFree => '無料で続ける';

  @override
  String get paywallTitle => '星を通じて、もっと深く自分を知る';

  @override
  String get paywallBenefit1Title => '制限なく利用';

  @override
  String get paywallBenefit1Description => 'すべての機能を制限なく利用できます。';

  @override
  String get paywallBenefit2Title => '広告なし';

  @override
  String get paywallBenefit2Description => '広告に邪魔されずに利用できます。';

  @override
  String get paywallBenefit3Title => '優先サポート';

  @override
  String get paywallBenefit3Description => 'お困りのとき、より早くサポートを受けられます。';

  @override
  String get paywallBenefit4Title => '先行アクセス';

  @override
  String get paywallBenefit4Description => '新機能をいち早く試せます。';

  @override
  String get paywallCta => '登録する';

  @override
  String paywallAnnualSavings(String amount) {
    return '$amountお得';
  }

  @override
  String get paywallRestore => '復元';

  @override
  String get paywallPurchaseSuccess => 'ご利用の準備ができました！';

  @override
  String get paywallPurchaseFailed => '購入できませんでした。もう一度お試しください。';

  @override
  String get paywallNoPurchases => '復元できる購入はありません。';

  @override
  String get apiErrorNetwork => 'インターネットに接続されていません。';

  @override
  String get apiErrorTimeout => '通信がタイムアウトしました。もう一度お試しください。';

  @override
  String get apiErrorServer => 'サーバーで問題が発生しました。';

  @override
  String get apiErrorUnauthorized => 'もう一度ログインしてください。';

  @override
  String get apiErrorForbidden => 'この操作を行う権限がありません。';

  @override
  String get apiErrorNotFound => 'お探しのものが見つかりませんでした。';

  @override
  String get apiErrorValidation => '強調表示された項目を確認してください。';

  @override
  String get apiErrorRateLimited => 'リクエストが多すぎます。少し待ってからもう一度お試しください。';

  @override
  String get apiErrorGeneric => '問題が発生しました。';

  @override
  String get welcomeGivingJourneyTitle => '分かち合う一歩を始めましょう';

  @override
  String get apiErrorConflict => '現在の状態ではこの操作を実行できません。再読み込みして、もう一度お試しください。';

  @override
  String get apiErrorLocked => 'この操作は一時的にロックされています。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorAuthSessionRevoked => 'セッションが終了しました。もう一度ログインしてください。';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'このアカウントは削除処理中です。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'このログイン方法は、すでに別のアカウントに連携されています。';

  @override
  String get apiErrorAuthInvalidSession => 'このセッションは無効です。もう一度お試しください。';

  @override
  String get apiErrorAuthIdentityConflict => 'このログイン方法は、すでに別のアカウントに関連付けられています。';

  @override
  String get apiErrorAuthAccessRestricted => '現在、このアカウントではこの機能を利用できません。';

  @override
  String get apiErrorAuthJournalLocked =>
      '入力を何度も間違えたため、日記が一時的にロックされています。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      '外部アカウントでのログインを確認できませんでした。もう一度ログインしてください。';

  @override
  String get apiErrorAuthSessionExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'このセッションは利用できなくなりました。もう一度ログインしてください。';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'この外部アカウントは、すでに別のアカウントに連携されています。';

  @override
  String get apiErrorAuthLastSignInMethod =>
      '唯一のログイン方法は削除できません。先に別のログイン方法を追加してください。';

  @override
  String get apiErrorNoPurchases => '復元できる購入はありません。';

  @override
  String get apiErrorPaymentUnsupported => 'このお支払い方法には対応していません。';

  @override
  String get apiErrorPaymentInvalidReceipt => '購入を確認できませんでした。もう一度お試しください。';

  @override
  String get apiErrorPaymentExpiredReceipt => 'この購入は現在有効ではありません。';

  @override
  String get apiErrorPaymentProductMismatch => '購入した商品が、選択したプランと一致しません。';

  @override
  String get apiErrorPaymentPlanNotFound => 'この購入に対応する定期購入プランが見つかりませんでした。';

  @override
  String get apiErrorPaymentVerificationLimit =>
      '購入の確認を試みた回数が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      '決済サービスは一時的に利用できません。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorPaymentInvalid => 'お支払い情報を確認できませんでした。';

  @override
  String get apiErrorPaymentPending => '購入を処理しています。少し待ってからもう一度お試しください。';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      '購入した機能を有効にできませんでした。もう一度お試しください。';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'この定期購入は、すでに別のアカウントに連携されています。';

  @override
  String get apiErrorAffirmationLimit => '今日のアファメーションの再生成回数の上限に達しました。';

  @override
  String get apiErrorPremiumRequired => 'この機能にはPremiumへの登録が必要です。';

  @override
  String get apiErrorQuotaExceeded => '現在の利用上限に達しました。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorStoryQuotaExceeded => 'ストーリーの作成上限に達しました。';

  @override
  String get apiErrorResourceNotFound => 'この項目は見つからないか、利用できなくなりました。';

  @override
  String get apiErrorInvalidResourceState => 'この項目の現在の状態では、この操作を実行できません。';

  @override
  String get apiErrorTooManyGoals => '目標は3つまで選択できます。';

  @override
  String get apiErrorGoalTooLong => '目標が長すぎます。短くしてください。';

  @override
  String get apiErrorContentTooShort => '50文字以上入力してください。';

  @override
  String get apiErrorStorage => 'ファイルのアップロードまたはアクセスができませんでした。もう一度お試しください。';

  @override
  String get apiErrorAiUnavailable =>
      'リーディングサービスは一時的に利用できません。しばらくしてからもう一度お試しください。';

  @override
  String get apiErrorJobDispatch => 'リクエストの処理を開始できませんでした。もう一度お試しください。';

  @override
  String get journalPinSetupTitle => '新しいPINを作成';

  @override
  String get journalPinSetupDescription => '日記のプライバシーを守るため、6桁のPINを設定してください。';

  @override
  String get journalPinConfirmTitle => 'PINを確認';

  @override
  String get journalPinConfirmDescription => '確認のため、同じPINをもう一度入力してください。';

  @override
  String get journalPinRequiredHint => '日記を開くたびにPINが必要です。';

  @override
  String get journalPinMismatchError => 'PINが一致しません。もう一度お試しください。';

  @override
  String get journalPinSetupFailedError => 'PINを設定できませんでした。もう一度お試しください。';

  @override
  String get journalPinDeleteSemantics => '1桁削除';

  @override
  String get journalEnterPinTitle => 'PINを入力';

  @override
  String get journalEnterPinDescription => 'PINを入力して日記のロックを解除してください';

  @override
  String get journalSecureLedgerTitle => '日記のセキュリティ';

  @override
  String get journalProtectedTitle => '日記が保護されました';

  @override
  String get journalProtectedDescription =>
      'PINを作成しました。あなたのプライベートな記録は保護されています。';

  @override
  String get journalProtectedCta => '日記を見る';

  @override
  String get journalLockedAppBarTitle => 'アクセス停止中';

  @override
  String get journalLockedTitle => '日記はロックされています';

  @override
  String get journalLockedCountdownLabel => '入力を何度も間違えました。お待ちください：';

  @override
  String get journalLockedDescription => '安全のため、日記へのアクセスを一時的にロックしています。';

  @override
  String get journalLockedBackHome => 'ホームに戻る';

  @override
  String get journalForgotPin => 'PINを忘れた場合';

  @override
  String get journalResetPinAppBarTitle => '日記のPINをリセット';

  @override
  String get journalResetPinTitle => 'PINをリセット';

  @override
  String get journalResetPinDescription =>
      'もう一度ログインして、新しいPINを作成してください。現在のPINは置き換えられます。';

  @override
  String get journalResetPinWarning =>
      'プライバシー保護のため、置き換えた後に以前のPINを復元することはできません。';

  @override
  String get journalPinWrongError => 'PINが違います。もう一度お試しください。';

  @override
  String get journalReauthAccountMismatchError =>
      '別のアカウントでログインされています。ロックを解除したい日記のアカウントでログインしてください。';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$countString回',
      one: '残り1回',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'The Priestが日記を読むことを許可する';

  @override
  String get journalAiOptinSubtitle => '日記の内容をリーディングに反映します。';

  @override
  String get journalAiOptinConsentTitle => 'The Priestが日記を読むことを許可しますか？';

  @override
  String get journalAiOptinConsentDescription =>
      'あなたに合ったリーディングを作成するため、The Priestが日記を読むことを許可しますか？この設定はいつでもオフにできます。';

  @override
  String get journalAiOptinConsentAccept => '許可する';

  @override
  String get journalAiOptinConsentDecline => '今はしない';

  @override
  String get journalChangePinTitle => '日記のPINを変更';

  @override
  String get journalChangePinCurrentStep => '現在のPINを入力';

  @override
  String get journalChangePinCurrentDescription => '新しいPINを選ぶ前に、本人確認を行います。';

  @override
  String get journalChangePinUpdatedTitle => '日記のPINを更新しました';

  @override
  String get journalChangePinUpdatedDescription => '日記は新しいPINで保護されています。';

  @override
  String get journalChangePinUpdatedCta => '完了';

  @override
  String get journalChangePinMismatchError => 'PINが一致しません。新しいPINをもう一度入力してください。';

  @override
  String get journalChangePinWrongCurrentError => '現在のPINが違います。';

  @override
  String get journalChangePinSuccess => '日記のPINを変更しました。';

  @override
  String get journalChangePinForgotCta => 'PINを忘れた場合';

  @override
  String get journalReauthExpiredError =>
      'ログインの確認に時間がかかりすぎました。PINをリセットするには、もう一度ログインしてください。';

  @override
  String get journalEmptyTitle => '日記を書いてみませんか？';

  @override
  String get journalEmptyDescription =>
      '考え、感情、夢、日々の気づきを記録しましょう。一つひとつの記録が、あなたの歩みになります。';

  @override
  String get journalEmptyCta => '最初の日記を書く';

  @override
  String get journalCalendarDayEmpty => 'この日の記録はありません。';

  @override
  String get journalLockedPromptMessage => 'この機能を利用するには、PINを入力してください。';

  @override
  String get journalLockedPromptCta => 'PINを入力';

  @override
  String get journalLoadFailedMessage => '日記を読み込めませんでした。';

  @override
  String get journalRetryCta => 'もう一度試す';

  @override
  String get journalCalendarWeekdaySu => '日';

  @override
  String get journalCalendarWeekdayMo => '月';

  @override
  String get journalCalendarWeekdayTu => '火';

  @override
  String get journalCalendarWeekdayWe => '水';

  @override
  String get journalCalendarWeekdayTh => '木';

  @override
  String get journalCalendarWeekdayFr => '金';

  @override
  String get journalCalendarWeekdaySa => '土';

  @override
  String get journalCalendarDayEntriesEmpty => 'この日の記録はありません。';

  @override
  String get journalComposeWriteTitle => '日記を書く';

  @override
  String get journalComposeEditTitle => '日記を編集';

  @override
  String get journalComposeSave => '保存';

  @override
  String get journalComposeTitlePlaceholder => 'タイトル';

  @override
  String get journalComposeBodyPlaceholder => '今の気持ちを書いてみましょう…';

  @override
  String get journalDetailTitle => '日記を見る';

  @override
  String get journalDetailEditCta => '日記を編集';

  @override
  String get journalDeleteConfirmTitle => 'この記録を削除しますか？';

  @override
  String get journalDeleteConfirmDescription =>
      'この記録は日記から完全に削除されます。元に戻すことはできません。';

  @override
  String get journalDeleteConfirmCancelCta => 'キャンセル';

  @override
  String get journalDeleteConfirmCta => '削除';

  @override
  String get journalSaveConfirmTitle => '日記を保存しました';

  @override
  String get journalSaveConfirmDescription => '振り返りたいときに、いつでも読み返せます。';

  @override
  String get journalSaveConfirmSaveCta => '日記を見る';

  @override
  String get journalSaveConfirmDiscardCta => '一覧に戻る';

  @override
  String get journalCancelTitle => 'この日記を破棄しますか？';

  @override
  String get journalCancelDescription => '破棄すると、保存していない変更は失われます。';

  @override
  String get journalCancelKeepWritingCta => '書き続ける';

  @override
  String get journalCancelDiscardCta => '記録を破棄';

  @override
  String get journalSaveSuccessMessage => '日記を保存しました。';

  @override
  String get journalBodyCannotBeEmpty => '日記の本文を入力してください。';

  @override
  String get journalTitleCannotBeEmpty => '日記のタイトルを入力してください。';

  @override
  String get deleteJournalLabel => '日記を削除';

  @override
  String get conversationAskTitle => 'The Priestに質問する';

  @override
  String get conversationAskDescription =>
      '気になっていることを教えてください。The Priestがあなたのチャートをもとに、解釈とアドバイスをお届けします。';

  @override
  String get conversationAskPlaceholder => '質問を入力…';

  @override
  String get conversationAskQuotaExhausted => '今日の質問回数をすべて使い切りました。明日またご利用ください。';

  @override
  String get conversationAskQuotaFreeExhausted =>
      '今日のThe Priestへの質問回数をすべて使い切りました';

  @override
  String get conversationAskQuotaUpgrade =>
      'Astara Proにアップグレードして、The Priestとの対話や、あなたに合ったアドバイスをご利用ください。';

  @override
  String conversationAskQuota(int remaining, int total) {
    return '今日の残りの質問 $remaining/$total回';
  }

  @override
  String get conversationAskSuggestions => '何を聞こうか迷っていますか？';

  @override
  String get conversationAskSendSemantics => '質問を送信';

  @override
  String get conversationAskHistoryUnreadSemantics => '履歴、未読の返信あり';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet => '今日の目標を達成するには、メッセージを送るべき？直接会うべき？';

  @override
  String get conversationGuideTravelOrSave => '近いうちに旅行するべき？それとも貯金するべき？';

  @override
  String get conversationGuideExReturn => '元恋人とやり直せる？';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => '履歴';

  @override
  String get conversationQuestionsTitle => '質問';

  @override
  String get askLetterListTitle => 'あなたへの手紙';

  @override
  String get askLetterListSubtitle => 'ヴェーダ占星術のアドバイス受信箱';

  @override
  String get askLetterListToday => '今日';

  @override
  String get askLetterListYesterday => '昨日';

  @override
  String get askLetterListEmpty => '手紙はここに表示されます。';

  @override
  String get askLetterListComposeSemantics => 'The Priestに質問する';

  @override
  String get conversationListEmptyTitle => 'まだ手紙は届いていません。';

  @override
  String get conversationListEmptyDescription =>
      '最初の質問を送って、The Priestからの返信を受け取りましょう。';

  @override
  String get conversationListStartAsking => '質問する';

  @override
  String get conversationSuggestionTopicGeneral => '全般';

  @override
  String get conversationSuggestionTopicSelf => '自分自身';

  @override
  String get conversationSuggestionTopicLove => '恋愛';

  @override
  String get conversationSuggestionTopicSocial => '人間関係';

  @override
  String get conversationSuggestionTopicWork => '仕事';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      '今週、どのような予想外の展開がありそうですか？どう備えればよいですか？';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      '今日は大切な予定があります。どのような流れが私を後押ししてくれますか？';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      '調子のよい日を生かすには、今週をどう計画するとよいですか？';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      '明日をよい日にするために、何を一つ意識すればよいですか？';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      '今週の私にはどのようなテーマがあり、何に目を向けるとよいですか？';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      '今年の残りの期間で、私の転機はいつ訪れそうですか？';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      '人生の大きな選択で迷っています。落ち着いて判断できるのはいつですか？';

  @override
  String get conversationSuggestionGeneralGetaway =>
      '少し旅に出たい気分です。今年はいつ頃が旅行によいですか？';

  @override
  String get conversationSuggestionGeneralNewCity =>
      '新しい街で再出発しようか考えています。今はよいタイミングですか？';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      '自分の家を持って腰を落ち着ける前に、何を考えておくべきですか？';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      '高額な買い物を考えています。今買うべきですか、それとも待つべきですか？';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      '見た目の印象を変えたいです。今は変化によいタイミングですか？';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      '人生のどの時期に、最も大きな成長や充実がありそうですか？';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      '同じような状況を繰り返しています。どんなパターンを変える必要がありますか？';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'つらい時期が続いています。状況を好転させるには何が役立ちますか？';

  @override
  String get conversationSuggestionGeneralAnchor =>
      '今、生活の多くが変わっています。何を心の支えにすればよいですか？';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      '最近、物事が順調です。このよい流れを保つにはどうすればよいですか？';

  @override
  String get conversationSuggestionGeneralDream =>
      '昨夜の夢が気になっています。どのような意味があるのでしょうか？';

  @override
  String get conversationSuggestionGeneralRituals =>
      '今週、気持ちを高めてくれる小さな習慣や縁起物はありますか？';

  @override
  String get conversationSuggestionGeneralYearLesson => '今年、私は何を学ぶ時期にいるのでしょうか？';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      '日々の役割を離れたとき、私の本質はどのようなものですか？';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      '私が十分に生かしていない生まれ持った強みと、その妨げになる習慣は何ですか？';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'もっと自分を信頼し、自分らしさを大切にするには何が役立ちますか？';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      '自分の好きになれないところを、どう受け入れればよいですか？';

  @override
  String get conversationSuggestionSelfNextGrowth => '次に成長できそうなのは、人生のどの分野ですか？';

  @override
  String get conversationSuggestionSelfJoy =>
      '私が心から喜びを感じるのは何ですか？そのための時間をどう増やせますか？';

  @override
  String get conversationSuggestionSelfOverthinking =>
      '選択するときに考えすぎてしまいます。もっと気楽に決めるにはどうすればよいですか？';

  @override
  String get conversationSuggestionSelfIntuition => '直感と不安は、どう見分ければよいですか？';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      '心を落ち着けるには、どのような静かな習慣が私に合っていますか？';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      '一日のうち、自然と心が落ち着きやすいのはいつですか？';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      '気分の浮き沈みがあります。日々、安定して過ごすには何が役立ちますか？';

  @override
  String get conversationSuggestionSelfMotivation =>
      'やる気が落ちています。意欲を取り戻すにはどうすればよいですか？';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'やるべきことが多くて重荷に感じます。負担を軽くするにはどうすればよいですか？';

  @override
  String get conversationSuggestionSelfDirection =>
      '最近、進む方向がわからなくなっています。どんな小さな一歩から始めればよいですか？';

  @override
  String get conversationSuggestionSelfUnwind =>
      '緊張した一日の後、私に合った健全なリラックス方法は何ですか？';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      '気持ちよく過ごすために、どんな日課が私に合っていますか？';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      '私とお金の関係には、心の奥でどのような意味があるのでしょうか？';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      '出生チャートから、私が感情面で必要としていることはわかりますか？';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      '失敗したとき、どうすれば自分にもっと優しくできますか？';

  @override
  String get conversationSuggestionSelfSelfCare => '私のチャートに合ったセルフケアの習慣は何ですか？';

  @override
  String get conversationSuggestionLoveDeepLove => '深い愛に出会いやすいのは、人生のどの時期ですか？';

  @override
  String get conversationSuggestionLoveComingLove =>
      'これから数か月のうちに、恋の出会いはありそうですか？';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'これから1年間、私の恋愛にはどんな展開がありそうですか？';

  @override
  String get conversationSuggestionLoveRightPerson =>
      '自分に合う相手との出会いを、何が妨げているのでしょうか？';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      '私が気づいていないだけで、身近に好意を持っている人はいますか？';

  @override
  String get conversationSuggestionLoveNewConnection =>
      '最近、気になる人に出会いました。この関係を深めてみるとよいですか？';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      '将来のパートナーは、すでに知り合いの中にいるのでしょうか？';

  @override
  String get conversationSuggestionLoveOpenUp => 'ある人への気持ちを抑えています。どう伝えればよいですか？';

  @override
  String get conversationSuggestionLoveDate => '心のつながりを深めるには、どんなデートがよいですか？';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      '人生のパートナーには、どんな資質を大切にするとよいですか？';

  @override
  String get conversationSuggestionLoveCompatibility =>
      '私たちはどんな点で自然に合い、どんな点ですれ違いやすいですか？';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'もっと親しくなり、深い関係を築くにはどうすればよいですか？';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      '気づかないうちに関係を傷つけてしまう習慣はありますか？';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      '私とパートナーは、お互いが望む未来を共有していますか？';

  @override
  String get conversationSuggestionLoveReconnect =>
      '最近、二人の関係が変わったように感じます。もう一度心を通わせるにはどうすればよいですか？';

  @override
  String get conversationSuggestionLovePushPull =>
      '親しくなったり距離ができたりを繰り返しています。その背景には何がありますか？';

  @override
  String get conversationSuggestionLoveSharedHome => '私たちは一緒に暮らす準備ができていますか？';

  @override
  String get conversationSuggestionLoveMarriage =>
      '私の人生で、結婚を考える時期はいつ頃になりそうですか？';

  @override
  String get conversationSuggestionLovePastRelationship =>
      '前の恋愛から、愛情面で自分が必要としていることをどう学べますか？';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      '別れの傷がまだ癒えません。立ち直るために何が役立ちますか？';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      '私を元気にしてくれる関係と、疲れさせてしまう関係はどれですか？';

  @override
  String get conversationSuggestionSocialExpectations =>
      '人にがっかりすることがよくあります。期待が大きすぎるのでしょうか？';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      '初めて会った人には、私はどのように見えますか？';

  @override
  String get conversationSuggestionSocialGathering =>
      '集まりに誘われました。参加するとよい機会になりそうですか？';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      '友情を傷つけずに、友人とのお金の問題を扱うにはどうすればよいですか？';

  @override
  String get conversationSuggestionSocialAskSupport =>
      '助けが必要なのに、頼むのが苦手です。どう声をかければよいですか？';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      '家族が望む進路は、自分には合っていません。自分の道をどう伝えればよいですか？';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'もっと気軽に友人を作るには、どうすればよいですか？';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      '友人として相性がよいのは、どんな人ですか？';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      '大切な人たちにとって、もっとよい友人になるにはどうすればよいですか？';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      '親しい友人と仲違いしました。関係を修復するにはどうすればよいですか？';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      '家族との関係をよくするには、どうすればよいですか？';

  @override
  String get conversationSuggestionSocialRelatives =>
      '親戚や義理の家族との緊張に、どう向き合えばよいですか？';

  @override
  String get conversationSuggestionSocialBoundaries =>
      '大切な人を傷つけずに、適切な距離や境界を保つにはどうすればよいですか？';

  @override
  String get conversationSuggestionSocialLoneliness =>
      '人に囲まれていても、ときどき孤独を感じるのはなぜですか？';

  @override
  String get conversationSuggestionSocialExpression =>
      '自分の考えや気持ちを、もっとわかりやすく伝えるにはどうすればよいですか？';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      '好意を寄せてくれる人がいますが、同じ気持ちではありません。どう優しく断ればよいですか？';

  @override
  String get conversationSuggestionSocialCommunity =>
      '今、新しいコミュニティやクラブ、グループに参加するのはよいタイミングですか？';

  @override
  String get conversationSuggestionSocialReunion =>
      '家族の集まりや、昔の友人との再会を計画するなら、いつがよいですか？';

  @override
  String get conversationSuggestionSocialGiveBack =>
      '身近な人や地域に、どのような形で恩返しができますか？';

  @override
  String get conversationSuggestionWorkCareerGrowth => '今年、キャリアを伸ばすために何ができますか？';

  @override
  String get conversationSuggestionWorkRaise => '今は昇給を相談するのによいタイミングですか？';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      '今の仕事にやりがいを感じなくなりました。どんな仕事なら意味を感じられますか？';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      '今の仕事を続けるか辞めるかで迷っています。何を重視して考えるべきですか？';

  @override
  String get conversationSuggestionWorkJobSearch =>
      '次の転職活動を順調に進めるには、どうすればよいですか？';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      '上司とよりよい仕事上の関係を築くには、どうすればよいですか？';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'より責任のある役割を打診されましたが、チームの反応が心配です。どう進めればよいですか？';

  @override
  String get conversationSuggestionWorkLeadership =>
      '私はどんなタイプのリーダーですか？チームの力を引き出すにはどうすればよいですか？';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      '職場で自分のアイデアに耳を傾けてもらうには、どうすればよいですか？';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      '今年の私のキャリアは、全体としてどのような方向に進みそうですか？';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      '生まれ持った才能に合うのは、どんな仕事ですか？';

  @override
  String get conversationSuggestionWorkOwnBoss => '私には独立して働く適性がありますか？';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      '事業のアイデアがあります。今は始めるのによいタイミングですか？';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      '知り合いと共同で事業を始める前に、何を考えておくべきですか？';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      '事業が停滞しています。回復のために何が役立ちますか？';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      '学び直すことは、望んでいるキャリアアップにつながりますか？';

  @override
  String get conversationSuggestionWorkStudyStyle => '私の考え方に合った勉強方法は何ですか？';

  @override
  String get conversationSuggestionWorkExam =>
      '大切な試験が近づいています。落ち着いて力を発揮するには、どうすればよいですか？';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'お金に対する安心感を得るには、どんな行動が役立ちますか？';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      '少し貯金ができました。増やしていくには、どんな姿勢で考えるとよいですか？';

  @override
  String get conversationComposeDescription =>
      '気になっていることを教えてください。The Priestがチャートをもとに、背景の解釈とアドバイスをお届けします。';

  @override
  String get conversationComposePlaceholder => '質問を入力…';

  @override
  String get conversationComposeQuoteLabel => 'The Priestへの質問';

  @override
  String get conversationComposeQuoteDismiss => '引用を削除';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return '引用：$quote';
  }

  @override
  String get conversationListErrorTitle => '会話を読み込めませんでした。';

  @override
  String get conversationListErrorDescription => '接続を確認して、もう一度お試しください。';

  @override
  String get conversationListRetry => 'もう一度試す';

  @override
  String get conversationComposeLocationUnavailable =>
      '現在地を取得できませんでした。位置情報へのアクセスをオンにして、もう一度お試しください。';

  @override
  String get conversationDetailYourLabel => 'あなた';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priestが確認しています';

  @override
  String get conversationDetailChartGuidanceLabel =>
      '背景の理解とアドバイスのために、チャートを確認しています';

  @override
  String get conversationWaitingReviewingShared => '共有いただいた内容を詳しく確認しています';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'あなたにとって大切なことを読み取っています';

  @override
  String get conversationWaitingConnectingInformation => 'いただいた情報を照らし合わせています';

  @override
  String get conversationWaitingConsideringPerspectives => '質問をさまざまな視点から考えています';

  @override
  String get conversationWaitingGatheringHighlights => '大切なポイントをまとめています';

  @override
  String get conversationWaitingPreparingAnswer => 'あなたへの回答を準備しています';

  @override
  String get conversationWaitingReadingChart => '出生チャートを読み解いています';

  @override
  String get conversationWaitingQuestionInChart => 'チャートを踏まえて質問を考えています';

  @override
  String get conversationWaitingConnectingChartElements => '出生チャートの要素を関連付けています';

  @override
  String get conversationWaitingFindingChartConnections => 'チャートの関連する要素を探っています';

  @override
  String get conversationWaitingExploringChartThemes => '出生チャートの主なテーマを読み解いています';

  @override
  String get conversationWaitingChartAndInterest => 'チャートとあなたの関心を照らし合わせています';

  @override
  String get conversationWaitingChartPerspectives => '出生チャートから別の視点も探っています';

  @override
  String get conversationWaitingChartConsiderations => 'チャートから考える手がかりを探しています';

  @override
  String get conversationWaitingDistillingUseful => '役立ちそうなポイントを整理しています';

  @override
  String get conversationWaitingConnectingContext =>
      'さまざまな視点をあなたの状況と照らし合わせています';

  @override
  String get conversationWaitingClearExplanation => 'わかりやすく伝える方法を考えています';

  @override
  String get conversationWaitingSummarizingGuidance => 'あなたへの解釈と提案をまとめています';

  @override
  String get conversationWaitingConsideringSuggestions => 'お話に合った提案を考えています';

  @override
  String get conversationWaitingOrganizingAnswer => '回答の要点を整理しています';

  @override
  String get conversationDetailIncomplete => '未完了の回答';

  @override
  String get conversationDetailGenerationFailed => '回答を作成できませんでした。';

  @override
  String get conversationDetailRetryGeneration => 'もう一度質問する';

  @override
  String get conversationDetailReconnecting => '再接続しています…';

  @override
  String get conversationDetailOffline =>
      '保存済みのメッセージを表示しています。最新の返信を読み込むには、再接続してください。';

  @override
  String get conversationDetailLoadingOlder => '過去のメッセージを読み込んでいます';

  @override
  String get conversationDetailRetryOlder => 'もう一度試す';

  @override
  String get conversationDetailJumpToLatest => '最新へ移動';

  @override
  String get conversationDetailLoadErrorTitle => 'この会話を読み込めませんでした。';

  @override
  String get conversationDetailLoadErrorDescription => '接続を確認して、もう一度お試しください。';

  @override
  String get conversationDetailRetry => 'もう一度試す';

  @override
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  ) {
    return '$sender、$time：$content';
  }

  @override
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  ) {
    return '$sender：$content';
  }

  @override
  String get settingsAstrologySystemTitle => '占星術の方式';

  @override
  String get settingsNotificationsTitle => '通知';

  @override
  String get settingsNotificationsStatusChecking => '確認中…';

  @override
  String get settingsNotificationsStatusEnabled => '有効';

  @override
  String get settingsNotificationsStatusProvisional => '仮許可';

  @override
  String get settingsNotificationsStatusNotDetermined => '未設定';

  @override
  String get settingsNotificationsStatusDisabled => '無効';

  @override
  String get settingsNotificationsStatusUnavailable => '利用不可';

  @override
  String get westernDescription =>
      'サイデリアル占星術を、西洋占星術の視点で現代的に読み解きます。個人の性格、感情の深さ、人間関係、天体同士の関わりに注目します';

  @override
  String get westernSystemName => 'サイデリアル占星術';

  @override
  String get vedicDescription =>
      'ナクシャトラ、ダシャー、人生の周期、重要なテーマが表れる時期に注目するヴェーダ占星術（ジョーティシュ）です';

  @override
  String get settingsReadingVoiceTitle => '語り口';

  @override
  String get settingsReadingVoicePoeticStoryteller => '詩的な語り手';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      '占星術の解釈を伝える語り手のタイプを選んでください';

  @override
  String get settingsReadingDepthTitle => '解説の詳しさ';

  @override
  String get settingsReadingDepthBalanced => '標準';

  @override
  String get onboardingLifeMapDetailLevelDescription => 'ライフマップの解説の詳しさを選んでください';

  @override
  String get settingsJournalSecurityPinTitle => '日記のセキュリティPIN';

  @override
  String get settingsJournalSecurityPinCreate => 'PINを作成';

  @override
  String get settingsJournalSecurityPinChange => 'PINを変更';

  @override
  String get settingsSubscriptionWalletSectionTitle => '定期購入・ウォレット';

  @override
  String get settingsCurrentSubscriptionTitle => '現在の定期購入';

  @override
  String get settingsCurrentSubscriptionFreeActive => '無料（利用中）';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO（利用中）';

  @override
  String get settingsRestorePurchasesTitle => '購入を復元';

  @override
  String get settingsLegalsSectionTitle => '法的情報';

  @override
  String get settingsTermsAndConditionsTitle => '利用規約';

  @override
  String get settingsPrivacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get settingsLogoutTitle => 'ログアウト';

  @override
  String get settingsDeleteAccountTitle => 'アカウントを削除';

  @override
  String get settingsLanguageTitle => '言語';

  @override
  String get settingsLanguageOptionEnglish => '英語';

  @override
  String get settingsLanguageOptionVietnamese => 'ベトナム語';

  @override
  String get somethingWentWrong => '問題が発生しました。もう一度お試しください。';

  @override
  String get updateSuccess => '更新しました。';

  @override
  String get logoutConfirmTitle => 'ログアウトしますか？';

  @override
  String get logoutConfirmDescription =>
      'いつでも再ログインできます。日記やリーディング、これまでの記録はそのまま残ります。';

  @override
  String get logoutConfirmStay => '戻る';

  @override
  String get deleteAccountConfirmTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountConfirmDescription =>
      'アカウントは直ちに無効化され、30日後に完全に削除されます。それまでにログインし、再有効化を確認すると削除をキャンセルできます。30日後、以下のデータは失われます：';

  @override
  String get deleteAccountJournalData => '作成したすべての日記とメモ';

  @override
  String get deleteAccountAskHistory => '占星術への質問履歴すべて';

  @override
  String get deleteAccountSubscriptionData => '定期購入のデータ';

  @override
  String get deleteAccountPermanently => '30日後にアカウントを削除';

  @override
  String get reactivateAccountTitle => 'アカウントを再有効化しますか？';

  @override
  String get reactivateAccountDescription =>
      'このアカウントは削除予定です。続行すると再有効化され、削除リクエストと30日間のカウントダウンが取り消されます。日記やリーディングは引き続き利用できます。';

  @override
  String get reactivateAccountConfirm => '再有効化してログイン';

  @override
  String get reactivateAccountCancel => '削除予定を維持';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get deleteAccountSuccess => 'アカウントを無効化しました。30日後に削除されます。';

  @override
  String get logoutSuccess => 'ログアウトしました。';

  @override
  String get conversationLocationPermissionTitle => '位置情報を許可してThe Priestに質問する';

  @override
  String get conversationLocationPermissionDescription =>
      '位置情報を使って、The Priest が現在地に合ったアドバイスをお届けします。質問とその説明はここに保存され、位置情報へのアクセスを許可するまで送信されません。';

  @override
  String get conversationLocationPermissionAction => '位置情報を許可';

  @override
  String get conversationLocationSettingsDescription =>
      'Astaraの位置情報へのアクセスがオフになっています。設定でオンにしてから、こちらに戻って続けてください。質問とその説明は、許可されるまでここに残ります。';

  @override
  String get onboardingLocationTitle => '始める前に';

  @override
  String get onboardingLocationDescription =>
      'リーディングの精度を高めるため、ときどき位置情報をお願いすることがあります。位置情報を第三者に共有・販売することはありません。';

  @override
  String get onboardingLocationAllow => '許可する';

  @override
  String get onboardingLocationSkip => '今はスキップ';

  @override
  String get locationPermissionSettingsTitle => '位置情報へのアクセスをオンにする';

  @override
  String get locationPermissionSettingsDescription =>
      'Astaraの位置情報がオフになっています。現在地をリーディングに反映するため、設定でオンにしてください。';

  @override
  String get locationPermissionSettingsOpenAction => '設定を開く';

  @override
  String get locationPermissionSettingsDismiss => '今はしない';

  @override
  String get notificationPermissionSettingsTitle => '通知をオンにする';

  @override
  String get notificationPermissionSettingsDescription =>
      'Astaraの通知がオフになっています。最新情報を受け取るには、設定でオンにしてください。';

  @override
  String get notificationPermissionSettingsOpenAction => '設定を開く';

  @override
  String get rectificationScreenTitle => '出生時刻の修正';

  @override
  String get rectificationIntroParagraph1 =>
      '正確な出生時刻は、出生チャートとライフマップの精度向上に役立ちます。';

  @override
  String get rectificationIntroParagraph2 =>
      'AIが過去の重要な出来事を照らし合わせ、得られた情報に最も合う出生時刻を推定します。';

  @override
  String get rectificationIntroPromoFirstFree => '初回の出生時刻修正は完全無料です。';

  @override
  String get rectificationIntroStartButton => '始める';

  @override
  String get rectificationScreeningStepLabel => 'ステップ1/2：事前確認';

  @override
  String get rectificationScreeningTitle => '出生時刻はわかりますか？';

  @override
  String get rectificationScreeningSubtitle => 'この情報をもとに、AIが分析の進め方を判断します。';

  @override
  String get rectificationScreeningRangeTitle => 'おおよその時間帯だけわかる';

  @override
  String get rectificationScreeningRangeFromLabel => '開始';

  @override
  String get rectificationScreeningRangeToLabel => '終了';

  @override
  String get rectificationScreeningRangeError => '時間帯の幅は0時間を超え、4時間以内にしてください。';

  @override
  String get rectificationScreeningNoteAdd => 'メモを追加';

  @override
  String get rectificationScreeningNoteHide => 'メモを隠す';

  @override
  String get rectificationScreeningNotePlaceholder =>
      '例：母から、午前11時〜午後1時頃のお昼時に生まれたと聞いています。';

  @override
  String get rectificationScreeningContinueButton => '続ける';

  @override
  String get rectificationQaStepLabel => 'ステップ2/2：情報入力';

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
  String get rectificationQaPriestSubtitle => '出生チャートを分析しています';

  @override
  String get rectificationQaComposerPlaceholder => '回答を入力…';

  @override
  String get rectificationQaWaitingLabel => 'The Priestがチャートを読み解いています';

  @override
  String get rectificationQaQuotaExhausted => '今月の出生時刻修正は利用済みです。来月またご利用ください。';

  @override
  String get rectificationQaUpgradeRequired =>
      'このアカウントの無料の出生時刻修正は利用済みです。再度調整するにはProにアップグレードしてください。';

  @override
  String get rectificationQaResultLabel => '暫定結果';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'アセンダント／ラグナ：$ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => '適用';

  @override
  String get rectificationQaResultSkipButton => 'スキップ';

  @override
  String get rectificationApplySheetTimeLabel => '選択した出生時刻';

  @override
  String get rectificationApplySheetWarning =>
      '選択した時刻は2日以内なら変更できます。その後はチャートがロックされ、調整するには新たに出生時刻の修正が必要になります。';

  @override
  String get rectificationApplySheetWarningHighlight => '2日以内';

  @override
  String get rectificationApplySheetConfirmButton => '確認して適用';

  @override
  String get rectificationApplySheetBackButton => '戻る';

  @override
  String get rectificationApplyToastSuccess =>
      'ライフマップが利用可能になりました！2日以内なら無料で別の候補に変更できます。';

  @override
  String get rectificationSwapCountdownLabel => '変更できる残り時間';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days日';
  }

  @override
  String get rectificationSwapExplanation =>
      'まだ2日間の無料変更期間内です。さらに調整したい場合は、以下から別の候補を選んでください：';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '確信度 $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => '新しい候補を適用';

  @override
  String get rectificationSwapRectifyAgainPrompt => '最初からやり直しますか？';

  @override
  String get rectificationSwapRectifyAgainLink => '出生時刻を再修正';

  @override
  String get currentSubscriptionTitle => 'ご利用中のプラン';

  @override
  String get currentSubscriptionSubtitle => 'プランの管理と含まれる機能の確認';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro月額';

  @override
  String get currentSubscriptionPlanYearly => 'Pro年額';

  @override
  String get currentSubscriptionStatusActive => '有効';

  @override
  String get currentSubscriptionStatusGracePeriod => '支払い猶予期間';

  @override
  String get currentSubscriptionStatusBillingRetry => '決済の再試行中';

  @override
  String get currentSubscriptionStatusExpired => '有効期限切れ';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return '次回更新日：$date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return '有効期限：$date';
  }

  @override
  String get currentSubscriptionPerMonth => '／月';

  @override
  String get currentSubscriptionPerYear => '／年';

  @override
  String get currentSubscriptionThanks =>
      'Proのすべての機能を利用できます。Astaraをご利用いただきありがとうございます。';

  @override
  String get currentSubscriptionIncludedFeatures => 'PROに含まれる機能';

  @override
  String get currentSubscriptionPurchased =>
      'Proをご利用中です。すべてのプレミアム機能が有効になっています。';

  @override
  String get vedicProUnlimitedAudioReadings => 'ジョーティシーの音声リーディングが無制限';

  @override
  String get vedicProDeepBirthChartInsights => '出生チャートの詳しいリーディング';

  @override
  String get vedicProPriorityAstrologerSupport => '占星術師による優先サポートとアドバイス';

  @override
  String get vedicProAdFreeEnvironment => '広告なし';

  @override
  String get vedicProEncryptedJournalBackup => '暗号化されたオフライン日記のバックアップと同期';

  @override
  String get journalSignInToReset => 'ログインしてリセット';

  @override
  String get journalResetSuccessTitle => 'PINをリセットしました';

  @override
  String get journalResetSuccessDescription => '新しいPINを設定しました。このPINで日記を開けます。';

  @override
  String get journalResetSuccessSettingsDescription =>
      '日記のPINを更新しました。次に日記を開くときは、新しいPINを入力してください。';

  @override
  String get journalBackToSettings => '設定に戻る';

  @override
  String get userNotAuthenticated => 'ログインしていません';

  @override
  String get commonSendFailedRetry => '送信できませんでした。もう一度お試しください';

  @override
  String get commonSending => '送信中';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
      one: '1時間',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days$hours';
  }

  @override
  String get recoverCosmicAccessTitle => '購入した機能を復元';

  @override
  String get recoverCosmicAccessDescription =>
      'このApp Storeアカウントや以前の端末でProを購入済みですか？下のボタンから、購入を確認して復元できます。';

  @override
  String get synastryWindowOneYear => '今後1年間';

  @override
  String get synastryWindowThreeYears => '前後3年間';

  @override
  String get synastryWindowSevenYears => '今後7年間';

  @override
  String get synastryEmptyProfiles => '相手を追加して、二人の相性を見てみましょう。';

  @override
  String get synastryAddProfile => '相手を追加';

  @override
  String get synastryIntentLabel => '関係の目的';

  @override
  String get synastryIntentLove => '恋愛';

  @override
  String get synastryIntentFriendship => '友情';

  @override
  String get synastryIntentPartnership => 'パートナーシップ';

  @override
  String get synastrySubmit => '相性を見る';

  @override
  String synastryRemaining(int count) {
    return '残りのリーディング：$count回';
  }

  @override
  String get synastryScreenTitle => 'チャートで見る相性';

  @override
  String get synastryScreenSubtitle =>
      'クンドリー・ミランの原則に基づいて二人の出生チャートを比較し、相性の傾向を探ります。';

  @override
  String get synastryOwnChartLabel => 'あなたのチャート';

  @override
  String get synastryPartnerChartLabel => '相手のチャート';

  @override
  String get synastryAddChartAction => '追加';

  @override
  String get synastryFeatureCompatibilityPoints => '相性のポイント';

  @override
  String get synastryFeaturePlanetaryConjunctions => '天体のコンジャンクション';

  @override
  String get synastryFeatureKarmicBonding => '精神的・カルマ的なつながりの指標';

  @override
  String get synastryFeatureSealedRemedies => 'The Priestから封書で届く占星術の改善策';

  @override
  String get synastryHistoryTitle => 'これまで相性を見た相手';

  @override
  String synastryProfileCapFree(int count) {
    return '無料プランのプロフィール上限（$count人）に達しました。';
  }

  @override
  String get synastryProfileCapUpgrade => 'Proにアップグレード';

  @override
  String synastryProfileCapPro(int count) {
    return 'Proプランのプロフィール上限（$count人）に達しました。';
  }

  @override
  String get synastryReadingPendingLabel => '読み込み中';

  @override
  String get synastryBirthDateHint => '日 / 月 / 年';

  @override
  String get synastryBirthTimeHint => '時 : 分';

  @override
  String get synastryWindowLabel => 'リーディングの対象期間';

  @override
  String get synastrySheetTitle => '新しい相手を追加';

  @override
  String get synastrySheetSubtitle => 'アシュタクータの相性を正確に計算するため、出生情報を正しく入力してください。';

  @override
  String get synastryBirthDateLabel => '生年月日';

  @override
  String get synastryBirthTimeLabel => '出生時刻';

  @override
  String get synastrySaveProfile => '相手を保存';

  @override
  String get synastryPendingTitle => '相性を分析しています…';

  @override
  String get synastryPendingSubtitle =>
      'The Priestが情報を読み解き、関連付けながら、二人のためのリーディングを準備しています。数分かかる場合があります。';

  @override
  String get synastryPendingPreparationTitle => '情報を集めています';

  @override
  String get synastryPendingPreparationDescription => '相性のデータを比較しています';

  @override
  String get synastryPendingPreparationDescription2 => '二人の情報を整理しています';

  @override
  String get synastryPendingPreparationDescription3 => '二人のチャートを照らし合わせています';

  @override
  String get synastryPendingPreparationDescription4 => 'リーディングのデータを準備しています';

  @override
  String get synastryPendingNarrativeTitle => '相性を読み解いています';

  @override
  String get synastryPendingNarrativeDescription => 'リーディングの要素を関連付けています';

  @override
  String get synastryPendingNarrativeDescription2 => '二人のつながりを探っています';

  @override
  String get synastryPendingNarrativeDescription3 => '共通点と違いを確認しています';

  @override
  String get synastryPendingNarrativeDescription4 => '二人の関わり方を考えています';

  @override
  String get synastryPendingFinalizationTitle => '仕上げています';

  @override
  String get synastryPendingFinalizationDescription => '結果は通知に保存されます';

  @override
  String get synastryPendingLeaveHint => 'このページを離れて、後から戻ることもできます。';

  @override
  String get welcomeToPro => 'Astara Proへようこそ';

  @override
  String get synastryViewLabel => 'シナストリーを見る';

  @override
  String get lifeAspectUnlockReadingButton => 'リーディングの全文を読む';

  @override
  String get synastryLockedUnlockButton => '手紙の全文を読む';

  @override
  String get synastryLettersScreenTitle => '手紙';

  @override
  String get synastryLettersEmpty => '相性の手紙はまだありません。シナストリーで相性を見てみましょう。';

  @override
  String get synastryLettersErrorTitle => '手紙を読み込めませんでした。';

  @override
  String get synastryLettersErrorDescription => '接続を確認して、もう一度お試しください。';

  @override
  String get synastryLettersRetry => 'もう一度試す';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return '相性の手紙 — $nameさんとの$intent';
  }

  @override
  String get synastryLetterStateSealed => '未開封';

  @override
  String get synastryLetterStateOpened => '開封済み';

  @override
  String get synastryLetterStateLocked =>
      'プランの有効期限が切れました。対象プランを更新または再契約すると、この手紙を読めます。';

  @override
  String get synastryResultScreenTitle => 'シナストリーの結果';

  @override
  String get synastryResultSealedTitle => 'タップしてリーディングを開く';

  @override
  String get synastryResultSealedSubtitle => '星が示す二人のつながりを見てみましょう。';

  @override
  String get synastryResultOpenErrorTitle => 'この手紙を開けませんでした。';

  @override
  String get synastryReadingScreenTitle => '封書の相性リーディング';

  @override
  String get synastryReadingTabOverview => '概要';

  @override
  String get synastryReadingTabScore => '相性スコア';

  @override
  String get synastryReadingHighlightsHeading => 'リーディングの要点';

  @override
  String get synastryReadingKootaHeading => 'アシュタクータの詳細（8つのクータ）';

  @override
  String get synastryReadingLockedTitle => 'この手紙はロックされています';

  @override
  String get synastryReadingLockedDescription =>
      'この相性の手紙をもう一度読むには、対象のプランを更新するか、再び有効にしてください。';

  @override
  String get synastryReadingTightConjunctionsHeading => '度数の近いコンジャンクション';

  @override
  String get synastryReadingOverviewLabel => '占星術によるシナストリーの概要';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'あなたのアセンダントは$signA\n$partnerNameさんのアセンダントは$signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return '$partnerNameさんとのアセンダントの支配星の関係：$relationship';
  }

  @override
  String get synastryLordRelationshipSame => '同じ支配星';

  @override
  String get synastryLordRelationshipFriend => '友好関係の支配星';

  @override
  String get synastryLordRelationshipEnemy => '敵対関係の支配星';

  @override
  String get synastryLordRelationshipNeutral => '中立関係の支配星';

  @override
  String get synastryReadingLagnaSameSign => 'アセンダントが同じ星座';

  @override
  String get synastryReadingLunarMansionsHeading => '月宿の流れ';

  @override
  String get synastryDashaTagSupportive => '良好';

  @override
  String get synastryDashaTagNeutral => '中立';

  @override
  String get synastryDashaTagCaution => '注意';

  @override
  String get synastryDashaJourneyThisYear => '今年の二人の関係の流れ';

  @override
  String get synastryDashaLevelMajor => '主要';

  @override
  String get synastryDashaLevelSub => '副';

  @override
  String get synastryDashaLevelSubSub => '小';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の出来事',
      one: '1件の出来事',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => '非常に強い影響';

  @override
  String get synastryConjunctionStrengthStrong => '強い引力';

  @override
  String get synastryConjunctionStrengthModerate => '穏やかで持続的な影響';

  @override
  String get synastrySubmissionSuccess => 'プロフィールを作成しました';

  @override
  String get synastryKootaSocialArchetype => '社会的なタイプ';

  @override
  String get synastryKootaMutualAttractionType => '互いの引かれ方のタイプ';

  @override
  String get synastryKootaLunarFortuneCycle => '月の運気の周期';

  @override
  String get synastryKootaInstinctiveCompatibilityType => '本能的な相性のタイプ';

  @override
  String get synastryKootaMentalRapport => '心の通じ合い';

  @override
  String get synastryKootaTemperamentGroup => '気質のグループ';

  @override
  String get synastryKootaMoonSignHarmony => '月星座の調和';

  @override
  String get synastryKootaElementalChannel => 'エネルギーの経路';

  @override
  String get synastryKootaUnknown => '相性の要素';

  @override
  String get contentReadingLoadFailedTitle => 'リーディングを読み込めませんでした';

  @override
  String get contentReadingLoadFailedDescription => '問題が発生しました。もう一度お試しください。';

  @override
  String get tryAgain => 'もう一度試す';

  @override
  String get calendarPersonalPhases => 'あなたの運気の段階';

  @override
  String get calendarPersonalIntervals => '元の個人向け期間';

  @override
  String get calendarMuhurtaWindows => '目的別の時間帯';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count件の時間帯を引用から省略しました。';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count件の期間を引用から省略しました。';
  }

  @override
  String get onboardingUnknownTimeWarningTitle => '出生時刻を入力せずに続けますか？';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'このまま続行できます。後で「サイクル」で出生時刻を調べて適用すると、ライフマップが利用できます。';

  @override
  String get onboardingUnknownTimeAgree => '同意する';

  @override
  String get onboardingChooseLanguage => '言語を選択してください';

  @override
  String get chartFindBirthTimeAction => '出生時刻を調べる';

  @override
  String get nakshatraAshwini => 'Ashwini (癒やし & 再生)';

  @override
  String get nakshatraBharani => 'Bharani (受容 & 変容)';

  @override
  String get nakshatraKrittika => 'Krittika (切断 & 浄化)';

  @override
  String get nakshatraRohini => 'Rohini (成長 & 豊穣)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (探求 & 発見)';

  @override
  String get nakshatraArdra => 'Ardra (嵐 & 変容)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (再生 & 回帰)';

  @override
  String get nakshatraPushya => 'Pushya (滋養 & 成長)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (抱擁 & 結びつき)';

  @override
  String get nakshatraMagha => 'Magha (王権 & 祖先)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (喜び & 創造性)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (協力関係 & 献身)';

  @override
  String get nakshatraHasta => 'Hasta (技能 & 職人技)';

  @override
  String get nakshatraChitra => 'Chitra (美 & 輝き)';

  @override
  String get nakshatraSwati => 'Swati (自立 & 自由)';

  @override
  String get nakshatraVishakha => 'Vishakha (大志 & 達成)';

  @override
  String get nakshatraAnuradha => 'Anuradha (友情 & 献身)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (統率力 & 権威)';

  @override
  String get nakshatraMula => 'Mula (根 & 起源)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (決意 & 勝利)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (忍耐 & 凱旋)';

  @override
  String get nakshatraShravana => 'Shravana (傾聴 & 学び)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (富 & リズム)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (癒やし & 神秘)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (深さ & 叡智)';

  @override
  String get nakshatraRevati => 'Revati (繁栄 & 保護)';

  @override
  String get adsMeasurementTitle => '広告の計測';

  @override
  String get adsMeasurementDescription =>
      '広告の効果を測るため、Astara がインストール、トライアル、購入のイベントを Google、Meta、TikTok と共有することを許可しますか。この設定はアプリの利用に影響せず、プロフィールで変更できます。';

  @override
  String get adsMeasurementAllow => '計測を許可';

  @override
  String get adsMeasurementDecline => '許可しない';
}
