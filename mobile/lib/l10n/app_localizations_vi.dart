// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'Trang chủ';

  @override
  String get homeViewPaywall => 'Xem gói Premium';

  @override
  String homeGreeting(String name) {
    return 'Xin chào, $name!';
  }

  @override
  String get homeGreetingFallback => 'Xin chào!';

  @override
  String get homeUpcomingPlay => 'Phát';

  @override
  String get homeUpcomingTitle => 'Sự kiện sắp tới';

  @override
  String get homeChatWithPriest => 'Trò chuyện với The Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'Không có vận trình lớn nào trong 3 tháng tới.';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'Không thể tải các vận trình sắp tới. Vui lòng thử lại.';

  @override
  String get homeTransitOrbitLabel => 'Dòng thời gian vận trình';

  @override
  String get homeTransitOrbitToday => 'Hiện tại';

  @override
  String get homeTransitOrbitTimingPast => 'Đã xảy ra';

  @override
  String get homeTransitOrbitTimingOngoing => 'Đang xảy ra';

  @override
  String get homeTransitOrbitTimingFuture => 'Tương lai';

  @override
  String get homeTransitOrbitViewDetail => 'Xem chi tiết';

  @override
  String get homeTransitOrbitAsk => 'Hỏi về vận trình này';

  @override
  String homeTransitHouseLabel(int house) {
    return 'Nhà $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'BẮT ĐẦU';

  @override
  String get homeTransitMilestoneExact => 'CHÍNH XÁC';

  @override
  String get homeTransitMilestoneExit => 'KẾT THÚC';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'Lá số Vệ Đà',
      'other': 'Lá số Sidereal Astrology',
    });
    return 'Liên kết lá số · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'góc hợp',
      'ingress': 'sự kiện',
      'event': 'sự kiện',
      'other': '$source',
    });
    return '$planet ở $sign, liên kết với nhà $house qua $_temp0.';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'praty': 'Pratyantardasha',
      'other': 'Giai đoạn',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Giai đoạn',
      'antar': 'Giai đoạn phụ',
      'praty': 'Giai đoạn nhỏ',
      'other': 'Giai đoạn',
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
      other: 'cai quản nhà $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'vị trí trên lá số gốc: nhà $house';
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
      'direct': 'trực tiếp',
      'indirect': 'gián tiếp',
      'other': 'lá số',
    });
    return 'Liên kết $_temp0 qua $lord ($tier) khi $planet đi qua $sign, nhà $house.';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'Nhà $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'Giai đoạn';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'Vì sao điều này quan trọng với bạn';

  @override
  String get copy => 'Sao chép';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diễn ra sau $count ngày',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'Hiệu lực lúc $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'Hỏi The Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet ở $position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet vừa chuyển từ $fromSign sang $toSign.';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet vừa bước vào $toSign.';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet vừa bắt đầu nghịch hành trong $sign.';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet vừa trở lại thuận hành trong $sign.';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet đang ở $sign và bước vào một nhịp chuyển mới trong quá cảnh.';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet hiện ở $sign, đưa các chủ đề về $focus vào bối cảnh của cung này.';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet vừa chuyển từ $fromPosition sang $toPosition, cho thấy trọng tâm của quá cảnh đang dịch chuyển từ bối cảnh cũ sang bối cảnh mới.';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet hiện đi qua $nakshatra. Vị trí này bổ sung thêm một lớp sắc thái cho cách các chủ đề về $focus được biểu hiện.';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra do $ruler chủ quản, vì vậy ảnh hưởng của $ruler bổ sung thêm sắc thái cho quá cảnh của $planet.';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet đang ở Pada $division của $nakshatra, tinh chỉnh thêm cách ảnh hưởng này được biểu hiện bên trong nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet vừa chuyển từ nakshatra $fromNakshatra sang $toNakshatra.';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet vừa bước vào nakshatra $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet đã chuyển từ $fromNakshatra sang $toNakshatra trong $sign. Điểm nhấn của quá cảnh vẫn nằm trong cùng một cung, nhưng các chủ đề về $focus giờ được thể hiện qua sắc thái của $toNakshatra.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet hiện ở $toNakshatra trong $sign. Các chủ đề về $focus vì thế đang được thể hiện qua sắc thái của nakshatra này.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra do $ruler chủ quản, vì vậy ảnh hưởng của $ruler bổ sung thêm sắc thái cho cách quá cảnh này được biểu hiện.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet hiện ở Pada $pada của $toNakshatra, tinh chỉnh thêm cách ảnh hưởng của nakshatra này được biểu hiện.';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet vừa chuyển từ Pada $fromPada sang Pada $toPada của $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet vừa bước vào Pada $toPada của $nakshatra.';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet vừa chuyển Pada trong $nakshatra.';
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
    return '$planet đã chuyển từ Pada $fromPada sang Pada $toPada của $nakshatra trong $sign. Đây là một thay đổi tinh tế bên trong cùng một nakshatra, làm dịch chuyển cách các chủ đề về $focus được biểu hiện.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet hiện ở một Pada mới của $nakshatra trong $sign. Vị trí này tinh chỉnh thêm cách các chủ đề về $focus được biểu hiện mà không làm thay đổi nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Hãy xem thay đổi này như một mốc để quan sát các chủ đề mà hành tinh đang làm nổi bật.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign chiếu Drishti thứ $house tới $aspected ở $aspectedSign. Mối chiếu này đặt các chủ đề của $aspecting trong mối liên hệ trực tiếp với các chủ đề của $aspected.';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'Còn hiệu lực $count giờ';
  }

  @override
  String get transitDetailClose => 'Đóng chi tiết vận trình';

  @override
  String get transitDetailWesternNorthNode => 'Nút Bắc';

  @override
  String get transitDetailWesternSouthNode => 'Nút Nam';

  @override
  String get transitDetailFocusSun =>
      'mục tiêu, sức sống và cách bạn thể hiện bản thân';

  @override
  String get transitDetailFocusMoon =>
      'cảm xúc, nhu cầu an toàn và cách bạn phản ứng';

  @override
  String get transitDetailFocusMercury =>
      'suy nghĩ, giao tiếp và cách bạn xử lý thông tin';

  @override
  String get transitDetailFocusVenus =>
      'mối quan hệ, sự hài hòa và những điều bạn coi trọng';

  @override
  String get transitDetailFocusMars =>
      'động lực, hành động và cách bạn sử dụng năng lượng';

  @override
  String get transitDetailFocusJupiter =>
      'sự mở rộng, niềm tin và cách bạn tìm kiếm ý nghĩa';

  @override
  String get transitDetailFocusSaturn =>
      'trách nhiệm, giới hạn và những điều cần được xây dựng bền vững';

  @override
  String get transitDetailFocusRahu =>
      'khát vọng, sự chú ý và những trải nghiệm bạn muốn tiến tới';

  @override
  String get transitDetailFocusKetu =>
      'sự buông bỏ, khoảng cách và những điều đã trở nên quen thuộc';

  @override
  String get transitDetailFocusUranus =>
      'thay đổi, tự do và nhu cầu làm khác đi';

  @override
  String get transitDetailFocusNeptune =>
      'trực giác, lý tưởng và những điều chưa thật sự rõ ràng';

  @override
  String get transitDetailFocusPluto =>
      'chuyển hóa, quyền lực và những thay đổi sâu bên trong';

  @override
  String get transitDetailFocusUnknown =>
      'những chủ đề đang được hành tinh này làm nổi bật';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet vẫn đang đi qua $sign.';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet đã đi vào $sign, đưa các chủ đề về $focus sang một bối cảnh mới.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet đã đi vào $sign, mở ra một bối cảnh mới cho các chủ đề về $focus.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet bắt đầu nghịch hành trong $sign, đưa các chủ đề về $focus trở lại để được nhìn kỹ hơn.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet bắt đầu nghịch hành trong $sign, làm nổi bật lại các chủ đề về $focus để được xem xét kỹ hơn.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet trở lại thuận hành trong $sign, đánh dấu một nhịp chuyển mới cho các chủ đề về $focus.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet trở lại thuận hành trong $sign, đưa các chủ đề về $focus sang một nhịp chuyển mới.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet vẫn đang đi qua $sign. Các chủ đề về $focus vẫn nằm trong cùng bối cảnh cung, nhưng điểm nhấn của quá cảnh đã dịch chuyển nhẹ.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Có điều gì thuộc chủ đề này đáng để bạn nhìn lại kỹ hơn lúc này không?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Có điều gì thuộc chủ đề này đã sẵn sàng để bạn tiếp tục?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Bạn có nhận ra thay đổi tinh tế nào trong cùng một chủ đề không?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Hãy để ý sự thay đổi về điểm nhấn khi hành tinh bước sang nakshatra mới.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Chi tiết nhỏ nào trong chủ đề này đang đáng để bạn chú ý hơn?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'Hãy để ý xem các chủ đề về $focus đang biểu hiện khác đi như thế nào trong giai đoạn này.';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign đang hướng ảnh hưởng tới $aspected ở $aspectedSign. Chủ đề mở rộng góc nhìn, niềm tin và ý nghĩa của $aspecting đang gặp cảm xúc và phản ứng nội tâm của $aspected.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign chiếu Drishti thứ 9 tới $aspected ở $aspectedSign. Chủ đề mở rộng góc nhìn, niềm tin và ý nghĩa của $aspecting đang hướng tới cảm xúc và phản ứng nội tâm của $aspected.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Các chủ đề về $castingFocus đang tương tác với các chủ đề về $receivingFocus.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Một góc nhìn rộng hơn có giúp bạn hiểu rõ cảm xúc hiện tại hơn không?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang hội tụ ảnh hưởng. Mối liên hệ này khiến các chủ đề của hai hành tinh cùng trở nên nổi bật.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang tạo một mối liên hệ có tính hỗ trợ. Các chủ đề của hai hành tinh có xu hướng phối hợp và mở ra khoảng thuận lợi để cùng phát huy.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang tạo một mối liên hệ căng hơn. Sự khác biệt giữa các chủ đề của hai hành tinh trở nên rõ hơn và có thể đòi hỏi cách phản ứng chủ động.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang tạo một mối liên hệ hài hòa. Các chủ đề của hai hành tinh có xu hướng hỗ trợ nhau một cách tự nhiên hơn.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang đặt hai nguồn ảnh hưởng ở hai phía đối diện. Mối liên hệ này làm nổi bật nhu cầu nhìn rõ cả hai phía và tìm điểm cân bằng giữa các chủ đề của chúng.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign đang tạo một mối liên hệ khó ăn khớp trực tiếp. Các chủ đề của hai hành tinh có thể cần được điều chỉnh để cùng tồn tại hiệu quả hơn.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign đang có một mối liên hệ với $aspected ở $aspectedSign. Mối liên hệ này làm nổi bật cách các chủ đề của hai hành tinh cùng xuất hiện trong thời điểm hiện tại.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Khi ảnh hưởng của $aspecting hướng tới $aspected, bạn nhận thấy chủ đề nào đang được nhấn mạnh rõ nhất?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Khi các chủ đề của $aspecting và $aspected cùng được làm nổi bật, điều gì đang đáng để bạn chú ý hơn?';
  }

  @override
  String get transitDetailReadingLabel => 'Luận giải vận trình';

  @override
  String get transitDetailGuidanceLabel => 'Gợi ý chiêm nghiệm';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'Còn hiệu lực $count phút';
  }

  @override
  String get homeTransitTimingEnded => 'Vừa kết thúc';

  @override
  String get astrologyPlanetSun => 'Mặt Trời';

  @override
  String get astrologyPlanetMoon => 'Mặt Trăng';

  @override
  String get astrologyPlanetMercury => 'Sao Thủy';

  @override
  String get astrologyPlanetVenus => 'Sao Kim';

  @override
  String get astrologyPlanetMars => 'Sao Hỏa';

  @override
  String get astrologyPlanetJupiter => 'Sao Mộc';

  @override
  String get astrologyPlanetSaturn => 'Sao Thổ';

  @override
  String get astrologyPlanetRahu => 'Rahu';

  @override
  String get astrologyPlanetKetu => 'Ketu';

  @override
  String get astrologyPlanetUranus => 'Sao Thiên Vương';

  @override
  String get astrologyPlanetNeptune => 'Sao Hải Vương';

  @override
  String get astrologyPlanetPluto => 'Sao Diêm Vương';

  @override
  String get astrologyPlanetUnknown => 'Một thiên thể';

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
  String get vedicZodiacSignUnknown => 'cung của mình';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (Mãnh liệt & Chuyển hóa)';

  @override
  String get zodiacSignAries => 'Bạch Dương';

  @override
  String get zodiacSignTaurus => 'Kim Ngưu';

  @override
  String get zodiacSignGemini => 'Song Tử';

  @override
  String get zodiacSignCancer => 'Cự Giải';

  @override
  String get zodiacSignLeo => 'Sư Tử';

  @override
  String get zodiacSignVirgo => 'Xử Nữ';

  @override
  String get zodiacSignLibra => 'Thiên Bình';

  @override
  String get zodiacSignScorpio => 'Bọ Cạp';

  @override
  String get zodiacSignSagittarius => 'Nhân Mã';

  @override
  String get zodiacSignCapricorn => 'Ma Kết';

  @override
  String get zodiacSignAquarius => 'Bảo Bình';

  @override
  String get zodiacSignPisces => 'Song Ngư';

  @override
  String get zodiacSignUnknown => 'cung của mình';

  @override
  String get homeRectificationCtaTitle => 'Dò lại giờ sinh';

  @override
  String get homeRectificationCtaSubtitle => 'Cập nhật giờ sinh';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'Đã hết lượt dò giờ sinh tháng này';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'Bạn đã dùng hết lượt dò lại giờ sinh trong tháng này. Bạn có thể dò lại vào lúc $time ngày $date.';
  }

  @override
  String get notificationScreenTitle => 'Phản hồi niêm phong';

  @override
  String get notificationScreenEmpty => 'Chưa có phản hồi niêm phong';

  @override
  String get notificationNew => 'Mới';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count phút';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count giờ';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count ngày';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count tuần';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count tháng';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count năm';
  }

  @override
  String get notificationDetailBannerLabel => 'Chi tiết thông báo';

  @override
  String get notificationDetailClose => 'Đóng';

  @override
  String routeNotFound(String route) {
    return 'Không tìm thấy: $route';
  }

  @override
  String get lifeMap => 'Bản đồ cuộc đời';

  @override
  String lifeMapHouseNumber(int number) {
    return 'Nhà $number';
  }

  @override
  String get chartLifeCyclesTitle => 'Chu kỳ cuộc đời';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'Mahadasha',
      'antar': 'Antardasha',
      'other': 'Pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Giai đoạn',
      'antar': 'Giai đoạn phụ',
      'other': 'Giai đoạn nhỏ',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'Chưa có dữ liệu chu kỳ cuộc đời.';

  @override
  String get chartCycleLevelUnavailable => 'Chưa có dữ liệu cho cấp vận này.';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'Còn $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'Bắt đầu sau $duration';
  }

  @override
  String chartCycleYears(int count) {
    return '$count năm';
  }

  @override
  String chartCycleMonths(int count) {
    return '$count tháng';
  }

  @override
  String chartCycleDays(int count) {
    return '$count ngày';
  }

  @override
  String get chartCycleAskPriest => 'Hỏi The Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'Đặt câu hỏi về chu kỳ này và nhận lời giải đáp từ The Priest.';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'mahadasha',
      'antar': 'antardasha',
      'other': 'pratyantardasha',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'Giai đoạn',
      'antar': 'Giai đoạn phụ',
      'other': 'Giai đoạn nhỏ',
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
      'other': '$level $planet',
    });
    return '$_temp0';
  }

  @override
  String chartCycleQuestionMajor(String period, String dateRange) {
    return '$period từ $dateRange ảnh hưởng tới tôi thế nào?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$period từ $dateRange trong $majorPeriod ảnh hưởng tới tôi thế nào?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$period từ $dateRange trong $subPeriod, trong $majorPeriod ảnh hưởng tới tôi thế nào?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    return 'Còn $count ngày';
  }

  @override
  String chartCycleStartsInDays(int count) {
    return 'Bắt đầu sau $count ngày';
  }

  @override
  String get chartCycleEnded => 'Đã kết thúc';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'Đã qua $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'Còn $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 nhà';

  @override
  String get chartLifeMapPlanetsTab => '9 hành tinh';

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
    return 'Cung trăng: $name (Phân đoạn $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'Chưa có dữ liệu vị trí hành tinh.';

  @override
  String get lifeMapChartEmpty => 'Chưa có dữ liệu chi tiết lá số.';

  @override
  String get lifeMapChartFailure => 'Không thể tải chi tiết lá số.';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'Chưa thể tải phần giải nghĩa. Vui lòng thử lại.';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'NGÔI NHÀ THỨ 1 CỦA BẠN',
      '2': 'NGÔI NHÀ THỨ 2 CỦA BẠN',
      '3': 'NGÔI NHÀ THỨ 3 CỦA BẠN',
      '4': 'NGÔI NHÀ THỨ 4 CỦA BẠN',
      '5': 'NGÔI NHÀ THỨ 5 CỦA BẠN',
      '6': 'NGÔI NHÀ THỨ 6 CỦA BẠN',
      '7': 'NGÔI NHÀ THỨ 7 CỦA BẠN',
      '8': 'NGÔI NHÀ THỨ 8 CỦA BẠN',
      '9': 'NGÔI NHÀ THỨ 9 CỦA BẠN',
      '10': 'NGÔI NHÀ THỨ 10 CỦA BẠN',
      '11': 'NGÔI NHÀ THỨ 11 CỦA BẠN',
      '12': 'NGÔI NHÀ THỨ 12 CỦA BẠN',
      'other': 'NGÔI NHÀ CỦA BẠN',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'Cung hoàng đạo';

  @override
  String get houseDetailPlanets => 'Hành tinh cư ngụ';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'Hỏi về $house trong lá số của bạn và nhận lời khuyên từ The Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Bản thân · Ngoại hình · Đường đời',
      '2': 'Giá trị · Nguồn lực · Sự an toàn',
      '3': 'Giao tiếp · Học hỏi · Kết nối',
      '4': 'Cội nguồn · Mái ấm · Sự gắn bó',
      '5': 'Sáng tạo · Tình cảm · Niềm vui',
      '6': 'Thói quen · Công việc · Sức khỏe',
      '7': 'Đồng hành · Hợp tác · Cam kết',
      '8': 'Biến đổi · Gắn kết · Nguồn lực chung',
      '9': 'Niềm tin · Khám phá · Tri thức',
      '10': 'Định hướng · Sự nghiệp · Trách nhiệm',
      '11': 'Tình bạn · Cộng đồng · Ước vọng',
      '12': 'Nội tâm · Khoảng lặng · Buông bỏ',
      'other': 'Lá số cá nhân của bạn',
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
      'populated': 'có các hành tinh $planets',
      'empty': 'không có hành tinh cư ngụ',
      'other': 'chưa có dữ liệu hành tinh',
    });
    return '$house ở cung $sign $_temp0 đang làm nổi bật điều gì ở bản đồ sao của tôi?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'Không có hành tinh trong nhà này.';

  @override
  String get houseDetailPlanetsUnavailable =>
      'Chưa có dữ liệu hành tinh trong nhà này.';

  @override
  String get houseDetailUnknownHouse => 'Chi tiết nhà';

  @override
  String get houseDetailDirect => 'Thuận hành';

  @override
  String get houseDetailRetrograde => 'Nghịch hành';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'Bản sắc và cách bạn bước vào thế giới',
      '2': 'Giá trị và những nguồn lực bạn xây dựng',
      '3': 'Giao tiếp và kết nối thường ngày',
      '4': 'Cội nguồn và mái ấm bên trong',
      '5': 'Sáng tạo và niềm vui của bạn',
      '6': 'Nhịp sống và chăm sóc bản thân',
      '7': 'Đồng hành và những kết nối ý nghĩa',
      '8': 'Biến đổi sâu sắc và những điều tiềm ẩn',
      '9': 'Niềm tin và mở rộng tầm nhìn',
      '10': 'Định hướng và vị trí trong cuộc sống',
      '11': 'Cộng đồng và ước vọng tương lai',
      '12': 'Đời sống nội tâm và sự buông bỏ',
      'other': 'Khám phá sâu hơn lá số của bạn',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'Nhà 1 gắn với bản sắc, sự hiện diện và cách bạn bắt đầu. Đây là góc nhìn để bạn khám phá cách thể hiện bản thân và đón nhận những trải nghiệm mới.',
      '2':
          'Nhà 2 liên quan đến nguồn lực cá nhân, giá trị và cảm giác an toàn. Lĩnh vực này giúp bạn nhìn lại những gì mình xây dựng, gìn giữ và xem là đáng quý.',
      '3':
          'Nhà 3 gắn với việc học hỏi, giao tiếp và những kết nối gần gũi. Đây là nơi bạn khám phá cách trao đổi ý tưởng và tìm tiếng nói của mình trong đời sống thường ngày.',
      '4':
          'Nhà 4 liên quan đến mái ấm, cội nguồn và nền tảng cảm xúc. Lĩnh vực này mời bạn nhìn lại cảm giác thuộc về và không gian riêng giúp mình được nâng đỡ.',
      '5':
          'Nhà 5 gắn với sáng tạo, tình cảm và niềm vui. Đây là góc nhìn về cách bạn thể hiện mình, vui chơi và kết nối với những điều khiến trái tim rung động.',
      '6':
          'Nhà 6 liên quan đến nhịp sống, công việc và sự chăm sóc. Lĩnh vực này giúp bạn nhận ra cách những thói quen nhỏ nâng đỡ sức khỏe và trách nhiệm hằng ngày.',
      '7':
          'Nhà 7 gắn với quan hệ đồng hành và sự hợp tác. Đây là nơi bạn khám phá cách gặp gỡ người khác, xây dựng cam kết và cân bằng những nhu cầu khác nhau.',
      '8':
          'Nhà 8 liên quan đến sự biến đổi sâu sắc, những nguồn lực chung, tâm lý và những điều ẩn giấu. Đây là lĩnh vực giúp bạn đối diện với những chiều sâu nội tâm, khám phá sự tin cậy và tìm thấy sức mạnh trong quá trình chuyển hóa.',
      '9':
          'Nhà 9 gắn với niềm tin, việc học hỏi sâu hơn và những chân trời rộng mở. Lĩnh vực này mời bạn khám phá cách trải nghiệm định hình góc nhìn và ý nghĩa cuộc sống.',
      '10':
          'Nhà 10 liên quan đến định hướng, trách nhiệm và vai trò trong xã hội. Đây là góc nhìn về những gì bạn đóng góp và con đường muốn bền bỉ xây dựng.',
      '11':
          'Nhà 11 gắn với tình bạn, cộng đồng và những khát vọng chung. Lĩnh vực này giúp bạn nhìn lại những người và ước vọng kết nối mình với thế giới rộng lớn hơn.',
      '12':
          'Nhà 12 liên quan đến khoảng lặng, đời sống nội tâm và sự buông bỏ. Đây là không gian để bạn nhìn lại nhu cầu nghỉ ngơi, những cảm xúc còn dang dở và các khuôn mẫu khó nhận thấy.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'Cung này mang sắc thái chủ động, can đảm và thẳng thắn. Trong nhà này, bạn có thể khám phá cách mình bắt đầu và hành động vì những điều quan trọng.',
      'taurus':
          'Cung này mang sắc thái vững vàng, kiên nhẫn và coi trọng giá trị thực tế. Trong nhà này, bạn có thể nhìn lại những gì giúp mình cảm thấy an tâm và có điểm tựa.',
      'gemini':
          'Cung này mang sắc thái tò mò, linh hoạt và thích trao đổi. Trong nhà này, bạn có thể khám phá những ý tưởng và cuộc trò chuyện mở ra góc nhìn mới.',
      'cancer':
          'Cung này mang sắc thái chăm sóc, gắn bó và ghi nhớ cảm xúc. Trong nhà này, bạn có thể nhìn lại cách tạo dựng sự an toàn và kết nối thân thuộc.',
      'leo':
          'Cung này mang sắc thái sáng tạo, ấm áp và muốn thể hiện bản thân. Trong nhà này, bạn có thể khám phá những điều mình muốn chia sẻ bằng sự tự tin và chân thành.',
      'virgo':
          'Cung này mang sắc thái tinh tế, thực tế và chú tâm cải thiện. Trong nhà này, bạn có thể nhìn lại những chi tiết và thói quen giúp cuộc sống được nâng đỡ.',
      'libra':
          'Cung này mang sắc thái cân bằng, hợp tác và công bằng. Trong nhà này, bạn có thể khám phá cách lắng nghe và dành chỗ cho những góc nhìn khác nhau.',
      'scorpio':
          'Cung này mang sắc thái sâu sắc, tin cậy và chuyển hóa. Trong nhà này, bạn có thể nhìn lại những điều mình sẵn sàng thấu hiểu một cách chân thật hơn.',
      'sagittarius':
          'Cung này mang sắc thái khám phá, niềm tin và tầm nhìn rộng. Trong nhà này, bạn có thể khám phá điều gì giúp mình vượt ra khỏi những giới hạn quen thuộc.',
      'capricorn':
          'Ma Kết mang sắc thái trách nhiệm, kỷ luật và sự trưởng thành bền bỉ. Trong nhà này, bạn có thể khám phá cách xây dựng nền tảng lâu dài, từng bước vững vàng mà vẫn lắng nghe nhu cầu của bản thân.',
      'aquarius':
          'Cung này mang sắc thái độc lập, cộng đồng và những góc nhìn mới. Trong nhà này, bạn có thể nhìn lại cách nét riêng của mình kết nối với một tập thể lớn hơn.',
      'pisces':
          'Cung này mang sắc thái tưởng tượng, nhạy cảm và lòng trắc ẩn. Trong nhà này, bạn có thể khám phá cách lắng nghe cảm xúc tinh tế mà vẫn giữ những ranh giới lành mạnh.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'Sinh lực • Bản ngã • Mục đích',
      'moon': 'Cảm xúc • Bản năng • Nuôi dưỡng',
      'mercury': 'Tư duy • Giao tiếp • Học hỏi',
      'venus': 'Sự hài hòa • Tình yêu • Giá trị',
      'mars': 'Động lực • Can đảm • Hành động',
      'jupiter': 'Phát triển • Trí tuệ • Sung túc',
      'saturn': 'Kỷ luật • Cấu trúc • Trách nhiệm',
      'rahu': 'Khát khao • Tham vọng • Hướng đi mới',
      'ketu': 'Buông bỏ • Thấu suốt • Bài học quá khứ',
      'uranus': 'Đổi mới • Độc đáo • Thức tỉnh',
      'neptune': 'Tưởng tượng • Trực giác • Mộng mơ',
      'pluto': 'Chuyển hóa • Sức mạnh • Tái sinh',
      'other': 'Lá số cá nhân của bạn',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'Về $planet';
  }

  @override
  String get planetDetailPlacements => 'Vị trí của bạn';

  @override
  String get planetDetailSign => 'Cung hoàng đạo';

  @override
  String get planetDetailDegree => 'Độ số';

  @override
  String get planetDetailHouse => 'Nhà';

  @override
  String get planetDetailNakshatra => 'Nakshatra';

  @override
  String get planetDetailPada => 'Pada';

  @override
  String get planetDetailLunarMansion => 'Cung trăng';

  @override
  String get planetDetailQuarter => 'Phân đoạn';

  @override
  String get planetDetailStatus => 'Trạng thái';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return 'Vị trí của $planet ở $sign, $house, $mansion, $quarter tác động thế nào đến lá số sinh của tôi?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'Khám phá vị trí của $planet ảnh hưởng đến lá số của bạn như thế nào và nhận lời khuyên từ The Priest';
  }

  @override
  String get overview => 'Tổng quan';

  @override
  String get bottomNavHome => 'Trang chủ';

  @override
  String get bottomNavAsk => 'Hỏi';

  @override
  String get bottomNavCalendar => 'Lịch';

  @override
  String get calendarTitle => 'Lịch';

  @override
  String get calendarSubtitle => 'Hộp thư tư vấn Vệ Đà';

  @override
  String get calendarTabPersonalized => 'Lịch cá nhân hoá';

  @override
  String get calendarTabJournal => 'Nhật ký';

  @override
  String get calendarWindowVeryLucky => 'Giờ rất tốt';

  @override
  String get calendarWindowLucky => 'Giờ tốt';

  @override
  String get calendarWindowNeutral => 'Giờ trung tính';

  @override
  String get calendarWindowCaution => 'Giờ cần thận trọng';

  @override
  String get calendarWindowBadLuck => 'Giờ chưa phù hợp';

  @override
  String get calendarAskPriest => 'Hỏi The Priest';

  @override
  String get calendarAskPriestCaption =>
      'Hỏi về lịch cá nhân hoá của bạn và nhận lời khuyên từ The Priest';

  @override
  String get calendarStatusSupportive => 'Thuận lợi';

  @override
  String get calendarStatusNeutral => 'Trung tính';

  @override
  String get calendarStatusCaution => 'Thận trọng';

  @override
  String get calendarMonthLoadFailed =>
      'Không thể tải hướng dẫn từng ngày cho tháng này. Vui lòng thử lại.';

  @override
  String get calendarPurposeContract => 'Hợp đồng';

  @override
  String get calendarPurposeConstruction => 'Xây dựng';

  @override
  String get calendarPurposeBusiness => 'Kinh doanh';

  @override
  String get calendarPurposeProperty => 'Bất động sản';

  @override
  String get calendarPurposeWeddings => 'Cưới hỏi';

  @override
  String get calendarPurposeGrandOpening => 'Khai trương';

  @override
  String get calendarPurposeLongTravel => 'Đi xa';

  @override
  String get calendarPurposeLitigation => 'Kiện tụng';

  @override
  String get calendarPurposeMedicalTreatment => 'Điều trị y tế';

  @override
  String get calendarPurposeStudy => 'Học tập';

  @override
  String get calendarPurposeFinance => 'Tài chính';

  @override
  String get calendarPurposeOther => 'Khác';

  @override
  String get calendarMuhurtaLoadFailed =>
      'Không thể tải các khung giờ của ngày này. Vui lòng thử lại.';

  @override
  String get calendarMuhurtaNoLocation =>
      'Hãy bật định vị để tính khung giờ theo nơi bạn đang ở.';

  @override
  String get calendarMuhurtaEmpty => 'Không có khung giờ nào cho ngày này.';

  @override
  String get journalWriteCta => 'Viết nhật ký';

  @override
  String get bottomNavChart => 'Chu kỳ';

  @override
  String get chartTitle => 'Chu kỳ cuộc đời';

  @override
  String get chartSubtitle => 'Khám phá lá số cuộc đời của bạn';

  @override
  String get chartRectificationHint =>
      'Nếu muốn thông tin đúng hơn hãy cập nhật giờ sinh!';

  @override
  String get chartRectificationRequiredHint =>
      'Cập nhật giờ sinh để xem Life Map, Life Aspects';

  @override
  String get chartSynastryTitle => 'Synastry';

  @override
  String get chartSynastrySubtitle => 'Biểu đồ cặp đôi';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Đang khám phá các chủ đề về sức khỏe và sinh lực trong lá số',
      'career': 'Đang khám phá thế mạnh và hướng phát triển sự nghiệp của bạn',
      'finance': 'Đang khám phá cách bạn gắn kết với tiền bạc và các nguồn lực',
      'love': 'Đang khám phá chủ đề cảm xúc và các mối quan hệ trong lá số',
      'spiritual': 'Đang khám phá chủ đề về ý nghĩa và sự trưởng thành nội tâm',
      'other': 'Đang khám phá bức tranh tổng thể trong bản đồ sao của bạn',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Đang kết nối các yếu tố trong lá số với sự cân bằng hằng ngày',
      'career':
          'Đang kết nối các yếu tố trong lá số với cơ hội phát triển công việc',
      'finance':
          'Đang kết nối các yếu tố trong lá số với ưu tiên tài chính của bạn',
      'love':
          'Đang kết nối các yếu tố trong lá số với cách bạn xây dựng mối quan hệ',
      'spiritual':
          'Đang kết nối các yếu tố trong lá số với hành trình khám phá bản thân',
      'other': 'Đang kết nối những chủ đề chính trong lá số của bạn',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'Đang tổng hợp góc nhìn để bạn chăm sóc sức khỏe và nhịp sống',
      'career': 'Đang tổng hợp góc nhìn cho hành trình sự nghiệp của bạn',
      'finance': 'Đang tổng hợp góc nhìn về cách quản lý các nguồn lực của bạn',
      'love': 'Đang tổng hợp góc nhìn về sự gắn kết và thấu hiểu',
      'spiritual': 'Đang tổng hợp góc nhìn cho hành trình phát triển nội tâm',
      'other': 'Đang tổng hợp góc nhìn cho phần luận giải của bạn',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'Life Aspects';

  @override
  String get bottomNavProfile => 'Hồ sơ';

  @override
  String get bottomNavFilm => 'Film';

  @override
  String get filmYourSky => 'BẦU TRỜI CỦA BẠN';

  @override
  String get filmOverviewTitle => 'Lá số được dựng từ thông tin của bạn.';

  @override
  String get filmExploreHint =>
      'Chạm vào ASC hoặc một hành tinh để xem vị trí. Chạm vào biểu tượng cung hoặc số nhà để mở nhà đó, hoặc xem tất cả trong Khám phá.';

  @override
  String get filmViewAspect => 'Hiện góc chiếu';

  @override
  String get filmHideAspect => 'Ẩn góc chiếu';

  @override
  String get filmAskNow => 'Hỏi ngay';

  @override
  String get filmViewOverview => 'Xem tổng quan';

  @override
  String get filmImageInformation => 'Thông tin hình ảnh';

  @override
  String get filmExploreMenu => 'Khám phá';

  @override
  String get filmSidebarBirthChart => 'Lá số';

  @override
  String get filmSettingsTitle => 'Cài đặt';

  @override
  String get filmSettingsVoice => 'Giọng đọc video';

  @override
  String get filmSettingsStyle => 'Phong cách video';

  @override
  String get filmLineColor => 'Màu đường nét';

  @override
  String get filmPreferenceChange => 'Thay đổi';

  @override
  String get filmLineGreen => 'Xanh lá';

  @override
  String get filmLineBlue => 'Xanh dương';

  @override
  String get filmLineWhite => 'Trắng';

  @override
  String get filmLinePink => 'Hồng';

  @override
  String get filmVoiceDownloadStay =>
      'Đang tải giọng đọc. Vui lòng ở lại màn hình này.';

  @override
  String get filmVoiceTitle => 'Giọng đọc Film';

  @override
  String get filmVoiceVietnamese => 'Quỳnh Anh · Tiếng Việt';

  @override
  String get filmVoiceChecking => 'Đang kiểm tra gói giọng đọc…';

  @override
  String filmVoiceDownloadSize(String size) {
    return 'Tải $size MB để dùng giọng này ngoại tuyến.';
  }

  @override
  String filmVoiceDownloading(String progress) {
    return 'Đang tải… $progress';
  }

  @override
  String get filmVoiceInstalled => 'Sẵn sàng cho lượt phát Film tiếp theo.';

  @override
  String get filmVoiceDownloadFailed =>
      'Tải giọng chưa hoàn tất. Hãy kiểm tra kết nối hoặc dung lượng trống.';

  @override
  String get filmVoicePreviewFailed => 'Thiết bị chưa phát được mẫu giọng này.';

  @override
  String get filmVoiceRemoveFailed => 'Chưa xóa được gói giọng đọc.';

  @override
  String get filmVoiceDownload => 'Tải giọng đọc';

  @override
  String get filmVoicePreview => 'Nghe thử';

  @override
  String get filmVoiceStopPreview => 'Dừng nghe thử';

  @override
  String get filmVoiceRemove => 'Xóa gói giọng';

  @override
  String get filmVoiceClose => 'Đóng';

  @override
  String get filmVoiceSample =>
      'Mỗi lá số mở ra một góc nhìn khác về chính mình. Ngày 15 tháng 10, hãy ngắm bầu trời và lắng nghe câu chuyện của Cung Mọc Song Ngư.';

  @override
  String get filmGenerationFailed =>
      'Dịch vụ không tạo được Film cho lá số của bạn. Vui lòng thử lại.';

  @override
  String get filmInvalidManifest =>
      'Dữ liệu Film không đọc được hoặc không khớp với lá số. Vui lòng thử lại.';

  @override
  String get filmServiceUnavailable =>
      'Dịch vụ tạo Film đang tạm thời không khả dụng. Vui lòng thử lại sau.';

  @override
  String get filmLoadFailed => 'Không thể tải phim lá số. Hãy thử lại.';

  @override
  String get filmChartUnavailable => 'Lá số của bạn chưa có dữ liệu cho Film.';

  @override
  String get filmNarrationPreparing =>
      'Đang chuẩn bị giọng đọc. Film sẽ phát khi giọng đọc sẵn sàng.';

  @override
  String get filmGenerating =>
      'Film đang được tạo. Film sẽ tự phát khi sẵn sàng.';

  @override
  String get filmNarrationFailed =>
      'Không thể chuẩn bị giọng đọc. Nhấn Thử lại để thử lại.';

  @override
  String get askPriestTitle => 'Hỏi The Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'Còn $remaining/$limit lượt trong hôm nay';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max ký tự';
  }

  @override
  String get loadingHide => 'Ẩn trạng thái tải';

  @override
  String get paywallStartWithPro => 'Bắt đầu với Pro';

  @override
  String get paywallPlanWeekly => 'Hàng tuần';

  @override
  String get paywallPlanMonthly => 'Hàng tháng';

  @override
  String get paywallPlanAnnual => 'Hàng năm';

  @override
  String get paywallAnnualTrial => 'Dùng thử miễn phí 3 ngày';

  @override
  String get welcomeTitle => 'Chào mừng';

  @override
  String get welcomeSubtitle => 'Mọi thứ bạn cần, trong một ứng dụng đơn giản.';

  @override
  String get welcomeGetStarted => 'Bắt đầu';

  @override
  String get welcomeAlreadyHaveAccount => 'Đã có tài khoản?';

  @override
  String get welcomeLogIn => 'Đăng nhập';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp theo';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

  @override
  String get onboardingSlide1Title => 'Gặp gỡ The Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priest truyền tải trí tuệ cổ xưa bằng giọng văn gần gũi. Bạn không cần biết về chiêm tinh hay Vệ Đà để hiểu trọn vẹn những thông điệp.';

  @override
  String get onboardingSlide2Title => 'Khám phá định mệnh';

  @override
  String get onboardingSlide2Description =>
      'Nắm bắt chuyển động của vũ trụ để định hướng cuộc sống, sự nghiệp và tình yêu của bạn.';

  @override
  String get onboardingSlide3Title => 'Những lá thư thiêng liêng';

  @override
  String get onboardingSlide3Description =>
      'Câu trả lời dành riêng cho câu hỏi của bạn, theo giọng văn bạn yêu thích.';

  @override
  String get onboardingSlide4Title => 'Tìm giờ sinh thật của bạn';

  @override
  String get onboardingSlide4Description =>
      '\"Vì sao chiêm tinh có vẻ không đúng với mình?\"\nCó thể giờ sinh của bạn chưa chính xác — hãy khám phá!';

  @override
  String get onboardingSlide5Title => 'Khám phá sự hòa hợp của hai bạn';

  @override
  String get onboardingSlide5Description =>
      'Khám phá sức hút, sự đồng điệu cảm xúc và tiềm năng gắn bó lâu dài giữa bạn và một người đặc biệt.';

  @override
  String get onboardingSlide6Title => 'Chọn thời điểm cùng các vì sao';

  @override
  String get onboardingSlide6Description =>
      'Luôn tự tin hành động đúng lúc và nắm bắt cơ hội tốt nhất với sự dẫn lối của Vệ Đà.';

  @override
  String get onboardingAstrologyAlignment => 'Kết nối chiêm tinh';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'Bước $step trên $total';
  }

  @override
  String get onboardingProfileTitle => 'Hãy cho chúng tôi biết về bạn';

  @override
  String get onboardingYourName => 'Tên của bạn *';

  @override
  String get onboardingNamePlaceholder => 'Nhập tên';

  @override
  String get onboardingGender => 'Giới tính *';

  @override
  String get onboardingGenderFemale => 'Nữ';

  @override
  String get onboardingGenderMale => 'Nam';

  @override
  String get onboardingGenderOther => 'Khác';

  @override
  String get onboardingGenderPreferNotToSay => 'Không muốn nêu';

  @override
  String get onboardingContinue => 'Tiếp tục';

  @override
  String get onboardingCreateBirthChart => 'Tạo bản đồ sao của bạn';

  @override
  String get onboardingCompleteFailed =>
      'Không thể hoàn tất hồ sơ của bạn. Vui lòng kiểm tra kết nối và thử lại.';

  @override
  String get onboardingConsentTitle => 'Trước khi bắt đầu';

  @override
  String get onboardingConsentCardTitle => 'Trí tuệ và hướng dẫn Vệ Đà';

  @override
  String get onboardingConsentDescription =>
      'Astara cung cấp các phép tính và luận giải chiêm tinh dựa trên hệ Sidereal Astrology.\n\nNội dung chỉ nhằm mục đích tự suy ngẫm và khám phá bản thân. Chiêm tinh không thay thế cho tư vấn y tế, pháp lý hoặc tài chính.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Tôi hiểu cách các phép tính được sử dụng và đồng ý với các điều khoản của hoạt động hướng dẫn tâm linh cá nhân.';

  @override
  String get onboardingConsentReadOur => 'Đọc ';

  @override
  String get onboardingTermsOfService => 'Điều khoản dịch vụ';

  @override
  String get onboardingConsentAnd => ' và ';

  @override
  String get onboardingPrivacyPolicy => 'Chính sách bảo mật';

  @override
  String get ahaMomentEyebrow => 'Bài đọc vũ trụ miễn phí của bạn';

  @override
  String get ahaMomentTitle => 'Góc nhìn đầu tiên';

  @override
  String get ahaMomentQuestionPrefix => 'Q:';

  @override
  String get ahaMomentEmpty =>
      'Hiện chưa có góc nhìn đầu tiên dành cho bạn. Bạn có thể tiếp tục khám phá Astara.';

  @override
  String get ahaMomentCardTitle => 'Luận giải chiêm tinh';

  @override
  String get ahaMomentContent =>
      'Vào chính khoảnh khắc bạn chào đời, sự sắp đặt của vũ trụ đã mở ra một con đường tâm linh mạnh mẽ trong lĩnh vực các mối quan hệ và lòng tận tâm.\n\nTrí tuệ của The Priest nhắn nhủ: \"Điều bạn tìm kiếm cũng đang tìm kiếm bạn với tốc độ ánh sáng.\"';

  @override
  String get onboardingBirthDateTitle => 'Bạn sinh ngày nào?';

  @override
  String get onboardingBirthDateCardTitle => 'Cuốn sách ngày sinh';

  @override
  String get onboardingAddressTitle => 'Bạn sinh ra ở đâu?';

  @override
  String get onboardingAddressCityLabel => 'Thành phố nơi sinh';

  @override
  String get onboardingAddressSearchHint => 'Tìm thành phố';

  @override
  String get onboardingAddressSelect => 'Chọn';

  @override
  String get onboardingAddressSearchLoading => 'Đang tìm...';

  @override
  String get onboardingAddressSearchEmpty => 'Không tìm thấy thành phố';

  @override
  String get onboardingAddressSearchError =>
      'Không thể tải danh sách thành phố';

  @override
  String get onboardingBirthTimeTitle =>
      'Bạn có biết chính xác giờ sinh của mình không?';

  @override
  String get onboardingBirthTimeKnownTitle => 'Có, tôi biết giờ sinh của mình';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'Giờ sinh chính xác giúp tính cung Mọc và các Nakshatra, đồng thời mở khóa đầy đủ Bản đồ cuộc đời tương tác.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Không, tôi không biết giờ sinh';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Bạn vẫn có thể tiếp tục. Sau đó, hãy dò và áp dụng giờ sinh trong Chu kỳ để mở khóa Bản đồ cuộc đời.';

  @override
  String get onboardingBirthTimePickerTitle => 'Bạn sinh lúc mấy giờ?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'BƯỚC 1/2: SÀNG LỌC';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Giờ sinh ảnh hưởng trực tiếp đến cung Mọc (Lagna) và các phép tính trên lá số. Dữ liệu càng chính xác, luận giải càng sát hơn.';

  @override
  String get onboardingBirthTimePickerUnknownTitle => 'Tôi không biết giờ sinh';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Bạn vẫn có thể tiếp tục và dò lại giờ sinh chính xác hơn sau.';

  @override
  String get onboardingInterestsTitle => 'Điều gì thu hút bạn nhất?';

  @override
  String get onboardingInterestsDescription =>
      'Chọn những lĩnh vực bạn muốn tập trung. Các lựa chọn này sẽ định hướng bài luận giải miễn phí đầu tiên của bạn.';

  @override
  String get onboardingInterestsPrompt =>
      'Đây sẽ là trọng tâm chính của bạn trên Trang chủ.';

  @override
  String get onboardingInterestHealth => 'Sức khỏe';

  @override
  String get onboardingInterestCareer => 'Sự nghiệp';

  @override
  String get onboardingInterestFinance => 'Tài chính';

  @override
  String get onboardingInterestSpirituality => 'Tâm linh';

  @override
  String get onboardingInterestLovePartnership =>
      'Tình yêu / Mối quan hệ tình cảm';

  @override
  String get onboardingInterestFamily => 'Gia đình';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Phong thủy/Lối sống';

  @override
  String get onboardingReadingVoiceTitle => 'Chọn giọng văn luận giải';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'Tri kỷ số';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'Trực giác, ấm áp & đồng cảm';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'Người bạn ấm áp';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'Gần gũi & luôn đồng hành';

  @override
  String get onboardingReadingVoicePracticalCoachTitle =>
      'Người hướng dẫn thực tế';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'Hướng đến hành động & thẳng thắn';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'Jyotishi cổ điển';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'Dựa trên cách luận giải Vệ Đà truyền thống';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'Người kể chuyện thi vị';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'Giàu tính tự sự, hình ảnh & biểu tượng';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'Dễ hiểu cho người mới';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'Giải thích rõ ràng, đơn giản';

  @override
  String get onboardingReadingLengthTitle =>
      'Bạn muốn bài đọc chi tiết đến mức nào?';

  @override
  String get onboardingReadingLengthBriefTitle => 'Ngắn gọn';

  @override
  String get onboardingReadingLengthBriefDescription => 'Tổng quan nhanh';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Cân bằng';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Ngữ cảnh sâu hơn';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Luận giải chuyên sâu';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Phân tích chi tiết và sâu hơn';

  @override
  String get onboardingTimePickerHour => 'Giờ';

  @override
  String get onboardingTimePickerMinute => 'Phút';

  @override
  String get onboardingTimePickerPeriod => 'Buổi';

  @override
  String get onboardingTimePickerAm => 'SA';

  @override
  String get onboardingTimePickerPm => 'CH';

  @override
  String get onboardingMonthJanuary => 'Tháng 1';

  @override
  String get onboardingMonthFebruary => 'Tháng 2';

  @override
  String get onboardingMonthMarch => 'Tháng 3';

  @override
  String get onboardingMonthApril => 'Tháng 4';

  @override
  String get onboardingMonthMay => 'Tháng 5';

  @override
  String get onboardingMonthJune => 'Tháng 6';

  @override
  String get onboardingMonthJuly => 'Tháng 7';

  @override
  String get onboardingMonthAugust => 'Tháng 8';

  @override
  String get onboardingMonthSeptember => 'Tháng 9';

  @override
  String get onboardingMonthOctober => 'Tháng 10';

  @override
  String get onboardingMonthNovember => 'Tháng 11';

  @override
  String get onboardingMonthDecember => 'Tháng 12';

  @override
  String get onboardingDatePickerDay => 'Ngày';

  @override
  String get onboardingDatePickerMonth => 'Tháng';

  @override
  String get onboardingDatePickerYear => 'Năm';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginSubtitle => 'Chọn một cách để tiếp tục.';

  @override
  String get loginWelcomeSubtitle => 'Thấu hiểu bản thân sâu sắc hơn';

  @override
  String get loginWelcomeSubtitleEmphasis => 'bao giờ hết';

  @override
  String get loginSignUpWithApple => 'Đăng ký bằng Apple';

  @override
  String get loginSignUpWithGoogle => 'Đăng ký bằng Google';

  @override
  String get loginSignUpWithFacebook => 'Đăng ký bằng Facebook';

  @override
  String get loginContinueWithGoogle => 'Tiếp tục với Google';

  @override
  String get loginContinueWithFacebook => 'Tiếp tục với Facebook';

  @override
  String get loginContinueWithApple => 'Tiếp tục với Apple';

  @override
  String get loginTermsAgreement =>
      'Tôi đồng ý với Điều khoản dịch vụ và Chính sách bảo mật';

  @override
  String get loginTermsRequired => 'Vui lòng đồng ý Điều khoản để tiếp tục';

  @override
  String get loginFailedGeneric => 'Đăng nhập thất bại. Vui lòng thử lại.';

  @override
  String get deepenYourCosmicJourneyTitle =>
      'Khám phá sâu hơn hành trình vũ trụ của bạn';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'Mở khóa các phân tích siêu hình chuyên sâu và tử vi hằng ngày.';

  @override
  String get proAskPriestDaily => 'Hỏi The Priest 8 lần mỗi ngày';

  @override
  String get proExplorePersonalProfiles =>
      'Lưu tổng cộng 4 hồ sơ Synastry (1 miễn phí + 3 thêm với Pro)';

  @override
  String get proDiscoverSynastry =>
      'Khám phá sự tương hợp trong mối quan hệ với Synastry';

  @override
  String get proFreeBirthChartRectification =>
      'Tinh chỉnh lá số ngày sinh với tính năng hiệu chỉnh miễn phí';

  @override
  String get lifetimeAskPriestDaily => 'Hỏi The Priest 10 lần mỗi ngày';

  @override
  String get lifetimeExploreProfiles => 'Khám phá tối đa 8 hồ sơ';

  @override
  String get lifetimePayOnceForever => 'Thanh toán một lần. Khám phá mãi mãi.';

  @override
  String get lifetimeDiscoverSynastry =>
      'Khám phá những kết nối sâu sắc hơn với Synastry';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'Tinh chỉnh lá số ngày sinh với tính năng hiệu chỉnh miễn phí';

  @override
  String get planTypeMonthly => 'Hàng tháng';

  @override
  String get planTypeAnnual => 'Hàng năm';

  @override
  String get billedMonthly => 'Thanh toán hàng tháng';

  @override
  String get billedAnnual => 'Thanh toán hàng năm';

  @override
  String get proAstrologer => 'Pro Astrologer';

  @override
  String startWithProTrial(int days) {
    return 'Bắt đầu với Pro (Dùng thử $days ngày)';
  }

  @override
  String get trialCancelAnytime =>
      'Không ràng buộc. Bạn có thể hủy dùng thử bất cứ lúc nào trong phần cài đặt.';

  @override
  String get continueWithFree => 'Tiếp tục với phiên bản miễn phí';

  @override
  String get paywallTitle => 'Nâng cấp Premium';

  @override
  String get paywallBenefit1Title => 'Truy cập không giới hạn';

  @override
  String get paywallBenefit1Description =>
      'Sử dụng mọi tính năng không giới hạn.';

  @override
  String get paywallBenefit2Title => 'Không quảng cáo';

  @override
  String get paywallBenefit2Description => 'Trải nghiệm không bị gián đoạn.';

  @override
  String get paywallBenefit3Title => 'Hỗ trợ ưu tiên';

  @override
  String get paywallBenefit3Description => 'Nhận hỗ trợ nhanh hơn khi bạn cần.';

  @override
  String get paywallBenefit4Title => 'Truy cập sớm';

  @override
  String get paywallBenefit4Description =>
      'Trải nghiệm tính năng mới trước mọi người.';

  @override
  String get paywallCta => 'Đăng ký';

  @override
  String paywallAnnualSavings(String amount) {
    return 'Tiết kiệm $amount';
  }

  @override
  String get paywallRestore => 'Khôi phục';

  @override
  String get paywallPurchaseSuccess => 'Bạn đã sẵn sàng!';

  @override
  String get paywallPurchaseFailed => 'Giao dịch thất bại. Vui lòng thử lại.';

  @override
  String get paywallNoPurchases => 'Không có giao dịch để khôi phục.';

  @override
  String get apiErrorNetwork => 'Không có kết nối internet.';

  @override
  String get apiErrorTimeout =>
      'Yêu cầu đã hết thời gian chờ. Vui lòng thử lại.';

  @override
  String get apiErrorServer => 'Đã xảy ra lỗi từ phía chúng tôi.';

  @override
  String get apiErrorUnauthorized => 'Vui lòng đăng nhập lại.';

  @override
  String get apiErrorForbidden => 'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get apiErrorNotFound => 'Không tìm thấy nội dung bạn yêu cầu.';

  @override
  String get apiErrorValidation =>
      'Vui lòng kiểm tra lại các trường được đánh dấu.';

  @override
  String get apiErrorRateLimited => 'Quá nhiều yêu cầu. Vui lòng thử lại sau.';

  @override
  String get apiErrorGeneric => 'Đã có lỗi xảy ra.';

  @override
  String get welcomeGivingJourneyTitle => 'Bắt đầu hành trình sẻ chia của bạn';

  @override
  String get apiErrorConflict =>
      'Thao tác này không phù hợp với trạng thái hiện tại. Vui lòng tải lại và thử lại.';

  @override
  String get apiErrorLocked =>
      'Thao tác này đang tạm thời bị khóa. Vui lòng thử lại sau.';

  @override
  String get apiErrorAuthSessionRevoked =>
      'Phiên đăng nhập đã kết thúc. Vui lòng đăng nhập lại.';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'Tài khoản này đang được xóa. Vui lòng thử lại sau.';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'Phương thức đăng nhập này đã được liên kết với tài khoản khác.';

  @override
  String get apiErrorAuthInvalidSession =>
      'Phiên hiện tại không còn hợp lệ. Vui lòng thử lại.';

  @override
  String get apiErrorAuthIdentityConflict =>
      'Phương thức đăng nhập này đã được liên kết với một tài khoản khác.';

  @override
  String get apiErrorAuthAccessRestricted =>
      'Tài khoản của bạn hiện không thể truy cập tính năng này.';

  @override
  String get apiErrorAuthJournalLocked =>
      'Nhật ký đang tạm khóa do nhập sai quá nhiều lần. Vui lòng thử lại sau.';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'Không thể xác minh thông tin đăng nhập mạng xã hội. Vui lòng đăng nhập lại.';

  @override
  String get apiErrorAuthSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'Phiên đăng nhập không còn khả dụng. Vui lòng đăng nhập lại.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Tài khoản mạng xã hội này đã được liên kết với một tài khoản khác.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Bạn không thể xóa phương thức đăng nhập duy nhất. Hãy thêm một phương thức đăng nhập khác trước.';

  @override
  String get apiErrorNoPurchases =>
      'Bạn không có giao dịch mua nào để khôi phục.';

  @override
  String get apiErrorPaymentUnsupported =>
      'Phương thức thanh toán này hiện chưa được hỗ trợ.';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'Không thể xác minh giao dịch này. Vui lòng thử lại.';

  @override
  String get apiErrorPaymentExpiredReceipt =>
      'Giao dịch này không còn hiệu lực.';

  @override
  String get apiErrorPaymentProductMismatch =>
      'Sản phẩm đã mua không khớp với gói đã chọn.';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'Không tìm thấy gói đăng ký tương ứng với giao dịch này.';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'Bạn đã thử xác minh giao dịch quá nhiều lần. Vui lòng thử lại sau.';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'Dịch vụ thanh toán đang tạm thời không khả dụng. Vui lòng thử lại sau.';

  @override
  String get apiErrorPaymentInvalid =>
      'Không thể xác thực thông tin thanh toán.';

  @override
  String get apiErrorPaymentPending =>
      'Giao dịch của bạn vẫn đang được xử lý. Vui lòng thử lại sau ít phút.';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'Không thể kích hoạt quyền lợi từ giao dịch này. Vui lòng thử lại.';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'Gói đăng ký này đã được liên kết với một tài khoản khác.';

  @override
  String get apiErrorAffirmationLimit =>
      'Bạn đã sử dụng hết lượt tạo lại lời khẳng định trong hôm nay.';

  @override
  String get apiErrorPremiumRequired => 'Tính năng này yêu cầu gói Premium.';

  @override
  String get apiErrorQuotaExceeded =>
      'Bạn đã đạt giới hạn sử dụng hiện tại. Vui lòng thử lại sau.';

  @override
  String get apiErrorStoryQuotaExceeded => 'Bạn đã sử dụng hết lượt tạo story.';

  @override
  String get apiErrorResourceNotFound =>
      'Không tìm thấy nội dung này hoặc nội dung không còn khả dụng.';

  @override
  String get apiErrorInvalidResourceState =>
      'Không thể thực hiện thao tác này với trạng thái hiện tại.';

  @override
  String get apiErrorTooManyGoals => 'Bạn chỉ có thể chọn tối đa 3 mục tiêu.';

  @override
  String get apiErrorGoalTooLong =>
      'Mục tiêu quá dài. Vui lòng rút gọn nội dung.';

  @override
  String get apiErrorContentTooShort => 'Vui lòng nhập ít nhất 50 ký tự.';

  @override
  String get apiErrorStorage =>
      'Không thể tải lên hoặc truy cập tệp này. Vui lòng thử lại.';

  @override
  String get apiErrorAiUnavailable =>
      'Dịch vụ luận giải đang tạm thời không khả dụng. Vui lòng thử lại sau.';

  @override
  String get apiErrorJobDispatch =>
      'Không thể bắt đầu yêu cầu này. Vui lòng thử lại.';

  @override
  String get journalPinSetupTitle => 'Tạo mã PIN mới';

  @override
  String get journalPinSetupDescription =>
      'Chọn mã PIN gồm 6 chữ số để giữ riêng tư cho nhật ký của bạn.';

  @override
  String get journalPinConfirmTitle => 'Xác nhận mã PIN của bạn';

  @override
  String get journalPinConfirmDescription =>
      'Nhập lại mã PIN để đảm bảo mã chính xác.';

  @override
  String get journalPinRequiredHint =>
      'Bạn cần nhập mã PIN mỗi khi mở Nhật ký.';

  @override
  String get journalPinMismatchError => 'Mã PIN không khớp. Vui lòng thử lại.';

  @override
  String get journalPinSetupFailedError =>
      'Không thể thiết lập mã PIN. Vui lòng thử lại.';

  @override
  String get journalPinDeleteSemantics => 'Xóa chữ số';

  @override
  String get journalEnterPinTitle => 'Nhập mã PIN của bạn';

  @override
  String get journalEnterPinDescription =>
      'Nhập mã PIN để mở khóa nhật ký của bạn';

  @override
  String get journalSecureLedgerTitle => 'Bảo mật nhật ký';

  @override
  String get journalProtectedTitle => 'Nhật ký của bạn đã được bảo vệ';

  @override
  String get journalProtectedDescription =>
      'Mã PIN của bạn đã được tạo. Những chiêm nghiệm riêng tư của bạn giờ đã được bảo vệ.';

  @override
  String get journalProtectedCta => 'Xem Nhật ký';

  @override
  String get journalLockedAppBarTitle => 'Tạm khóa truy cập';

  @override
  String get journalLockedTitle => 'Nhật ký đã bị khóa';

  @override
  String get journalLockedCountdownLabel => 'Sai quá nhiều lần. Vui lòng chờ:';

  @override
  String get journalLockedDescription =>
      'Vì lý do bảo mật, quyền truy cập nhật ký đang tạm thời bị khóa.';

  @override
  String get journalLockedBackHome => 'Về trang chủ';

  @override
  String get journalForgotPin => 'Quên mã PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Đặt lại mã PIN nhật ký';

  @override
  String get journalResetPinTitle => 'Đặt lại mã PIN của bạn';

  @override
  String get journalResetPinDescription =>
      'Hãy đăng nhập lại để tạo mã PIN mới. Mã PIN hiện tại sẽ được thay thế.';

  @override
  String get journalResetPinWarning =>
      'Để bảo vệ quyền riêng tư, mã PIN cũ sẽ không thể khôi phục sau khi được thay thế.';

  @override
  String get journalPinWrongError => 'Mã PIN không đúng. Vui lòng thử lại.';

  @override
  String get journalReauthAccountMismatchError =>
      'Lượt đăng nhập này thuộc về một tài khoản khác. Hãy đăng nhập bằng tài khoản có nhật ký bạn muốn mở khóa.';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $countString lần thử',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'Cho The Priest đọc nhật ký';

  @override
  String get journalAiOptinSubtitle =>
      'Cá nhân hóa luận giải dựa trên điều bạn viết.';

  @override
  String get journalAiOptinConsentTitle => 'Cho The Priest đọc nhật ký?';

  @override
  String get journalAiOptinConsentDescription =>
      'Cho phép The Priest đọc nhật ký để cá nhân hóa luận giải? Bạn có thể tắt bất cứ lúc nào.';

  @override
  String get journalAiOptinConsentAccept => 'Cho phép';

  @override
  String get journalAiOptinConsentDecline => 'Để sau';

  @override
  String get journalChangePinTitle => 'Đổi mã PIN nhật ký';

  @override
  String get journalChangePinCurrentStep => 'Nhập mã PIN hiện tại';

  @override
  String get journalChangePinCurrentDescription =>
      'Xác nhận đúng là bạn trước khi chọn mã PIN mới.';

  @override
  String get journalChangePinUpdatedTitle => 'Đã cập nhật mã PIN nhật ký';

  @override
  String get journalChangePinUpdatedDescription =>
      'Nhật ký của bạn giờ được bảo vệ bằng mã PIN mới.';

  @override
  String get journalChangePinUpdatedCta => 'Xong';

  @override
  String get journalChangePinMismatchError =>
      'Hai mã PIN không khớp. Hãy nhập lại mã PIN mới.';

  @override
  String get journalChangePinWrongCurrentError => 'Mã PIN hiện tại không khớp';

  @override
  String get journalChangePinSuccess => 'Đã đổi mã PIN nhật ký của bạn.';

  @override
  String get journalChangePinForgotCta => 'Quên mã PIN?';

  @override
  String get journalReauthExpiredError =>
      'Lượt đăng nhập này đã quá hạn xác nhận. Hãy đăng nhập lại để đặt lại mã PIN.';

  @override
  String get journalEmptyTitle => 'Nhật ký của bạn đang chờ.';

  @override
  String get journalEmptyDescription =>
      'Ghi lại suy nghĩ, cảm xúc, giấc mơ hay chiêm nghiệm của bạn. Mỗi mục ghi chép sẽ trở thành một phần hành trình cá nhân của bạn.';

  @override
  String get journalEmptyCta => 'Viết nhật ký đầu tiên';

  @override
  String get journalCalendarDayEmpty => 'Không có nhật ký nào trong ngày này.';

  @override
  String get journalLockedPromptMessage =>
      'Vui lòng nhập mã PIN để truy cập tính năng.';

  @override
  String get journalLockedPromptCta => 'Nhập mã PIN';

  @override
  String get journalLoadFailedMessage => 'Không tải được nhật ký của bạn.';

  @override
  String get journalRetryCta => 'Thử lại';

  @override
  String get journalCalendarWeekdaySu => 'CN';

  @override
  String get journalCalendarWeekdayMo => 'T2';

  @override
  String get journalCalendarWeekdayTu => 'T3';

  @override
  String get journalCalendarWeekdayWe => 'T4';

  @override
  String get journalCalendarWeekdayTh => 'T5';

  @override
  String get journalCalendarWeekdayFr => 'T6';

  @override
  String get journalCalendarWeekdaySa => 'T7';

  @override
  String get journalCalendarDayEntriesEmpty => 'Không có mục nào cho ngày này.';

  @override
  String get journalComposeWriteTitle => 'Viết Nhật Ký';

  @override
  String get journalComposeEditTitle => 'Sửa Nhật Ký';

  @override
  String get journalComposeSave => 'Lưu';

  @override
  String get journalComposeTitlePlaceholder => 'Tiêu đề';

  @override
  String get journalComposeBodyPlaceholder => 'Viết những gì bạn đang nghĩ...';

  @override
  String get journalDetailTitle => 'Xem Nhật Ký';

  @override
  String get journalDetailEditCta => 'Sửa nhật ký';

  @override
  String get journalDeleteConfirmTitle => 'Xoá mục nhật ký?';

  @override
  String get journalDeleteConfirmDescription =>
      'Mục này sẽ bị xóa vĩnh viễn khỏi nhật ký của bạn. Không thể hoàn tác.';

  @override
  String get journalDeleteConfirmCancelCta => 'Huỷ';

  @override
  String get journalDeleteConfirmCta => 'Xoá';

  @override
  String get journalSaveConfirmTitle => 'Đã lưu nhật ký';

  @override
  String get journalSaveConfirmDescription =>
      'Dòng suy ngẫm của bạn luôn sẵn sàng mỗi khi bạn muốn đọc lại.';

  @override
  String get journalSaveConfirmSaveCta => 'Xem nhật ký';

  @override
  String get journalSaveConfirmDiscardCta => 'Về danh sách';

  @override
  String get journalCancelTitle => 'Bỏ mục nhật ký này?';

  @override
  String get journalCancelDescription =>
      'Nếu bỏ mục này, những thay đổi chưa lưu sẽ bị mất.';

  @override
  String get journalCancelKeepWritingCta => 'Tiếp tục viết';

  @override
  String get journalCancelDiscardCta => 'Bỏ mục này';

  @override
  String get journalSaveSuccessMessage =>
      'Nhật ký của bạn đã được lưu thành công.';

  @override
  String get journalBodyCannotBeEmpty =>
      'Nội dung nhật ký không được để trống.';

  @override
  String get journalTitleCannotBeEmpty =>
      'Tiêu đề nhật ký không được để trống.';

  @override
  String get deleteJournalLabel => 'Xoá nhật ký';

  @override
  String get conversationAskTitle => 'Hỏi The Priest';

  @override
  String get conversationAskDescription =>
      'Hãy chia sẻ điều bạn đang băn khoăn. The Priest sẽ xem lá số của bạn để đưa ra góc nhìn và lời hướng dẫn.';

  @override
  String get conversationAskPlaceholder => 'Nhập câu hỏi của bạn...';

  @override
  String get conversationAskQuotaExhausted =>
      'Bạn đã dùng hết lượt hỏi hôm nay. Vui lòng quay lại vào ngày mai.';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'Bạn đã hết lượt hỏi The Priest hôm nay';

  @override
  String get conversationAskQuotaUpgrade =>
      'Nâng cấp Astara Pro để trò chuyện cùng The Priest và nhận lời dẫn dành riêng cho bạn.';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'Còn $remaining/$total lượt trong hôm nay';
  }

  @override
  String get conversationAskSuggestions => 'Bạn chưa biết nên hỏi gì?';

  @override
  String get conversationAskSendSemantics => 'Gửi câu hỏi';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'Lịch sử, có phản hồi chưa đọc';

  @override
  String get conversationFilmGuide => 'Người dẫn đường của bạn';

  @override
  String get conversationGuideTextOrMeet =>
      'Hôm nay tôi nên nhắn tin hay gặp trực tiếp để đạt mục tiêu?';

  @override
  String get conversationGuideTravelOrSave =>
      'Sắp tới tôi nên đi du lịch hay tiết kiệm tiền?';

  @override
  String get conversationGuideExReturn => 'Người cũ có thể quay lại không?';

  @override
  String get conversationFilmMoreQuestions => 'Thêm câu hỏi';

  @override
  String get conversationHistoryTitle => 'Lịch sử';

  @override
  String get conversationQuestionsTitle => 'Câu hỏi';

  @override
  String get askLetterListTitle => 'Những lá thư của bạn';

  @override
  String get askLetterListSubtitle => 'Hộp thư luận giải Vệ Đà';

  @override
  String get askLetterListToday => 'Hôm nay';

  @override
  String get askLetterListYesterday => 'Hôm qua';

  @override
  String get askLetterListEmpty => 'Các lá thư của bạn sẽ xuất hiện ở đây.';

  @override
  String get askLetterListComposeSemantics => 'Hỏi The Priest';

  @override
  String get conversationListEmptyTitle => 'Hộp thư của bạn đang yên ắng.';

  @override
  String get conversationListEmptyDescription =>
      'Hãy gửi câu hỏi đầu tiên của bạn để nhận phản hồi từ The Priest.';

  @override
  String get conversationListStartAsking => 'Bắt đầu hỏi';

  @override
  String get conversationSuggestionTopicGeneral => 'Tổng quan';

  @override
  String get conversationSuggestionTopicSelf => 'Bản thân';

  @override
  String get conversationSuggestionTopicLove => 'Tình yêu';

  @override
  String get conversationSuggestionTopicSocial => 'Xã hội';

  @override
  String get conversationSuggestionTopicWork => 'Công việc';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'Tuần này có thể xảy ra những chuyển biến bất ngờ nào, và mình nên chuẩn bị ra sao?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'Hôm nay mình có một việc quan trọng. Năng lượng nào đang ủng hộ mình?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'Mình nên sắp xếp tuần này thế nào để tận dụng những ngày thuận lợi nhất?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'Mình nên tập trung vào điều gì để ngày mai diễn ra suôn sẻ?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'Tuần này xoay quanh chủ đề gì, và mình nên dồn sự chú ý vào đâu?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'Nhìn vào phần còn lại của năm nay, đâu là những bước ngoặt của mình?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'Mình đang cân nhắc một lựa chọn lớn. Khi nào mình sẽ đủ sáng suốt để quyết định?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'Mình đang muốn đi đâu đó. Khoảng nào trong năm hợp để lên đường?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'Mình đang nghĩ đến chuyện làm lại ở một thành phố mới. Thời điểm này đã phù hợp chưa?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'Mình nên cân nhắc điều gì trước khi mua một ngôi nhà để ổn định lâu dài?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'Mình đang tính mua một thứ khá đắt tiền. Nên mua ngay hay chờ thêm?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'Mình muốn làm mới vẻ ngoài. Đây có phải lúc hợp để thay đổi không?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'Chương nào trong cuộc đời sẽ mang lại cho mình nhiều trưởng thành và thành quả nhất?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'Mình cứ gặp lại cùng một tình huống. Mình cần phá vỡ khuôn mẫu nào?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'Mình đang trải qua giai đoạn khó khăn. Điều gì sẽ giúp mình vượt qua?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'Rất nhiều thứ trong đời mình đang xáo trộn. Điều gì có thể giúp mình đứng vững?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'Mọi thứ đang thuận lợi. Làm sao để mình giữ được giai đoạn tốt đẹp này?';

  @override
  String get conversationSuggestionGeneralDream =>
      'Giấc mơ đêm qua cứ làm mình suy nghĩ. Nó có thể mang thông điệp gì?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'Những nghi thức nhỏ hay vật may mắn nào có thể nâng năng lượng của mình tuần này?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'Năm nay đang muốn mình học được điều gì?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'Bên dưới những vai trò hằng ngày, con người thật của mình là ai?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'Mình đang chưa tận dụng hết thế mạnh tự nhiên nào, và thói quen nào đang kìm hãm mình?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'Điều gì giúp mình tin vào bản thân hơn và vững vàng với con người mình?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'Có những phần trong mình mà mình khó chấp nhận. Làm sao để làm hòa với chúng?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'Khía cạnh nào trong cuộc sống đang sẵn sàng để mình phát triển tiếp?';

  @override
  String get conversationSuggestionSelfJoy =>
      'Điều gì thật sự mang lại niềm vui cho mình, và làm sao để có nhiều chỗ hơn cho nó?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'Mình hay suy nghĩ quá nhiều trước khi chọn. Làm sao để quyết định nhẹ nhàng hơn?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'Làm sao để phân biệt đâu là trực giác, đâu là nỗi sợ của mình?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'Kiểu thực hành tĩnh lặng nào giúp tâm trí mình bình yên nhất?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'Vào lúc nào trong ngày mình thường cảm thấy cân bằng nhất?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'Tâm trạng mình lúc lên lúc xuống. Điều gì giúp mình ổn định mỗi ngày?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'Năng lượng làm việc của mình đang đi xuống. Điều gì có thể khơi lại động lực?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'Mình thấy nặng nề vì quá nhiều việc phải gánh. Làm sao để nhẹ bớt?';

  @override
  String get conversationSuggestionSelfDirection =>
      'Dạo này mình mất phương hướng. Bước nhỏ nào giúp mình tìm lại được?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'Cách nào lành mạnh nhất để mình thả lỏng sau một ngày căng thẳng?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'Nếp sinh hoạt hằng ngày nào giúp mình cảm thấy tốt nhất?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'Sâu bên trong, mối quan hệ của mình với tiền bạc thật ra phản ánh điều gì?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'Lá số nói gì về nhu cầu cảm xúc của mình?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'Làm sao để mình bao dung với bản thân hơn khi mắc lỗi?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'Thói quen chăm sóc bản thân nào hợp với lá số của mình nhất?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'Giai đoạn nào trong đời mình rộng mở nhất để tìm thấy một tình yêu sâu sắc?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'Trong vài tháng tới, tình yêu có đang đến gần mình không?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'Mười hai tháng tới, chuyện tình cảm của mình sẽ ra sao?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'Điều gì có thể đang ngăn mình gặp đúng người?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'Có ai quanh mình đang có tình cảm mà mình chưa nhận ra không?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'Mình vừa gặp một người khiến mình chú ý. Có nên tìm hiểu thêm không?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'Người bạn đời tương lai có thể đã ở ngay trong vòng quan hệ của mình không?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'Mình đang giữ kín tình cảm với một người. Mình nên mở lời thế nào?';

  @override
  String get conversationSuggestionLoveDate =>
      'Kiểu buổi hẹn nào giúp mình tạo được kết nối thật sự?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'Mình nên tìm những phẩm chất gì ở một người bạn đời?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'Mình và người ấy hợp nhau ở điểm nào, dễ va chạm ở điểm nào?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'Làm sao để hai đứa gắn bó hơn và cùng xây dựng điều gì đó sâu sắc hơn?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'Những thói quen nào có thể âm thầm làm tổn thương mối quan hệ của mình?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'Mình và người ấy có cùng hướng về một tương lai mà cả hai mong muốn không?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'Dạo này giữa hai đứa có gì đó khác đi. Làm sao để mình kết nối lại với người ấy?';

  @override
  String get conversationSuggestionLovePushPull =>
      'Sự gần gũi giữa hai đứa lúc có lúc không. Điều gì đứng sau sự đẩy kéo này?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'Hai đứa đã sẵn sàng về chung một nhà chưa?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'Khi nào hôn nhân có thể đến trong hành trình của mình?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'Mối tình trước dạy mình điều gì về những gì mình thật sự cần trong tình yêu?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'Trái tim mình vẫn còn đau sau khi chia tay. Điều gì giúp mình lành lại?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'Mối quan hệ nào nâng đỡ mình, mối quan hệ nào làm mình kiệt sức?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'Mình hay thấy thất vọng về người khác. Kỳ vọng của mình có thực tế không?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'Người khác nhìn nhận mình thế nào khi lần đầu gặp?';

  @override
  String get conversationSuggestionSocialGathering =>
      'Mình được mời đến một buổi tụ tập. Có đáng để đi không?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'Làm sao để xử lý chuyện tiền bạc với bạn bè mà không ảnh hưởng đến tình bạn?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'Mình cần được giúp nhưng ngại mở lời. Mình nên nhờ thế nào?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'Gia đình có kỳ vọng không hợp với con người mình. Làm sao để chia sẻ con đường riêng với họ?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'Làm sao để mình dễ kết bạn mới hơn?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'Mình hợp làm bạn với kiểu người nào nhất?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'Làm sao để mình trở thành người bạn tốt hơn với những người mình quý?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'Mình và một người bạn thân vừa giận nhau. Làm sao để làm lành?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'Làm sao để mình cải thiện mối quan hệ với gia đình?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'Mình nên xử lý căng thẳng với họ hàng hoặc gia đình bên kia thế nào?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'Làm sao để mình đặt ranh giới mà không làm tổn thương người thân?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'Vì sao đôi khi mình thấy cô đơn dù xung quanh có nhiều người?';

  @override
  String get conversationSuggestionSocialExpression =>
      'Làm sao để mình bày tỏ suy nghĩ và cảm xúc rõ ràng hơn với người khác?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'Có người cứ bày tỏ tình cảm nhưng mình không có cảm giác gì. Làm sao để từ chối nhẹ nhàng?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'Bây giờ có phải lúc tốt để mình tham gia một cộng đồng, câu lạc bộ hay nhóm mới không?';

  @override
  String get conversationSuggestionSocialReunion =>
      'Khi nào là lúc tốt để tổ chức họp mặt gia đình hoặc gặp lại bạn cũ?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'Mình có thể làm gì để đóng góp cho mọi người và cộng đồng xung quanh?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'Năm nay mình nên làm gì để thăng tiến trong sự nghiệp?';

  @override
  String get conversationSuggestionWorkRaise =>
      'Đây có phải lúc phù hợp để đề xuất tăng lương không?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'Công việc hiện tại không còn khiến mình hứng thú. Công việc nào sẽ mang lại ý nghĩa cho mình?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'Mình đang phân vân nên ở lại hay rời công ty. Mình cần cân nhắc điều gì?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'Làm sao để lần tìm việc tới diễn ra thuận lợi?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'Làm sao để mình cải thiện quan hệ làm việc với sếp?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'Mình được giao vai trò lớn hơn nhưng lo đồng nghiệp sẽ phản ứng. Mình nên đón nhận thế nào?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'Mình có phong cách lãnh đạo tự nhiên thế nào, và làm sao để phát huy tốt nhất đội nhóm?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'Làm sao để ý kiến của mình được lắng nghe ở nơi làm việc?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'Sự nghiệp của mình năm nay đang đi theo hướng nào?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'Loại công việc nào hợp với năng khiếu tự nhiên của mình?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'Mình có đủ tố chất để tự làm chủ không?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'Mình có một ý tưởng kinh doanh. Thời điểm này đã chín muồi để triển khai chưa?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'Mình cần cân nhắc gì trước khi hợp tác làm ăn với người quen?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'Việc kinh doanh của mình đang chững lại. Điều gì giúp nó phục hồi?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'Quay lại đi học có giúp sự nghiệp của mình bứt phá như mình mong muốn không?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'Làm sao để mình học theo cách phù hợp với cách tư duy của mình?';

  @override
  String get conversationSuggestionWorkExam =>
      'Sắp đến một kỳ thi lớn. Làm sao để mình bình tĩnh và làm bài tốt nhất?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'Những bước nào giúp mình cảm thấy vững vàng hơn về tài chính?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'Mình đã để dành được một khoản. Mình nên làm gì để khoản tiền đó sinh lời?';

  @override
  String get conversationComposeDescription =>
      'Hãy chia sẻ điều bạn đang băn khoăn. The Priest sẽ dựa trên lá số của bạn để đưa ra góc nhìn và gợi ý phù hợp.';

  @override
  String get conversationComposePlaceholder => 'Nhập câu hỏi...';

  @override
  String get conversationComposeQuoteLabel => 'Đang hỏi The Priest';

  @override
  String get conversationComposeQuoteDismiss => 'Bỏ trích dẫn';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'Trích dẫn: $quote';
  }

  @override
  String get conversationListErrorTitle => 'Không thể tải cuộc trò chuyện.';

  @override
  String get conversationListErrorDescription =>
      'Hãy kiểm tra kết nối và thử lại.';

  @override
  String get conversationListRetry => 'Thử lại';

  @override
  String get conversationComposeLocationUnavailable =>
      'Không thể xác định vị trí hiện tại của bạn. Hãy bật quyền vị trí rồi thử lại.';

  @override
  String get conversationDetailYourLabel => 'Bạn';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest đang đọc';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Đang xem lá số của bạn để đưa ra góc nhìn và gợi ý';

  @override
  String get conversationWaitingReviewingShared =>
      'Đang xem kỹ điều bạn vừa chia sẻ';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'Đang tìm hiểu điều bạn quan tâm';

  @override
  String get conversationWaitingConnectingInformation =>
      'Đang kết nối những thông tin bạn cung cấp';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'Đang cân nhắc các góc nhìn cho câu hỏi của bạn';

  @override
  String get conversationWaitingGatheringHighlights =>
      'Đang tổng hợp những điểm đáng chú ý';

  @override
  String get conversationWaitingPreparingAnswer =>
      'Đang chuẩn bị câu trả lời dành cho bạn';

  @override
  String get conversationWaitingReadingChart => 'Đang đọc bản đồ sao của bạn';

  @override
  String get conversationWaitingQuestionInChart =>
      'Đang xem câu hỏi trong bối cảnh lá số';

  @override
  String get conversationWaitingConnectingChartElements =>
      'Đang kết nối các yếu tố trong bản đồ sao';

  @override
  String get conversationWaitingFindingChartConnections =>
      'Đang tìm những điểm liên quan trong lá số';

  @override
  String get conversationWaitingExploringChartThemes =>
      'Đang khám phá các chủ đề nổi bật trong bản đồ sao';

  @override
  String get conversationWaitingChartAndInterest =>
      'Đang kết nối lá số với điều bạn quan tâm';

  @override
  String get conversationWaitingChartPerspectives =>
      'Đang tìm thêm góc nhìn từ bản đồ sao của bạn';

  @override
  String get conversationWaitingChartConsiderations =>
      'Đang xem lá số để gợi mở những điều bạn có thể cân nhắc';

  @override
  String get conversationWaitingDistillingUseful =>
      'Đang chắt lọc những điều hữu ích với bạn';

  @override
  String get conversationWaitingConnectingContext =>
      'Đang kết nối các góc nhìn với bối cảnh của bạn';

  @override
  String get conversationWaitingClearExplanation =>
      'Đang tìm cách diễn giải rõ ràng và gần gũi';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'Đang tổng hợp góc nhìn và gợi ý dành cho bạn';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'Đang cân nhắc những gợi ý phù hợp với điều bạn chia sẻ';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'Đang sắp xếp những ý chính cho câu trả lời';

  @override
  String get conversationDetailIncomplete => 'Phản hồi chưa hoàn tất';

  @override
  String get conversationDetailGenerationFailed => 'Chưa tạo được câu trả lời.';

  @override
  String get conversationDetailRetryGeneration => 'Hỏi lại';

  @override
  String get conversationDetailReconnecting => 'Đang thử kết nối lại...';

  @override
  String get conversationDetailOffline =>
      'Bạn đang xem tin nhắn đã lưu. Hãy kết nối lại để tải phản hồi mới nhất.';

  @override
  String get conversationDetailLoadingOlder => 'Đang tải tin nhắn cũ hơn';

  @override
  String get conversationDetailRetryOlder => 'Thử lại';

  @override
  String get conversationDetailJumpToLatest => 'Đến tin nhắn mới nhất';

  @override
  String get conversationDetailLoadErrorTitle =>
      'Không thể tải cuộc trò chuyện này.';

  @override
  String get conversationDetailLoadErrorDescription =>
      'Hãy kiểm tra kết nối và thử lại.';

  @override
  String get conversationDetailRetry => 'Thử lại';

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
  String get settingsAstrologySystemTitle => 'Hệ thống chiêm tinh';

  @override
  String get settingsNotificationsTitle => 'Thông báo';

  @override
  String get settingsNotificationsStatusChecking => 'Đang kiểm tra…';

  @override
  String get settingsNotificationsStatusEnabled => 'Đã bật';

  @override
  String get settingsNotificationsStatusProvisional => 'Tạm thời';

  @override
  String get settingsNotificationsStatusNotDetermined => 'Chưa thiết lập';

  @override
  String get settingsNotificationsStatusDisabled => 'Đã tắt';

  @override
  String get settingsNotificationsStatusUnavailable => 'Không khả dụng';

  @override
  String get westernDescription =>
      'Chiêm tinh theo hệ hoàng đạo sao (Sidereal), được diễn giải từ góc nhìn phương Tây hiện đại. Tập trung vào tính cách cá nhân, chiều sâu cảm xúc, các mối quan hệ và sự tương tác giữa các hành tinh.';

  @override
  String get westernSystemName => 'Sidereal Astrology';

  @override
  String get vedicDescription =>
      'Chiêm tinh Vệ Đà (Jyotish), tập trung vào Nakshatra, Dasha, các chu kỳ cuộc đời và thời điểm những chủ đề quan trọng có xu hướng nổi bật';

  @override
  String get settingsReadingVoiceTitle => 'Giọng văn luận giải';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'Người kể chuyện thi vị';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'Chọn hình mẫu sẽ dẫn dắt cách diễn giải vũ trụ dành cho bạn';

  @override
  String get settingsReadingDepthTitle => 'Mức độ luận giải';

  @override
  String get settingsReadingDepthBalanced => 'Cân bằng';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'Chọn mức độ chi tiết tâm linh cho Bản đồ Cuộc đời của bạn';

  @override
  String get settingsJournalSecurityPinTitle => 'Mã PIN bảo mật nhật ký';

  @override
  String get settingsJournalSecurityPinCreate => 'Tạo mã PIN';

  @override
  String get settingsJournalSecurityPinChange => 'Đổi mã PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'GÓI ĐĂNG KÝ & VÍ';

  @override
  String get settingsCurrentSubscriptionTitle => 'Gói đăng ký hiện tại';

  @override
  String get settingsCurrentSubscriptionFreeActive =>
      'Miễn phí (Đang hoạt động)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (Đang hoạt động)';

  @override
  String get settingsRestorePurchasesTitle => 'Khôi phục giao dịch mua';

  @override
  String get settingsLegalsSectionTitle => 'PHÁP LÝ';

  @override
  String get settingsTermsAndConditionsTitle => 'Điều khoản & Điều kiện';

  @override
  String get settingsPrivacyPolicyTitle => 'Chính sách quyền riêng tư';

  @override
  String get settingsLogoutTitle => 'Đăng xuất';

  @override
  String get settingsDeleteAccountTitle => 'Xóa tài khoản';

  @override
  String get settingsLanguageTitle => 'Ngôn ngữ';

  @override
  String get settingsLanguageOptionEnglish => 'Tiếng Anh';

  @override
  String get settingsLanguageOptionVietnamese => 'Tiếng Việt';

  @override
  String get somethingWentWrong => 'Đã có lỗi xảy ra, vui lòng thử lại.';

  @override
  String get updateSuccess => 'Cập nhật thành công.';

  @override
  String get logoutConfirmTitle => 'Tạm rời đi?';

  @override
  String get logoutConfirmDescription =>
      'Bạn có thể đăng nhập lại bất cứ lúc nào. Nhật ký, các bài luận giải và hành trình của bạn vẫn sẽ được lưu giữ an toàn.';

  @override
  String get logoutConfirmStay => 'Ở lại';

  @override
  String get deleteAccountConfirmTitle => 'Xóa tài khoản của bạn?';

  @override
  String get deleteAccountConfirmDescription =>
      'Tài khoản sẽ ngừng hoạt động ngay và bị xóa vĩnh viễn sau 30 ngày. Trước thời hạn này, hãy đăng nhập và xác nhận kích hoạt lại để hủy xóa. Sau 30 ngày, bạn sẽ mất:';

  @override
  String get deleteAccountJournalData => 'Toàn bộ nhật ký và ghi chú cá nhân';

  @override
  String get deleteAccountAskHistory => 'Toàn bộ lịch sử hỏi đáp chiêm tinh';

  @override
  String get deleteAccountSubscriptionData => 'Dữ liệu gói đăng ký';

  @override
  String get deleteAccountPermanently => 'Xóa tài khoản sau 30 ngày';

  @override
  String get reactivateAccountTitle => 'Kích hoạt lại tài khoản?';

  @override
  String get reactivateAccountDescription =>
      'Tài khoản đang chờ xóa. Tiếp tục sẽ kích hoạt lại tài khoản, hủy yêu cầu xóa và dừng đếm ngược 30 ngày. Nhật ký và các bài luận giải của bạn vẫn được giữ nguyên.';

  @override
  String get reactivateAccountConfirm => 'Kích hoạt lại và đăng nhập';

  @override
  String get reactivateAccountCancel => 'Tiếp tục chờ xóa';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get deleteAccountSuccess =>
      'Tài khoản đã ngừng hoạt động và sẽ được xóa sau 30 ngày.';

  @override
  String get logoutSuccess => 'Bạn đã đăng xuất thành công.';

  @override
  String get conversationLocationPermissionTitle =>
      'Cho phép vị trí để hỏi The Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'Vị trí giúp The Priest đưa ra lời khuyên phù hợp với nơi bạn đang ở. Câu hỏi và phần mô tả vẫn được giữ ở đây, chỉ gửi sau khi bạn cho phép truy cập vị trí.';

  @override
  String get conversationLocationPermissionAction => 'Cho phép vị trí';

  @override
  String get conversationLocationSettingsDescription =>
      'Quyền vị trí của Astara đang tắt. Hãy bật trong Cài đặt rồi quay lại để tiếp tục. Câu hỏi và phần mô tả sẽ được giữ ở đây cho đến khi bạn cấp quyền.';

  @override
  String get onboardingLocationTitle => 'Trước khi bắt đầu';

  @override
  String get onboardingLocationDescription =>
      'Đôi khi, chúng tôi sẽ xin quyền truy cập vị trí để nội dung dành cho bạn chính xác hơn. Chúng tôi không bao giờ chia sẻ hay bán vị trí của bạn cho bất kỳ bên thứ ba nào.';

  @override
  String get onboardingLocationAllow => 'Cho phép';

  @override
  String get onboardingLocationSkip => 'Bỏ qua lúc này';

  @override
  String get locationPermissionSettingsTitle => 'Bật quyền vị trí';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara chưa được cấp quyền vị trí. Hãy bật trong Cài đặt để nội dung phản ánh đúng nơi bạn đang ở.';

  @override
  String get locationPermissionSettingsOpenAction => 'Mở Cài đặt';

  @override
  String get locationPermissionSettingsDismiss => 'Để sau';

  @override
  String get notificationPermissionSettingsTitle => 'Bật thông báo';

  @override
  String get notificationPermissionSettingsDescription =>
      'Thông báo của Astara đang tắt. Hãy bật trong Cài đặt để không bỏ lỡ cập nhật.';

  @override
  String get notificationPermissionSettingsOpenAction => 'Mở Cài đặt';

  @override
  String get rectificationScreenTitle => 'Dò lại giờ sinh';

  @override
  String get rectificationIntroParagraph1 =>
      'Giờ sinh chính xác giúp tăng độ chính xác của lá số và Bản đồ cuộc đời (Life Map).';

  @override
  String get rectificationIntroParagraph2 =>
      'AI sẽ đối chiếu các mốc sự kiện quan trọng trong quá khứ để ước tính thời điểm sinh phù hợp nhất.';

  @override
  String get rectificationIntroPromoFirstFree =>
      'Lần hiệu chỉnh đầu tiên hoàn toàn miễn phí.';

  @override
  String get rectificationIntroStartButton => 'Bắt đầu';

  @override
  String get rectificationScreeningStepLabel => 'BƯỚC 1/2: SÀNG LỌC';

  @override
  String get rectificationScreeningTitle => 'Bạn có biết giờ sinh?';

  @override
  String get rectificationScreeningSubtitle =>
      'Thông tin này giúp AI xác định hướng phân tích phù hợp.';

  @override
  String get rectificationScreeningRangeTitle => 'Chỉ biết khoảng thời gian';

  @override
  String get rectificationScreeningRangeFromLabel => 'Từ giờ';

  @override
  String get rectificationScreeningRangeToLabel => 'Đến giờ';

  @override
  String get rectificationScreeningRangeError =>
      'Khoảng thời gian phải lớn hơn 0 và tối đa 4 tiếng.';

  @override
  String get rectificationScreeningNoteAdd => 'Thêm ghi chú';

  @override
  String get rectificationScreeningNoteHide => 'Ẩn ghi chú';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Vd: Mẹ kể là sinh lúc chuẩn bị ăn cơm trưa, tầm khoảng 11h đến 1h chiều.';

  @override
  String get rectificationScreeningContinueButton => 'Tiếp tục';

  @override
  String get rectificationQaStepLabel => 'BƯỚC 2/2: THÔNG TIN';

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
  String get rectificationQaPriestSubtitle => 'Đang phân tích lá số của bạn';

  @override
  String get rectificationQaComposerPlaceholder => 'Nhập câu trả lời...';

  @override
  String get rectificationQaWaitingLabel => 'The Priest đang xem lá số của bạn';

  @override
  String get rectificationQaQuotaExhausted =>
      'Bạn đã dùng hết lượt xác định lại giờ sinh trong tháng này. Vui lòng quay lại vào tháng sau.';

  @override
  String get rectificationQaUpgradeRequired =>
      'Bạn đã dùng lượt xác định giờ sinh miễn phí của tài khoản này. Nâng cấp lên Pro để tiếp tục hiệu chỉnh giờ sinh.';

  @override
  String get rectificationQaResultLabel => 'Kết quả sơ bộ';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'Cung Mọc / Lagna: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'Áp dụng';

  @override
  String get rectificationQaResultSkipButton => 'Bỏ qua';

  @override
  String get rectificationApplySheetTimeLabel => 'Mốc thời gian chọn';

  @override
  String get rectificationApplySheetWarning =>
      'Bạn có thể đổi phương án đã chọn trong vòng 2 ngày. Sau thời hạn này, lá số sẽ được cố định và bạn cần dò lại giờ sinh từ đầu nếu muốn tinh chỉnh thêm.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 ngày';

  @override
  String get rectificationApplySheetConfirmButton => 'Xác nhận áp dụng';

  @override
  String get rectificationApplySheetBackButton => 'Quay lại';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 Life Map đã mở khóa! Bạn còn 2 ngày để đổi phương án miễn phí.';

  @override
  String get rectificationSwapCountdownLabel => 'Thời gian chỉnh sửa còn lại';

  @override
  String rectificationSwapCountdownValue(int days) {
    return 'còn $days ngày';
  }

  @override
  String get rectificationSwapExplanation =>
      'Bạn vẫn đang trong khoảng 2 ngày đổi phương án miễn phí. Vui lòng chọn một phương án khác bên dưới nếu muốn hiệu chỉnh lại:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% Tin cậy';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'Áp dụng phương án mới';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'Hoặc muốn bắt đầu lại?';

  @override
  String get rectificationSwapRectifyAgainLink => 'Dò lại từ đầu';

  @override
  String get currentSubscriptionTitle => 'Gói của bạn';

  @override
  String get currentSubscriptionSubtitle =>
      'Quản lý gói của bạn và xem các quyền lợi đang được mở khóa';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro hàng tháng';

  @override
  String get currentSubscriptionPlanYearly => 'Pro hàng năm';

  @override
  String get currentSubscriptionStatusActive => 'ĐANG DÙNG';

  @override
  String get currentSubscriptionStatusGracePeriod => 'THỜI GIAN ÂN HẠN';

  @override
  String get currentSubscriptionStatusBillingRetry => 'ĐANG THỬ THANH TOÁN LẠI';

  @override
  String get currentSubscriptionStatusExpired => 'HẾT HẠN';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'Gia hạn tiếp theo: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'Hết hạn vào: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ tháng';

  @override
  String get currentSubscriptionPerYear => '/ năm';

  @override
  String get currentSubscriptionThanks =>
      'Quyền truy cập Pro của bạn đã được kích hoạt đầy đủ. Cảm ơn bạn đã đồng hành cùng Astara.';

  @override
  String get currentSubscriptionIncludedFeatures => 'TÍNH NĂNG PRO ĐÃ MỞ';

  @override
  String get currentSubscriptionPurchased =>
      'Bạn đã là Pro. Mọi tính năng cao cấp đã được mở khoá.';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'Nghe luận giải Jyotishi không giới hạn';

  @override
  String get vedicProDeepBirthChartInsights =>
      'Luận giải chuyên sâu lá số ngày sinh';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'Ưu tiên hỗ trợ và hướng dẫn từ nhà chiêm tinh';

  @override
  String get vedicProAdFreeEnvironment =>
      'Không gian tĩnh lặng, hoàn toàn không quảng cáo';

  @override
  String get vedicProEncryptedJournalBackup =>
      'Sao lưu và đồng bộ nhật ký offline có mã hoá';

  @override
  String get journalSignInToReset => 'Đăng nhập để đặt lại';

  @override
  String get journalResetSuccessTitle => 'Đã đặt lại mã PIN';

  @override
  String get journalResetSuccessDescription =>
      'Mã PIN mới đã sẵn sàng. Bạn có thể dùng mã này để mở nhật ký.';

  @override
  String get journalResetSuccessSettingsDescription =>
      'Mã PIN nhật ký đã được cập nhật. Hãy dùng mã PIN mới trong lần mở khóa nhật ký tiếp theo.';

  @override
  String get journalBackToSettings => 'Quay lại Cài đặt';

  @override
  String get userNotAuthenticated => 'Người dùng chưa xác thực';

  @override
  String get commonSendFailedRetry => 'Gửi thất bại, thử lại';

  @override
  String get commonSending => 'Đang gửi';

  @override
  String freeSwapRemainingDayCount(int count) {
    return '$count ngày';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    return '$count tiếng';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'Khôi phục quyền truy cập vũ trụ';

  @override
  String get recoverCosmicAccessDescription =>
      'Bạn đã mua gói Pro trên thiết bị hoặc lần cài đặt trước? Nhấn nút bên dưới để xác minh lại giao dịch bằng tài khoản App Store của bạn.';

  @override
  String get synastryWindowOneYear => '1 năm tới';

  @override
  String get synastryWindowThreeYears => '± 3 năm';

  @override
  String get synastryWindowSevenYears => '7 năm tới';

  @override
  String get synastryEmptyProfiles =>
      'Thêm người để khám phá sự tương hợp của hai bạn.';

  @override
  String get synastryAddProfile => 'Thêm người';

  @override
  String get synastryIntentLabel => 'Mục tiêu tương hợp';

  @override
  String get synastryIntentLove => 'Tình yêu';

  @override
  String get synastryIntentFriendship => 'Bạn bè';

  @override
  String get synastryIntentPartnership => 'Đối tác';

  @override
  String get synastrySubmit => 'Khám phá tương hợp';

  @override
  String synastryRemaining(int count) {
    return 'Số lượt còn lại: $count';
  }

  @override
  String get synastryScreenTitle => 'Tương hợp bản đồ sao';

  @override
  String get synastryScreenSubtitle =>
      'So sánh hai lá số theo nguyên tắc Kundli Milan để khám phá các mẫu tương hợp giữa hai người.';

  @override
  String get synastryOwnChartLabel => 'Bản đồ sao của bạn';

  @override
  String get synastryPartnerChartLabel => 'Bản đồ sao của họ';

  @override
  String get synastryAddChartAction => 'Thêm';

  @override
  String get synastryFeatureCompatibilityPoints => 'Điểm tương hợp';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'Sự hội hợp hành tinh';

  @override
  String get synastryFeatureKarmicBonding =>
      'Các chỉ số gắn kết tâm linh và nghiệp duyên';

  @override
  String get synastryFeatureSealedRemedies =>
      'Các gợi ý chiêm tinh được niêm phong từ The Priest';

  @override
  String get synastryHistoryTitle => 'Người đã xem tương hợp';

  @override
  String synastryProfileCapFree(int count) {
    return 'Bạn đã đạt giới hạn $count hồ sơ (Miễn phí).';
  }

  @override
  String get synastryProfileCapUpgrade => 'Nâng cấp Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'Bạn đã đạt giới hạn $count hồ sơ (Pro).';
  }

  @override
  String get synastryReadingPendingLabel => 'Đang phân tích';

  @override
  String get synastryBirthDateHint => 'DD / MM / YYYY';

  @override
  String get synastryBirthTimeHint => 'HH : MM';

  @override
  String get synastryWindowLabel => 'Khoảng thời gian xem';

  @override
  String get synastrySheetTitle => 'Thêm người mới';

  @override
  String get synastrySheetSubtitle =>
      'Nhập chính xác thông tin sinh để tính toán tương hợp Ashtakoota chuẩn xác.';

  @override
  String get synastryBirthDateLabel => 'Ngày sinh';

  @override
  String get synastryBirthTimeLabel => 'Giờ sinh';

  @override
  String get synastrySaveProfile => 'Lưu người này';

  @override
  String get synastryPendingTitle => 'Đang phân tích tương hợp...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest đang đọc và kết nối các dữ liệu để chuẩn bị luận giải dành cho riêng bạn. Quá trình này có thể mất vài phút!';

  @override
  String get synastryPendingPreparationTitle => 'Đang tổng hợp thông tin';

  @override
  String get synastryPendingPreparationDescription =>
      'Đối chiếu các dữ liệu tương hợp';

  @override
  String get synastryPendingPreparationDescription2 =>
      'Đang sắp xếp thông tin của hai bạn';

  @override
  String get synastryPendingPreparationDescription3 =>
      'Tổng hợp dữ liệu từ hai bản đồ sao';

  @override
  String get synastryPendingPreparationDescription4 =>
      'Chuẩn bị dữ liệu cho bài luận giải';

  @override
  String get synastryPendingNarrativeTitle => 'Luận giải tương hợp';

  @override
  String get synastryPendingNarrativeDescription =>
      'Kết nối các yếu tố để đưa ra luận giải';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'Tìm điểm hòa hợp giữa hai bạn';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'Làm rõ điểm chung và khác biệt';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'Xem cách hai bạn kết nối với nhau';

  @override
  String get synastryPendingFinalizationTitle => 'Hoàn tất';

  @override
  String get synastryPendingFinalizationDescription =>
      'Kết quả được lưu vào Thông báo';

  @override
  String get synastryPendingLeaveHint =>
      'Bạn có thể rời trang và quay lại sau.';

  @override
  String get welcomeToPro => 'Chào mừng bạn đến với Astara Pro';

  @override
  String get synastryViewLabel => 'Xem tương hợp';

  @override
  String get lifeAspectUnlockReadingButton => 'Mở khóa toàn bộ bài đọc';

  @override
  String get synastryLockedUnlockButton => 'Mở khoá toàn bộ lá thư';

  @override
  String get synastryLettersScreenTitle => 'Thư tương hợp';

  @override
  String get synastryLettersEmpty => 'Chưa có thư tương hợp. Hãy xem Synastry.';

  @override
  String get synastryLettersErrorTitle => 'Không thể tải thư của bạn.';

  @override
  String get synastryLettersErrorDescription => 'Kiểm tra kết nối và thử lại.';

  @override
  String get synastryLettersRetry => 'Thử lại';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'Thư tương hợp — $intent với $name';
  }

  @override
  String get synastryLetterStateSealed => 'Niêm phong';

  @override
  String get synastryLetterStateOpened => 'Đã mở';

  @override
  String get synastryLetterStateLocked =>
      'Gói của bạn đã hết hạn. Gia hạn hoặc kích hoạt lại gói có quyền xem thư để mở khóa lá thư này.';

  @override
  String get synastryResultScreenTitle => 'Kết quả Synastry';

  @override
  String get synastryResultSealedTitle => 'Chạm để mở luận giải của bạn';

  @override
  String get synastryResultSealedSubtitle =>
      'Khám phá điều các vì sao tiết lộ về sự kết nối giữa hai bạn.';

  @override
  String get synastryResultOpenErrorTitle => 'Không thể mở thư này.';

  @override
  String get synastryReadingScreenTitle => 'Thư Tương hợp';

  @override
  String get synastryReadingTabOverview => 'Tổng quan';

  @override
  String get synastryReadingTabScore => 'Điểm tương hợp';

  @override
  String get synastryReadingHighlightsHeading => 'Điểm nhấn phân tích';

  @override
  String get synastryReadingKootaHeading => 'Chi tiết Ashta Koota (8 Kootas)';

  @override
  String get synastryReadingLockedTitle => 'Lá thư này đã bị khóa';

  @override
  String get synastryReadingLockedDescription =>
      'Để đọc lại thư luận giải tương hợp này, hãy gia hạn hoặc kích hoạt lại gói đăng ký đủ điều kiện.';

  @override
  String get synastryReadingTightConjunctionsHeading =>
      'Hội tinh sát (tight conjunctions)';

  @override
  String get synastryReadingOverviewLabel => 'Tổng quan Tương hợp';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'Cung Mọc của bạn ở $signA\nCung Mọc của $partnerName ở $signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'Quan hệ chủ tinh Cung Mọc với $partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'Cùng chủ tinh';

  @override
  String get synastryLordRelationshipFriend => 'Chủ tinh thân thiện';

  @override
  String get synastryLordRelationshipEnemy => 'Chủ tinh đối nghịch';

  @override
  String get synastryLordRelationshipNeutral => 'Chủ tinh trung tính';

  @override
  String get synastryReadingLagnaSameSign => 'Cùng cung Mọc';

  @override
  String get synastryReadingLunarMansionsHeading =>
      'Hành trình qua các cung trăng';

  @override
  String get synastryDashaTagSupportive => 'Thuận lợi';

  @override
  String get synastryDashaTagNeutral => 'Trung tính';

  @override
  String get synastryDashaTagCaution => 'Lưu ý';

  @override
  String get synastryDashaJourneyThisYear =>
      'Hành trình tương hợp của bạn trong năm nay';

  @override
  String get synastryDashaLevelMajor => 'Đại vận';

  @override
  String get synastryDashaLevelSub => 'Tiểu vận';

  @override
  String get synastryDashaLevelSubSub => 'Tiểu tiểu vận';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sự kiện',
      one: '1 sự kiện',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'Hấp lực cực mạnh';

  @override
  String get synastryConjunctionStrengthStrong => 'Sức hút mạnh';

  @override
  String get synastryConjunctionStrengthModerate => 'Ảnh hưởng ổn định';

  @override
  String get synastrySubmissionSuccess => 'Tạo hồ sơ thành công';

  @override
  String get synastryKootaSocialArchetype => 'Vai trò xã hội';

  @override
  String get synastryKootaMutualAttractionType => 'Kiểu thu hút lẫn nhau';

  @override
  String get synastryKootaLunarFortuneCycle => 'Nhịp vận may';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'Kiểu tương hợp bản năng';

  @override
  String get synastryKootaMentalRapport => 'Đồng điệu tinh thần';

  @override
  String get synastryKootaTemperamentGroup => 'Khí chất';

  @override
  String get synastryKootaMoonSignHarmony => 'Hòa hợp cung Mặt Trăng';

  @override
  String get synastryKootaElementalChannel => 'Kênh nguyên tố';

  @override
  String get synastryKootaUnknown => 'Yếu tố tương hợp';

  @override
  String get contentReadingLoadFailedTitle =>
      'Không thể tải nội dung luận giải';

  @override
  String get contentReadingLoadFailedDescription =>
      'Đã xảy ra lỗi. Vui lòng thử lại.';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get calendarPersonalPhases => 'Các giai đoạn cá nhân';

  @override
  String get calendarPersonalIntervals => 'Các khoảng thời gian cá nhân gốc';

  @override
  String get calendarMuhurtaWindows => 'Khung giờ theo mục đích';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count khung giờ được lược bớt khỏi trích dẫn.';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count khoảng thời gian được lược bớt khỏi trích dẫn.';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'Tiếp tục khi chưa biết giờ sinh?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'Bạn vẫn có thể tiếp tục. Sau đó, hãy dò và áp dụng giờ sinh trong Chu kỳ để mở khóa Bản đồ cuộc đời.';

  @override
  String get onboardingUnknownTimeAgree => 'Đồng ý';

  @override
  String get onboardingChooseLanguage => 'Chọn ngôn ngữ của bạn';

  @override
  String get chartFindBirthTimeAction => 'Dò giờ sinh';

  @override
  String get nakshatraAshwini => 'Ashwini (Chữa lành & Đổi mới)';

  @override
  String get nakshatraBharani => 'Bharani (Mang giữ & Chuyển hóa)';

  @override
  String get nakshatraKrittika => 'Krittika (Cắt bỏ & Thanh lọc)';

  @override
  String get nakshatraRohini => 'Rohini (Phát triển & Sinh sôi)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (Tìm kiếm & Khám phá)';

  @override
  String get nakshatraArdra => 'Ardra (Bão tố & Chuyển hóa)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (Đổi mới & Trở về)';

  @override
  String get nakshatraPushya => 'Pushya (Nuôi dưỡng & Phát triển)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (Ôm ấp & Gắn kết)';

  @override
  String get nakshatraMagha => 'Magha (Vương quyền & Tổ tiên)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (Niềm vui & Sáng tạo)';

  @override
  String get nakshatraUttaraPhalguni => 'Uttara Phalguni (Đồng hành & Cam kết)';

  @override
  String get nakshatraHasta => 'Hasta (Kỹ năng & Khéo léo)';

  @override
  String get nakshatraChitra => 'Chitra (Vẻ đẹp & Rực rỡ)';

  @override
  String get nakshatraSwati => 'Swati (Độc lập & Tự do)';

  @override
  String get nakshatraVishakha => 'Vishakha (Tham vọng & Thành tựu)';

  @override
  String get nakshatraAnuradha => 'Anuradha (Tình bạn & Tận tâm)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (Lãnh đạo & Quyền uy)';

  @override
  String get nakshatraMula => 'Mula (Cội rễ & Nguồn gốc)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (Quyết tâm & Chiến thắng)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (Bền bỉ & Khải hoàn)';

  @override
  String get nakshatraShravana => 'Shravana (Lắng nghe & Học hỏi)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (Thịnh vượng & Nhịp điệu)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (Chữa lành & Bí ẩn)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (Chiều sâu & Trí tuệ)';

  @override
  String get nakshatraRevati => 'Revati (Sung túc & Bảo vệ)';

  @override
  String get adsMeasurementTitle => 'Đo lường quảng cáo';

  @override
  String get adsMeasurementDescription =>
      'Cho phép Astara chia sẻ sự kiện cài đặt, dùng thử và mua gói với Google, Meta và TikTok để đo lường quảng cáo. Lựa chọn này không ảnh hưởng đến việc sử dụng app và có thể đổi trong Hồ sơ.';

  @override
  String get adsMeasurementAllow => 'Cho phép đo lường';

  @override
  String get adsMeasurementDecline => 'Không cho phép';
}
