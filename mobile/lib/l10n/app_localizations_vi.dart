// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Lifelight';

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
  String get homeTransitOverviewTitle => 'Tổng quan vận trình';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet ở $position';
  }

  @override
  String get homeTransitReadingSignChange => 'Bước vào cung mới';

  @override
  String get homeTransitReadingNakshatraChange => 'Bước vào nakshatra mới';

  @override
  String get homeTransitReadingPadaChange => 'Chuyển sang pada mới';

  @override
  String get homeTransitReadingRetrograde => 'Bắt đầu nghịch hành';

  @override
  String get homeTransitReadingDirect => 'Trở lại thuận hành';

  @override
  String get homeTransitReadingUnknown => 'Đang vận hành';

  @override
  String homeTransitReadingWesternSignChange(String sign) {
    return 'Bước vào $sign';
  }

  @override
  String homeTransitReadingWesternWithinSign(String sign) {
    return 'Đang đi qua $sign';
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
    return 'Đã ghi nhận thay đổi vận trình của $planet trong $sign.';
  }

  @override
  String transitDetailEventReadingUnknown(String planet, String sign) {
    return 'Đã ghi nhận thay đổi vận trình của $planet trong $sign; loại sự kiện này chưa được nhận diện.';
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
  ) {
    return '$planet đã đi từ $fromNakshatra sang $toNakshatra trong $sign. Vẫn là cung này, nhưng điểm nhấn đã khác đi; bạn có thể từ từ để ý xem điều gì chạm tới mình.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
  ) {
    return '$planet đang ở $toNakshatra trong $sign. Nếu điều này khiến bạn chú ý, cứ xem nó gợi cho mình suy nghĩ gì.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra do $ruler chủ quản; bạn có thể giữ chi tiết ấy trong đầu khi đọc sự chuyển dịch này.';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet cũng đã tới Pada $pada của $toNakshatra, một bước nhỏ hơn trong lần chuyển dịch này.';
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
  ) {
    return '$planet đã chuyển từ Pada $fromPada sang Pada $toPada của $nakshatra trong $sign. Đây là một bước nhỏ trong cùng nakshatra; bạn có thể để ý xem chi tiết nào đang nổi bật với mình.';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
  ) {
    return '$planet vừa chuyển Pada của $nakshatra trong $sign, vẫn ở trong cùng một nakshatra.';
  }

  @override
  String get transitDetailEventGuidance =>
      'Quan sát điều đang thay đổi trong cách bạn cảm nhận hoặc phản ứng, và xem sự dịch chuyển này như một gợi ý để chiêm nghiệm.';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign chiếu Drishti thứ $house tới $aspected ở $aspectedSign. Bạn có thể để ý điều $aspecting gợi lên đang chạm tới điều $aspected gợi lên ra sao; đây là một hướng chiếu, không phải hai phía hoán đổi cho nhau.';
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
  String get transitDetailFocusSun => 'mục tiêu và cách bạn thể hiện mình';

  @override
  String get transitDetailFocusMoon => 'nhu cầu nghỉ ngơi và cảm giác an yên';

  @override
  String get transitDetailFocusMercury =>
      'giao tiếp và những điều cần cân nhắc';

  @override
  String get transitDetailFocusVenus => 'sự gần gũi và điều bạn coi trọng';

  @override
  String get transitDetailFocusMars => 'năng lượng và cách bạn sử dụng nó';

  @override
  String get transitDetailFocusJupiter => 'sự tò mò và cơ hội học hỏi';

  @override
  String get transitDetailFocusSaturn => 'trách nhiệm và ranh giới của bạn';

  @override
  String get transitDetailFocusRahu => 'điều đang thu hút bạn';

  @override
  String get transitDetailFocusKetu => 'điều bạn muốn buông bớt';

  @override
  String get transitDetailFocusUranus => 'thay đổi và nhu cầu tự chủ';

  @override
  String get transitDetailFocusNeptune => 'ước mơ và những điều chưa rõ';

  @override
  String get transitDetailFocusPluto => 'kiểm soát và thay đổi';

  @override
  String get transitDetailFocusUnknown => 'những nhịp sinh hoạt quen thuộc';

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
    return 'Khi $planet đi qua $sign, bạn có thể để ý $focus trong những lựa chọn thường ngày. Cứ cho mình thời gian xem điều gì đang khác đi.';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet đã đi vào $sign. Có thể bạn sẽ nhìn $focus theo một cách khác trước. Còn điều đó có ý nghĩa gì với bạn thì cần nhìn vào hoàn cảnh của chính mình.';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet bắt đầu chuyển động nghịch hành biểu kiến trong $sign. Với $focus, lúc này có thể phù hợp để xem lại điều còn dang dở thay vì vội quyết.';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet bắt đầu nghịch hành trong $sign. Nếu $focus đang làm bạn bận tâm, cứ dành thêm thời gian nhìn lại trước khi quyết định.';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet lại chuyển động thuận hành biểu kiến trong $sign. Nếu $focus từng khiến bạn phân vân, thử nhìn xem điều gì đã rõ ràng hơn.';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet lại thuận hành trong $sign. Nếu đã có thời gian nghĩ về $focus, bạn có thể xem lúc này mình muốn làm gì tiếp theo.';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet vẫn đang đi qua $sign. Nếu $focus đang là điều bạn nghĩ tới, thử để ý xem điều gì vẫn như cũ và điều gì đã khác đi một chút.';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'Có điều gì bạn muốn nhìn lại kỹ hơn, thay vì vội đi tiếp?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'Bạn đã sẵn sàng tiếp tục cuộc trò chuyện hoặc việc từng bỏ dở chưa?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'Thử nhận ra điều vẫn ổn định giữa những thay đổi nhỏ.';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'Để ý sự thay đổi tinh tế, nhưng đừng coi đó là lời dự báo dành riêng cho bạn.';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'Chi tiết nhỏ nào đang đáng để bạn lưu tâm?';

  @override
  String get transitDetailEventGuidanceUnknown =>
      'Nếu điều này khiến bạn chú ý, hãy bắt đầu từ những gì mình thật sự quan sát được.';

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return 'Khi $aspecting ở $aspectingSign hướng về $aspected ở $aspectedSign, bạn có thể muốn mở rộng góc nhìn và tìm ý nghĩa trong những điều mình đang cảm thấy. Hãy cho cảm xúc ấy thêm chút bao dung.';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign chiếu Drishti thứ 9 tới $aspected ở $aspectedSign. Mong muốn nhìn xa hơn có thể chạm vào điều bạn đang cảm thấy; cứ cho cả hai một chút không gian trước khi tự rút ra ý nghĩa.';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'Bạn có thể để ý $castingFocus đang gặp $receivingFocus ở đâu trong đời sống của mình.';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'Nếu có cảm xúc nào đang khiến bạn bận lòng, thử mở rộng góc nhìn trước khi phản ứng với chính mình hoặc người khác.';

  @override
  String get transitDetailAspectMethodNote =>
      'Tên góc chiếu phương Tây ở đây được quy đổi từ Drishti, không tính trực tiếp theo kinh độ hành tinh. Hai hệ dùng cách tính khác nhau.';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign cùng gợi lên một mối bận tâm. Hai điều ấy có thể gần nhau hơn bạn nghĩ, dù bạn chưa cần quyết định sẽ làm gì với chúng.';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign mở ra dịp để bạn thử đặt hai điều mình quan tâm cạnh nhau. Biết đâu cách kết hợp đơn giản lại phù hợp hơn bạn nghĩ.';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign gợi ra hai nhu cầu có thể chưa dễ đi cùng nhau. Nếu thấy vướng, bạn không cần giải quyết ngay; thử gọi tên từng phía trước đã.';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign có thể gợi ra cảm giác hai điều đang hỗ trợ nhau. Nếu thấy mọi thứ dễ thở hơn một chút, bạn có thể đón nhận mà không cần vội biến nó thành kế hoạch lớn.';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign có thể khiến bạn thấy mình đang đứng giữa hai điều đều quan trọng. Cứ nghe cả hai phía trước khi quyết định điều gì cần ưu tiên.';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign và $aspected ở $aspectedSign gợi ra hai nhịp không hẳn khớp nhau. Thay vì ép chúng đi cùng tốc độ, bạn có thể thử chỉnh một việc nhỏ trước.';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting đang ở $aspectingSign, còn $aspected ở $aspectedSign. Bạn có thể nhìn xem hai mối bận tâm này đi cùng nhau thế nào, không cần vội gọi tên sự kết hợp ấy.';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'Khi $aspecting hướng về $aspected, bạn đang để tâm đến điều gì nhiều hơn?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'Giữa điều $aspecting và $aspected gợi nhắc, bạn muốn dành thêm chỗ cho điều gì hôm nay?';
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
  String homeTransitAspectWesternConjunction(
    String aspecting,
    String aspected,
  ) {
    return '$aspecting trùng tụ $aspected';
  }

  @override
  String homeTransitAspectWesternSextile(String aspecting, String aspected) {
    return '$aspecting lục hợp $aspected';
  }

  @override
  String homeTransitAspectWesternSquare(String aspecting, String aspected) {
    return '$aspecting vuông góc $aspected';
  }

  @override
  String homeTransitAspectWesternTrine(String aspecting, String aspected) {
    return '$aspecting tam hợp $aspected';
  }

  @override
  String homeTransitAspectWesternOpposition(String aspecting, String aspected) {
    return '$aspecting đối đỉnh $aspected';
  }

  @override
  String homeTransitAspectWesternQuincunx(String aspecting, String aspected) {
    return '$aspecting quincunx $aspected';
  }

  @override
  String homeTransitAspectWesternUnknown(String aspecting, String aspected) {
    return '$aspecting chiếu $aspected';
  }

  @override
  String homeTransitAspectWesternSubtitle(
    String aspectingSign,
    String aspectedSign,
  ) {
    return '$aspectingSign ↔ $aspectedSign';
  }

  @override
  String homeTransitAspectWesternPeak(String time) {
    return 'Mạnh nhất lúc $time';
  }

  @override
  String homeTransitAspectVedicTitle(
    String aspecting,
    String ordinal,
    String aspected,
  ) {
    return '$aspecting chiếu $aspected theo góc chiếu thứ $ordinal';
  }

  @override
  String homeTransitAspectVedicSubtitle(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ở $aspectingSign · $aspected ở $aspectedSign';
  }

  @override
  String homeTransitAspectVedicExact(String time) {
    return 'Chính xác lúc $time';
  }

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
  String get overview => 'Tổng quan';

  @override
  String get bottomNavHome => 'Trang chủ';

  @override
  String get bottomNavAsk => 'Hỏi';

  @override
  String get bottomNavJournal => 'Nhật ký';

  @override
  String get bottomNavSynastry => 'Synastry';

  @override
  String get bottomNavProfile => 'Hồ sơ';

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
      'Nhà chiêm tinh riêng của bạn, luôn sẵn sàng qua những lá thư viết tay thiêng liêng. Hỏi về định mệnh, tình yêu hoặc mục đích sống.';

  @override
  String get onboardingSlide2Title => 'Khám phá định mệnh';

  @override
  String get onboardingSlide2Description =>
      'Ứng dụng chiêm tinh cá nhân dẫn lối bạn trên hành trình khám phá bản thân và thấu hiểu số phận.';

  @override
  String get onboardingSlide3Title => 'Những lá thư thiêng liêng';

  @override
  String get onboardingSlide3Description =>
      'Nhận những lá thư viết tay thiêng liêng từ nhà chiêm tinh, giải đáp câu hỏi về tình yêu, sự nghiệp và mục đích sống.';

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
  String get onboardingSexualOrientation => 'Xu hướng tính dục *';

  @override
  String get onboardingOrientationHeterosexuality => 'Dị tính';

  @override
  String get onboardingOrientationHomosexuality => 'Đồng tính';

  @override
  String get onboardingOrientationBisexuality => 'Song tính';

  @override
  String get onboardingOrientationQueer => 'Queer';

  @override
  String get onboardingOrientationOther => 'Khác';

  @override
  String get onboardingOrientationAsexuality => 'Vô tính';

  @override
  String get onboardingOrientationPreferNotToSay => 'Không muốn nêu';

  @override
  String get onboardingContinue => 'Tiếp tục';

  @override
  String get onboardingCompleteFailed =>
      'Không thể hoàn tất hồ sơ của bạn. Vui lòng kiểm tra kết nối và thử lại.';

  @override
  String get onboardingConsentTitle => 'Trước khi bắt đầu';

  @override
  String get onboardingConsentCardTitle => 'Trí tuệ và hướng dẫn Vệ Đà';

  @override
  String get onboardingConsentDescription =>
      'Lifelight cung cấp các phép tính và luận giải chiêm tinh dựa trên hệ Tropical.\n\nNhững phép tính này chỉ nhằm mục đích tự suy ngẫm và khám phá bản thân. Chiêm tinh mang đến góc nhìn vũ trụ, không thay thế cho tư vấn y tế, pháp lý hoặc lời khuyên tài chính tuyệt đối.';

  @override
  String get onboardingConsentAcknowledgement =>
      'Tôi đồng ý với các phép tính và hiểu các điều khoản của hoạt động hướng dẫn tâm linh cá nhân.';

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
      'Tính chính xác cung Mọc, các Nakshatra và mở khóa toàn bộ bảng điều khiển Life Map tương tác.';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'Không, tôi không biết giờ sinh';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'Chúng tôi sẽ ước tính theo lúc bình minh. Chế độ Nhật ký vũ trụ sẽ được khởi tạo và bạn có thể hiệu chỉnh sau.';

  @override
  String get onboardingBirthTimePickerTitle => 'Bạn sinh lúc mấy giờ?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'BƯỚC 1/2: SÀNG LỌC';

  @override
  String get onboardingBirthTimePickerDescription =>
      'Giờ sinh quyết định cung Mọc (Lagna) — khung cửa qua đó bạn nhìn nhận thực tại. Dữ liệu càng chính xác, luận giải càng chuẩn.';

  @override
  String get onboardingBirthTimePickerUnknownTitle => 'Tôi không biết giờ sinh';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'Kích hoạt chế độ Nhật ký. Sau này bạn có thể nhờ chuyên gia hiệu chỉnh giờ sinh.';

  @override
  String get onboardingInterestsTitle => 'Điều gì thu hút bạn nhất?';

  @override
  String get onboardingInterestsDescription =>
      'Chọn lĩnh vực trong cuộc sống mà bạn muốn soi sáng. Trọng tâm này sẽ dẫn lối cho bài đọc vũ trụ miễn phí đầu tiên của bạn.';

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
  String get onboardingInterestLovePartnership => 'Tình yêu/Đối tác';

  @override
  String get onboardingInterestFamily => 'Gia đình';

  @override
  String get onboardingInterestFengShuiLifestyle => 'Phong thủy/Lifestyle';

  @override
  String get onboardingReadingVoiceTitle => 'Chọn giọng đọc của bạn';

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
      'Theo kinh điển Vệ Đà truyền thống';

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
  String get onboardingReadingLengthBriefDescription =>
      'Bức tranh vũ trụ nhanh';

  @override
  String get onboardingReadingLengthBalancedTitle => 'Cân bằng';

  @override
  String get onboardingReadingLengthBalancedDescription => 'Ngữ cảnh sâu hơn';

  @override
  String get onboardingReadingLengthPracticalCoachTitle =>
      'Người hướng dẫn thực tế';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'Hướng đến hành động & thẳng thắn';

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
  String get proAskPriestDaily => 'Hỏi The Priest 3 lần mỗi ngày';

  @override
  String get proExplorePersonalProfiles => 'Khám phá 5 hồ sơ cá nhân';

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
  String get apiErrorAuthAccountUnavailable =>
      'Tài khoản không còn khả dụng. Vui lòng đăng nhập lại.';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'Tài khoản mạng xã hội này đã được liên kết với một tài khoản khác.';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'Bạn không thể xóa phương thức đăng nhập duy nhất. Hãy thêm một phương thức đăng nhập khác trước.';

  @override
  String get apiErrorNoPurchases => 'Bạn chưa có giao dịch nào.';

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
      'Mở khóa biên niên sử chiêm tinh của bạn';

  @override
  String get journalSecureLedgerTitle => 'Sổ ghi bảo mật';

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
      'Vì lý do bảo mật, quyền truy cập tạm thời bị khóa để bảo vệ hồ sơ vũ trụ của bạn.';

  @override
  String get journalLockedBackHome => 'Về trang chủ';

  @override
  String get journalForgotPin => 'Quên mã PIN?';

  @override
  String get journalResetPinAppBarTitle => 'Đặt lại mã sổ ghi';

  @override
  String get journalResetPinTitle => 'Đặt lại mã PIN của bạn';

  @override
  String get journalResetPinDescription =>
      'Để thiết lập con dấu mới, bạn cần xác thực lại bằng thông tin đăng nhập chính. Thao tác này sẽ ghi đè mã cũ.';

  @override
  String get journalResetPinWarning =>
      'Lưu ý: Mã PIN cũ không thể khôi phục trong bất kỳ trường hợp nào để đảm bảo quyền riêng tư tuyệt đối.';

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
  String get journalListTitle => 'Nhật Ký';

  @override
  String get journalListSubtitle => 'Hộp thư tư vấn Vệ Đà';

  @override
  String get journalTabChronicleList => 'Danh Sách Biên Niên';

  @override
  String get journalTabTimeWheel => 'Bánh Xe Thời Gian';

  @override
  String get journalEmptyTitle => 'Nhật ký của bạn đang chờ.';

  @override
  String get journalEmptyDescription =>
      'Ghi lại suy nghĩ, cảm xúc, giấc mơ hay chiêm nghiệm của bạn. Mỗi mục ghi chép sẽ trở thành một phần hành trình cá nhân của bạn.';

  @override
  String get journalEmptyCta => 'Viết nhật ký đầu tiên';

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
      'Mục này sẽ bị xoá vĩnh viễn khỏi sổ vũ trụ của bạn. Không thể hoàn tác.';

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
  String get journalCancelTitle => 'Huỷ bỏ nhật ký của bạn?';

  @override
  String get journalCancelDescription =>
      'Suy ngẫm của bạn là điều thiêng liêng. Huỷ bỏ sẽ mất nó vĩnh viễn.';

  @override
  String get journalCancelKeepWritingCta => 'Tiếp tục viết';

  @override
  String get journalCancelDiscardCta => 'Huỷ bỏ nhật ký';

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
  String get askLetterListComposeSemantics => 'Hỏi Linh mục';

  @override
  String get conversationListEmptyTitle => 'Hộp thư của bạn đang yên ắng.';

  @override
  String get conversationListEmptyDescription =>
      'Mỗi câu hỏi ý nghĩa đều xứng đáng được suy ngẫm cẩn thận. Hãy gửi câu hỏi đầu tiên và chờ phản hồi từ The Priest.';

  @override
  String get conversationListStartAsking => 'Bắt đầu hỏi';

  @override
  String get conversationComposeDescription =>
      'Hãy chia sẻ điều bạn đang băn khoăn. The Priest sẽ xem biểu đồ của bạn để mang đến góc nhìn và định hướng.';

  @override
  String get conversationComposePlaceholder => 'Nhập câu hỏi...';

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
  String get conversationDetailPriestReadingLabel => 'The Priest đang đọc...';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'Đang xem biểu đồ của bạn để mang đến góc nhìn và định hướng';

  @override
  String get conversationDetailIncomplete => 'Phản hồi chưa hoàn tất';

  @override
  String get conversationDetailGenerationFailed => 'Chưa tạo được câu trả lời.';

  @override
  String get conversationDetailRetryGeneration => 'Hỏi lại';

  @override
  String get conversationDetailConnecting => 'Đang kết nối...';

  @override
  String get conversationDetailReconnecting => 'Đang thử kết nối lại...';

  @override
  String get conversationDetailOffline =>
      'Bạn đang xem tin nhắn đã lưu. Hãy kết nối lại để tải phản hồi mới nhất.';

  @override
  String get conversationDetailStale =>
      'Đang hiển thị tin nhắn đã lưu trong khi làm mới.';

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
  String get settingsReadingVoiceTitle => 'Giọng đọc';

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
      'Hành động này không thể hoàn tác. Bạn sẽ mất vĩnh viễn quyền truy cập vào:';

  @override
  String get deleteAccountJournalData => 'Toàn bộ nhật ký và ghi chú cá nhân';

  @override
  String get deleteAccountAskHistory => 'Toàn bộ lịch sử hỏi đáp chiêm tinh';

  @override
  String get deleteAccountSubscriptionData => 'Dữ liệu gói đăng ký';

  @override
  String get deleteAccountPermanently => 'Xóa tài khoản vĩnh viễn';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get deleteAccountSuccess =>
      'Tài khoản của bạn đã được xóa thành công.';

  @override
  String get logoutSuccess => 'Bạn đã đăng xuất thành công.';

  @override
  String get locationPermissionSettingsTitle => 'Bật quyền vị trí';

  @override
  String get locationPermissionSettingsDescription =>
      'Lifelight chưa được cấp quyền vị trí. Hãy bật trong Cài đặt để nội dung phản ánh đúng nơi bạn đang ở.';

  @override
  String get locationPermissionSettingsOpenAction => 'Mở Cài đặt';

  @override
  String get locationPermissionSettingsDismiss => 'Để sau';

  @override
  String get rectificationScreenTitle => 'Dò lại giờ sinh';

  @override
  String get rectificationIntroParagraph1 =>
      'Giờ sinh chính xác là chìa khóa tối thượng để giải mã lá số tử vi và bản đồ cuộc đời (Life map).';

  @override
  String get rectificationIntroParagraph2 =>
      'AI của chúng tôi sử dụng phương pháp Rectification cổ xưa bằng cách đối chiếu các mốc sự kiện lớn trong quá khứ để tìm ra chính xác thời khắc bạn chào đời.';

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
  String get rectificationScreeningOptionKnownExactly =>
      'Chỉ biết xấp xỉ thời gian';

  @override
  String get rectificationScreeningOptionApproximateWindow =>
      'Chỉ biết khoảng giờ';

  @override
  String get rectificationScreeningOptionUnknown => 'Không biết';

  @override
  String get rectificationScreeningNoteAdd => 'Thêm ghi chú';

  @override
  String get rectificationScreeningNoteHide => 'Ẩn ghi chú';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'Vd: Mẹ kể là sinh lúc chuẩn bị ăn cơm trưa, tầm khoảng 11h đến 1h chiều.';

  @override
  String get rectificationScreeningTimeEstimateTitle =>
      'Bạn sinh vào buổi nào?';

  @override
  String get rectificationPeriodDawn => 'Bình minh';

  @override
  String get rectificationPeriodMorning => 'Sáng';

  @override
  String get rectificationPeriodNoon => 'Trưa';

  @override
  String get rectificationPeriodAfternoon => 'Chiều';

  @override
  String get rectificationPeriodEvening => 'Tối';

  @override
  String get rectificationPeriodLateNight => 'Đêm khuya';

  @override
  String get rectificationScreeningContinueButton => 'Tiếp tục';

  @override
  String get rectificationQaStepLabel => 'BƯỚC 2/2: THÔNG TIN';

  @override
  String rectificationQaScreeningSummaryKnownTime(
    String caseLabel,
    String time,
  ) {
    return '$caseLabel · $time';
  }

  @override
  String rectificationQaScreeningSummaryPeriod(
    String caseLabel,
    String periodLabel,
  ) {
    return '$caseLabel · $periodLabel';
  }

  @override
  String get rectificationQaPriestName => 'The Priest';

  @override
  String get rectificationQaPriestSubtitle =>
      'Đang phân tích bản đồ sao của bạn';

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
      'Bạn có thể đổi phương án đã chọn trong vòng 2 ngày. Sau 2 ngày, lá số sẽ được cố định và cần rectify lại từ đầu để tinh chỉnh mới.';

  @override
  String get rectificationApplySheetWarningHighlight => '2 ngày';

  @override
  String get rectificationApplySheetConfirmButton => 'Xác nhận áp dụng';

  @override
  String get rectificationApplySheetBackButton => 'Quay lại';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 Life map đã mở khóa! Bạn còn 2 ngày để đổi phương án miễn phí.';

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
  String get rectificationSwapRectifyAgainLink => 'Rectify lại';

  @override
  String get currentSubscriptionTitle => 'Gói của bạn';

  @override
  String get currentSubscriptionSubtitle =>
      'Chọn nguyên mẫu dẫn dắt cách luận giải vũ trụ của bạn';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro hàng tháng';

  @override
  String get currentSubscriptionPlanYearly => 'Pro hàng năm';

  @override
  String get currentSubscriptionStatusActive => 'ĐANG DÙNG';

  @override
  String get currentSubscriptionStatusGracePeriod => 'GIA HẠN TẠM';

  @override
  String get currentSubscriptionStatusBillingRetry => 'ĐANG THỬ LẠI';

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
      'Người dẫn đường vũ trụ của bạn đã mở khoá hoàn toàn. Cảm ơn bạn đã đồng hành cùng hành trình chiêm tinh.';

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
      'Ưu tiên hỗ trợ và dẫn dắt từ Astrologer';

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
      'Bạn đã có gói Pro trên một thiết bị hay lần cài đặt trước? Nhấn nút bên dưới để xác minh lại các giao dịch mua bằng tài khoản App Store của bạn.';

  @override
  String get synastryWindowOneYear => '1 năm tới';

  @override
  String get synastryWindowThreeYears => '3 năm quá khứ và 3 năm tới';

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
      'So sánh hai bản đồ sao theo nguyên tắc Kundli Milan để thấy sự hòa hợp thiên thể của bạn.';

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
      'Các liệu pháp chiêm tinh được niêm phong bởi The Priest';

  @override
  String get synastryHistoryTitle => 'Người đã xem tương hợp';

  @override
  String synastryProfileCapFree(int count) {
    return 'Bạn đã đạt giới hạn $count người của gói Free. Nâng cấp để thêm người mới.';
  }

  @override
  String synastryProfileCapPro(int count) {
    return 'Bạn đã đạt giới hạn $count người của gói Pro.';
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
      'The Priest đang đọc hai bản đồ sao. Bạn sẽ nhận thông báo khi hoàn tất.';

  @override
  String get welcomeToPro => 'Chào mừng bạn đến với Lifelight Pro';

  @override
  String get synastryLockedLeadIn =>
      'Phần còn lại của lá thư vẫn đang niêm phong';

  @override
  String get synastryLockedMockFiller =>
      'Sự chuyển động của các hành tinh xa xôi tiếp tục thay đổi theo những khuôn mẫu mà các bản đồ sao cổ xưa đã miêu tả một cách chung chung. Những chuyển động này thường được liên kết với các chủ đề về sự phát triển, thời điểm và sự kết nối giữa hai người. Người xem thường dùng đoạn văn này để suy ngẫm về những nhịp điệu rộng lớn hơn đang định hình một mối quan hệ.';

  @override
  String get synastryLockedUnlockButton => 'Mở toàn bộ lá thư';

  @override
  String get synastryLockedProSupportingLine =>
      'Nâng cấp Pro để đọc trọn luận giải tương hợp';
}
