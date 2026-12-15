// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeViewPaywall => 'عرض الاشتراك';

  @override
  String homeGreeting(String name) {
    return 'مرحبًا، $name!';
  }

  @override
  String get homeGreetingFallback => 'مرحبًا!';

  @override
  String get homeUpcomingPlay => 'تشغيل';

  @override
  String get homeUpcomingTitle => 'حدث قادم';

  @override
  String get homeChatWithPriest => 'تحدث مع The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'لا توجد عبورات رئيسية خلال الأشهر الثلاثة المقبلة.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'تعذّر تحميل عبوراتك المقبلة. حاول مجددًا.';

  @override
  String get homeTransitOrbitLabel => 'الجدول الزمني للعبور';

  @override
  String get homeTransitOrbitToday => 'الآن';

  @override
  String get homeTransitOrbitTimingPast => 'سابق';

  @override
  String get homeTransitOrbitTimingOngoing => 'جارٍ';

  @override
  String get homeTransitOrbitTimingFuture => 'قادم';

  @override
  String get homeTransitOrbitViewDetail => 'عرض التفاصيل';

  @override
  String get homeTransitOrbitAsk => 'اسأل عن هذا العبور';

  @override
  String homeTransitHouseLabel(int house) {
    return 'البيت $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'الدخول';

  @override
  String get homeTransitMilestoneExact => 'الدقة التامة';

  @override
  String get homeTransitMilestoneExit => 'الخروج';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'الخريطة الفيدية',
      'other': 'خريطة التنجيم النجمي',
    });
    return 'ارتباط الخريطة · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'اتصال فلكي',
      'ingress': 'دخول إلى البرج',
      'event': 'حدث فلكي',
      'other': '$source',
    });
    return '$planet في $sign، ويرتبط بالبيت $house عبر $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'ماهاداشا',
      'antar': 'أنترداشا',
      'praty': 'براتيانترداشا',
      'other': 'فترة',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'فترة',
      'antar': 'فترة فرعية',
      'praty': 'فترة صغرى',
      'other': 'فترة',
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
      other: 'يحكم البيوت $houses',
      one: 'يحكم البيت $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'الموضع عند الميلاد: البيت $house';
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
      'direct': 'مباشر',
      'indirect': 'غير مباشر',
      'other': 'بالخريطة',
    });
    return 'ارتباط $_temp0 عبر $lord ($tier) أثناء مرور $planet في $sign، البيت $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'البيت $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'الفترة';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'ما أهمية هذا لك؟';

  @override
  String get copy => 'نسخ';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نشط خلال $count يوم مقبل',
      many: 'نشط خلال $count يومًا مقبلًا',
      few: 'نشط خلال $count أيام مقبلة',
      two: 'نشط خلال اليومين المقبلين',
      one: 'نشط خلال اليوم المقبل',
      zero: 'غير نشط خلال الأيام المقبلة',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'نشط في $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'اسأل The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet في $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return 'انتقل $planet من $fromSign إلى $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return 'دخل $planet إلى $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return 'بدأ $planet حركة تراجعية في $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return 'استأنف $planet حركته المباشرة في $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return 'يوجد $planet في $sign ويمر بمرحلة جديدة من العبور.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return 'يوجد $planet حاليًا في $sign، فتظهر موضوعات $focus في سياق هذا البرج.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return 'انتقل $planet من $fromPosition إلى $toPosition، مما يشير إلى انتقال العبور من سياق إلى آخر.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return 'يمر $planet الآن في $nakshatra. ويضيف هذا الموضع بُعدًا آخر إلى كيفية ظهور موضوعات $focus.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return 'يحكم $ruler ناكشاترا $nakshatra، فيضيف تأثيره بُعدًا آخر إلى عبور $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return 'يوجد $planet في بادا $division من $nakshatra، مما يحدد بصورة أدق كيفية ظهور هذا التأثير داخل الناكشاترا.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return 'انتقل $planet من ناكشاترا $fromNakshatra إلى $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return 'دخل $planet ناكشاترا $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return 'انتقل $planet من $fromNakshatra إلى $toNakshatra في $sign. ويبقى العبور في البرج نفسه، بينما تتخذ موضوعات $focus طابع $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return 'يوجد $planet الآن في $toNakshatra داخل $sign، فتظهر موضوعات $focus بطابع هذه الناكشاترا.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return 'يحكم $ruler ناكشاترا $toNakshatra، فيضيف تأثيره بُعدًا آخر إلى كيفية ظهور هذا العبور.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return 'يوجد $planet الآن في بادا $pada من $toNakshatra، مما يحدد تأثير هذه الناكشاترا بصورة أدق.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return 'انتقل $planet من بادا $fromPada إلى بادا $toPada من $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return 'دخل $planet بادا $toPada من $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return 'غيّر $planet البادا داخل $nakshatra.';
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
    return 'انتقل $planet من بادا $fromPada إلى بادا $toPada من $nakshatra في $sign. إنه تغيّر أدق داخل الناكشاترا نفسها، يغيّر كيفية ظهور موضوعات $focus.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return 'يوجد $planet الآن في بادا جديدة من $nakshatra في $sign. ويحدد هذا الموضع كيفية ظهور موضوعات $focus دون تغيير الناكشاترا.';
  }

  @override
  String get transitDetailEventGuidance =>
      'اتخذ هذا التغيّر فرصة للتأمل في الموضوعات التي يبرزها هذا الكوكب.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return 'يُلقي $aspecting في $aspectingSign نظره «دريشتي» للبيت $house على $aspected في $aspectedSign. ويربط هذا النظر موضوعات $aspecting مباشرة بموضوعات $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'نشط خلال $count س مقبلة';
  }

  @override
  String get transitDetailClose => 'إغلاق تفاصيل العبور';

  @override
  String get transitDetailWesternNorthNode => 'العقدة الشمالية';

  @override
  String get transitDetailWesternSouthNode => 'العقدة الجنوبية';

  @override
  String get transitDetailFocusSun => 'الغاية والحيوية والتعبير عن الذات';

  @override
  String get transitDetailFocusMoon => 'المشاعر والأمان وطريقة استجابتك';

  @override
  String get transitDetailFocusMercury =>
      'التفكير والتواصل وطريقة معالجة المعلومات';

  @override
  String get transitDetailFocusVenus => 'العلاقات والانسجام وما تقدّره';

  @override
  String get transitDetailFocusMars => 'الدافع والعمل وطريقة استخدام طاقتك';

  @override
  String get transitDetailFocusJupiter => 'النمو والمعتقدات والبحث عن المعنى';

  @override
  String get transitDetailFocusSaturn =>
      'المسؤولية والحدود وما يحتاج إلى بناء متأنٍ';

  @override
  String get transitDetailFocusRahu =>
      'الطموح والانتباه والتجارب التي تنجذب إليها';

  @override
  String get transitDetailFocusKetu => 'التخلّي وعدم التعلّق وما أصبح مألوفًا';

  @override
  String get transitDetailFocusUranus =>
      'التغيير والحرية والحاجة إلى نهج مختلف';

  @override
  String get transitDetailFocusNeptune => 'الحدس والمثل العليا وما لم يتضح بعد';

  @override
  String get transitDetailFocusPluto => 'التحوّل والقوة والتغيير العميق';

  @override
  String get transitDetailFocusUnknown => 'الموضوعات التي يبرزها هذا الكوكب';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return 'يواصل $planet مروره في $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return 'دخل $planet إلى $sign، واضعًا موضوعات $focus في سياق جديد.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return 'دخل $planet إلى $sign، فاتحًا سياقًا جديدًا لموضوعات $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return 'بدأ $planet حركة تراجعية في $sign، مما يعيد موضوعات $focus إلى مراجعة أدق.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return 'بدأ $planet حركة تراجعية في $sign، فتعود موضوعات $focus إلى الواجهة لمراجعتها بعناية.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return 'استأنف $planet حركته المباشرة في $sign، معلنًا مرحلة جديدة لموضوعات $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return 'استأنف $planet حركته المباشرة في $sign، فانتقلت موضوعات $focus إلى مرحلة جديدة.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return 'لا يزال $planet يمر في $sign. وتبقى موضوعات $focus في سياق البرج نفسه، مع تغيّر ما يبرزه العبور.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'هل هناك أمر في هذا الموضوع يستحق مراجعة أكثر عناية الآن؟';

  @override
  String get transitDetailEventGuidanceDirect =>
      'هل هناك أمر في هذا الموضوع تشعر أنه بات جاهزًا للمضي قدمًا؟';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'هل تلاحظ تغيّرًا طفيفًا ضمن الموضوع العام نفسه؟';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'لاحظ كيف يتغيّر التركيز مع انتقال الكوكب إلى ناكشاترا جديدة.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'أي تفصيل صغير في هذا الموضوع يستحق مزيدًا من الانتباه؟';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'لاحظ كيف قد تظهر موضوعات $focus بصورة مختلفة خلال هذه المرحلة.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يمتد تأثير $aspecting في $aspectingSign نحو $aspected في $aspectedSign. فتلتقي موضوعات النمو والمعتقد والمعنى التي يحملها $aspecting بالمشاعر والاستجابات الداخلية التي يمثلها $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يُلقي $aspecting في $aspectingSign نظره التاسع «دريشتي» على $aspected في $aspectedSign. فتتجه موضوعات النمو والمعتقد والمعنى التي يحملها $aspecting نحو المشاعر والاستجابات الداخلية التي يمثلها $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'تتفاعل موضوعات $castingFocus مع موضوعات $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'هل تساعدك رؤية أوسع على فهم مشاعرك بوضوح أكبر؟';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يجمع $aspecting في $aspectingSign و$aspected في $aspectedSign تأثيريهما. ويجعل هذا الاتصال موضوعات الكوكبين أكثر بروزًا في الوقت نفسه.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يشكّل $aspecting في $aspectingSign و$aspected في $aspectedSign اتصالًا داعمًا. وتميل موضوعات الكوكبين إلى التعاون وإتاحة مجال لتقدّم بنّاء.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يشكّل $aspecting في $aspectingSign و$aspected في $aspectedSign اتصالًا أكثر توترًا. وتبرز الاختلافات بين موضوعاتهما، وقد تتطلب استجابة أكثر فاعلية.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يشكّل $aspecting في $aspectingSign و$aspected في $aspectedSign اتصالًا منسجمًا. وتميل موضوعات الكوكبين إلى دعم بعضها بصورة طبيعية.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يضع $aspecting في $aspectingSign و$aspected في $aspectedSign تأثيرين متقابلين. ويبرز هذا الاتصال الحاجة إلى رؤية الطرفين بوضوح وإيجاد توازن بين موضوعاتهما.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يشكّل $aspecting في $aspectingSign و$aspected في $aspectedSign اتصالًا يصعب انسجامه. وقد تحتاج موضوعات الكوكبين إلى تعديل لتعمل معًا بصورة أفضل.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'يرتبط $aspecting في $aspectingSign بـ$aspected في $aspectedSign. ويُبرز هذا الاتصال موضوعات الكوكبين في الوقت نفسه.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'مع امتداد تأثير $aspecting نحو $aspected، أي موضوع يبدو الأبرز الآن؟';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'مع بروز موضوعات $aspecting و$aspected معًا، ما الذي يستحق مزيدًا من انتباهك؟';
  }

  @override
  String get transitDetailReadingLabel => 'معنى هذا العبور';

  @override
  String get transitDetailGuidanceLabel => 'اقتراح بسيط';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'نشط خلال $count د مقبلة';
  }

  @override
  String get homeTransitTimingEnded => 'انتهى للتو';

  @override
  String get astrologyPlanetSun => 'الشمس';

  @override
  String get astrologyPlanetMoon => 'القمر';

  @override
  String get astrologyPlanetMercury => 'عطارد';

  @override
  String get astrologyPlanetVenus => 'الزهرة';

  @override
  String get astrologyPlanetMars => 'المريخ';

  @override
  String get astrologyPlanetJupiter => 'المشتري';

  @override
  String get astrologyPlanetSaturn => 'زحل';

  @override
  String get astrologyPlanetRahu => 'راهو';

  @override
  String get astrologyPlanetKetu => 'كيتو';

  @override
  String get astrologyPlanetUranus => 'أورانوس';

  @override
  String get astrologyPlanetNeptune => 'نبتون';

  @override
  String get astrologyPlanetPluto => 'بلوتو';

  @override
  String get astrologyPlanetUnknown => 'جرم سماوي';

  @override
  String get vedicZodiacSignMesha => 'ميشا';

  @override
  String get vedicZodiacSignVrishabha => 'فريشابها';

  @override
  String get vedicZodiacSignMithuna => 'ميثونا';

  @override
  String get vedicZodiacSignKarka => 'كاركا';

  @override
  String get vedicZodiacSignSimha => 'سيمها';

  @override
  String get vedicZodiacSignKanya => 'كانيا';

  @override
  String get vedicZodiacSignTula => 'تولا';

  @override
  String get vedicZodiacSignVrishchika => 'فريششيكا';

  @override
  String get vedicZodiacSignDhanu => 'دهانو';

  @override
  String get vedicZodiacSignMakara => 'ماكارا';

  @override
  String get vedicZodiacSignKumbha => 'كومبها';

  @override
  String get vedicZodiacSignMeena => 'مينا';

  @override
  String get vedicZodiacSignUnknown => 'الراشي';

  @override
  String get purvaBhadrapadaNakshatra => 'Purva Bhadrapada (الشدة & التحول)';

  @override
  String get zodiacSignAries => 'الحمل';

  @override
  String get zodiacSignTaurus => 'الثور';

  @override
  String get zodiacSignGemini => 'الجوزاء';

  @override
  String get zodiacSignCancer => 'السرطان';

  @override
  String get zodiacSignLeo => 'الأسد';

  @override
  String get zodiacSignVirgo => 'العذراء';

  @override
  String get zodiacSignLibra => 'الميزان';

  @override
  String get zodiacSignScorpio => 'العقرب';

  @override
  String get zodiacSignSagittarius => 'القوس';

  @override
  String get zodiacSignCapricorn => 'الجدي';

  @override
  String get zodiacSignAquarius => 'الدلو';

  @override
  String get zodiacSignPisces => 'الحوت';

  @override
  String get zodiacSignUnknown => 'البرج';

  @override
  String get homeRectificationCtaTitle => 'تصحيح وقت الميلاد';

  @override
  String get homeRectificationCtaSubtitle => 'حدّث وقت ميلادك';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'لا تتبقى محاولات تصحيح هذا الشهر';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'استخدمت محاولة تصحيح وقت الميلاد لهذا الشهر. يمكنك تحسين وقت ميلادك مجددًا في $time يوم $date.';
  }

  @override
  String get notificationScreenTitle => 'رد مختوم';

  @override
  String get notificationScreenEmpty => 'لا توجد ردود مختومة بعد';

  @override
  String get notificationNew => 'جديد';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count د';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count س';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count يوم';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count أسبوع';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count شهر';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count سنة';
  }

  @override
  String get notificationDetailBannerLabel => 'تفاصيل الإشعار';

  @override
  String get notificationDetailClose => 'إغلاق';

  @override
  String routeNotFound(String route) {
    return 'غير موجود: $route';
  }

  @override
  String get lifeMap => 'خريطة الحياة';

  @override
  String lifeMapHouseNumber(int number) {
    return 'البيت $number';
  }

  @override
  String get chartLifeCyclesTitle => 'دورات الحياة';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'ماهاداشا',
      'antar': 'أنترداشا',
      'other': 'براتيانترداشا',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'فترة',
      'antar': 'فترة فرعية',
      'other': 'فترة صغرى',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'لا تتوفر بيانات لدورات الحياة بعد.';

  @override
  String get chartCycleLevelUnavailable =>
      'لا تتوفر بيانات لهذا المستوى من الدورة.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$level $planet';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'المتبقي: $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'تبدأ بعد $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
      zero: '0 سنوات',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
      zero: '0 أشهر',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 أيام',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'اسأل The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'اسأل عن دورة الحياة هذه واحصل على إرشاد من The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'ماهاداشا',
      'antar': 'أنترداشا',
      'other': 'براتيانترداشا',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'فترة',
      'antar': 'فترة فرعية',
      'other': 'فترة صغرى',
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
      'vedic': '$level $planet',
      'other': '$level $planet',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return 'كيف تؤثر فيّ $period خلال $dateRange؟';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'كيف تؤثر فيّ $period خلال $dateRange ضمن $majorPeriod؟';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'كيف تؤثر فيّ $period خلال $dateRange ضمن $subPeriod، داخل $majorPeriod؟';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count يوم',
      many: 'بقي $count يومًا',
      few: 'بقي $count أيام',
      two: 'بقي يومان',
      one: 'بقي يوم واحد',
      zero: 'لم تتبقَّ أيام',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبدأ بعد $count يوم',
      many: 'تبدأ بعد $count يومًا',
      few: 'تبدأ بعد $count أيام',
      two: 'تبدأ بعد يومين',
      one: 'تبدأ بعد يوم واحد',
      zero: 'تبدأ اليوم',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'انتهت';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'انقضى $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'المتبقي $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 بيتًا';

  @override
  String get chartLifeMapPlanetsTab => '9 كواكب';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'الناكشاترا: $name (بادا $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'المنزلة القمرية: $name (الربع $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'لا تتوفر مواضع الكواكب بعد.';

  @override
  String get lifeMapChartEmpty => 'لا تتوفر تفاصيل الخريطة بعد.';

  @override
  String get lifeMapChartFailure => 'تعذّر تحميل تفاصيل خريطتك.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure => 'تعذّر تحميل هذا الشرح. حاول مجددًا.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'بيتك الأول',
      '2': 'بيتك الثاني',
      '3': 'بيتك الثالث',
      '4': 'بيتك الرابع',
      '5': 'بيتك الخامس',
      '6': 'بيتك السادس',
      '7': 'بيتك السابع',
      '8': 'بيتك الثامن',
      '9': 'بيتك التاسع',
      '10': 'بيتك العاشر',
      '11': 'بيتك الحادي عشر',
      '12': 'بيتك الثاني عشر',
      'other': 'بيتك',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'البرج';

  @override
  String get houseDetailPlanets => 'الكواكب في هذا البيت';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'اسأل عن $house في خريطتك واحصل على إرشاد من The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'الهوية · المظهر · مسار الحياة',
      '2': 'القيم · الموارد · الأمان',
      '3': 'التواصل · التعلّم · الروابط',
      '4': 'الجذور · المنزل · الانتماء',
      '5': 'الإبداع · الرومانسية · الفرح',
      '6': 'الروتين · العمل · العافية',
      '7': 'الشراكات · التعاون · الالتزام',
      '8': 'التحوّل · الحميمية · الموارد المشتركة',
      '9': 'المعتقدات · الاستكشاف · التعليم العالي',
      '10': 'الاتجاه · المهنة · المسؤولية',
      '11': 'الصداقات · المجتمع · الطموحات',
      '12': 'الحياة الداخلية · العزلة · التخلّي',
      'other': 'خريطة ميلادك الشخصية',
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
      'populated': 'وفيه الكواكب $planets',
      'empty': 'دون كواكب فيه',
      'other': 'مع عدم توفر بيانات الكواكب',
    });
    return 'ماذا يُبرز $house في $sign، $_temp0، في خريطة ميلادي؟';
  }

  @override
  String get houseDetailPlanetsEmpty => 'لا توجد كواكب في هذا البيت.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'لا تتوفر بيانات كواكب هذا البيت بعد.';

  @override
  String get houseDetailUnknownHouse => 'تفاصيل البيت';

  @override
  String get houseDetailDirect => 'حركة مباشرة';

  @override
  String get houseDetailRetrograde => 'حركة تراجعية';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'الهوية وكيف تواجه العالم',
      '2': 'القيم والموارد التي تبنيها',
      '3': 'التواصل والروابط اليومية',
      '4': 'الجذور وموطنك الداخلي',
      '5': 'الإبداع وما يجلب لك الفرح',
      '6': 'إيقاع يومك والعناية بنفسك',
      '7': 'الشراكات والتواصل العميق',
      '8': 'التحوّل وما وراء الظاهر',
      '9': 'المعتقدات وتوسيع آفاقك',
      '10': 'الاتجاه ومكانتك في العالم',
      '11': 'المجتمع وآمال المستقبل',
      '12': 'الحياة الداخلية والتخلّي',
      'other': 'نظرة أقرب إلى خريطة ميلادك',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'يتناول البيت الأول الهوية والحضور وطريقتك في البدء. ويدعوك إلى ملاحظة كيف تعبّر عن نفسك وتخوض تجارب جديدة.',
      '2':
          'يتعلق البيت الثاني بالموارد الشخصية والقيم والشعور بالأمان. ويتيح التأمل فيما تبنيه وتحافظ عليه وتراه جديرًا بالاهتمام.',
      '3':
          'يرتبط البيت الثالث بالتعلّم والتواصل والروابط القريبة. ويلفت الانتباه إلى طريقة تبادل الأفكار والتعبير عن نفسك يوميًا.',
      '4':
          'يتعلق البيت الرابع بالمنزل والجذور والأسس العاطفية. ويدعوك إلى التأمل في الانتماء والمساحة الخاصة التي تشعر فيها بالدعم.',
      '5':
          'يتناول البيت الخامس الإبداع والمودة والمتعة. ويتيح فهم طريقتك في التعبير عن نفسك والمرح والتواصل مع ما يحمل لك معنى.',
      '6':
          'يتعلق البيت السادس بالروتين اليومي والعمل والرعاية. ويدعوك إلى ملاحظة كيف تدعم العادات الصغيرة عافيتك ومسؤولياتك.',
      '7':
          'يتناول البيت السابع الشراكات الوثيقة والتعاون. ويلفت الانتباه إلى تعاملك مع الآخرين واتفاقاتك وموازنتك بين الاحتياجات المختلفة.',
      '8':
          'يتعلق البيت الثامن بالتغيير العميق والموارد المشتركة والأمور الخفية. ويتيح التأمل في الثقة والحميمية والنمو عبر التحوّلات.',
      '9':
          'يتناول البيت التاسع المعتقدات والتعليم العالي والآفاق الأوسع. ويدعوك إلى النظر في أثر التجارب على رؤيتك وشعورك بالمعنى.',
      '10':
          'يتعلق البيت العاشر بالاتجاه والمسؤولية والحياة العامة. ويتيح فهم ما تقدّمه والمسار الذي تختار تطويره مع الوقت.',
      '11':
          'يتناول البيت الحادي عشر الصداقات والمجتمع والطموحات المشتركة. ويدعوك إلى التأمل في الأشخاص والآمال التي تربطك بعالم أوسع.',
      '12':
          'يتعلق البيت الثاني عشر بالعزلة والحياة الداخلية والتخلّي. ويتيح مساحة هادئة للتأمل في الراحة والمشاعر العالقة والأنماط الكامنة تحت الوعي.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'يحمل هذا البرج موضوعات المبادرة والشجاعة والتعبير المباشر. ويدعوك في هذا البيت إلى التأمل في بداياتك وتحركك نحو ما يهمك.',
      'taurus':
          'يحمل هذا البرج موضوعات الثبات والصبر والقيم الملموسة. ويدعوك في هذا البيت إلى التأمل فيما يمنحك الاستقرار.',
      'gemini':
          'يحمل هذا البرج موضوعات الفضول والتبادل والمرونة. ويدعوك في هذا البيت إلى التأمل في الأفكار والحوارات التي تستكشفها.',
      'cancer':
          'يحمل هذا البرج موضوعات الرعاية والانتماء والذاكرة العاطفية. ويدعوك في هذا البيت إلى التأمل في كيفية بناء الأمان والروابط.',
      'leo':
          'يحمل هذا البرج موضوعات الإبداع والدفء والتعبير عن الذات. ويدعوك في هذا البيت إلى التأمل فيما تشاركه بثقة وصدق.',
      'virgo':
          'يحمل هذا البرج موضوعات التمييز والرعاية العملية والتحسين. ويدعوك في هذا البيت إلى التأمل في التفاصيل والعادات التي تدعمك.',
      'libra':
          'يحمل هذا البرج موضوعات التوازن والتعاون والإنصاف. ويدعوك في هذا البيت إلى التأمل في إتاحة المجال لوجهات نظر مختلفة.',
      'scorpio':
          'يحمل هذا البرج موضوعات العمق والثقة والتحوّل. ويدعوك في هذا البيت إلى التأمل فيما أنت مستعد لفهمه بصدق أكبر.',
      'sagittarius':
          'يحمل هذا البرج موضوعات الاستكشاف والمعتقد والرؤية الأوسع. ويدعوك في هذا البيت إلى التأمل فيما يساعدك على تجاوز الحدود المألوفة.',
      'capricorn':
          'يحمل هذا البرج موضوعات المسؤولية والتنظيم والنمو المتأني. ويدعوك في هذا البيت إلى التأمل في بناء أسس دائمة مع مراعاة احتياجاتك.',
      'aquarius':
          'يحمل هذا البرج موضوعات الاستقلال والمجتمع والرؤى الجديدة. ويدعوك في هذا البيت إلى التأمل في صلة تفردك بالكل الأوسع.',
      'pisces':
          'يحمل هذا البرج موضوعات الخيال والحساسية والتعاطف. ويدعوك في هذا البيت إلى التأمل في الإصغاء للمشاعر الدقيقة مع الحفاظ على حدود صحية.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'الحيوية • الهوية • الغاية',
      'moon': 'المشاعر • الغريزة • الرعاية',
      'mercury': 'العقل • التواصل • التعلّم',
      'venus': 'الانسجام • الحب • القيم',
      'mars': 'الدافع • الشجاعة • العمل',
      'jupiter': 'النمو • الحكمة • الوفرة',
      'saturn': 'الانضباط • التنظيم • المسؤولية',
      'rahu': 'الرغبة • الطموح • مسارات جديدة',
      'ketu': 'التخلّي • البصيرة • دروس الماضي',
      'uranus': 'التغيير • الأصالة • اليقظة',
      'neptune': 'الخيال • الحدس • الأحلام',
      'pluto': 'التحوّل • القوة • التجدد',
      'other': 'خريطة ميلادك الشخصية',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'عن $planet';
  }

  @override
  String get planetDetailPlacements => 'موضع الكوكب في خريطتك';

  @override
  String get planetDetailSign => 'البرج';

  @override
  String get planetDetailDegree => 'الدرجة';

  @override
  String get planetDetailHouse => 'البيت';

  @override
  String get planetDetailNakshatra => 'الناكشاترا';

  @override
  String get planetDetailPada => 'البادا';

  @override
  String get planetDetailLunarMansion => 'المنزلة القمرية';

  @override
  String get planetDetailQuarter => 'الربع';

  @override
  String get planetDetailStatus => 'الحالة';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return 'كيف يؤثر $planet في $sign في $house، عند $mansion، $quarter، على خريطة ميلادي؟';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'استكشف تأثير موضع $planet في خريطتك واحصل على إرشاد من The Priest';
  }

  @override
  String get overview => 'نظرة عامة';

  @override
  String get bottomNavHome => 'الرئيسية';

  @override
  String get bottomNavAsk => 'اسأل';

  @override
  String get bottomNavCalendar => 'التقويم';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get calendarSubtitle => 'صندوق الإرشاد الفيدي';

  @override
  String get calendarTabPersonalized => 'تقويمك الشخصي';

  @override
  String get calendarTabJournal => 'اليوميات';

  @override
  String get calendarWindowVeryLucky => 'ساعة مواتية جدًا';

  @override
  String get calendarWindowLucky => 'ساعة مواتية';

  @override
  String get calendarWindowNeutral => 'ساعة محايدة';

  @override
  String get calendarWindowCaution => 'ساعة تستدعي الحذر';

  @override
  String get calendarWindowBadLuck => 'ساعة أقل ملاءمة';

  @override
  String get calendarAskPriest => 'اسأل The Priest';

  @override
  String get calendarAskPriestCaption =>
      'اسأل عن تقويمك الشخصي واحصل على إرشاد من The Priest';

  @override
  String get calendarStatusSupportive => 'داعم';

  @override
  String get calendarStatusNeutral => 'محايد';

  @override
  String get calendarStatusCaution => 'حذر';

  @override
  String get calendarMonthLoadFailed =>
      'تعذّر تحميل الإرشاد اليومي لهذا الشهر. حاول مجددًا.';

  @override
  String get calendarPurposeContract => 'العقود';

  @override
  String get calendarPurposeConstruction => 'البناء';

  @override
  String get calendarPurposeBusiness => 'الأعمال';

  @override
  String get calendarPurposeProperty => 'العقارات';

  @override
  String get calendarPurposeWeddings => 'الزواج';

  @override
  String get calendarPurposeGrandOpening => 'الافتتاح';

  @override
  String get calendarPurposeLongTravel => 'السفر البعيد';

  @override
  String get calendarPurposeLitigation => 'التقاضي';

  @override
  String get calendarPurposeMedicalTreatment => 'العلاج الطبي';

  @override
  String get calendarPurposeStudy => 'الدراسة';

  @override
  String get calendarPurposeFinance => 'الشؤون المالية';

  @override
  String get calendarPurposeOther => 'أخرى';

  @override
  String get calendarMuhurtaLoadFailed =>
      'تعذّر تحميل ساعات هذا اليوم. حاول مجددًا.';

  @override
  String get calendarMuhurtaNoLocation =>
      'فعّل الموقع لنحسب الساعات المناسبة في مكانك.';

  @override
  String get calendarMuhurtaEmpty => 'لا توجد ساعات لعرضها لهذا اليوم.';

  @override
  String get journalWriteCta => 'اكتب يومياتك';

  @override
  String get bottomNavChart => 'الدورات';

  @override
  String get chartTitle => 'دورات الحياة';

  @override
  String get chartSubtitle => 'استكشف خريطة حياتك';

  @override
  String get chartRectificationHint => 'لرؤى أدق، حدّث وقت ميلادك!';

  @override
  String get chartRectificationRequiredHint =>
      'حدّث وقت ميلادك لعرض خريطة الحياة وجوانب الحياة';

  @override
  String get chartSynastryTitle => 'التوافق الفلكي';

  @override
  String get chartSynastrySubtitle => 'خريطة الشريكين';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'نستكشف موضوعات الطاقة والعافية في خريطتك',
      'career': 'نستكشف نقاط قوتك واتجاهك المهني',
      'finance': 'نستكشف علاقتك بالمال والموارد',
      'love': 'نستكشف الموضوعات العاطفية والعلاقات في خريطتك',
      'spiritual': 'نستكشف موضوعات المعنى والنمو الداخلي',
      'other': 'نستكشف الصورة العامة في خريطة ميلادك',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'نربط أنماط الخريطة بتوازنك اليومي',
      'career': 'نربط أنماط الخريطة بفرص التطور في العمل',
      'finance': 'نربط أنماط الخريطة بأولوياتك المالية',
      'love': 'نربط أنماط الخريطة بطريقة بناء علاقاتك',
      'spiritual': 'نربط أنماط الخريطة بمسار اكتشاف ذاتك',
      'other': 'نجمع الموضوعات الرئيسية في خريطتك',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'نجمع رؤى للعناية بعافيتك',
      'career': 'نجمع رؤى لمسارك المهني',
      'finance': 'نجمع رؤى لإدارة مواردك',
      'love': 'نجمع رؤى للتواصل والتفاهم',
      'spiritual': 'نجمع رؤى لرحلتك الداخلية',
      'other': 'نجمع رؤى لقراءتك الشخصية',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'جوانب الحياة';

  @override
  String get bottomNavProfile => 'الملف الشخصي';

  @override
  String get bottomNavFilm => 'فيلم';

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
      'تعذّر تحميل فيلم خريطتك الفلكية. حاول مرة أخرى.';

  @override
  String get filmChartUnavailable => 'بيانات خريطتك غير متاحة لفيلم بعد.';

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
  String get askPriestTitle => 'اسأل The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'تبقى اليوم $remaining من $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max حرفًا';
  }

  @override
  String get loadingHide => 'إخفاء التحميل';

  @override
  String get paywallStartWithPro => 'ابدأ مع Pro';

  @override
  String get paywallPlanWeekly => 'أسبوعي';

  @override
  String get paywallPlanMonthly => 'شهري';

  @override
  String get paywallPlanAnnual => 'سنوي';

  @override
  String get paywallAnnualTrial => 'تجربة مجانية لمدة 3 أيام';

  @override
  String get welcomeTitle => 'مرحبًا';

  @override
  String get welcomeSubtitle => 'كل ما تحتاج إليه في تطبيق بسيط واحد.';

  @override
  String get welcomeGetStarted => 'ابدأ';

  @override
  String get welcomeAlreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get welcomeLogIn => 'تسجيل الدخول';

  @override
  String get onboardingSkip => 'تخطَّ';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ';

  @override
  String get onboardingSlide1Title => 'تعرّف إلى The Priest';

  @override
  String get onboardingSlide1Description =>
      'يقدّم The Priest رؤى قديمة بلغة قريبة وواضحة. لا تحتاج إلى معرفة بالتنجيم أو التقليد الفيدي لفهم الرسائل بالكامل.';

  @override
  String get onboardingSlide2Title => 'اكتشف قدرك';

  @override
  String get onboardingSlide2Description =>
      'تابع حركة الأجرام السماوية وخطط لحياتك وعملك وعلاقاتك العاطفية';

  @override
  String get onboardingSlide3Title => 'رسائل روحية';

  @override
  String get onboardingSlide3Description =>
      'إجابات تناسب أسئلتك والأسلوب الذي تفضّله.';

  @override
  String get onboardingSlide4Title => 'اكتشف وقت ميلادك الحقيقي';

  @override
  String get onboardingSlide4Description =>
      '«لماذا يبدو التنجيم غير دقيق بالنسبة إليّ؟»\nربما وقت ميلادك غير دقيق، اكتشف ذلك!';

  @override
  String get onboardingSlide5Title => 'اكتشف مدى توافق مساريكما';

  @override
  String get onboardingSlide5Description =>
      'استكشف التوافق الفلكي والأنماط العاطفية والإمكانات طويلة الأمد مع شخص مميز.';

  @override
  String get onboardingSlide6Title => 'اختر توقيتك مع النجوم';

  @override
  String get onboardingSlide6Description =>
      'تصرف بثقة في اللحظة المناسبة واغتنم الفرص الأفضل بإرشاد فيدي.';

  @override
  String get onboardingAstrologyAlignment => 'اختيار نظام التنجيم';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingProfileTitle => 'أخبرنا عن نفسك';

  @override
  String get onboardingYourName => 'اسمك *';

  @override
  String get onboardingNamePlaceholder => 'أدخل اسمك';

  @override
  String get onboardingGender => 'الجنس *';

  @override
  String get onboardingGenderFemale => 'أنثى';

  @override
  String get onboardingGenderMale => 'ذكر';

  @override
  String get onboardingGenderOther => 'آخر';

  @override
  String get onboardingGenderPreferNotToSay => 'أفضل عدم الإفصاح';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingCreateBirthChart => 'أنشئ خريطة ميلادك';

  @override
  String get onboardingCompleteFailed =>
      'تعذّر إكمال ملفك الشخصي. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get onboardingConsentTitle => 'قبل أن نبدأ';

  @override
  String get onboardingConsentCardTitle => 'حكمة وإرشاد فيدي';

  @override
  String get onboardingConsentDescription =>
      'يقدّم Astara حسابات وتفسيرات فلكية تستند إلى نظام التنجيم النجمي.\n\nهذا المحتوى مخصص للتأمل الذاتي والاستكشاف الشخصي فقط. ولا يغني التنجيم عن المشورة الطبية أو القانونية أو المالية.';

  @override
  String get onboardingConsentAcknowledgement =>
      'أفهم كيفية استخدام هذه الحسابات وأوافق على شروط الإرشاد الروحي الشخصي.';

  @override
  String get onboardingConsentReadOur => 'اقرأ';

  @override
  String get onboardingTermsOfService => 'شروط الخدمة';

  @override
  String get onboardingConsentAnd => ' و';

  @override
  String get onboardingPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get ahaMomentEyebrow => 'قراءتك الفلكية المجانية';

  @override
  String get ahaMomentTitle => 'لمحتك الأولى';

  @override
  String get ahaMomentQuestionPrefix => 'س:';

  @override
  String get ahaMomentEmpty =>
      'رؤاك الأولى غير متاحة بعد. يمكنك المتابعة واستكشاف Astara.';

  @override
  String get ahaMomentCardTitle => 'تفسير فلكي';

  @override
  String get ahaMomentContent =>
      'في لحظة ميلادك الدقيقة، بدأت محاذاة الأجرام السماوية مسارًا روحيًا قويًا في بيت العلاقات والإخلاص.\n\nتقول حكمة The Priest: «ما تبحث عنه يبحث عنك أيضًا بسرعة الضوء».';

  @override
  String get onboardingBirthDateTitle => 'متى وُلدت؟';

  @override
  String get onboardingBirthDateCardTitle => 'كتاب أيام الميلاد';

  @override
  String get onboardingAddressTitle => 'أين وُلدت؟';

  @override
  String get onboardingAddressCityLabel => 'مدينة الميلاد';

  @override
  String get onboardingAddressSearchHint => 'ابحث عن مدينة';

  @override
  String get onboardingAddressSelect => 'اختيار';

  @override
  String get onboardingAddressSearchLoading => 'جارٍ البحث...';

  @override
  String get onboardingAddressSearchEmpty => 'لم يُعثر على مدن';

  @override
  String get onboardingAddressSearchError => 'تعذّر تحميل المدن';

  @override
  String get onboardingBirthTimeTitle => 'هل تعرف وقت ميلادك بدقة؟';

  @override
  String get onboardingBirthTimeKnownTitle => 'نعم، أعرف وقت ميلادي';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'يساعد وقت الميلاد الدقيق على حساب طالعك والناكشاترا وإتاحة خريطة الحياة التفاعلية كاملة.';

  @override
  String get onboardingBirthTimeUnknownTitle => 'لا، لا أعرف وقت ميلادي';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'يمكنك المتابعة الآن. حدّد وقت ميلادك وطبّقه لاحقًا في قسم الدورات لفتح خريطة حياتك.';

  @override
  String get onboardingBirthTimePickerTitle => 'في أي ساعة وُلدت؟';

  @override
  String get onboardingBirthTimePickerEyebrow => 'الخطوة 1/2: التحقق الأولي';

  @override
  String get onboardingBirthTimePickerDescription =>
      'يؤثر وقت ميلادك في الطالع «لاغنا» وحسابات الخريطة الأخرى. وكلما دقّت البيانات، دقّت القراءات.';

  @override
  String get onboardingBirthTimePickerUnknownTitle => 'لا أعرف وقت ميلادي';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'يمكنك المتابعة الآن وتحسين وقت ميلادك لاحقًا عبر التصحيح.';

  @override
  String get onboardingInterestsTitle => 'ما الذي يجذبك أكثر؟';

  @override
  String get onboardingInterestsDescription =>
      'اختر مجالات الحياة التي تريد التركيز عليها. ستوجّه هذه الاختيارات قراءتك المجانية الأولى.';

  @override
  String get onboardingInterestsPrompt =>
      'سيكون هذا محور اهتمامك الرئيسي في الصفحة الرئيسية.';

  @override
  String get onboardingInterestHealth => 'الصحة';

  @override
  String get onboardingInterestCareer => 'المهنة';

  @override
  String get onboardingInterestFinance => 'الشؤون المالية';

  @override
  String get onboardingInterestSpirituality => 'الروحانية';

  @override
  String get onboardingInterestLovePartnership => 'الحب/الشراكة';

  @override
  String get onboardingInterestFamily => 'العائلة';

  @override
  String get onboardingInterestFengShuiLifestyle => 'فنغ شوي/نمط الحياة';

  @override
  String get onboardingReadingVoiceTitle => 'اختر أسلوب قراءتك';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'رفيق الروح الرقمي';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'حدسي ودافئ ومتعاطف';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'صديق ودود';

  @override
  String get onboardingReadingVoiceWarmFriendDescription => 'حواري وداعم';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'مدرّب عملي';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'مباشر وموجّه للعمل';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'جيوتيشي تقليدي';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'يستند إلى التفسير الفيدي التقليدي';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'راوٍ شاعري';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'سردي وغني ورمزي';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'مناسب للمبتدئين';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'شرح واضح وبسيط';

  @override
  String get onboardingReadingLengthTitle => 'ما مقدار التفاصيل الذي تريده؟';

  @override
  String get onboardingReadingLengthBriefTitle => 'موجز';

  @override
  String get onboardingReadingLengthBriefDescription => 'نظرة سريعة';

  @override
  String get onboardingReadingLengthBalancedTitle => 'متوازن';

  @override
  String get onboardingReadingLengthBalancedDescription => 'سياق أعمق';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'مدرّب عملي';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'مباشر وموجّه للعمل';

  @override
  String get onboardingTimePickerHour => 'الساعة';

  @override
  String get onboardingTimePickerMinute => 'الدقيقة';

  @override
  String get onboardingTimePickerPeriod => 'الفترة';

  @override
  String get onboardingTimePickerAm => 'ص';

  @override
  String get onboardingTimePickerPm => 'م';

  @override
  String get onboardingMonthJanuary => 'يناير';

  @override
  String get onboardingMonthFebruary => 'فبراير';

  @override
  String get onboardingMonthMarch => 'مارس';

  @override
  String get onboardingMonthApril => 'أبريل';

  @override
  String get onboardingMonthMay => 'مايو';

  @override
  String get onboardingMonthJune => 'يونيو';

  @override
  String get onboardingMonthJuly => 'يوليو';

  @override
  String get onboardingMonthAugust => 'أغسطس';

  @override
  String get onboardingMonthSeptember => 'سبتمبر';

  @override
  String get onboardingMonthOctober => 'أكتوبر';

  @override
  String get onboardingMonthNovember => 'نوفمبر';

  @override
  String get onboardingMonthDecember => 'ديسمبر';

  @override
  String get onboardingDatePickerDay => 'اليوم';

  @override
  String get onboardingDatePickerMonth => 'الشهر';

  @override
  String get onboardingDatePickerYear => 'السنة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'اختر طريقة للمتابعة.';

  @override
  String get loginWelcomeSubtitle => 'افهم نفسك بعمق';

  @override
  String get loginWelcomeSubtitleEmphasis => 'لم تعهده من قبل';

  @override
  String get loginSignUpWithApple => 'التسجيل باستخدام Apple';

  @override
  String get loginSignUpWithGoogle => 'التسجيل باستخدام Google';

  @override
  String get loginSignUpWithFacebook => 'التسجيل باستخدام Facebook';

  @override
  String get loginContinueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get loginContinueWithFacebook => 'المتابعة باستخدام Facebook';

  @override
  String get loginContinueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get loginTermsAgreement => 'أوافق على شروط الخدمة وسياسة الخصوصية';

  @override
  String get loginTermsRequired => 'يرجى قبول الشروط للمتابعة';

  @override
  String get loginFailedGeneric => 'تعذّر تسجيل الدخول. حاول مجددًا.';

  @override
  String get deepenYourCosmicJourneyTitle => 'تعمّق في رحلتك الكونية';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'احصل على حسابات ميتافيزيقية معمّقة وتوقعات فلكية يومية.';

  @override
  String get proAskPriestDaily => 'اسأل The Priest 8 مرات يوميًا';

  @override
  String get proExplorePersonalProfiles =>
      'احفظ 4 ملفات توافق فلكي إجمالًا (1 مجانًا + 3 إضافية مع Pro)';

  @override
  String get proDiscoverSynastry => 'اكتشف ديناميكيات العلاقات بالتوافق الفلكي';

  @override
  String get proFreeBirthChartRectification => 'حسّن خريطة ميلادك بتصحيح مجاني';

  @override
  String get lifetimeAskPriestDaily => 'اسأل The Priest 10 مرات يوميًا';

  @override
  String get lifetimeExploreProfiles => 'استكشف حتى 8 ملفات شخصية';

  @override
  String get lifetimePayOnceForever => 'ادفع مرة واحدة واستكشف دائمًا.';

  @override
  String get lifetimeDiscoverSynastry => 'اكتشف روابط أعمق بالتوافق الفلكي';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'حسّن خريطة ميلادك بتصحيح مجاني';

  @override
  String get planTypeMonthly => 'شهري';

  @override
  String get planTypeAnnual => 'سنوي';

  @override
  String get billedMonthly => 'تُحصّل الرسوم شهريًا';

  @override
  String get billedAnnual => 'تُحصّل الرسوم سنويًا';

  @override
  String get proAstrologer => 'منجّم محترف';

  @override
  String startWithProTrial(int days) {
    return 'ابدأ مع Pro (تجربة $days يومًا)';
  }

  @override
  String get trialCancelAnytime =>
      'دون التزام. ألغِ التجربة في أي وقت من الإعدادات.';

  @override
  String get continueWithFree => 'المتابعة مجانًا';

  @override
  String get paywallTitle => 'تعمّق في رحلتك الكونية';

  @override
  String get paywallBenefit1Title => 'وصول غير محدود';

  @override
  String get paywallBenefit1Description => 'استخدم جميع الميزات دون حدود.';

  @override
  String get paywallBenefit2Title => 'دون إعلانات';

  @override
  String get paywallBenefit2Description => 'استمتع بتجربة دون تشتيت.';

  @override
  String get paywallBenefit3Title => 'دعم ذو أولوية';

  @override
  String get paywallBenefit3Description => 'احصل على مساعدة أسرع عند الحاجة.';

  @override
  String get paywallBenefit4Title => 'وصول مبكر';

  @override
  String get paywallBenefit4Description => 'جرّب الميزات الجديدة قبل الجميع.';

  @override
  String get paywallCta => 'اشتراك';

  @override
  String paywallAnnualSavings(String amount) {
    return 'وفّر $amount';
  }

  @override
  String get paywallRestore => 'استعادة';

  @override
  String get paywallPurchaseSuccess => 'أصبح كل شيء جاهزًا!';

  @override
  String get paywallPurchaseFailed => 'تعذّر الشراء. حاول مجددًا.';

  @override
  String get paywallNoPurchases => 'لا توجد مشتريات لاستعادتها.';

  @override
  String get apiErrorNetwork => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get apiErrorTimeout => 'انتهت مهلة الطلب. حاول مجددًا.';

  @override
  String get apiErrorServer => 'حدث خطأ من جانبنا.';

  @override
  String get apiErrorUnauthorized => 'يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorForbidden => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get apiErrorNotFound => 'لم نعثر على ما تبحث عنه.';

  @override
  String get apiErrorValidation => 'يرجى التحقق من الحقول المحددة.';

  @override
  String get apiErrorRateLimited => 'طلبات كثيرة جدًا. حاول بعد قليل.';

  @override
  String get apiErrorGeneric => 'حدث خطأ.';

  @override
  String get welcomeGivingJourneyTitle => 'ابدأ رحلة العطاء';

  @override
  String get apiErrorConflict =>
      'يتعارض هذا الإجراء مع الحالة الحالية. حدّث الصفحة وحاول مجددًا.';

  @override
  String get apiErrorLocked => 'هذا الإجراء مقفل مؤقتًا. حاول لاحقًا.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'انتهت جلستك. يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'جارٍ حذف هذا الحساب. حاول لاحقًا.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'طريقة تسجيل الدخول هذه مرتبطة بحساب آخر بالفعل.';

  @override
  String get apiErrorAuthInvalidSession =>
      'لم تعد هذه الجلسة صالحة. حاول مجددًا.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'طريقة تسجيل الدخول هذه مرتبطة بحساب آخر بالفعل.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'لا يمكن لحسابك الوصول إلى هذه الميزة حاليًا.';

  @override
  String get apiErrorAuthJournalLocked =>
      'قُفلت يومياتك مؤقتًا بعد محاولات خاطئة كثيرة. حاول لاحقًا.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'تعذّر التحقق من تسجيل دخولك عبر الحساب الاجتماعي. يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorAuthSessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'لم تعد جلستك متاحة. يرجى تسجيل الدخول مجددًا.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'هذا الحساب الاجتماعي مرتبط بحساب آخر بالفعل.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'لا يمكنك إزالة طريقة تسجيل الدخول الوحيدة. أضف طريقة أخرى أولًا.';

  @override
  String get apiErrorNoPurchases => 'ليس لديك مشتريات لاستعادتها.';

  @override
  String get apiErrorPaymentUnsupported => 'طريقة الدفع هذه غير مدعومة.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'تعذّر التحقق من هذا الشراء. حاول مجددًا.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'لم يعد هذا الشراء ساريًا.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'المنتج المشترى لا يطابق الخطة المحددة.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'تعذّر العثور على خطة الاشتراك لهذا الشراء.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'محاولات كثيرة جدًا للتحقق من الشراء. حاول لاحقًا.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'خدمة الدفع غير متاحة مؤقتًا. حاول لاحقًا.';

  @override
  String get apiErrorPaymentInvalid => 'تعذّر التحقق من معلومات الدفع.';

  @override
  String get apiErrorPaymentPending =>
      'لا يزال شراؤك قيد المعالجة. حاول بعد قليل.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'تعذّر تفعيل شرائك. حاول مجددًا.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'هذا الاشتراك مرتبط بحساب آخر بالفعل.';

  @override
  String get apiErrorAffirmationLimit =>
      'بلغت الحد اليومي لإعادة إنشاء التوكيدات.';

  @override
  String get apiErrorPremiumRequired => 'تتطلب هذه الميزة اشتراك Premium.';

  @override
  String get apiErrorQuotaExceeded => 'بلغت حد الاستخدام الحالي. حاول لاحقًا.';

  @override
  String get apiErrorStoryQuotaExceeded => 'بلغت الحد المسموح للقصص.';

  @override
  String get apiErrorResourceNotFound =>
      'تعذّر العثور على هذا العنصر أو لم يعد متاحًا.';

  @override
  String get apiErrorInvalidResourceState =>
      'هذا الإجراء غير متاح في حالة العنصر الحالية.';

  @override
  String get apiErrorTooManyGoals => 'يمكنك اختيار 3 أهداف كحد أقصى.';

  @override
  String get apiErrorGoalTooLong => 'هذا الهدف طويل جدًا. يرجى اختصاره.';

  @override
  String get apiErrorContentTooShort => 'يرجى إدخال 50 حرفًا على الأقل.';

  @override
  String get apiErrorStorage =>
      'تعذّر رفع هذا الملف أو الوصول إليه. حاول مجددًا.';

  @override
  String get apiErrorAiUnavailable =>
      'خدمة القراءات غير متاحة مؤقتًا. حاول لاحقًا.';

  @override
  String get apiErrorJobDispatch => 'تعذّر بدء هذا الطلب. حاول مجددًا.';

  @override
  String get journalPinSetupTitle => 'أنشئ رمز PIN جديدًا';

  @override
  String get journalPinSetupDescription =>
      'اختر رمز PIN من 6 أرقام لحماية خصوصية يومياتك.';

  @override
  String get journalPinConfirmTitle => 'تأكيد رمز PIN';

  @override
  String get journalPinConfirmDescription =>
      'أدخل رمز PIN مجددًا للتأكد من صحته.';

  @override
  String get journalPinRequiredHint => 'يلزم رمز PIN كلما فتحت اليوميات.';

  @override
  String get journalPinMismatchError => 'رمزا PIN غير متطابقين. حاول مجددًا.';

  @override
  String get journalPinSetupFailedError => 'تعذّر تعيين رمز PIN. حاول مجددًا.';

  @override
  String get journalPinDeleteSemantics => 'حذف رقم';

  @override
  String get journalEnterPinTitle => 'أدخل رمز PIN';

  @override
  String get journalEnterPinDescription => 'أدخل رمز PIN لفتح يومياتك';

  @override
  String get journalSecureLedgerTitle => 'أمان اليوميات';

  @override
  String get journalProtectedTitle => 'يومياتك محمية';

  @override
  String get journalProtectedDescription =>
      'تم إنشاء رمز PIN. تأملاتك الخاصة محمية الآن.';

  @override
  String get journalProtectedCta => 'عرض اليوميات';

  @override
  String get journalLockedAppBarTitle => 'الوصول معلّق';

  @override
  String get journalLockedTitle => 'اليوميات مقفلة';

  @override
  String get journalLockedCountdownLabel =>
      'محاولات خاطئة كثيرة جدًا. يرجى الانتظار:';

  @override
  String get journalLockedDescription =>
      'قُفل الوصول إلى اليوميات مؤقتًا لحمايتها.';

  @override
  String get journalLockedBackHome => 'العودة إلى الرئيسية';

  @override
  String get journalForgotPin => 'نسيت رمز PIN؟';

  @override
  String get journalResetPinAppBarTitle => 'إعادة تعيين رمز PIN لليوميات';

  @override
  String get journalResetPinTitle => 'أعد تعيين رمز PIN';

  @override
  String get journalResetPinDescription =>
      'سجّل الدخول مجددًا لإنشاء رمز PIN جديد. سيُستبدل الرمز الحالي.';

  @override
  String get journalResetPinWarning =>
      'لحماية خصوصيتك، لا يمكن استعادة رمز PIN القديم بعد استبداله.';

  @override
  String get journalPinWrongError => 'رمز PIN غير صحيح. حاول مجددًا.';

  @override
  String get journalReauthAccountMismatchError =>
      'تسجيل الدخول هذا يخص حسابًا آخر. سجّل الدخول بالحساب الذي تريد فتح يومياته.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبقى $countString محاولة',
      many: 'تبقى $countString محاولة',
      few: 'تبقت $countString محاولات',
      two: 'تبقت محاولتان',
      one: 'تبقت محاولة واحدة',
      zero: 'لا توجد محاولات متبقية',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'اسمح لـThe Priest بقراءة يومياتك';

  @override
  String get journalAiOptinSubtitle => 'يخصّص القراءات بناءً على ما تكتبه.';

  @override
  String get journalAiOptinConsentTitle =>
      'هل تسمح لـThe Priest بقراءة يومياتك؟';

  @override
  String get journalAiOptinConsentDescription =>
      'هل تسمح لـThe Priest بقراءة يومياتك لتخصيص قراءاتك؟ يمكنك إيقاف ذلك في أي وقت.';

  @override
  String get journalAiOptinConsentAccept => 'سماح';

  @override
  String get journalAiOptinConsentDecline => 'ليس الآن';

  @override
  String get journalChangePinTitle => 'تغيير رمز PIN لليوميات';

  @override
  String get journalChangePinCurrentStep => 'أدخل رمز PIN الحالي';

  @override
  String get journalChangePinCurrentDescription =>
      'أكد هويتك قبل اختيار رمز جديد.';

  @override
  String get journalChangePinUpdatedTitle => 'تم تحديث رمز PIN لليوميات';

  @override
  String get journalChangePinUpdatedDescription =>
      'يومياتك محمية الآن برمز PIN الجديد.';

  @override
  String get journalChangePinUpdatedCta => 'تم';

  @override
  String get journalChangePinMismatchError =>
      'الرمزان غير متطابقين. أدخل رمز PIN الجديد مجددًا.';

  @override
  String get journalChangePinWrongCurrentError => 'رمز PIN الحالي غير صحيح.';

  @override
  String get journalChangePinSuccess => 'تم تغيير رمز PIN ليومياتك.';

  @override
  String get journalChangePinForgotCta => 'نسيت رمز PIN؟';

  @override
  String get journalReauthExpiredError =>
      'استغرق تأكيد تسجيل الدخول وقتًا طويلًا. سجّل الدخول مجددًا لإعادة تعيين رمز PIN.';

  @override
  String get journalEmptyTitle => 'يومياتك بانتظارك.';

  @override
  String get journalEmptyDescription =>
      'دوّن أفكارك ومشاعرك وأحلامك وتأملاتك. تصبح كل تدوينة جزءًا من رحلتك الشخصية.';

  @override
  String get journalEmptyCta => 'اكتب تدوينتك الأولى';

  @override
  String get journalCalendarDayEmpty => 'لا توجد تدوينات في هذا اليوم.';

  @override
  String get journalLockedPromptMessage =>
      'أدخل رمز PIN للوصول إلى هذه الميزة.';

  @override
  String get journalLockedPromptCta => 'إدخال رمز PIN';

  @override
  String get journalLoadFailedMessage => 'تعذّر تحميل يومياتك.';

  @override
  String get journalRetryCta => 'حاول مجددًا';

  @override
  String get journalCalendarWeekdaySu => 'أحد';

  @override
  String get journalCalendarWeekdayMo => 'اثنين';

  @override
  String get journalCalendarWeekdayTu => 'ثلاثاء';

  @override
  String get journalCalendarWeekdayWe => 'أربعاء';

  @override
  String get journalCalendarWeekdayTh => 'خميس';

  @override
  String get journalCalendarWeekdayFr => 'جمعة';

  @override
  String get journalCalendarWeekdaySa => 'سبت';

  @override
  String get journalCalendarDayEntriesEmpty => 'لا توجد تدوينات لهذا اليوم.';

  @override
  String get journalComposeWriteTitle => 'كتابة يوميات';

  @override
  String get journalComposeEditTitle => 'تعديل اليوميات';

  @override
  String get journalComposeSave => 'حفظ';

  @override
  String get journalComposeTitlePlaceholder => 'العنوان';

  @override
  String get journalComposeBodyPlaceholder => 'اكتب ما يشغل بالك...';

  @override
  String get journalDetailTitle => 'عرض اليوميات';

  @override
  String get journalDetailEditCta => 'تعديل اليوميات';

  @override
  String get journalDeleteConfirmTitle => 'حذف التدوينة؟';

  @override
  String get journalDeleteConfirmDescription =>
      'ستُحذف هذه التدوينة نهائيًا من يومياتك. لا يمكن التراجع عن ذلك.';

  @override
  String get journalDeleteConfirmCancelCta => 'إلغاء';

  @override
  String get journalDeleteConfirmCta => 'حذف';

  @override
  String get journalSaveConfirmTitle => 'تم حفظ التدوينة';

  @override
  String get journalSaveConfirmDescription =>
      'تأملك متاح كلما أردت العودة إليه.';

  @override
  String get journalSaveConfirmSaveCta => 'عرض اليوميات';

  @override
  String get journalSaveConfirmDiscardCta => 'العودة إلى القائمة';

  @override
  String get journalCancelTitle => 'تجاهل هذه التدوينة؟';

  @override
  String get journalCancelDescription =>
      'إذا تجاهلت هذه التدوينة، فستفقد التغييرات غير المحفوظة.';

  @override
  String get journalCancelKeepWritingCta => 'متابعة الكتابة';

  @override
  String get journalCancelDiscardCta => 'تجاهل التدوينة';

  @override
  String get journalSaveSuccessMessage => 'تم حفظ يومياتك بنجاح.';

  @override
  String get journalBodyCannotBeEmpty => 'لا يمكن أن يكون نص التدوينة فارغًا.';

  @override
  String get journalTitleCannotBeEmpty =>
      'لا يمكن أن يكون عنوان التدوينة فارغًا.';

  @override
  String get deleteJournalLabel => 'حذف التدوينة';

  @override
  String get conversationAskTitle => 'اسأل The Priest';

  @override
  String get conversationAskDescription =>
      'شارك ما تتساءل عنه. سيستعين The Priest بخريطتك لتقديم رؤى وإرشاد.';

  @override
  String get conversationAskPlaceholder => 'اكتب سؤالك...';

  @override
  String get conversationAskQuotaExhausted =>
      'استخدمت جميع أسئلتك لهذا اليوم. عد غدًا.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'استخدمت جميع أسئلتك لـThe Priest اليوم';

  @override
  String get conversationAskQuotaUpgrade =>
      'رقِّ إلى Astara Pro للتحدث مع The Priest والحصول على إرشاد مخصص لك.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'تبقى اليوم $remaining/$total سؤالًا';
  }

  @override
  String get conversationAskSuggestions => 'لا تعرف ماذا تسأل؟';

  @override
  String get conversationAskSendSemantics => 'إرسال السؤال';

  @override
  String get conversationAskHistoryUnreadSemantics => 'السجل، رد غير مقروء';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'هل أرسل رسالة أم ألتقي شخصيًا اليوم لتحقيق هدفي؟';

  @override
  String get conversationGuideTravelOrSave =>
      'هل أسافر أم أوفّر المال في المستقبل القريب؟';

  @override
  String get conversationGuideExReturn => 'هل يمكن أن يعود حبيبي السابق؟';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'السجل';

  @override
  String get conversationQuestionsTitle => 'السؤال';

  @override
  String get askLetterListTitle => 'رسائلك';

  @override
  String get askLetterListSubtitle => 'صندوق الإرشاد الفيدي';

  @override
  String get askLetterListToday => 'اليوم';

  @override
  String get askLetterListYesterday => 'أمس';

  @override
  String get askLetterListEmpty => 'ستظهر رسائلك هنا.';

  @override
  String get askLetterListComposeSemantics => 'اسأل The Priest';

  @override
  String get conversationListEmptyTitle => 'صندوق رسائلك هادئ.';

  @override
  String get conversationListEmptyDescription =>
      'أرسل سؤالك الأول لتتلقى ردًا من The Priest.';

  @override
  String get conversationListStartAsking => 'ابدأ بالسؤال';

  @override
  String get conversationSuggestionTopicGeneral => 'عام';

  @override
  String get conversationSuggestionTopicSelf => 'الذات';

  @override
  String get conversationSuggestionTopicLove => 'الحب';

  @override
  String get conversationSuggestionTopicSocial => 'العلاقات الاجتماعية';

  @override
  String get conversationSuggestionTopicWork => 'العمل';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'ما التغيّرات غير المتوقعة التي قد تظهر هذا الأسبوع، وكيف أستعد لها؟';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'لدي أمر مهم اليوم. ما الطاقة التي تدعمني؟';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'كيف أخطط لأسبوعي للاستفادة من أفضل أيامي؟';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'ما الأمر الواحد الذي أركز عليه ليكون الغد أفضل؟';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'ما الموضوع الأبرز في أسبوعي، وإلى أين أوجّه انتباهي؟';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'ما نقاط التحوّل فيما تبقى من هذا العام؟';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'أفاضل بين خيارات مصيرية. متى يكون ذهني أوضح لاتخاذ القرار؟';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'أحتاج إلى رحلة قصيرة. أي وقت من العام أنسب للسفر؟';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'أفكر في بداية جديدة في مدينة أخرى. هل التوقيت مناسب؟';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'ما الذي أراعيه قبل الاستقرار في منزل أملكه؟';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'أفكر في شراء شيء باهظ. هل أمضي أم أنتظر؟';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'أريد تجديد مظهري. هل هذا وقت مناسب للتغيير؟';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'أي مرحلة من حياتي تحمل أكبر فرص النمو والثمار؟';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'أجد نفسي في الموقف نفسه مرارًا. ما النمط الذي أحتاج إلى كسره؟';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'أمر بفترة صعبة. ما الذي يساعدني على تجاوزها؟';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'تتغيّر أمور كثيرة في حياتي الآن. ما الذي يمنحني الثبات؟';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'تسير أموري جيدًا. كيف أحافظ على هذه الفترة الطيبة؟';

  @override
  String get conversationSuggestionGeneralDream =>
      'ما زال حلم الليلة الماضية يشغلني. ما الرسالة التي قد يحملها؟';

  @override
  String get conversationSuggestionGeneralRituals =>
      'ما الممارسات الصغيرة أو رموز الحظ التي قد ترفع طاقتي هذا الأسبوع؟';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'ماذا يدعوني هذا العام إلى تعلّمه؟';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'من أنا في جوهري، بعيدًا عن أدواري اليومية؟';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'أي مواهبي الطبيعية لا أستفيد منها بما يكفي، وما العادات التي تعيقني؟';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'ما الذي يساعدني على الثقة بنفسي والثبات على حقيقتي؟';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'أجد صعوبة في تقبّل أجزاء من نفسي. كيف أتصالح معها؟';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'أي مجال في حياتي جاهز لخطوة النمو التالية؟';

  @override
  String get conversationSuggestionSelfJoy =>
      'ما الذي يمنحني الفرح حقًا، وكيف أفسح له مجالًا أكبر؟';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'أفرط في التفكير في خياراتي. كيف أقرر بسهولة أكبر؟';

  @override
  String get conversationSuggestionSelfIntuition =>
      'كيف أميّز بين حدسي ومخاوفي؟';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'أي ممارسة هادئة تساعد أكثر على تهدئة ذهني؟';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'في أي وقت من اليوم أشعر بتوازني الطبيعي أكثر؟';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'يتقلب مزاجي بين الارتفاع والانخفاض. ما الذي يمنحني الاستقرار يوميًا؟';

  @override
  String get conversationSuggestionSelfMotivation =>
      'تراجعت طاقتي لإنجاز الأمور. كيف أستعيد دافعي؟';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'أشعر بثقل كل ما عليّ تحمله. كيف أخفف العبء؟';

  @override
  String get conversationSuggestionSelfDirection =>
      'فقدت إحساسي بالاتجاه مؤخرًا. أي خطوة صغيرة تساعدني على استعادته؟';

  @override
  String get conversationSuggestionSelfUnwind =>
      'ما الطريقة الأكثر صحة للاسترخاء بعد يوم متوتر؟';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'أي روتين يومي يساعدني على الشعور بأفضل حال؟';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'ما جوهر علاقتي بالمال؟';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'ماذا تقول خريطة ميلادي عن احتياجاتي العاطفية؟';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'كيف أكون أرفق بنفسي عندما أخطئ؟';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'أي عادات العناية بالذات أنسب لخريطتي؟';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'أي مرحلة من حياتي أكثر انفتاحًا على إيجاد حب عميق؟';

  @override
  String get conversationSuggestionLoveComingLove =>
      'هل يقترب الحب مني في الأشهر المقبلة؟';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'ماذا ينتظر قلبي خلال الأشهر الاثني عشر المقبلة؟';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'ما الذي قد يمنعني من العثور على الشخص المناسب؟';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'هل يمكن أن يحمل أحد من حولي مشاعر لم ألاحظها؟';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'تعرّفت مؤخرًا إلى شخص لفت انتباهي. هل يستحق الأمر الاستكشاف؟';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'هل يمكن أن يكون شريكي المستقبلي ضمن معارفي بالفعل؟';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'أكتم مشاعري تجاه شخص. كيف أبوح بها؟';

  @override
  String get conversationSuggestionLoveDate =>
      'أي نوع من اللقاءات يساعدني على بناء تواصل حقيقي؟';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'ما الصفات التي أبحث عنها في شريك الحياة؟';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'أين أنسجم أنا وشريكي بطبيعتنا، وأين نختلف؟';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'كيف نتقارب ونبني علاقة أعمق معًا؟';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'ما العادات التي قد تضر علاقتي بهدوء؟';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'هل أشارك شريكي تصورًا للمستقبل يريده كلانا؟';

  @override
  String get conversationSuggestionLoveReconnect =>
      'تغيّر شعورنا مؤخرًا. كيف أستعيد التواصل مع شريكي؟';

  @override
  String get conversationSuggestionLovePushPull =>
      'يتفاوت قربنا من بعضنا. ما سبب هذا الشد والجذب؟';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'هل نحن مستعدان للسكن معًا؟';

  @override
  String get conversationSuggestionLoveMarriage =>
      'متى قد يصبح الزواج جزءًا من مساري؟';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'ماذا تعلّمني علاقتي السابقة عن احتياجاتي في الحب؟';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'ما زال الانفصال يؤلمني. ما الذي يساعدني على التعافي؟';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'أي علاقات حياتي تدعمني، وأيها يستنزفني؟';

  @override
  String get conversationSuggestionSocialExpectations =>
      'كثيرًا ما يخيّب الآخرون أملي. هل توقعاتي واقعية؟';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'كيف يراني الآخرون عند لقائنا الأول؟';

  @override
  String get conversationSuggestionSocialGathering =>
      'دُعيت إلى تجمع. هل يستحق الحضور؟';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'كيف أتعامل مع المال بين الأصدقاء دون الإضرار بالصداقة؟';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'أحتاج إلى دعم لكن يصعب عليّ طلبه. كيف أتواصل لطلب المساعدة؟';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'لدى عائلتي خطط لا تناسبني. كيف أشرح لهم مساري الخاص؟';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'كيف أكوّن صداقات جديدة بسهولة أكبر؟';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'مع أي نوع من الأشخاص أنسجم أكثر في الصداقة؟';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'كيف أكون صديقًا أفضل لمن أهتم بهم؟';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'وقع خلاف بيني وبين صديق مقرّب. كيف نصلح العلاقة؟';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'كيف أحسّن علاقتي بعائلتي؟';

  @override
  String get conversationSuggestionSocialRelatives =>
      'كيف أتعامل مع التوتر مع الأقارب أو أهل الشريك؟';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'كيف أضع حدودًا دون إيذاء من أحب؟';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'لماذا أشعر بالوحدة أحيانًا رغم وجود الناس حولي؟';

  @override
  String get conversationSuggestionSocialExpression =>
      'كيف أعبّر عن أفكاري ومشاعري بوضوح أكبر للآخرين؟';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'هناك شخص يبدي اهتمامًا بي ولا أبادله الشعور. كيف أرفض بلطف؟';

  @override
  String get conversationSuggestionSocialCommunity =>
      'هل هذا وقت مناسب للانضمام إلى مجتمع أو نادٍ أو مجموعة جديدة؟';

  @override
  String get conversationSuggestionSocialReunion =>
      'متى يكون الوقت مناسبًا لتجمع عائلي أو لقاء أصدقاء قدامى؟';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'كيف أردّ الجميل للأشخاص والمجتمع من حولي؟';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'ماذا أفعل هذا العام للتقدّم في مسيرتي المهنية؟';

  @override
  String get conversationSuggestionWorkRaise =>
      'هل هذا وقت مناسب لطلب زيادة في الراتب؟';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'لم يعد دوري الحالي يحمسني. أي عمل قد يمنحني شعورًا بالمعنى؟';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'أنا متردد بين البقاء في عملي وتركه. ما الذي أضعه في الحسبان؟';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'كيف أجعل بحثي المقبل عن عمل أكثر سلاسة؟';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'كيف أبني علاقة عمل أفضل مع مديري؟';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'عُرض عليّ دور أكبر لكنني قلق من رد فعل فريقي. كيف أتعامل مع الأمر؟';

  @override
  String get conversationSuggestionWorkLeadership =>
      'أي نوع من القادة أنا بطبيعتي، وكيف أُظهر أفضل ما لدى فريقي؟';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'كيف أجعل أفكاري مسموعة في العمل؟';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'ما الاتجاه العام لمسيرتي المهنية هذا العام؟';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'أي عمل يناسب مواهبي الطبيعية؟';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'هل لدي ما يلزم للعمل لحسابي الخاص؟';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'لدي فكرة مشروع. هل التوقيت مناسب لإطلاقه؟';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'ما الذي أفكر فيه قبل بدء مشروع مع شخص أعرفه؟';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'يمر مشروعي بفترة ركود. ما الذي يساعده على التعافي؟';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'هل تمنح العودة إلى الدراسة مسيرتي المهنية الدفعة التي أبحث عنها؟';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'كيف أدرس بطريقة تناسب أسلوب تفكيري؟';

  @override
  String get conversationSuggestionWorkExam =>
      'لدي اختبار مهم قريبًا. كيف أحافظ على هدوئي وأقدّم أفضل ما عندي؟';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'ما الخطوات التي تساعدني على الشعور بأمان مالي أكبر؟';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'ادخرت بعض المال. كيف أتعامل مع تنميته؟';

  @override
  String get conversationComposeDescription =>
      'شارك ما يشغل بالك. سيستعين The Priest بخريطتك لتقديم سياق وإرشاد.';

  @override
  String get conversationComposePlaceholder => 'أدخل سؤالك...';

  @override
  String get conversationComposeQuoteLabel => 'سؤال لـThe Priest';

  @override
  String get conversationComposeQuoteDismiss => 'إزالة الاقتباس';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'اقتباس: $quote';
  }

  @override
  String get conversationListErrorTitle => 'تعذّر تحميل المحادثات.';

  @override
  String get conversationListErrorDescription => 'تحقق من اتصالك وحاول مجددًا.';

  @override
  String get conversationListRetry => 'حاول مجددًا';

  @override
  String get conversationComposeLocationUnavailable =>
      'تعذّر تحديد موقعك الحالي. فعّل إذن الموقع وحاول مجددًا.';

  @override
  String get conversationDetailYourLabel => 'أنت';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest يقرأ';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'نراجع خريطتك لفهم السياق وتقديم الإرشاد';

  @override
  String get conversationWaitingReviewingShared => 'نتأمل ما شاركته بعناية';

  @override
  String get conversationWaitingUnderstandingInterest => 'نستكشف ما يهمك';

  @override
  String get conversationWaitingConnectingInformation =>
      'نربط المعلومات التي قدّمتها';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'ننظر في زوايا مختلفة لسؤالك';

  @override
  String get conversationWaitingGatheringHighlights => 'نجمع النقاط الرئيسية';

  @override
  String get conversationWaitingPreparingAnswer => 'نعدّ ردًا لك';

  @override
  String get conversationWaitingReadingChart => 'نقرأ خريطة ميلادك';

  @override
  String get conversationWaitingQuestionInChart =>
      'ننظر إلى سؤالك في سياق خريطتك';

  @override
  String get conversationWaitingConnectingChartElements =>
      'نربط عناصر خريطة ميلادك';

  @override
  String get conversationWaitingFindingChartConnections =>
      'نبحث عن الروابط ذات الصلة في خريطتك';

  @override
  String get conversationWaitingExploringChartThemes =>
      'نستكشف الموضوعات البارزة في خريطة ميلادك';

  @override
  String get conversationWaitingChartAndInterest => 'نربط خريطتك بما يهمك';

  @override
  String get conversationWaitingChartPerspectives =>
      'نبحث عن رؤى إضافية في خريطة ميلادك';

  @override
  String get conversationWaitingChartConsiderations =>
      'نستكشف خريطتك بحثًا عما قد يفيدك النظر فيه';

  @override
  String get conversationWaitingDistillingUseful => 'نستخلص ما قد يفيدك';

  @override
  String get conversationWaitingConnectingContext => 'نربط الرؤى بظروفك';

  @override
  String get conversationWaitingClearExplanation => 'نبحث عن شرح واضح وقريب';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'نجمع الرؤى والاقتراحات لك';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'ننظر في اقتراحات تناسب ما شاركته';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'نرتّب النقاط الرئيسية لإجابتك';

  @override
  String get conversationDetailIncomplete => 'رد غير مكتمل';

  @override
  String get conversationDetailGenerationFailed => 'تعذّر إنشاء الإجابة.';

  @override
  String get conversationDetailRetryGeneration => 'اسأل مجددًا';

  @override
  String get conversationDetailReconnecting => 'نحاول إعادة الاتصال...';

  @override
  String get conversationDetailOffline =>
      'تعرض رسائل محفوظة. أعد الاتصال لتحميل أحدث رد.';

  @override
  String get conversationDetailLoadingOlder => 'جارٍ تحميل الرسائل الأقدم';

  @override
  String get conversationDetailRetryOlder => 'حاول مجددًا';

  @override
  String get conversationDetailJumpToLatest => 'الانتقال إلى الأحدث';

  @override
  String get conversationDetailLoadErrorTitle => 'تعذّر تحميل هذه المحادثة.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'تحقق من اتصالك وحاول مجددًا.';

  @override
  String get conversationDetailRetry => 'حاول مجددًا';

  @override
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  ) {
    return '$sender، $time: $content';
  }

  @override
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  ) {
    return '$sender: $content';
  }

  @override
  String get settingsAstrologySystemTitle => 'نظام التنجيم';

  @override
  String get settingsNotificationsTitle => 'الإشعارات';

  @override
  String get settingsNotificationsStatusChecking => 'جارٍ التحقق…';

  @override
  String get settingsNotificationsStatusEnabled => 'مفعّلة';

  @override
  String get settingsNotificationsStatusProvisional => 'إذن مؤقت';

  @override
  String get settingsNotificationsStatusNotDetermined => 'غير محددة';

  @override
  String get settingsNotificationsStatusDisabled => 'معطّلة';

  @override
  String get settingsNotificationsStatusUnavailable => 'غير متاحة';

  @override
  String get westernDescription =>
      'تنجيم نجمي بصياغة حديثة من منظور غربي، يركز على الشخصية والعمق العاطفي والعلاقات والتفاعلات الكوكبية';

  @override
  String get westernSystemName => 'التنجيم النجمي';

  @override
  String get vedicDescription =>
      'التنجيم الفيدي «جيوتيش»، يركز على الناكشاترا والداشا ودورات الحياة وتوقيت الموضوعات المهمة';

  @override
  String get settingsReadingVoiceTitle => 'أسلوب القراءة';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'راوٍ شاعري';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'اختر النمط الذي يوجّه تفسيرك الفلكي';

  @override
  String get settingsReadingDepthTitle => 'عمق القراءة';

  @override
  String get settingsReadingDepthBalanced => 'متوازن';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'حدد مستوى التفاصيل الروحية عند إنشاء خريطة حياتك';

  @override
  String get settingsJournalSecurityPinTitle => 'رمز PIN لحماية اليوميات';

  @override
  String get settingsJournalSecurityPinCreate => 'إنشاء رمز PIN';

  @override
  String get settingsJournalSecurityPinChange => 'تغيير رمز PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'الاشتراك والمحفظة';

  @override
  String get settingsCurrentSubscriptionTitle => 'الاشتراك الحالي';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'مجاني (نشط)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (نشط)';

  @override
  String get settingsRestorePurchasesTitle => 'استعادة المشتريات';

  @override
  String get settingsLegalsSectionTitle => 'المعلومات القانونية';

  @override
  String get settingsTermsAndConditionsTitle => 'الشروط والأحكام';

  @override
  String get settingsPrivacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get settingsLogoutTitle => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccountTitle => 'حذف الحساب';

  @override
  String get settingsLanguageTitle => 'اللغة';

  @override
  String get settingsLanguageOptionEnglish => 'الإنجليزية';

  @override
  String get settingsLanguageOptionVietnamese => 'الفيتنامية';

  @override
  String get somethingWentWrong => 'حدث خطأ، حاول مجددًا.';

  @override
  String get updateSuccess => 'تم التحديث بنجاح.';

  @override
  String get logoutConfirmTitle => 'هل تغادر الآن؟';

  @override
  String get logoutConfirmDescription =>
      'يمكنك تسجيل الدخول في أي وقت. ستبقى يومياتك وقراءاتك ورحلتك محفوظة بأمان.';

  @override
  String get logoutConfirmStay => 'البقاء';

  @override
  String get deleteAccountConfirmTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountConfirmDescription =>
      'سيُعطّل حسابك الآن ويُحذف نهائيًا بعد 30 يومًا. سجّل الدخول قبل ذلك وأكد إعادة التفعيل لإلغاء الحذف. بعد 30 يومًا ستفقد:';

  @override
  String get deleteAccountJournalData =>
      'جميع تدوينات اليوميات والملاحظات الشخصية';

  @override
  String get deleteAccountAskHistory => 'سجل الأسئلة الفلكية بالكامل';

  @override
  String get deleteAccountSubscriptionData => 'بيانات الاشتراك';

  @override
  String get deleteAccountPermanently => 'حذف الحساب بعد 30 يومًا';

  @override
  String get reactivateAccountTitle => 'إعادة تفعيل حسابك؟';

  @override
  String get reactivateAccountDescription =>
      'حسابك مجدول للحذف. ستؤدي المتابعة إلى إعادة تفعيله وإلغاء طلب الحذف وإيقاف مهلة الثلاثين يومًا. ستبقى يومياتك وقراءاتك متاحة.';

  @override
  String get reactivateAccountConfirm => 'إعادة التفعيل وتسجيل الدخول';

  @override
  String get reactivateAccountCancel => 'الإبقاء على موعد الحذف';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get deleteAccountSuccess => 'تم تعطيل حسابك وجدولة حذفه بعد 30 يومًا.';

  @override
  String get logoutSuccess => 'تم تسجيل خروجك بنجاح.';

  @override
  String get conversationLocationPermissionTitle =>
      'اسمح بالموقع لسؤال The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'يساعد موقعك The Priest على تقديم إرشاد يناسب مكانك. سيبقى سؤالك ووصفه محفوظين هنا، ولن يُرسلا حتى تسمح بالوصول إلى الموقع.';

  @override
  String get conversationLocationPermissionAction => 'السماح بالموقع';

  @override
  String get conversationLocationSettingsDescription =>
      'الوصول إلى الموقع معطّل لتطبيق Astara. فعّله في الإعدادات ثم عد للمتابعة. سيبقى سؤالك ووصفه هنا حتى تمنح الإذن.';

  @override
  String get onboardingLocationTitle => 'قبل أن نبدأ';

  @override
  String get onboardingLocationDescription =>
      'قد نطلب موقعك أحيانًا لتحسين دقة قراءاتك. لن نشارك موقعك أو نبيعه لأي طرف ثالث.';

  @override
  String get onboardingLocationAllow => 'سماح';

  @override
  String get onboardingLocationSkip => 'تخطَّ الآن';

  @override
  String get locationPermissionSettingsTitle => 'تفعيل الوصول إلى الموقع';

  @override
  String get locationPermissionSettingsDescription =>
      'الموقع معطّل لتطبيق Astara. فعّله في الإعدادات لتناسب قراءاتك مكانك.';

  @override
  String get locationPermissionSettingsOpenAction => 'فتح الإعدادات';

  @override
  String get locationPermissionSettingsDismiss => 'ليس الآن';

  @override
  String get notificationPermissionSettingsTitle => 'تفعيل الإشعارات';

  @override
  String get notificationPermissionSettingsDescription =>
      'الإشعارات معطّلة لتطبيق Astara. فعّلها في الإعدادات لتبقى على اطلاع.';

  @override
  String get notificationPermissionSettingsOpenAction => 'فتح الإعدادات';

  @override
  String get rectificationScreenTitle => 'تصحيح وقت الميلاد';

  @override
  String get rectificationIntroParagraph1 =>
      'يساعد وقت الميلاد الدقيق على تحسين دقة خريطة ميلادك وخريطة الحياة.';

  @override
  String get rectificationIntroParagraph2 =>
      'يقارن الذكاء الاصطناعي أحداث حياتك الماضية المهمة لتقدير وقت الميلاد الأنسب للمعلومات المتاحة.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'أول تصحيح لوقت ميلادك مجاني بالكامل.';

  @override
  String get rectificationIntroStartButton => 'ابدأ';

  @override
  String get rectificationScreeningStepLabel => 'الخطوة 1/2: التحقق الأولي';

  @override
  String get rectificationScreeningTitle => 'هل تعرف وقت ميلادك؟';

  @override
  String get rectificationScreeningSubtitle =>
      'تساعد هذه المعلومات الذكاء الاصطناعي على تحديد اتجاه التحليل المناسب.';

  @override
  String get rectificationScreeningRangeTitle => 'أعرف نطاقًا زمنيًا فقط';

  @override
  String get rectificationScreeningRangeFromLabel => 'من';

  @override
  String get rectificationScreeningRangeToLabel => 'إلى';

  @override
  String get rectificationScreeningRangeError =>
      'يجب أن تتجاوز المدة صفرًا وألا تزيد على 4 ساعات.';

  @override
  String get rectificationScreeningNoteAdd => 'إضافة ملاحظة';

  @override
  String get rectificationScreeningNoteHide => 'إخفاء الملاحظة';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'مثال: قالت أمي إنني وُلدت قرب الغداء، بين 11 صباحًا و1 ظهرًا تقريبًا.';

  @override
  String get rectificationScreeningContinueButton => 'متابعة';

  @override
  String get rectificationQaStepLabel => 'الخطوة 2/2: المعلومات';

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
  String get rectificationQaPriestSubtitle => 'نحلّل خريطة ميلادك';

  @override
  String get rectificationQaComposerPlaceholder => 'أدخل إجابتك...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest يقرأ خريطتك';

  @override
  String get rectificationQaQuotaExhausted =>
      'استخدمت محاولة تصحيح وقت الميلاد لهذا الشهر. عد الشهر المقبل لتحسين وقت ميلادك مجددًا.';

  @override
  String get rectificationQaUpgradeRequired =>
      'استخدمت التصحيح المجاني لهذا الحساب بالفعل. رقِّ إلى Pro لتحسين وقت ميلادك مجددًا.';

  @override
  String get rectificationQaResultLabel => 'نتيجة أولية';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'الطالع / لاغنا: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'تطبيق';

  @override
  String get rectificationQaResultSkipButton => 'تخطَّ';

  @override
  String get rectificationApplySheetTimeLabel => 'وقت الميلاد المحدد';

  @override
  String get rectificationApplySheetWarning =>
      'يمكنك تغيير الوقت المحدد خلال يومين. بعد ذلك ستُقفل خريطتك وستحتاج إلى بدء تصحيح جديد لتحسينها.';

  @override
  String get rectificationApplySheetWarningHighlight => 'يومان';

  @override
  String get rectificationApplySheetConfirmButton => 'تأكيد وتطبيق';

  @override
  String get rectificationApplySheetBackButton => 'رجوع';

  @override
  String get rectificationApplyToastSuccess =>
      'أُتيحت خريطة الحياة! لديك يومان لاختيار بديل آخر مجانًا.';

  @override
  String get rectificationSwapCountdownLabel => 'الوقت المتبقي للتعديل';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days يوم';
  }

  @override
  String get rectificationSwapExplanation =>
      'ما زلت ضمن مهلة التبديل المجاني التي تستمر يومين. اختر بديلًا آخر أدناه إذا أردت مزيدًا من التعديل:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'درجة الثقة $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'تطبيق الخيار الجديد';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'أم تريد البدء من جديد؟';

  @override
  String get rectificationSwapRectifyAgainLink => 'تصحيح مجددًا';

  @override
  String get currentSubscriptionTitle => 'اشتراكك';

  @override
  String get currentSubscriptionSubtitle => 'أدِر خطتك واطّلع على مزاياها';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro شهري';

  @override
  String get currentSubscriptionPlanYearly => 'Pro سنوي';

  @override
  String get currentSubscriptionStatusActive => 'نشط';

  @override
  String get currentSubscriptionStatusGracePeriod => 'فترة سماح';

  @override
  String get currentSubscriptionStatusBillingRetry => 'إعادة محاولة التحصيل';

  @override
  String get currentSubscriptionStatusExpired => 'منتهٍ';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'التجديد المقبل: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'ينتهي في: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ شهر';

  @override
  String get currentSubscriptionPerYear => '/ سنة';

  @override
  String get currentSubscriptionThanks =>
      'وصولك إلى Pro مفعّل بالكامل. شكرًا لكونك جزءًا من Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'مزايا PRO المشمولة';

  @override
  String get currentSubscriptionPurchased =>
      'أنت مشترك في Pro. جميع الميزات المدفوعة متاحة.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'قراءات جيوتيشي صوتية غير محدودة';

  @override
  String get vedicProDeepBirthChartInsights => 'قراءات معمّقة لخريطة الميلاد';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'دعم وإرشاد ذو أولوية من المنجّم';

  @override
  String get vedicProAdFreeEnvironment => 'تجربة دون إعلانات';

  @override
  String get vedicProEncryptedJournalBackup =>
      'نسخ احتياطي مشفّر لليوميات دون اتصال ومزامنتها';

  @override
  String get journalSignInToReset => 'سجّل الدخول لإعادة التعيين';

  @override
  String get journalResetSuccessTitle => 'تمت إعادة تعيين رمز PIN';

  @override
  String get journalResetSuccessDescription =>
      'رمز PIN الجديد جاهز. يمكنك الآن فتح يومياتك به.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'تم تحديث رمز PIN ليومياتك. استخدم الرمز الجديد عند فتحها المرة المقبلة.';

  @override
  String get journalBackToSettings => 'العودة إلى الإعدادات';

  @override
  String get userNotAuthenticated => 'لم يتم التحقق من هوية المستخدم';

  @override
  String get commonSendFailedRetry => 'تعذّر الإرسال، أعد المحاولة';

  @override
  String get commonSending => 'جارٍ الإرسال';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 أيام',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '0 ساعات',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'استعادة الوصول الفلكي';

  @override
  String get recoverCosmicAccessDescription =>
      'هل اشتريت Pro بهذا الحساب في App Store أو على جهاز سابق؟ اضغط أدناه لاستعادة مشترياتك والتحقق منها.';

  @override
  String get synastryWindowOneYear => 'السنة المقبلة';

  @override
  String get synastryWindowThreeYears => '± 3 سنوات';

  @override
  String get synastryWindowSevenYears => 'السنوات السبع المقبلة';

  @override
  String get synastryEmptyProfiles => 'أضف شريكًا لاكتشاف توافقكما.';

  @override
  String get synastryAddProfile => 'إضافة شريك';

  @override
  String get synastryIntentLabel => 'نوع العلاقة المقصودة';

  @override
  String get synastryIntentLove => 'الحب';

  @override
  String get synastryIntentFriendship => 'الصداقة';

  @override
  String get synastryIntentPartnership => 'الشراكة';

  @override
  String get synastrySubmit => 'استكشاف التوافق';

  @override
  String synastryRemaining(int count) {
    return 'القراءات المتبقية: $count';
  }

  @override
  String get synastryScreenTitle => 'توافق الخرائط';

  @override
  String get synastryScreenSubtitle =>
      'قارن خريطتي ميلاد باستخدام مبادئ كوندلي ميلان لاستكشاف أنماط التوافق بينكما.';

  @override
  String get synastryOwnChartLabel => 'خريطتك';

  @override
  String get synastryPartnerChartLabel => 'خريطته';

  @override
  String get synastryAddChartAction => 'إضافة';

  @override
  String get synastryFeatureCompatibilityPoints => 'نقاط التوافق';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'اقترانات الكواكب';

  @override
  String get synastryFeatureKarmicBonding => 'مؤشرات الارتباط الروحي والكارمي';

  @override
  String get synastryFeatureSealedRemedies =>
      'معالجات فلكية مختومة من The Priest';

  @override
  String get synastryHistoryTitle => 'شركاء تحققت من توافقك معهم';

  @override
  String synastryProfileCapFree(int count) {
    return 'بلغت حد الملفات الشخصية البالغ $count (مجاني).';
  }

  @override
  String get synastryProfileCapUpgrade => 'الترقية إلى Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'بلغت حد الملفات الشخصية البالغ $count (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'جارٍ التحميل';

  @override
  String get synastryBirthDateHint => 'يوم / شهر / سنة';

  @override
  String get synastryBirthTimeHint => 'ساعة : دقيقة';

  @override
  String get synastryWindowLabel => 'نطاق القراءة';

  @override
  String get synastrySheetTitle => 'إضافة شخص جديد';

  @override
  String get synastrySheetSubtitle =>
      'أدخل بيانات الميلاد بدقة لحساب توافق أشتاكوتا بدقة.';

  @override
  String get synastryBirthDateLabel => 'تاريخ الميلاد';

  @override
  String get synastryBirthTimeLabel => 'وقت الميلاد';

  @override
  String get synastrySaveProfile => 'حفظ الشريك';

  @override
  String get synastryPendingTitle => 'جارٍ تحليل التوافق...';

  @override
  String get synastryPendingSubtitle =>
      'يقرأ The Priest التفاصيل ويربطها لإعداد قراءة شخصية لك. قد يستغرق ذلك بضع دقائق!';

  @override
  String get synastryPendingPreparationTitle => 'نجمع التفاصيل';

  @override
  String get synastryPendingPreparationDescription => 'نقارن بيانات توافقكما';

  @override
  String get synastryPendingPreparationDescription2 => 'نرتّب بياناتكما';

  @override
  String get synastryPendingPreparationDescription3 => 'نجمع الخريطتين';

  @override
  String get synastryPendingPreparationDescription4 => 'نجهّز بيانات القراءة';

  @override
  String get synastryPendingNarrativeTitle => 'نقرأ توافقكما';

  @override
  String get synastryPendingNarrativeDescription => 'نربط عناصر قراءتك';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'نستكشف نقاط التواصل بينكما';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'ننظر في أوجه التشابه والاختلاف';

  @override
  String get synastryPendingNarrativeDescription4 => 'نتأمل طريقة ارتباطكما';

  @override
  String get synastryPendingFinalizationTitle => 'نضع اللمسات الأخيرة';

  @override
  String get synastryPendingFinalizationDescription =>
      'ستُحفظ نتيجتك في الإشعارات';

  @override
  String get synastryPendingLeaveHint =>
      'يمكنك مغادرة هذه الصفحة والعودة لاحقًا.';

  @override
  String get welcomeToPro => 'مرحبًا بك في Astara Pro';

  @override
  String get synastryViewLabel => 'عرض التوافق الفلكي';

  @override
  String get lifeAspectUnlockReadingButton => 'إتاحة القراءة الكاملة';

  @override
  String get synastryLockedUnlockButton => 'إتاحة الرسالة الكاملة';

  @override
  String get synastryLettersScreenTitle => 'الرسائل';

  @override
  String get synastryLettersEmpty =>
      'لا توجد رسائل توافق بعد. استكشف التوافق الفلكي لبدء واحدة.';

  @override
  String get synastryLettersErrorTitle => 'تعذّر تحميل رسائلك.';

  @override
  String get synastryLettersErrorDescription => 'تحقق من اتصالك وحاول مجددًا.';

  @override
  String get synastryLettersRetry => 'حاول مجددًا';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'رسالة توافق — $intent مع $name';
  }

  @override
  String get synastryLetterStateSealed => 'مختومة';

  @override
  String get synastryLetterStateOpened => 'مفتوحة';

  @override
  String get synastryLetterStateLocked =>
      'انتهت خطتك. رقِّ مجددًا لإتاحة هذه الرسالة.';

  @override
  String get synastryResultScreenTitle => 'نتيجة التوافق الفلكي';

  @override
  String get synastryResultSealedTitle => 'اضغط لفتح قراءتك';

  @override
  String get synastryResultSealedSubtitle =>
      'اكتشف ما تكشفه النجوم عن علاقتكما.';

  @override
  String get synastryResultOpenErrorTitle => 'تعذّر فتح هذه الرسالة.';

  @override
  String get synastryReadingScreenTitle => 'رسالة توافق مختومة';

  @override
  String get synastryReadingTabOverview => 'نظرة عامة';

  @override
  String get synastryReadingTabScore => 'درجة التوافق';

  @override
  String get synastryReadingHighlightsHeading => 'أبرز ما في القراءة';

  @override
  String get synastryReadingKootaHeading => 'تفاصيل أشتا كوتا (8 كوتا)';

  @override
  String get synastryReadingLockedTitle => 'هذه الرسالة مقفلة';

  @override
  String get synastryReadingLockedDescription =>
      'رقِّ إلى Pro لقراءة رسالة التوافق هذه مجددًا.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'الاقترانات الدقيقة';

  @override
  String get synastryReadingOverviewLabel => 'نظرة عامة على التوافق الفلكي';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'طالعك في $signA\nطالع $partnerName في $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'علاقة حاكم الطالع مع $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'الحاكم نفسه';

  @override
  String get synastryLordRelationshipFriend => 'حكّام متآلفون';

  @override
  String get synastryLordRelationshipEnemy => 'حكّام متعادون';

  @override
  String get synastryLordRelationshipNeutral => 'حكّام محايدون';

  @override
  String get synastryReadingLagnaSameSign => 'برج الطالع نفسه';

  @override
  String get synastryReadingLunarMansionsHeading => 'مسار المنازل القمرية';

  @override
  String get synastryDashaTagSupportive => 'مواتٍ';

  @override
  String get synastryDashaTagNeutral => 'محايد';

  @override
  String get synastryDashaTagCaution => 'حذر';

  @override
  String get synastryDashaJourneyThisYear => 'رحلة علاقتكما هذا العام';

  @override
  String get synastryDashaLevelMajor => 'رئيسية';

  @override
  String get synastryDashaLevelSub => 'فرعية';

  @override
  String get synastryDashaLevelSubSub => 'فرعية صغرى';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حدث',
      many: '$count حدثًا',
      few: '$count أحداث',
      two: 'حدثان',
      one: 'حدث واحد',
      zero: '0 أحداث',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'قوي بصورة استثنائية';

  @override
  String get synastryConjunctionStrengthStrong => 'جذب قوي';

  @override
  String get synastryConjunctionStrengthModerate => 'تأثير ثابت';

  @override
  String get synastrySubmissionSuccess => 'تم إنشاء الملف الشخصي بنجاح';

  @override
  String get synastryKootaSocialArchetype => 'النمط الاجتماعي';

  @override
  String get synastryKootaMutualAttractionType => 'نوع الانجذاب المتبادل';

  @override
  String get synastryKootaLunarFortuneCycle => 'دورة الحظ القمري';

  @override
  String get synastryKootaInstinctiveCompatibilityType => 'نوع التوافق الغريزي';

  @override
  String get synastryKootaMentalRapport => 'التفاهم الفكري';

  @override
  String get synastryKootaTemperamentGroup => 'مجموعة الطباع';

  @override
  String get synastryKootaMoonSignHarmony => 'انسجام برجَي القمر';

  @override
  String get synastryKootaElementalChannel => 'قناة العناصر';

  @override
  String get synastryKootaUnknown => 'عامل التوافق';

  @override
  String get contentReadingLoadFailedTitle => 'تعذّر تحميل قراءتك';

  @override
  String get contentReadingLoadFailedDescription => 'حدث خطأ. حاول مجددًا.';

  @override
  String get tryAgain => 'حاول مجددًا';

  @override
  String get calendarPersonalPhases => 'المراحل الشخصية';

  @override
  String get calendarPersonalIntervals => 'الفترات الشخصية الأصلية';

  @override
  String get calendarMuhurtaWindows => 'الساعات المناسبة للغرض';

  @override
  String calendarQuoteOmittedHours(int count) {
    return 'حُذفت $count نافذة زمنية من الاقتباس.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return 'حُذفت $count فترة من الاقتباس.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle => 'المتابعة دون وقت ميلادك؟';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'يمكنك المتابعة الآن. حدّد وقت ميلادك وطبّقه لاحقًا في قسم الدورات لفتح خريطة حياتك.';

  @override
  String get onboardingUnknownTimeAgree => 'أوافق';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'تحديد وقت الميلاد';

  @override
  String get nakshatraAshwini => 'Ashwini (الشفاء & التجدد)';

  @override
  String get nakshatraBharani => 'Bharani (الحمل & التحول)';

  @override
  String get nakshatraKrittika => 'Krittika (القطع & التطهير)';

  @override
  String get nakshatraRohini => 'Rohini (النمو & الخصوبة)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (البحث & الاكتشاف)';

  @override
  String get nakshatraArdra => 'Ardra (العاصفة & التحول)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (التجدد & العودة)';

  @override
  String get nakshatraPushya => 'Pushya (التغذية & النمو)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (الاحتضان & الارتباط)';

  @override
  String get nakshatraMagha => 'Magha (الملكية & الأصول العائلية)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (المتعة & الإبداع)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (الشراكة & الالتزام)';

  @override
  String get nakshatraHasta => 'Hasta (المهارة & الحرفية)';

  @override
  String get nakshatraChitra => 'Chitra (الجمال & التألق)';

  @override
  String get nakshatraSwati => 'Swati (الاستقلال & الحرية)';

  @override
  String get nakshatraVishakha => 'Vishakha (الطموح & الإنجاز)';

  @override
  String get nakshatraAnuradha => 'Anuradha (الصداقة & الإخلاص)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (القيادة & السلطة)';

  @override
  String get nakshatraMula => 'Mula (الجذور & الأصول)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (العزيمة & النصر)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (التحمل & الظفر)';

  @override
  String get nakshatraShravana => 'Shravana (الإصغاء & التعلم)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (الثروة & الإيقاع)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (الشفاء & الغموض)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (العمق & الحكمة)';

  @override
  String get nakshatraRevati => 'Revati (الازدهار & الحماية)';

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
