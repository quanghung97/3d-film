// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Ana sayfa';

  @override
  String get homeViewPaywall => 'Abonelik seçeneklerini görüntüle';

  @override
  String homeGreeting(String name) {
    return 'Merhaba, $name!';
  }

  @override
  String get homeGreetingFallback => 'Merhaba!';

  @override
  String get homeUpcomingPlay => 'Oynat';

  @override
  String get homeUpcomingTitle => 'Yaklaşan etkinlik';

  @override
  String get homeChatWithPriest => 'The Priest’le sohbet et';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Önümüzdeki 3 ayda önemli bir transit yok.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Yaklaşan transitleriniz yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get homeTransitOrbitLabel => 'Transit zaman çizelgesi';

  @override
  String get homeTransitOrbitToday => 'Şu an';

  @override
  String get homeTransitOrbitTimingPast => 'Geçmiş';

  @override
  String get homeTransitOrbitTimingOngoing => 'Devam ediyor';

  @override
  String get homeTransitOrbitTimingFuture => 'Gelecek';

  @override
  String get homeTransitOrbitViewDetail => 'Ayrıntıları görüntüle';

  @override
  String get homeTransitOrbitAsk => 'Bu transit hakkında sor';

  @override
  String homeTransitHouseLabel(int house) {
    return '$house. ev';
  }

  @override
  String get homeTransitMilestoneEntry => 'GİRİŞ';

  @override
  String get homeTransitMilestoneExact => 'KESİNLEŞME';

  @override
  String get homeTransitMilestoneExit => 'ÇIKIŞ';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Vedik harita',
      'other': 'Sideral astroloji haritası',
    });
    return 'Harita bağlantısı · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'açı',
      'ingress': 'burç değişimi',
      'event': 'olay',
      'other': '$source',
    });
    return '$planet, $sign burcunda; $_temp0 aracılığıyla $house. evle bağlantılı.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Dönem',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Dönem',
      'antar': 'Alt dönem',
      'praty': 'Küçük dönem',
      'other': 'Dönem',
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
      other: 'şu evleri yönetir: $houses',
      one: '$houses. evi yönetir',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'doğum haritasındaki konumu: $house. ev';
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
      'direct': 'doğrudan',
      'indirect': 'dolaylı',
      'other': 'haritayla',
    });
    return '$planet, $sign burcunda, $house. evde ilerlerken $lord ($tier) üzerinden $_temp0 bağlantı kurar.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return '$house. ev: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Dönem';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'Sizin için neden önemli?';

  @override
  String get copy => 'Kopyala';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra etkin',
      one: '1 gün sonra etkin',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Etkinleşme zamanı: $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'The Priest’e sor';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet · $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet, $fromSign burcundan $toSign burcuna geçti.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet, $toSign burcuna geçti.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet, $sign burcunda geri harekete başladı.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet, $sign burcunda ileri harekete döndü.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet, $sign burcunda ve transitin yeni bir aşamasında ilerliyor.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet şu anda $sign burcunda; $focus konuları bu burcun özellikleriyle şekilleniyor.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet, $fromPosition konumundan $toPosition konumuna geçti. Bu geçiş, transitin etkilerinin farklı bir çerçevede ele alınacağını gösteriyor.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet artık $nakshatra nakshatrasında ilerliyor. Bu konum, $focus konularının nasıl yansıdığına yeni bir boyut katıyor.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra nakshatrasının yöneticisi $ruler. Bu nedenle $ruler, $planet transitine ek bir etki katıyor.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet, $nakshatra nakshatrasının $division. padasında. Bu konum, nakshatra etkisinin nasıl yansıdığını daha ayrıntılı biçimde belirliyor.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet, $fromNakshatra nakshatrasından $toNakshatra nakshatrasına geçti.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet, $toNakshatra nakshatrasına geçti.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcunda $fromNakshatra nakshatrasından $toNakshatra nakshatrasına geçti. Transit aynı burçta sürerken $focus konuları artık $toNakshatra özellikleriyle şekilleniyor.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet artık $sign burcunda, $toNakshatra nakshatrasında. Bu nedenle $focus konuları bu nakshatranın özellikleriyle yansıyor.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra nakshatrasının yöneticisi $ruler. Bu nedenle $ruler, bu transitin nasıl yansıdığına ek bir etki katıyor.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet artık $toNakshatra nakshatrasının $pada. padasında. Bu konum, nakshatra etkisinin nasıl yansıdığını daha ayrıntılı biçimde belirliyor.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet, $nakshatra nakshatrasının $fromPada. padasından $toPada. padasına geçti.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet, $nakshatra nakshatrasının $toPada. padasına geçti.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet, $nakshatra nakshatrası içinde pada değiştirdi.';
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
    return '$planet, $sign burcundaki $nakshatra nakshatrasının $fromPada. padasından $toPada. padasına geçti. Aynı nakshatra içindeki bu daha ince değişim, $focus konularının yansıma biçimini değiştiriyor.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet artık $sign burcundaki $nakshatra nakshatrasının yeni bir padasında. Nakshatra değişmese de bu konum, $focus konularının nasıl yansıdığını daha ayrıntılı biçimde belirliyor.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Bu değişimi, gezegenin öne çıkardığı konular üzerine düşünmek için bir fırsat olarak değerlendirin.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting, $aspectedSign burcundaki $aspected yönüne $house. Drishti bakışını gönderiyor. Bu bakış, $aspecting ile ilgili konuları $aspected ile ilgili konularla doğrudan ilişkilendiriyor.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return '$count sa. sonra etkin';
  }

  @override
  String get transitDetailClose => 'Transit ayrıntısını kapat';

  @override
  String get transitDetailWesternNorthNode => 'Kuzey Ay Düğümü';

  @override
  String get transitDetailWesternSouthNode => 'Güney Ay Düğümü';

  @override
  String get transitDetailFocusSun => 'amaç, canlılık ve kendini ifade etme';

  @override
  String get transitDetailFocusMoon =>
      'duygular, güvenlik ve tepki verme biçimi';

  @override
  String get transitDetailFocusMercury =>
      'düşünme, iletişim ve bilgiyi işleme biçimi';

  @override
  String get transitDetailFocusVenus =>
      'ilişkiler, uyum ve değer verilen şeyler';

  @override
  String get transitDetailFocusMars =>
      'motivasyon, eylem ve enerjiyi kullanma biçimi';

  @override
  String get transitDetailFocusJupiter => 'gelişim, inançlar ve anlam arayışı';

  @override
  String get transitDetailFocusSaturn =>
      'sorumluluk, sınırlar ve özenle inşa edilmesi gerekenler';

  @override
  String get transitDetailFocusRahu => 'hırs, dikkat ve ilgi çeken deneyimler';

  @override
  String get transitDetailFocusKetu =>
      'bırakma, bağlardan özgürleşme ve tanıdık olanlar';

  @override
  String get transitDetailFocusUranus =>
      'değişim, özgürlük ve farklı davranma ihtiyacı';

  @override
  String get transitDetailFocusNeptune =>
      'sezgi, idealler ve henüz netleşmeyenler';

  @override
  String get transitDetailFocusPluto => 'dönüşüm, güç ve köklü değişim';

  @override
  String get transitDetailFocusUnknown => 'bu gezegenin öne çıkardığı konular';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet, $sign burcunda ilerlemeyi sürdürüyor.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcuna geçti; $focus konuları yeni bir çerçevede ele alınıyor.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcuna geçti; $focus konuları için yeni bir çerçeve oluşuyor.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcunda geri harekete başladı; $focus konuları daha yakından yeniden değerlendiriliyor.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcunda geri harekete başladı; $focus konuları daha ayrıntılı incelenmek üzere yeniden öne çıkıyor.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcunda ileri harekete döndü; $focus konularında yeni bir aşama başlıyor.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign burcunda ileri harekete döndü; $focus konuları yeni bir aşamaya taşınıyor.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet hâlâ $sign burcunda ilerliyor. $focus konuları aynı burcun özellikleriyle şekillenirken transitin vurgusu değişiyor.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Bu konuyla ilgili şu anda daha dikkatli yeniden değerlendirmeye değer bir şey var mı?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Bu konuyla ilgili artık ilerlemeye hazır hissettiğiniz bir şey var mı?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Aynı genel konu içinde küçük bir değişim fark ediyor musunuz?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Gezegen yeni bir nakshatraya geçerken vurgunun nasıl değiştiğini gözlemleyin.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Bu konu içindeki hangi küçük ayrıntı biraz daha ilgiyi hak ediyor?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Bu aşamada $focus konularının nasıl farklı biçimlerde ortaya çıkabileceğini gözlemleyin.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting, $aspectedSign burcundaki $aspected ile etkileşime giriyor. $aspecting ile gelen gelişim, inanç ve anlam konuları, $aspected ile temsil edilen duygular ve içsel tepkilerle buluşuyor.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting, $aspectedSign burcundaki $aspected yönüne dokuzuncu Drishti bakışını gönderiyor. $aspecting ile gelen gelişim, inanç ve anlam konuları, $aspected ile temsil edilen duygulara ve içsel tepkilere yöneliyor.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return '$castingFocus konuları ile $receivingFocus konuları etkileşime giriyor.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Daha geniş bir bakış açısı, hislerinizi daha net anlamanıza yardımcı olabilir mi?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected etkilerini birleştiriyor. Bu bağlantı, her iki gezegenin konularını aynı anda daha belirgin hâle getiriyor.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected destekleyici bir bağlantı kuruyor. İki gezegenin konuları birlikte işleyerek yapıcı adımlara alan açma eğiliminde.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected daha gergin bir bağlantı kuruyor. İki gezegenin konuları arasındaki farklar belirginleşiyor ve daha etkin bir yaklaşım gerektirebiliyor.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected uyumlu bir bağlantı kuruyor. İki gezegenin konuları birbirini daha doğal biçimde destekleme eğiliminde.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected iki etkiyi karşı karşıya getiriyor. Bu bağlantı, her iki tarafı net görme ve konuları arasında denge bulma ihtiyacını öne çıkarıyor.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected kolayca bağdaşmayan bir bağlantı kuruyor. İki gezegenin konularının daha verimli biçimde birlikte işlemesi için uyarlama gerekebiliyor.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign burcundaki $aspecting ile $aspectedSign burcundaki $aspected arasında bir bağlantı var. Bu ilişki, her iki gezegenin konularını aynı anda öne çıkarıyor.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return '$aspecting etkisi $aspected yönüne ulaşırken şu anda hangi konu daha belirgin geliyor?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return '$aspecting ve $aspected ile ilgili konular birlikte öne çıkarken neye daha çok dikkat etmeniz gerekiyor?';
  }

  @override
  String get transitDetailReadingLabel => 'Bu transit ne anlama geliyor?';

  @override
  String get transitDetailGuidanceLabel => 'Küçük bir öneri';

  @override
  String homeTransitTimingMinutes(int count) {
    return '$count dk. sonra etkin';
  }

  @override
  String get homeTransitTimingEnded => 'Az önce sona erdi';

  @override
  String get astrologyPlanetSun => 'Güneş';

  @override
  String get astrologyPlanetMoon => 'Ay';

  @override
  String get astrologyPlanetMercury => 'Merkür';

  @override
  String get astrologyPlanetVenus => 'Venüs';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jüpiter';

  @override
  String get astrologyPlanetSaturn => 'Satürn';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uranüs';

  @override
  String get astrologyPlanetNeptune => 'Neptün';

  @override
  String get astrologyPlanetPluto => 'Plüton';

  @override
  String get astrologyPlanetUnknown => 'Bir gök cismi';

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
  String get vedicZodiacSignUnknown => 'Rashi burcu';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Yoğunluk & Dönüşüm)';

  @override
  String get zodiacSignAries => 'Koç';

  @override
  String get zodiacSignTaurus => 'Boğa';

  @override
  String get zodiacSignGemini => 'İkizler';

  @override
  String get zodiacSignCancer => 'Yengeç';

  @override
  String get zodiacSignLeo => 'Aslan';

  @override
  String get zodiacSignVirgo => 'Başak';

  @override
  String get zodiacSignLibra => 'Terazi';

  @override
  String get zodiacSignScorpio => 'Akrep';

  @override
  String get zodiacSignSagittarius => 'Yay';

  @override
  String get zodiacSignCapricorn => 'Oğlak';

  @override
  String get zodiacSignAquarius => 'Kova';

  @override
  String get zodiacSignPisces => 'Balık';

  @override
  String get zodiacSignUnknown => 'burcu';

  @override
  String get homeRectificationCtaTitle => 'Rektifikasyon';

  @override
  String get homeRectificationCtaSubtitle => 'Doğum saatinizi güncelleyin';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Bu ayki rektifikasyon hakkınız bitti';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Bu ayki rektifikasyon hakkınızı kullandınız. Doğum saatinizi $date tarihinde saat $time itibarıyla yeniden netleştirebilirsiniz.';
  }

  @override
  String get notificationScreenTitle => 'Mühürlü yanıt';

  @override
  String get notificationScreenEmpty => 'Henüz mühürlü yanıt yok';

  @override
  String get notificationNew => 'Yeni';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count dk.';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count sa.';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count gün';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count hf.';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count ay';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count yıl';
  }

  @override
  String get notificationDetailBannerLabel => 'Bildirim ayrıntıları';

  @override
  String get notificationDetailClose => 'Kapat';

  @override
  String routeNotFound(String route) {
    return 'Bulunamadı: $route';
  }

  @override
  String get lifeMap => 'Yaşam Haritası';

  @override
  String lifeMapHouseNumber(int number) {
    return '$number. ev';
  }

  @override
  String get chartLifeCyclesTitle => 'Yaşam döngüleri';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Dönem',
      'antar': 'Alt dönem',
      'other': 'Küçük dönem',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'Henüz yaşam döngüsü verisi yok.';

  @override
  String get chartCycleLevelUnavailable => 'Bu döngü düzeyi için veri yok.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Kalan süre: $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return '$duration sonra başlıyor';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
      one: '1 yıl',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay',
      one: '1 ay',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'The Priest’e sor';

  @override
  String get chartCycleAskPriestDescription =>
      'Bu yaşam döngüsü hakkında sorun ve The Priest’den yol gösterici bir yanıt alın.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Dönem',
      'antar': 'Alt dönem',
      'other': 'Küçük dönem',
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
    return '$dateRange tarihleri arasındaki $period beni nasıl etkiliyor?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$majorPeriod içindeki, $dateRange tarihleri arasındaki $period beni nasıl etkiliyor?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$majorPeriod ve onun altındaki $subPeriod içinde yer alan, $dateRange tarihleri arasındaki $period beni nasıl etkiliyor?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra başlıyor',
      one: '1 gün sonra başlıyor',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Sona erdi';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Geçen: %$percent';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Kalan: %$percent';
  }

  @override
  String get chartLifeMapHousesTab => '12 ev';

  @override
  String get chartLifeMapPlanetsTab => '9 gezegen';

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
    return 'Ay konağı: $name (Çeyrek $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'Henüz gezegen konumu verisi yok.';

  @override
  String get lifeMapChartEmpty => 'Henüz harita ayrıntısı yok.';

  @override
  String get lifeMapChartFailure => 'Harita ayrıntılarınız yüklenemedi.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Bu açıklama yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'BİRİNCİ EVİNİZ',
      '2': 'İKİNCİ EVİNİZ',
      '3': 'ÜÇÜNCÜ EVİNİZ',
      '4': 'DÖRDÜNCÜ EVİNİZ',
      '5': 'BEŞİNCİ EVİNİZ',
      '6': 'ALTINCI EVİNİZ',
      '7': 'YEDİNCİ EVİNİZ',
      '8': 'SEKİZİNCİ EVİNİZ',
      '9': 'DOKUZUNCU EVİNİZ',
      '10': 'ONUNCU EVİNİZ',
      '11': 'ON BİRİNCİ EVİNİZ',
      '12': 'ON İKİNCİ EVİNİZ',
      'other': 'EVİNİZ',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Burç';

  @override
  String get houseDetailPlanets => 'Bu evdeki gezegenler';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Haritanızdaki $house hakkında sorun ve The Priest’den yol gösterici bir yanıt alın';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Kimlik · Görünüm · Yaşam yolu',
      '2': 'Değerler · Kaynaklar · Güvenlik',
      '3': 'İletişim · Öğrenme · Bağlantılar',
      '4': 'Kökler · Yuva · Aidiyet',
      '5': 'Yaratıcılık · Romantizm · Neşe',
      '6': 'Rutinler · İş · İyilik hâli',
      '7': 'Ortaklıklar · İş birliği · Bağlılık',
      '8': 'Dönüşüm · Yakınlık · Ortak kaynaklar',
      '9': 'İnançlar · Keşif · Yüksek öğrenim',
      '10': 'Yön · Kariyer · Sorumluluk',
      '11': 'Arkadaşlıklar · Topluluk · İdealler',
      '12': 'İç dünya · Yalnızlık · Bırakma',
      'other': 'Kişisel doğum haritanız',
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
      'populated': 'şu gezegenlerle: $planets',
      'empty': 'içinde gezegen olmadan',
      'other': 'gezegen verisi mevcut değilken',
    });
    return 'Doğum haritamda $sign burcundaki $house, $_temp0 hangi konuları öne çıkarıyor?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Bu evde gezegen yok.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Bu evin gezegen verisi henüz mevcut değil.';

  @override
  String get houseDetailUnknownHouse => 'Ev ayrıntıları';

  @override
  String get houseDetailDirect => 'İleri hareket';

  @override
  String get houseDetailRetrograde => 'Geri hareket';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Kimliğiniz ve dünyayla\nkurduğunuz ilişki',
      '2': 'Değerleriniz ve oluşturduğunuz kaynaklar',
      '3': 'İletişim ve gündelik bağlantılar',
      '4': 'Kökleriniz ve içsel yuvanız',
      '5': 'Yaratıcılık ve size neşe verenler',
      '6': 'Günlük ritimler ve öz bakım',
      '7': 'Ortaklıklar ve anlamlı bağlar',
      '8': 'Dönüşüm ve görünenin ardındakiler',
      '9': 'İnançlar ve ufkunuzu genişletmek',
      '10': 'Yönünüz ve dünyadaki yeriniz',
      '11': 'Topluluk ve geleceğe dair umutlar',
      '12': 'İç dünya ve bırakmak',
      'other': 'Doğum haritanıza yakından bakış',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Birinci ev kimliğinizi, duruşunuzu ve başlangıç yapma biçiminizi ele alır. Kendinizi nasıl ifade ettiğinizi ve yeni deneyimlere nasıl yaklaştığınızı gözlemlemenize alan açar.',
      '2':
          'İkinci ev kişisel kaynaklar, değerler ve güven duygusuyla ilgilidir. Neleri oluşturduğunuz, koruduğunuz ve değerli bulduğunuz üzerine düşünmenizi sağlar.',
      '3':
          'Üçüncü ev öğrenme, iletişim ve yakın çevreyle ilişkilidir. Günlük yaşamda fikirlerinizi nasıl paylaştığınıza ve kendi sesinizi nasıl bulduğunuza dikkat çeker.',
      '4':
          'Dördüncü ev yuva, kökler ve duygusal temellerle ilgilidir. Aidiyetinizi ve kendinizi desteklenmiş hissettiğiniz özel alanı düşünmenize yardımcı olur.',
      '5':
          'Beşinci ev yaratıcılığı, sevgiyi ve keyif almayı ele alır. Kendinizi ifade etme, oyun oynama ve anlamlı bulduğunuz şeylerle bağ kurma biçiminize ışık tutar.',
      '6':
          'Altıncı ev günlük rutinler, iş ve bakımla ilgilidir. Küçük alışkanlıkların iyilik hâlinizi ve sorumluluklarınızı nasıl desteklediğini fark etmenizi sağlar.',
      '7':
          'Yedinci ev yakın ortaklıkları ve iş birliğini ele alır. Başkalarıyla nasıl ilişki kurduğunuza, anlaşmaya vardığınıza ve farklı ihtiyaçları nasıl dengelediğinize dikkat çeker.',
      '8':
          'Sekizinci ev köklü değişim, ortak kaynaklar ve gizli kalanlarla ilgilidir. Güven, yakınlık ve geçiş dönemlerinde gelişme biçiminiz üzerine düşünmeye alan açar.',
      '9':
          'Dokuzuncu ev inançları, yüksek öğrenimi ve daha geniş ufukları ele alır. Deneyimlerin bakış açınızı ve anlam duygunuzu nasıl şekillendirdiğini düşünmenizi sağlar.',
      '10':
          'Onuncu ev yön, sorumluluk ve toplumsal yaşamla ilgilidir. Katkılarınızı ve zaman içinde geliştirmeyi seçtiğiniz yolu değerlendirmenize yardımcı olur.',
      '11':
          'On birinci ev arkadaşlıkları, topluluğu ve ortak idealleri ele alır. Sizi daha geniş bir dünyaya bağlayan insanlar ve umutlar üzerine düşünmeye alan açar.',
      '12':
          'On ikinci ev yalnızlık, iç dünya ve bırakmakla ilgilidir. Dinlenme, tamamlanmamış duygular ve farkındalığınızın altında işleyen kalıplar üzerine düşünmek için sakin bir alan sunar.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Bu burç girişim, cesaret ve doğrudan ifade konularını öne çıkarır. Bu evde, nasıl başlangıç yaptığınız ve önem verdiğiniz şeyler için nasıl harekete geçtiğiniz üzerine düşünmenizi sağlar.',
      'taurus':
          'Bu burç istikrar, sabır ve somut değerleri öne çıkarır. Bu evde, kendinizi sağlam bir zeminde hissetmenizi sağlayan şeyleri düşünmenize alan açar.',
      'gemini':
          'Bu burç merak, paylaşım ve uyum sağlama konularını öne çıkarır. Bu evde, keşfettiğiniz fikirler ve konuşmalar üzerine düşünmenizi sağlar.',
      'cancer':
          'Bu burç bakım, aidiyet ve duygusal hafızayı öne çıkarır. Bu evde, güveni ve bağları nasıl oluşturduğunuzu düşünmenize alan açar.',
      'leo':
          'Bu burç yaratıcılık, sıcaklık ve kendini ifade etmeyi öne çıkarır. Bu evde, güvenle ve içtenlikle neler paylaştığınızı düşünmenizi sağlar.',
      'virgo':
          'Bu burç ayırt etme, somut bakım ve gelişim konularını öne çıkarır. Bu evde, sizi destekleyen ayrıntılar ve alışkanlıklar üzerine düşünmenize alan açar.',
      'libra':
          'Bu burç denge, iş birliği ve adaleti öne çıkarır. Bu evde, farklı bakış açılarına nasıl yer verdiğinizi düşünmenizi sağlar.',
      'scorpio':
          'Bu burç derinlik, güven ve dönüşümü öne çıkarır. Bu evde, neleri daha dürüstçe anlamaya hazır olduğunuzu düşünmenize alan açar.',
      'sagittarius':
          'Bu burç keşif, inanç ve geniş bir bakış açısını öne çıkarır. Bu evde, alışılmış sınırların ötesine geçmenize nelerin yardımcı olduğunu düşünmenizi sağlar.',
      'capricorn':
          'Bu burç sorumluluk, yapı ve sabırlı gelişimi öne çıkarır. Bu evde, ihtiyaçlarınızdan kopmadan kalıcı temelleri nasıl kurduğunuzu düşünmenize alan açar.',
      'aquarius':
          'Bu burç bağımsızlık, topluluk ve yeni bakış açılarını öne çıkarır. Bu evde, bireyselliğinizin daha büyük bir bütünle nasıl bağ kurduğunu düşünmenizi sağlar.',
      'pisces':
          'Bu burç hayal gücü, duyarlılık ve şefkati öne çıkarır. Bu evde, sağlıklı sınırları korurken ince duyguları nasıl dinlediğinizi düşünmenize alan açar.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Canlılık • Kimlik • Amaç',
      'moon': 'Duygular • İçgüdü • Şefkat',
      'mercury': 'Zihin • İletişim • Öğrenme',
      'venus': 'Uyum • Aşk • Değerler',
      'mars': 'Motivasyon • Cesaret • Eylem',
      'jupiter': 'Gelişim • Bilgelik • Bolluk',
      'saturn': 'Disiplin • Yapı • Sorumluluk',
      'rahu': 'Arzu • Hırs • Yeni yollar',
      'ketu': 'Bırakma • İçgörü • Geçmişin dersleri',
      'uranus': 'Değişim • Özgünlük • Uyanış',
      'neptune': 'Hayal gücü • Sezgi • Rüyalar',
      'pluto': 'Dönüşüm • Güç • Yeniden doğuş',
      'other': 'Kişisel doğum haritanız',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return '$planet hakkında';
  }

  @override
  String get planetDetailPlacements => 'Haritanızdaki konumu';

  @override
  String get planetDetailSign => 'Burç';

  @override
  String get planetDetailDegree => 'Derece';

  @override
  String get planetDetailHouse => 'Ev';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Ay konağı';

  @override
  String get planetDetailQuarter => 'Çeyrek';

  @override
  String get planetDetailStatus => 'Durum';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$planet, $sign burcunda, $house içinde, $mansion, $quarter konumundayken doğum haritamı nasıl etkiliyor?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return '$planet konumunun haritanızı nasıl etkilediğini keşfedin ve The Priest’den yol gösterici bir yanıt alın';
  }

  @override
  String get overview => 'Genel bakış';

  @override
  String get bottomNavHome => 'Ana sayfa';

  @override
  String get bottomNavAsk => 'Sor';

  @override
  String get bottomNavCalendar => 'Takvim';

  @override
  String get calendarTitle => 'Takvim';

  @override
  String get calendarSubtitle => 'Vedik rehberlik gelen kutusu';

  @override
  String get calendarTabPersonalized => 'Kişisel takvim';

  @override
  String get calendarTabJournal => 'Günlük';

  @override
  String get calendarWindowVeryLucky => 'Çok şanslı saat';

  @override
  String get calendarWindowLucky => 'Şanslı saat';

  @override
  String get calendarWindowNeutral => 'Nötr saat';

  @override
  String get calendarWindowCaution => 'Dikkat gerektiren saat';

  @override
  String get calendarWindowBadLuck => 'Daha az uygun saat';

  @override
  String get calendarAskPriest => 'The Priest’e sor';

  @override
  String get calendarAskPriestCaption =>
      'Kişisel takviminiz hakkında sorun ve The Priest’den yol gösterici bir yanıt alın';

  @override
  String get calendarStatusSupportive => 'Destekleyici';

  @override
  String get calendarStatusNeutral => 'Nötr';

  @override
  String get calendarStatusCaution => 'Dikkat';

  @override
  String get calendarMonthLoadFailed =>
      'Bu ayın günlük rehberliği yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get calendarPurposeContract => 'Sözleşme';

  @override
  String get calendarPurposeConstruction => 'İnşaat';

  @override
  String get calendarPurposeBusiness => 'İş';

  @override
  String get calendarPurposeProperty => 'Gayrimenkul';

  @override
  String get calendarPurposeWeddings => 'Düğün';

  @override
  String get calendarPurposeGrandOpening => 'Açılış';

  @override
  String get calendarPurposeLongTravel => 'Uzun yolculuk';

  @override
  String get calendarPurposeLitigation => 'Dava';

  @override
  String get calendarPurposeMedicalTreatment => 'Tıbbi tedavi';

  @override
  String get calendarPurposeStudy => 'Öğrenim';

  @override
  String get calendarPurposeFinance => 'Finans';

  @override
  String get calendarPurposeOther => 'Diğer';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Bu günün saatleri yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Bulunduğunuz yere göre saatleri hesaplayabilmemiz için konumu açın.';

  @override
  String get calendarMuhurtaEmpty => 'Bu gün için gösterilecek saat yok.';

  @override
  String get journalWriteCta => 'Günlüğünüze yazın';

  @override
  String get bottomNavChart => 'Döngüler';

  @override
  String get chartTitle => 'Yaşam Döngüleri';

  @override
  String get chartSubtitle => 'Yaşam haritanızı keşfedin';

  @override
  String get chartRectificationHint =>
      'Daha doğru yorumlar için doğum saatinizi güncelleyin!';

  @override
  String get chartRectificationRequiredHint =>
      'Yaşam Haritası ve Yaşam Alanlarını görmek için doğum saatinizi güncelleyin';

  @override
  String get chartSynastryTitle => 'Sinastri';

  @override
  String get chartSynastrySubtitle => 'Çift haritası';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Haritanızdaki enerji ve iyilik hâli konuları inceleniyor',
      'career': 'Güçlü yanlarınız ve kariyer yönünüz inceleniyor',
      'finance': 'Para ve kaynaklarla ilişkiniz inceleniyor',
      'love': 'Haritanızdaki duygusal konular ve ilişkiler inceleniyor',
      'spiritual': 'Anlam ve içsel gelişim konuları inceleniyor',
      'other': 'Doğum haritanızın genel görünümü inceleniyor',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Harita örüntüleri günlük dengenizle ilişkilendiriliyor',
      'career':
          'Harita örüntüleri işteki gelişim fırsatlarıyla ilişkilendiriliyor',
      'finance':
          'Harita örüntüleri finansal önceliklerinizle ilişkilendiriliyor',
      'love': 'Harita örüntüleri ilişki kurma biçiminizle ilişkilendiriliyor',
      'spiritual':
          'Harita örüntüleri kendinizi keşfetme yolunuzla ilişkilendiriliyor',
      'other': 'Haritanızdaki ana konular bir araya getiriliyor',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'İyilik hâlinizi destekleyecek bakış açıları derleniyor',
      'career': 'Kariyer yolculuğunuz için bakış açıları derleniyor',
      'finance': 'Kaynaklarınızı yönetmeye dair bakış açıları derleniyor',
      'love': 'Bağ kurma ve anlayışa dair bakış açıları derleniyor',
      'spiritual': 'İçsel yolculuğunuz için bakış açıları derleniyor',
      'other': 'Kişisel yorumunuz için bakış açıları derleniyor',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Yaşam Alanları';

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
      'Astroloji filmi yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get filmChartUnavailable => 'Film için haritanız henüz mevcut değil.';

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
  String get askPriestTitle => 'The Priest’e sor';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Bugün kalan: $remaining / $limit';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max karakter';
  }

  @override
  String get loadingHide => 'Yükleme göstergesini gizle';

  @override
  String get paywallStartWithPro => 'Pro ile başla';

  @override
  String get paywallPlanWeekly => 'Haftalık';

  @override
  String get paywallPlanMonthly => 'Aylık';

  @override
  String get paywallPlanAnnual => 'Yıllık';

  @override
  String get paywallAnnualTrial => '3 günlük ücretsiz deneme';

  @override
  String get welcomeTitle => 'Hoş geldiniz';

  @override
  String get welcomeSubtitle =>
      'İhtiyacınız olan her şey, tek ve kullanımı kolay bir uygulamada.';

  @override
  String get welcomeGetStarted => 'Başlayın';

  @override
  String get welcomeAlreadyHaveAccount => 'Zaten hesabınız var mı?';

  @override
  String get welcomeLogIn => 'Giriş yap';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingGetStarted => 'Başlayın';

  @override
  String get onboardingSlide1Title => 'The Priest’le tanışın';

  @override
  String get onboardingSlide1Description =>
      'The Priest, kadim bilgileri anlaşılır bir dille sunar. Mesajları tam olarak anlamak için astroloji veya Vedik gelenek hakkında bilgi sahibi olmanız gerekmez.';

  @override
  String get onboardingSlide2Title => 'Kaderinizi keşfedin';

  @override
  String get onboardingSlide2Description =>
      'Gökyüzündeki hareketleri takip edin; yaşamınızı, kariyerinizi ve aşk hayatınızı planlayın';

  @override
  String get onboardingSlide3Title => 'Kutsal mektuplar';

  @override
  String get onboardingSlide3Description =>
      'Sorularınıza ve tercih ettiğiniz üsluba göre hazırlanmış yanıtlar.';

  @override
  String get onboardingSlide4Title => 'Gerçek doğum saatinizi bulun';

  @override
  String get onboardingSlide4Description =>
      '“Astroloji neden bana uymuyor?”\nBelki doğum saatiniz doğru değildir. Birlikte öğrenelim!';

  @override
  String get onboardingSlide5Title => 'Kaderlerinizin uyumunu görün';

  @override
  String get onboardingSlide5Description =>
      'Özel biriyle aranızdaki kozmik uyumu, duygusal kalıpları ve uzun vadeli potansiyeli keşfedin.';

  @override
  String get onboardingSlide6Title => 'Zamanınızı yıldızlarla uyumlayın';

  @override
  String get onboardingSlide6Description =>
      'Vedik rehberlikle doğru anda harekete geçecek güveni bulun ve en iyi fırsatı değerlendirin.';

  @override
  String get onboardingAstrologyAlignment => 'Astrolojik uyum';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Adım $step / $total';
  }

  @override
  String get onboardingProfileTitle => 'Bize kendinizden bahsedin';

  @override
  String get onboardingYourName => 'Adınız *';

  @override
  String get onboardingNamePlaceholder => 'Adınızı girin';

  @override
  String get onboardingGender => 'Cinsiyet *';

  @override
  String get onboardingGenderFemale => 'Kadın';

  @override
  String get onboardingGenderMale => 'Erkek';

  @override
  String get onboardingGenderOther => 'Diğer';

  @override
  String get onboardingGenderPreferNotToSay => 'Belirtmek istemiyorum';

  @override
  String get onboardingContinue => 'Devam et';

  @override
  String get onboardingCreateBirthChart => 'Doğum haritanızı oluşturun';

  @override
  String get onboardingCompleteFailed =>
      'Profiliniz tamamlanamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get onboardingConsentTitle => 'Başlamadan önce';

  @override
  String get onboardingConsentCardTitle => 'Vedik bilgelik ve rehberlik';

  @override
  String get onboardingConsentDescription =>
      'Astara, sideral astroloji sistemine dayalı astrolojik hesaplamalar ve yorumlar sunar.\n\nBu içerikler yalnızca kendinizi anlamanız ve kişisel keşfiniz içindir. Astroloji; tıbbi, hukuki veya finansal danışmanlığın yerini tutmaz.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Bu hesaplamaların nasıl kullanıldığını anlıyorum ve kişisel manevi rehberlik koşullarını kabul ediyorum.';

  @override
  String get onboardingConsentReadOur => 'İnceleyin:';

  @override
  String get onboardingTermsOfService => 'Hizmet Koşulları';

  @override
  String get onboardingConsentAnd => ' ve';

  @override
  String get onboardingPrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get ahaMomentEyebrow => 'Ücretsiz gökyüzü yorumunuz';

  @override
  String get ahaMomentTitle => 'İlk bakışınız';

  @override
  String get ahaMomentQuestionPrefix => 'S:';

  @override
  String get ahaMomentEmpty =>
      'İlk yorumlarınız henüz hazır değil. Devam edip Astara’yı keşfedebilirsiniz.';

  @override
  String get ahaMomentCardTitle => 'Astrolojik yorum';

  @override
  String get ahaMomentContent =>
      'Doğduğunuz anda gökyüzündeki dizilim, ilişkiler ve adanmışlık evinde güçlü bir manevi yolculuk başlattı.\n\nThe Priest’in bilgeliğine göre: “Aradığınız şey de ışık hızıyla sizi arıyor.”';

  @override
  String get onboardingBirthDateTitle => 'Ne zaman doğdunuz?';

  @override
  String get onboardingBirthDateCardTitle => 'Doğum günleri kitabı';

  @override
  String get onboardingAddressTitle => 'Nerede doğdunuz?';

  @override
  String get onboardingAddressCityLabel => 'Doğduğunuz şehir';

  @override
  String get onboardingAddressSearchHint => 'Şehir ara';

  @override
  String get onboardingAddressSelect => 'Seç';

  @override
  String get onboardingAddressSearchLoading => 'Aranıyor...';

  @override
  String get onboardingAddressSearchEmpty => 'Şehir bulunamadı';

  @override
  String get onboardingAddressSearchError => 'Şehirler yüklenemedi';

  @override
  String get onboardingBirthTimeTitle =>
      'Kesin doğum saatinizi biliyor musunuz?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Evet, doğum saatimi biliyorum';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Kesin doğum saati, yükseleninizin ve nakshatralarınızın hesaplanmasını sağlar; etkileşimli Yaşam Haritasının tamamını açar.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Hayır, doğum saatimi bilmiyorum';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Şimdi devam edebilirsiniz. Yaşam Haritanızı açmak için daha sonra Döngüler bölümünde doğum saatinizi bulun ve uygulayın.';

  @override
  String get onboardingBirthTimePickerTitle => 'Saat kaçta doğdunuz?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'ADIM 1/2: ÖN DEĞERLENDİRME';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Doğum saatiniz, yükseleninizi (Lagna) ve diğer harita hesaplamalarını etkiler. Bilgiler ne kadar doğruysa yorumlar da o kadar isabetli olur.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Doğum saatimi bilmiyorum';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Şimdi devam edebilir, daha sonra rektifikasyonla doğum saatinizi netleştirebilirsiniz.';

  @override
  String get onboardingInterestsTitle => 'En çok neye ilgi duyuyorsunuz?';

  @override
  String get onboardingInterestsDescription =>
      'Odaklanmak istediğiniz yaşam alanlarını seçin. Bu seçimler, ilk ücretsiz yorumunuzu şekillendirecek.';

  @override
  String get onboardingInterestsPrompt =>
      'Ana sayfadaki temel odağınız bu olacak.';

  @override
  String get onboardingInterestHealth => 'Sağlık';

  @override
  String get onboardingInterestCareer => 'Kariyer';

  @override
  String get onboardingInterestFinance => 'Finans';

  @override
  String get onboardingInterestSpirituality => 'Maneviyat';

  @override
  String get onboardingInterestLovePartnership => 'Aşk/Partnerlik';

  @override
  String get onboardingInterestFamily => 'Aile';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Yaşam tarzı';

  @override
  String get onboardingReadingVoiceTitle => 'Yorum üslubunuzu seçin';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'Dijital ruh eşi';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Sezgisel, sıcak ve empatik';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Samimi arkadaş';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Sohbet eder gibi ve destekleyici';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Pratik koç';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Eylem odaklı ve doğrudan';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle =>
      'Geleneksel Jyotishi';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Geleneksel Vedik yoruma dayalı';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'Şiirsel anlatıcı';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Öyküleyici, zengin ve sembolik';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Yeni başlayanlara uygun';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Açık ve sade açıklamalar';

  @override
  String get onboardingReadingLengthTitle =>
      'Yorumlar ne kadar ayrıntılı olsun?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Kısa';

  @override
  String get onboardingReadingLengthBriefDescription => 'Hızlı bir genel bakış';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Dengeli';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'Daha derin bir bakış';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Pratik koç';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Eylem odaklı ve doğrudan';

  @override
  String get onboardingTimePickerHour => 'Saat';

  @override
  String get onboardingTimePickerMinute => 'Dakika';

  @override
  String get onboardingTimePickerPeriod => 'Günün bölümü';

  @override
  String get onboardingTimePickerAm => 'ÖÖ';

  @override
  String get onboardingTimePickerPm => 'ÖS';

  @override
  String get onboardingMonthJanuary => 'Ocak';

  @override
  String get onboardingMonthFebruary => 'Şubat';

  @override
  String get onboardingMonthMarch => 'Mart';

  @override
  String get onboardingMonthApril => 'Nisan';

  @override
  String get onboardingMonthMay => 'Mayıs';

  @override
  String get onboardingMonthJune => 'Haziran';

  @override
  String get onboardingMonthJuly => 'Temmuz';

  @override
  String get onboardingMonthAugust => 'Ağustos';

  @override
  String get onboardingMonthSeptember => 'Eylül';

  @override
  String get onboardingMonthOctober => 'Ekim';

  @override
  String get onboardingMonthNovember => 'Kasım';

  @override
  String get onboardingMonthDecember => 'Aralık';

  @override
  String get onboardingDatePickerDay => 'Gün';

  @override
  String get onboardingDatePickerMonth => 'Ay';

  @override
  String get onboardingDatePickerYear => 'Yıl';

  @override
  String get loginTitle => 'Giriş yap';

  @override
  String get loginSubtitle => 'Devam etmek için bir yöntem seçin.';

  @override
  String get loginWelcomeSubtitle => 'Kendinizi derinlemesine anlayın,';

  @override
  String get loginWelcomeSubtitleEmphasis => 'hiç olmadığı kadar';

  @override
  String get loginSignUpWithApple => 'Apple ile kaydol';

  @override
  String get loginSignUpWithGoogle => 'Google ile kaydol';

  @override
  String get loginSignUpWithFacebook => 'Facebook ile kaydol';

  @override
  String get loginContinueWithGoogle => 'Google ile devam et';

  @override
  String get loginContinueWithFacebook => 'Facebook ile devam et';

  @override
  String get loginContinueWithApple => 'Apple ile devam et';

  @override
  String get loginTermsAgreement =>
      'Hizmet Koşullarını ve Gizlilik Politikasını kabul ediyorum';

  @override
  String get loginTermsRequired =>
      'Devam etmek için lütfen koşulları kabul edin';

  @override
  String get loginFailedGeneric => 'Giriş yapılamadı. Lütfen tekrar deneyin.';

  @override
  String get deepenYourCosmicJourneyTitle =>
      'Kozmik yolculuğunuzu derinleştirin';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Derinlemesine metafizik hesaplamalara ve günlük burç yorumlarına erişin.';

  @override
  String get proAskPriestDaily => 'The Priest’e her gün 8 soru sorun';

  @override
  String get proExplorePersonalProfiles =>
      'Toplam 4 Sinastri profili kaydedin (1 ücretsiz + Pro ile 3 ek profil)';

  @override
  String get proDiscoverSynastry => 'Sinastriyle ilişki dinamiklerini keşfedin';

  @override
  String get proFreeBirthChartRectification =>
      'Ücretsiz rektifikasyonla doğum haritanızı netleştirin';

  @override
  String get lifetimeAskPriestDaily => 'The Priest’e her gün 10 soru sorun';

  @override
  String get lifetimeExploreProfiles => '8 adede kadar profili keşfedin';

  @override
  String get lifetimePayOnceForever => 'Bir kez ödeyin. Süresiz keşfedin.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Sinastriyle daha derin bağları keşfedin';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Ücretsiz rektifikasyonla doğum haritanızı netleştirin';

  @override
  String get planTypeMonthly => 'Aylık';

  @override
  String get planTypeAnnual => 'Yıllık';

  @override
  String get billedMonthly => 'Aylık faturalandırılır';

  @override
  String get billedAnnual => 'Yıllık faturalandırılır';

  @override
  String get proAstrologer => 'Pro Astrolog';

  @override
  String startWithProTrial(int days) {
    return 'Pro ile başlayın ($days günlük deneme)';
  }

  @override
  String get trialCancelAnytime =>
      'Taahhüt yok. Denemeyi istediğiniz zaman ayarlardan iptal edin.';

  @override
  String get continueWithFree => 'Ücretsiz devam et';

  @override
  String get paywallTitle => 'Kozmik yolculuğunuzu derinleştirin';

  @override
  String get paywallBenefit1Title => 'Sınırsız erişim';

  @override
  String get paywallBenefit1Description => 'Tüm özellikleri sınırsız kullanın.';

  @override
  String get paywallBenefit2Title => 'Reklamsız';

  @override
  String get paywallBenefit2Description =>
      'Dikkatiniz dağılmadan uygulamanın keyfini çıkarın.';

  @override
  String get paywallBenefit3Title => 'Öncelikli destek';

  @override
  String get paywallBenefit3Description =>
      'İhtiyacınız olduğunda daha hızlı yardım alın.';

  @override
  String get paywallBenefit4Title => 'Erken erişim';

  @override
  String get paywallBenefit4Description =>
      'Yeni özellikleri herkesten önce deneyin.';

  @override
  String get paywallCta => 'Abone ol';

  @override
  String paywallAnnualSavings(String amount) {
    return '$amount tasarruf edin';
  }

  @override
  String get paywallRestore => 'Geri yükle';

  @override
  String get paywallPurchaseSuccess => 'Her şey hazır!';

  @override
  String get paywallPurchaseFailed =>
      'Satın alma başarısız oldu. Lütfen tekrar deneyin.';

  @override
  String get paywallNoPurchases => 'Geri yüklenecek satın alma yok.';

  @override
  String get apiErrorNetwork => 'İnternet bağlantısı yok.';

  @override
  String get apiErrorTimeout =>
      'İstek zaman aşımına uğradı. Lütfen tekrar deneyin.';

  @override
  String get apiErrorServer => 'Sistemimizde bir sorun oluştu.';

  @override
  String get apiErrorUnauthorized => 'Lütfen yeniden giriş yapın.';

  @override
  String get apiErrorForbidden => 'Bu işlemi yapma yetkiniz yok.';

  @override
  String get apiErrorNotFound => 'Aradığınız şey bulunamadı.';

  @override
  String get apiErrorValidation => 'Lütfen işaretli alanları kontrol edin.';

  @override
  String get apiErrorRateLimited =>
      'Çok fazla istek gönderildi. Lütfen biraz sonra tekrar deneyin.';

  @override
  String get apiErrorGeneric => 'Bir sorun oluştu.';

  @override
  String get welcomeGivingJourneyTitle => 'Paylaşma yolculuğunuza başlayın';

  @override
  String get apiErrorConflict =>
      'Bu işlem mevcut durumla çakışıyor. Lütfen yenileyip tekrar deneyin.';

  @override
  String get apiErrorLocked =>
      'Bu işlem geçici olarak kilitli. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Oturumunuz sonlandırıldı. Lütfen yeniden giriş yapın.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Bu hesap siliniyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Bu giriş yöntemi zaten başka bir hesaba bağlı.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Bu oturum artık geçerli değil. Lütfen tekrar deneyin.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Bu giriş yöntemi zaten başka bir hesapla ilişkilendirilmiş.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Hesabınız şu anda bu özelliğe erişemiyor.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Çok fazla hatalı deneme nedeniyle günlüğünüz geçici olarak kilitlendi. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Sosyal hesapla girişiniz doğrulanamadı. Lütfen yeniden giriş yapın.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Oturumunuzun süresi doldu. Lütfen yeniden giriş yapın.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Oturumunuza artık erişilemiyor. Lütfen yeniden giriş yapın.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Bu sosyal hesap zaten başka bir hesaba bağlı.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Tek giriş yönteminizi kaldıramazsınız. Önce başka bir giriş yöntemi ekleyin.';

  @override
  String get apiErrorNoPurchases => 'Geri yüklenecek satın almanız yok.';

  @override
  String get apiErrorPaymentUnsupported => 'Bu ödeme yöntemi desteklenmiyor.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Bu satın alma doğrulanamadı. Lütfen tekrar deneyin.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Bu satın alma artık etkin değil.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Satın alınan ürün seçilen planla eşleşmiyor.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Bu satın almaya ait abonelik planı bulunamadı.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Çok fazla satın alma doğrulama denemesi yapıldı. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Ödeme hizmeti geçici olarak kullanılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorPaymentInvalid => 'Ödeme bilgileri doğrulanamadı.';

  @override
  String get apiErrorPaymentPending =>
      'Satın almanız hâlâ işleniyor. Lütfen biraz sonra tekrar deneyin.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Satın almanız etkinleştirilemedi. Lütfen tekrar deneyin.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Bu abonelik zaten başka bir hesaba bağlı.';

  @override
  String get apiErrorAffirmationLimit =>
      'Bugünkü olumlama yenileme sınırına ulaştınız.';

  @override
  String get apiErrorPremiumRequired =>
      'Bu özellik için Premium abonelik gerekiyor.';

  @override
  String get apiErrorQuotaExceeded =>
      'Mevcut kullanım sınırına ulaştınız. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Hikâye sınırınıza ulaştınız.';

  @override
  String get apiErrorResourceNotFound =>
      'Bu öğe bulunamadı veya artık kullanılamıyor.';

  @override
  String get apiErrorInvalidResourceState =>
      'Öğenin mevcut durumunda bu işlem kullanılamıyor.';

  @override
  String get apiErrorTooManyGoals => 'En fazla 3 hedef seçebilirsiniz.';

  @override
  String get apiErrorGoalTooLong => 'Bu hedef çok uzun. Lütfen kısaltın.';

  @override
  String get apiErrorContentTooShort => 'Lütfen en az 50 karakter girin.';

  @override
  String get apiErrorStorage =>
      'Bu dosya yüklenemedi veya dosyaya erişilemedi. Lütfen tekrar deneyin.';

  @override
  String get apiErrorAiUnavailable =>
      'Yorum hizmeti geçici olarak kullanılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get apiErrorJobDispatch =>
      'Bu istek başlatılamadı. Lütfen tekrar deneyin.';

  @override
  String get journalPinSetupTitle => 'Yeni PIN oluşturun';

  @override
  String get journalPinSetupDescription =>
      'Günlüğünüzü gizli tutmak için 6 haneli bir PIN seçin.';

  @override
  String get journalPinConfirmTitle => 'PIN kodunuzu doğrulayın';

  @override
  String get journalPinConfirmDescription =>
      'Doğru olduğundan emin olmak için PIN kodunuzu tekrar girin.';

  @override
  String get journalPinRequiredHint =>
      'Günlüğü her açtığınızda PIN kodunuz istenir.';

  @override
  String get journalPinMismatchError =>
      'PIN kodları eşleşmiyor. Lütfen tekrar deneyin.';

  @override
  String get journalPinSetupFailedError =>
      'PIN kodunuz oluşturulamadı. Lütfen tekrar deneyin.';

  @override
  String get journalPinDeleteSemantics => 'Rakamı sil';

  @override
  String get journalEnterPinTitle => 'PIN kodunuzu girin';

  @override
  String get journalEnterPinDescription =>
      'Günlüğünüzün kilidini açmak için PIN kodunuzu girin';

  @override
  String get journalSecureLedgerTitle => 'Günlük güvenliği';

  @override
  String get journalProtectedTitle => 'Günlüğünüz korunuyor';

  @override
  String get journalProtectedDescription =>
      'PIN kodunuz oluşturuldu. Özel düşünceleriniz artık koruma altında.';

  @override
  String get journalProtectedCta => 'Günlüğü görüntüle';

  @override
  String get journalLockedAppBarTitle => 'Erişim askıya alındı';

  @override
  String get journalLockedTitle => 'Günlük kilitli';

  @override
  String get journalLockedCountdownLabel =>
      'Çok fazla hatalı deneme yapıldı. Lütfen bekleyin:';

  @override
  String get journalLockedDescription =>
      'Güvenliğiniz için günlüğe erişim geçici olarak kilitlendi.';

  @override
  String get journalLockedBackHome => 'Ana sayfaya dön';

  @override
  String get journalForgotPin => 'PIN kodunuzu mu unuttunuz?';

  @override
  String get journalResetPinAppBarTitle => 'Günlük PIN kodunu sıfırla';

  @override
  String get journalResetPinTitle => 'PIN kodunuzu sıfırlayın';

  @override
  String get journalResetPinDescription =>
      'Yeni bir PIN oluşturmak için yeniden giriş yapın. Mevcut PIN kodunuz değiştirilecek.';

  @override
  String get journalResetPinWarning =>
      'Gizliliğiniz için eski PIN kodunuz değiştirildikten sonra geri alınamaz.';

  @override
  String get journalPinWrongError => 'PIN kodu yanlış. Lütfen tekrar deneyin.';

  @override
  String get journalReauthAccountMismatchError =>
      'Bu giriş başka bir hesaba ait. Kilidini açmak istediğiniz günlüğün hesabıyla giriş yapın.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString deneme kaldı',
      one: '1 deneme kaldı',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'The Priest günlüğünüzü okuyabilsin';

  @override
  String get journalAiOptinSubtitle =>
      'Yazdıklarınızla yorumları size özel hâle getirir.';

  @override
  String get journalAiOptinConsentTitle =>
      'The Priest günlüğünüzü okuyabilsin mi?';

  @override
  String get journalAiOptinConsentDescription =>
      'Yorumları size özel hâle getirmek için The Priest’in günlüğünüzü okumasına izin veriyor musunuz? Bunu istediğiniz zaman kapatabilirsiniz.';

  @override
  String get journalAiOptinConsentAccept => 'İzin ver';

  @override
  String get journalAiOptinConsentDecline => 'Şimdi değil';

  @override
  String get journalChangePinTitle => 'Günlük PIN kodunu değiştir';

  @override
  String get journalChangePinCurrentStep => 'Mevcut PIN kodunuzu girin';

  @override
  String get journalChangePinCurrentDescription =>
      'Yeni bir PIN seçmeden önce kimliğinizi doğrulayın.';

  @override
  String get journalChangePinUpdatedTitle => 'Günlük PIN kodu güncellendi';

  @override
  String get journalChangePinUpdatedDescription =>
      'Günlüğünüz artık yeni PIN kodunuzla korunuyor.';

  @override
  String get journalChangePinUpdatedCta => 'Tamam';

  @override
  String get journalChangePinMismatchError =>
      'PIN kodları eşleşmiyor. Yeni PIN kodunuzu tekrar girin.';

  @override
  String get journalChangePinWrongCurrentError => 'Mevcut PIN kodunuz yanlış.';

  @override
  String get journalChangePinSuccess => 'Günlük PIN kodunuz değiştirildi.';

  @override
  String get journalChangePinForgotCta => 'PIN kodunuzu mu unuttunuz?';

  @override
  String get journalReauthExpiredError =>
      'Bu girişin doğrulanması çok uzun sürdü. PIN kodunuzu sıfırlamak için yeniden giriş yapın.';

  @override
  String get journalEmptyTitle => 'Günlüğünüz sizi bekliyor.';

  @override
  String get journalEmptyDescription =>
      'Düşüncelerinizi, duygularınızı, rüyalarınızı veya izlenimlerinizi kaydedin. Her yazı, kişisel yolculuğunuzun bir parçası olur.';

  @override
  String get journalEmptyCta => 'İlk günlük yazınızı yazın';

  @override
  String get journalCalendarDayEmpty => 'Bu güne ait yazı yok.';

  @override
  String get journalLockedPromptMessage =>
      'Bu özelliğe erişmek için lütfen PIN kodunuzu girin.';

  @override
  String get journalLockedPromptCta => 'PIN gir';

  @override
  String get journalLoadFailedMessage => 'Günlüğünüz yüklenemedi.';

  @override
  String get journalRetryCta => 'Tekrar dene';

  @override
  String get journalCalendarWeekdaySu => 'Paz';

  @override
  String get journalCalendarWeekdayMo => 'Pzt';

  @override
  String get journalCalendarWeekdayTu => 'Sal';

  @override
  String get journalCalendarWeekdayWe => 'Çar';

  @override
  String get journalCalendarWeekdayTh => 'Per';

  @override
  String get journalCalendarWeekdayFr => 'Cum';

  @override
  String get journalCalendarWeekdaySa => 'Cmt';

  @override
  String get journalCalendarDayEntriesEmpty => 'Bu güne ait yazı yok.';

  @override
  String get journalComposeWriteTitle => 'Günlük yaz';

  @override
  String get journalComposeEditTitle => 'Günlüğü düzenle';

  @override
  String get journalComposeSave => 'Kaydet';

  @override
  String get journalComposeTitlePlaceholder => 'Başlık';

  @override
  String get journalComposeBodyPlaceholder => 'Aklınızdan geçenleri yazın...';

  @override
  String get journalDetailTitle => 'Günlüğü görüntüle';

  @override
  String get journalDetailEditCta => 'Günlüğü düzenle';

  @override
  String get journalDeleteConfirmTitle => 'Yazı silinsin mi?';

  @override
  String get journalDeleteConfirmDescription =>
      'Bu yazı günlüğünüzden kalıcı olarak silinecek. Bu işlem geri alınamaz.';

  @override
  String get journalDeleteConfirmCancelCta => 'İptal';

  @override
  String get journalDeleteConfirmCta => 'Sil';

  @override
  String get journalSaveConfirmTitle => 'Günlük kaydedildi';

  @override
  String get journalSaveConfirmDescription =>
      'Düşüncelerinize ne zaman dönmek isterseniz yazınız hazır.';

  @override
  String get journalSaveConfirmSaveCta => 'Günlüğü görüntüle';

  @override
  String get journalSaveConfirmDiscardCta => 'Listeye dön';

  @override
  String get journalCancelTitle => 'Bu günlük yazısı silinsin mi?';

  @override
  String get journalCancelDescription =>
      'Bu yazıdan vazgeçerseniz kaydedilmemiş değişiklikleriniz kaybolacak.';

  @override
  String get journalCancelKeepWritingCta => 'Yazmaya devam et';

  @override
  String get journalCancelDiscardCta => 'Yazıdan vazgeç';

  @override
  String get journalSaveSuccessMessage => 'Günlüğünüz kaydedildi.';

  @override
  String get journalBodyCannotBeEmpty => 'Günlük içeriği boş olamaz.';

  @override
  String get journalTitleCannotBeEmpty => 'Günlük başlığı boş olamaz.';

  @override
  String get deleteJournalLabel => 'Günlüğü sil';

  @override
  String get conversationAskTitle => 'The Priest’e sor';

  @override
  String get conversationAskDescription =>
      'Merak ettiklerinizi paylaşın. The Priest, içgörü ve yol gösterici bilgiler sunmak için haritanızı inceleyecek.';

  @override
  String get conversationAskPlaceholder => 'Sorunuzu sorun...';

  @override
  String get conversationAskQuotaExhausted =>
      'Bugünkü tüm soru haklarınızı kullandınız. Lütfen yarın tekrar gelin.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'The Priest için bugünkü tüm soru haklarınızı kullandınız';

  @override
  String get conversationAskQuotaUpgrade =>
      'The Priest’le konuşmak ve size özel rehberlik almak için Astara Pro’ya geçin.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Bugün kalan soru: $remaining/$total';
  }

  @override
  String get conversationAskSuggestions => 'Ne soracağınızı bilmiyor musunuz?';

  @override
  String get conversationAskSendSemantics => 'Soruyu gönder';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Geçmiş, okunmamış yanıt var';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Hedefime ulaşmak için bugün mesaj atmalı mıyım yoksa yüz yüze mi görüşmeliyim?';

  @override
  String get conversationGuideTravelOrSave =>
      'Yakın zamanda seyahat etmeli miyim yoksa para mı biriktirmeliyim?';

  @override
  String get conversationGuideExReturn => 'Eski sevgilim geri dönebilir mi?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Geçmiş';

  @override
  String get conversationQuestionsTitle => 'Soru';

  @override
  String get askLetterListTitle => 'Mektuplarınız';

  @override
  String get askLetterListSubtitle => 'Vedik rehberlik gelen kutusu';

  @override
  String get askLetterListToday => 'Bugün';

  @override
  String get askLetterListYesterday => 'Dün';

  @override
  String get askLetterListEmpty => 'Mektuplarınız burada görünecek.';

  @override
  String get askLetterListComposeSemantics => 'The Priest’e sor';

  @override
  String get conversationListEmptyTitle => 'Posta kutunuz sessiz.';

  @override
  String get conversationListEmptyDescription =>
      'The Priest’den yanıt almak için ilk sorunuzu gönderin.';

  @override
  String get conversationListStartAsking => 'Sormaya başlayın';

  @override
  String get conversationSuggestionTopicGeneral => 'Genel';

  @override
  String get conversationSuggestionTopicSelf => 'Kendim';

  @override
  String get conversationSuggestionTopicLove => 'Aşk';

  @override
  String get conversationSuggestionTopicSocial => 'Sosyal yaşam';

  @override
  String get conversationSuggestionTopicWork => 'İş';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Bu hafta beklenmedik nelerle karşılaşabilirim ve bunlara nasıl hazırlanabilirim?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Bugün önemli bir işim var. Hangi enerji beni destekliyor?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'En iyi günlerimi değerlendirmek için haftamı nasıl planlamalıyım?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Yarının iyi geçmesi için odaklanmam gereken tek şey ne?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Bu haftamın ana konusu ne ve dikkatimi nereye yöneltmeliyim?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Yılın geri kalanına baktığımızda dönüm noktalarım nerede?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Hayatımla ilgili önemli bir kararı değerlendiriyorum. Bunu en açık zihinle ne zaman ele alabilirim?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Biraz uzaklaşmak istiyorum. Yılın hangi dönemi seyahat için en uygun?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Yeni bir şehirde yeni bir başlangıç yapmayı düşünüyorum. Zamanlama doğru mu?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Kendi evime yerleşmeden önce neleri düşünmeliyim?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Büyük bir alışveriş yapmayı düşünüyorum. Şimdi almalı mıyım, yoksa beklemeli miyim?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Görünüşümü yenilemek istiyorum. Değişim için uygun bir zaman mı?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Hayatımın hangi dönemi en çok gelişim ve karşılık bulma potansiyeli taşıyor?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Sürekli aynı durumla karşılaşıyorum. Hangi kalıbı kırmam gerekiyor?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Zor bir dönemden geçiyorum. Toparlanmama ne yardımcı olur?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Şu anda hayatımda çok şey değişiyor. Neye tutunabilirim?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'İşler benim için iyi gidiyor. Bu güzel dönemi nasıl koruyabilirim?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Dün gece gördüğüm bir rüya hâlâ aklımda. Nasıl bir mesaj taşıyor olabilir?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Bu hafta hangi küçük ritüeller veya uğurlu semboller enerjimi yükseltebilir?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Bu yıl benden ne öğrenmemi istiyor?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Her gün üstlendiğim rollerin ötesinde, özümde ben kimim?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Hangi doğal yeteneklerimi yeterince kullanmıyorum ve hangi alışkanlıklar beni engelliyor?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Kendime daha çok güvenmeme ve olduğum kişi olarak sağlam durmama ne yardımcı olur?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Kendimde sevmekte zorlandığım yanlar var. Onlarla nasıl barışabilirim?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Hayatımın hangi alanı bir sonraki gelişim adımına hazır?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Bana gerçekten neşe veren şey ne ve ona nasıl daha çok yer açabilirim?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Seçimlerimi fazla düşünüyorum. Nasıl daha rahat karar verebilirim?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Sezgilerimle korkularımı nasıl ayırt edebilirim?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Hangi sessiz uygulama zihnimi en çok sakinleştirir?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Günün hangi saatinde kendimi doğal olarak en dengede hissederim?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Ruh hâlim bir yükselip bir düşüyor. Günden güne dengemi korumama ne yardımcı olur?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Bir şeyler yapacak enerjim azaldı. Motivasyonumu nasıl yeniden bulabilirim?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Yetişmem gereken her şeyin ağırlığını hissediyorum. Yükümü nasıl hafifletebilirim?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Son zamanlarda yönümü kaybettim. Yeniden bulmama hangi küçük adım yardımcı olabilir?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Gergin bir günün ardından benim için en sağlıklı rahatlama yolu ne?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Hangi günlük rutin kendimi en iyi hissetmeme yardımcı olur?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Parayla ilişkimin altında aslında ne yatıyor?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Doğum haritam duygusal ihtiyaçlarım hakkında ne söylüyor?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Hata yaptığımda kendime nasıl daha şefkatli davranabilirim?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Hangi öz bakım alışkanlıkları haritama en uygun?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Hayatımın hangi dönemi derin bir aşk bulmaya en açık?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Önümüzdeki aylarda aşk kapımı çalacak mı?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Önümüzdeki on iki ayda aşk hayatımda beni neler bekliyor?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Doğru kişiyi bulmamı ne engelliyor olabilir?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Çevremde fark etmediğim duygular besleyen biri olabilir mi?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Yeni tanıştığım biri ilgimi çekti. Bu bağı keşfetmeye değer mi?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Gelecekteki partnerim şimdiden çevremde olabilir mi?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Birine karşı duygularımı saklıyorum. Nasıl açılmalıyım?';

  @override
  String get conversationSuggestionLoveDate =>
      'Nasıl bir buluşma gerçek bir bağ kurmama yardımcı olur?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Bir hayat arkadaşında hangi özellikleri aramalıyım?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Partnerimle hangi noktalarda doğal olarak anlaşıyoruz, nerelerde çatışıyoruz?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Birbirimize nasıl daha çok yakınlaşıp daha derin bir bağ kurabiliriz?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Hangi alışkanlıklar ilişkime fark ettirmeden zarar verebilir?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Partnerimle ikimizin de istediği bir gelecek hayalini paylaşıyor muyuz?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Son zamanlarda aramızdaki şeyler değişmiş gibi. Partnerimle yeniden nasıl bağ kurabilirim?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Yakınlığımız bir artıp bir azalıyor. Bu gelgitlerin arkasında ne var?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Birlikte yaşamaya hazır mıyız?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Evlilik ne zaman hayatımın bir parçası olabilir?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Son ilişkim, aşkta neye ihtiyaç duyduğum hakkında bana ne öğretebilir?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Ayrılığın acısını hâlâ hissediyorum. İyileşmeme ne yardımcı olur?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Hayatımdaki hangi ilişkiler beni destekliyor, hangileri beni tüketiyor?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Başkaları beni sık sık hayal kırıklığına uğratıyor. Beklentilerim gerçekçi mi?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'İnsanlar benimle ilk tanıştığında beni nasıl görüyor?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Bir buluşmaya davet edildim. Gitmeye değer mi?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Arkadaşlarımla para konularını dostluğumuza zarar vermeden nasıl ele alabilirim?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Desteğe ihtiyacım var ama istemekte zorlanıyorum. Nasıl yardım isteyebilirim?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Ailemin benim için düşündüğü hayat bana uymuyor. Kendi yolumu onlara nasıl anlatabilirim?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Nasıl daha kolay yeni arkadaşlar edinebilirim?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Arkadaşlıkta en çok nasıl insanlarla uyum sağlarım?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Önem verdiğim insanlara nasıl daha iyi bir arkadaş olabilirim?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Yakın bir arkadaşımla aramız bozuldu. İlişkimizi nasıl düzeltebiliriz?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Ailemle ilişkimi nasıl iyileştirebilirim?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Akrabalarımla veya eşimin ailesiyle yaşadığım gerginliği nasıl yönetmeliyim?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Sevdiklerimi incitmeden nasıl sınır koyabilirim?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Etrafım insanlarla doluyken bile neden bazen yalnız hissediyorum?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Düşüncelerimi ve duygularımı başkalarına nasıl daha açık ifade edebilirim?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Biri bana ilgi gösteriyor ama ben aynı şeyleri hissetmiyorum. Onu incitmeden nasıl söyleyebilirim?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Yeni bir topluluğa, kulübe veya gruba katılmak için uygun bir zaman mı?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Aile buluşması veya eski arkadaşlarla bir araya gelmek için uygun zaman ne?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Çevremdeki insanlara ve topluluğa nasıl katkıda bulunabilirim?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Bu yıl kariyerimde ilerlemek için ne yapabilirim?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Zam istemek için uygun bir zaman mı?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Şu anki işim beni artık heyecanlandırmıyor. Nasıl bir iş bana anlamlı gelir?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'İşimde kalmakla ayrılmak arasında kararsızım. Neleri değerlendirmeliyim?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Bir sonraki iş arayışımın sorunsuz geçmesi için ne yapabilirim?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Yöneticimle nasıl daha iyi bir iş ilişkisi kurabilirim?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Daha büyük bir görev teklif edildi ama ekibimin tepkisinden endişeliyim. Nasıl yaklaşmalıyım?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Doğal liderlik tarzım ne ve ekibimin en iyi yönlerini nasıl ortaya çıkarabilirim?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'İş yerinde fikirlerimin duyulmasını nasıl sağlayabilirim?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Kariyerimin bu yılki genel yönü ne?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Doğal yeteneklerime nasıl bir iş uygun?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Kendi işimin patronu olmak için gerekenlere sahip miyim?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Bir iş fikrim var. Hayata geçirmek için doğru zaman mı?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Tanıdığım biriyle iş ortaklığı kurmadan önce neleri değerlendirmeliyim?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'İşim durgun bir dönemden geçiyor. Yeniden canlanmasına ne yardımcı olur?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Yeniden eğitim almak kariyerime aradığım ivmeyi kazandırır mı?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Zihnimin işleyişine uygun biçimde nasıl ders çalışabilirim?';

  @override
  String get conversationSuggestionWorkExam =>
      'Önemli bir sınav yaklaşıyor. Nasıl sakin kalıp elimden gelenin en iyisini yapabilirim?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Para konusunda daha güvende hissetmeme hangi adımlar yardımcı olur?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Biraz para biriktirdim. Birikimimi artırmaya nasıl yaklaşmalıyım?';

  @override
  String get conversationComposeDescription =>
      'Aklınızdakileri paylaşın. The Priest, haritanızdan yararlanarak konuyu anlamlandırmanıza yardımcı olacak ve yol gösterecek.';

  @override
  String get conversationComposePlaceholder => 'Sorunuzu girin...';

  @override
  String get conversationComposeQuoteLabel => 'The Priest’e soruluyor';

  @override
  String get conversationComposeQuoteDismiss => 'Alıntıyı kaldır';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Alıntı: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Konuşmalar yüklenemedi.';

  @override
  String get conversationListErrorDescription =>
      'Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get conversationListRetry => 'Tekrar dene';

  @override
  String get conversationComposeLocationUnavailable =>
      'Mevcut konumunuz belirlenemedi. Konum erişimini açıp tekrar deneyin.';

  @override
  String get conversationDetailYourLabel => 'Siz';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest okuyor';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Yol gösterici bilgiler sunmak için haritanız inceleniyor';

  @override
  String get conversationWaitingReviewingShared =>
      'Paylaştıklarınız daha yakından inceleniyor';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Sizin için önemli olanlar araştırılıyor';

  @override
  String get conversationWaitingConnectingInformation =>
      'Verdiğiniz bilgiler birbiriyle ilişkilendiriliyor';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Sorunuz farklı açılardan değerlendiriliyor';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Önemli noktalar bir araya getiriliyor';

  @override
  String get conversationWaitingPreparingAnswer => 'Yanıtınız hazırlanıyor';

  @override
  String get conversationWaitingReadingChart => 'Doğum haritanız okunuyor';

  @override
  String get conversationWaitingQuestionInChart =>
      'Sorunuz haritanız çerçevesinde ele alınıyor';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Doğum haritanızdaki öğeler ilişkilendiriliyor';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Haritanızdaki ilgili bağlantılar bulunuyor';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Doğum haritanızdaki belirgin konular inceleniyor';

  @override
  String get conversationWaitingChartAndInterest =>
      'Haritanız sizin için önemli olanlarla ilişkilendiriliyor';

  @override
  String get conversationWaitingChartPerspectives =>
      'Doğum haritanızda farklı bakış açıları aranıyor';

  @override
  String get conversationWaitingChartConsiderations =>
      'Haritanızda değerlendirebileceğiniz noktalar inceleniyor';

  @override
  String get conversationWaitingDistillingUseful =>
      'Size yararlı olabilecek noktalar belirleniyor';

  @override
  String get conversationWaitingConnectingContext =>
      'Bakış açıları durumunuzla ilişkilendiriliyor';

  @override
  String get conversationWaitingClearExplanation =>
      'Açık ve anlaşılır bir anlatım hazırlanıyor';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Bakış açıları ve öneriler bir araya getiriliyor';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Paylaştıklarınıza uygun öneriler değerlendiriliyor';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Yanıtınızın ana noktaları düzenleniyor';

  @override
  String get conversationDetailIncomplete => 'Tamamlanmamış yanıt';

  @override
  String get conversationDetailGenerationFailed => 'Yanıt oluşturulamadı.';

  @override
  String get conversationDetailRetryGeneration => 'Yeniden sor';

  @override
  String get conversationDetailReconnecting =>
      'Yeniden bağlanmaya çalışılıyor...';

  @override
  String get conversationDetailOffline =>
      'Kaydedilmiş mesajları görüntülüyorsunuz. En son yanıtı yüklemek için yeniden bağlanın.';

  @override
  String get conversationDetailLoadingOlder => 'Eski mesajlar yükleniyor';

  @override
  String get conversationDetailRetryOlder => 'Tekrar dene';

  @override
  String get conversationDetailJumpToLatest => 'En son mesaja git';

  @override
  String get conversationDetailLoadErrorTitle => 'Bu konuşma yüklenemedi.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get conversationDetailRetry => 'Tekrar dene';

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
  String get settingsAstrologySystemTitle => 'Astroloji sistemi';

  @override
  String get settingsNotificationsTitle => 'Bildirimler';

  @override
  String get settingsNotificationsStatusChecking => 'Kontrol ediliyor…';

  @override
  String get settingsNotificationsStatusEnabled => 'Etkin';

  @override
  String get settingsNotificationsStatusProvisional => 'Geçici izin';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Ayarlanmadı';

  @override
  String get settingsNotificationsStatusDisabled => 'Kapalı';

  @override
  String get settingsNotificationsStatusUnavailable => 'Kullanılamıyor';

  @override
  String get westernDescription =>
      'Batı yaklaşımıyla güncellenen sideral astroloji. Bireysel kişiliğe, duygusal derinliğe, ilişkilere ve gezegen etkileşimlerine odaklanır';

  @override
  String get westernSystemName => 'Sideral astroloji';

  @override
  String get vedicDescription =>
      'Nakshatralara, dashalara, yaşam döngülerine ve önemli konuların zamanlamasına odaklanan Vedik astroloji (Jyotish)';

  @override
  String get settingsReadingVoiceTitle => 'Yorum üslubu';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Şiirsel anlatıcı';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Kozmik yorumunuza yön verecek arketipi seçin';

  @override
  String get settingsReadingDepthTitle => 'Yorum derinliği';

  @override
  String get settingsReadingDepthBalanced => 'Dengeli';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Yaşam Haritanızın manevi ayrıntı düzeyini belirleyin';

  @override
  String get settingsJournalSecurityPinTitle => 'Günlük güvenlik PIN kodu';

  @override
  String get settingsJournalSecurityPinCreate => 'PIN oluştur';

  @override
  String get settingsJournalSecurityPinChange => 'PIN değiştir';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'ABONELİK VE CÜZDAN';

  @override
  String get settingsCurrentSubscriptionTitle => 'Mevcut abonelik';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Ücretsiz (Etkin)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (Etkin)';

  @override
  String get settingsRestorePurchasesTitle => 'Satın almaları geri yükle';

  @override
  String get settingsLegalsSectionTitle => 'YASAL';

  @override
  String get settingsTermsAndConditionsTitle => 'Hüküm ve Koşullar';

  @override
  String get settingsPrivacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get settingsLogoutTitle => 'Çıkış yap';

  @override
  String get settingsDeleteAccountTitle => 'Hesabı sil';

  @override
  String get settingsLanguageTitle => 'Dil';

  @override
  String get settingsLanguageOptionEnglish => 'İngilizce';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnamca';

  @override
  String get somethingWentWrong => 'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get updateSuccess => 'Güncellendi.';

  @override
  String get logoutConfirmTitle => 'Şimdilik çıkış yapmak ister misiniz?';

  @override
  String get logoutConfirmDescription =>
      'İstediğiniz zaman yeniden giriş yapabilirsiniz. Günlüğünüz, yorumlarınız ve yolculuğunuz güvende kalacak.';

  @override
  String get logoutConfirmStay => 'Kal';

  @override
  String get deleteAccountConfirmTitle => 'Hesabınız silinsin mi?';

  @override
  String get deleteAccountConfirmDescription =>
      'Hesabınız şimdi devre dışı bırakılacak ve 30 gün sonra kalıcı olarak silinecek. Silme işlemini iptal etmek için bu süre dolmadan giriş yapıp yeniden etkinleştirmeyi onaylayın. 30 gün sonra şunları kaybedeceksiniz:';

  @override
  String get deleteAccountJournalData =>
      'Tüm kişisel günlük yazıları ve notlar';

  @override
  String get deleteAccountAskHistory => 'Astrolojik sorularınızın tüm geçmişi';

  @override
  String get deleteAccountSubscriptionData => 'Abonelik verileri';

  @override
  String get deleteAccountPermanently => 'Hesabı 30 gün sonra sil';

  @override
  String get reactivateAccountTitle => 'Hesabınız yeniden etkinleştirilsin mi?';

  @override
  String get reactivateAccountDescription =>
      'Hesabınız silinmek üzere planlandı. Devam ederseniz hesabınız yeniden etkinleşecek, silme isteği iptal edilecek ve 30 günlük geri sayım duracak. Günlüğünüz ve yorumlarınız erişilebilir kalacak.';

  @override
  String get reactivateAccountConfirm => 'Yeniden etkinleştir ve giriş yap';

  @override
  String get reactivateAccountCancel => 'Silme planını koru';

  @override
  String get commonCancel => 'İptal';

  @override
  String get deleteAccountSuccess =>
      'Hesabınız devre dışı bırakıldı ve 30 gün sonra silinmek üzere planlandı.';

  @override
  String get logoutSuccess => 'Çıkış yaptınız.';

  @override
  String get conversationLocationPermissionTitle =>
      'The Priest’e sormak için konuma izin verin';

  @override
  String get conversationLocationPermissionDescription =>
      'Konumunuz, The Priest’in bulunduğunuz yere uygun rehberlik sunmasına yardımcı olur. Sorunuz ve açıklaması burada kayıtlı kalır; konum erişimine izin verene kadar gönderilmez.';

  @override
  String get conversationLocationPermissionAction => 'Konuma izin ver';

  @override
  String get conversationLocationSettingsDescription =>
      'Astara için konum erişimi kapalı. Ayarlardan açıp devam etmek için geri dönün. Sorunuz ve açıklaması, erişim izni verilene kadar burada kalacak.';

  @override
  String get onboardingLocationTitle => 'Başlamadan önce';

  @override
  String get onboardingLocationDescription =>
      'Yorumlarınızı daha doğru hâle getirmek için zaman zaman konumunuzu isteyebiliriz. Konumunuzu hiçbir üçüncü tarafla paylaşmaz veya satmayız.';

  @override
  String get onboardingLocationAllow => 'İzin ver';

  @override
  String get onboardingLocationSkip => 'Şimdilik atla';

  @override
  String get locationPermissionSettingsTitle => 'Konum erişimini açın';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara için konum kapalı. Yorumlarınızın bulunduğunuz yere göre hazırlanması için ayarlardan açın.';

  @override
  String get locationPermissionSettingsOpenAction => 'Ayarları aç';

  @override
  String get locationPermissionSettingsDismiss => 'Şimdi değil';

  @override
  String get notificationPermissionSettingsTitle => 'Bildirimleri açın';

  @override
  String get notificationPermissionSettingsDescription =>
      'Astara için bildirimler kapalı. Güncel kalmak için ayarlardan açın.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Ayarları aç';

  @override
  String get rectificationScreenTitle => 'Doğum saati rektifikasyonu';

  @override
  String get rectificationIntroParagraph1 =>
      'Doğru doğum saati, doğum haritanızın ve Yaşam Haritanızın daha hassas hesaplanmasını sağlar.';

  @override
  String get rectificationIntroParagraph2 =>
      'Yapay zekâmız, mevcut bilgilere en uygun doğum saatini tahmin etmek için geçmişteki önemli yaşam olaylarını karşılaştırır.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'İlk rektifikasyonunuz tamamen ücretsiz.';

  @override
  String get rectificationIntroStartButton => 'Başla';

  @override
  String get rectificationScreeningStepLabel => 'ADIM 1/2: ÖN DEĞERLENDİRME';

  @override
  String get rectificationScreeningTitle => 'Doğum saatinizi biliyor musunuz?';

  @override
  String get rectificationScreeningSubtitle =>
      'Bu bilgi, yapay zekânın doğru analiz yönünü belirlemesine yardımcı olur.';

  @override
  String get rectificationScreeningRangeTitle =>
      'Yalnızca bir saat aralığı biliyorum';

  @override
  String get rectificationScreeningRangeFromLabel => 'Başlangıç';

  @override
  String get rectificationScreeningRangeToLabel => 'Bitiş';

  @override
  String get rectificationScreeningRangeError =>
      'Aralık sıfırdan uzun ve en fazla 4 saat olmalıdır.';

  @override
  String get rectificationScreeningNoteAdd => 'Not ekle';

  @override
  String get rectificationScreeningNoteHide => 'Notu gizle';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Örn: Annem öğle saatlerinde, yaklaşık 11.00 ile 13.00 arasında doğduğumu söyledi.';

  @override
  String get rectificationScreeningContinueButton => 'Devam et';

  @override
  String get rectificationQaStepLabel => 'ADIM 2/2: BİLGİLER';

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
  String get rectificationQaPriestSubtitle => 'Doğum haritanız analiz ediliyor';

  @override
  String get rectificationQaComposerPlaceholder => 'Yanıtınızı girin...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest haritanızı okuyor';

  @override
  String get rectificationQaQuotaExhausted =>
      'Bu ayki rektifikasyon hakkınızı kullandınız. Doğum saatinizi yeniden netleştirmek için lütfen gelecek ay tekrar gelin.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Bu hesabın ücretsiz rektifikasyon hakkını kullandınız. Doğum saatinizi yeniden netleştirmek için Pro’ya geçin.';

  @override
  String get rectificationQaResultLabel => 'Ön sonuç';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Yükselen / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Uygula';

  @override
  String get rectificationQaResultSkipButton => 'Atla';

  @override
  String get rectificationApplySheetTimeLabel => 'Seçilen doğum saati';

  @override
  String get rectificationApplySheetWarning =>
      'Seçtiğiniz saati 2 gün içinde değiştirebilirsiniz. Sonrasında haritanız kilitlenir ve saati netleştirmek için yeni bir rektifikasyon başlatmanız gerekir.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 gün';

  @override
  String get rectificationApplySheetConfirmButton => 'Onayla ve uygula';

  @override
  String get rectificationApplySheetBackButton => 'Geri dön';

  @override
  String get rectificationApplyToastSuccess =>
      'Yaşam Haritası açıldı! Başka bir seçeneğe ücretsiz geçmek için 2 gününüz var.';

  @override
  String get rectificationSwapCountdownLabel => 'Düzenleme için kalan süre';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days gün';
  }

  @override
  String get rectificationSwapExplanation =>
      '2 günlük ücretsiz değişiklik süreniz devam ediyor. Daha fazla ayarlama yapmak isterseniz aşağıdan başka bir seçenek seçin:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '%$score güven düzeyi';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Yeni seçeneği uygula';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'Yoksa baştan mı başlamak istersiniz?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Yeniden rektifikasyon yap';

  @override
  String get currentSubscriptionTitle => 'Aboneliğiniz';

  @override
  String get currentSubscriptionSubtitle =>
      'Planınızı yönetin ve kapsamını görün';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro Aylık';

  @override
  String get currentSubscriptionPlanYearly => 'Pro Yıllık';

  @override
  String get currentSubscriptionStatusActive => 'ETKİN';

  @override
  String get currentSubscriptionStatusGracePeriod => 'EK SÜRE';

  @override
  String get currentSubscriptionStatusBillingRetry => 'ÖDEME YENİDEN DENENİYOR';

  @override
  String get currentSubscriptionStatusExpired => 'SÜRESİ DOLDU';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Sonraki yenileme: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Bitiş tarihi: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ ay';

  @override
  String get currentSubscriptionPerYear => '/ yıl';

  @override
  String get currentSubscriptionThanks =>
      'Pro erişiminiz tamamen etkin. Astara’nın bir parçası olduğunuz için teşekkürler.';

  @override
  String get currentSubscriptionIncludedFeatures =>
      'DAHİL OLAN PRO ÖZELLİKLERİ';

  @override
  String get currentSubscriptionPurchased =>
      'Artık Pro üyesisiniz. Tüm premium özellikler açıldı.';

  @override
  String get vedicProUnlimitedAudioReadings => 'Sınırsız sesli Jyotishi yorumu';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Derinlemesine doğum haritası yorumları';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Öncelikli astrolog desteği ve rehberliği';

  @override
  String get vedicProAdFreeEnvironment => 'Reklamsız deneyim';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Şifreli çevrimdışı günlük yedekleme ve eşitleme';

  @override
  String get journalSignInToReset => 'Sıfırlamak için giriş yap';

  @override
  String get journalResetSuccessTitle => 'PIN kodunuz sıfırlandı';

  @override
  String get journalResetSuccessDescription =>
      'Yeni PIN kodunuz hazır. Artık günlüğünüzü bu kodla açabilirsiniz.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Günlük PIN kodunuz güncellendi. Günlüğünüzün kilidini bir sonraki açışınızda yeni PIN kodunuzu kullanın.';

  @override
  String get journalBackToSettings => 'Ayarlara dön';

  @override
  String get userNotAuthenticated => 'Kullanıcı kimliği doğrulanmadı';

  @override
  String get commonSendFailedRetry => 'Gönderilemedi, tekrar deneyin';

  @override
  String get commonSending => 'Gönderiliyor';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat',
      one: '1 saat',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Kozmik erişiminizi geri alın';

  @override
  String get recoverCosmicAccessDescription =>
      'Bu App Store hesabıyla veya önceki bir cihazınızda Pro satın aldınız mı? Satın almalarınızı geri yükleyip doğrulamak için aşağıya dokunun.';

  @override
  String get synastryWindowOneYear => 'Önümüzdeki 1 yıl';

  @override
  String get synastryWindowThreeYears => '± 3 yıl';

  @override
  String get synastryWindowSevenYears => 'Önümüzdeki 7 yıl';

  @override
  String get synastryEmptyProfiles =>
      'Uyumunuzu keşfetmek için bir partner ekleyin.';

  @override
  String get synastryAddProfile => 'Partner ekle';

  @override
  String get synastryIntentLabel => 'İlişki niyeti';

  @override
  String get synastryIntentLove => 'Aşk';

  @override
  String get synastryIntentFriendship => 'Arkadaşlık';

  @override
  String get synastryIntentPartnership => 'Ortaklık';

  @override
  String get synastrySubmit => 'Uyumu keşfet';

  @override
  String synastryRemaining(int count) {
    return 'Kalan yorum: $count';
  }

  @override
  String get synastryScreenTitle => 'Harita uyumu';

  @override
  String get synastryScreenSubtitle =>
      'Aranızdaki uyum örüntülerini keşfetmek için iki doğum haritasını Kundli Milan ilkeleriyle karşılaştırın.';

  @override
  String get synastryOwnChartLabel => 'Sizin haritanız';

  @override
  String get synastryPartnerChartLabel => 'Diğer kişinin haritası';

  @override
  String get synastryAddChartAction => 'Ekle';

  @override
  String get synastryFeatureCompatibilityPoints => 'Uyum puanları';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Gezegen kavuşumları';

  @override
  String get synastryFeatureKarmicBonding =>
      'Manevi ve karmik bağ göstergeleri';

  @override
  String get synastryFeatureSealedRemedies =>
      'The Priest’den mühürlü astrolojik çözüm önerileri';

  @override
  String get synastryHistoryTitle => 'Uyumuna baktığınız partnerler';

  @override
  String synastryProfileCapFree(int count) {
    return '$count profillik sınıra ulaştınız (Ücretsiz).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Pro’ya geç';

  @override
  String synastryProfileCapPro(int count) {
    return '$count profillik sınıra ulaştınız (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'Yükleniyor';

  @override
  String get synastryBirthDateHint => 'GG / AA / YYYY';

  @override
  String get synastryBirthTimeHint => 'SS : DD';

  @override
  String get synastryWindowLabel => 'Yorum dönemi';

  @override
  String get synastrySheetTitle => 'Yeni bir kişi ekleyin';

  @override
  String get synastrySheetSubtitle =>
      'Hassas Ashtakoota uyum hesaplamaları için doğum bilgilerini doğru girin.';

  @override
  String get synastryBirthDateLabel => 'Doğum tarihi';

  @override
  String get synastryBirthTimeLabel => 'Doğum saati';

  @override
  String get synastrySaveProfile => 'Partneri kaydet';

  @override
  String get synastryPendingTitle => 'Uyum analiz ediliyor...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest, size özel bir yorum hazırlamak için ayrıntıları okuyup ilişkilendiriyor. Bu işlem birkaç dakika sürebilir!';

  @override
  String get synastryPendingPreparationTitle => 'Ayrıntılar derleniyor';

  @override
  String get synastryPendingPreparationDescription =>
      'Uyum verileriniz karşılaştırılıyor';

  @override
  String get synastryPendingPreparationDescription2 =>
      'İkinizin bilgileri düzenleniyor';

  @override
  String get synastryPendingPreparationDescription3 =>
      'İki harita bir araya getiriliyor';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Yorumunuz için veriler hazırlanıyor';

  @override
  String get synastryPendingNarrativeTitle => 'Uyumunuz yorumlanıyor';

  @override
  String get synastryPendingNarrativeDescription =>
      'Yorumunuzun öğeleri ilişkilendiriliyor';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Bağ kurduğunuz noktalar inceleniyor';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Benzerlikler ve farklılıklar değerlendiriliyor';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'İlişki kurma biçiminiz değerlendiriliyor';

  @override
  String get synastryPendingFinalizationTitle => 'Son dokunuşlar yapılıyor';

  @override
  String get synastryPendingFinalizationDescription =>
      'Sonucunuz Bildirimlere kaydedilecek';

  @override
  String get synastryPendingLeaveHint =>
      'Bu sayfadan ayrılıp daha sonra geri dönebilirsiniz.';

  @override
  String get welcomeToPro => 'Astara Pro’ya hoş geldiniz';

  @override
  String get synastryViewLabel => 'Sinastriyi görüntüle';

  @override
  String get lifeAspectUnlockReadingButton => 'Yorumun tamamını aç';

  @override
  String get synastryLockedUnlockButton => 'Mektubun tamamını aç';

  @override
  String get synastryLettersScreenTitle => 'Mektuplar';

  @override
  String get synastryLettersEmpty =>
      'Henüz uyum mektubu yok. Bir mektup oluşturmak için Sinastriyi keşfedin.';

  @override
  String get synastryLettersErrorTitle => 'Mektuplarınız yüklenemedi.';

  @override
  String get synastryLettersErrorDescription =>
      'Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get synastryLettersRetry => 'Tekrar dene';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Uyum mektubu — $name ile $intent';
  }

  @override
  String get synastryLetterStateSealed => 'Mühürlü';

  @override
  String get synastryLetterStateOpened => 'Açıldı';

  @override
  String get synastryLetterStateLocked =>
      'Planınızın süresi doldu. Bu mektubu açmak için yeniden yükseltin.';

  @override
  String get synastryResultScreenTitle => 'Sinastri sonucu';

  @override
  String get synastryResultSealedTitle => 'Yorumunuzu açmak için dokunun';

  @override
  String get synastryResultSealedSubtitle =>
      'Yıldızların aranızdaki bağ hakkında neler söylediğini keşfedin.';

  @override
  String get synastryResultOpenErrorTitle => 'Bu mektup açılamadı.';

  @override
  String get synastryReadingScreenTitle => 'Mühürlü uyum mektubu';

  @override
  String get synastryReadingTabOverview => 'Genel bakış';

  @override
  String get synastryReadingTabScore => 'Uyum puanı';

  @override
  String get synastryReadingHighlightsHeading => 'Yorumdan öne çıkanlar';

  @override
  String get synastryReadingKootaHeading => 'Ashta Koota ayrıntıları (8 Koota)';

  @override
  String get synastryReadingLockedTitle => 'Bu mektup kilitli';

  @override
  String get synastryReadingLockedDescription =>
      'Bu uyum mektubunu yeniden okumak için Pro’ya geçin.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Yakın kavuşumlar';

  @override
  String get synastryReadingOverviewLabel =>
      'Astrolojik sinastriye genel bakış';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Yükseleniniz $signA burcunda\n$partnerName için yükselen: $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return '$partnerName ile yükselen yöneticilerinin ilişkisi: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Aynı yönetici';

  @override
  String get synastryLordRelationshipFriend => 'Dost yöneticiler';

  @override
  String get synastryLordRelationshipEnemy => 'Karşıt yöneticiler';

  @override
  String get synastryLordRelationshipNeutral => 'Nötr yöneticiler';

  @override
  String get synastryReadingLagnaSameSign => 'Aynı yükselen burcu';

  @override
  String get synastryReadingLunarMansionsHeading => 'Ay konakları yolu';

  @override
  String get synastryDashaTagSupportive => 'Olumlu';

  @override
  String get synastryDashaTagNeutral => 'Nötr';

  @override
  String get synastryDashaTagCaution => 'Dikkat';

  @override
  String get synastryDashaJourneyThisYear => 'Bu yılki ilişki yolculuğunuz';

  @override
  String get synastryDashaLevelMajor => 'Ana';

  @override
  String get synastryDashaLevelSub => 'Alt';

  @override
  String get synastryDashaLevelSubSub => 'Altın altı';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count olay',
      one: '1 olay',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Olağanüstü güçlü';

  @override
  String get synastryConjunctionStrengthStrong => 'Güçlü çekim';

  @override
  String get synastryConjunctionStrengthModerate => 'İstikrarlı etki';

  @override
  String get synastrySubmissionSuccess => 'Profil oluşturuldu';

  @override
  String get synastryKootaSocialArchetype => 'Sosyal arketip';

  @override
  String get synastryKootaMutualAttractionType => 'Karşılıklı çekim türü';

  @override
  String get synastryKootaLunarFortuneCycle => 'Ay şans döngüsü';

  @override
  String get synastryKootaInstinctiveCompatibilityType => 'İçgüdüsel uyum türü';

  @override
  String get synastryKootaMentalRapport => 'Zihinsel uyum';

  @override
  String get synastryKootaTemperamentGroup => 'Mizaç grubu';

  @override
  String get synastryKootaMoonSignHarmony => 'Ay burcu uyumu';

  @override
  String get synastryKootaElementalChannel => 'Element kanalı';

  @override
  String get synastryKootaUnknown => 'Uyum etkeni';

  @override
  String get contentReadingLoadFailedTitle => 'Yorumunuz yüklenemedi';

  @override
  String get contentReadingLoadFailedDescription =>
      'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get calendarPersonalPhases => 'Kişisel evreler';

  @override
  String get calendarPersonalIntervals => 'Özgün kişisel zaman aralıkları';

  @override
  String get calendarMuhurtaWindows => 'Amaca özel saatler';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count zaman dilimi alıntıya dahil edilmedi.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count zaman aralığı alıntıya dahil edilmedi.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Doğum saatiniz olmadan devam edilsin mi?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Şimdi devam edebilirsiniz. Yaşam Haritanızı açmak için daha sonra Döngüler bölümünde doğum saatinizi bulun ve uygulayın.';

  @override
  String get onboardingUnknownTimeAgree => 'Kabul ediyorum';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Doğum saatini bul';

  @override
  String get nakshatraAshwini => 'Ashwini (Şifa & Yenilenme)';

  @override
  String get nakshatraBharani => 'Bharani (Taşıma & Dönüşüm)';

  @override
  String get nakshatraKrittika => 'Krittika (Kesme & Arınma)';

  @override
  String get nakshatraRohini => 'Rohini (Büyüme & Bereket)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Arayış & Keşif)';

  @override
  String get nakshatraArdra => 'Ardra (Fırtına & Dönüşüm)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Yenilenme & Dönüş)';

  @override
  String get nakshatraPushya => 'Pushya (Beslenme & Büyüme)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Kucaklama & Bağlanma)';

  @override
  String get nakshatraMagha => 'Magha (Asalet & Atalar)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Haz & Yaratıcılık)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (Ortaklık & Bağlılık)';

  @override
  String get nakshatraHasta => 'Hasta (Beceri & Ustalık)';

  @override
  String get nakshatraChitra => 'Chitra (Güzellik & Parlaklık)';

  @override
  String get nakshatraSwati => 'Swati (Bağımsızlık & Özgürlük)';

  @override
  String get nakshatraVishakha => 'Vishakha (Hırs & Başarı)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Dostluk & Adanmışlık)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Liderlik & Otorite)';

  @override
  String get nakshatraMula => 'Mula (Kökler & Kökenler)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Kararlılık & Zafer)';

  @override
  String get nakshatraUttaraAshadha =>
      'Uttara Ashadha (Dayanıklılık & Galibiyet)';

  @override
  String get nakshatraShravana => 'Shravana (Dinleme & Öğrenme)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Zenginlik & Ritim)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Şifa & Gizem)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Derinlik & Bilgelik)';

  @override
  String get nakshatraRevati => 'Revati (Refah & Koruma)';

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
