// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'หน้าแรก';

  @override
  String get homeViewPaywall => 'ดูแพ็กเกจสมาชิก';

  @override
  String homeGreeting(String name) {
    return 'สวัสดี $name!';
  }

  @override
  String get homeGreetingFallback => 'สวัสดี!';

  @override
  String get homeUpcomingPlay => 'เล่น';

  @override
  String get homeUpcomingTitle => 'เหตุการณ์ที่กำลังจะมาถึง';

  @override
  String get homeChatWithPriest => 'คุยกับThe Priest';

  @override
  String get homeUpcomingTransitsEmpty =>
      'ไม่มีดาวจรสำคัญในช่วง 3 เดือนข้างหน้า';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'โหลดดาวจรที่กำลังจะมาถึงไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get homeTransitOrbitLabel => 'เส้นเวลาดาวจร';

  @override
  String get homeTransitOrbitToday => 'ขณะนี้';

  @override
  String get homeTransitOrbitTimingPast => 'ที่ผ่านมา';

  @override
  String get homeTransitOrbitTimingOngoing => 'กำลังเกิดขึ้น';

  @override
  String get homeTransitOrbitTimingFuture => 'ที่กำลังจะมาถึง';

  @override
  String get homeTransitOrbitViewDetail => 'ดูรายละเอียด';

  @override
  String get homeTransitOrbitAsk => 'ถามเกี่ยวกับดาวจรนี้';

  @override
  String homeTransitHouseLabel(int house) {
    return 'เรือนที่ $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'เริ่มเข้า';

  @override
  String get homeTransitMilestoneExact => 'ตรงองศา';

  @override
  String get homeTransitMilestoneExit => 'ออก';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'ดวงเวท',
      'other': 'ดวงโหราศาสตร์นิรายนะ',
    });
    return 'ความเชื่อมโยงในดวง · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'มุมสัมพันธ์',
      'ingress': 'เหตุการณ์',
      'event': 'เหตุการณ์',
      'other': '$source',
    });
    return '$planet ใน$sign เชื่อมโยงกับเรือนที่ $house ผ่าน$_temp0';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'มหาทศา',
      'antar': 'อันตรทศา',
      'praty': 'ปรัตยันตรทศา',
      'other': 'ช่วงเวลา',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'ช่วงหลัก',
      'antar': 'ช่วงย่อย',
      'praty': 'ช่วงย่อยระดับเล็ก',
      'other': 'ช่วงเวลา',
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
      other: 'เป็นเจ้าเรือนที่ $houses',
      one: 'เป็นเจ้าเรือนที่ $houses',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'ตำแหน่งในดวงกำเนิด: เรือนที่ $house';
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
      'direct': 'โดยตรง',
      'indirect': 'โดยอ้อม',
      'other': 'ในดวง',
    });
    return 'เชื่อมโยง$_temp0ผ่าน$lord ($tier) ขณะที่$planet จรผ่าน$sign เรือนที่ $house';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'เรือนที่ $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'ช่วงเวลา';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle => 'ทำไมจึงสำคัญกับคุณ';

  @override
  String get copy => 'คัดลอก';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีอิทธิพลในอีก $count วัน',
      one: 'มีอิทธิพลในอีก 1 วัน',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return 'มีอิทธิพลเวลา $time';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'ถามThe Priest';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$planet ใน$position';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet ย้ายจาก$fromSign เข้า$toSign';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet ย้ายเข้า$toSign';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet เริ่มโคจรถอยหลังใน$sign';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet กลับมาโคจรเดินหน้าใน$sign';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet อยู่ใน$sign และกำลังเข้าสู่ระยะใหม่ของการจร';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return 'ขณะนี้$planet อยู่ใน$sign ทำให้เรื่อง$focus แสดงออกตามลักษณะของราศีนี้';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet ย้ายจาก$fromPosition ไปยัง$toPosition ทำให้บริบทของการจรเปลี่ยนไป';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return 'ขณะนี้$planet จรผ่าน$nakshatra ตำแหน่งนี้เพิ่มแง่มุมให้กับการแสดงออกของเรื่อง$focus';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$ruler เป็นดาวเจ้านักษัตรของ$nakshatra อิทธิพลของ$ruler จึงมีส่วนต่อการจรของ$planet ด้วย';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet อยู่ในบาทที่ $division ของ$nakshatra ซึ่งช่วยระบุลักษณะอิทธิพลภายในนักษัตรนี้ให้ละเอียดขึ้น';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet ย้ายจากนักษัตร$fromNakshatra ไปยัง$toNakshatra';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet ย้ายเข้านักษัตร$toNakshatra';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet ย้ายจาก$fromNakshatra ไปยัง$toNakshatra ใน$sign แม้ยังอยู่ในราศีเดิม แต่เรื่อง$focus เริ่มแสดงออกตามลักษณะของ$toNakshatra';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return 'ขณะนี้$planet อยู่ใน$toNakshatra ภายใน$sign เรื่อง$focus จึงแสดงออกตามลักษณะของนักษัตรนี้';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$ruler เป็นดาวเจ้านักษัตรของ$toNakshatra อิทธิพลของ$ruler จึงมีส่วนต่อการแสดงออกของดาวจรนี้ด้วย';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return 'ขณะนี้$planet อยู่ในบาทที่ $pada ของ$toNakshatra ซึ่งช่วยระบุลักษณะอิทธิพลของนักษัตรนี้ให้ละเอียดขึ้น';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ย้ายจากบาทที่ $fromPada ไปยังบาทที่ $toPada ของ$nakshatra';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ย้ายเข้าบาทที่ $toPada ของ$nakshatra';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet ย้ายบาทภายใน$nakshatra';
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
    return '$planet ย้ายจากบาทที่ $fromPada ไปยังบาทที่ $toPada ของ$nakshatra ใน$sign เป็นการเปลี่ยนแปลงเล็ก ๆ ภายในนักษัตรเดิม ที่ส่งผลต่อการแสดงออกของเรื่อง$focus';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return 'ขณะนี้$planet อยู่ในบาทใหม่ของ$nakshatra ใน$sign ตำแหน่งนี้ช่วยระบุการแสดงออกของเรื่อง$focus ให้ละเอียดขึ้น โดยยังไม่เปลี่ยนนักษัตร';
  }

  @override
  String get transitDetailEventGuidance =>
      'ใช้การเปลี่ยนแปลงนี้เป็นจุดทบทวนเรื่องที่ดาวดวงนี้กำลังเน้นให้คุณเห็น';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign ส่งทฤษฏีที่ $house ไปยัง$aspected ใน$aspectedSign ทำให้เรื่องของ$aspecting สัมพันธ์โดยตรงกับเรื่องของ$aspected';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'มีอิทธิพลในอีก $count ชม.';
  }

  @override
  String get transitDetailClose => 'ปิดรายละเอียดดาวจร';

  @override
  String get transitDetailWesternNorthNode => 'จุดราหู';

  @override
  String get transitDetailWesternSouthNode => 'จุดเกตุ';

  @override
  String get transitDetailFocusSun => 'เป้าหมาย พลังชีวิต และการแสดงตัวตน';

  @override
  String get transitDetailFocusMoon => 'อารมณ์ ความมั่นคง และวิธีตอบสนองของคุณ';

  @override
  String get transitDetailFocusMercury =>
      'ความคิด การสื่อสาร และวิธีประมวลข้อมูล';

  @override
  String get transitDetailFocusVenus =>
      'ความสัมพันธ์ ความกลมกลืน และสิ่งที่คุณให้คุณค่า';

  @override
  String get transitDetailFocusMars =>
      'แรงผลักดัน การลงมือทำ และวิธีใช้พลังของคุณ';

  @override
  String get transitDetailFocusJupiter =>
      'การเติบโต ความเชื่อ และการค้นหาความหมาย';

  @override
  String get transitDetailFocusSaturn =>
      'ความรับผิดชอบ ข้อจำกัด และสิ่งที่ต้องค่อย ๆ สร้างอย่างใส่ใจ';

  @override
  String get transitDetailFocusRahu =>
      'ความทะเยอทะยาน ความสนใจ และประสบการณ์ที่ดึงดูดคุณ';

  @override
  String get transitDetailFocusKetu =>
      'การปล่อยวาง การคลายความยึดติด และสิ่งที่คุ้นเคย';

  @override
  String get transitDetailFocusUranus =>
      'ความเปลี่ยนแปลง อิสรภาพ และความต้องการลองวิธีใหม่';

  @override
  String get transitDetailFocusNeptune =>
      'สัญชาตญาณ อุดมคติ และสิ่งที่ยังไม่ชัดเจน';

  @override
  String get transitDetailFocusPluto =>
      'การเปลี่ยนผ่าน อำนาจ และการเปลี่ยนแปลงเชิงลึก';

  @override
  String get transitDetailFocusUnknown => 'เรื่องที่ดาวดวงนี้กำลังเน้นให้เห็น';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet ยังคงจรผ่าน$sign';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ย้ายเข้า$sign ทำให้เรื่อง$focus อยู่ในบริบทใหม่';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ย้ายเข้า$sign เปิดบริบทใหม่ให้กับเรื่อง$focus';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet เริ่มโคจรถอยหลังใน$sign ชวนให้กลับมาทบทวนเรื่อง$focus อย่างใกล้ชิด';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet เริ่มโคจรถอยหลังใน$sign ทำให้เรื่อง$focus กลับมาเป็นจุดสนใจที่ควรทบทวนให้ละเอียด';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet กลับมาโคจรเดินหน้าใน$sign เป็นจุดเริ่มต้นของระยะใหม่ในเรื่อง$focus';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet กลับมาโคจรเดินหน้าใน$sign พาเรื่อง$focus เข้าสู่ระยะใหม่';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ยังคงจรผ่าน$sign เรื่อง$focus ยังอยู่ในบริบทของราศีเดิม แต่จุดเน้นของการจรเริ่มเปลี่ยนไป';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'มีอะไรในเรื่องนี้ที่ควรกลับมาทบทวนให้ละเอียดขึ้นในตอนนี้บ้าง?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'มีอะไรในเรื่องนี้ที่รู้สึกว่าพร้อมเดินหน้าต่อแล้วบ้าง?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'คุณสังเกตเห็นการเปลี่ยนแปลงเล็ก ๆ ภายในเรื่องเดิมบ้างไหม?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'ลองสังเกตว่าจุดเน้นเปลี่ยนไปอย่างไรเมื่อดาวย้ายเข้านักษัตรใหม่';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'รายละเอียดเล็ก ๆ ข้อไหนในเรื่องนี้ที่ควรใส่ใจเพิ่มอีกนิด?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'ลองสังเกตว่าเรื่อง$focus อาจแสดงออกต่างไปอย่างไรในช่วงนี้';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign เชื่อมโยงกับ$aspected ใน$aspectedSign เรื่องการเติบโต ความเชื่อ และความหมายของ$aspecting มาพบกับอารมณ์และการตอบสนองภายในที่$aspected เป็นตัวแทน';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign ส่งทฤษฏีที่เก้าไปยัง$aspected ใน$aspectedSign เรื่องการเติบโต ความเชื่อ และความหมายของ$aspecting จึงส่งอิทธิพลต่ออารมณ์และการตอบสนองภายในที่$aspected เป็นตัวแทน';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return 'เรื่อง$castingFocus กำลังมีปฏิสัมพันธ์กับเรื่อง$receivingFocus';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'มุมมองที่กว้างขึ้นอาจช่วยให้คุณเข้าใจความรู้สึกตอนนี้ชัดขึ้นไหม?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign กำลังรวมอิทธิพลเข้าด้วยกัน ความเชื่อมโยงนี้ทำให้เรื่องของดาวทั้งสองเด่นขึ้นพร้อมกัน';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign มีมุมสัมพันธ์ที่เกื้อหนุนกัน เรื่องของดาวทั้งสองจึงมีแนวโน้มร่วมมือกันและเปิดทางให้เกิดความคืบหน้าที่สร้างสรรค์';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign มีมุมสัมพันธ์ที่ตึงเครียด ความแตกต่างของเรื่องที่ดาวทั้งสองเป็นตัวแทนจะชัดขึ้น และอาจต้องอาศัยการลงมือจัดการมากขึ้น';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign มีมุมสัมพันธ์ที่กลมกลืน เรื่องของดาวทั้งสองจึงมีแนวโน้มเกื้อหนุนกันอย่างเป็นธรรมชาติ';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign วางอิทธิพลไว้คนละด้าน ความเชื่อมโยงนี้เน้นให้มองทั้งสองด้านอย่างชัดเจนและหาสมดุลระหว่างกัน';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign และ$aspected ใน$aspectedSign มีมุมสัมพันธ์ที่เข้ากันได้ไม่ง่าย เรื่องของดาวทั้งสองอาจต้องปรับเข้าหากันจึงจะทำงานร่วมกันได้ดีขึ้น';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspecting ใน$aspectingSign เชื่อมโยงกับ$aspected ใน$aspectedSign ทำให้เรื่องของดาวทั้งสองเป็นจุดสนใจพร้อมกัน';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'เมื่ออิทธิพลของ$aspecting ส่งถึง$aspected เรื่องไหนรู้สึกเด่นที่สุดในตอนนี้?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'เมื่อเรื่องของ$aspecting และ$aspected เด่นขึ้นพร้อมกัน อะไรที่ควรได้รับความใส่ใจจากคุณมากขึ้น?';
  }

  @override
  String get transitDetailReadingLabel => 'ความหมายของดาวจรนี้';

  @override
  String get transitDetailGuidanceLabel => 'ข้อแนะนำเล็ก ๆ';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'มีอิทธิพลในอีก $count นาที';
  }

  @override
  String get homeTransitTimingEnded => 'เพิ่งสิ้นสุด';

  @override
  String get astrologyPlanetSun => 'อาทิตย์';

  @override
  String get astrologyPlanetMoon => 'จันทร์';

  @override
  String get astrologyPlanetMercury => 'พุธ';

  @override
  String get astrologyPlanetVenus => 'ศุกร์';

  @override
  String get astrologyPlanetMars => 'อังคาร';

  @override
  String get astrologyPlanetJupiter => 'พฤหัสบดี';

  @override
  String get astrologyPlanetSaturn => 'เสาร์';

  @override
  String get astrologyPlanetRahu => 'ราหู';

  @override
  String get astrologyPlanetKetu => 'เกตุ';

  @override
  String get astrologyPlanetUranus => 'ยูเรนัส';

  @override
  String get astrologyPlanetNeptune => 'เนปจูน';

  @override
  String get astrologyPlanetPluto => 'พลูโต';

  @override
  String get astrologyPlanetUnknown => 'วัตถุท้องฟ้า';

  @override
  String get vedicZodiacSignMesha => 'เมษ';

  @override
  String get vedicZodiacSignVrishabha => 'พฤษภ';

  @override
  String get vedicZodiacSignMithuna => 'เมถุน';

  @override
  String get vedicZodiacSignKarka => 'กรกฎ';

  @override
  String get vedicZodiacSignSimha => 'สิงห์';

  @override
  String get vedicZodiacSignKanya => 'กันย์';

  @override
  String get vedicZodiacSignTula => 'ตุล';

  @override
  String get vedicZodiacSignVrishchika => 'พิจิก';

  @override
  String get vedicZodiacSignDhanu => 'ธนู';

  @override
  String get vedicZodiacSignMakara => 'มกร';

  @override
  String get vedicZodiacSignKumbha => 'กุมภ์';

  @override
  String get vedicZodiacSignMeena => 'มีน';

  @override
  String get vedicZodiacSignUnknown => 'ราศีของดาว';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (ความเข้มข้น & การเปลี่ยนแปลง)';

  @override
  String get zodiacSignAries => 'เมษ';

  @override
  String get zodiacSignTaurus => 'พฤษภ';

  @override
  String get zodiacSignGemini => 'เมถุน';

  @override
  String get zodiacSignCancer => 'กรกฎ';

  @override
  String get zodiacSignLeo => 'สิงห์';

  @override
  String get zodiacSignVirgo => 'กันย์';

  @override
  String get zodiacSignLibra => 'ตุล';

  @override
  String get zodiacSignScorpio => 'พิจิก';

  @override
  String get zodiacSignSagittarius => 'ธนู';

  @override
  String get zodiacSignCapricorn => 'มกร';

  @override
  String get zodiacSignAquarius => 'กุมภ์';

  @override
  String get zodiacSignPisces => 'มีน';

  @override
  String get zodiacSignUnknown => 'ราศีของดาว';

  @override
  String get homeRectificationCtaTitle => 'ปรับเวลาเกิด';

  @override
  String get homeRectificationCtaSubtitle => 'อัปเดตเวลาเกิดของคุณ';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'ใช้สิทธิ์ปรับเวลาเกิดของเดือนนี้ครบแล้ว';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'คุณใช้สิทธิ์ปรับเวลาเกิดของเดือนนี้แล้ว ปรับเวลาเกิดได้อีกครั้งวันที่ $date เวลา $time';
  }

  @override
  String get notificationScreenTitle => 'คำตอบในซองจดหมาย';

  @override
  String get notificationScreenEmpty => 'ยังไม่มีคำตอบในซองจดหมาย';

  @override
  String get notificationNew => 'ใหม่';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count นาที';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count ชม.';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count วัน';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count สัปดาห์';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count เดือน';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count ปี';
  }

  @override
  String get notificationDetailBannerLabel => 'รายละเอียดการแจ้งเตือน';

  @override
  String get notificationDetailClose => 'ปิด';

  @override
  String routeNotFound(String route) {
    return 'ไม่พบ: $route';
  }

  @override
  String get lifeMap => 'แผนที่ชีวิต';

  @override
  String lifeMapHouseNumber(int number) {
    return 'เรือนที่ $number';
  }

  @override
  String get chartLifeCyclesTitle => 'วัฏจักรชีวิต';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'มหาทศา',
      'antar': 'อันตรทศา',
      'other': 'ปรัตยันตรทศา',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'ช่วงหลัก',
      'antar': 'ช่วงย่อย',
      'other': 'ช่วงย่อยระดับเล็ก',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable => 'ยังไม่มีข้อมูลวัฏจักรชีวิต';

  @override
  String get chartCycleLevelUnavailable => 'ยังไม่มีข้อมูลวัฏจักรระดับนี้';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return 'เหลือ $duration';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return 'เริ่มในอีก $duration';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ปี',
      one: '1 ปี',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เดือน',
      one: '1 เดือน',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
      one: '1 วัน',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'ถามThe Priest';

  @override
  String get chartCycleAskPriestDescription =>
      'ถามเกี่ยวกับวัฏจักรชีวิตนี้และรับคำแนะนำจากThe Priest';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'มหาทศา',
      'antar': 'อันตรทศา',
      'other': 'ปรัตยันตรทศา',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'ช่วงหลัก',
      'antar': 'ช่วงย่อย',
      'other': 'ช่วงย่อยระดับเล็ก',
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
    return '$period ในช่วง $dateRange ส่งผลต่อฉันอย่างไร?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$period ในช่วง $dateRange ภายใต้$majorPeriod ส่งผลต่อฉันอย่างไร?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$period ในช่วง $dateRange ภายใต้$subPeriod ใน$majorPeriod ส่งผลต่อฉันอย่างไร?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือ $count วัน',
      one: 'เหลือ 1 วัน',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เริ่มในอีก $count วัน',
      one: 'เริ่มในอีก 1 วัน',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'สิ้นสุดแล้ว';

  @override
  String chartCycleElapsedPercent(int percent) {
    return 'ผ่านไป $percent%';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return 'เหลือ $percent%';
  }

  @override
  String get chartLifeMapHousesTab => '12 เรือน';

  @override
  String get chartLifeMapPlanetsTab => '9 ดาว';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'นักษัตร: $name (บาทที่ $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'กลุ่มดาวจันทรคติ: $name (ส่วนที่ $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty => 'ยังไม่มีข้อมูลตำแหน่งดาว';

  @override
  String get lifeMapChartEmpty => 'ยังไม่มีรายละเอียดดวง';

  @override
  String get lifeMapChartFailure => 'โหลดรายละเอียดดวงของคุณไม่สำเร็จ';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure => 'โหลดคำอธิบายนี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'เรือนที่ 1 ของคุณ',
      '2': 'เรือนที่ 2 ของคุณ',
      '3': 'เรือนที่ 3 ของคุณ',
      '4': 'เรือนที่ 4 ของคุณ',
      '5': 'เรือนที่ 5 ของคุณ',
      '6': 'เรือนที่ 6 ของคุณ',
      '7': 'เรือนที่ 7 ของคุณ',
      '8': 'เรือนที่ 8 ของคุณ',
      '9': 'เรือนที่ 9 ของคุณ',
      '10': 'เรือนที่ 10 ของคุณ',
      '11': 'เรือนที่ 11 ของคุณ',
      '12': 'เรือนที่ 12 ของคุณ',
      'other': 'เรือนของคุณ',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'ราศี';

  @override
  String get houseDetailPlanets => 'ดาวในเรือนนี้';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'ถามเกี่ยวกับ$house ในดวงของคุณและรับคำแนะนำจากThe Priest';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'ตัวตน · รูปลักษณ์ · เส้นทางชีวิต',
      '2': 'คุณค่า · ทรัพยากร · ความมั่นคง',
      '3': 'การสื่อสาร · การเรียนรู้ · การติดต่อ',
      '4': 'รากเหง้า · บ้าน · ความผูกพัน',
      '5': 'ความคิดสร้างสรรค์ · ความรัก · ความสุข',
      '6': 'กิจวัตร · งาน · สุขภาวะ',
      '7': 'คู่สัมพันธ์ · ความร่วมมือ · ข้อผูกพัน',
      '8': 'การเปลี่ยนผ่าน · ความใกล้ชิด · ทรัพยากรร่วม',
      '9': 'ความเชื่อ · การสำรวจ · การศึกษาขั้นสูง',
      '10': 'ทิศทาง · อาชีพ · ความรับผิดชอบ',
      '11': 'มิตรภาพ · ชุมชน · ความใฝ่ฝัน',
      '12': 'โลกภายใน · ความสันโดษ · การปล่อยวาง',
      'other': 'ดวงกำเนิดเฉพาะตัวของคุณ',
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
      'populated': 'ซึ่งมีดาว$planets สถิตอยู่',
      'empty': 'ซึ่งไม่มีดาวสถิตอยู่',
      'other': 'ซึ่งยังไม่มีข้อมูลดาว',
    });
    return '$house ใน$sign $_temp0 กำลังเน้นเรื่องใดในดวงกำเนิดของฉัน?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'ไม่มีดาวสถิตในเรือนนี้';

  @override
  String get houseDetailPlanetsUnavailable => 'ยังไม่มีข้อมูลดาวในเรือนนี้';

  @override
  String get houseDetailUnknownHouse => 'รายละเอียดเรือน';

  @override
  String get houseDetailDirect => 'เดินหน้า';

  @override
  String get houseDetailRetrograde => 'ถอยหลัง';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'ตัวตนและวิธีที่คุณพบกับโลก',
      '2': 'คุณค่าและทรัพยากรที่คุณสร้าง',
      '3': 'การสื่อสารและความสัมพันธ์ในชีวิตประจำวัน',
      '4': 'รากเหง้าและบ้านในใจ',
      '5': 'ความคิดสร้างสรรค์และสิ่งที่ทำให้คุณมีความสุข',
      '6': 'จังหวะชีวิตประจำวันและการดูแลตัวเอง',
      '7': 'คู่สัมพันธ์และสายสัมพันธ์ที่มีความหมาย',
      '8': 'การเปลี่ยนผ่านและสิ่งที่อยู่ลึกลงไป',
      '9': 'ความเชื่อและการเปิดโลกทัศน์',
      '10': 'ทิศทางและบทบาทของคุณในโลก',
      '11': 'ชุมชนและความหวังในอนาคต',
      '12': 'โลกภายในและการปล่อยวาง',
      'other': 'มองดวงกำเนิดของคุณให้ลึกขึ้น',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'เรือนที่หนึ่งเกี่ยวกับตัวตน บุคลิกที่แสดงออก และวิธีเริ่มต้นสิ่งต่าง ๆ ชวนให้สังเกตว่าคุณแสดงตัวตนและเข้าหาประสบการณ์ใหม่อย่างไร',
      '2':
          'เรือนที่สองเกี่ยวกับทรัพยากรส่วนตัว คุณค่า และความรู้สึกมั่นคง เป็นมุมมองให้ทบทวนสิ่งที่คุณสร้าง เก็บรักษา และเห็นว่าคุ้มค่า',
      '3':
          'เรือนที่สามเกี่ยวกับการเรียนรู้ การสื่อสาร และคนใกล้ตัว เน้นวิธีแลกเปลี่ยนความคิดและค้นหาเสียงของตัวเองในชีวิตประจำวัน',
      '4':
          'เรือนที่สี่เกี่ยวกับบ้าน รากเหง้า และพื้นฐานทางอารมณ์ ชวนให้ทบทวนความรู้สึกผูกพันและพื้นที่ส่วนตัวที่คุณรู้สึกได้รับการดูแล',
      '5':
          'เรือนที่ห้าเกี่ยวกับความคิดสร้างสรรค์ ความรักใคร่ และความเพลิดเพลิน เป็นมุมมองต่อวิธีแสดงตัวตน เล่นสนุก และเชื่อมโยงกับสิ่งที่มีความหมาย',
      '6':
          'เรือนที่หกเกี่ยวกับกิจวัตร งาน และการดูแล ชวนให้สังเกตว่านิสัยเล็ก ๆ ช่วยดูแลสุขภาวะและความรับผิดชอบอย่างไร',
      '7':
          'เรือนที่เจ็ดเกี่ยวกับคู่สัมพันธ์ใกล้ชิดและความร่วมมือ เน้นวิธีเข้าหาผู้อื่น ทำข้อตกลง และสร้างสมดุลระหว่างความต้องการที่ต่างกัน',
      '8':
          'เรือนที่แปดเกี่ยวกับการเปลี่ยนแปลงเชิงลึก ทรัพยากรร่วม และสิ่งที่ซ่อนอยู่ เป็นพื้นที่ให้ทบทวนความไว้วางใจ ความใกล้ชิด และการเติบโตผ่านช่วงเปลี่ยนผ่าน',
      '9':
          'เรือนที่เก้าเกี่ยวกับความเชื่อ การศึกษาขั้นสูง และโลกทัศน์ที่กว้างขึ้น ชวนให้พิจารณาว่าประสบการณ์หล่อหลอมมุมมองและความหมายในชีวิตอย่างไร',
      '10':
          'เรือนที่สิบเกี่ยวกับทิศทาง ความรับผิดชอบ และชีวิตในสังคม เป็นมุมมองต่อสิ่งที่คุณมีส่วนสร้างและเส้นทางที่เลือกพัฒนาต่อไป',
      '11':
          'เรือนที่สิบเอ็ดเกี่ยวกับมิตรภาพ ชุมชน และความใฝ่ฝันร่วมกัน ชวนให้ทบทวนผู้คนและความหวังที่เชื่อมคุณกับโลกที่กว้างขึ้น',
      '12':
          'เรือนที่สิบสองเกี่ยวกับความสันโดษ โลกภายใน และการปล่อยวาง เป็นพื้นที่สงบให้ทบทวนการพักผ่อน ความรู้สึกที่ยังค้างคา และรูปแบบที่อยู่ลึกกว่าการรับรู้',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'ราศีนี้เน้นการริเริ่ม ความกล้า และการแสดงออกตรงไปตรงมา เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนวิธีเริ่มต้นและลงมือทำสิ่งสำคัญ',
      'taurus':
          'ราศีนี้เน้นความมั่นคง ความอดทน และคุณค่าที่จับต้องได้ เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนสิ่งที่ช่วยให้คุณรู้สึกมีหลักยึด',
      'gemini':
          'ราศีนี้เน้นความอยากรู้ การแลกเปลี่ยน และการปรับตัว เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนความคิดและบทสนทนาที่คุณสนใจ',
      'cancer':
          'ราศีนี้เน้นการดูแล ความผูกพัน และความทรงจำทางอารมณ์ เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนวิธีสร้างความปลอดภัยและสายสัมพันธ์',
      'leo':
          'ราศีนี้เน้นความคิดสร้างสรรค์ ความอบอุ่น และการแสดงตัวตน เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนสิ่งที่คุณแบ่งปันด้วยความมั่นใจและจริงใจ',
      'virgo':
          'ราศีนี้เน้นการแยกแยะ การดูแลอย่างเป็นรูปธรรม และการปรับปรุง เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนรายละเอียดและนิสัยที่ช่วยสนับสนุนคุณ',
      'libra':
          'ราศีนี้เน้นความสมดุล ความร่วมมือ และความเป็นธรรม เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนวิธีเปิดพื้นที่ให้มุมมองที่ต่างกัน',
      'scorpio':
          'ราศีนี้เน้นความลึกซึ้ง ความไว้วางใจ และการเปลี่ยนผ่าน เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนสิ่งที่คุณพร้อมเข้าใจอย่างตรงไปตรงมามากขึ้น',
      'sagittarius':
          'ราศีนี้เน้นการสำรวจ ความเชื่อ และมุมมองที่กว้างขึ้น เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนสิ่งที่ช่วยให้คุณเติบโตพ้นขอบเขตเดิม',
      'capricorn':
          'ราศีนี้เน้นความรับผิดชอบ โครงสร้าง และการเติบโตอย่างอดทน เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนวิธีสร้างรากฐานที่ยั่งยืนโดยไม่ละเลยความต้องการของตัวเอง',
      'aquarius':
          'ราศีนี้เน้นความเป็นอิสระ ชุมชน และมุมมองใหม่ เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนความเชื่อมโยงระหว่างตัวตนของคุณกับส่วนรวม',
      'pisces':
          'ราศีนี้เน้นจินตนาการ ความละเอียดอ่อน และความเมตตา เมื่ออยู่ในเรือนนี้ จึงชวนให้ทบทวนวิธีรับฟังความรู้สึกเล็ก ๆ พร้อมรักษาขอบเขตที่ดี',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'พลังชีวิต • ตัวตน • เป้าหมาย',
      'moon': 'อารมณ์ • สัญชาตญาณ • การดูแล',
      'mercury': 'ความคิด • การสื่อสาร • การเรียนรู้',
      'venus': 'ความกลมกลืน • ความรัก • คุณค่า',
      'mars': 'แรงผลักดัน • ความกล้า • การลงมือทำ',
      'jupiter': 'การเติบโต • ปัญญา • ความอุดมสมบูรณ์',
      'saturn': 'วินัย • โครงสร้าง • ความรับผิดชอบ',
      'rahu': 'ความปรารถนา • ความทะเยอทะยาน • เส้นทางใหม่',
      'ketu': 'การปล่อยวาง • ความเข้าใจลึกซึ้ง • บทเรียนในอดีต',
      'uranus': 'ความเปลี่ยนแปลง • ความคิดริเริ่ม • การตื่นรู้',
      'neptune': 'จินตนาการ • สัญชาตญาณ • ความฝัน',
      'pluto': 'การเปลี่ยนผ่าน • อำนาจ • การเกิดใหม่',
      'other': 'ดวงกำเนิดเฉพาะตัวของคุณ',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return 'เกี่ยวกับ$planet';
  }

  @override
  String get planetDetailPlacements => 'ตำแหน่งดาวของคุณ';

  @override
  String get planetDetailSign => 'ราศี';

  @override
  String get planetDetailDegree => 'องศา';

  @override
  String get planetDetailHouse => 'เรือน';

  @override
  String get planetDetailNakshatra => 'นักษัตร';

  @override
  String get planetDetailPada => 'บาท';

  @override
  String get planetDetailLunarMansion => 'กลุ่มดาวจันทรคติ';

  @override
  String get planetDetailQuarter => 'ส่วน';

  @override
  String get planetDetailStatus => 'สถานะ';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$planet ใน$sign สถิตใน$house ที่$mansion $quarter ส่งอิทธิพลต่อดวงกำเนิดของฉันอย่างไร?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'สำรวจว่าตำแหน่งของ$planet มีอิทธิพลต่อดวงของคุณอย่างไร และรับคำแนะนำจากThe Priest';
  }

  @override
  String get overview => 'ภาพรวม';

  @override
  String get bottomNavHome => 'หน้าแรก';

  @override
  String get bottomNavAsk => 'ถาม';

  @override
  String get bottomNavCalendar => 'ปฏิทิน';

  @override
  String get calendarTitle => 'ปฏิทิน';

  @override
  String get calendarSubtitle => 'กล่องคำแนะนำโหราศาสตร์เวท';

  @override
  String get calendarTabPersonalized => 'ปฏิทินเฉพาะคุณ';

  @override
  String get calendarTabJournal => 'บันทึก';

  @override
  String get calendarWindowVeryLucky => 'ช่วงเวลาเป็นมงคลมาก';

  @override
  String get calendarWindowLucky => 'ช่วงเวลาเป็นมงคล';

  @override
  String get calendarWindowNeutral => 'ช่วงเวลาปกติ';

  @override
  String get calendarWindowCaution => 'ช่วงเวลาที่ควรระวัง';

  @override
  String get calendarWindowBadLuck => 'ช่วงเวลาที่ไม่ค่อยเหมาะ';

  @override
  String get calendarAskPriest => 'ถามThe Priest';

  @override
  String get calendarAskPriestCaption =>
      'ถามเกี่ยวกับปฏิทินเฉพาะคุณและรับคำแนะนำจากThe Priest';

  @override
  String get calendarStatusSupportive => 'เกื้อหนุน';

  @override
  String get calendarStatusNeutral => 'เป็นกลาง';

  @override
  String get calendarStatusCaution => 'ควรระวัง';

  @override
  String get calendarMonthLoadFailed =>
      'โหลดคำแนะนำรายวันของเดือนนี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get calendarPurposeContract => 'สัญญา';

  @override
  String get calendarPurposeConstruction => 'การก่อสร้าง';

  @override
  String get calendarPurposeBusiness => 'ธุรกิจ';

  @override
  String get calendarPurposeProperty => 'อสังหาริมทรัพย์';

  @override
  String get calendarPurposeWeddings => 'งานแต่งงาน';

  @override
  String get calendarPurposeGrandOpening => 'การเปิดกิจการ';

  @override
  String get calendarPurposeLongTravel => 'การเดินทางไกล';

  @override
  String get calendarPurposeLitigation => 'คดีความ';

  @override
  String get calendarPurposeMedicalTreatment => 'การรักษาพยาบาล';

  @override
  String get calendarPurposeStudy => 'การศึกษา';

  @override
  String get calendarPurposeFinance => 'การเงิน';

  @override
  String get calendarPurposeOther => 'อื่น ๆ';

  @override
  String get calendarMuhurtaLoadFailed =>
      'โหลดช่วงเวลาของวันนี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get calendarMuhurtaNoLocation =>
      'เปิดตำแหน่งที่ตั้งเพื่อคำนวณช่วงเวลาตามพื้นที่ที่คุณอยู่';

  @override
  String get calendarMuhurtaEmpty => 'ไม่มีช่วงเวลาให้แสดงในวันนี้';

  @override
  String get journalWriteCta => 'เขียนบันทึก';

  @override
  String get bottomNavChart => 'วัฏจักร';

  @override
  String get chartTitle => 'วัฏจักรชีวิต';

  @override
  String get chartSubtitle => 'สำรวจดวงชีวิตของคุณ';

  @override
  String get chartRectificationHint =>
      'อัปเดตเวลาเกิดเพื่อให้คำอ่านแม่นยำขึ้น!';

  @override
  String get chartRectificationRequiredHint =>
      'อัปเดตเวลาเกิดเพื่อดูแผนที่ชีวิตและด้านต่าง ๆ ของชีวิต';

  @override
  String get chartSynastryTitle => 'ดวงสัมพันธ์';

  @override
  String get chartSynastrySubtitle => 'ดวงคู่';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'กำลังสำรวจเรื่องพลังงานและสุขภาวะในดวงของคุณ',
      'career': 'กำลังสำรวจจุดแข็งและทิศทางอาชีพของคุณ',
      'finance': 'กำลังสำรวจความสัมพันธ์ของคุณกับเงินและทรัพยากร',
      'love': 'กำลังสำรวจเรื่องอารมณ์และความสัมพันธ์ในดวงของคุณ',
      'spiritual': 'กำลังสำรวจความหมายและการเติบโตภายใน',
      'other': 'กำลังสำรวจภาพรวมดวงกำเนิดของคุณ',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'กำลังเชื่อมโยงรูปแบบในดวงกับความสมดุลในชีวิตประจำวัน',
      'career': 'กำลังเชื่อมโยงรูปแบบในดวงกับโอกาสเติบโตในการทำงาน',
      'finance': 'กำลังเชื่อมโยงรูปแบบในดวงกับสิ่งสำคัญทางการเงินของคุณ',
      'love': 'กำลังเชื่อมโยงรูปแบบในดวงกับวิธีสร้างความสัมพันธ์ของคุณ',
      'spiritual': 'กำลังเชื่อมโยงรูปแบบในดวงกับเส้นทางค้นพบตัวเอง',
      'other': 'กำลังรวบรวมประเด็นหลักในดวงของคุณ',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'กำลังรวบรวมมุมมองเกี่ยวกับการดูแลสุขภาวะของคุณ',
      'career': 'กำลังรวบรวมมุมมองสำหรับเส้นทางอาชีพของคุณ',
      'finance': 'กำลังรวบรวมมุมมองเกี่ยวกับการจัดการทรัพยากรของคุณ',
      'love': 'กำลังรวบรวมมุมมองเกี่ยวกับสายสัมพันธ์และความเข้าใจ',
      'spiritual': 'กำลังรวบรวมมุมมองสำหรับการเดินทางภายในของคุณ',
      'other': 'กำลังรวบรวมมุมมองสำหรับคำอ่านเฉพาะคุณ',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'ด้านต่าง ๆ ของชีวิต';

  @override
  String get bottomNavProfile => 'โปรไฟล์';

  @override
  String get bottomNavFilm => 'ฟิล์ม';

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
  String get filmLoadFailed => 'โหลดภาพยนตร์ดวงชะตาไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get filmChartUnavailable => 'ยังไม่มีข้อมูลดวงชะตาสำหรับ Film';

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
  String get askPriestTitle => 'ถามThe Priest';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'วันนี้เหลือ $remaining จาก $limit ครั้ง';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max ตัวอักษร';
  }

  @override
  String get loadingHide => 'ซ่อนสถานะกำลังโหลด';

  @override
  String get paywallStartWithPro => 'เริ่มต้นด้วย Pro';

  @override
  String get paywallPlanWeekly => 'รายสัปดาห์';

  @override
  String get paywallPlanMonthly => 'รายเดือน';

  @override
  String get paywallPlanAnnual => 'รายปี';

  @override
  String get paywallAnnualTrial => 'ทดลองใช้ฟรี 3 วัน';

  @override
  String get welcomeTitle => 'ยินดีต้อนรับ';

  @override
  String get welcomeSubtitle => 'ทุกสิ่งที่คุณต้องการ ในแอปเดียวที่ใช้ง่าย';

  @override
  String get welcomeGetStarted => 'เริ่มต้น';

  @override
  String get welcomeAlreadyHaveAccount => 'มีบัญชีอยู่แล้ว?';

  @override
  String get welcomeLogIn => 'เข้าสู่ระบบ';

  @override
  String get onboardingSkip => 'ข้าม';

  @override
  String get onboardingNext => 'ถัดไป';

  @override
  String get onboardingGetStarted => 'เริ่มต้น';

  @override
  String get onboardingSlide1Title => 'พบกับThe Priest';

  @override
  String get onboardingSlide1Description =>
      'The Priestถ่ายทอดภูมิปัญญาดั้งเดิมด้วยภาษาที่เข้าถึงง่าย คุณไม่จำเป็นต้องรู้เรื่องโหราศาสตร์หรือศาสตร์เวทมาก่อนก็เข้าใจคำแนะนำได้';

  @override
  String get onboardingSlide2Title => 'ค้นพบเส้นทางชีวิต';

  @override
  String get onboardingSlide2Description =>
      'รู้ทันการเคลื่อนไหวของดวงดาว เพื่อวางแผนชีวิต การงาน และความรัก';

  @override
  String get onboardingSlide3Title => 'จดหมายแห่งปัญญา';

  @override
  String get onboardingSlide3Description =>
      'คำตอบที่ตรงกับคำถามของคุณ ในสไตล์การเล่าที่คุณชอบ';

  @override
  String get onboardingSlide4Title => 'ค้นหาเวลาเกิดที่แท้จริง';

  @override
  String get onboardingSlide4Description =>
      '“ทำไมคำทำนายถึงดูไม่ตรงกับฉัน?”\nอาจเป็นเพราะเวลาเกิดไม่ถูกต้อง ลองค้นหาคำตอบกัน!';

  @override
  String get onboardingSlide5Title => 'ดูว่าดวงของคุณสัมพันธ์กันอย่างไร';

  @override
  String get onboardingSlide5Description =>
      'สำรวจเคมีทางโหราศาสตร์ รูปแบบทางอารมณ์ และโอกาสพัฒนาความสัมพันธ์ระยะยาวกับคนพิเศษ';

  @override
  String get onboardingSlide6Title => 'เลือกจังหวะให้สอดคล้องกับดวงดาว';

  @override
  String get onboardingSlide6Description =>
      'มั่นใจที่จะลงมือในเวลาที่เหมาะสมและคว้าโอกาสดี ๆ ด้วยคำแนะนำจากโหราศาสตร์เวท';

  @override
  String get onboardingAstrologyAlignment => 'แนวทางโหราศาสตร์';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'ขั้นตอน $step จาก $total';
  }

  @override
  String get onboardingProfileTitle => 'เล่าเรื่องของคุณให้เรารู้จัก';

  @override
  String get onboardingYourName => 'ชื่อของคุณ *';

  @override
  String get onboardingNamePlaceholder => 'กรอกชื่อของคุณ';

  @override
  String get onboardingGender => 'เพศ *';

  @override
  String get onboardingGenderFemale => 'หญิง';

  @override
  String get onboardingGenderMale => 'ชาย';

  @override
  String get onboardingGenderOther => 'อื่น ๆ';

  @override
  String get onboardingGenderPreferNotToSay => 'ไม่ต้องการระบุ';

  @override
  String get onboardingContinue => 'ดำเนินการต่อ';

  @override
  String get onboardingCreateBirthChart => 'สร้างดวงกำเนิดของคุณ';

  @override
  String get onboardingCompleteFailed =>
      'บันทึกโปรไฟล์ไม่สำเร็จ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get onboardingConsentTitle => 'ก่อนเริ่มต้น';

  @override
  String get onboardingConsentCardTitle => 'ภูมิปัญญาและคำแนะนำจากศาสตร์เวท';

  @override
  String get onboardingConsentDescription =>
      'Astara ให้บริการคำนวณและตีความทางโหราศาสตร์ตามระบบนิรายนะ\n\nเนื้อหานี้มีไว้เพื่อทบทวนและสำรวจตัวเองเท่านั้น โหราศาสตร์ไม่สามารถใช้แทนคำแนะนำทางการแพทย์ กฎหมาย หรือการเงินได้';

  @override
  String get onboardingConsentAcknowledgement =>
      'ฉันเข้าใจวิธีใช้ผลการคำนวณเหล่านี้ และยอมรับเงื่อนไขการรับคำแนะนำทางจิตวิญญาณเฉพาะบุคคล';

  @override
  String get onboardingConsentReadOur => 'อ่าน';

  @override
  String get onboardingTermsOfService => 'ข้อกำหนดการใช้บริการ';

  @override
  String get onboardingConsentAnd => ' และ';

  @override
  String get onboardingPrivacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get ahaMomentEyebrow => 'คำอ่านจากดวงดาวฟรีสำหรับคุณ';

  @override
  String get ahaMomentTitle => 'มุมมองแรกของคุณ';

  @override
  String get ahaMomentQuestionPrefix => 'ถาม:';

  @override
  String get ahaMomentEmpty =>
      'คำอ่านแรกของคุณยังไม่พร้อม คุณดำเนินการต่อและสำรวจ Astara ได้';

  @override
  String get ahaMomentCardTitle => 'คำตีความทางโหราศาสตร์';

  @override
  String get ahaMomentContent =>
      'ณ วินาทีที่คุณเกิด ตำแหน่งของดวงดาวได้เริ่มต้นเส้นทางทางจิตวิญญาณอันเข้มแข็งในเรือนแห่งความสัมพันธ์และความทุ่มเท\n\nThe Priestกล่าวไว้ว่า “สิ่งที่คุณแสวงหาก็กำลังมุ่งมาหาคุณด้วยความเร็วแสงเช่นกัน”';

  @override
  String get onboardingBirthDateTitle => 'คุณเกิดวันที่เท่าไร?';

  @override
  String get onboardingBirthDateCardTitle => 'หนังสือวันเกิด';

  @override
  String get onboardingAddressTitle => 'คุณเกิดที่ไหน?';

  @override
  String get onboardingAddressCityLabel => 'เมืองที่เกิด';

  @override
  String get onboardingAddressSearchHint => 'ค้นหาเมือง';

  @override
  String get onboardingAddressSelect => 'เลือก';

  @override
  String get onboardingAddressSearchLoading => 'กำลังค้นหา...';

  @override
  String get onboardingAddressSearchEmpty => 'ไม่พบเมือง';

  @override
  String get onboardingAddressSearchError => 'โหลดรายชื่อเมืองไม่สำเร็จ';

  @override
  String get onboardingBirthTimeTitle => 'คุณรู้เวลาเกิดที่แน่นอนไหม?';

  @override
  String get onboardingBirthTimeKnownTitle => 'รู้เวลาเกิด';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'เวลาเกิดที่แม่นยำช่วยคำนวณลัคนา นักษัตร และปลดล็อกแผนที่ชีวิตแบบโต้ตอบได้เต็มรูปแบบ';

  @override
  String get onboardingBirthTimeUnknownTitle => 'ไม่รู้เวลาเกิด';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'คุณสามารถดำเนินการต่อได้เลย แล้วค่อยหาและยืนยันเวลาเกิดในวัฏจักรเพื่อปลดล็อกแผนที่ชีวิตของคุณ';

  @override
  String get onboardingBirthTimePickerTitle => 'คุณเกิดเวลาเท่าไร?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'ขั้นตอน 1/2: ข้อมูลเบื้องต้น';

  @override
  String get onboardingBirthTimePickerDescription =>
      'เวลาเกิดมีผลต่อลัคนาและการคำนวณดวงด้านอื่น ๆ ข้อมูลที่แม่นยำขึ้นช่วยให้คำอ่านตรงขึ้น';

  @override
  String get onboardingBirthTimePickerUnknownTitle => 'ฉันไม่รู้เวลาเกิด';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'คุณดำเนินการต่อได้ และค่อยปรับเวลาเกิดให้แม่นยำขึ้นภายหลัง';

  @override
  String get onboardingInterestsTitle => 'คุณสนใจเรื่องไหนมากที่สุด?';

  @override
  String get onboardingInterestsDescription =>
      'เลือกด้านของชีวิตที่อยากให้ความสำคัญ ตัวเลือกเหล่านี้จะช่วยกำหนดคำอ่านฟรีครั้งแรกของคุณ';

  @override
  String get onboardingInterestsPrompt =>
      'เรื่องนี้จะเป็นจุดเน้นหลักบนหน้าแรกของคุณ';

  @override
  String get onboardingInterestHealth => 'สุขภาพ';

  @override
  String get onboardingInterestCareer => 'การงาน';

  @override
  String get onboardingInterestFinance => 'การเงิน';

  @override
  String get onboardingInterestSpirituality => 'จิตวิญญาณ';

  @override
  String get onboardingInterestLovePartnership => 'ความรัก/คู่สัมพันธ์';

  @override
  String get onboardingInterestFamily => 'ครอบครัว';

  @override
  String get onboardingInterestFengShuiLifestyle => 'ฮวงจุ้ย/ไลฟ์สไตล์';

  @override
  String get onboardingReadingVoiceTitle => 'เลือกสไตล์คำอ่าน';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'คู่คิดดิจิทัล';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'เข้าใจความรู้สึก อบอุ่น และเห็นอกเห็นใจ';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'เพื่อนที่อบอุ่น';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'เป็นกันเองและคอยสนับสนุน';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'โค้ชสายปฏิบัติ';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'ตรงประเด็น เน้นการลงมือทำ';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'โหรเวทดั้งเดิม';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'ยึดการตีความตามหลักโหราศาสตร์เวทดั้งเดิม';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'นักเล่าเรื่องเชิงกวี';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'เล่าอย่างมีสีสัน ใช้ภาพและสัญลักษณ์';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle => 'สำหรับผู้เริ่มต้น';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'อธิบายง่ายและชัดเจน';

  @override
  String get onboardingReadingLengthTitle => 'อยากให้คำอ่านละเอียดแค่ไหน?';

  @override
  String get onboardingReadingLengthBriefTitle => 'กระชับ';

  @override
  String get onboardingReadingLengthBriefDescription => 'ภาพรวมแบบรวดเร็ว';

  @override
  String get onboardingReadingLengthBalancedTitle => 'พอดี';

  @override
  String get onboardingReadingLengthBalancedDescription => 'บริบทที่ลึกขึ้น';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'โค้ชสายปฏิบัติ';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'ตรงประเด็น เน้นการลงมือทำ';

  @override
  String get onboardingTimePickerHour => 'ชั่วโมง';

  @override
  String get onboardingTimePickerMinute => 'นาที';

  @override
  String get onboardingTimePickerPeriod => 'ช่วงเวลา';

  @override
  String get onboardingTimePickerAm => 'ก่อนเที่ยง';

  @override
  String get onboardingTimePickerPm => 'หลังเที่ยง';

  @override
  String get onboardingMonthJanuary => 'มกราคม';

  @override
  String get onboardingMonthFebruary => 'กุมภาพันธ์';

  @override
  String get onboardingMonthMarch => 'มีนาคม';

  @override
  String get onboardingMonthApril => 'เมษายน';

  @override
  String get onboardingMonthMay => 'พฤษภาคม';

  @override
  String get onboardingMonthJune => 'มิถุนายน';

  @override
  String get onboardingMonthJuly => 'กรกฎาคม';

  @override
  String get onboardingMonthAugust => 'สิงหาคม';

  @override
  String get onboardingMonthSeptember => 'กันยายน';

  @override
  String get onboardingMonthOctober => 'ตุลาคม';

  @override
  String get onboardingMonthNovember => 'พฤศจิกายน';

  @override
  String get onboardingMonthDecember => 'ธันวาคม';

  @override
  String get onboardingDatePickerDay => 'วัน';

  @override
  String get onboardingDatePickerMonth => 'เดือน';

  @override
  String get onboardingDatePickerYear => 'ปี';

  @override
  String get loginTitle => 'เข้าสู่ระบบ';

  @override
  String get loginSubtitle => 'เลือกวิธีดำเนินการต่อ';

  @override
  String get loginWelcomeSubtitle => 'เข้าใจตัวเองอย่างลึกซึ้ง';

  @override
  String get loginWelcomeSubtitleEmphasis => 'กว่าที่เคย';

  @override
  String get loginSignUpWithApple => 'สมัครด้วย Apple';

  @override
  String get loginSignUpWithGoogle => 'สมัครด้วย Google';

  @override
  String get loginSignUpWithFacebook => 'สมัครด้วย Facebook';

  @override
  String get loginContinueWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get loginContinueWithFacebook => 'ดำเนินการต่อด้วย Facebook';

  @override
  String get loginContinueWithApple => 'ดำเนินการต่อด้วย Apple';

  @override
  String get loginTermsAgreement =>
      'ฉันยอมรับข้อกำหนดการใช้บริการและนโยบายความเป็นส่วนตัว';

  @override
  String get loginTermsRequired => 'ยอมรับข้อกำหนดเพื่อดำเนินการต่อ';

  @override
  String get loginFailedGeneric => 'เข้าสู่ระบบไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get deepenYourCosmicJourneyTitle => 'สำรวจเส้นทางดวงดาวให้ลึกขึ้น';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'ปลดล็อกการคำนวณทางอภิปรัชญาเชิงลึกและคำทำนายรายวัน';

  @override
  String get proAskPriestDaily => 'ถามThe Priestได้วันละ 8 ครั้ง';

  @override
  String get proExplorePersonalProfiles =>
      'บันทึกโปรไฟล์เทียบดวงได้รวม 4 โปรไฟล์ (ฟรี 1 + เพิ่มอีก 3 ด้วย Pro)';

  @override
  String get proDiscoverSynastry => 'ค้นพบรูปแบบความสัมพันธ์ผ่านดวงสัมพันธ์';

  @override
  String get proFreeBirthChartRectification =>
      'ปรับเวลาเกิดฟรีเพื่อให้ดวงกำเนิดแม่นยำขึ้น';

  @override
  String get lifetimeAskPriestDaily => 'ถามThe Priestได้วันละ 10 ครั้ง';

  @override
  String get lifetimeExploreProfiles => 'สำรวจได้สูงสุด 8 โปรไฟล์';

  @override
  String get lifetimePayOnceForever => 'จ่ายครั้งเดียว สำรวจได้ตลอดไป';

  @override
  String get lifetimeDiscoverSynastry =>
      'ค้นพบสายสัมพันธ์ที่ลึกขึ้นผ่านดวงสัมพันธ์';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'ปรับเวลาเกิดฟรีเพื่อให้ดวงกำเนิดแม่นยำขึ้น';

  @override
  String get planTypeMonthly => 'รายเดือน';

  @override
  String get planTypeAnnual => 'รายปี';

  @override
  String get billedMonthly => 'เรียกเก็บเงินรายเดือน';

  @override
  String get billedAnnual => 'เรียกเก็บเงินรายปี';

  @override
  String get proAstrologer => 'โหราศาสตร์ Pro';

  @override
  String startWithProTrial(int days) {
    return 'เริ่มใช้ Pro (ทดลอง $days วัน)';
  }

  @override
  String get trialCancelAnytime =>
      'ไม่มีข้อผูกมัด ยกเลิกการทดลองได้ทุกเมื่อในการตั้งค่า';

  @override
  String get continueWithFree => 'ใช้แบบฟรีต่อ';

  @override
  String get paywallTitle => 'สำรวจเส้นทางดวงดาวให้ลึกขึ้น';

  @override
  String get paywallBenefit1Title => 'เข้าถึงได้ไม่จำกัด';

  @override
  String get paywallBenefit1Description => 'ใช้ทุกฟีเจอร์ได้อย่างไม่จำกัด';

  @override
  String get paywallBenefit2Title => 'ไม่มีโฆษณา';

  @override
  String get paywallBenefit2Description =>
      'ใช้งานได้อย่างต่อเนื่องโดยไม่มีสิ่งรบกวน';

  @override
  String get paywallBenefit3Title => 'รับความช่วยเหลือก่อน';

  @override
  String get paywallBenefit3Description =>
      'รับความช่วยเหลือได้เร็วขึ้นเมื่อคุณต้องการ';

  @override
  String get paywallBenefit4Title => 'ได้ลองก่อนใคร';

  @override
  String get paywallBenefit4Description => 'ทดลองฟีเจอร์ใหม่ก่อนใคร';

  @override
  String get paywallCta => 'สมัครสมาชิก';

  @override
  String paywallAnnualSavings(String amount) {
    return 'ประหยัด $amount';
  }

  @override
  String get paywallRestore => 'กู้คืน';

  @override
  String get paywallPurchaseSuccess => 'พร้อมใช้งานแล้ว!';

  @override
  String get paywallPurchaseFailed => 'ซื้อไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get paywallNoPurchases => 'ไม่มีรายการซื้อให้กู้คืน';

  @override
  String get apiErrorNetwork => 'ไม่มีการเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get apiErrorTimeout => 'คำขอหมดเวลา ลองอีกครั้ง';

  @override
  String get apiErrorServer => 'ระบบของเราเกิดข้อผิดพลาด';

  @override
  String get apiErrorUnauthorized => 'เข้าสู่ระบบอีกครั้ง';

  @override
  String get apiErrorForbidden => 'คุณไม่มีสิทธิ์ดำเนินการนี้';

  @override
  String get apiErrorNotFound => 'ไม่พบสิ่งที่คุณกำลังค้นหา';

  @override
  String get apiErrorValidation => 'ตรวจสอบช่องที่ไฮไลต์ไว้';

  @override
  String get apiErrorRateLimited => 'มีคำขอมากเกินไป ลองอีกครั้งในอีกสักครู่';

  @override
  String get apiErrorGeneric => 'เกิดข้อผิดพลาด';

  @override
  String get welcomeGivingJourneyTitle => 'เริ่มต้นเส้นทางแห่งการให้';

  @override
  String get apiErrorConflict =>
      'การดำเนินการนี้ขัดกับสถานะปัจจุบัน รีเฟรชแล้วลองอีกครั้ง';

  @override
  String get apiErrorLocked =>
      'การดำเนินการนี้ถูกล็อกชั่วคราว ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorAuthSessionRevoked =>
      'เซสชันของคุณสิ้นสุดแล้ว เข้าสู่ระบบอีกครั้ง';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'บัญชีนี้อยู่ระหว่างการลบ ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'วิธีเข้าสู่ระบบนี้เชื่อมกับบัญชีอื่นอยู่แล้ว';

  @override
  String get apiErrorAuthInvalidSession => 'เซสชันนี้ใช้ไม่ได้แล้ว ลองอีกครั้ง';

  @override
  String get apiErrorAuthIdentityConflict =>
      'วิธีเข้าสู่ระบบนี้ผูกกับบัญชีอื่นอยู่แล้ว';

  @override
  String get apiErrorAuthAccessRestricted =>
      'บัญชีของคุณยังใช้ฟีเจอร์นี้ไม่ได้ในขณะนี้';

  @override
  String get apiErrorAuthJournalLocked =>
      'บันทึกของคุณถูกล็อกชั่วคราวหลังกรอกผิดหลายครั้ง ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'ยืนยันการเข้าสู่ระบบด้วยบัญชีโซเชียลไม่สำเร็จ เข้าสู่ระบบอีกครั้ง';

  @override
  String get apiErrorAuthSessionExpired =>
      'เซสชันของคุณหมดอายุแล้ว เข้าสู่ระบบอีกครั้ง';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'เซสชันของคุณใช้ไม่ได้แล้ว เข้าสู่ระบบอีกครั้ง';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'บัญชีโซเชียลนี้เชื่อมกับบัญชีอื่นอยู่แล้ว';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'ลบวิธีเข้าสู่ระบบเพียงวิธีเดียวไม่ได้ เพิ่มวิธีอื่นก่อน';

  @override
  String get apiErrorNoPurchases => 'คุณไม่มีรายการซื้อให้กู้คืน';

  @override
  String get apiErrorPaymentUnsupported => 'ยังไม่รองรับวิธีชำระเงินนี้';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'ยืนยันรายการซื้อนี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get apiErrorPaymentExpiredReceipt => 'รายการซื้อนี้ไม่มีผลแล้ว';

  @override
  String get apiErrorPaymentProductMismatch =>
      'สินค้าที่ซื้อไม่ตรงกับแพ็กเกจที่เลือก';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'ไม่พบแพ็กเกจสมาชิกสำหรับรายการซื้อนี้';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'พยายามยืนยันรายการซื้อหลายครั้งเกินไป ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'บริการชำระเงินไม่พร้อมใช้งานชั่วคราว ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorPaymentInvalid => 'ตรวจสอบข้อมูลการชำระเงินไม่สำเร็จ';

  @override
  String get apiErrorPaymentPending =>
      'รายการซื้อยังอยู่ระหว่างดำเนินการ ลองอีกครั้งในอีกสักครู่';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'เปิดใช้งานรายการซื้อไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'การสมัครสมาชิกนี้เชื่อมกับบัญชีอื่นอยู่แล้ว';

  @override
  String get apiErrorAffirmationLimit =>
      'คุณใช้สิทธิ์สร้างข้อความยืนยันพลังใจใหม่ของวันนี้ครบแล้ว';

  @override
  String get apiErrorPremiumRequired => 'ฟีเจอร์นี้ต้องใช้สมาชิก Premium';

  @override
  String get apiErrorQuotaExceeded =>
      'คุณใช้สิทธิ์ถึงขีดจำกัดปัจจุบันแล้ว ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorStoryQuotaExceeded => 'คุณใช้สิทธิ์เรื่องราวครบแล้ว';

  @override
  String get apiErrorResourceNotFound =>
      'ไม่พบรายการนี้ หรือรายการนี้ไม่พร้อมใช้งานแล้ว';

  @override
  String get apiErrorInvalidResourceState =>
      'สถานะปัจจุบันของรายการนี้ไม่รองรับการดำเนินการนี้';

  @override
  String get apiErrorTooManyGoals => 'เลือกเป้าหมายได้สูงสุด 3 ข้อ';

  @override
  String get apiErrorGoalTooLong => 'เป้าหมายนี้ยาวเกินไป ลองเขียนให้สั้นลง';

  @override
  String get apiErrorContentTooShort => 'กรอกอย่างน้อย 50 ตัวอักษร';

  @override
  String get apiErrorStorage =>
      'อัปโหลดหรือเข้าถึงไฟล์นี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get apiErrorAiUnavailable =>
      'บริการคำอ่านไม่พร้อมใช้งานชั่วคราว ลองอีกครั้งภายหลัง';

  @override
  String get apiErrorJobDispatch => 'เริ่มคำขอนี้ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get journalPinSetupTitle => 'สร้าง PIN ใหม่';

  @override
  String get journalPinSetupDescription =>
      'เลือก PIN 6 หลักเพื่อรักษาความเป็นส่วนตัวของบันทึก';

  @override
  String get journalPinConfirmTitle => 'ยืนยัน PIN';

  @override
  String get journalPinConfirmDescription =>
      'กรอก PIN อีกครั้งเพื่อยืนยันความถูกต้อง';

  @override
  String get journalPinRequiredHint => 'ต้องกรอก PIN ทุกครั้งที่เปิดบันทึก';

  @override
  String get journalPinMismatchError => 'PIN ไม่ตรงกัน ลองอีกครั้ง';

  @override
  String get journalPinSetupFailedError => 'ตั้งค่า PIN ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get journalPinDeleteSemantics => 'ลบตัวเลข';

  @override
  String get journalEnterPinTitle => 'กรอก PIN';

  @override
  String get journalEnterPinDescription => 'กรอก PIN เพื่อปลดล็อกบันทึก';

  @override
  String get journalSecureLedgerTitle => 'ความปลอดภัยของบันทึก';

  @override
  String get journalProtectedTitle => 'บันทึกของคุณได้รับการปกป้องแล้ว';

  @override
  String get journalProtectedDescription =>
      'สร้าง PIN แล้ว ความคิดส่วนตัวของคุณได้รับการปกป้องแล้ว';

  @override
  String get journalProtectedCta => 'ดูบันทึก';

  @override
  String get journalLockedAppBarTitle => 'ระงับการเข้าถึง';

  @override
  String get journalLockedTitle => 'บันทึกถูกล็อก';

  @override
  String get journalLockedCountdownLabel => 'กรอกผิดหลายครั้งเกินไป รออีก:';

  @override
  String get journalLockedDescription =>
      'ระบบล็อกการเข้าถึงบันทึกชั่วคราวเพื่อความปลอดภัย';

  @override
  String get journalLockedBackHome => 'กลับหน้าแรก';

  @override
  String get journalForgotPin => 'ลืม PIN?';

  @override
  String get journalResetPinAppBarTitle => 'รีเซ็ต PIN บันทึก';

  @override
  String get journalResetPinTitle => 'รีเซ็ต PIN ของคุณ';

  @override
  String get journalResetPinDescription =>
      'เข้าสู่ระบบอีกครั้งเพื่อสร้าง PIN ใหม่ โดยจะแทนที่ PIN ปัจจุบัน';

  @override
  String get journalResetPinWarning =>
      'เพื่อความเป็นส่วนตัวของคุณ เมื่อเปลี่ยน PIN แล้ว จะกู้คืน PIN เดิมไม่ได้';

  @override
  String get journalPinWrongError => 'PIN ไม่ถูกต้อง ลองอีกครั้ง';

  @override
  String get journalReauthAccountMismatchError =>
      'คุณเข้าสู่ระบบด้วยบัญชีอื่น ใช้บัญชีของบันทึกที่ต้องการปลดล็อก';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลองได้อีก $countString ครั้ง',
      one: 'ลองได้อีก 1 ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'ให้The Priestอ่านบันทึกของคุณ';

  @override
  String get journalAiOptinSubtitle => 'ปรับคำอ่านให้เข้ากับสิ่งที่คุณเขียน';

  @override
  String get journalAiOptinConsentTitle => 'ให้The Priestอ่านบันทึกของคุณไหม?';

  @override
  String get journalAiOptinConsentDescription =>
      'อนุญาตให้The Priestอ่านบันทึกเพื่อปรับคำอ่านให้เหมาะกับคุณไหม? คุณปิดได้ทุกเมื่อ';

  @override
  String get journalAiOptinConsentAccept => 'อนุญาต';

  @override
  String get journalAiOptinConsentDecline => 'ไว้ก่อน';

  @override
  String get journalChangePinTitle => 'เปลี่ยน PIN บันทึก';

  @override
  String get journalChangePinCurrentStep => 'กรอก PIN ปัจจุบัน';

  @override
  String get journalChangePinCurrentDescription =>
      'ยืนยันตัวตนก่อนเลือก PIN ใหม่';

  @override
  String get journalChangePinUpdatedTitle => 'อัปเดต PIN บันทึกแล้ว';

  @override
  String get journalChangePinUpdatedDescription =>
      'บันทึกของคุณได้รับการปกป้องด้วย PIN ใหม่แล้ว';

  @override
  String get journalChangePinUpdatedCta => 'เสร็จสิ้น';

  @override
  String get journalChangePinMismatchError =>
      'PIN ไม่ตรงกัน กรอก PIN ใหม่อีกครั้ง';

  @override
  String get journalChangePinWrongCurrentError => 'PIN ปัจจุบันไม่ถูกต้อง';

  @override
  String get journalChangePinSuccess => 'เปลี่ยน PIN บันทึกแล้ว';

  @override
  String get journalChangePinForgotCta => 'ลืม PIN ของคุณ?';

  @override
  String get journalReauthExpiredError =>
      'การยืนยันการเข้าสู่ระบบใช้เวลานานเกินไป เข้าสู่ระบบอีกครั้งเพื่อรีเซ็ต PIN';

  @override
  String get journalEmptyTitle => 'พื้นที่บันทึกของคุณพร้อมแล้ว';

  @override
  String get journalEmptyDescription =>
      'บันทึกความคิด อารมณ์ ความฝัน หรือสิ่งที่ได้ทบทวน ทุกบันทึกจะเป็นส่วนหนึ่งของเส้นทางชีวิตคุณ';

  @override
  String get journalEmptyCta => 'เขียนบันทึกแรก';

  @override
  String get journalCalendarDayEmpty => 'วันนี้ไม่มีบันทึก';

  @override
  String get journalLockedPromptMessage => 'กรอก PIN เพื่อใช้ฟีเจอร์นี้';

  @override
  String get journalLockedPromptCta => 'กรอก PIN';

  @override
  String get journalLoadFailedMessage => 'โหลดบันทึกของคุณไม่สำเร็จ';

  @override
  String get journalRetryCta => 'ลองอีกครั้ง';

  @override
  String get journalCalendarWeekdaySu => 'อา.';

  @override
  String get journalCalendarWeekdayMo => 'จ.';

  @override
  String get journalCalendarWeekdayTu => 'อ.';

  @override
  String get journalCalendarWeekdayWe => 'พ.';

  @override
  String get journalCalendarWeekdayTh => 'พฤ.';

  @override
  String get journalCalendarWeekdayFr => 'ศ.';

  @override
  String get journalCalendarWeekdaySa => 'ส.';

  @override
  String get journalCalendarDayEntriesEmpty => 'ไม่มีบันทึกสำหรับวันนี้';

  @override
  String get journalComposeWriteTitle => 'เขียนบันทึก';

  @override
  String get journalComposeEditTitle => 'แก้ไขบันทึก';

  @override
  String get journalComposeSave => 'บันทึก';

  @override
  String get journalComposeTitlePlaceholder => 'ชื่อเรื่อง';

  @override
  String get journalComposeBodyPlaceholder => 'เขียนสิ่งที่อยู่ในใจ...';

  @override
  String get journalDetailTitle => 'ดูบันทึก';

  @override
  String get journalDetailEditCta => 'แก้ไขบันทึก';

  @override
  String get journalDeleteConfirmTitle => 'ลบบันทึกนี้ไหม?';

  @override
  String get journalDeleteConfirmDescription =>
      'บันทึกนี้จะถูกลบอย่างถาวรและกู้คืนไม่ได้';

  @override
  String get journalDeleteConfirmCancelCta => 'ยกเลิก';

  @override
  String get journalDeleteConfirmCta => 'ลบ';

  @override
  String get journalSaveConfirmTitle => 'บันทึกแล้ว';

  @override
  String get journalSaveConfirmDescription =>
      'คุณกลับมาอ่านสิ่งที่ได้ทบทวนได้ทุกเมื่อ';

  @override
  String get journalSaveConfirmSaveCta => 'ดูบันทึก';

  @override
  String get journalSaveConfirmDiscardCta => 'กลับไปที่รายการ';

  @override
  String get journalCancelTitle => 'ทิ้งบันทึกนี้ไหม?';

  @override
  String get journalCancelDescription =>
      'หากทิ้งบันทึกนี้ การเปลี่ยนแปลงที่ยังไม่ได้บันทึกจะหายไป';

  @override
  String get journalCancelKeepWritingCta => 'เขียนต่อ';

  @override
  String get journalCancelDiscardCta => 'ทิ้งบันทึก';

  @override
  String get journalSaveSuccessMessage => 'บันทึกของคุณเรียบร้อยแล้ว';

  @override
  String get journalBodyCannotBeEmpty => 'เนื้อหาบันทึกต้องไม่ว่าง';

  @override
  String get journalTitleCannotBeEmpty => 'ชื่อบันทึกต้องไม่ว่าง';

  @override
  String get deleteJournalLabel => 'ลบบันทึก';

  @override
  String get conversationAskTitle => 'ถามThe Priest';

  @override
  String get conversationAskDescription =>
      'เล่าเรื่องที่คุณสงสัย The Priestจะอ่านดวงของคุณเพื่อให้มุมมองและคำแนะนำ';

  @override
  String get conversationAskPlaceholder => 'ถามคำถามของคุณ...';

  @override
  String get conversationAskQuotaExhausted =>
      'คุณใช้สิทธิ์ถามของวันนี้ครบแล้ว กลับมาใหม่พรุ่งนี้';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'คุณใช้สิทธิ์ถามThe Priestของวันนี้ครบแล้ว';

  @override
  String get conversationAskQuotaUpgrade =>
      'อัปเกรดเป็น Astara Pro เพื่อพูดคุยกับThe Priestและรับคำแนะนำเฉพาะคุณ';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'วันนี้เหลือ $remaining/$total คำถาม';
  }

  @override
  String get conversationAskSuggestions => 'ไม่รู้จะถามอะไรดี?';

  @override
  String get conversationAskSendSemantics => 'ส่งคำถาม';

  @override
  String get conversationAskHistoryUnreadSemantics =>
      'ประวัติ มีคำตอบที่ยังไม่ได้อ่าน';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'วันนี้ควรส่งข้อความหรือไปพบกันเพื่อให้บรรลุเป้าหมายดี?';

  @override
  String get conversationGuideTravelOrSave =>
      'เร็ว ๆ นี้ควรเดินทางท่องเที่ยวหรือเก็บเงินดี?';

  @override
  String get conversationGuideExReturn => 'แฟนเก่าจะกลับมาไหม?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'ประวัติ';

  @override
  String get conversationQuestionsTitle => 'คำถาม';

  @override
  String get askLetterListTitle => 'จดหมายของคุณ';

  @override
  String get askLetterListSubtitle => 'กล่องคำแนะนำโหราศาสตร์เวท';

  @override
  String get askLetterListToday => 'วันนี้';

  @override
  String get askLetterListYesterday => 'เมื่อวาน';

  @override
  String get askLetterListEmpty => 'จดหมายของคุณจะแสดงที่นี่';

  @override
  String get askLetterListComposeSemantics => 'ถามThe Priest';

  @override
  String get conversationListEmptyTitle => 'กล่องจดหมายยังเงียบอยู่';

  @override
  String get conversationListEmptyDescription =>
      'ส่งคำถามแรกเพื่อรับคำตอบจากThe Priest';

  @override
  String get conversationListStartAsking => 'เริ่มถาม';

  @override
  String get conversationSuggestionTopicGeneral => 'ทั่วไป';

  @override
  String get conversationSuggestionTopicSelf => 'ตัวเอง';

  @override
  String get conversationSuggestionTopicLove => 'ความรัก';

  @override
  String get conversationSuggestionTopicSocial => 'สังคม';

  @override
  String get conversationSuggestionTopicWork => 'การงาน';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'สัปดาห์นี้อาจมีอะไรที่ไม่คาดคิดเกิดขึ้น และฉันควรเตรียมตัวยังไง?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'วันนี้ฉันมีเรื่องสำคัญต้องทำ มีพลังอะไรคอยหนุนฉันอยู่บ้าง?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'ฉันควรวางแผนสัปดาห์นี้ยังไงให้ใช้วันดี ๆ ได้คุ้มที่สุด?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'พรุ่งนี้ฉันควรใส่ใจเรื่องไหนเป็นพิเศษเพื่อให้วันผ่านไปด้วยดี?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'เรื่องหลักของสัปดาห์นี้คืออะไร และฉันควรให้ความสนใจกับอะไร?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'ช่วงที่เหลือของปีนี้ จุดเปลี่ยนของฉันอยู่ตรงไหนบ้าง?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'ฉันกำลังตัดสินใจเรื่องใหญ่ในชีวิต ช่วงไหนจะคิดได้ชัดเจนที่สุด?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'ฉันอยากไปพักเปลี่ยนบรรยากาศ ช่วงไหนของปีเหมาะกับการเดินทางที่สุด?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'ฉันกำลังคิดจะเริ่มต้นใหม่ในเมืองอื่น จังหวะนี้เหมาะไหม?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'ฉันควรคิดถึงอะไรบ้างก่อนลงหลักปักฐานในบ้านของตัวเอง?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'ฉันเล็งของชิ้นใหญ่ไว้ ควรซื้อเลยหรือรอไปก่อน?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'ฉันอยากเปลี่ยนลุค ช่วงนี้เหมาะกับการเปลี่ยนแปลงไหม?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'ช่วงไหนของชีวิตที่ฉันจะเติบโตและได้รับผลตอบแทนมากที่สุด?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'ฉันเจอสถานการณ์เดิมซ้ำ ๆ มีรูปแบบอะไรที่ฉันควรเปลี่ยน?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'ช่วงนี้ชีวิตฉันไม่ค่อยราบรื่น อะไรจะช่วยให้ผ่านจุดนี้ไปได้?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'ตอนนี้หลายอย่างในชีวิตกำลังเปลี่ยน อะไรจะช่วยให้ฉันมีหลักยึด?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'ตอนนี้ชีวิตฉันกำลังไปได้ดี จะรักษาช่วงเวลาดี ๆ นี้ไว้ยังไง?';

  @override
  String get conversationSuggestionGeneralDream =>
      'ฉันยังคิดถึงความฝันเมื่อคืนอยู่ มันอาจสื่อถึงอะไร?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'พิธีเล็ก ๆ หรือสัญลักษณ์มงคลอะไรอาจช่วยเสริมพลังให้ฉันสัปดาห์นี้?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'ปีนี้มีบทเรียนอะไรให้ฉันเรียนรู้?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'เมื่อถอดบทบาทที่ทำอยู่ทุกวันออก ตัวตนข้างในของฉันเป็นคนแบบไหน?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'ฉันยังใช้พรสวรรค์ด้านไหนได้ไม่เต็มที่ และนิสัยอะไรที่รั้งฉันไว้?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'อะไรจะช่วยให้ฉันเชื่อมั่นและยืนหยัดในความเป็นตัวเองมากขึ้น?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'มีบางด้านของตัวเองที่ฉันยอมรับได้ยาก ฉันจะอยู่กับมันอย่างสบายใจขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'ด้านไหนของชีวิตที่พร้อมให้ฉันเติบโตต่อแล้ว?';

  @override
  String get conversationSuggestionSelfJoy =>
      'อะไรทำให้ฉันมีความสุขจริง ๆ และจะให้พื้นที่กับมันมากขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'ฉันมักคิดมากเวลาต้องเลือก จะตัดสินใจให้สบายใจขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'ฉันจะแยกสัญชาตญาณออกจากความกลัวได้ยังไง?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'การฝึกอยู่กับความสงบแบบไหนช่วยให้ใจฉันนิ่งได้ดีที่สุด?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'ช่วงไหนของวันที่ฉันรู้สึกมั่นคงกับตัวเองได้เป็นธรรมชาติที่สุด?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'อารมณ์ฉันขึ้นลง อะไรจะช่วยให้ใจมั่นคงในแต่ละวัน?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'ช่วงนี้ฉันไม่ค่อยมีแรงทำอะไร อะไรจะช่วยจุดแรงผลักดันอีกครั้ง?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'ฉันรู้สึกหนักใจกับทุกอย่างที่ต้องรับมือ จะทำให้ภาระเบาลงได้ยังไง?';

  @override
  String get conversationSuggestionSelfDirection =>
      'ช่วงนี้ฉันรู้สึกหลงทาง ก้าวเล็ก ๆ อะไรจะช่วยให้กลับมาเห็นทิศทาง?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'วิธีผ่อนคลายแบบไหนดีที่สุดสำหรับฉันหลังวันที่ตึงเครียด?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'กิจวัตรแบบไหนจะช่วยให้ฉันรู้สึกดีที่สุด?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'ลึก ๆ แล้ว ความสัมพันธ์ของฉันกับเงินเป็นเรื่องของอะไร?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'ดวงกำเนิดบอกอะไรเกี่ยวกับความต้องการทางอารมณ์ของฉัน?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'ฉันจะอ่อนโยนกับตัวเองมากขึ้นเวลาทำผิดพลาดได้ยังไง?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'นิสัยดูแลตัวเองแบบไหนเหมาะกับดวงของฉันที่สุด?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'ช่วงไหนของชีวิตที่เปิดรับความรักลึกซึ้งได้มากที่สุด?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'ความรักกำลังจะเข้ามาในช่วงหลายเดือนข้างหน้านี้ไหม?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'ในสิบสองเดือนข้างหน้า เรื่องหัวใจของฉันจะเป็นยังไง?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'อะไรอาจขวางไม่ให้ฉันได้พบคนที่ใช่?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'มีใครใกล้ตัวที่อาจรู้สึกดีกับฉันโดยที่ฉันยังไม่สังเกตไหม?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'ฉันเพิ่งเจอคนที่น่าสนใจ ควรลองทำความรู้จักต่อไหม?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'คู่ชีวิตในอนาคตอาจเป็นคนที่ฉันรู้จักอยู่แล้วไหม?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'ฉันเก็บความรู้สึกที่มีต่อใครบางคนไว้ ควรเปิดใจยังไงดี?';

  @override
  String get conversationSuggestionLoveDate =>
      'เดตแบบไหนจะช่วยให้ฉันสร้างสายสัมพันธ์ที่จริงใจได้?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'ฉันควรมองหาคุณสมบัติอะไรในคู่ชีวิต?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'ฉันกับคนรักเข้ากันได้ดีตรงไหน และขัดกันตรงไหน?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'เราจะใกล้ชิดและสร้างความสัมพันธ์ที่ลึกขึ้นด้วยกันได้ยังไง?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'นิสัยอะไรอาจค่อย ๆ ทำร้ายความสัมพันธ์ของฉัน?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'ฉันกับคนรักต้องการอนาคตแบบเดียวกันไหม?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'ช่วงนี้ความสัมพันธ์รู้สึกเปลี่ยนไป ฉันจะกลับมาใกล้ชิดกับคนรักได้ยังไง?';

  @override
  String get conversationSuggestionLovePushPull =>
      'เราดูใกล้กันบ้างห่างกันบ้าง อะไรอยู่เบื้องหลังความรู้สึกนี้?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'เราพร้อมจะย้ายมาอยู่ด้วยกันหรือยัง?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'การแต่งงานอาจเข้ามาในเส้นทางชีวิตฉันเมื่อไร?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'ความสัมพันธ์ครั้งก่อนสอนอะไรเกี่ยวกับสิ่งที่ฉันต้องการจากความรัก?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'ฉันยังเจ็บจากการเลิกรา อะไรจะช่วยเยียวยาใจ?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'ความสัมพันธ์ไหนช่วยเติมพลัง และความสัมพันธ์ไหนทำให้ฉันเหนื่อยล้า?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'ฉันมักผิดหวังในคนอื่น ความคาดหวังของฉันสมเหตุสมผลไหม?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'คนอื่นมองฉันยังไงเมื่อพบกันครั้งแรก?';

  @override
  String get conversationSuggestionSocialGathering =>
      'ฉันได้รับชวนไปงานสังสรรค์ ไปแล้วจะคุ้มไหม?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'ฉันจะจัดการเรื่องเงินกับเพื่อนโดยไม่ทำให้เสียมิตรภาพได้ยังไง?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'ฉันต้องการความช่วยเหลือแต่ไม่กล้าขอ ควรเริ่มพูดยังไง?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'ครอบครัววางแผนให้ฉันไม่ตรงกับตัวตนของฉัน จะอธิบายเส้นทางที่เลือกเองให้พวกเขาฟังยังไง?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'ฉันจะหาเพื่อนใหม่ให้ง่ายขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'คนแบบไหนเหมาะจะเป็นเพื่อนกับฉันมากที่สุด?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'ฉันจะเป็นเพื่อนที่ดีขึ้นให้คนที่ฉันห่วงใยได้ยังไง?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'ฉันกับเพื่อนสนิทมีเรื่องผิดใจกัน จะปรับความเข้าใจกันได้ยังไง?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'ฉันจะทำให้ความสัมพันธ์กับครอบครัวดีขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'ฉันควรรับมือกับความตึงเครียดกับญาติหรือครอบครัวของคู่ชีวิตยังไง?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'ฉันจะวางขอบเขตโดยไม่ทำร้ายความรู้สึกคนที่รักได้ยังไง?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'ทำไมบางครั้งฉันถึงเหงาทั้งที่มีคนอยู่รอบตัว?';

  @override
  String get conversationSuggestionSocialExpression =>
      'ฉันจะสื่อความคิดและความรู้สึกให้คนอื่นเข้าใจชัดขึ้นได้ยังไง?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'มีคนสนใจฉันอยู่เรื่อย ๆ แต่ฉันไม่ได้รู้สึกแบบเดียวกัน จะปฏิเสธอย่างอ่อนโยนได้ยังไง?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'ตอนนี้เหมาะจะเข้าร่วมชุมชน ชมรม หรือกลุ่มใหม่ไหม?';

  @override
  String get conversationSuggestionSocialReunion =>
      'ช่วงไหนเหมาะจะนัดรวมญาติหรือพบเพื่อนเก่า?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'ฉันจะตอบแทนผู้คนและชุมชนรอบตัวได้ยังไง?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'ปีนี้ฉันทำอะไรได้บ้างเพื่อให้ก้าวหน้าในอาชีพ?';

  @override
  String get conversationSuggestionWorkRaise =>
      'ช่วงนี้เหมาะจะขอขึ้นเงินเดือนไหม?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'งานปัจจุบันไม่ทำให้ฉันตื่นเต้นแล้ว งานแบบไหนจะรู้สึกมีความหมาย?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'ฉันลังเลว่าจะอยู่ต่อหรือลาออก ควรชั่งน้ำหนักเรื่องอะไรบ้าง?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'ฉันจะทำให้การหางานครั้งต่อไปราบรื่นได้ยังไง?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'ฉันจะสร้างความสัมพันธ์ในการทำงานที่ดีขึ้นกับหัวหน้าได้ยังไง?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'ฉันได้รับเสนอบทบาทที่ใหญ่ขึ้น แต่กังวลว่าทีมจะรู้สึกยังไง ควรจัดการยังไงดี?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'โดยธรรมชาติฉันเป็นผู้นำแบบไหน และจะดึงศักยภาพของทีมออกมาได้ยังไง?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'ฉันจะทำให้คนรับฟังความคิดของฉันในที่ทำงานได้ยังไง?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'ภาพรวมทิศทางอาชีพของฉันในปีนี้เป็นยังไง?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'งานแบบไหนเหมาะกับความสามารถตามธรรมชาติของฉัน?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'ฉันมีคุณสมบัติพอจะทำงานเป็นนายตัวเองไหม?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'ฉันมีไอเดียธุรกิจ จังหวะนี้เหมาะจะเริ่มไหม?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'ฉันควรคิดอะไรให้รอบคอบก่อนทำธุรกิจกับคนรู้จัก?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'ธุรกิจของฉันกำลังซบเซา อะไรจะช่วยให้กลับมาดีขึ้น?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'การกลับไปเรียนจะช่วยผลักดันอาชีพแบบที่ฉันหวังไหม?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'ฉันจะเรียนด้วยวิธีที่เข้ากับรูปแบบการคิดของตัวเองได้ยังไง?';

  @override
  String get conversationSuggestionWorkExam =>
      'ฉันกำลังจะมีสอบสำคัญ จะตั้งสติและทำให้ดีที่สุดได้ยังไง?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'ก้าวไหนจะช่วยให้ฉันรู้สึกมั่นคงทางการเงินขึ้น?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'ฉันมีเงินเก็บอยู่บ้าง ควรวางแนวทางต่อยอดเงินยังไง?';

  @override
  String get conversationComposeDescription =>
      'เล่าสิ่งที่อยู่ในใจ The Priestจะใช้ดวงของคุณประกอบมุมมองและคำแนะนำ';

  @override
  String get conversationComposePlaceholder => 'กรอกคำถามของคุณ...';

  @override
  String get conversationComposeQuoteLabel => 'ถามThe Priest';

  @override
  String get conversationComposeQuoteDismiss => 'ลบข้อความอ้างอิง';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'อ้างอิง: $quote';
  }

  @override
  String get conversationListErrorTitle => 'โหลดบทสนทนาไม่สำเร็จ';

  @override
  String get conversationListErrorDescription =>
      'ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get conversationListRetry => 'ลองอีกครั้ง';

  @override
  String get conversationComposeLocationUnavailable =>
      'ระบุตำแหน่งปัจจุบันไม่สำเร็จ เปิดสิทธิ์เข้าถึงตำแหน่งแล้วลองอีกครั้ง';

  @override
  String get conversationDetailYourLabel => 'คุณ';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priestกำลังอ่าน';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'กำลังดูดวงของคุณเพื่อประกอบมุมมองและคำแนะนำ';

  @override
  String get conversationWaitingReviewingShared =>
      'กำลังพิจารณาสิ่งที่คุณเล่าให้ละเอียดขึ้น';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'กำลังสำรวจเรื่องที่สำคัญกับคุณ';

  @override
  String get conversationWaitingConnectingInformation =>
      'กำลังเชื่อมโยงข้อมูลที่คุณให้มา';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'กำลังพิจารณาคำถามของคุณจากหลายมุม';

  @override
  String get conversationWaitingGatheringHighlights =>
      'กำลังรวบรวมประเด็นสำคัญ';

  @override
  String get conversationWaitingPreparingAnswer => 'กำลังเตรียมคำตอบให้คุณ';

  @override
  String get conversationWaitingReadingChart => 'กำลังอ่านดวงกำเนิดของคุณ';

  @override
  String get conversationWaitingQuestionInChart =>
      'กำลังพิจารณาคำถามในบริบทของดวงคุณ';

  @override
  String get conversationWaitingConnectingChartElements =>
      'กำลังเชื่อมโยงองค์ประกอบในดวงกำเนิดของคุณ';

  @override
  String get conversationWaitingFindingChartConnections =>
      'กำลังหาความเชื่อมโยงที่เกี่ยวข้องในดวงคุณ';

  @override
  String get conversationWaitingExploringChartThemes =>
      'กำลังสำรวจเรื่องเด่นในดวงกำเนิดของคุณ';

  @override
  String get conversationWaitingChartAndInterest =>
      'กำลังเชื่อมโยงดวงกับเรื่องที่สำคัญกับคุณ';

  @override
  String get conversationWaitingChartPerspectives =>
      'กำลังหามุมมองเพิ่มเติมจากดวงกำเนิดของคุณ';

  @override
  String get conversationWaitingChartConsiderations =>
      'กำลังสำรวจดวงเพื่อหาสิ่งที่คุณอาจลองพิจารณา';

  @override
  String get conversationWaitingDistillingUseful =>
      'กำลังคัดสิ่งที่อาจเป็นประโยชน์กับคุณ';

  @override
  String get conversationWaitingConnectingContext =>
      'กำลังเชื่อมโยงมุมมองกับสถานการณ์ของคุณ';

  @override
  String get conversationWaitingClearExplanation =>
      'กำลังเรียบเรียงให้อธิบายได้ชัดเจนและเข้าใจง่าย';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'กำลังรวบรวมมุมมองและข้อแนะนำให้คุณ';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'กำลังพิจารณาข้อแนะนำที่เหมาะกับสิ่งที่คุณเล่า';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'กำลังเรียบเรียงประเด็นสำคัญของคำตอบ';

  @override
  String get conversationDetailIncomplete => 'คำตอบยังไม่สมบูรณ์';

  @override
  String get conversationDetailGenerationFailed => 'สร้างคำตอบไม่สำเร็จ';

  @override
  String get conversationDetailRetryGeneration => 'ถามอีกครั้ง';

  @override
  String get conversationDetailReconnecting => 'กำลังเชื่อมต่อใหม่...';

  @override
  String get conversationDetailOffline =>
      'คุณกำลังดูข้อความที่บันทึกไว้ เชื่อมต่ออีกครั้งเพื่อโหลดคำตอบล่าสุด';

  @override
  String get conversationDetailLoadingOlder => 'กำลังโหลดข้อความก่อนหน้า';

  @override
  String get conversationDetailRetryOlder => 'ลองอีกครั้ง';

  @override
  String get conversationDetailJumpToLatest => 'ไปยังข้อความล่าสุด';

  @override
  String get conversationDetailLoadErrorTitle => 'โหลดบทสนทนานี้ไม่สำเร็จ';

  @override
  String get conversationDetailLoadErrorDescription =>
      'ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get conversationDetailRetry => 'ลองอีกครั้ง';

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
  String get settingsAstrologySystemTitle => 'ระบบโหราศาสตร์';

  @override
  String get settingsNotificationsTitle => 'การแจ้งเตือน';

  @override
  String get settingsNotificationsStatusChecking => 'กำลังตรวจสอบ…';

  @override
  String get settingsNotificationsStatusEnabled => 'เปิดอยู่';

  @override
  String get settingsNotificationsStatusProvisional => 'อนุญาตชั่วคราว';

  @override
  String get settingsNotificationsStatusNotDetermined => 'ยังไม่ได้ตั้งค่า';

  @override
  String get settingsNotificationsStatusDisabled => 'ปิดอยู่';

  @override
  String get settingsNotificationsStatusUnavailable => 'ไม่พร้อมใช้งาน';

  @override
  String get westernDescription =>
      'โหราศาสตร์นิรายนะในมุมมองตะวันตกสมัยใหม่ เน้นบุคลิกเฉพาะตัว อารมณ์เชิงลึก ความสัมพันธ์ และปฏิสัมพันธ์ระหว่างดาว';

  @override
  String get westernSystemName => 'โหราศาสตร์นิรายนะ';

  @override
  String get vedicDescription =>
      'โหราศาสตร์เวท (ชโยติษ) เน้นนักษัตร ทศา วัฏจักรชีวิต และจังหวะเวลาของเรื่องสำคัญ';

  @override
  String get settingsReadingVoiceTitle => 'สไตล์คำอ่าน';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'นักเล่าเรื่องเชิงกวี';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'เลือกรูปแบบผู้เล่าที่จะถ่ายทอดคำตีความจากดวงดาวให้คุณ';

  @override
  String get settingsReadingDepthTitle => 'ความละเอียดของคำอ่าน';

  @override
  String get settingsReadingDepthBalanced => 'พอดี';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'เลือกระดับรายละเอียดทางจิตวิญญาณสำหรับการสร้างแผนที่ชีวิต';

  @override
  String get settingsJournalSecurityPinTitle => 'PIN ป้องกันบันทึก';

  @override
  String get settingsJournalSecurityPinCreate => 'สร้าง PIN';

  @override
  String get settingsJournalSecurityPinChange => 'เปลี่ยน PIN';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'สมาชิกและกระเป๋าเงิน';

  @override
  String get settingsCurrentSubscriptionTitle => 'สมาชิกปัจจุบัน';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'ฟรี (ใช้งานอยู่)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (ใช้งานอยู่)';

  @override
  String get settingsRestorePurchasesTitle => 'กู้คืนรายการซื้อ';

  @override
  String get settingsLegalsSectionTitle => 'กฎหมาย';

  @override
  String get settingsTermsAndConditionsTitle => 'ข้อกำหนดและเงื่อนไข';

  @override
  String get settingsPrivacyPolicyTitle => 'นโยบายความเป็นส่วนตัว';

  @override
  String get settingsLogoutTitle => 'ออกจากระบบ';

  @override
  String get settingsDeleteAccountTitle => 'ลบบัญชี';

  @override
  String get settingsLanguageTitle => 'ภาษา';

  @override
  String get settingsLanguageOptionEnglish => 'อังกฤษ';

  @override
  String get settingsLanguageOptionVietnamese => 'เวียดนาม';

  @override
  String get somethingWentWrong => 'เกิดข้อผิดพลาด ลองอีกครั้ง';

  @override
  String get updateSuccess => 'อัปเดตแล้ว';

  @override
  String get logoutConfirmTitle => 'ออกจากระบบก่อนไหม?';

  @override
  String get logoutConfirmDescription =>
      'คุณกลับมาเข้าสู่ระบบได้ทุกเมื่อ บันทึก คำอ่าน และเรื่องราวของคุณจะยังปลอดภัย';

  @override
  String get logoutConfirmStay => 'อยู่ต่อ';

  @override
  String get deleteAccountConfirmTitle => 'ลบบัญชีของคุณไหม?';

  @override
  String get deleteAccountConfirmDescription =>
      'บัญชีของคุณจะถูกปิดใช้งานทันทีและลบถาวรหลัง 30 วัน หากต้องการยกเลิกการลบ ให้เข้าสู่ระบบและยืนยันเปิดใช้งานอีกครั้งก่อนครบกำหนด หลัง 30 วัน คุณจะสูญเสีย:';

  @override
  String get deleteAccountJournalData => 'บันทึกและโน้ตส่วนตัวทั้งหมด';

  @override
  String get deleteAccountAskHistory => 'ประวัติคำถามทางโหราศาสตร์ทั้งหมด';

  @override
  String get deleteAccountSubscriptionData => 'ข้อมูลการสมัครสมาชิก';

  @override
  String get deleteAccountPermanently => 'ลบบัญชีในอีก 30 วัน';

  @override
  String get reactivateAccountTitle => 'เปิดใช้งานบัญชีอีกครั้งไหม?';

  @override
  String get reactivateAccountDescription =>
      'บัญชีของคุณอยู่ระหว่างรอลบ การดำเนินการต่อจะเปิดใช้บัญชีอีกครั้ง ยกเลิกคำขอลบ และหยุดนับถอยหลัง 30 วัน บันทึกและคำอ่านของคุณจะยังคงอยู่';

  @override
  String get reactivateAccountConfirm => 'เปิดใช้บัญชีและเข้าสู่ระบบ';

  @override
  String get reactivateAccountCancel => 'คงกำหนดการลบไว้';

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get deleteAccountSuccess =>
      'ปิดใช้งานบัญชีแล้ว และกำหนดลบในอีก 30 วัน';

  @override
  String get logoutSuccess => 'ออกจากระบบแล้ว';

  @override
  String get conversationLocationPermissionTitle =>
      'อนุญาตตำแหน่งเพื่อถามThe Priest';

  @override
  String get conversationLocationPermissionDescription =>
      'ตำแหน่งของคุณช่วยให้The Priestให้คำแนะนำตามพื้นที่ที่คุณอยู่ คำถามและรายละเอียดจะเก็บไว้ที่นี่ และจะยังไม่ส่งจนกว่าคุณจะอนุญาตให้เข้าถึงตำแหน่ง';

  @override
  String get conversationLocationPermissionAction => 'อนุญาตตำแหน่ง';

  @override
  String get conversationLocationSettingsDescription =>
      'Astara ยังเข้าถึงตำแหน่งไม่ได้ เปิดสิทธิ์ในการตั้งค่าแล้วกลับมาดำเนินการต่อ คำถามและรายละเอียดจะอยู่ที่นี่จนกว่าจะได้รับอนุญาต';

  @override
  String get onboardingLocationTitle => 'ก่อนเริ่มต้น';

  @override
  String get onboardingLocationDescription =>
      'เราอาจขอตำแหน่งของคุณเป็นครั้งคราวเพื่อให้คำอ่านแม่นยำขึ้น เราจะไม่แบ่งปันหรือขายตำแหน่งของคุณให้บุคคลภายนอก';

  @override
  String get onboardingLocationAllow => 'อนุญาต';

  @override
  String get onboardingLocationSkip => 'ข้ามไปก่อน';

  @override
  String get locationPermissionSettingsTitle => 'เปิดสิทธิ์เข้าถึงตำแหน่ง';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara ยังเข้าถึงตำแหน่งไม่ได้ เปิดสิทธิ์ในการตั้งค่าเพื่อให้คำอ่านสอดคล้องกับพื้นที่ที่คุณอยู่';

  @override
  String get locationPermissionSettingsOpenAction => 'เปิดการตั้งค่า';

  @override
  String get locationPermissionSettingsDismiss => 'ไว้ก่อน';

  @override
  String get notificationPermissionSettingsTitle => 'เปิดการแจ้งเตือน';

  @override
  String get notificationPermissionSettingsDescription =>
      'การแจ้งเตือนของ Astara ปิดอยู่ เปิดในการตั้งค่าเพื่อรับข่าวสารล่าสุด';

  @override
  String get notificationPermissionSettingsOpenAction => 'เปิดการตั้งค่า';

  @override
  String get rectificationScreenTitle => 'ปรับเวลาเกิด';

  @override
  String get rectificationIntroParagraph1 =>
      'เวลาเกิดที่แม่นยำช่วยให้ดวงกำเนิดและแผนที่ชีวิตของคุณตรงขึ้น';

  @override
  String get rectificationIntroParagraph2 =>
      'AI ของเราเปรียบเทียบเหตุการณ์สำคัญที่ผ่านมาในชีวิต เพื่อประมาณเวลาเกิดที่สอดคล้องกับข้อมูลที่มีมากที่สุด';

  @override
  String get rectificationIntroPromoFirstFree =>
      'ปรับเวลาเกิดครั้งแรกฟรี ไม่มีค่าใช้จ่าย';

  @override
  String get rectificationIntroStartButton => 'เริ่ม';

  @override
  String get rectificationScreeningStepLabel => 'ขั้นตอน 1/2: ข้อมูลเบื้องต้น';

  @override
  String get rectificationScreeningTitle => 'คุณรู้เวลาเกิดไหม?';

  @override
  String get rectificationScreeningSubtitle =>
      'ข้อมูลนี้ช่วยให้ AI เลือกแนวทางวิเคราะห์ที่เหมาะสม';

  @override
  String get rectificationScreeningRangeTitle => 'รู้เพียงช่วงเวลา';

  @override
  String get rectificationScreeningRangeFromLabel => 'ตั้งแต่';

  @override
  String get rectificationScreeningRangeToLabel => 'ถึง';

  @override
  String get rectificationScreeningRangeError =>
      'ช่วงเวลาต้องมากกว่า 0 และไม่เกิน 4 ชั่วโมง';

  @override
  String get rectificationScreeningNoteAdd => 'เพิ่มหมายเหตุ';

  @override
  String get rectificationScreeningNoteHide => 'ซ่อนหมายเหตุ';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'เช่น แม่บอกว่าฉันเกิดช่วงเที่ยง ประมาณ 11 โมงถึงบ่ายโมง';

  @override
  String get rectificationScreeningContinueButton => 'ดำเนินการต่อ';

  @override
  String get rectificationQaStepLabel => 'ขั้นตอน 2/2: ข้อมูลเพิ่มเติม';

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
  String get rectificationQaPriestSubtitle => 'กำลังวิเคราะห์ดวงกำเนิดของคุณ';

  @override
  String get rectificationQaComposerPlaceholder => 'กรอกคำตอบของคุณ...';

  @override
  String get rectificationQaWaitingLabel => 'The Priestกำลังอ่านดวงของคุณ';

  @override
  String get rectificationQaQuotaExhausted =>
      'คุณใช้สิทธิ์ปรับเวลาเกิดของเดือนนี้แล้ว กลับมาใหม่เดือนหน้าเพื่อปรับเวลาเกิดอีกครั้ง';

  @override
  String get rectificationQaUpgradeRequired =>
      'คุณใช้สิทธิ์ปรับเวลาเกิดฟรีของบัญชีนี้แล้ว อัปเกรดเป็น Pro เพื่อปรับเวลาเกิดอีกครั้ง';

  @override
  String get rectificationQaResultLabel => 'ผลเบื้องต้น';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'ลัคนา: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'ใช้ผลนี้';

  @override
  String get rectificationQaResultSkipButton => 'ข้าม';

  @override
  String get rectificationApplySheetTimeLabel => 'เวลาเกิดที่เลือก';

  @override
  String get rectificationApplySheetWarning =>
      'คุณเปลี่ยนเวลาที่เลือกได้ภายใน 2 วัน หลังจากนั้นดวงจะถูกล็อก และต้องเริ่มปรับเวลาเกิดใหม่หากต้องการแก้ไข';

  @override
  String get rectificationApplySheetWarningHighlight => '2 วัน';

  @override
  String get rectificationApplySheetConfirmButton => 'ยืนยันและใช้ผล';

  @override
  String get rectificationApplySheetBackButton => 'ย้อนกลับ';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 ปลดล็อกแผนที่ชีวิตแล้ว! คุณมีเวลา 2 วันในการเปลี่ยนไปใช้ตัวเลือกอื่นฟรี';

  @override
  String get rectificationSwapCountdownLabel => 'เวลาที่เหลือสำหรับแก้ไข';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days วัน';
  }

  @override
  String get rectificationSwapExplanation =>
      'คุณยังอยู่ในช่วง 2 วันที่เปลี่ยนตัวเลือกได้ฟรี หากต้องการปรับเพิ่มเติม เลือกตัวเลือกอื่นด้านล่าง:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return 'ความเชื่อมั่น $score%';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'ใช้ตัวเลือกใหม่';

  @override
  String get rectificationSwapRectifyAgainPrompt => 'หรืออยากเริ่มใหม่?';

  @override
  String get rectificationSwapRectifyAgainLink => 'ปรับเวลาเกิดอีกครั้ง';

  @override
  String get currentSubscriptionTitle => 'สมาชิกของคุณ';

  @override
  String get currentSubscriptionSubtitle => 'จัดการแพ็กเกจและดูสิทธิ์ที่ได้รับ';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro รายเดือน';

  @override
  String get currentSubscriptionPlanYearly => 'Pro รายปี';

  @override
  String get currentSubscriptionStatusActive => 'ใช้งานอยู่';

  @override
  String get currentSubscriptionStatusGracePeriod => 'ช่วงผ่อนผัน';

  @override
  String get currentSubscriptionStatusBillingRetry =>
      'กำลังลองเรียกเก็บเงินอีกครั้ง';

  @override
  String get currentSubscriptionStatusExpired => 'หมดอายุ';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'ต่ออายุครั้งถัดไป: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'หมดอายุวันที่: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ เดือน';

  @override
  String get currentSubscriptionPerYear => '/ ปี';

  @override
  String get currentSubscriptionThanks =>
      'สิทธิ์ Pro ของคุณพร้อมใช้งานเต็มรูปแบบ ขอบคุณที่เป็นส่วนหนึ่งของ Astara';

  @override
  String get currentSubscriptionIncludedFeatures => 'ฟีเจอร์ที่รวมใน PRO';

  @override
  String get currentSubscriptionPurchased =>
      'คุณเป็นสมาชิก Pro แล้ว ปลดล็อกทุกฟีเจอร์พรีเมียมแล้ว';

  @override
  String get vedicProUnlimitedAudioReadings => 'คำอ่านเสียงจากโหรเวทไม่จำกัด';

  @override
  String get vedicProDeepBirthChartInsights => 'คำอ่านดวงกำเนิดเชิงลึก';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'รับความช่วยเหลือและคำแนะนำจากโหรก่อน';

  @override
  String get vedicProAdFreeEnvironment => 'ใช้งานแบบไม่มีโฆษณา';

  @override
  String get vedicProEncryptedJournalBackup =>
      'สำรองและซิงก์บันทึกออฟไลน์แบบเข้ารหัส';

  @override
  String get journalSignInToReset => 'เข้าสู่ระบบเพื่อรีเซ็ต';

  @override
  String get journalResetSuccessTitle => 'รีเซ็ต PIN แล้ว';

  @override
  String get journalResetSuccessDescription =>
      'PIN ใหม่พร้อมใช้งานแล้ว ใช้ PIN นี้เปิดบันทึกได้เลย';

  @override
  String get journalResetSuccessSettingsDescription =>
      'อัปเดต PIN บันทึกแล้ว ใช้ PIN ใหม่เมื่อปลดล็อกบันทึกครั้งต่อไป';

  @override
  String get journalBackToSettings => 'กลับไปที่การตั้งค่า';

  @override
  String get userNotAuthenticated => 'ยังไม่ได้ยืนยันตัวตนผู้ใช้';

  @override
  String get commonSendFailedRetry => 'ส่งไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get commonSending => 'กำลังส่ง';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
      one: '1 วัน',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมง',
      one: '1 ชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'กู้คืนสิทธิ์เข้าถึงคำอ่าน';

  @override
  String get recoverCosmicAccessDescription =>
      'เคยซื้อ Pro ด้วยบัญชี App Store นี้หรือบนอุปกรณ์เก่าไหม? แตะด้านล่างเพื่อกู้คืนและยืนยันรายการซื้อ';

  @override
  String get synastryWindowOneYear => '1 ปีข้างหน้า';

  @override
  String get synastryWindowThreeYears => '± 3 ปี';

  @override
  String get synastryWindowSevenYears => '7 ปีข้างหน้า';

  @override
  String get synastryEmptyProfiles =>
      'เพิ่มคนที่ต้องการเทียบดวงเพื่อค้นพบความเข้ากันได้';

  @override
  String get synastryAddProfile => 'เพิ่มคนเทียบดวง';

  @override
  String get synastryIntentLabel => 'รูปแบบความสัมพันธ์';

  @override
  String get synastryIntentLove => 'ความรัก';

  @override
  String get synastryIntentFriendship => 'มิตรภาพ';

  @override
  String get synastryIntentPartnership => 'หุ้นส่วน';

  @override
  String get synastrySubmit => 'สำรวจความเข้ากันได้';

  @override
  String synastryRemaining(int count) {
    return 'คำอ่านที่เหลือ: $count';
  }

  @override
  String get synastryScreenTitle => 'ความเข้ากันได้ของดวง';

  @override
  String get synastryScreenSubtitle =>
      'เปรียบเทียบดวงกำเนิดสองดวงตามหลักกุณฑลีมิลาน เพื่อสำรวจรูปแบบความเข้ากันได้ระหว่างคุณ';

  @override
  String get synastryOwnChartLabel => 'ดวงของคุณ';

  @override
  String get synastryPartnerChartLabel => 'ดวงของอีกฝ่าย';

  @override
  String get synastryAddChartAction => 'เพิ่ม';

  @override
  String get synastryFeatureCompatibilityPoints => 'คะแนนความเข้ากันได้';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'มุมกุมของดาว';

  @override
  String get synastryFeatureKarmicBonding =>
      'ตัวบ่งชี้สายสัมพันธ์ทางจิตวิญญาณและกรรม';

  @override
  String get synastryFeatureSealedRemedies =>
      'คำแนะนำทางโหราศาสตร์จากThe Priestในซองจดหมาย';

  @override
  String get synastryHistoryTitle => 'คนที่คุณเคยเทียบดวงด้วย';

  @override
  String synastryProfileCapFree(int count) {
    return 'คุณเพิ่มโปรไฟล์ครบ $count โปรไฟล์แล้ว (ฟรี)';
  }

  @override
  String get synastryProfileCapUpgrade => 'อัปเกรดเป็น Pro';

  @override
  String synastryProfileCapPro(int count) {
    return 'คุณเพิ่มโปรไฟล์ครบ $count โปรไฟล์แล้ว (Pro)';
  }

  @override
  String get synastryReadingPendingLabel => 'กำลังโหลด';

  @override
  String get synastryBirthDateHint => 'วว / ดด / ปปปป';

  @override
  String get synastryBirthTimeHint => 'ชช : นน';

  @override
  String get synastryWindowLabel => 'ช่วงเวลาของคำอ่าน';

  @override
  String get synastrySheetTitle => 'เพิ่มคนใหม่';

  @override
  String get synastrySheetSubtitle =>
      'กรอกข้อมูลเกิดให้ถูกต้องเพื่อคำนวณความเข้ากันได้ตามหลักอัษฏกูฏอย่างแม่นยำ';

  @override
  String get synastryBirthDateLabel => 'วันเกิด';

  @override
  String get synastryBirthTimeLabel => 'เวลาเกิด';

  @override
  String get synastrySaveProfile => 'บันทึกคนเทียบดวง';

  @override
  String get synastryPendingTitle => 'กำลังวิเคราะห์ความเข้ากันได้...';

  @override
  String get synastryPendingSubtitle =>
      'The Priestกำลังอ่านและเชื่อมโยงข้อมูลเพื่อเตรียมคำอ่านเฉพาะคุณ อาจใช้เวลาสักครู่!';

  @override
  String get synastryPendingPreparationTitle => 'กำลังรวบรวมข้อมูล';

  @override
  String get synastryPendingPreparationDescription =>
      'กำลังเปรียบเทียบข้อมูลความเข้ากันได้';

  @override
  String get synastryPendingPreparationDescription2 =>
      'กำลังจัดระเบียบข้อมูลของคุณทั้งสอง';

  @override
  String get synastryPendingPreparationDescription3 =>
      'กำลังนำดวงทั้งสองมาเทียบกัน';

  @override
  String get synastryPendingPreparationDescription4 =>
      'กำลังเตรียมข้อมูลสำหรับคำอ่าน';

  @override
  String get synastryPendingNarrativeTitle => 'กำลังอ่านความเข้ากันได้ของคุณ';

  @override
  String get synastryPendingNarrativeDescription =>
      'กำลังเชื่อมโยงองค์ประกอบของคำอ่าน';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'กำลังสำรวจจุดที่คุณเชื่อมโยงกัน';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'กำลังดูความเหมือนและความต่าง';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'กำลังพิจารณาวิธีที่คุณสัมพันธ์กัน';

  @override
  String get synastryPendingFinalizationTitle => 'ใกล้เสร็จแล้ว';

  @override
  String get synastryPendingFinalizationDescription =>
      'ผลของคุณจะถูกบันทึกไว้ในการแจ้งเตือน';

  @override
  String get synastryPendingLeaveHint => 'คุณออกจากหน้านี้และกลับมาภายหลังได้';

  @override
  String get welcomeToPro => 'ยินดีต้อนรับสู่ Astara Pro';

  @override
  String get synastryViewLabel => 'ดูดวงสัมพันธ์';

  @override
  String get lifeAspectUnlockReadingButton => 'ปลดล็อกคำอ่านฉบับเต็ม';

  @override
  String get synastryLockedUnlockButton => 'ปลดล็อกจดหมายฉบับเต็ม';

  @override
  String get synastryLettersScreenTitle => 'จดหมาย';

  @override
  String get synastryLettersEmpty =>
      'ยังไม่มีจดหมายความเข้ากันได้ เริ่มต้นได้ที่ดวงสัมพันธ์';

  @override
  String get synastryLettersErrorTitle => 'โหลดจดหมายของคุณไม่สำเร็จ';

  @override
  String get synastryLettersErrorDescription =>
      'ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get synastryLettersRetry => 'ลองอีกครั้ง';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'จดหมายความเข้ากันได้ — $intent กับ $name';
  }

  @override
  String get synastryLetterStateSealed => 'ยังไม่เปิดซอง';

  @override
  String get synastryLetterStateOpened => 'เปิดแล้ว';

  @override
  String get synastryLetterStateLocked =>
      'แพ็กเกจของคุณหมดอายุแล้ว อัปเกรดอีกครั้งเพื่อปลดล็อกจดหมายนี้';

  @override
  String get synastryResultScreenTitle => 'ผลดวงสัมพันธ์';

  @override
  String get synastryResultSealedTitle => 'แตะเพื่อเปิดคำอ่านของคุณ';

  @override
  String get synastryResultSealedSubtitle =>
      'ค้นพบสิ่งที่ดวงดาวบอกเกี่ยวกับสายสัมพันธ์ของคุณ';

  @override
  String get synastryResultOpenErrorTitle => 'เปิดจดหมายนี้ไม่สำเร็จ';

  @override
  String get synastryReadingScreenTitle => 'จดหมายความเข้ากันได้ในซองปิดผนึก';

  @override
  String get synastryReadingTabOverview => 'ภาพรวม';

  @override
  String get synastryReadingTabScore => 'คะแนนความเข้ากันได้';

  @override
  String get synastryReadingHighlightsHeading => 'ประเด็นเด่นจากคำอ่าน';

  @override
  String get synastryReadingKootaHeading => 'รายละเอียดอัษฏกูฏ (8 กูฏ)';

  @override
  String get synastryReadingLockedTitle => 'จดหมายนี้ถูกล็อก';

  @override
  String get synastryReadingLockedDescription =>
      'อัปเกรดเป็น Pro เพื่ออ่านจดหมายความเข้ากันได้นี้อีกครั้ง';

  @override
  String get synastryReadingTightConjunctionsHeading => 'มุมกุมที่ใกล้ชิด';

  @override
  String get synastryReadingOverviewLabel => 'ภาพรวมดวงสัมพันธ์ทางโหราศาสตร์';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'ลัคนาของคุณอยู่ใน$signA\nลัคนาของ$partnerName อยู่ใน$signB';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return 'ความสัมพันธ์ระหว่างดาวเจ้าลัคนาของคุณกับ$partnerName: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'ดาวเจ้าเรือนเดียวกัน';

  @override
  String get synastryLordRelationshipFriend => 'ดาวเจ้าเรือนเป็นมิตรกัน';

  @override
  String get synastryLordRelationshipEnemy => 'ดาวเจ้าเรือนเป็นศัตรูกัน';

  @override
  String get synastryLordRelationshipNeutral => 'ดาวเจ้าเรือนเป็นกลางต่อกัน';

  @override
  String get synastryReadingLagnaSameSign => 'ลัคนาราศีเดียวกัน';

  @override
  String get synastryReadingLunarMansionsHeading => 'เส้นทางกลุ่มดาวจันทรคติ';

  @override
  String get synastryDashaTagSupportive => 'ส่งเสริม';

  @override
  String get synastryDashaTagNeutral => 'เป็นกลาง';

  @override
  String get synastryDashaTagCaution => 'ควรระวัง';

  @override
  String get synastryDashaJourneyThisYear => 'เส้นทางความสัมพันธ์ของคุณในปีนี้';

  @override
  String get synastryDashaLevelMajor => 'หลัก';

  @override
  String get synastryDashaLevelSub => 'ย่อย';

  @override
  String get synastryDashaLevelSubSub => 'ย่อยระดับเล็ก';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เหตุการณ์',
      one: '1 เหตุการณ์',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'เข้มข้นเป็นพิเศษ';

  @override
  String get synastryConjunctionStrengthStrong => 'แรงดึงดูดสูง';

  @override
  String get synastryConjunctionStrengthModerate => 'อิทธิพลสม่ำเสมอ';

  @override
  String get synastrySubmissionSuccess => 'สร้างโปรไฟล์แล้ว';

  @override
  String get synastryKootaSocialArchetype => 'ลักษณะทางสังคม';

  @override
  String get synastryKootaMutualAttractionType => 'รูปแบบแรงดึงดูดระหว่างกัน';

  @override
  String get synastryKootaLunarFortuneCycle => 'วัฏจักรโชคตามจันทร์';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'ความเข้ากันได้ทางสัญชาตญาณ';

  @override
  String get synastryKootaMentalRapport => 'ความเข้าใจกันทางความคิด';

  @override
  String get synastryKootaTemperamentGroup => 'กลุ่มอุปนิสัย';

  @override
  String get synastryKootaMoonSignHarmony => 'ความกลมกลืนของราศีจันทร์';

  @override
  String get synastryKootaElementalChannel => 'ช่องทางธาตุ';

  @override
  String get synastryKootaUnknown => 'ปัจจัยความเข้ากันได้';

  @override
  String get contentReadingLoadFailedTitle => 'โหลดคำอ่านของคุณไม่สำเร็จ';

  @override
  String get contentReadingLoadFailedDescription =>
      'เกิดข้อผิดพลาด ลองอีกครั้ง';

  @override
  String get tryAgain => 'ลองอีกครั้ง';

  @override
  String get calendarPersonalPhases => 'ช่วงจังหวะเฉพาะคุณ';

  @override
  String get calendarPersonalIntervals => 'ช่วงเวลาเฉพาะคุณดั้งเดิม';

  @override
  String get calendarMuhurtaWindows => 'ช่วงเวลาตามจุดประสงค์';

  @override
  String calendarQuoteOmittedHours(int count) {
    return 'ไม่ได้รวมช่วงเวลา $count ช่วงในข้อความอ้างอิง';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return 'ไม่ได้รวมระยะเวลา $count ช่วงในข้อความอ้างอิง';
  }

  @override
  String get onboardingUnknownTimeWarningTitle =>
      'ดำเนินการต่อโดยไม่มีเวลาเกิดไหม?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'คุณสามารถดำเนินการต่อได้เลย แล้วค่อยหาและยืนยันเวลาเกิดในวัฏจักรเพื่อปลดล็อกแผนที่ชีวิตของคุณ';

  @override
  String get onboardingUnknownTimeAgree => 'ยอมรับ';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'หาเวลาเกิด';

  @override
  String get nakshatraAshwini => 'Ashwini (การเยียวยา & การฟื้นฟู)';

  @override
  String get nakshatraBharani => 'Bharani (การอุ้มชู & การเปลี่ยนแปลง)';

  @override
  String get nakshatraKrittika => 'Krittika (การตัด & การชำระล้าง)';

  @override
  String get nakshatraRohini => 'Rohini (การเติบโต & ความอุดมสมบูรณ์)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (การแสวงหา & การค้นพบ)';

  @override
  String get nakshatraArdra => 'Ardra (พายุ & การเปลี่ยนแปลง)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (การฟื้นฟู & การกลับคืน)';

  @override
  String get nakshatraPushya => 'Pushya (การบำรุงเลี้ยง & การเติบโต)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (การโอบกอด & การผูกพัน)';

  @override
  String get nakshatraMagha => 'Magha (ราชศักดิ์ & บรรพบุรุษ)';

  @override
  String get nakshatraPurvaPhalguni =>
      'Purva Phalguni (ความสุข & ความสร้างสรรค์)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (ความเป็นหุ้นส่วน & ความมุ่งมั่น)';

  @override
  String get nakshatraHasta => 'Hasta (ทักษะ & ฝีมือช่าง)';

  @override
  String get nakshatraChitra => 'Chitra (ความงาม & ความเจิดจ้า)';

  @override
  String get nakshatraSwati => 'Swati (ความเป็นอิสระ & เสรีภาพ)';

  @override
  String get nakshatraVishakha => 'Vishakha (ความทะเยอทะยาน & ความสำเร็จ)';

  @override
  String get nakshatraAnuradha => 'Anuradha (มิตรภาพ & ความอุทิศตน)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (ความเป็นผู้นำ & อำนาจ)';

  @override
  String get nakshatraMula => 'Mula (รากเหง้า & ต้นกำเนิด)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (ความแน่วแน่ & ชัยชนะ)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (ความอดทน & ชัยสำเร็จ)';

  @override
  String get nakshatraShravana => 'Shravana (การฟัง & การเรียนรู้)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (ความมั่งคั่ง & จังหวะ)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (การเยียวยา & ความลึกลับ)';

  @override
  String get nakshatraUttaraBhadrapada =>
      'Uttara Bhadrapada (ความลึกซึ้ง & ปัญญา)';

  @override
  String get nakshatraRevati => 'Revati (ความรุ่งเรือง & การคุ้มครอง)';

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
