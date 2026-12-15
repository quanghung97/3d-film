// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Beranda';

  @override
  String get homeViewPaywall => 'Lihat paket berlangganan';

  @override
  String homeGreeting(String name) {
    return 'Halo, $name!';
  }

  @override
  String get homeGreetingFallback => 'Halo!';

  @override
  String get homeUpcomingPlay => 'Putar';

  @override
  String get homeUpcomingTitle => 'Peristiwa mendatang';

  @override
  String get homeChatWithPriest => 'Mengobrol dengan The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Tidak ada transit besar dalam 3 bulan ke depan.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Transit mendatang tidak dapat dimuat. Silakan coba lagi.';

  @override
  String get homeTransitOrbitLabel => 'Linimasa transit';

  @override
  String get homeTransitOrbitToday => 'Saat ini';

  @override
  String get homeTransitOrbitTimingPast => 'Sudah berlalu';

  @override
  String get homeTransitOrbitTimingOngoing => 'Sedang berlangsung';

  @override
  String get homeTransitOrbitTimingFuture => 'Mendatang';

  @override
  String get homeTransitOrbitViewDetail => 'Lihat detail';

  @override
  String get homeTransitOrbitAsk => 'Tanyakan transit ini';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Rumah $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'MASUK';

  @override
  String get homeTransitMilestoneExact => 'TEPAT';

  @override
  String get homeTransitMilestoneExit => 'KELUAR';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Bagan Weda',
      'other': 'Bagan astrologi sideris',
    });
    return 'Kaitan dengan bagan · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'aspek',
      'ingress': 'peristiwa',
      'event': 'peristiwa',
      'other': '$source',
    });
    return '$planet di $sign, terkait dengan rumah $house melalui $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Periode',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Subperiode',
      'praty': 'Periode kecil',
      'other': 'Periode',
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
      other: 'menguasai rumah $houses',
      one: 'menguasai rumah $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'posisi kelahiran: rumah $house';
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
      'direct': 'langsung',
      'indirect': 'tidak langsung',
      'other': 'bagan',
    });
    return 'Kaitan $_temp0 melalui $lord ($tier) saat $planet melintasi $sign, rumah $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Rumah $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Periode';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Mengapa ini penting bagimu';

  @override
  String get copy => 'Salin';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aktif dalam $count hari',
      one: 'Aktif dalam 1 hari',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Aktif pada $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Tanya The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet di $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet berpindah dari $fromSign ke $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet memasuki $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet mulai bergerak retrograd di $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet kembali bergerak langsung di $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet berada di $sign dan memasuki fase transit baru.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet kini berada di $sign, membawa tema $focus ke dalam konteks zodiak ini.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet berpindah dari $fromPosition ke $toPosition, menandai peralihan konteks transit.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet kini melintasi $nakshatra. Posisi ini menambah nuansa pada cara tema $focus terungkap.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra dikuasai oleh $ruler, sehingga pengaruh $ruler menambah nuansa pada transit $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet berada di Pada $division dari $nakshatra, memperinci cara pengaruh ini terungkap dalam nakshatra tersebut.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet berpindah dari nakshatra $fromNakshatra ke $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet memasuki nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet berpindah dari $fromNakshatra ke $toNakshatra di $sign. Transit tetap berada dalam zodiak yang sama, sementara tema $focus kini mendapat nuansa $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet kini berada di $toNakshatra dalam $sign. Tema $focus pun terungkap melalui nuansa nakshatra ini.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra dikuasai oleh $ruler, sehingga pengaruh $ruler menambah nuansa pada cara transit ini terungkap.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet kini berada di Pada $pada dari $toNakshatra, memperinci cara pengaruh nakshatra ini terungkap.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet berpindah dari Pada $fromPada ke Pada $toPada dari $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet memasuki Pada $toPada dari $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet berpindah Pada dalam $nakshatra.';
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
    return '$planet berpindah dari Pada $fromPada ke Pada $toPada dari $nakshatra di $sign. Pergeseran yang lebih halus dalam nakshatra yang sama ini mengubah cara tema $focus terungkap.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet kini berada di Pada baru dari $nakshatra di $sign. Posisi ini memperinci cara tema $focus terungkap tanpa mengubah nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Jadikan perubahan ini bahan refleksi atas tema yang sedang disorot planet ini.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign mengarahkan Drishti ke-$house kepada $aspected di $aspectedSign. Arah pengaruh ini menghubungkan tema $aspecting secara langsung dengan tema $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Aktif dalam $count jam';
  }

  @override
  String get transitDetailClose => 'Tutup detail transit';

  @override
  String get transitDetailWesternNorthNode => 'Simpul Utara';

  @override
  String get transitDetailWesternSouthNode => 'Simpul Selatan';

  @override
  String get transitDetailFocusSun => 'tujuan, vitalitas, dan ekspresi diri';

  @override
  String get transitDetailFocusMoon => 'emosi, rasa aman, dan caramu merespons';

  @override
  String get transitDetailFocusMercury =>
      'pemikiran, komunikasi, dan caramu mengolah informasi';

  @override
  String get transitDetailFocusVenus =>
      'hubungan, keharmonisan, dan hal yang kamu hargai';

  @override
  String get transitDetailFocusMars =>
      'dorongan, tindakan, dan caramu menggunakan energi';

  @override
  String get transitDetailFocusJupiter =>
      'pertumbuhan, keyakinan, dan caramu mencari makna';

  @override
  String get transitDetailFocusSaturn =>
      'tanggung jawab, batasan, dan hal yang perlu dibangun dengan cermat';

  @override
  String get transitDetailFocusRahu =>
      'ambisi, perhatian, dan pengalaman yang menarik bagimu';

  @override
  String get transitDetailFocusKetu =>
      'pelepasan, ketidakmelekatan, dan hal yang sudah terasa akrab';

  @override
  String get transitDetailFocusUranus =>
      'perubahan, kebebasan, dan kebutuhan untuk melakukan sesuatu dengan cara berbeda';

  @override
  String get transitDetailFocusNeptune =>
      'intuisi, cita-cita, dan hal yang belum sepenuhnya jelas';

  @override
  String get transitDetailFocusPluto =>
      'transformasi, kekuatan, dan perubahan mendalam';

  @override
  String get transitDetailFocusUnknown => 'tema yang sedang disorot planet ini';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet terus melintasi $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet telah memasuki $sign, membawa tema $focus ke dalam konteks baru.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet telah memasuki $sign, membuka konteks baru bagi tema $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet mulai bergerak retrograd di $sign, mengajakmu meninjau kembali tema $focus dengan lebih saksama.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet mulai bergerak retrograd di $sign, menyoroti kembali tema $focus untuk ditinjau lebih saksama.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet kembali bergerak langsung di $sign, menandai fase baru bagi tema $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet kembali bergerak langsung di $sign, membawa tema $focus ke fase baru.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet masih melintasi $sign. Tema $focus tetap dalam konteks zodiak yang sama, sementara penekanan transit bergeser.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Adakah hal dalam tema ini yang perlu kamu tinjau kembali dengan lebih saksama sekarang?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Adakah hal dalam tema ini yang kini terasa siap untuk dilanjutkan?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Apakah kamu merasakan pergeseran halus dalam tema besar yang sama?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Perhatikan perubahan penekanan saat planet memasuki nakshatra baru.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Detail kecil apa dalam tema ini yang perlu mendapat perhatian lebih?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Perhatikan bagaimana tema $focus mungkin muncul dengan cara berbeda selama fase ini.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign mengarahkan pengaruhnya kepada $aspected di $aspectedSign. Tema pertumbuhan, keyakinan, dan makna yang dibawa $aspecting bertemu dengan emosi dan respons batin yang diwakili $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign mengarahkan Drishti kesembilan kepada $aspected di $aspectedSign. Tema pertumbuhan, keyakinan, dan makna yang dibawa $aspecting tertuju pada emosi dan respons batin yang diwakili $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Tema $castingFocus berinteraksi dengan tema $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Bisakah sudut pandang yang lebih luas membantumu memahami perasaanmu dengan lebih jelas?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign menyatukan pengaruhnya. Kaitan ini membuat tema kedua planet lebih menonjol secara bersamaan.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign membentuk kaitan yang mendukung. Tema kedua planet cenderung bekerja sama dan membuka ruang untuk langkah yang membangun.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign membentuk kaitan yang lebih tegang. Perbedaan tema kedua planet menjadi lebih jelas dan mungkin membutuhkan respons yang lebih aktif.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign membentuk kaitan yang harmonis. Tema kedua planet cenderung saling mendukung secara lebih alami.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign menempatkan dua pengaruh pada sisi yang berlawanan. Kaitan ini menyoroti perlunya memahami kedua sisi dengan jelas dan menyeimbangkan temanya.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign dan $aspected di $aspectedSign membentuk kaitan yang tidak mudah selaras. Tema kedua planet mungkin perlu disesuaikan agar dapat bekerja sama dengan lebih efektif.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting di $aspectingSign terhubung dengan $aspected di $aspectedSign. Hubungan ini menyoroti tema kedua planet secara bersamaan.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Saat pengaruh $aspecting menjangkau $aspected, tema apa yang terasa paling menonjol sekarang?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Saat tema $aspecting dan $aspected sama-sama disorot, apa yang perlu lebih kamu perhatikan?';
  }

  @override
  String get transitDetailReadingLabel => 'Makna transit ini';

  @override
  String get transitDetailGuidanceLabel => 'Saran ringan';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Aktif dalam $count menit';
  }

  @override
  String get homeTransitTimingEnded => 'Baru berakhir';

  @override
  String get astrologyPlanetSun => 'Matahari';

  @override
  String get astrologyPlanetMoon => 'Bulan';

  @override
  String get astrologyPlanetMercury => 'Merkurius';

  @override
  String get astrologyPlanetVenus => 'Venus';

  @override
  String get astrologyPlanetMars => 'Mars';

  @override
  String get astrologyPlanetJupiter => 'Jupiter';

  @override
  String get astrologyPlanetSaturn => 'Saturnus';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Uranus';

  @override
  String get astrologyPlanetNeptune => 'Neptunus';

  @override
  String get astrologyPlanetPluto => 'Pluto';

  @override
  String get astrologyPlanetUnknown => 'Benda langit';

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
  String get vedicZodiacSignUnknown => 'Rashi-nya';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Intensitas & Transformasi)';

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
  String get zodiacSignScorpio => 'Skorpio';

  @override
  String get zodiacSignSagittarius => 'Sagitarius';

  @override
  String get zodiacSignCapricorn => 'Kaprikornus';

  @override
  String get zodiacSignAquarius => 'Akuarius';

  @override
  String get zodiacSignPisces => 'Pises';

  @override
  String get zodiacSignUnknown => 'zodiaknya';

  @override
  String get homeRectificationCtaTitle => 'Rektifikasi';

  @override
  String get homeRectificationCtaSubtitle => 'Perbarui waktu lahirmu';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Jatah rektifikasi bulan ini habis';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Kamu sudah menggunakan rektifikasi bulan ini. Kamu bisa menyempurnakan waktu lahirmu lagi pada $date pukul $time.';
  }

  @override
  String get notificationScreenTitle => 'Balasan Tersegel';

  @override
  String get notificationScreenEmpty => 'Belum ada balasan tersegel';

  @override
  String get notificationNew => 'Baru';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count mnt';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count jam';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count hr';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count mgg';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count bln';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count thn';
  }

  @override
  String get notificationDetailBannerLabel => 'Detail notifikasi';

  @override
  String get notificationDetailClose => 'Tutup';

  @override
  String routeNotFound(String route) {
    return 'Tidak ditemukan: $route';
  }

  @override
  String get lifeMap => 'Peta Kehidupan';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Rumah $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Siklus kehidupan';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Subperiode',
      'other': 'Periode kecil',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'Data siklus kehidupan belum tersedia.';

  @override
  String get chartCycleLevelUnavailable =>
      'Data untuk tingkat siklus ini belum tersedia.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Tersisa $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Dimulai dalam $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
      one: '1 tahun',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulan',
      one: '1 bulan',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'Tanya The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Tanyakan siklus kehidupan ini dan dapatkan panduan dari The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Periode',
      'antar': 'Subperiode',
      'other': 'Periode kecil',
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
    return 'Bagaimana $period pada $dateRange memengaruhi saya?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return 'Bagaimana $period pada $dateRange dalam $majorPeriod memengaruhi saya?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return 'Bagaimana $period pada $dateRange dalam $subPeriod, di dalam $majorPeriod, memengaruhi saya?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tersisa $count hari',
      one: 'Tersisa 1 hari',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dimulai dalam $count hari',
      one: 'Dimulai dalam 1 hari',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'Berakhir';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Telah berlalu $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Tersisa $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 rumah';

  @override
  String get chartLifeMapPlanetsTab => '9 planet';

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
    return 'Rasi Bulan: $name (Kuartal $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'Posisi planet belum tersedia.';

  @override
  String get lifeMapChartEmpty => 'Detail bagan belum tersedia.';

  @override
  String get lifeMapChartFailure => 'Detail baganmu tidak dapat dimuat.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Penjelasan ini tidak dapat dimuat. Silakan coba lagi.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'RUMAH PERTAMAMU',
      '2': 'RUMAH KEDUAMU',
      '3': 'RUMAH KETIGAMU',
      '4': 'RUMAH KEEMPATMU',
      '5': 'RUMAH KELIMAMU',
      '6': 'RUMAH KEENAMMU',
      '7': 'RUMAH KETUJUHMU',
      '8': 'RUMAH KEDELAPANMU',
      '9': 'RUMAH KESEMBILANMU',
      '10': 'RUMAH KESEPULUHMU',
      '11': 'RUMAH KESEBELASMU',
      '12': 'RUMAH KEDUA BELASMU',
      'other': 'RUMAHMU',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Zodiak';

  @override
  String get houseDetailPlanets => 'Planet di rumah ini';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Tanyakan $house dalam baganmu dan dapatkan panduan dari The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identitas · Penampilan · Jalan hidup',
      '2': 'Nilai · Sumber daya · Rasa aman',
      '3': 'Komunikasi · Pembelajaran · Koneksi',
      '4': 'Akar · Rumah · Rasa memiliki',
      '5': 'Kreativitas · Asmara · Kegembiraan',
      '6': 'Rutinitas · Pekerjaan · Kesejahteraan',
      '7': 'Kemitraan · Kerja sama · Komitmen',
      '8': 'Transformasi · Keintiman · Sumber daya bersama',
      '9': 'Keyakinan · Penjelajahan · Pendidikan tinggi',
      '10': 'Arah · Karier · Tanggung jawab',
      '11': 'Persahabatan · Komunitas · Aspirasi',
      '12': 'Kehidupan batin · Kesendirian · Melepaskan',
      'other': 'Bagan kelahiran pribadimu',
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
      'populated': 'dengan planet $planets',
      'empty': 'tanpa planet yang menempatinya',
      'other': 'dengan data planet yang belum tersedia',
    });
    return 'Apa yang disorot oleh $house di $sign, $_temp0, dalam bagan kelahiran saya?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Tidak ada planet di rumah ini.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Data planet untuk rumah ini belum tersedia.';

  @override
  String get houseDetailUnknownHouse => 'Detail rumah';

  @override
  String get houseDetailDirect => 'Gerak langsung';

  @override
  String get houseDetailRetrograde => 'Retrograd';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Identitas dan caramu\nmenyambut dunia',
      '2': 'Nilai dan sumber daya yang kamu bangun',
      '3': 'Komunikasi dan koneksi sehari-hari',
      '4': 'Akar dan rumah batinmu',
      '5': 'Kreativitas dan sumber kegembiraanmu',
      '6': 'Ritme harian dan merawat diri',
      '7': 'Kemitraan dan hubungan bermakna',
      '8': 'Transformasi dan hal di balik permukaan',
      '9': 'Keyakinan dan memperluas wawasan',
      '10': 'Arah dan tempatmu di dunia',
      '11': 'Komunitas dan harapan masa depan',
      '12': 'Kehidupan batin dan melepaskan',
      'other': 'Menelaah bagan kelahiranmu lebih dekat',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Rumah pertama membahas identitas, kehadiran, dan caramu memulai. Rumah ini mengajakmu memperhatikan cara mengekspresikan diri dan menghadapi pengalaman baru.',
      '2':
          'Rumah kedua berkaitan dengan sumber daya pribadi, nilai, dan rasa aman. Rumah ini menjadi sarana refleksi atas hal yang kamu bangun, pertahankan, dan anggap berharga.',
      '3':
          'Rumah ketiga berkaitan dengan pembelajaran, komunikasi, dan koneksi di sekitarmu. Rumah ini menyoroti caramu bertukar gagasan dan menemukan suara dalam keseharian.',
      '4':
          'Rumah keempat berkaitan dengan rumah, akar, dan landasan emosional. Rumah ini mengajakmu merenungkan rasa memiliki dan ruang pribadi yang membuatmu merasa didukung.',
      '5':
          'Rumah kelima membahas kreativitas, kasih sayang, dan kesenangan. Rumah ini memberi sudut pandang tentang caramu mengekspresikan diri, bermain, dan terhubung dengan hal bermakna.',
      '6':
          'Rumah keenam berkaitan dengan rutinitas harian, pekerjaan, dan perawatan diri. Rumah ini mengajakmu memperhatikan bagaimana kebiasaan kecil mendukung kesejahteraan dan tanggung jawabmu.',
      '7':
          'Rumah ketujuh membahas kemitraan dekat dan kerja sama. Rumah ini menyoroti caramu berhubungan dengan orang lain, membuat kesepakatan, dan menyeimbangkan kebutuhan yang berbeda.',
      '8':
          'Rumah kedelapan berkaitan dengan perubahan mendalam, sumber daya bersama, dan hal tersembunyi. Rumah ini memberi ruang untuk merenungkan kepercayaan, keintiman, dan pertumbuhan melalui peralihan.',
      '9':
          'Rumah kesembilan membahas keyakinan, pendidikan tinggi, dan wawasan yang lebih luas. Rumah ini mengajakmu menimbang bagaimana pengalaman membentuk pandangan dan rasa bermakna.',
      '10':
          'Rumah kesepuluh berkaitan dengan arah, tanggung jawab, dan kehidupan publik. Rumah ini memberi sudut pandang tentang kontribusimu dan jalan yang kamu pilih untuk dikembangkan seiring waktu.',
      '11':
          'Rumah kesebelas membahas persahabatan, komunitas, dan aspirasi bersama. Rumah ini mengajakmu merenungkan orang-orang dan harapan yang menghubungkanmu dengan dunia yang lebih luas.',
      '12':
          'Rumah kedua belas berkaitan dengan kesendirian, kehidupan batin, dan melepaskan. Rumah ini memberi ruang tenang untuk merenungkan istirahat, perasaan yang belum tuntas, dan pola di bawah kesadaran.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Zodiak ini membawa tema inisiatif, keberanian, dan ekspresi yang lugas. Di rumah ini, kamu diajak merenungkan caramu memulai dan bertindak untuk hal penting.',
      'taurus':
          'Zodiak ini membawa tema keteguhan, kesabaran, dan nilai yang nyata. Di rumah ini, kamu diajak merenungkan hal yang membuatmu merasa berpijak kuat.',
      'gemini':
          'Zodiak ini membawa tema rasa ingin tahu, pertukaran, dan kemampuan beradaptasi. Di rumah ini, kamu diajak merenungkan gagasan dan percakapan yang kamu jelajahi.',
      'cancer':
          'Zodiak ini membawa tema kepedulian, rasa memiliki, dan ingatan emosional. Di rumah ini, kamu diajak merenungkan caramu membangun rasa aman dan hubungan.',
      'leo':
          'Zodiak ini membawa tema kreativitas, kehangatan, dan ekspresi diri. Di rumah ini, kamu diajak merenungkan hal yang kamu bagikan dengan percaya diri dan sepenuh hati.',
      'virgo':
          'Zodiak ini membawa tema kecermatan, kepedulian praktis, dan perbaikan. Di rumah ini, kamu diajak merenungkan detail dan kebiasaan yang mendukungmu.',
      'libra':
          'Zodiak ini membawa tema keseimbangan, kerja sama, dan keadilan. Di rumah ini, kamu diajak merenungkan caramu memberi ruang bagi sudut pandang berbeda.',
      'scorpio':
          'Zodiak ini membawa tema kedalaman, kepercayaan, dan transformasi. Di rumah ini, kamu diajak merenungkan hal yang siap kamu pahami dengan lebih jujur.',
      'sagittarius':
          'Zodiak ini membawa tema penjelajahan, keyakinan, dan wawasan luas. Di rumah ini, kamu diajak merenungkan hal yang membantumu tumbuh melampaui batas yang akrab.',
      'capricorn':
          'Zodiak ini membawa tema tanggung jawab, struktur, dan pertumbuhan yang sabar. Di rumah ini, kamu diajak merenungkan caramu membangun landasan yang kokoh tanpa mengabaikan kebutuhanmu.',
      'aquarius':
          'Zodiak ini membawa tema kemandirian, komunitas, dan sudut pandang baru. Di rumah ini, kamu diajak merenungkan kaitan keunikan dirimu dengan keseluruhan yang lebih besar.',
      'pisces':
          'Zodiak ini membawa tema imajinasi, kepekaan, dan welas asih. Di rumah ini, kamu diajak merenungkan caramu mendengarkan perasaan halus sambil menjaga batas yang sehat.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Vitalitas • Identitas • Tujuan',
      'moon': 'Emosi • Naluri • Pengasuhan',
      'mercury': 'Pikiran • Komunikasi • Pembelajaran',
      'venus': 'Keharmonisan • Cinta • Nilai',
      'mars': 'Dorongan • Keberanian • Tindakan',
      'jupiter': 'Pertumbuhan • Kebijaksanaan • Kelimpahan',
      'saturn': 'Disiplin • Struktur • Tanggung jawab',
      'rahu': 'Keinginan • Ambisi • Jalan baru',
      'ketu': 'Pelepasan • Wawasan • Pelajaran masa lalu',
      'uranus': 'Perubahan • Keaslian • Kesadaran baru',
      'neptune': 'Imajinasi • Intuisi • Mimpi',
      'pluto': 'Transformasi • Kekuatan • Kelahiran kembali',
      'other': 'Bagan kelahiran pribadimu',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Tentang $planet';
  }

  @override
  String get planetDetailPlacements => 'Posisimu';

  @override
  String get planetDetailSign => 'Zodiak';

  @override
  String get planetDetailDegree => 'Derajat';

  @override
  String get planetDetailHouse => 'Rumah';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Rasi Bulan';

  @override
  String get planetDetailQuarter => 'Kuartal';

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
    return 'Bagaimana $planet di $sign dalam $house, pada $mansion, $quarter, memengaruhi bagan kelahiran saya?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Jelajahi pengaruh posisi $planet pada baganmu dan dapatkan panduan dari The Priest';
  }

  @override
  String get overview => 'Ringkasan';

  @override
  String get bottomNavHome => 'Beranda';

  @override
  String get bottomNavAsk => 'Tanya';

  @override
  String get bottomNavCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarSubtitle => 'Kotak masuk panduan Weda';

  @override
  String get calendarTabPersonalized => 'Kalender Pribadi';

  @override
  String get calendarTabJournal => 'Jurnal';

  @override
  String get calendarWindowVeryLucky => 'Waktu sangat mujur';

  @override
  String get calendarWindowLucky => 'Waktu mujur';

  @override
  String get calendarWindowNeutral => 'Waktu netral';

  @override
  String get calendarWindowCaution => 'Waktu untuk berhati-hati';

  @override
  String get calendarWindowBadLuck => 'Waktu kurang sesuai';

  @override
  String get calendarAskPriest => 'Tanya The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Tanyakan Kalender Pribadimu dan dapatkan panduan dari The Priest';

  @override
  String get calendarStatusSupportive => 'Mendukung';

  @override
  String get calendarStatusNeutral => 'Netral';

  @override
  String get calendarStatusCaution => 'Perlu hati-hati';

  @override
  String get calendarMonthLoadFailed =>
      'Panduan harian bulan ini tidak dapat dimuat. Silakan coba lagi.';

  @override
  String get calendarPurposeContract => 'Kontrak';

  @override
  String get calendarPurposeConstruction => 'Konstruksi';

  @override
  String get calendarPurposeBusiness => 'Bisnis';

  @override
  String get calendarPurposeProperty => 'Properti';

  @override
  String get calendarPurposeWeddings => 'Pernikahan';

  @override
  String get calendarPurposeGrandOpening => 'Peresmian';

  @override
  String get calendarPurposeLongTravel => 'Perjalanan jauh';

  @override
  String get calendarPurposeLitigation => 'Perkara hukum';

  @override
  String get calendarPurposeMedicalTreatment => 'Perawatan medis';

  @override
  String get calendarPurposeStudy => 'Belajar';

  @override
  String get calendarPurposeFinance => 'Keuangan';

  @override
  String get calendarPurposeOther => 'Lainnya';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Waktu untuk hari ini tidak dapat dimuat. Silakan coba lagi.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Aktifkan lokasi agar kami bisa menghitung waktu yang sesuai di tempatmu.';

  @override
  String get calendarMuhurtaEmpty =>
      'Tidak ada waktu untuk ditampilkan pada hari ini.';

  @override
  String get journalWriteCta => 'Tulis jurnalmu';

  @override
  String get bottomNavChart => 'Siklus';

  @override
  String get chartTitle => 'Siklus Kehidupan';

  @override
  String get chartSubtitle => 'Jelajahi Bagan Kehidupanmu';

  @override
  String get chartRectificationHint =>
      'Perbarui waktu lahirmu untuk wawasan yang lebih akurat!';

  @override
  String get chartRectificationRequiredHint =>
      'Perbarui waktu lahirmu untuk melihat Peta Kehidupan dan Aspek Kehidupan';

  @override
  String get chartSynastryTitle => 'Sinastri';

  @override
  String get chartSynastrySubtitle => 'Bagan pasangan';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Menjelajahi tema energi dan kesejahteraan dalam baganmu',
      'career': 'Menjelajahi kekuatan dan arah kariermu',
      'finance': 'Menjelajahi hubunganmu dengan uang dan sumber daya',
      'love': 'Menjelajahi tema emosi dan hubungan dalam baganmu',
      'spiritual': 'Menjelajahi tema makna dan pertumbuhan batin',
      'other': 'Menjelajahi gambaran menyeluruh bagan kelahiranmu',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Menghubungkan pola bagan dengan keseimbangan harianmu',
      'career':
          'Menghubungkan pola bagan dengan peluang berkembang di tempat kerja',
      'finance': 'Menghubungkan pola bagan dengan prioritas keuanganmu',
      'love': 'Menghubungkan pola bagan dengan caramu membangun hubungan',
      'spiritual': 'Menghubungkan pola bagan dengan perjalanan mengenal dirimu',
      'other': 'Merangkum tema utama dalam baganmu',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Mengumpulkan sudut pandang untuk merawat kesejahteraanmu',
      'career': 'Mengumpulkan sudut pandang untuk perjalanan kariermu',
      'finance': 'Mengumpulkan sudut pandang untuk mengelola sumber dayamu',
      'love': 'Mengumpulkan sudut pandang tentang hubungan dan pengertian',
      'spiritual': 'Mengumpulkan sudut pandang untuk perjalanan batinmu',
      'other': 'Mengumpulkan sudut pandang untuk pembacaan pribadimu',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Aspek Kehidupan';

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
  String get filmLoadFailed => 'Film astrologi tidak dapat dimuat. Coba lagi.';

  @override
  String get filmChartUnavailable => 'Bagan Anda belum tersedia untuk Film.';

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
  String get askPriestTitle => 'Tanya The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Tersisa $remaining dari $limit hari ini';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max karakter';
  }

  @override
  String get loadingHide => 'Sembunyikan indikator pemuatan';

  @override
  String get paywallStartWithPro => 'Mulai dengan Pro';

  @override
  String get paywallPlanWeekly => 'Mingguan';

  @override
  String get paywallPlanMonthly => 'Bulanan';

  @override
  String get paywallPlanAnnual => 'Tahunan';

  @override
  String get paywallAnnualTrial => 'Uji coba gratis 3 hari';

  @override
  String get welcomeTitle => 'Selamat Datang';

  @override
  String get welcomeSubtitle =>
      'Semua yang kamu butuhkan dalam satu aplikasi sederhana.';

  @override
  String get welcomeGetStarted => 'Mulai';

  @override
  String get welcomeAlreadyHaveAccount => 'Sudah punya akun?';

  @override
  String get welcomeLogIn => 'Masuk';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingNext => 'Berikutnya';

  @override
  String get onboardingGetStarted => 'Mulai';

  @override
  String get onboardingSlide1Title => 'Kenali The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest menyampaikan wawasan kuno dengan bahasa yang mudah dipahami. Kamu tidak perlu memahami astrologi atau Weda untuk mengerti pesannya.';

  @override
  String get onboardingSlide2Title => 'Temukan Takdirmu';

  @override
  String get onboardingSlide2Description =>
      'Pahami pergerakan kosmis dan rencanakan kehidupan, karier, serta asmaramu';

  @override
  String get onboardingSlide3Title => 'Surat Sakral';

  @override
  String get onboardingSlide3Description =>
      'Jawaban sesuai pertanyaan dan gaya bahasa pilihanmu.';

  @override
  String get onboardingSlide4Title => 'Temukan Waktu Lahir Sejatimu';

  @override
  String get onboardingSlide4Description =>
      '\"Mengapa astrologi terasa tidak tepat bagi saya?\"\nMungkin waktu lahirmu kurang tepat. Cari tahu!';

  @override
  String get onboardingSlide5Title => 'Lihat Keselarasan Takdirmu';

  @override
  String get onboardingSlide5Description =>
      'Jelajahi kecocokan kosmis, pola emosi, dan potensi jangka panjangmu dengan seseorang yang istimewa.';

  @override
  String get onboardingSlide6Title => 'Pilih Waktu Bersama Bintang';

  @override
  String get onboardingSlide6Description =>
      'Bertindaklah dengan percaya diri pada saat yang tepat dan raih peluang terbaik dengan panduan Weda.';

  @override
  String get onboardingAstrologyAlignment => 'Keselarasan Astrologi';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get onboardingProfileTitle => 'Ceritakan tentang dirimu';

  @override
  String get onboardingYourName => 'Nama Kamu *';

  @override
  String get onboardingNamePlaceholder => 'Masukkan namamu';

  @override
  String get onboardingGender => 'Jenis Kelamin *';

  @override
  String get onboardingGenderFemale => 'Perempuan';

  @override
  String get onboardingGenderMale => 'Laki-laki';

  @override
  String get onboardingGenderOther => 'Lainnya';

  @override
  String get onboardingGenderPreferNotToSay => 'Tidak ingin menjawab';

  @override
  String get onboardingContinue => 'Lanjutkan';

  @override
  String get onboardingCreateBirthChart => 'Buat bagan kelahiranmu';

  @override
  String get onboardingCompleteFailed =>
      'Profilmu tidak dapat diselesaikan. Periksa koneksimu dan coba lagi.';

  @override
  String get onboardingConsentTitle => 'Sebelum kita mulai';

  @override
  String get onboardingConsentCardTitle => 'Kebijaksanaan & Panduan Weda';

  @override
  String get onboardingConsentDescription =>
      'Astara menyediakan perhitungan dan penafsiran astrologi berdasarkan sistem astrologi sideris.\n\nKonten ini hanya ditujukan untuk refleksi diri dan penjelajahan pribadi. Astrologi bukan pengganti nasihat medis, hukum, atau keuangan.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Saya memahami cara perhitungan ini digunakan dan menyetujui ketentuan panduan spiritual pribadi.';

  @override
  String get onboardingConsentReadOur => 'Baca';

  @override
  String get onboardingTermsOfService => 'Ketentuan Layanan';

  @override
  String get onboardingConsentAnd => ' dan';

  @override
  String get onboardingPrivacyPolicy => 'Kebijakan Privasi';

  @override
  String get ahaMomentEyebrow => 'Pembacaan Bintang Gratis untukmu';

  @override
  String get ahaMomentTitle => 'Sekilas tentang Dirimu';

  @override
  String get ahaMomentQuestionPrefix => 'T:';

  @override
  String get ahaMomentEmpty =>
      'Wawasan pertamamu belum tersedia. Kamu bisa melanjutkan dan menjelajahi Astara.';

  @override
  String get ahaMomentCardTitle => 'Penafsiran Astrologi';

  @override
  String get ahaMomentContent =>
      'Tepat saat kelahiranmu, keselarasan kosmis memulai perjalanan spiritual yang kuat di rumah hubungan dan pengabdian.\n\nKebijaksanaan The Priest menyatakan: \"Apa yang kamu cari juga mencarimu dengan kecepatan cahaya.\"';

  @override
  String get onboardingBirthDateTitle => 'Kapan kamu lahir?';

  @override
  String get onboardingBirthDateCardTitle => 'Buku Hari Kelahiran';

  @override
  String get onboardingAddressTitle => 'Di mana kamu lahir?';

  @override
  String get onboardingAddressCityLabel => 'Kota Kelahiran';

  @override
  String get onboardingAddressSearchHint => 'Cari kota';

  @override
  String get onboardingAddressSelect => 'Pilih';

  @override
  String get onboardingAddressSearchLoading => 'Mencari...';

  @override
  String get onboardingAddressSearchEmpty => 'Kota tidak ditemukan';

  @override
  String get onboardingAddressSearchError => 'Kota tidak dapat dimuat';

  @override
  String get onboardingBirthTimeTitle =>
      'Apakah kamu tahu waktu lahirmu secara tepat?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Ya, saya tahu waktu lahir saya';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Waktu lahir yang tepat membantu menghitung asenden, Nakshatra, dan membuka Peta Kehidupan interaktif secara lengkap.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Tidak, saya tidak tahu waktu lahir saya';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Anda dapat melanjutkan sekarang. Cari dan terapkan waktu lahir Anda di Siklus nanti untuk membuka Peta Kehidupan.';

  @override
  String get onboardingBirthTimePickerTitle => 'Pukul berapa kamu lahir?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'LANGKAH 1/2: PENYARINGAN';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Waktu lahirmu memengaruhi asenden (Lagna) dan perhitungan bagan lainnya. Data yang lebih akurat menghasilkan pembacaan yang lebih tepat.';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'Saya tidak tahu waktu lahir saya';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Kamu bisa melanjutkan sekarang dan menyempurnakan waktu lahirmu nanti melalui rektifikasi.';

  @override
  String get onboardingInterestsTitle => 'Apa yang paling menarik bagimu?';

  @override
  String get onboardingInterestsDescription =>
      'Pilih bidang kehidupan yang ingin kamu fokuskan. Pilihan ini akan membentuk pembacaan gratis pertamamu.';

  @override
  String get onboardingInterestsPrompt =>
      'Ini akan menjadi fokus utamamu di Beranda.';

  @override
  String get onboardingInterestHealth => 'Kesehatan';

  @override
  String get onboardingInterestCareer => 'Karier';

  @override
  String get onboardingInterestFinance => 'Keuangan';

  @override
  String get onboardingInterestSpirituality => 'Spiritualitas';

  @override
  String get onboardingInterestLovePartnership => 'Cinta/Kemitraan';

  @override
  String get onboardingInterestFamily => 'Keluarga';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Feng Shui/Gaya Hidup';

  @override
  String get onboardingReadingVoiceTitle => 'Pilih gaya pembacaanmu';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle =>
      'Belahan Jiwa Digital';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Intuitif, hangat & penuh empati';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Teman Hangat';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Santai & mendukung';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'Pelatih Praktis';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Berorientasi tindakan & lugas';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Jyotishi Klasik';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Berlandaskan penafsiran Weda tradisional';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle => 'Pencerita Puitis';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Naratif, kaya & simbolis';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'Ramah Pemula';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Penjelasan jelas dan sederhana';

  @override
  String get onboardingReadingLengthTitle => 'Seberapa rinci pembacaannya?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Ringkas';

  @override
  String get onboardingReadingLengthBriefDescription => 'Gambaran singkat';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Seimbang';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'Konteks lebih mendalam';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'Pelatih Praktis';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Berorientasi tindakan & lugas';

  @override
  String get onboardingTimePickerHour => 'Jam';

  @override
  String get onboardingTimePickerMinute => 'Menit';

  @override
  String get onboardingTimePickerPeriod => 'Periode';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'Januari';

  @override
  String get onboardingMonthFebruary => 'Februari';

  @override
  String get onboardingMonthMarch => 'Maret';

  @override
  String get onboardingMonthApril => 'April';

  @override
  String get onboardingMonthMay => 'Mei';

  @override
  String get onboardingMonthJune => 'Juni';

  @override
  String get onboardingMonthJuly => 'Juli';

  @override
  String get onboardingMonthAugust => 'Agustus';

  @override
  String get onboardingMonthSeptember => 'September';

  @override
  String get onboardingMonthOctober => 'Oktober';

  @override
  String get onboardingMonthNovember => 'November';

  @override
  String get onboardingMonthDecember => 'Desember';

  @override
  String get onboardingDatePickerDay => 'Hari';

  @override
  String get onboardingDatePickerMonth => 'Bulan';

  @override
  String get onboardingDatePickerYear => 'Tahun';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginSubtitle => 'Pilih cara untuk melanjutkan.';

  @override
  String get loginWelcomeSubtitle => 'Pahami dirimu lebih dalam';

  @override
  String get loginWelcomeSubtitleEmphasis => 'dari sebelumnya';

  @override
  String get loginSignUpWithApple => 'Daftar dengan Apple';

  @override
  String get loginSignUpWithGoogle => 'Daftar dengan Google';

  @override
  String get loginSignUpWithFacebook => 'Daftar dengan Facebook';

  @override
  String get loginContinueWithGoogle => 'Lanjutkan dengan Google';

  @override
  String get loginContinueWithFacebook => 'Lanjutkan dengan Facebook';

  @override
  String get loginContinueWithApple => 'Lanjutkan dengan Apple';

  @override
  String get loginTermsAgreement =>
      'Saya menyetujui Ketentuan Layanan dan Kebijakan Privasi';

  @override
  String get loginTermsRequired => 'Setujui ketentuan untuk melanjutkan';

  @override
  String get loginFailedGeneric => 'Gagal masuk. Silakan coba lagi.';

  @override
  String get deepenYourCosmicJourneyTitle => 'Perdalam Perjalanan Kosmismu';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Buka perhitungan metafisik mendalam dan horoskop harian.';

  @override
  String get proAskPriestDaily => 'Tanya The Priest 8× setiap hari';

  @override
  String get proExplorePersonalProfiles =>
      'Simpan total 4 profil Sinastri (1 gratis + 3 tambahan dengan Pro)';

  @override
  String get proDiscoverSynastry => 'Temukan dinamika hubungan lewat Sinastri';

  @override
  String get proFreeBirthChartRectification =>
      'Sempurnakan bagan kelahiranmu dengan rektifikasi gratis';

  @override
  String get lifetimeAskPriestDaily => 'Tanya The Priest 10× setiap hari';

  @override
  String get lifetimeExploreProfiles => 'Jelajahi hingga 8 profil';

  @override
  String get lifetimePayOnceForever => 'Bayar sekali. Jelajahi selamanya.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Temukan hubungan lebih dalam lewat Sinastri';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Sempurnakan bagan kelahiranmu dengan rektifikasi gratis';

  @override
  String get planTypeMonthly => 'Bulanan';

  @override
  String get planTypeAnnual => 'Tahunan';

  @override
  String get billedMonthly => 'Ditagih setiap bulan';

  @override
  String get billedAnnual => 'Ditagih setiap tahun';

  @override
  String get proAstrologer => 'Astrolog Pro';

  @override
  String startWithProTrial(int days) {
    return 'Mulai dengan Pro (Uji Coba $days Hari)';
  }

  @override
  String get trialCancelAnytime =>
      'Tanpa komitmen. Batalkan uji coba kapan saja di pengaturan.';

  @override
  String get continueWithFree => 'Lanjutkan Gratis';

  @override
  String get paywallTitle => 'Perdalam Perjalanan Kosmismu';

  @override
  String get paywallBenefit1Title => 'Akses tanpa batas';

  @override
  String get paywallBenefit1Description => 'Gunakan semua fitur tanpa batas.';

  @override
  String get paywallBenefit2Title => 'Tanpa iklan';

  @override
  String get paywallBenefit2Description => 'Nikmati pengalaman tanpa gangguan.';

  @override
  String get paywallBenefit3Title => 'Dukungan prioritas';

  @override
  String get paywallBenefit3Description =>
      'Dapatkan bantuan lebih cepat saat dibutuhkan.';

  @override
  String get paywallBenefit4Title => 'Akses awal';

  @override
  String get paywallBenefit4Description => 'Coba fitur baru lebih dulu.';

  @override
  String get paywallCta => 'Berlangganan';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Hemat $amount';
  }

  @override
  String get paywallRestore => 'Pulihkan';

  @override
  String get paywallPurchaseSuccess => 'Semuanya siap!';

  @override
  String get paywallPurchaseFailed => 'Pembelian gagal. Silakan coba lagi.';

  @override
  String get paywallNoPurchases => 'Tidak ada pembelian untuk dipulihkan.';

  @override
  String get apiErrorNetwork => 'Tidak ada koneksi internet.';

  @override
  String get apiErrorTimeout => 'Waktu permintaan habis. Silakan coba lagi.';

  @override
  String get apiErrorServer => 'Terjadi kendala pada sistem kami.';

  @override
  String get apiErrorUnauthorized => 'Silakan masuk kembali.';

  @override
  String get apiErrorForbidden =>
      'Kamu tidak memiliki akses untuk melakukannya.';

  @override
  String get apiErrorNotFound => 'Yang kamu cari tidak ditemukan.';

  @override
  String get apiErrorValidation => 'Periksa kolom yang ditandai.';

  @override
  String get apiErrorRateLimited =>
      'Terlalu banyak permintaan. Coba lagi sebentar.';

  @override
  String get apiErrorGeneric => 'Terjadi kesalahan.';

  @override
  String get welcomeGivingJourneyTitle => 'Mulai Perjalanan Berbagimu';

  @override
  String get apiErrorConflict =>
      'Tindakan ini tidak sesuai dengan kondisi saat ini. Muat ulang dan coba lagi.';

  @override
  String get apiErrorLocked =>
      'Tindakan ini dikunci sementara. Silakan coba lagi nanti.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Sesimu telah berakhir. Silakan masuk kembali.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Akun ini sedang dihapus. Silakan coba lagi nanti.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Metode masuk ini sudah terhubung dengan akun lain.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Sesi ini tidak lagi valid. Silakan coba lagi.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Metode masuk ini sudah terkait dengan akun lain.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Akunmu saat ini tidak dapat mengakses fitur ini.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Jurnalmu dikunci sementara karena terlalu banyak percobaan yang salah. Silakan coba lagi nanti.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Login melalui akun sosialmu tidak dapat diverifikasi. Silakan masuk kembali.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Sesimu telah kedaluwarsa. Silakan masuk kembali.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Sesimu tidak lagi tersedia. Silakan masuk kembali.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Akun sosial ini sudah terhubung dengan akun lain.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Kamu tidak bisa menghapus satu-satunya metode masuk. Tambahkan metode masuk lain terlebih dahulu.';

  @override
  String get apiErrorNoPurchases => 'Tidak ada pembelian untuk dipulihkan.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Metode pembayaran ini tidak didukung.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Pembelian ini tidak dapat diverifikasi. Silakan coba lagi.';

  @override
  String get apiErrorPaymentExpiredReceipt => 'Pembelian ini tidak lagi aktif.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Produk yang dibeli tidak sesuai dengan paket yang dipilih.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Paket langganan untuk pembelian ini tidak ditemukan.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Terlalu banyak percobaan verifikasi pembelian. Silakan coba lagi nanti.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Layanan pembayaran sedang tidak tersedia. Silakan coba lagi nanti.';

  @override
  String get apiErrorPaymentInvalid =>
      'Informasi pembayaran tidak dapat divalidasi.';

  @override
  String get apiErrorPaymentPending =>
      'Pembelianmu masih diproses. Coba lagi sebentar.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Pembelianmu tidak dapat diaktifkan. Silakan coba lagi.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Langganan ini sudah terhubung dengan akun lain.';

  @override
  String get apiErrorAffirmationLimit =>
      'Batas pembuatan ulang afirmasi hari ini sudah tercapai.';

  @override
  String get apiErrorPremiumRequired =>
      'Fitur ini memerlukan langganan Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Batas penggunaan saat ini sudah tercapai. Silakan coba lagi nanti.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Batas ceritamu sudah tercapai.';

  @override
  String get apiErrorResourceNotFound =>
      'Item ini tidak ditemukan atau tidak lagi tersedia.';

  @override
  String get apiErrorInvalidResourceState =>
      'Tindakan ini tidak tersedia dalam kondisi item saat ini.';

  @override
  String get apiErrorTooManyGoals => 'Kamu dapat memilih hingga 3 tujuan.';

  @override
  String get apiErrorGoalTooLong =>
      'Tujuan ini terlalu panjang. Silakan persingkat.';

  @override
  String get apiErrorContentTooShort => 'Masukkan minimal 50 karakter.';

  @override
  String get apiErrorStorage =>
      'File ini tidak dapat diunggah atau diakses. Silakan coba lagi.';

  @override
  String get apiErrorAiUnavailable =>
      'Layanan pembacaan sedang tidak tersedia. Silakan coba lagi nanti.';

  @override
  String get apiErrorJobDispatch =>
      'Permintaan ini tidak dapat dimulai. Silakan coba lagi.';

  @override
  String get journalPinSetupTitle => 'Buat PIN baru';

  @override
  String get journalPinSetupDescription =>
      'Pilih PIN 6 digit untuk menjaga privasi jurnalmu.';

  @override
  String get journalPinConfirmTitle => 'Konfirmasi PIN-mu';

  @override
  String get journalPinConfirmDescription =>
      'Masukkan PIN sekali lagi untuk memastikan kebenarannya.';

  @override
  String get journalPinRequiredHint =>
      'PIN diperlukan setiap kali kamu membuka Jurnal.';

  @override
  String get journalPinMismatchError => 'PIN tidak cocok. Silakan coba lagi.';

  @override
  String get journalPinSetupFailedError =>
      'PIN tidak dapat dibuat. Silakan coba lagi.';

  @override
  String get journalPinDeleteSemantics => 'Hapus digit';

  @override
  String get journalEnterPinTitle => 'Masukkan PIN-mu';

  @override
  String get journalEnterPinDescription =>
      'Masukkan PIN untuk membuka jurnalmu';

  @override
  String get journalSecureLedgerTitle => 'Keamanan Jurnal';

  @override
  String get journalProtectedTitle => 'Jurnalmu Terlindungi';

  @override
  String get journalProtectedDescription =>
      'PIN telah dibuat. Refleksi pribadimu kini terlindungi.';

  @override
  String get journalProtectedCta => 'Lihat Jurnal';

  @override
  String get journalLockedAppBarTitle => 'Akses Ditangguhkan';

  @override
  String get journalLockedTitle => 'Jurnal Terkunci';

  @override
  String get journalLockedCountdownLabel =>
      'Terlalu banyak percobaan yang salah. Silakan tunggu:';

  @override
  String get journalLockedDescription =>
      'Demi keamanan, akses jurnal dikunci sementara.';

  @override
  String get journalLockedBackHome => 'Kembali ke beranda';

  @override
  String get journalForgotPin => 'Lupa PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Atur Ulang PIN Jurnal';

  @override
  String get journalResetPinTitle => 'Atur Ulang PIN-mu';

  @override
  String get journalResetPinDescription =>
      'Masuk kembali untuk membuat PIN baru. PIN saat ini akan diganti.';

  @override
  String get journalResetPinWarning =>
      'Demi privasimu, PIN lama tidak dapat dipulihkan setelah diganti.';

  @override
  String get journalPinWrongError => 'PIN salah. Silakan coba lagi.';

  @override
  String get journalReauthAccountMismatchError =>
      'Login tersebut milik akun lain. Masuk dengan akun pemilik jurnal yang ingin kamu buka.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tersisa $countString percobaan',
      one: 'Tersisa 1 percobaan',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Izinkan The Priest membaca jurnalmu';

  @override
  String get journalAiOptinSubtitle =>
      'Pembacaan disesuaikan dengan tulisanmu.';

  @override
  String get journalAiOptinConsentTitle =>
      'Izinkan The Priest membaca jurnalmu?';

  @override
  String get journalAiOptinConsentDescription =>
      'Izinkan The Priest membaca jurnalmu untuk menyesuaikan pembacaan? Kamu dapat menonaktifkannya kapan saja.';

  @override
  String get journalAiOptinConsentAccept => 'Izinkan';

  @override
  String get journalAiOptinConsentDecline => 'Nanti saja';

  @override
  String get journalChangePinTitle => 'Ubah PIN jurnal';

  @override
  String get journalChangePinCurrentStep => 'Masukkan PIN saat ini';

  @override
  String get journalChangePinCurrentDescription =>
      'Konfirmasi identitasmu sebelum memilih PIN baru.';

  @override
  String get journalChangePinUpdatedTitle => 'PIN Jurnal Diperbarui';

  @override
  String get journalChangePinUpdatedDescription =>
      'Jurnalmu kini dilindungi dengan PIN baru.';

  @override
  String get journalChangePinUpdatedCta => 'Selesai';

  @override
  String get journalChangePinMismatchError =>
      'PIN tidak cocok. Masukkan kembali PIN baru.';

  @override
  String get journalChangePinWrongCurrentError => 'PIN saat ini salah.';

  @override
  String get journalChangePinSuccess => 'PIN jurnalmu telah diubah.';

  @override
  String get journalChangePinForgotCta => 'Lupa PIN-mu?';

  @override
  String get journalReauthExpiredError =>
      'Konfirmasi login terlalu lama. Masuk kembali untuk mengatur ulang PIN.';

  @override
  String get journalEmptyTitle => 'Jurnalmu menanti.';

  @override
  String get journalEmptyDescription =>
      'Catat pikiran, emosi, mimpi, atau refleksimu. Setiap catatan menjadi bagian dari perjalanan pribadimu.';

  @override
  String get journalEmptyCta => 'Tulis jurnal pertamamu';

  @override
  String get journalCalendarDayEmpty => 'Tidak ada catatan pada hari ini.';

  @override
  String get journalLockedPromptMessage =>
      'Masukkan PIN untuk mengakses fitur ini.';

  @override
  String get journalLockedPromptCta => 'Masukkan PIN';

  @override
  String get journalLoadFailedMessage => 'Jurnalmu tidak dapat dimuat.';

  @override
  String get journalRetryCta => 'Coba lagi';

  @override
  String get journalCalendarWeekdaySu => 'Min';

  @override
  String get journalCalendarWeekdayMo => 'Sen';

  @override
  String get journalCalendarWeekdayTu => 'Sel';

  @override
  String get journalCalendarWeekdayWe => 'Rab';

  @override
  String get journalCalendarWeekdayTh => 'Kam';

  @override
  String get journalCalendarWeekdayFr => 'Jum';

  @override
  String get journalCalendarWeekdaySa => 'Sab';

  @override
  String get journalCalendarDayEntriesEmpty =>
      'Tidak ada catatan untuk hari ini.';

  @override
  String get journalComposeWriteTitle => 'Tulis Jurnal';

  @override
  String get journalComposeEditTitle => 'Edit Jurnal';

  @override
  String get journalComposeSave => 'Simpan';

  @override
  String get journalComposeTitlePlaceholder => 'Judul';

  @override
  String get journalComposeBodyPlaceholder =>
      'Tulis apa yang ada di pikiranmu...';

  @override
  String get journalDetailTitle => 'Lihat Jurnal';

  @override
  String get journalDetailEditCta => 'Edit jurnal';

  @override
  String get journalDeleteConfirmTitle => 'Hapus Catatan?';

  @override
  String get journalDeleteConfirmDescription =>
      'Catatan ini akan dihapus secara permanen dari jurnalmu. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get journalDeleteConfirmCancelCta => 'Batal';

  @override
  String get journalDeleteConfirmCta => 'Hapus';

  @override
  String get journalSaveConfirmTitle => 'Jurnal tersimpan';

  @override
  String get journalSaveConfirmDescription =>
      'Refleksimu siap dibaca kembali kapan pun kamu mau.';

  @override
  String get journalSaveConfirmSaveCta => 'Lihat Jurnal';

  @override
  String get journalSaveConfirmDiscardCta => 'Kembali ke daftar';

  @override
  String get journalCancelTitle => 'Buang catatan jurnal ini?';

  @override
  String get journalCancelDescription =>
      'Jika kamu membuang catatan ini, perubahan yang belum disimpan akan hilang.';

  @override
  String get journalCancelKeepWritingCta => 'Lanjut Menulis';

  @override
  String get journalCancelDiscardCta => 'Buang catatan';

  @override
  String get journalSaveSuccessMessage => 'Jurnalmu berhasil disimpan.';

  @override
  String get journalBodyCannotBeEmpty => 'Isi jurnal tidak boleh kosong.';

  @override
  String get journalTitleCannotBeEmpty => 'Judul jurnal tidak boleh kosong.';

  @override
  String get deleteJournalLabel => 'Hapus Jurnal';

  @override
  String get conversationAskTitle => 'Tanya The Priest';

  @override
  String get conversationAskDescription =>
      'Ceritakan hal yang ingin kamu ketahui. The Priest akan menelaah baganmu untuk memberikan wawasan dan panduan.';

  @override
  String get conversationAskPlaceholder => 'Tulis pertanyaanmu...';

  @override
  String get conversationAskQuotaExhausted =>
      'Pertanyaanmu untuk hari ini sudah habis. Silakan kembali besok.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Kamu sudah memakai semua pertanyaan untuk The Priest hari ini';

  @override
  String get conversationAskQuotaUpgrade =>
      'Tingkatkan ke Astara Pro untuk berbincang dengan The Priest dan mendapat panduan khusus untukmu.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Tersisa $remaining/$total pertanyaan hari ini';
  }

  @override
  String get conversationAskSuggestions => 'Bingung mau bertanya apa?';

  @override
  String get conversationAskSendSemantics => 'Kirim pertanyaan';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Riwayat, balasan belum dibaca';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'Untuk mencapai tujuanku hari ini, sebaiknya aku berkirim pesan atau bertemu langsung?';

  @override
  String get conversationGuideTravelOrSave =>
      'Dalam waktu dekat, sebaiknya aku bepergian atau menabung?';

  @override
  String get conversationGuideExReturn => 'Mungkinkah mantanku kembali?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'Riwayat';

  @override
  String get conversationQuestionsTitle => 'Pertanyaan';

  @override
  String get askLetterListTitle => 'Suratmu';

  @override
  String get askLetterListSubtitle => 'Kotak masuk panduan Weda';

  @override
  String get askLetterListToday => 'Hari ini';

  @override
  String get askLetterListYesterday => 'Kemarin';

  @override
  String get askLetterListEmpty => 'Suratmu akan muncul di sini.';

  @override
  String get askLetterListComposeSemantics => 'Tanya The Priest';

  @override
  String get conversationListEmptyTitle => 'Kotak suratmu masih sepi.';

  @override
  String get conversationListEmptyDescription =>
      'Kirim pertanyaan pertamamu untuk mendapat balasan dari The Priest.';

  @override
  String get conversationListStartAsking => 'Mulai Bertanya';

  @override
  String get conversationSuggestionTopicGeneral => 'Umum';

  @override
  String get conversationSuggestionTopicSelf => 'Diri';

  @override
  String get conversationSuggestionTopicLove => 'Cinta';

  @override
  String get conversationSuggestionTopicSocial => 'Sosial';

  @override
  String get conversationSuggestionTopicWork => 'Pekerjaan';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Perubahan tak terduga apa yang mungkin muncul minggu ini, dan bagaimana saya bisa mempersiapkannya?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Ada hal penting yang harus saya tangani hari ini. Energi apa yang mendukung saya?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Bagaimana sebaiknya saya mengatur minggu ini agar hari-hari terbaik saya dimanfaatkan dengan baik?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Satu hal apa yang perlu saya fokuskan agar hari esok berjalan baik?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Tema apa yang mewarnai minggu saya, dan ke mana perhatian saya sebaiknya diarahkan?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Melihat sisa tahun ini, di mana titik balik saya?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Saya sedang mempertimbangkan pilihan hidup yang besar. Kapan pikiran saya paling jernih untuk memutuskannya?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Saya ingin berlibur. Kapan waktu terbaik tahun ini untuk bepergian?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Saya ingin memulai hidup baru di kota lain. Apakah waktunya tepat?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Apa yang perlu saya pertimbangkan sebelum menetap di rumah sendiri?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Saya ingin membeli sesuatu yang cukup mahal. Sebaiknya saya lanjutkan atau tunda dulu?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Saya ingin memperbarui penampilan. Apakah sekarang waktu yang tepat untuk berubah?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Fase hidup mana yang membawa pertumbuhan dan hasil terbesar bagi saya?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Saya terus menghadapi situasi yang sama. Pola apa yang perlu saya putus?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Saya sedang melalui masa sulit. Apa yang bisa membantu saya bangkit?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Banyak hal dalam hidup saya sedang berubah. Apa yang bisa menjadi pegangan saya?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Hidup saya sedang berjalan baik. Bagaimana saya menjaga masa baik ini?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Mimpi semalam masih terlintas di pikiran saya. Pesan apa yang mungkin dibawanya?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Ritual kecil atau simbol keberuntungan apa yang bisa meningkatkan energi saya minggu ini?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Apa yang perlu saya pelajari tahun ini?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Siapa diri saya sebenarnya, di balik peran yang saya jalani sehari-hari?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Bakat alami apa yang belum saya manfaatkan, dan kebiasaan apa yang menghambat saya?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Apa yang bisa membantu saya lebih percaya pada diri sendiri dan teguh menjadi diri saya?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Ada bagian diri yang sulit saya sukai. Bagaimana saya bisa berdamai dengannya?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Bidang kehidupan mana yang siap saya kembangkan berikutnya?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Apa yang benar-benar membuat saya bahagia, dan bagaimana saya memberi lebih banyak ruang untuknya?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Saya sering terlalu memikirkan pilihan. Bagaimana saya bisa memutuskan dengan lebih tenang?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Bagaimana saya membedakan intuisi dan ketakutan?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Latihan hening seperti apa yang paling bisa menenangkan pikiran saya?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Pada waktu apa dalam sehari saya secara alami merasa paling tenang dan seimbang?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Suasana hati saya naik turun. Apa yang bisa membantu saya lebih stabil setiap hari?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Semangat saya untuk beraktivitas menurun. Apa yang bisa membangkitkan motivasi saya?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Saya merasa terbebani oleh semua yang harus saya tangani. Bagaimana saya meringankannya?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Belakangan saya kehilangan arah. Langkah kecil apa yang bisa membantu saya menemukannya lagi?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Apa cara paling sehat bagi saya untuk melepas penat setelah hari yang menegangkan?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Rutinitas harian apa yang bisa membantu saya merasa prima?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Apa yang sebenarnya mendasari hubungan saya dengan uang?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Apa yang dikatakan bagan kelahiran saya tentang kebutuhan emosional saya?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Bagaimana saya bisa lebih menyayangi diri saat melakukan kesalahan?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Kebiasaan merawat diri apa yang paling sesuai dengan bagan saya?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Pada fase hidup mana saya paling terbuka untuk menemukan cinta yang mendalam?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Apakah cinta akan datang dalam beberapa bulan mendatang?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Apa yang menanti kehidupan cinta saya dalam dua belas bulan ke depan?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Apa yang mungkin menghalangi saya menemukan orang yang tepat?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Mungkinkah seseorang di sekitar saya memiliki perasaan yang belum saya sadari?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Saya baru bertemu seseorang yang menarik perhatian saya. Apakah hubungan ini layak dijajaki?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Mungkinkah calon pasangan saya sudah ada di lingkaran pergaulan saya?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Saya memendam perasaan pada seseorang. Bagaimana sebaiknya saya mengungkapkannya?';

  @override
  String get conversationSuggestionLoveDate =>
      'Kencan seperti apa yang bisa membantu saya membangun hubungan yang tulus?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Kualitas apa yang perlu saya cari dalam pasangan hidup?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Dalam hal apa saya dan pasangan cocok secara alami, dan dalam hal apa kami berbenturan?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Bagaimana kami bisa makin dekat dan membangun hubungan yang lebih dalam?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Kebiasaan apa yang diam-diam bisa merusak hubungan saya?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Apakah saya dan pasangan menginginkan masa depan yang sejalan?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Belakangan hubungan kami terasa berbeda. Bagaimana saya bisa kembali dekat dengan pasangan?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Kedekatan kami terasa datang dan pergi. Apa yang mendasari pola tarik ulur ini?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Apakah kami siap tinggal bersama?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Kapan pernikahan mungkin menjadi bagian dari perjalanan saya?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Apa yang bisa saya pelajari dari hubungan terakhir tentang kebutuhan saya dalam cinta?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Hati saya masih terluka setelah putus. Apa yang bisa membantu saya pulih?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Hubungan mana yang menguatkan saya, dan mana yang menguras energi saya?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Saya sering kecewa pada orang lain. Apakah harapan saya realistis?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Bagaimana orang lain melihat saya saat pertama kali bertemu?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Saya diundang ke sebuah acara. Apakah acara itu layak saya hadiri?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Bagaimana saya membahas urusan uang dengan teman tanpa merusak persahabatan?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Saya butuh dukungan tetapi sulit memintanya. Bagaimana sebaiknya saya menghubungi orang lain?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Keluarga punya rencana yang tidak sesuai dengan diri saya. Bagaimana saya menyampaikan jalan pilihan saya?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Bagaimana saya bisa lebih mudah mendapat teman baru?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Orang seperti apa yang paling cocok menjadi teman saya?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Bagaimana saya bisa menjadi teman yang lebih baik bagi orang yang saya sayangi?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Saya berselisih dengan teman dekat. Bagaimana kami bisa memperbaiki hubungan?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Bagaimana saya memperbaiki hubungan dengan keluarga?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Bagaimana sebaiknya saya menghadapi ketegangan dengan kerabat atau mertua?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Bagaimana saya menetapkan batas tanpa menyakiti orang yang saya sayangi?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Mengapa saya terkadang merasa kesepian meski dikelilingi banyak orang?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Bagaimana saya bisa menyampaikan pikiran dan perasaan dengan lebih jelas kepada orang lain?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Seseorang terus menunjukkan ketertarikan, tetapi saya tidak merasakan hal yang sama. Bagaimana saya menolaknya dengan baik?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Apakah sekarang waktu yang tepat untuk bergabung dengan komunitas, klub, atau kelompok baru?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Kapan waktu yang baik untuk merencanakan pertemuan keluarga atau reuni dengan teman lama?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Bagaimana saya bisa berkontribusi bagi orang-orang dan komunitas di sekitar saya?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Apa yang bisa saya lakukan tahun ini untuk memajukan karier?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Apakah sekarang waktu yang tepat untuk meminta kenaikan gaji?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Pekerjaan saya sekarang tidak lagi menarik. Pekerjaan seperti apa yang akan terasa bermakna?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Saya bimbang antara bertahan dan keluar dari pekerjaan. Apa yang perlu saya pertimbangkan?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Bagaimana agar pencarian pekerjaan saya berikutnya berjalan lancar?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Bagaimana saya membangun hubungan kerja yang lebih baik dengan atasan?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Saya ditawari peran lebih besar tetapi khawatir dengan reaksi tim. Bagaimana sebaiknya saya menghadapinya?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Secara alami, pemimpin seperti apa saya, dan bagaimana saya menggali potensi terbaik tim?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Bagaimana agar gagasan saya didengar di tempat kerja?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Ke mana arah karier saya secara keseluruhan tahun ini?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Pekerjaan seperti apa yang sesuai dengan bakat alami saya?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Apakah saya punya bekal untuk bekerja mandiri?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Saya punya ide bisnis. Apakah sekarang waktu yang tepat untuk memulainya?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Apa yang perlu saya pikirkan sebelum berbisnis dengan orang yang saya kenal?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Bisnis saya sedang sepi. Apa yang bisa membantunya pulih?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Apakah kembali belajar bisa memberi dorongan karier yang saya cari?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Bagaimana saya bisa belajar dengan cara yang sesuai dengan pola pikir saya?';

  @override
  String get conversationSuggestionWorkExam =>
      'Ujian penting akan segera tiba. Bagaimana saya tetap tenang dan tampil sebaik mungkin?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Langkah apa yang bisa membantu saya merasa lebih aman secara finansial?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Saya sudah menyisihkan uang. Bagaimana sebaiknya saya mengembangkannya?';

  @override
  String get conversationComposeDescription =>
      'Ceritakan apa yang ada di pikiranmu. The Priest akan memakai baganmu untuk memberi konteks dan panduan.';

  @override
  String get conversationComposePlaceholder => 'Masukkan pertanyaanmu...';

  @override
  String get conversationComposeQuoteLabel => 'Bertanya kepada The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Hapus kutipan';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Dikutip: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Percakapan tidak dapat dimuat.';

  @override
  String get conversationListErrorDescription =>
      'Periksa koneksimu dan coba lagi.';

  @override
  String get conversationListRetry => 'Coba lagi';

  @override
  String get conversationComposeLocationUnavailable =>
      'Lokasimu saat ini tidak dapat ditentukan. Aktifkan akses lokasi dan coba lagi.';

  @override
  String get conversationDetailYourLabel => 'Kamu';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel =>
      'The Priest sedang membaca';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Menelaah baganmu untuk memahami konteks dan memberi panduan';

  @override
  String get conversationWaitingReviewingShared =>
      'Menelaah lebih dekat ceritamu';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Menjelajahi hal yang penting bagimu';

  @override
  String get conversationWaitingConnectingInformation =>
      'Menghubungkan informasi yang kamu berikan';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Mempertimbangkan berbagai sudut pandang atas pertanyaanmu';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Merangkum poin-poin utama';

  @override
  String get conversationWaitingPreparingAnswer => 'Menyiapkan jawaban untukmu';

  @override
  String get conversationWaitingReadingChart => 'Membaca bagan kelahiranmu';

  @override
  String get conversationWaitingQuestionInChart =>
      'Menelaah pertanyaanmu dalam konteks bagan';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Menghubungkan unsur-unsur dalam bagan kelahiranmu';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Mencari kaitan yang relevan dalam baganmu';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Menjelajahi tema menonjol dalam bagan kelahiranmu';

  @override
  String get conversationWaitingChartAndInterest =>
      'Menghubungkan baganmu dengan hal yang penting bagimu';

  @override
  String get conversationWaitingChartPerspectives =>
      'Mencari sudut pandang lain dalam bagan kelahiranmu';

  @override
  String get conversationWaitingChartConsiderations =>
      'Menelaah baganmu untuk menemukan hal yang bisa dipertimbangkan';

  @override
  String get conversationWaitingDistillingUseful =>
      'Merangkum hal yang mungkin bermanfaat bagimu';

  @override
  String get conversationWaitingConnectingContext =>
      'Menghubungkan sudut pandang dengan situasimu';

  @override
  String get conversationWaitingClearExplanation =>
      'Menyusun penjelasan yang jelas dan mudah dipahami';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Merangkum sudut pandang dan saran untukmu';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Mempertimbangkan saran yang sesuai dengan ceritamu';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Menyusun poin utama untuk jawabanmu';

  @override
  String get conversationDetailIncomplete => 'Jawaban belum lengkap';

  @override
  String get conversationDetailGenerationFailed =>
      'Jawaban tidak dapat dibuat.';

  @override
  String get conversationDetailRetryGeneration => 'Tanya lagi';

  @override
  String get conversationDetailReconnecting =>
      'Mencoba menghubungkan kembali...';

  @override
  String get conversationDetailOffline =>
      'Kamu sedang melihat pesan tersimpan. Sambungkan kembali untuk memuat jawaban terbaru.';

  @override
  String get conversationDetailLoadingOlder => 'Memuat pesan lama';

  @override
  String get conversationDetailRetryOlder => 'Coba lagi';

  @override
  String get conversationDetailJumpToLatest => 'Ke pesan terbaru';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Percakapan ini tidak dapat dimuat.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Periksa koneksimu dan coba lagi.';

  @override
  String get conversationDetailRetry => 'Coba lagi';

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
  String get settingsAstrologySystemTitle => 'Sistem Astrologi';

  @override
  String get settingsNotificationsTitle => 'Notifikasi';

  @override
  String get settingsNotificationsStatusChecking => 'Memeriksa…';

  @override
  String get settingsNotificationsStatusEnabled => 'Aktif';

  @override
  String get settingsNotificationsStatusProvisional => 'Sementara';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Belum diatur';

  @override
  String get settingsNotificationsStatusDisabled => 'Nonaktif';

  @override
  String get settingsNotificationsStatusUnavailable => 'Tidak tersedia';

  @override
  String get westernDescription =>
      'Astrologi sideris yang dimodernisasi melalui sudut pandang Barat. Berfokus pada kepribadian individu, kedalaman emosi, hubungan, dan interaksi planet';

  @override
  String get westernSystemName => 'Astrologi Sideris';

  @override
  String get vedicDescription =>
      'Astrologi Weda (Jyotish) yang berfokus pada Nakshatra, Dasha, siklus kehidupan, dan waktu kemunculan tema penting';

  @override
  String get settingsReadingVoiceTitle => 'Gaya Pembacaan';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Pencerita Puitis';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Pilih arketipe yang memandu penafsiran kosmismu';

  @override
  String get settingsReadingDepthTitle => 'Kedalaman Pembacaan';

  @override
  String get settingsReadingDepthBalanced => 'Seimbang';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Tentukan tingkat perincian spiritual untuk Peta Kehidupanmu';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN Keamanan Jurnal';

  @override
  String get settingsJournalSecurityPinCreate => 'Buat PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Ubah PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'LANGGANAN & DOMPET';

  @override
  String get settingsCurrentSubscriptionTitle => 'Langganan Saat Ini';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'Gratis (Aktif)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (Aktif)';

  @override
  String get settingsRestorePurchasesTitle => 'Pulihkan Pembelian';

  @override
  String get settingsLegalsSectionTitle => 'HUKUM';

  @override
  String get settingsTermsAndConditionsTitle => 'Syarat & Ketentuan';

  @override
  String get settingsPrivacyPolicyTitle => 'Kebijakan Privasi';

  @override
  String get settingsLogoutTitle => 'Keluar';

  @override
  String get settingsDeleteAccountTitle => 'Hapus Akun';

  @override
  String get settingsLanguageTitle => 'Bahasa';

  @override
  String get settingsLanguageOptionEnglish => 'Inggris';

  @override
  String get settingsLanguageOptionVietnamese => 'Vietnam';

  @override
  String get somethingWentWrong => 'Terjadi kesalahan, silakan coba lagi.';

  @override
  String get updateSuccess => 'Berhasil diperbarui.';

  @override
  String get logoutConfirmTitle => 'Keluar untuk sementara?';

  @override
  String get logoutConfirmDescription =>
      'Kamu bisa masuk kembali kapan saja. Jurnal, pembacaan, dan perjalananmu akan tetap tersimpan aman.';

  @override
  String get logoutConfirmStay => 'Tetap di sini';

  @override
  String get deleteAccountConfirmTitle => 'Hapus Akunmu?';

  @override
  String get deleteAccountConfirmDescription =>
      'Akunmu akan dinonaktifkan sekarang dan dihapus permanen setelah 30 hari. Masuk sebelum batas waktu itu dan konfirmasikan pengaktifan kembali untuk membatalkan penghapusan. Setelah 30 hari, kamu akan kehilangan:';

  @override
  String get deleteAccountJournalData => 'Semua catatan & jurnal pribadi';

  @override
  String get deleteAccountAskHistory => 'Seluruh riwayat pertanyaan astrologi';

  @override
  String get deleteAccountSubscriptionData => 'Data langganan';

  @override
  String get deleteAccountPermanently => 'Hapus Akun dalam 30 Hari';

  @override
  String get reactivateAccountTitle => 'Aktifkan kembali akunmu?';

  @override
  String get reactivateAccountDescription =>
      'Akunmu dijadwalkan untuk dihapus. Jika dilanjutkan, akun akan aktif kembali, permintaan penghapusan dibatalkan, dan hitung mundur 30 hari dihentikan. Jurnal dan pembacaanmu akan tetap tersedia.';

  @override
  String get reactivateAccountConfirm => 'Aktifkan kembali dan masuk';

  @override
  String get reactivateAccountCancel => 'Tetap jadwalkan penghapusan';

  @override
  String get commonCancel => 'Batal';

  @override
  String get deleteAccountSuccess =>
      'Akunmu dinonaktifkan dan dijadwalkan untuk dihapus dalam 30 hari.';

  @override
  String get logoutSuccess => 'Kamu berhasil keluar.';

  @override
  String get conversationLocationPermissionTitle =>
      'Izinkan lokasi untuk bertanya kepada The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Lokasimu membantu The Priest memberi panduan sesuai tempatmu berada. Pertanyaan dan deskripsinya tetap tersimpan di sini dan belum akan dikirim sampai kamu mengizinkan akses lokasi.';

  @override
  String get conversationLocationPermissionAction => 'Izinkan lokasi';

  @override
  String get conversationLocationSettingsDescription =>
      'Akses lokasi Astara dinonaktifkan. Aktifkan di Pengaturan, lalu kembali untuk melanjutkan. Pertanyaan dan deskripsinya akan tetap tersimpan di sini sampai akses diberikan.';

  @override
  String get onboardingLocationTitle => 'Sebelum kita mulai';

  @override
  String get onboardingLocationDescription =>
      'Sesekali kami mungkin meminta lokasimu agar pembacaan lebih akurat. Kami tidak akan pernah membagikan atau menjual lokasimu kepada pihak ketiga.';

  @override
  String get onboardingLocationAllow => 'Izinkan';

  @override
  String get onboardingLocationSkip => 'Lewati dulu';

  @override
  String get locationPermissionSettingsTitle => 'Aktifkan akses lokasi';

  @override
  String get locationPermissionSettingsDescription =>
      'Lokasi Astara dinonaktifkan. Aktifkan di Pengaturan agar pembacaan sesuai dengan tempatmu berada.';

  @override
  String get locationPermissionSettingsOpenAction => 'Buka Pengaturan';

  @override
  String get locationPermissionSettingsDismiss => 'Nanti saja';

  @override
  String get notificationPermissionSettingsTitle => 'Aktifkan notifikasi';

  @override
  String get notificationPermissionSettingsDescription =>
      'Notifikasi Astara dinonaktifkan. Aktifkan di Pengaturan agar tetap mendapat kabar terbaru.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Buka Pengaturan';

  @override
  String get rectificationScreenTitle => 'Rektifikasi Waktu Lahir';

  @override
  String get rectificationIntroParagraph1 =>
      'Waktu lahir yang akurat membantu meningkatkan ketepatan bagan kelahiran dan Peta Kehidupanmu.';

  @override
  String get rectificationIntroParagraph2 =>
      'AI kami membandingkan peristiwa penting dalam hidupmu di masa lalu untuk memperkirakan waktu lahir yang paling sesuai dengan informasi yang tersedia.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Rektifikasi pertamamu sepenuhnya gratis.';

  @override
  String get rectificationIntroStartButton => 'Mulai';

  @override
  String get rectificationScreeningStepLabel => 'LANGKAH 1/2: PENYARINGAN';

  @override
  String get rectificationScreeningTitle => 'Apakah kamu tahu waktu lahirmu?';

  @override
  String get rectificationScreeningSubtitle =>
      'Informasi ini membantu AI menentukan arah analisis yang tepat.';

  @override
  String get rectificationScreeningRangeTitle => 'Hanya tahu rentang waktunya';

  @override
  String get rectificationScreeningRangeFromLabel => 'Dari';

  @override
  String get rectificationScreeningRangeToLabel => 'Sampai';

  @override
  String get rectificationScreeningRangeError =>
      'Rentang harus lebih dari 0 dan maksimal 4 jam.';

  @override
  String get rectificationScreeningNoteAdd => 'Tambah catatan';

  @override
  String get rectificationScreeningNoteHide => 'Sembunyikan catatan';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Contoh: Ibu bilang saya lahir sekitar makan siang, kira-kira pukul 11.00 sampai 13.00.';

  @override
  String get rectificationScreeningContinueButton => 'Lanjutkan';

  @override
  String get rectificationQaStepLabel => 'LANGKAH 2/2: INFORMASI';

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
  String get rectificationQaPriestSubtitle => 'Menganalisis bagan kelahiranmu';

  @override
  String get rectificationQaComposerPlaceholder => 'Masukkan jawabanmu...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest sedang membaca baganmu';

  @override
  String get rectificationQaQuotaExhausted =>
      'Kamu sudah memakai rektifikasi bulan ini. Kembali bulan depan untuk menyempurnakan waktu lahirmu lagi.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Rektifikasi gratis untuk akun ini sudah digunakan. Tingkatkan ke Pro untuk menyempurnakan waktu lahirmu lagi.';

  @override
  String get rectificationQaResultLabel => 'Hasil awal';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Asenden / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Terapkan';

  @override
  String get rectificationQaResultSkipButton => 'Lewati';

  @override
  String get rectificationApplySheetTimeLabel => 'Waktu Lahir Pilihan';

  @override
  String get rectificationApplySheetWarning =>
      'Kamu bisa mengubah waktu pilihanmu dalam 2 hari. Setelah itu, baganmu dikunci dan kamu perlu memulai rektifikasi baru untuk menyempurnakannya.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 hari';

  @override
  String get rectificationApplySheetConfirmButton => 'Konfirmasi & Terapkan';

  @override
  String get rectificationApplySheetBackButton => 'Kembali';

  @override
  String get rectificationApplyToastSuccess =>
      'Peta Kehidupan terbuka! Kamu punya 2 hari untuk mengganti pilihan secara gratis.';

  @override
  String get rectificationSwapCountdownLabel => 'Sisa waktu untuk mengedit';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days hr';
  }

  @override
  String get rectificationSwapExplanation =>
      'Kamu masih dalam masa pergantian gratis 2 hari. Pilih opsi lain di bawah jika ingin menyesuaikan lagi:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'Keyakinan $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Terapkan pilihan baru';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'Atau ingin mulai dari awal?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Rektifikasi lagi';

  @override
  String get currentSubscriptionTitle => 'Langgananmu';

  @override
  String get currentSubscriptionSubtitle =>
      'Kelola paketmu dan lihat fitur yang disertakan';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro Bulanan';

  @override
  String get currentSubscriptionPlanYearly => 'Pro Tahunan';

  @override
  String get currentSubscriptionStatusActive => 'AKTIF';

  @override
  String get currentSubscriptionStatusGracePeriod => 'MASA TENGGANG';

  @override
  String get currentSubscriptionStatusBillingRetry => 'PENAGIHAN ULANG';

  @override
  String get currentSubscriptionStatusExpired => 'KEDALUWARSA';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Perpanjangan berikutnya: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Berakhir pada: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ bulan';

  @override
  String get currentSubscriptionPerYear => '/ tahun';

  @override
  String get currentSubscriptionThanks =>
      'Akses Pro-mu sudah sepenuhnya aktif. Terima kasih telah menjadi bagian dari Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'FITUR PRO YANG DISERTAKAN';

  @override
  String get currentSubscriptionPurchased =>
      'Kamu sudah Pro. Semua fitur premium terbuka.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Pembacaan audio Jyotishi tanpa batas';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Pembacaan bagan kelahiran mendalam';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Dukungan dan panduan astrolog prioritas';

  @override
  String get vedicProAdFreeEnvironment => 'Pengalaman tanpa iklan';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Pencadangan & sinkronisasi jurnal luring terenkripsi';

  @override
  String get journalSignInToReset => 'Masuk untuk Mengatur Ulang';

  @override
  String get journalResetSuccessTitle => 'PIN-mu Telah Diatur Ulang';

  @override
  String get journalResetSuccessDescription =>
      'PIN barumu siap. Kamu kini bisa memakainya untuk membuka jurnal.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'PIN jurnalmu telah diperbarui. Gunakan PIN baru saat membuka jurnal berikutnya.';

  @override
  String get journalBackToSettings => 'Kembali ke Pengaturan';

  @override
  String get userNotAuthenticated => 'Pengguna belum terautentikasi';

  @override
  String get commonSendFailedRetry => 'Gagal mengirim, coba lagi';

  @override
  String get commonSending => 'Mengirim';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
      one: '1 jam',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Pulihkan Akses Kosmis';

  @override
  String get recoverCosmicAccessDescription =>
      'Sudah membeli Pro dengan akun App Store ini atau di perangkat sebelumnya? Ketuk di bawah untuk memulihkan dan memverifikasi pembelianmu.';

  @override
  String get synastryWindowOneYear => '1 tahun ke depan';

  @override
  String get synastryWindowThreeYears => '± 3 tahun';

  @override
  String get synastryWindowSevenYears => '7 tahun ke depan';

  @override
  String get synastryEmptyProfiles =>
      'Tambahkan pasangan untuk mengetahui kecocokan kalian.';

  @override
  String get synastryAddProfile => 'Tambah pasangan';

  @override
  String get synastryIntentLabel => 'Tujuan hubungan';

  @override
  String get synastryIntentLove => 'Cinta';

  @override
  String get synastryIntentFriendship => 'Persahabatan';

  @override
  String get synastryIntentPartnership => 'Kemitraan';

  @override
  String get synastrySubmit => 'Jelajahi kecocokan';

  @override
  String synastryRemaining(int count) {
    return 'Sisa pembacaan: $count';
  }

  @override
  String get synastryScreenTitle => 'Kecocokan Bagan';

  @override
  String get synastryScreenSubtitle =>
      'Bandingkan dua bagan kelahiran menggunakan prinsip Kundli Milan untuk menjelajahi pola kecocokan kalian.';

  @override
  String get synastryOwnChartLabel => 'Baganmu';

  @override
  String get synastryPartnerChartLabel => 'Bagan mereka';

  @override
  String get synastryAddChartAction => 'Tambah';

  @override
  String get synastryFeatureCompatibilityPoints => 'Poin kecocokan';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Konjungsi planet';

  @override
  String get synastryFeatureKarmicBonding =>
      'Indikator ikatan spiritual dan karma';

  @override
  String get synastryFeatureSealedRemedies =>
      'Saran astrologi tersegel dari The Priest';

  @override
  String get synastryHistoryTitle => 'Pasangan yang sudah kamu periksa';

  @override
  String synastryProfileCapFree(int count) {
    return 'Batas $count profil (Gratis) sudah tercapai.';
  }

  @override
  String get synastryProfileCapUpgrade => 'Tingkatkan ke Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Batas $count profil (Pro) sudah tercapai.';
  }

  @override
  String get synastryReadingPendingLabel => 'Memuat';

  @override
  String get synastryBirthDateHint => 'DD / MM / YYYY';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Rentang pembacaan';

  @override
  String get synastrySheetTitle => 'Tambah orang baru';

  @override
  String get synastrySheetSubtitle =>
      'Masukkan detail kelahiran dengan akurat agar perhitungan kecocokan Ashtakoota tepat.';

  @override
  String get synastryBirthDateLabel => 'Tanggal lahir';

  @override
  String get synastryBirthTimeLabel => 'Waktu lahir';

  @override
  String get synastrySaveProfile => 'Simpan pasangan';

  @override
  String get synastryPendingTitle => 'Menganalisis kecocokan...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest sedang membaca dan menghubungkan detail untuk menyiapkan pembacaan pribadi bagimu. Ini mungkin memerlukan beberapa menit!';

  @override
  String get synastryPendingPreparationTitle => 'Mengumpulkan detail';

  @override
  String get synastryPendingPreparationDescription =>
      'Membandingkan data kecocokan kalian';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Menyusun detail kalian berdua';

  @override
  String get synastryPendingPreparationDescription3 => 'Memadukan kedua bagan';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Menyiapkan data pembacaanmu';

  @override
  String get synastryPendingNarrativeTitle => 'Membaca kecocokan kalian';

  @override
  String get synastryPendingNarrativeDescription =>
      'Menghubungkan unsur-unsur pembacaanmu';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Menjelajahi titik kedekatan kalian';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Menelaah persamaan dan perbedaan';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Mempertimbangkan cara kalian berhubungan';

  @override
  String get synastryPendingFinalizationTitle => 'Menyelesaikan';

  @override
  String get synastryPendingFinalizationDescription =>
      'Hasilmu akan disimpan di Notifikasi';

  @override
  String get synastryPendingLeaveHint =>
      'Kamu bisa meninggalkan halaman ini dan kembali nanti.';

  @override
  String get welcomeToPro => 'Selamat Datang di Astara Pro';

  @override
  String get synastryViewLabel => 'Lihat sinastri';

  @override
  String get lifeAspectUnlockReadingButton => 'Buka pembacaan lengkap';

  @override
  String get synastryLockedUnlockButton => 'Buka surat lengkap';

  @override
  String get synastryLettersScreenTitle => 'Surat';

  @override
  String get synastryLettersEmpty =>
      'Belum ada surat kecocokan. Jelajahi Sinastri untuk memulainya.';

  @override
  String get synastryLettersErrorTitle => 'Suratmu tidak dapat dimuat.';

  @override
  String get synastryLettersErrorDescription =>
      'Periksa koneksimu dan coba lagi.';

  @override
  String get synastryLettersRetry => 'Coba lagi';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Surat kecocokan — $intent dengan $name';
  }

  @override
  String get synastryLetterStateSealed => 'Tersegel';

  @override
  String get synastryLetterStateOpened => 'Terbuka';

  @override
  String get synastryLetterStateLocked =>
      'Paketmu telah berakhir. Tingkatkan lagi untuk membuka surat ini.';

  @override
  String get synastryResultScreenTitle => 'Hasil Sinastri';

  @override
  String get synastryResultSealedTitle => 'Ketuk untuk membuka pembacaanmu';

  @override
  String get synastryResultSealedSubtitle =>
      'Temukan yang diungkap bintang tentang hubungan kalian.';

  @override
  String get synastryResultOpenErrorTitle => 'Surat ini tidak dapat dibuka.';

  @override
  String get synastryReadingScreenTitle => 'Surat Kecocokan Tersegel';

  @override
  String get synastryReadingTabOverview => 'Ringkasan';

  @override
  String get synastryReadingTabScore => 'Skor Kecocokan';

  @override
  String get synastryReadingHighlightsHeading => 'Sorotan Pembacaan';

  @override
  String get synastryReadingKootaHeading => 'Detail Ashta Koota (8 Koota)';

  @override
  String get synastryReadingLockedTitle => 'Surat ini terkunci';

  @override
  String get synastryReadingLockedDescription =>
      'Tingkatkan ke Pro untuk membaca surat kecocokan ini lagi.';

  @override
  String get synastryReadingTightConjunctionsHeading => 'Konjungsi Dekat';

  @override
  String get synastryReadingOverviewLabel => 'Ringkasan Sinastri Astrologis';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Asendenmu berada di $signA\nAsenden $partnerName berada di $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Hubungan penguasa asenden dengan $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Penguasa yang sama';

  @override
  String get synastryLordRelationshipFriend => 'Penguasa bersahabat';

  @override
  String get synastryLordRelationshipEnemy => 'Penguasa bermusuhan';

  @override
  String get synastryLordRelationshipNeutral => 'Penguasa netral';

  @override
  String get synastryReadingLagnaSameSign => 'Zodiak asenden yang sama';

  @override
  String get synastryReadingLunarMansionsHeading => 'Jalur Rasi Bulan';

  @override
  String get synastryDashaTagSupportive => 'Menguntungkan';

  @override
  String get synastryDashaTagNeutral => 'Netral';

  @override
  String get synastryDashaTagCaution => 'Perlu hati-hati';

  @override
  String get synastryDashaJourneyThisYear =>
      'Perjalanan hubungan kalian tahun ini';

  @override
  String get synastryDashaLevelMajor => 'Utama';

  @override
  String get synastryDashaLevelSub => 'Sub';

  @override
  String get synastryDashaLevelSubSub => 'Sub-sub';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peristiwa',
      one: '1 peristiwa',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Sangat kuat';

  @override
  String get synastryConjunctionStrengthStrong => 'Tarikan kuat';

  @override
  String get synastryConjunctionStrengthModerate => 'Pengaruh stabil';

  @override
  String get synastrySubmissionSuccess => 'Profil berhasil dibuat';

  @override
  String get synastryKootaSocialArchetype => 'Arketipe Sosial';

  @override
  String get synastryKootaMutualAttractionType =>
      'Jenis Ketertarikan Timbal Balik';

  @override
  String get synastryKootaLunarFortuneCycle => 'Siklus Keberuntungan Bulan';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Jenis Kecocokan Naluriah';

  @override
  String get synastryKootaMentalRapport => 'Keselarasan Pikiran';

  @override
  String get synastryKootaTemperamentGroup => 'Kelompok Temperamen';

  @override
  String get synastryKootaMoonSignHarmony => 'Keharmonisan Zodiak Bulan';

  @override
  String get synastryKootaElementalChannel => 'Saluran Unsur';

  @override
  String get synastryKootaUnknown => 'Faktor Kecocokan';

  @override
  String get contentReadingLoadFailedTitle => 'Pembacaanmu tidak dapat dimuat';

  @override
  String get contentReadingLoadFailedDescription =>
      'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get calendarPersonalPhases => 'Fase pribadi';

  @override
  String get calendarPersonalIntervals => 'Interval pribadi asli';

  @override
  String get calendarMuhurtaWindows => 'Waktu sesuai tujuan';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count rentang waktu tidak disertakan dalam kutipan.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count interval tidak disertakan dalam kutipan.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Lanjutkan tanpa waktu lahirmu?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Anda dapat melanjutkan sekarang. Cari dan terapkan waktu lahir Anda di Siklus nanti untuk membuka Peta Kehidupan.';

  @override
  String get onboardingUnknownTimeAgree => 'Setuju';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'Cari waktu lahir';

  @override
  String get nakshatraAshwini => 'Ashwini (Penyembuhan & Pembaruan)';

  @override
  String get nakshatraBharani => 'Bharani (Mengandung & Transformasi)';

  @override
  String get nakshatraKrittika => 'Krittika (Pemotongan & Pemurnian)';

  @override
  String get nakshatraRohini => 'Rohini (Pertumbuhan & Kesuburan)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Pencarian & Penemuan)';

  @override
  String get nakshatraArdra => 'Ardra (Badai & Transformasi)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Pembaruan & Kembali)';

  @override
  String get nakshatraPushya => 'Pushya (Pemeliharaan & Pertumbuhan)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Pelukan & Ikatan)';

  @override
  String get nakshatraMagha => 'Magha (Kebangsawanan & Leluhur)';

  @override
  String get nakshatraPurvaPhalguni =>
      'Purva Phalguni (Kesenangan & Kreativitas)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (Kemitraan & Komitmen)';

  @override
  String get nakshatraHasta => 'Hasta (Keterampilan & Keahlian)';

  @override
  String get nakshatraChitra => 'Chitra (Keindahan & Kecemerlangan)';

  @override
  String get nakshatraSwati => 'Swati (Kemandirian & Kebebasan)';

  @override
  String get nakshatraVishakha => 'Vishakha (Ambisi & Pencapaian)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Persahabatan & Pengabdian)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Kepemimpinan & Wewenang)';

  @override
  String get nakshatraMula => 'Mula (Akar & Asal-usul)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Tekad & Kemenangan)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Ketahanan & Kejayaan)';

  @override
  String get nakshatraShravana => 'Shravana (Mendengarkan & Belajar)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Kekayaan & Irama)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Penyembuhan & Misteri)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Kedalaman & Kebijaksanaan)';

  @override
  String get nakshatraRevati => 'Revati (Kemakmuran & Perlindungan)';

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
