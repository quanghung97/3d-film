// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get splashTagline => 'Vedic wisdom, personally yours';

  @override
  String get appTitle => 'Astara';

  @override
  String get homeTitle => 'होम';

  @override
  String get homeViewPaywall => 'सदस्यता विकल्प देखें';

  @override
  String homeGreeting(String name) {
    return 'नमस्ते, $name!';
  }

  @override
  String get homeGreetingFallback => 'नमस्ते!';

  @override
  String get homeUpcomingPlay => 'चलाएँ';

  @override
  String get homeUpcomingTitle => 'आगामी घटना';

  @override
  String get homeChatWithPriest => 'The Priest से बात करें';

  @override
  String get homeUpcomingTransitsEmpty =>
      'अगले 3 महीनों में कोई बड़ा गोचर नहीं है।';

  @override
  String get homeUpcomingTransitsLoadFailed =>
      'आपके आने वाले गोचर लोड नहीं हो सके। कृपया फिर कोशिश करें।';

  @override
  String get homeTransitOrbitLabel => 'गोचर की समयरेखा';

  @override
  String get homeTransitOrbitToday => 'अभी';

  @override
  String get homeTransitOrbitTimingPast => 'बीता हुआ';

  @override
  String get homeTransitOrbitTimingOngoing => 'जारी';

  @override
  String get homeTransitOrbitTimingFuture => 'आने वाला';

  @override
  String get homeTransitOrbitViewDetail => 'विवरण देखें';

  @override
  String get homeTransitOrbitAsk => 'इस गोचर के बारे में पूछें';

  @override
  String homeTransitHouseLabel(int house) {
    return 'भाव $house';
  }

  @override
  String get homeTransitMilestoneEntry => 'प्रवेश';

  @override
  String get homeTransitMilestoneExact => 'सटीक';

  @override
  String get homeTransitMilestoneExit => 'निकास';

  @override
  String homeTransitChartHeader(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'vedic': 'वैदिक कुंडली',
      'other': 'निरयण ज्योतिष कुंडली',
    });
    return 'कुंडली से संबंध · $_temp0';
  }

  @override
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  ) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'aspect': 'दृष्टि',
      'ingress': 'घटना',
      'event': 'घटना',
      'other': '$source',
    });
    return '$planet, $sign में है और $_temp0 के ज़रिए भाव $house से जुड़ा है।';
  }

  @override
  String homeTransitChartTier(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'महादशा',
      'antar': 'अंतर्दशा',
      'praty': 'प्रत्यंतर्दशा',
      'other': 'अवधि',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'अवधि',
      'antar': 'उप-अवधि',
      'praty': 'लघु अवधि',
      'other': 'अवधि',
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
      other: 'भाव $houses का स्वामी',
      one: 'भाव $houses का स्वामी',
    );
    return '$_temp0';
  }

  @override
  String homeTransitChartNatalHouse(int house) {
    return 'जन्म के समय स्थिति: भाव $house';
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
      'direct': 'सीधा',
      'indirect': 'अप्रत्यक्ष',
      'other': 'कुंडली से',
    });
    return '$planet के $sign, भाव $house में गोचर के दौरान $lord ($tier) के ज़रिए $_temp0 संबंध।';
  }

  @override
  String homeTransitChartHouseTheme(int house, String theme) {
    return 'भाव $house: $theme';
  }

  @override
  String get homeTransitOrbitDetailPeriod => 'अवधि';

  @override
  String get homeTransitOrbitDetailAstroNoteTitle =>
      'यह आपके लिए क्यों मायने रखता है';

  @override
  String get copy => 'कॉपी करें';

  @override
  String homeTransitOrbitActiveIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अगले $count दिन सक्रिय',
      one: 'अगले 1 दिन सक्रिय',
    );
    return '$_temp0';
  }

  @override
  String homeTransitOrbitActiveAt(String time) {
    return '$time पर सक्रिय';
  }

  @override
  String get homeTransitOrbitDetailAskPriest => 'The Priest से पूछें';

  @override
  String homeTransitTitle(String planet, String position) {
    return '$position में $planet';
  }

  @override
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  ) {
    return '$planet ने $fromSign से $toSign में प्रवेश किया।';
  }

  @override
  String transitDetailEventMovementSignUnknown(String planet, String toSign) {
    return '$planet ने $toSign में प्रवेश किया।';
  }

  @override
  String transitDetailEventMovementRetrograde(String planet, String sign) {
    return '$planet, $sign में वक्री हुआ।';
  }

  @override
  String transitDetailEventMovementDirect(String planet, String sign) {
    return '$planet, $sign में फिर मार्गी हुआ।';
  }

  @override
  String transitDetailEventMovementUnknown(String planet, String sign) {
    return '$planet, $sign में है और गोचर के नए दौर से गुज़र रहा है।';
  }

  @override
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet अभी $sign में है, जिससे $focus से जुड़े पहलू इस राशि के संदर्भ में सामने आते हैं।';
  }

  @override
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  ) {
    return '$planet ने $fromPosition से $toPosition में प्रवेश किया। यह गोचर के एक संदर्भ से दूसरे में जाने को दिखाता है।';
  }

  @override
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  ) {
    return '$planet अब $nakshatra में गोचर कर रहा है। इस स्थिति से $focus से जुड़े पहलुओं की अभिव्यक्ति में एक और रंग जुड़ता है।';
  }

  @override
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  ) {
    return '$nakshatra का स्वामी $ruler है, इसलिए $ruler का प्रभाव $planet के गोचर में एक और परत जोड़ता है।';
  }

  @override
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  ) {
    return '$planet, $nakshatra के चरण $division में है। इससे नक्षत्र के भीतर इस प्रभाव की अभिव्यक्ति और स्पष्ट होती है।';
  }

  @override
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  ) {
    return '$planet ने $fromNakshatra नक्षत्र से $toNakshatra में प्रवेश किया।';
  }

  @override
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  ) {
    return '$planet ने $toNakshatra नक्षत्र में प्रवेश किया।';
  }

  @override
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet ने $sign में $fromNakshatra से $toNakshatra में प्रवेश किया। गोचर उसी राशि में बना हुआ है, लेकिन अब $focus से जुड़े पहलुओं में $toNakshatra का रंग दिखाई देता है।';
  }

  @override
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  ) {
    return '$planet अब $sign में $toNakshatra नक्षत्र में है। इसलिए $focus से जुड़े पहलू इस नक्षत्र के स्वभाव के ज़रिए व्यक्त हो रहे हैं।';
  }

  @override
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  ) {
    return '$toNakshatra का स्वामी $ruler है, इसलिए $ruler का प्रभाव इस गोचर की अभिव्यक्ति में एक और परत जोड़ता है।';
  }

  @override
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  ) {
    return '$planet अब $toNakshatra के चरण $pada में है। इससे इस नक्षत्र के प्रभाव की अभिव्यक्ति और स्पष्ट होती है।';
  }

  @override
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  ) {
    return '$planet, $nakshatra के चरण $fromPada से चरण $toPada में गया।';
  }

  @override
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  ) {
    return '$planet ने $nakshatra के चरण $toPada में प्रवेश किया।';
  }

  @override
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  ) {
    return '$planet ने $nakshatra के भीतर चरण बदला।';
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
    return '$planet, $sign में $nakshatra के चरण $fromPada से चरण $toPada में गया। यह उसी नक्षत्र के भीतर एक सूक्ष्म बदलाव है, जिससे $focus से जुड़े पहलुओं की अभिव्यक्ति बदलती है।';
  }

  @override
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  ) {
    return '$planet अब $sign में $nakshatra के एक नए चरण में है। नक्षत्र बदले बिना यह स्थिति $focus से जुड़े पहलुओं की अभिव्यक्ति को और स्पष्ट करती है।';
  }

  @override
  String get transitDetailEventGuidance =>
      'इस बदलाव को उन पहलुओं पर सोचने का अवसर मानें, जिन्हें यह ग्रह सामने ला रहा है।';

  @override
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting की $houseवीं दृष्टि $aspectedSign में स्थित $aspected पर पड़ रही है। यह दृष्टि $aspecting और $aspected से जुड़े पहलुओं को सीधे जोड़ती है।';
  }

  @override
  String homeTransitTimingHours(int count) {
    return 'अगले $count घंटे सक्रिय';
  }

  @override
  String get transitDetailClose => 'गोचर का विवरण बंद करें';

  @override
  String get transitDetailWesternNorthNode => 'उत्तर चंद्र नोड';

  @override
  String get transitDetailWesternSouthNode => 'दक्षिण चंद्र नोड';

  @override
  String get transitDetailFocusSun =>
      'उद्देश्य, जीवन ऊर्जा और खुद को व्यक्त करना';

  @override
  String get transitDetailFocusMoon => 'भावनाएँ, सुरक्षा और आपकी प्रतिक्रिया';

  @override
  String get transitDetailFocusMercury =>
      'सोच, बातचीत और जानकारी को समझने का तरीका';

  @override
  String get transitDetailFocusVenus =>
      'रिश्ते, तालमेल और वे बातें जिन्हें आप अहमियत देते हैं';

  @override
  String get transitDetailFocusMars =>
      'प्रेरणा, कदम उठाना और अपनी ऊर्जा का इस्तेमाल';

  @override
  String get transitDetailFocusJupiter => 'विकास, मान्यताएँ और अर्थ की तलाश';

  @override
  String get transitDetailFocusSaturn =>
      'ज़िम्मेदारी, सीमाएँ और वे चीज़ें जिन्हें ध्यान से बनाना है';

  @override
  String get transitDetailFocusRahu =>
      'महत्वाकांक्षा, ध्यान और वे अनुभव जो आपको आकर्षित करते हैं';

  @override
  String get transitDetailFocusKetu =>
      'छोड़ना, अनासक्ति और वह जो जाना-पहचाना हो चुका है';

  @override
  String get transitDetailFocusUranus =>
      'बदलाव, आज़ादी और कुछ अलग करने की ज़रूरत';

  @override
  String get transitDetailFocusNeptune =>
      'अंतर्ज्ञान, आदर्श और वह जो अभी पूरी तरह स्पष्ट नहीं है';

  @override
  String get transitDetailFocusPluto => 'कायापलट, शक्ति और गहरा बदलाव';

  @override
  String get transitDetailFocusUnknown =>
      'वे पहलू जिन्हें यह ग्रह सामने ला रहा है';

  @override
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  ) {
    return '$planet का $sign में गोचर जारी है।';
  }

  @override
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ने $sign में प्रवेश किया है, जिससे $focus से जुड़े पहलू एक नए संदर्भ में सामने आते हैं।';
  }

  @override
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet ने $sign में प्रवेश किया है। इससे $focus से जुड़े पहलुओं को एक नया संदर्भ मिलता है।';
  }

  @override
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign में वक्री हुआ है, जिससे $focus से जुड़े पहलुओं पर फिर गौर करने का अवसर मिलता है।';
  }

  @override
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign में वक्री हुआ है, जिससे $focus से जुड़े पहलू फिर से ध्यान में आते हैं और उन पर गहराई से गौर किया जा सकता है।';
  }

  @override
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign में फिर मार्गी हुआ है। यह $focus से जुड़े पहलुओं के लिए एक नया दौर दर्शाता है।';
  }

  @override
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet, $sign में फिर मार्गी हुआ है, जिससे $focus से जुड़े पहलू एक नए दौर में प्रवेश करते हैं।';
  }

  @override
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  ) {
    return '$planet अब भी $sign में गोचर कर रहा है। $focus से जुड़े पहलू उसी राशि के संदर्भ में बने रहते हैं, लेकिन गोचर का ज़ोर बदल रहा है।';
  }

  @override
  String get transitDetailEventGuidanceRetrograde =>
      'क्या इस विषय में कुछ ऐसा है जिस पर अभी और ध्यान से दोबारा गौर करना चाहिए?';

  @override
  String get transitDetailEventGuidanceDirect =>
      'क्या इस विषय में कुछ ऐसा है जिसे लेकर अब आगे बढ़ने की तैयारी महसूस होती है?';

  @override
  String get transitDetailEventGuidanceWesternWithinSign =>
      'क्या इसी व्यापक विषय में आपको कोई हल्का बदलाव नज़र आता है?';

  @override
  String get transitDetailEventGuidanceVedicNakshatra =>
      'ध्यान दें कि ग्रह के नए नक्षत्र में जाने पर ज़ोर कैसे बदलता है।';

  @override
  String get transitDetailEventGuidanceVedicPada =>
      'इस विषय की किस छोटी बात पर थोड़ा और ध्यान देना चाहिए?';

  @override
  String transitDetailEventGuidanceUnknown(String focus) {
    return 'ध्यान दें कि इस दौर में $focus से जुड़े पहलू किस तरह अलग ढंग से सामने आ सकते हैं।';
  }

  @override
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting का प्रभाव $aspectedSign में स्थित $aspected तक पहुँच रहा है। $aspecting से जुड़े विकास, विश्वास और अर्थ के पहलू, $aspected से जुड़ी भावनाओं और भीतर की प्रतिक्रियाओं से मिलते हैं।';
  }

  @override
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting की नौवीं दृष्टि $aspectedSign में स्थित $aspected पर पड़ रही है। $aspecting से जुड़े विकास, विश्वास और अर्थ के पहलू, $aspected से जुड़ी भावनाओं और भीतर की प्रतिक्रियाओं की ओर निर्देशित हैं।';
  }

  @override
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  ) {
    return '$castingFocus से जुड़े पहलू, $receivingFocus से जुड़े पहलुओं के साथ मिलकर असर डाल रहे हैं।';
  }

  @override
  String get transitDetailAspectGuidanceJupiterMoon =>
      'क्या व्यापक नज़रिया आपकी भावनाओं को और साफ़ समझने में मदद कर सकता है?';

  @override
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के प्रभाव एक साथ आ रहे हैं। यह संबंध दोनों ग्रहों से जुड़े पहलुओं को एक ही समय पर अधिक प्रमुख बनाता है।';
  }

  @override
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के बीच सहयोगी संबंध है। दोनों ग्रहों से जुड़े पहलू मिलकर काम करते हैं और सकारात्मक कदमों के लिए जगह बनाते हैं।';
  }

  @override
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के बीच तनावपूर्ण संबंध है। दोनों ग्रहों से जुड़े पहलुओं के अंतर साफ़ होते हैं और अधिक सक्रिय प्रतिक्रिया की ज़रूरत पड़ सकती है।';
  }

  @override
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के बीच सामंजस्यपूर्ण संबंध है। दोनों ग्रहों से जुड़े पहलू अधिक सहजता से एक-दूसरे का साथ देते हैं।';
  }

  @override
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के प्रभाव आमने-सामने हैं। यह संबंध दोनों पक्षों को साफ़ देखने और उनके बीच संतुलन बनाने की ज़रूरत सामने लाता है।';
  }

  @override
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting और $aspectedSign में स्थित $aspected के बीच ऐसा संबंध है जिसमें तालमेल आसानी से नहीं बैठता। दोनों ग्रहों से जुड़े पहलुओं को बेहतर साथ काम करने के लिए कुछ बदलाव की ज़रूरत हो सकती है।';
  }

  @override
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  ) {
    return '$aspectingSign में स्थित $aspecting, $aspectedSign में स्थित $aspected से जुड़ा है। यह संबंध दोनों ग्रहों से जुड़े पहलुओं को एक साथ सामने लाता है।';
  }

  @override
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected) {
    return 'जब $aspecting का प्रभाव $aspected तक पहुँचता है, तो अभी कौन-सा पहलू सबसे प्रमुख लगता है?';
  }

  @override
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected) {
    return 'जब $aspecting और $aspected से जुड़े पहलू एक साथ सामने आते हैं, तो किस बात पर आपका अधिक ध्यान जाना चाहिए?';
  }

  @override
  String get transitDetailReadingLabel => 'इस गोचर का अर्थ';

  @override
  String get transitDetailGuidanceLabel => 'एक छोटा-सा सुझाव';

  @override
  String homeTransitTimingMinutes(int count) {
    return 'अगले $count मिनट सक्रिय';
  }

  @override
  String get homeTransitTimingEnded => 'अभी समाप्त हुआ';

  @override
  String get astrologyPlanetSun => 'सूर्य';

  @override
  String get astrologyPlanetMoon => 'चंद्रमा';

  @override
  String get astrologyPlanetMercury => 'बुध';

  @override
  String get astrologyPlanetVenus => 'शुक्र';

  @override
  String get astrologyPlanetMars => 'मंगल';

  @override
  String get astrologyPlanetJupiter => 'बृहस्पति';

  @override
  String get astrologyPlanetSaturn => 'शनि';

  @override
  String get astrologyPlanetRahu => 'राहु';

  @override
  String get astrologyPlanetKetu => 'केतु';

  @override
  String get astrologyPlanetUranus => 'यूरेनस';

  @override
  String get astrologyPlanetNeptune => 'नेपच्यून';

  @override
  String get astrologyPlanetPluto => 'प्लूटो';

  @override
  String get astrologyPlanetUnknown => 'एक खगोलीय पिंड';

  @override
  String get vedicZodiacSignMesha => 'मेष';

  @override
  String get vedicZodiacSignVrishabha => 'वृषभ';

  @override
  String get vedicZodiacSignMithuna => 'मिथुन';

  @override
  String get vedicZodiacSignKarka => 'कर्क';

  @override
  String get vedicZodiacSignSimha => 'सिंह';

  @override
  String get vedicZodiacSignKanya => 'कन्या';

  @override
  String get vedicZodiacSignTula => 'तुला';

  @override
  String get vedicZodiacSignVrishchika => 'वृश्चिक';

  @override
  String get vedicZodiacSignDhanu => 'धनु';

  @override
  String get vedicZodiacSignMakara => 'मकर';

  @override
  String get vedicZodiacSignKumbha => 'कुंभ';

  @override
  String get vedicZodiacSignMeena => 'मीन';

  @override
  String get vedicZodiacSignUnknown => 'उसकी राशि';

  @override
  String get purvaBhadrapadaNakshatra =>
      'Purva Bhadrapada (तीव्रता & रूपांतरण)';

  @override
  String get zodiacSignAries => 'मेष';

  @override
  String get zodiacSignTaurus => 'वृषभ';

  @override
  String get zodiacSignGemini => 'मिथुन';

  @override
  String get zodiacSignCancer => 'कर्क';

  @override
  String get zodiacSignLeo => 'सिंह';

  @override
  String get zodiacSignVirgo => 'कन्या';

  @override
  String get zodiacSignLibra => 'तुला';

  @override
  String get zodiacSignScorpio => 'वृश्चिक';

  @override
  String get zodiacSignSagittarius => 'धनु';

  @override
  String get zodiacSignCapricorn => 'मकर';

  @override
  String get zodiacSignAquarius => 'कुंभ';

  @override
  String get zodiacSignPisces => 'मीन';

  @override
  String get zodiacSignUnknown => 'उसकी राशि';

  @override
  String get homeRectificationCtaTitle => 'जन्म समय सुधार';

  @override
  String get homeRectificationCtaSubtitle => 'अपना जन्म समय अपडेट करें';

  @override
  String get homeRectificationQuotaBlockedTitle =>
      'इस महीने जन्म समय सुधार का कोई मौका नहीं बचा';

  @override
  String homeRectificationQuotaBlockedDescription(String time, String date) {
    return 'आप इस महीने जन्म समय सुधार का मौका इस्तेमाल कर चुके हैं। आप $date को $time पर फिर अपना जन्म समय सुधार सकेंगे।';
  }

  @override
  String get notificationScreenTitle => 'मुहरबंद जवाब';

  @override
  String get notificationScreenEmpty => 'अभी कोई मुहरबंद जवाब नहीं है';

  @override
  String get notificationNew => 'नया';

  @override
  String notificationElapsedMinutes(int count) {
    return '$count मिनट';
  }

  @override
  String notificationElapsedHours(int count) {
    return '$count घंटे';
  }

  @override
  String notificationElapsedDays(int count) {
    return '$count दिन';
  }

  @override
  String notificationElapsedWeeks(int count) {
    return '$count हफ़्ते';
  }

  @override
  String notificationElapsedMonths(int count) {
    return '$count महीने';
  }

  @override
  String notificationElapsedYears(int count) {
    return '$count साल';
  }

  @override
  String get notificationDetailBannerLabel => 'सूचना का विवरण';

  @override
  String get notificationDetailClose => 'बंद करें';

  @override
  String routeNotFound(String route) {
    return 'नहीं मिला: $route';
  }

  @override
  String get lifeMap => 'जीवन मानचित्र';

  @override
  String lifeMapHouseNumber(int number) {
    return 'भाव $number';
  }

  @override
  String get chartLifeCyclesTitle => 'जीवन चक्र';

  @override
  String chartCycleLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'महादशा',
      'antar': 'अंतर्दशा',
      'other': 'प्रत्यंतर्दशा',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'अवधि',
      'antar': 'उप-अवधि',
      'other': 'लघु अवधि',
    });
    String _temp2 = intl.Intl.selectLogic(mode, {
      'vedic': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get chartCyclesUnavailable =>
      'अभी जीवन चक्र का कोई डेटा उपलब्ध नहीं है।';

  @override
  String get chartCycleLevelUnavailable =>
      'इस चक्र स्तर का कोई डेटा उपलब्ध नहीं है।';

  @override
  String chartCycleTitle(String planet, String level) {
    return '$planet $level';
  }

  @override
  String chartCycleRemainingDuration(String duration) {
    return '$duration बाकी';
  }

  @override
  String chartCycleStartsInDuration(String duration) {
    return '$duration में शुरू होगा';
  }

  @override
  String chartCycleYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '1 साल',
    );
    return '$_temp0';
  }

  @override
  String chartCycleMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String chartCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleAskPriest => 'The Priest से पूछें';

  @override
  String get chartCycleAskPriestDescription =>
      'इस जीवन चक्र के बारे में पूछें और The Priest से मार्गदर्शन पाएँ।';

  @override
  String chartCycleQuestionLevel(String mode, String tier) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'maha': 'महादशा',
      'antar': 'अंतर्दशा',
      'other': 'प्रत्यंतर्दशा',
    });
    String _temp1 = intl.Intl.selectLogic(tier, {
      'maha': 'अवधि',
      'antar': 'उप-अवधि',
      'other': 'लघु अवधि',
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
    return '$dateRange की $period मुझे कैसे प्रभावित करती है?';
  }

  @override
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  ) {
    return '$majorPeriod में $dateRange की $period मुझे कैसे प्रभावित करती है?';
  }

  @override
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  ) {
    return '$majorPeriod की $subPeriod में $dateRange की $period मुझे कैसे प्रभावित करती है?';
  }

  @override
  String chartCycleRemainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String chartCycleStartsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन में शुरू होगा',
      one: '1 दिन में शुरू होगा',
    );
    return '$_temp0';
  }

  @override
  String get chartCycleEnded => 'समाप्त';

  @override
  String chartCycleElapsedPercent(int percent) {
    return '$percent% बीत चुका है';
  }

  @override
  String chartCycleRemainingPercent(int percent) {
    return '$percent% बाकी है';
  }

  @override
  String get chartLifeMapHousesTab => '12 भाव';

  @override
  String get chartLifeMapPlanetsTab => '9 ग्रह';

  @override
  String chartLifeMapPlanetPosition(String sign, String degree, String house) {
    return '$sign  $degree · $house';
  }

  @override
  String chartLifeMapNakshatra(String name, String pada) {
    return 'नक्षत्र: $name (चरण $pada)';
  }

  @override
  String chartLifeMapLunarMansion(String name, String quarter) {
    return 'चंद्र नक्षत्र: $name (चरण $quarter)';
  }

  @override
  String get chartLifeMapPlanetsEmpty =>
      'अभी ग्रहों की स्थितियाँ उपलब्ध नहीं हैं।';

  @override
  String get lifeMapChartEmpty => 'अभी कुंडली का विवरण उपलब्ध नहीं है।';

  @override
  String get lifeMapChartFailure => 'आपकी कुंडली का विवरण लोड नहीं हो सका।';

  @override
  String get lifeMapChartValueUnavailable => '—';

  @override
  String get lifeMapBasicInfoFailure =>
      'यह व्याख्या लोड नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String houseDetailEyebrow(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'आपका पहला भाव',
      '2': 'आपका दूसरा भाव',
      '3': 'आपका तीसरा भाव',
      '4': 'आपका चौथा भाव',
      '5': 'आपका पाँचवाँ भाव',
      '6': 'आपका छठा भाव',
      '7': 'आपका सातवाँ भाव',
      '8': 'आपका आठवाँ भाव',
      '9': 'आपका नौवाँ भाव',
      '10': 'आपका दसवाँ भाव',
      '11': 'आपका ग्यारहवाँ भाव',
      '12': 'आपका बारहवाँ भाव',
      'other': 'आपका भाव',
    });
    return '$_temp0';
  }

  @override
  String get houseDetailZodiacLabel => 'राशि';

  @override
  String get houseDetailPlanets => 'इस भाव में ग्रह';

  @override
  String houseDetailAskPriestDescription(String house) {
    return 'अपनी कुंडली के $house के बारे में पूछें और The Priest से मार्गदर्शन पाएँ';
  }

  @override
  String houseDetailKeywords(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'पहचान · रूप-रंग · जीवन की राह',
      '2': 'मूल्य · संसाधन · सुरक्षा',
      '3': 'बातचीत · सीखना · जुड़ाव',
      '4': 'जड़ें · घर · अपनापन',
      '5': 'रचनात्मकता · प्रेम · खुशी',
      '6': 'दिनचर्या · काम · खुशहाली',
      '7': 'साझेदारी · सहयोग · प्रतिबद्धता',
      '8': 'कायापलट · नज़दीकी · साझा संसाधन',
      '9': 'मान्यताएँ · खोज · उच्च शिक्षा',
      '10': 'दिशा · करियर · ज़िम्मेदारी',
      '11': 'दोस्ती · समुदाय · आकांक्षाएँ',
      '12': 'भीतर की दुनिया · एकांत · छोड़ देना',
      'other': 'आपकी निजी जन्म कुंडली',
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
      'populated': 'जिसमें $planets ग्रह हैं',
      'empty': 'जिसमें कोई ग्रह नहीं है',
      'other': 'जिसमें ग्रहों का डेटा उपलब्ध नहीं है',
    });
    return 'मेरी जन्म कुंडली में $sign का $house, $_temp0, किस बात को प्रमुखता से दिखा रहा है?';
  }

  @override
  String get houseDetailPlanetsEmpty => 'इस भाव में कोई ग्रह नहीं है।';

  @override
  String get houseDetailPlanetsUnavailable =>
      'इस भाव के ग्रहों का डेटा अभी उपलब्ध नहीं है।';

  @override
  String get houseDetailUnknownHouse => 'भाव का विवरण';

  @override
  String get houseDetailDirect => 'मार्गी';

  @override
  String get houseDetailRetrograde => 'वक्री';

  @override
  String houseDetailSubtitle(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1': 'पहचान और दुनिया से मिलने का आपका तरीका',
      '2': 'मूल्य और आपके बनाए संसाधन',
      '3': 'बातचीत और रोज़मर्रा के जुड़ाव',
      '4': 'जड़ें और आपके भीतर का घर',
      '5': 'रचनात्मकता और आपकी खुशी',
      '6': 'रोज़ की लय और अपना ख़याल',
      '7': 'साझेदारी और सार्थक जुड़ाव',
      '8': 'कायापलट और भीतर छिपी बातें',
      '9': 'मान्यताएँ और नज़रिए का विस्तार',
      '10': 'दिशा और दुनिया में आपकी जगह',
      '11': 'समुदाय और भविष्य की उम्मीदें',
      '12': 'भीतर की दुनिया और छोड़ देना',
      'other': 'आपकी जन्म कुंडली को करीब से जानें',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockMeaning(String house) {
    String _temp0 = intl.Intl.selectLogic(house, {
      '1':
          'पहला भाव पहचान, मौजूदगी और आपकी शुरुआत करने के तरीके से जुड़ा है। यह आपको गौर करने का अवसर देता है कि आप खुद को कैसे व्यक्त करते हैं और नए अनुभवों को कैसे अपनाते हैं।',
      '2':
          'दूसरा भाव निजी संसाधनों, मूल्यों और सुरक्षा की भावना से जुड़ा है। यह सोचने का एक तरीका देता है कि आप क्या बनाते हैं, सँभालते हैं और किसे अहम मानते हैं।',
      '3':
          'तीसरा भाव सीखने, बातचीत और आस-पास के लोगों से जुड़ाव से संबंधित है। यह ध्यान दिलाता है कि आप रोज़मर्रा में विचारों का आदान-प्रदान कैसे करते हैं और अपनी बात कैसे रखते हैं।',
      '4':
          'चौथा भाव घर, जड़ों और भावनात्मक आधार से जुड़ा है। यह अपनेपन और उस निजी जगह पर सोचने का अवसर देता है जहाँ आपको सहारा महसूस होता है।',
      '5':
          'पाँचवाँ भाव रचनात्मकता, स्नेह और आनंद से जुड़ा है। यह देखने का एक नज़रिया देता है कि आप खुद को कैसे व्यक्त करते हैं, खेलते हैं और सार्थक लगने वाली चीज़ों से जुड़ते हैं।',
      '6':
          'छठा भाव दिनचर्या, काम और देखभाल से जुड़ा है। यह गौर करने का अवसर देता है कि छोटी आदतें आपकी खुशहाली और ज़िम्मेदारियों में कैसे मदद करती हैं।',
      '7':
          'सातवाँ भाव करीबी साझेदारी और सहयोग से जुड़ा है। यह ध्यान दिलाता है कि आप दूसरों से कैसे मिलते हैं, समझौते कैसे करते हैं और अलग ज़रूरतों में संतुलन कैसे रखते हैं।',
      '8':
          'आठवाँ भाव गहरे बदलाव, साझा संसाधनों और छिपी बातों से जुड़ा है। यह भरोसे, नज़दीकी और बदलाव के दौरान आपके विकास पर सोचने की जगह देता है।',
      '9':
          'नौवाँ भाव मान्यताओं, उच्च शिक्षा और व्यापक नज़रिए से जुड़ा है। यह सोचने का अवसर देता है कि अनुभव आपके नज़रिए और अर्थ की समझ को कैसे आकार देते हैं।',
      '10':
          'दसवाँ भाव दिशा, ज़िम्मेदारी और सार्वजनिक जीवन से जुड़ा है। यह आपके योगदान और समय के साथ चुनी गई राह को समझने का नज़रिया देता है।',
      '11':
          'ग्यारहवाँ भाव दोस्ती, समुदाय और साझा आकांक्षाओं से जुड़ा है। यह उन लोगों और उम्मीदों पर सोचने का अवसर देता है जो आपको व्यापक दुनिया से जोड़ते हैं।',
      '12':
          'बारहवाँ भाव एकांत, भीतर की दुनिया और छोड़ देने से जुड़ा है। यह आराम, अधूरी भावनाओं और अनजाने ढर्रों पर शांत मन से सोचने की जगह देता है।',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String houseDetailMockZodiacMeaning(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'aries':
          'यह राशि पहल, साहस और सीधे अपनी बात रखने के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आप शुरुआत कैसे करते हैं और अहम बातों पर कदम कैसे उठाते हैं।',
      'taurus':
          'यह राशि स्थिरता, धैर्य और ठोस मूल्यों के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आपको स्थिर महसूस करने में क्या मदद करता है।',
      'gemini':
          'यह राशि जिज्ञासा, विचारों के आदान-प्रदान और ढलने के पहलू लाती है। इस भाव में यह आपके विचारों और बातचीत पर सोचने का अवसर देती है।',
      'cancer':
          'यह राशि देखभाल, अपनेपन और भावनात्मक यादों के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आप सुरक्षा और जुड़ाव कैसे बनाते हैं।',
      'leo':
          'यह राशि रचनात्मकता, गर्मजोशी और खुद को व्यक्त करने के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आप आत्मविश्वास और दिल से क्या साझा करते हैं।',
      'virgo':
          'यह राशि परख, व्यावहारिक देखभाल और सुधार के पहलू लाती है। इस भाव में यह उन बारीकियों और आदतों पर सोचने का अवसर देती है जो आपका साथ देती हैं।',
      'libra':
          'यह राशि संतुलन, सहयोग और निष्पक्षता के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आप अलग नज़रियों के लिए जगह कैसे बनाते हैं।',
      'scorpio':
          'यह राशि गहराई, भरोसे और कायापलट के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आप किस बात को अधिक ईमानदारी से समझने के लिए तैयार हैं।',
      'sagittarius':
          'यह राशि खोज, विश्वास और व्यापक नज़रिए के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि जानी-पहचानी सीमाओं से आगे बढ़ने में क्या मदद करता है।',
      'capricorn':
          'यह राशि ज़िम्मेदारी, व्यवस्था और धैर्य से होने वाले विकास के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि अपनी ज़रूरतों से जुड़े रहते हुए आप मज़बूत आधार कैसे बनाते हैं।',
      'aquarius':
          'यह राशि आज़ादी, समुदाय और नए नज़रियों के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि आपका अनूठापन बड़े समूह से कैसे जुड़ता है।',
      'pisces':
          'यह राशि कल्पना, संवेदनशीलता और करुणा के पहलू लाती है। इस भाव में यह सोचने का अवसर देती है कि स्वस्थ सीमाएँ रखते हुए आप सूक्ष्म भावनाओं को कैसे सुनते हैं।',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String planetDetailKeywords(String planet) {
    String _temp0 = intl.Intl.selectLogic(planet, {
      'sun': 'जीवन ऊर्जा • पहचान • उद्देश्य',
      'moon': 'भावनाएँ • सहज प्रवृत्ति • पोषण',
      'mercury': 'मन • बातचीत • सीखना',
      'venus': 'तालमेल • प्रेम • मूल्य',
      'mars': 'प्रेरणा • साहस • कदम',
      'jupiter': 'विकास • बुद्धिमत्ता • प्रचुरता',
      'saturn': 'अनुशासन • व्यवस्था • ज़िम्मेदारी',
      'rahu': 'चाहत • महत्वाकांक्षा • नई राहें',
      'ketu': 'छोड़ना • अंतर्दृष्टि • पुराने सबक',
      'uranus': 'बदलाव • मौलिकता • जागृति',
      'neptune': 'कल्पना • अंतर्ज्ञान • सपने',
      'pluto': 'कायापलट • शक्ति • पुनर्जन्म',
      'other': 'आपकी निजी जन्म कुंडली',
    });
    return '$_temp0';
  }

  @override
  String planetDetailAbout(String planet) {
    return '$planet के बारे में';
  }

  @override
  String get planetDetailPlacements => 'आपकी ग्रह स्थिति';

  @override
  String get planetDetailSign => 'राशि';

  @override
  String get planetDetailDegree => 'अंश';

  @override
  String get planetDetailHouse => 'भाव';

  @override
  String get planetDetailNakshatra => 'नक्षत्र';

  @override
  String get planetDetailPada => 'चरण';

  @override
  String get planetDetailLunarMansion => 'चंद्र नक्षत्र';

  @override
  String get planetDetailQuarter => 'चरण';

  @override
  String get planetDetailStatus => 'स्थिति';

  @override
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  ) {
    return '$mansion, $quarter पर, $house में $sign का $planet मेरी जन्म कुंडली को कैसे प्रभावित कर रहा है?';
  }

  @override
  String planetDetailAskPriestDescription(String planet) {
    return 'जानें कि $planet की स्थिति आपकी कुंडली को कैसे प्रभावित करती है और The Priest से मार्गदर्शन पाएँ';
  }

  @override
  String get overview => 'सारांश';

  @override
  String get bottomNavHome => 'होम';

  @override
  String get bottomNavAsk => 'पूछें';

  @override
  String get bottomNavCalendar => 'कैलेंडर';

  @override
  String get calendarTitle => 'कैलेंडर';

  @override
  String get calendarSubtitle => 'वैदिक मार्गदर्शन का इनबॉक्स';

  @override
  String get calendarTabPersonalized => 'निजी कैलेंडर';

  @override
  String get calendarTabJournal => 'डायरी';

  @override
  String get calendarWindowVeryLucky => 'बहुत शुभ समय';

  @override
  String get calendarWindowLucky => 'शुभ समय';

  @override
  String get calendarWindowNeutral => 'सामान्य समय';

  @override
  String get calendarWindowCaution => 'सावधानी का समय';

  @override
  String get calendarWindowBadLuck => 'कम अनुकूल समय';

  @override
  String get calendarAskPriest => 'The Priest से पूछें';

  @override
  String get calendarAskPriestCaption =>
      'अपने निजी कैलेंडर के बारे में पूछें और The Priest से मार्गदर्शन पाएँ';

  @override
  String get calendarStatusSupportive => 'सहायक';

  @override
  String get calendarStatusNeutral => 'सामान्य';

  @override
  String get calendarStatusCaution => 'सावधानी';

  @override
  String get calendarMonthLoadFailed =>
      'इस महीने का दैनिक मार्गदर्शन लोड नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get calendarPurposeContract => 'अनुबंध';

  @override
  String get calendarPurposeConstruction => 'निर्माण';

  @override
  String get calendarPurposeBusiness => 'व्यवसाय';

  @override
  String get calendarPurposeProperty => 'संपत्ति';

  @override
  String get calendarPurposeWeddings => 'शादी';

  @override
  String get calendarPurposeGrandOpening => 'भव्य उद्घाटन';

  @override
  String get calendarPurposeLongTravel => 'लंबी यात्रा';

  @override
  String get calendarPurposeLitigation => 'मुकदमा';

  @override
  String get calendarPurposeMedicalTreatment => 'इलाज';

  @override
  String get calendarPurposeStudy => 'पढ़ाई';

  @override
  String get calendarPurposeFinance => 'वित्त';

  @override
  String get calendarPurposeOther => 'अन्य';

  @override
  String get calendarMuhurtaLoadFailed =>
      'इस दिन के समय लोड नहीं हो सके। कृपया फिर कोशिश करें।';

  @override
  String get calendarMuhurtaNoLocation =>
      'लोकेशन चालू करें ताकि हम आपकी जगह के अनुसार समय निकाल सकें।';

  @override
  String get calendarMuhurtaEmpty => 'इस दिन के लिए कोई समय उपलब्ध नहीं है।';

  @override
  String get journalWriteCta => 'अपनी डायरी लिखें';

  @override
  String get bottomNavChart => 'चक्र';

  @override
  String get chartTitle => 'जीवन चक्र';

  @override
  String get chartSubtitle => 'अपनी जीवन कुंडली जानें';

  @override
  String get chartRectificationHint =>
      'अधिक सटीक जानकारी के लिए अपना जन्म समय अपडेट करें!';

  @override
  String get chartRectificationRequiredHint =>
      'जीवन मानचित्र और जीवन के पहलू देखने के लिए अपना जन्म समय अपडेट करें';

  @override
  String get chartSynastryTitle => 'कुंडली मिलान';

  @override
  String get chartSynastrySubtitle => 'जोड़े की कुंडली';

  @override
  String chartReadingWaitingFocus(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'आपकी कुंडली में ऊर्जा और खुशहाली के पहलुओं को समझ रहे हैं',
      'career': 'आपकी खूबियों और करियर की दिशा को समझ रहे हैं',
      'finance': 'पैसे और संसाधनों से आपके संबंध को समझ रहे हैं',
      'love': 'आपकी कुंडली में भावनाओं और रिश्तों के पहलुओं को समझ रहे हैं',
      'spiritual': 'अर्थ और आंतरिक विकास के पहलुओं को समझ रहे हैं',
      'other': 'आपकी जन्म कुंडली की पूरी तस्वीर को समझ रहे हैं',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingConnections(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'कुंडली के ढर्रों को आपके रोज़मर्रा के संतुलन से जोड़ रहे हैं',
      'career':
          'कुंडली के ढर्रों को काम में आगे बढ़ने के अवसरों से जोड़ रहे हैं',
      'finance':
          'कुंडली के ढर्रों को आपकी वित्तीय प्राथमिकताओं से जोड़ रहे हैं',
      'love': 'कुंडली के ढर्रों को आपके रिश्ते बनाने के तरीके से जोड़ रहे हैं',
      'spiritual':
          'कुंडली के ढर्रों को आपकी खुद को जानने की राह से जोड़ रहे हैं',
      'other': 'आपकी कुंडली के मुख्य पहलुओं को एक साथ ला रहे हैं',
    });
    return '$_temp0';
  }

  @override
  String chartReadingWaitingPreparing(String domain) {
    String _temp0 = intl.Intl.selectLogic(domain, {
      'health': 'आपकी खुशहाली का ख़याल रखने के नज़रिए जुटा रहे हैं',
      'career': 'आपके करियर के सफ़र के लिए नज़रिए जुटा रहे हैं',
      'finance': 'आपके संसाधनों को सँभालने के नज़रिए जुटा रहे हैं',
      'love': 'जुड़ाव और समझ के नज़रिए जुटा रहे हैं',
      'spiritual': 'आपकी आंतरिक यात्रा के लिए नज़रिए जुटा रहे हैं',
      'other': 'आपकी निजी व्याख्या के लिए नज़रिए जुटा रहे हैं',
    });
    return '$_temp0';
  }

  @override
  String get chartLifeAspectsTitle => 'जीवन के पहलू';

  @override
  String get bottomNavProfile => 'प्रोफ़ाइल';

  @override
  String get bottomNavFilm => 'फ़िल्म';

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
      'आपकी कुंडली फ़िल्म लोड नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get filmChartUnavailable =>
      'Film के लिए आपकी कुंडली अभी उपलब्ध नहीं है।';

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
  String get askPriestTitle => 'The Priest से पूछें';

  @override
  String askPriestRemainingToday(int remaining, int limit) {
    return 'आज $limit में से $remaining बाकी';
  }

  @override
  String get cardSelectPro => 'PRO';

  @override
  String inputCharacterCount(int count, int max) {
    return '$count/$max अक्षर';
  }

  @override
  String get loadingHide => 'लोडिंग छिपाएँ';

  @override
  String get paywallStartWithPro => 'Pro के साथ शुरू करें';

  @override
  String get paywallPlanWeekly => 'साप्ताहिक';

  @override
  String get paywallPlanMonthly => 'मासिक';

  @override
  String get paywallPlanAnnual => 'सालाना';

  @override
  String get paywallAnnualTrial => '3 दिन मुफ़्त आज़माएँ';

  @override
  String get welcomeTitle => 'स्वागत है';

  @override
  String get welcomeSubtitle => 'आपकी ज़रूरत की हर चीज़, एक आसान ऐप में।';

  @override
  String get welcomeGetStarted => 'शुरू करें';

  @override
  String get welcomeAlreadyHaveAccount => 'पहले से खाता है?';

  @override
  String get welcomeLogIn => 'लॉग इन करें';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingNext => 'आगे';

  @override
  String get onboardingGetStarted => 'शुरू करें';

  @override
  String get onboardingSlide1Title => 'The Priest से मिलें';

  @override
  String get onboardingSlide1Description =>
      'The Priest प्राचीन ज्ञान को आसान भाषा में बताते हैं। संदेश पूरी तरह समझने के लिए आपको ज्योतिष या वैदिक ज्ञान की जानकारी होना ज़रूरी नहीं है।';

  @override
  String get onboardingSlide2Title => 'अपना भाग्य जानें';

  @override
  String get onboardingSlide2Description =>
      'ग्रहों की चाल समझें और अपने जीवन, करियर और प्रेम जीवन की योजना बनाएँ';

  @override
  String get onboardingSlide3Title => 'पवित्र पत्र';

  @override
  String get onboardingSlide3Description =>
      'आपके सवालों और पसंदीदा अंदाज़ के अनुसार जवाब।';

  @override
  String get onboardingSlide4Title => 'अपना सही जन्म समय जानें';

  @override
  String get onboardingSlide4Description =>
      '“मेरे लिए ज्योतिष सही क्यों नहीं लगता?”\nशायद आपका जन्म समय सही न हो — पता लगाएँ!';

  @override
  String get onboardingSlide5Title => 'जानें, आपके भाग्य कैसे जुड़ते हैं';

  @override
  String get onboardingSlide5Description =>
      'किसी खास व्यक्ति के साथ अपना ज्योतिषीय तालमेल, भावनात्मक ढर्रे और लंबे समय की संभावनाएँ समझें।';

  @override
  String get onboardingSlide6Title => 'सितारों के साथ सही समय चुनें';

  @override
  String get onboardingSlide6Description =>
      'वैदिक मार्गदर्शन के साथ सही समय पर कदम उठाने और सबसे अच्छा अवसर पाने का आत्मविश्वास रखें।';

  @override
  String get onboardingAstrologyAlignment => 'ज्योतिषीय तालमेल';

  @override
  String onboardingStepOneOfEight(int step, int total) {
    return 'चरण $step/$total';
  }

  @override
  String get onboardingProfileTitle => 'अपने बारे में बताएँ';

  @override
  String get onboardingYourName => 'आपका नाम *';

  @override
  String get onboardingNamePlaceholder => 'अपना नाम लिखें';

  @override
  String get onboardingGender => 'लिंग *';

  @override
  String get onboardingGenderFemale => 'महिला';

  @override
  String get onboardingGenderMale => 'पुरुष';

  @override
  String get onboardingGenderOther => 'अन्य';

  @override
  String get onboardingGenderPreferNotToSay => 'बताना नहीं चाहते';

  @override
  String get onboardingContinue => 'जारी रखें';

  @override
  String get onboardingCreateBirthChart => 'अपनी जन्म कुंडली बनाएँ';

  @override
  String get onboardingCompleteFailed =>
      'आपकी प्रोफ़ाइल पूरी नहीं हो सकी। कृपया कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get onboardingConsentTitle => 'शुरू करने से पहले';

  @override
  String get onboardingConsentCardTitle => 'वैदिक ज्ञान और मार्गदर्शन';

  @override
  String get onboardingConsentDescription =>
      'Astara निरयण ज्योतिष पद्धति के आधार पर ज्योतिषीय गणनाएँ और व्याख्याएँ देता है।\n\nयह सामग्री केवल आत्मचिंतन और खुद को जानने के लिए है। ज्योतिष चिकित्सा, कानूनी या वित्तीय सलाह का विकल्प नहीं है।';

  @override
  String get onboardingConsentAcknowledgement =>
      'मैं समझता/समझती हूँ कि इन गणनाओं का इस्तेमाल कैसे होता है और निजी आध्यात्मिक मार्गदर्शन की शर्तों से सहमत हूँ।';

  @override
  String get onboardingConsentReadOur => 'हमारी';

  @override
  String get onboardingTermsOfService => 'सेवा की शर्तें';

  @override
  String get onboardingConsentAnd => ' और';

  @override
  String get onboardingPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get ahaMomentEyebrow => 'आपकी मुफ़्त ज्योतिषीय व्याख्या';

  @override
  String get ahaMomentTitle => 'आपकी पहली झलक';

  @override
  String get ahaMomentQuestionPrefix => 'प्रश्न:';

  @override
  String get ahaMomentEmpty =>
      'आपकी पहली जानकारी अभी उपलब्ध नहीं है। आप आगे बढ़कर Astara को जान सकते हैं।';

  @override
  String get ahaMomentCardTitle => 'ज्योतिषीय व्याख्या';

  @override
  String get ahaMomentContent =>
      'आपके जन्म के ठीक समय ग्रहों के संयोग ने रिश्तों और समर्पण के भाव में एक प्रभावशाली आध्यात्मिक राह की शुरुआत की।\n\nThe Priest का ज्ञान कहता है: “जिसकी आप तलाश कर रहे हैं, वह भी प्रकाश की गति से आपको तलाश रहा है।”';

  @override
  String get onboardingBirthDateTitle => 'आपका जन्म कब हुआ था?';

  @override
  String get onboardingBirthDateCardTitle => 'जन्म दिनों की किताब';

  @override
  String get onboardingAddressTitle => 'आपका जन्म कहाँ हुआ था?';

  @override
  String get onboardingAddressCityLabel => 'जन्म का शहर';

  @override
  String get onboardingAddressSearchHint => 'शहर खोजें';

  @override
  String get onboardingAddressSelect => 'चुनें';

  @override
  String get onboardingAddressSearchLoading => 'खोज रहे हैं...';

  @override
  String get onboardingAddressSearchEmpty => 'कोई शहर नहीं मिला';

  @override
  String get onboardingAddressSearchError => 'शहर लोड नहीं हो सके';

  @override
  String get onboardingBirthTimeTitle => 'क्या आपको अपना सही जन्म समय पता है?';

  @override
  String get onboardingBirthTimeKnownTitle => 'हाँ, मुझे अपना जन्म समय पता है';

  @override
  String get onboardingBirthTimeKnownDescription =>
      'सही जन्म समय से आपके लग्न और नक्षत्रों की गणना करने और पूरा इंटरैक्टिव जीवन मानचित्र खोलने में मदद मिलती है।';

  @override
  String get onboardingBirthTimeUnknownTitle =>
      'नहीं, मुझे अपना जन्म समय नहीं पता';

  @override
  String get onboardingBirthTimeUnknownDescription =>
      'आप अभी आगे बढ़ सकते हैं। अपना जीवन मानचित्र खोलने के लिए बाद में चक्र में जन्म समय पता करके लागू करें।';

  @override
  String get onboardingBirthTimePickerTitle => 'आपका जन्म कितने बजे हुआ था?';

  @override
  String get onboardingBirthTimePickerEyebrow => 'चरण 1/2: शुरुआती जाँच';

  @override
  String get onboardingBirthTimePickerDescription =>
      'आपका जन्म समय आपके लग्न और कुंडली की अन्य गणनाओं को प्रभावित करता है। अधिक सही जानकारी से अधिक सटीक व्याख्या मिलती है।';

  @override
  String get onboardingBirthTimePickerUnknownTitle =>
      'मुझे अपना जन्म समय नहीं पता';

  @override
  String get onboardingBirthTimePickerUnknownDescription =>
      'आप अभी आगे बढ़ सकते हैं और बाद में जन्म समय सुधार के ज़रिए समय और सटीक कर सकते हैं।';

  @override
  String get onboardingInterestsTitle =>
      'आपकी सबसे ज़्यादा दिलचस्पी किसमें है?';

  @override
  String get onboardingInterestsDescription =>
      'जीवन के वे क्षेत्र चुनें जिन पर आप ध्यान देना चाहते हैं। आपकी पहली मुफ़्त व्याख्या इन्हीं विकल्पों पर आधारित होगी।';

  @override
  String get onboardingInterestsPrompt =>
      'होम पर आपका मुख्य ध्यान इसी पर रहेगा।';

  @override
  String get onboardingInterestHealth => 'स्वास्थ्य';

  @override
  String get onboardingInterestCareer => 'करियर';

  @override
  String get onboardingInterestFinance => 'वित्त';

  @override
  String get onboardingInterestSpirituality => 'आध्यात्मिकता';

  @override
  String get onboardingInterestLovePartnership => 'प्रेम/साझेदारी';

  @override
  String get onboardingInterestFamily => 'परिवार';

  @override
  String get onboardingInterestFengShuiLifestyle => 'फ़ेंग शुई/जीवनशैली';

  @override
  String get onboardingReadingVoiceTitle => 'व्याख्या का अंदाज़ चुनें';

  @override
  String get onboardingReadingVoiceDigitalSoulmateTitle => 'डिजिटल हमसफ़र';

  @override
  String get onboardingReadingVoiceDigitalSoulmateDescription =>
      'सहज, अपनापन भरा और संवेदनशील';

  @override
  String get onboardingReadingVoiceWarmFriendTitle => 'दोस्ताना साथी';

  @override
  String get onboardingReadingVoiceWarmFriendDescription =>
      'बातचीत जैसा और सहायक';

  @override
  String get onboardingReadingVoicePracticalCoachTitle => 'व्यावहारिक कोच';

  @override
  String get onboardingReadingVoicePracticalCoachDescription =>
      'कदमों पर केंद्रित और सीधा';

  @override
  String get onboardingReadingVoiceClassicJyotishiTitle => 'पारंपरिक ज्योतिषी';

  @override
  String get onboardingReadingVoiceClassicJyotishiDescription =>
      'पारंपरिक वैदिक व्याख्या पर आधारित';

  @override
  String get onboardingReadingVoicePoeticStorytellerTitle =>
      'काव्यात्मक कहानीकार';

  @override
  String get onboardingReadingVoicePoeticStorytellerDescription =>
      'कहानी जैसा, गहरा और प्रतीकों से भरा';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyTitle =>
      'शुरुआती लोगों के लिए आसान';

  @override
  String get onboardingReadingVoiceBeginnerFriendlyDescription =>
      'साफ़ और सरल व्याख्या';

  @override
  String get onboardingReadingLengthTitle => 'व्याख्या कितनी विस्तृत हो?';

  @override
  String get onboardingReadingLengthBriefTitle => 'संक्षिप्त';

  @override
  String get onboardingReadingLengthBriefDescription =>
      'जल्दी समझ आने वाला सारांश';

  @override
  String get onboardingReadingLengthBalancedTitle => 'संतुलित';

  @override
  String get onboardingReadingLengthBalancedDescription =>
      'अधिक गहराई से समझें';

  @override
  String get onboardingReadingLengthPracticalCoachTitle => 'व्यावहारिक कोच';

  @override
  String get onboardingReadingLengthPracticalCoachDescription =>
      'कदमों पर केंद्रित और सीधा';

  @override
  String get onboardingTimePickerHour => 'घंटा';

  @override
  String get onboardingTimePickerMinute => 'मिनट';

  @override
  String get onboardingTimePickerPeriod => 'समय खंड';

  @override
  String get onboardingTimePickerAm => 'AM';

  @override
  String get onboardingTimePickerPm => 'PM';

  @override
  String get onboardingMonthJanuary => 'जनवरी';

  @override
  String get onboardingMonthFebruary => 'फ़रवरी';

  @override
  String get onboardingMonthMarch => 'मार्च';

  @override
  String get onboardingMonthApril => 'अप्रैल';

  @override
  String get onboardingMonthMay => 'मई';

  @override
  String get onboardingMonthJune => 'जून';

  @override
  String get onboardingMonthJuly => 'जुलाई';

  @override
  String get onboardingMonthAugust => 'अगस्त';

  @override
  String get onboardingMonthSeptember => 'सितंबर';

  @override
  String get onboardingMonthOctober => 'अक्टूबर';

  @override
  String get onboardingMonthNovember => 'नवंबर';

  @override
  String get onboardingMonthDecember => 'दिसंबर';

  @override
  String get onboardingDatePickerDay => 'दिन';

  @override
  String get onboardingDatePickerMonth => 'महीना';

  @override
  String get onboardingDatePickerYear => 'साल';

  @override
  String get loginTitle => 'साइन इन करें';

  @override
  String get loginSubtitle => 'आगे बढ़ने का तरीका चुनें।';

  @override
  String get loginWelcomeSubtitle => 'खुद को इतनी गहराई से समझें,';

  @override
  String get loginWelcomeSubtitleEmphasis => 'जितना पहले कभी नहीं समझा';

  @override
  String get loginSignUpWithApple => 'Apple से साइन अप करें';

  @override
  String get loginSignUpWithGoogle => 'Google से साइन अप करें';

  @override
  String get loginSignUpWithFacebook => 'Facebook से साइन अप करें';

  @override
  String get loginContinueWithGoogle => 'Google से जारी रखें';

  @override
  String get loginContinueWithFacebook => 'Facebook से जारी रखें';

  @override
  String get loginContinueWithApple => 'Apple से जारी रखें';

  @override
  String get loginTermsAgreement =>
      'मैं सेवा की शर्तों और गोपनीयता नीति से सहमत हूँ';

  @override
  String get loginTermsRequired => 'आगे बढ़ने के लिए कृपया शर्तें स्वीकार करें';

  @override
  String get loginFailedGeneric => 'साइन इन नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get deepenYourCosmicJourneyTitle =>
      'अपनी ज्योतिषीय यात्रा को और गहरा बनाएँ';

  @override
  String get deepenYourCosmicJourneyDescription =>
      'गहरी आध्यात्मिक गणनाएँ और दैनिक राशिफल पाएँ।';

  @override
  String get proAskPriestDaily => 'हर दिन The Priest से 8 बार पूछें';

  @override
  String get proExplorePersonalProfiles =>
      'कुल 4 सिनैस्ट्री प्रोफ़ाइल सहेजें (1 मुफ़्त + Pro के साथ 3 अतिरिक्त)';

  @override
  String get proDiscoverSynastry => 'कुंडली मिलान से रिश्तों का तालमेल जानें';

  @override
  String get proFreeBirthChartRectification =>
      'मुफ़्त जन्म समय सुधार से अपनी कुंडली और सटीक बनाएँ';

  @override
  String get lifetimeAskPriestDaily => 'हर दिन The Priest से 10 बार पूछें';

  @override
  String get lifetimeExploreProfiles => '8 तक प्रोफ़ाइल देखें';

  @override
  String get lifetimePayOnceForever => 'एक बार भुगतान करें। हमेशा खोजते रहें।';

  @override
  String get lifetimeDiscoverSynastry => 'कुंडली मिलान से गहरे जुड़ाव जानें';

  @override
  String get lifetimeFreeBirthChartRectification =>
      'मुफ़्त जन्म समय सुधार से अपनी कुंडली और सटीक बनाएँ';

  @override
  String get planTypeMonthly => 'मासिक';

  @override
  String get planTypeAnnual => 'सालाना';

  @override
  String get billedMonthly => 'हर महीने बिल';

  @override
  String get billedAnnual => 'हर साल बिल';

  @override
  String get proAstrologer => 'प्रो ज्योतिषी';

  @override
  String startWithProTrial(int days) {
    return 'Pro से शुरू करें ($days दिन का ट्रायल)';
  }

  @override
  String get trialCancelAnytime =>
      'कोई बाध्यता नहीं। सेटिंग्स में कभी भी ट्रायल रद्द करें।';

  @override
  String get continueWithFree => 'मुफ़्त में जारी रखें';

  @override
  String get paywallTitle => 'अपनी ज्योतिषीय यात्रा को और गहरा बनाएँ';

  @override
  String get paywallBenefit1Title => 'असीमित ऐक्सेस';

  @override
  String get paywallBenefit1Description => 'बिना सीमा हर सुविधा इस्तेमाल करें।';

  @override
  String get paywallBenefit2Title => 'कोई विज्ञापन नहीं';

  @override
  String get paywallBenefit2Description => 'बिना रुकावट के अनुभव का आनंद लें।';

  @override
  String get paywallBenefit3Title => 'प्राथमिकता पर सहायता';

  @override
  String get paywallBenefit3Description => 'ज़रूरत पड़ने पर जल्दी मदद पाएँ।';

  @override
  String get paywallBenefit4Title => 'पहले ऐक्सेस पाएँ';

  @override
  String get paywallBenefit4Description => 'नई सुविधाएँ सबसे पहले आज़माएँ।';

  @override
  String get paywallCta => 'सदस्यता लें';

  @override
  String paywallAnnualSavings(String amount) {
    return '$amount बचाएँ';
  }

  @override
  String get paywallRestore => 'बहाल करें';

  @override
  String get paywallPurchaseSuccess => 'सब तैयार है!';

  @override
  String get paywallPurchaseFailed =>
      'खरीदारी नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get paywallNoPurchases => 'बहाल करने के लिए कोई खरीदारी नहीं है।';

  @override
  String get apiErrorNetwork => 'इंटरनेट कनेक्शन नहीं है।';

  @override
  String get apiErrorTimeout =>
      'अनुरोध का समय खत्म हो गया। कृपया फिर कोशिश करें।';

  @override
  String get apiErrorServer => 'हमारी ओर से कुछ गड़बड़ हुई।';

  @override
  String get apiErrorUnauthorized => 'कृपया फिर साइन इन करें।';

  @override
  String get apiErrorForbidden => 'आपको यह करने की अनुमति नहीं है।';

  @override
  String get apiErrorNotFound => 'आप जो खोज रहे थे वह नहीं मिला।';

  @override
  String get apiErrorValidation => 'कृपया चिह्नित फ़ील्ड जाँचें।';

  @override
  String get apiErrorRateLimited =>
      'बहुत ज़्यादा अनुरोध हैं। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get apiErrorGeneric => 'कुछ गड़बड़ हुई।';

  @override
  String get welcomeGivingJourneyTitle => 'देने की अपनी यात्रा शुरू करें';

  @override
  String get apiErrorConflict =>
      'यह कार्रवाई मौजूदा स्थिति से मेल नहीं खाती। कृपया रीफ़्रेश करके फिर कोशिश करें।';

  @override
  String get apiErrorLocked =>
      'यह कार्रवाई कुछ समय के लिए बंद है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorAuthSessionRevoked =>
      'आपका सत्र समाप्त हो गया है। कृपया फिर साइन इन करें।';

  @override
  String get apiErrorAuthDeletionInProgress =>
      'यह खाता मिटाया जा रहा है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorAuthQuotaIdentityConflict =>
      'साइन इन का यह तरीका पहले से दूसरे खाते से जुड़ा है।';

  @override
  String get apiErrorAuthInvalidSession =>
      'यह सत्र अब मान्य नहीं है। कृपया फिर कोशिश करें।';

  @override
  String get apiErrorAuthIdentityConflict =>
      'साइन इन का यह तरीका पहले से दूसरे खाते से जुड़ा है।';

  @override
  String get apiErrorAuthAccessRestricted =>
      'आपके खाते को अभी इस सुविधा का ऐक्सेस नहीं है।';

  @override
  String get apiErrorAuthJournalLocked =>
      'बहुत बार गलत कोशिश के कारण आपकी डायरी कुछ समय के लिए लॉक है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorAuthInvalidSocialCredential =>
      'आपका सोशल साइन इन सत्यापित नहीं हो सका। कृपया फिर साइन इन करें।';

  @override
  String get apiErrorAuthSessionExpired =>
      'आपके सत्र की समय सीमा समाप्त हो गई है। कृपया फिर साइन इन करें।';

  @override
  String get apiErrorAuthSessionUnavailable =>
      'आपका सत्र अब उपलब्ध नहीं है। कृपया फिर साइन इन करें।';

  @override
  String get apiErrorAuthProviderAlreadyLinked =>
      'यह सोशल खाता पहले से दूसरे खाते से जुड़ा है।';

  @override
  String get apiErrorAuthLastSignInMethod =>
      'आप साइन इन का अपना एकमात्र तरीका हटा नहीं सकते। पहले कोई दूसरा तरीका जोड़ें।';

  @override
  String get apiErrorNoPurchases =>
      'बहाल करने के लिए आपकी कोई खरीदारी नहीं है।';

  @override
  String get apiErrorPaymentUnsupported =>
      'भुगतान का यह तरीका समर्थित नहीं है।';

  @override
  String get apiErrorPaymentInvalidReceipt =>
      'यह खरीदारी सत्यापित नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get apiErrorPaymentExpiredReceipt => 'यह खरीदारी अब सक्रिय नहीं है।';

  @override
  String get apiErrorPaymentProductMismatch =>
      'खरीदा गया उत्पाद चुनी गई योजना से मेल नहीं खाता।';

  @override
  String get apiErrorPaymentPlanNotFound =>
      'इस खरीदारी की सदस्यता योजना नहीं मिली।';

  @override
  String get apiErrorPaymentVerificationLimit =>
      'खरीदारी सत्यापित करने की बहुत ज़्यादा कोशिशें हुई हैं। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorPaymentGatewayUnavailable =>
      'भुगतान सेवा कुछ समय के लिए उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorPaymentInvalid =>
      'भुगतान की जानकारी की पुष्टि नहीं हो सकी।';

  @override
  String get apiErrorPaymentPending =>
      'आपकी खरीदारी पर अभी काम चल रहा है। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get apiErrorPaymentEntitlementFailed =>
      'आपकी खरीदारी सक्रिय नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get apiErrorSubscriptionOwnedByAnotherAccount =>
      'यह सदस्यता पहले से दूसरे खाते से जुड़ी है।';

  @override
  String get apiErrorAffirmationLimit =>
      'आप आज का सकारात्मक वाक्य दोबारा बनाने की सीमा तक पहुँच गए हैं।';

  @override
  String get apiErrorPremiumRequired =>
      'इस सुविधा के लिए Premium सदस्यता चाहिए।';

  @override
  String get apiErrorQuotaExceeded =>
      'आप मौजूदा इस्तेमाल की सीमा तक पहुँच गए हैं। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorStoryQuotaExceeded =>
      'आप अपनी कहानियों की सीमा तक पहुँच गए हैं।';

  @override
  String get apiErrorResourceNotFound =>
      'यह आइटम नहीं मिला या अब उपलब्ध नहीं है।';

  @override
  String get apiErrorInvalidResourceState =>
      'आइटम की मौजूदा स्थिति में यह कार्रवाई उपलब्ध नहीं है।';

  @override
  String get apiErrorTooManyGoals => 'आप 3 तक लक्ष्य चुन सकते हैं।';

  @override
  String get apiErrorGoalTooLong =>
      'यह लक्ष्य बहुत लंबा है। कृपया इसे छोटा करें।';

  @override
  String get apiErrorContentTooShort => 'कृपया कम से कम 50 अक्षर लिखें।';

  @override
  String get apiErrorStorage =>
      'यह फ़ाइल अपलोड या ऐक्सेस नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get apiErrorAiUnavailable =>
      'व्याख्या सेवा कुछ समय के लिए उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get apiErrorJobDispatch =>
      'यह अनुरोध शुरू नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get journalPinSetupTitle => 'नया PIN बनाएँ';

  @override
  String get journalPinSetupDescription =>
      'अपनी डायरी निजी रखने के लिए 6 अंकों का PIN चुनें।';

  @override
  String get journalPinConfirmTitle => 'अपने PIN की पुष्टि करें';

  @override
  String get journalPinConfirmDescription =>
      'सुनिश्चित करने के लिए अपना PIN फिर लिखें।';

  @override
  String get journalPinRequiredHint =>
      'हर बार डायरी खोलने पर आपका PIN ज़रूरी है।';

  @override
  String get journalPinMismatchError =>
      'PIN मेल नहीं खाते। कृपया फिर कोशिश करें।';

  @override
  String get journalPinSetupFailedError =>
      'आपका PIN सेट नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get journalPinDeleteSemantics => 'अंक मिटाएँ';

  @override
  String get journalEnterPinTitle => 'अपना PIN लिखें';

  @override
  String get journalEnterPinDescription => 'डायरी खोलने के लिए अपना PIN लिखें';

  @override
  String get journalSecureLedgerTitle => 'डायरी की सुरक्षा';

  @override
  String get journalProtectedTitle => 'आपकी डायरी सुरक्षित है';

  @override
  String get journalProtectedDescription =>
      'आपका PIN बन गया है। आपके निजी विचार अब सुरक्षित हैं।';

  @override
  String get journalProtectedCta => 'डायरी देखें';

  @override
  String get journalLockedAppBarTitle => 'ऐक्सेस रोका गया';

  @override
  String get journalLockedTitle => 'डायरी लॉक है';

  @override
  String get journalLockedCountdownLabel =>
      'बहुत बार गलत कोशिश हुई। कृपया इंतज़ार करें:';

  @override
  String get journalLockedDescription =>
      'सुरक्षा के लिए डायरी का ऐक्सेस कुछ समय के लिए लॉक है।';

  @override
  String get journalLockedBackHome => 'होम पर लौटें';

  @override
  String get journalForgotPin => 'PIN भूल गए?';

  @override
  String get journalResetPinAppBarTitle => 'डायरी का PIN रीसेट करें';

  @override
  String get journalResetPinTitle => 'अपना PIN रीसेट करें';

  @override
  String get journalResetPinDescription =>
      'नया PIN बनाने के लिए फिर साइन इन करें। आपका मौजूदा PIN बदल दिया जाएगा।';

  @override
  String get journalResetPinWarning =>
      'आपकी गोपनीयता के लिए, पुराना PIN बदले जाने के बाद वापस नहीं पाया जा सकता।';

  @override
  String get journalPinWrongError => 'गलत PIN। कृपया फिर कोशिश करें।';

  @override
  String get journalReauthAccountMismatchError =>
      'यह साइन इन दूसरे खाते का है। जिस खाते की डायरी खोलना चाहते हैं, उससे साइन इन करें।';

  @override
  String journalPinAttemptsLeft(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString कोशिशें बाकी',
      one: '1 कोशिश बाकी',
    );
    return '$_temp0';
  }

  @override
  String get journalAiOptinTitle => 'The Priest को अपनी डायरी पढ़ने दें';

  @override
  String get journalAiOptinSubtitle =>
      'आपकी लिखी बातों के अनुसार व्याख्याएँ मिलती हैं।';

  @override
  String get journalAiOptinConsentTitle =>
      'क्या The Priest को अपनी डायरी पढ़ने दें?';

  @override
  String get journalAiOptinConsentDescription =>
      'निजी व्याख्याएँ देने के लिए The Priest को अपनी डायरी पढ़ने की अनुमति दें? आप इसे कभी भी बंद कर सकते हैं।';

  @override
  String get journalAiOptinConsentAccept => 'अनुमति दें';

  @override
  String get journalAiOptinConsentDecline => 'अभी नहीं';

  @override
  String get journalChangePinTitle => 'डायरी का PIN बदलें';

  @override
  String get journalChangePinCurrentStep => 'अपना मौजूदा PIN लिखें';

  @override
  String get journalChangePinCurrentDescription =>
      'नया PIN चुनने से पहले अपनी पहचान की पुष्टि करें।';

  @override
  String get journalChangePinUpdatedTitle => 'डायरी का PIN अपडेट हुआ';

  @override
  String get journalChangePinUpdatedDescription =>
      'आपकी डायरी अब नए PIN से सुरक्षित है।';

  @override
  String get journalChangePinUpdatedCta => 'हो गया';

  @override
  String get journalChangePinMismatchError =>
      'ये PIN मेल नहीं खाते। नया PIN फिर लिखें।';

  @override
  String get journalChangePinWrongCurrentError => 'आपका मौजूदा PIN गलत है।';

  @override
  String get journalChangePinSuccess => 'आपकी डायरी का PIN बदल गया है।';

  @override
  String get journalChangePinForgotCta => 'अपना PIN भूल गए?';

  @override
  String get journalReauthExpiredError =>
      'उस साइन इन की पुष्टि में बहुत समय लगा। PIN रीसेट करने के लिए फिर साइन इन करें।';

  @override
  String get journalEmptyTitle => 'आपकी डायरी आपका इंतज़ार कर रही है।';

  @override
  String get journalEmptyDescription =>
      'अपने विचार, भावनाएँ, सपने या मन की बातें लिखें। हर प्रविष्टि आपकी निजी यात्रा का हिस्सा बनती है।';

  @override
  String get journalEmptyCta => 'अपनी डायरी में पहली बार लिखें';

  @override
  String get journalCalendarDayEmpty => 'इस दिन कोई प्रविष्टि नहीं है।';

  @override
  String get journalLockedPromptMessage =>
      'इस सुविधा का इस्तेमाल करने के लिए कृपया अपना PIN लिखें।';

  @override
  String get journalLockedPromptCta => 'PIN लिखें';

  @override
  String get journalLoadFailedMessage => 'आपकी डायरी लोड नहीं हो सकी।';

  @override
  String get journalRetryCta => 'फिर कोशिश करें';

  @override
  String get journalCalendarWeekdaySu => 'रवि';

  @override
  String get journalCalendarWeekdayMo => 'सोम';

  @override
  String get journalCalendarWeekdayTu => 'मंगल';

  @override
  String get journalCalendarWeekdayWe => 'बुध';

  @override
  String get journalCalendarWeekdayTh => 'गुरु';

  @override
  String get journalCalendarWeekdayFr => 'शुक्र';

  @override
  String get journalCalendarWeekdaySa => 'शनि';

  @override
  String get journalCalendarDayEntriesEmpty =>
      'इस दिन की कोई प्रविष्टि नहीं है।';

  @override
  String get journalComposeWriteTitle => 'डायरी लिखें';

  @override
  String get journalComposeEditTitle => 'डायरी में बदलाव करें';

  @override
  String get journalComposeSave => 'सहेजें';

  @override
  String get journalComposeTitlePlaceholder => 'शीर्षक';

  @override
  String get journalComposeBodyPlaceholder => 'अपने मन की बात लिखें...';

  @override
  String get journalDetailTitle => 'डायरी देखें';

  @override
  String get journalDetailEditCta => 'डायरी में बदलाव करें';

  @override
  String get journalDeleteConfirmTitle => 'प्रविष्टि मिटाएँ?';

  @override
  String get journalDeleteConfirmDescription =>
      'यह प्रविष्टि आपकी डायरी से हमेशा के लिए मिट जाएगी। इसे वापस नहीं लाया जा सकेगा।';

  @override
  String get journalDeleteConfirmCancelCta => 'रद्द करें';

  @override
  String get journalDeleteConfirmCta => 'मिटाएँ';

  @override
  String get journalSaveConfirmTitle => 'डायरी सहेज ली गई';

  @override
  String get journalSaveConfirmDescription =>
      'आप जब चाहें अपनी लिखी बातों को फिर पढ़ सकते हैं।';

  @override
  String get journalSaveConfirmSaveCta => 'डायरी देखें';

  @override
  String get journalSaveConfirmDiscardCta => 'सूची पर लौटें';

  @override
  String get journalCancelTitle => 'डायरी की यह प्रविष्टि छोड़ दें?';

  @override
  String get journalCancelDescription =>
      'यह प्रविष्टि छोड़ने पर आपके बिना सहेजे बदलाव खो जाएँगे।';

  @override
  String get journalCancelKeepWritingCta => 'लिखते रहें';

  @override
  String get journalCancelDiscardCta => 'प्रविष्टि छोड़ दें';

  @override
  String get journalSaveSuccessMessage => 'आपकी डायरी सहेज ली गई है।';

  @override
  String get journalBodyCannotBeEmpty =>
      'डायरी का मुख्य भाग खाली नहीं हो सकता।';

  @override
  String get journalTitleCannotBeEmpty => 'डायरी का शीर्षक खाली नहीं हो सकता।';

  @override
  String get deleteJournalLabel => 'डायरी मिटाएँ';

  @override
  String get conversationAskTitle => 'The Priest से पूछें';

  @override
  String get conversationAskDescription =>
      'मन में उठ रहे सवाल साझा करें। The Priest आपकी कुंडली देखकर समझ और मार्गदर्शन देंगे।';

  @override
  String get conversationAskPlaceholder => 'अपना सवाल पूछें...';

  @override
  String get conversationAskQuotaExhausted =>
      'आज के आपके सभी सवाल इस्तेमाल हो गए हैं। कृपया कल फिर आएँ।';

  @override
  String get conversationAskQuotaFreeExhausted =>
      'आज The Priest से पूछने के आपके सभी सवाल इस्तेमाल हो गए हैं';

  @override
  String get conversationAskQuotaUpgrade =>
      'The Priest से बात करने और अपने लिए खास मार्गदर्शन पाने के लिए Astara Pro लें।';

  @override
  String conversationAskQuota(int remaining, int total) {
    return 'आज $remaining/$total सवाल बाकी';
  }

  @override
  String get conversationAskSuggestions => 'समझ नहीं आ रहा क्या पूछें?';

  @override
  String get conversationAskSendSemantics => 'सवाल भेजें';

  @override
  String get conversationAskHistoryUnreadSemantics => 'इतिहास, अपठित जवाब';

  @override
  String get conversationFilmGuide => 'Your cosmic guide';

  @override
  String get conversationGuideTextOrMeet =>
      'अपना लक्ष्य पाने के लिए आज मुझे संदेश भेजना चाहिए या आमने-सामने मिलना चाहिए?';

  @override
  String get conversationGuideTravelOrSave =>
      'क्या मुझे जल्द यात्रा करनी चाहिए या पैसे बचाने चाहिए?';

  @override
  String get conversationGuideExReturn =>
      'क्या मेरा पूर्व साथी वापस आ सकता है?';

  @override
  String get conversationFilmMoreQuestions => 'More question';

  @override
  String get conversationHistoryTitle => 'इतिहास';

  @override
  String get conversationQuestionsTitle => 'सवाल';

  @override
  String get askLetterListTitle => 'आपके पत्र';

  @override
  String get askLetterListSubtitle => 'वैदिक मार्गदर्शन का इनबॉक्स';

  @override
  String get askLetterListToday => 'आज';

  @override
  String get askLetterListYesterday => 'कल';

  @override
  String get askLetterListEmpty => 'आपके पत्र यहाँ दिखाई देंगे।';

  @override
  String get askLetterListComposeSemantics => 'The Priest से पूछें';

  @override
  String get conversationListEmptyTitle => 'आपका मेलबॉक्स अभी खाली है।';

  @override
  String get conversationListEmptyDescription =>
      'The Priest का जवाब पाने के लिए अपना पहला सवाल भेजें।';

  @override
  String get conversationListStartAsking => 'पूछना शुरू करें';

  @override
  String get conversationSuggestionTopicGeneral => 'सामान्य';

  @override
  String get conversationSuggestionTopicSelf => 'खुद के बारे में';

  @override
  String get conversationSuggestionTopicLove => 'प्रेम';

  @override
  String get conversationSuggestionTopicSocial => 'सामाजिक';

  @override
  String get conversationSuggestionTopicWork => 'काम';

  @override
  String get conversationSuggestionGeneralUnexpectedTurns =>
      'इस हफ़्ते कौन-से अनपेक्षित मोड़ आ सकते हैं और मैं उनके लिए कैसे तैयार रहूँ?';

  @override
  String get conversationSuggestionGeneralImportantDay =>
      'आज मुझे एक ज़रूरी काम करना है। कौन-सी ऊर्जा मेरा साथ दे रही है?';

  @override
  String get conversationSuggestionGeneralPlanWeek =>
      'अपने सबसे अच्छे दिनों का पूरा लाभ लेने के लिए मैं हफ़्ते की योजना कैसे बनाऊँ?';

  @override
  String get conversationSuggestionGeneralTomorrowFocus =>
      'कल का दिन अच्छा बनाने के लिए मुझे किस एक बात पर ध्यान देना चाहिए?';

  @override
  String get conversationSuggestionGeneralWeeklyTheme =>
      'इस हफ़्ते मेरे जीवन में कौन-सा विषय प्रमुख है और मेरा ध्यान कहाँ होना चाहिए?';

  @override
  String get conversationSuggestionGeneralTurningPoints =>
      'इस साल के बचे समय में मेरे जीवन के अहम मोड़ कहाँ हैं?';

  @override
  String get conversationSuggestionGeneralMajorChoice =>
      'मैं जीवन के एक बड़े फ़ैसले पर सोच रहा/रही हूँ। इसके लिए मेरा मन सबसे साफ़ कब रहेगा?';

  @override
  String get conversationSuggestionGeneralGetaway =>
      'मेरा कहीं घूमने जाने का मन है। साल का कौन-सा समय यात्रा के लिए सबसे अच्छा है?';

  @override
  String get conversationSuggestionGeneralNewCity =>
      'मैं नए शहर में नई शुरुआत की सोच रहा/रही हूँ। क्या यह सही समय है?';

  @override
  String get conversationSuggestionGeneralOwnHome =>
      'अपने घर में बसने से पहले मुझे किन बातों पर गौर करना चाहिए?';

  @override
  String get conversationSuggestionGeneralBigPurchase =>
      'मैं एक बड़ी खरीदारी की सोच रहा/रही हूँ। अभी आगे बढ़ूँ या कुछ इंतज़ार करूँ?';

  @override
  String get conversationSuggestionGeneralRefreshLook =>
      'मैं अपने रूप-रंग में कुछ नया करना चाहता/चाहती हूँ। क्या बदलाव के लिए यह सही समय है?';

  @override
  String get conversationSuggestionGeneralGrowthChapter =>
      'मेरे जीवन के किस दौर में सबसे ज़्यादा विकास और अच्छे परिणाम की संभावना है?';

  @override
  String get conversationSuggestionGeneralRepeatingPattern =>
      'मैं बार-बार उसी स्थिति में पड़ जाता/जाती हूँ। मुझे किस ढर्रे से बाहर निकलना चाहिए?';

  @override
  String get conversationSuggestionGeneralRoughPatch =>
      'मेरा समय मुश्किल चल रहा है। हालात बेहतर करने में क्या मदद करेगा?';

  @override
  String get conversationSuggestionGeneralAnchor =>
      'अभी मेरे जीवन में बहुत कुछ बदल रहा है। मुझे स्थिरता किससे मिल सकती है?';

  @override
  String get conversationSuggestionGeneralGoodSeason =>
      'मेरे लिए सब अच्छा चल रहा है। मैं इस अच्छे दौर को कैसे सँभालूँ?';

  @override
  String get conversationSuggestionGeneralDream =>
      'कल रात का एक सपना अब भी मेरे मन में है। उसमें क्या संदेश हो सकता है?';

  @override
  String get conversationSuggestionGeneralRituals =>
      'इस हफ़्ते कौन-से छोटे अनुष्ठान या शुभ प्रतीक मेरी ऊर्जा बढ़ा सकते हैं?';

  @override
  String get conversationSuggestionGeneralYearLesson =>
      'यह साल मुझे क्या सीखने को कह रहा है?';

  @override
  String get conversationSuggestionSelfTrueSelf =>
      'रोज़ निभाई जाने वाली भूमिकाओं से परे, मैं असल में कौन हूँ?';

  @override
  String get conversationSuggestionSelfNaturalGifts =>
      'अपनी किन सहज खूबियों का मैं पूरा इस्तेमाल नहीं कर रहा/रही और कौन-सी आदतें मुझे रोकती हैं?';

  @override
  String get conversationSuggestionSelfSelfTrust =>
      'खुद पर अधिक भरोसा करने और अपनी पहचान पर टिके रहने में क्या मदद करेगा?';

  @override
  String get conversationSuggestionSelfSelfAcceptance =>
      'खुद की कुछ बातें मुझे पसंद नहीं आतीं। मैं उन्हें कैसे स्वीकार करूँ?';

  @override
  String get conversationSuggestionSelfNextGrowth =>
      'मेरे जीवन का कौन-सा क्षेत्र अब अगले विकास के लिए तैयार है?';

  @override
  String get conversationSuggestionSelfJoy =>
      'मुझे सच में खुशी किससे मिलती है और मैं उसके लिए अधिक जगह कैसे बनाऊँ?';

  @override
  String get conversationSuggestionSelfOverthinking =>
      'मैं अपने फ़ैसलों पर ज़रूरत से ज़्यादा सोचता/सोचती हूँ। आसानी से फ़ैसला कैसे करूँ?';

  @override
  String get conversationSuggestionSelfIntuition =>
      'मैं अपने अंतर्ज्ञान और डर में फ़र्क कैसे समझूँ?';

  @override
  String get conversationSuggestionSelfQuietPractice =>
      'किस तरह का शांत अभ्यास मेरे मन को सबसे अधिक सुकून देगा?';

  @override
  String get conversationSuggestionSelfCenteredTime =>
      'दिन में किस समय मैं स्वाभाविक रूप से सबसे संतुलित महसूस करता/करती हूँ?';

  @override
  String get conversationSuggestionSelfSteadyMood =>
      'मेरा मूड ऊपर-नीचे होता रहता है। रोज़ स्थिर रहने में क्या मदद करेगा?';

  @override
  String get conversationSuggestionSelfMotivation =>
      'काम करने की मेरी ऊर्जा कम हो गई है। मेरी प्रेरणा फिर कैसे जाग सकती है?';

  @override
  String get conversationSuggestionSelfLighterLoad =>
      'सभी ज़िम्मेदारियों से मैं दबा हुआ महसूस करता/करती हूँ। यह बोझ कैसे हल्का करूँ?';

  @override
  String get conversationSuggestionSelfDirection =>
      'हाल में मेरी दिशा खो गई है। कौन-सा छोटा कदम उसे फिर पाने में मदद कर सकता है?';

  @override
  String get conversationSuggestionSelfUnwind =>
      'तनाव भरे दिन के बाद आराम करने का मेरे लिए सबसे स्वस्थ तरीका क्या है?';

  @override
  String get conversationSuggestionSelfDailyRoutine =>
      'कौन-सी दिनचर्या मुझे अपना सबसे अच्छा महसूस करने में मदद करेगी?';

  @override
  String get conversationSuggestionSelfMoneyRelationship =>
      'गहराई से देखें तो पैसे के साथ मेरा रिश्ता असल में कैसा है?';

  @override
  String get conversationSuggestionSelfEmotionalNeeds =>
      'मेरी जन्म कुंडली मेरी भावनात्मक ज़रूरतों के बारे में क्या कहती है?';

  @override
  String get conversationSuggestionSelfSelfKindness =>
      'गलती होने पर मैं खुद के प्रति अधिक नरम कैसे रहूँ?';

  @override
  String get conversationSuggestionSelfSelfCare =>
      'अपना ख़याल रखने की कौन-सी आदतें मेरी कुंडली से सबसे अधिक मेल खाती हैं?';

  @override
  String get conversationSuggestionLoveDeepLove =>
      'मेरे जीवन का कौन-सा दौर गहरा प्यार पाने के लिए सबसे अनुकूल है?';

  @override
  String get conversationSuggestionLoveComingLove =>
      'क्या आने वाले महीनों में प्यार मेरे जीवन में आने वाला है?';

  @override
  String get conversationSuggestionLoveYearAhead =>
      'अगले बारह महीनों में मेरे प्रेम जीवन में क्या हो सकता है?';

  @override
  String get conversationSuggestionLoveRightPerson =>
      'सही व्यक्ति मिलने में मुझे क्या रोक रहा हो सकता है?';

  @override
  String get conversationSuggestionLoveUnnoticedFeelings =>
      'क्या मेरे आस-पास किसी के मन में मेरे लिए ऐसी भावनाएँ हैं जिन पर मैंने ध्यान नहीं दिया?';

  @override
  String get conversationSuggestionLoveNewConnection =>
      'हाल ही में मैं किसी से मिला/मिली हूँ जिसने मेरा ध्यान खींचा। क्या इस जुड़ाव को आगे जानना चाहिए?';

  @override
  String get conversationSuggestionLoveFuturePartner =>
      'क्या मेरा भावी साथी पहले से मेरे परिचितों में हो सकता है?';

  @override
  String get conversationSuggestionLoveOpenUp =>
      'मैं किसी के लिए अपनी भावनाएँ छिपा रहा/रही हूँ। अपनी बात कैसे कहूँ?';

  @override
  String get conversationSuggestionLoveDate =>
      'किस तरह की डेट पर मैं असली जुड़ाव बना सकूँगा/सकूँगी?';

  @override
  String get conversationSuggestionLovePartnerQualities =>
      'जीवनसाथी में मुझे कौन-सी खूबियाँ देखनी चाहिए?';

  @override
  String get conversationSuggestionLoveCompatibility =>
      'मैं और मेरा साथी कहाँ सहजता से मेल खाते हैं और कहाँ टकराते हैं?';

  @override
  String get conversationSuggestionLoveGrowCloser =>
      'हम और करीब आकर साथ मिलकर गहरा रिश्ता कैसे बना सकते हैं?';

  @override
  String get conversationSuggestionLoveHarmfulHabits =>
      'कौन-सी आदतें चुपचाप मेरे रिश्ते को नुकसान पहुँचा सकती हैं?';

  @override
  String get conversationSuggestionLoveSharedFuture =>
      'क्या मैं और मेरा साथी वैसा ही भविष्य चाहते हैं जैसा हम दोनों की इच्छा है?';

  @override
  String get conversationSuggestionLoveReconnect =>
      'हाल में हमारे बीच कुछ बदला हुआ लगता है। मैं अपने साथी से फिर कैसे जुड़ूँ?';

  @override
  String get conversationSuggestionLovePushPull =>
      'हमारी नज़दीकी कभी बढ़ती है, कभी घटती है। इस खिंचाव के पीछे क्या है?';

  @override
  String get conversationSuggestionLoveSharedHome =>
      'क्या हम साथ एक घर में रहने के लिए तैयार हैं?';

  @override
  String get conversationSuggestionLoveMarriage =>
      'शादी मेरी जीवन यात्रा का हिस्सा कब बन सकती है?';

  @override
  String get conversationSuggestionLovePastRelationship =>
      'मेरा पिछला रिश्ता मुझे प्यार में मेरी ज़रूरतों के बारे में क्या सिखा सकता है?';

  @override
  String get conversationSuggestionLoveBreakupHealing =>
      'रिश्ता टूटने का दर्द अब भी है। उससे उबरने में क्या मदद करेगा?';

  @override
  String get conversationSuggestionSocialSupportiveRelationships =>
      'मेरे जीवन में कौन-से रिश्ते मुझे हौसला देते हैं और कौन-से मुझे थका देते हैं?';

  @override
  String get conversationSuggestionSocialExpectations =>
      'मुझे अक्सर दूसरों से निराशा होती है। क्या मेरी उम्मीदें व्यावहारिक हैं?';

  @override
  String get conversationSuggestionSocialFirstImpression =>
      'पहली मुलाकात में लोग मुझे कैसे देखते हैं?';

  @override
  String get conversationSuggestionSocialGathering =>
      'मुझे एक मिलन समारोह का निमंत्रण मिला है। क्या वहाँ जाना अच्छा रहेगा?';

  @override
  String get conversationSuggestionSocialFriendMoney =>
      'दोस्ती को चोट पहुँचाए बिना दोस्तों के साथ पैसे के मामले कैसे सँभालूँ?';

  @override
  String get conversationSuggestionSocialAskSupport =>
      'मुझे सहारे की ज़रूरत है, लेकिन माँगना मुश्किल लगता है। बात कैसे शुरू करूँ?';

  @override
  String get conversationSuggestionSocialFamilyExpectations =>
      'परिवार ने मेरे लिए जो सोचा है वह मेरी पहचान से मेल नहीं खाता। मैं उन्हें अपनी राह कैसे बताऊँ?';

  @override
  String get conversationSuggestionSocialNewFriends =>
      'मैं नए दोस्त और आसानी से कैसे बना सकता/सकती हूँ?';

  @override
  String get conversationSuggestionSocialCompatibleFriends =>
      'किस तरह के लोगों से दोस्ती में मेरा सबसे अच्छा तालमेल बैठता है?';

  @override
  String get conversationSuggestionSocialBetterFriend =>
      'जिनकी मुझे परवाह है, उनके लिए मैं बेहतर दोस्त कैसे बनूँ?';

  @override
  String get conversationSuggestionSocialMakeAmends =>
      'एक करीबी दोस्त से मेरी अनबन हो गई है। हम बातें कैसे सुधारें?';

  @override
  String get conversationSuggestionSocialFamilyRelationship =>
      'मैं अपने परिवार के साथ रिश्ता कैसे बेहतर करूँ?';

  @override
  String get conversationSuggestionSocialRelatives =>
      'रिश्तेदारों या ससुराल वालों के साथ तनाव कैसे सँभालूँ?';

  @override
  String get conversationSuggestionSocialBoundaries =>
      'अपनों को चोट पहुँचाए बिना मैं अपनी सीमाएँ कैसे तय करूँ?';

  @override
  String get conversationSuggestionSocialLoneliness =>
      'लोगों के बीच रहते हुए भी मुझे कभी-कभी अकेलापन क्यों लगता है?';

  @override
  String get conversationSuggestionSocialExpression =>
      'मैं अपने विचार और भावनाएँ दूसरों के सामने अधिक साफ़ कैसे रखूँ?';

  @override
  String get conversationSuggestionSocialGentleRejection =>
      'कोई मुझमें दिलचस्पी दिखा रहा है, लेकिन मेरी वैसी भावनाएँ नहीं हैं। मैं नरमी से मना कैसे करूँ?';

  @override
  String get conversationSuggestionSocialCommunity =>
      'क्या किसी नए समुदाय, क्लब या समूह से जुड़ने का यह अच्छा समय है?';

  @override
  String get conversationSuggestionSocialReunion =>
      'परिवार के मिलन या पुराने दोस्तों से मिलने की योजना बनाने का अच्छा समय कब है?';

  @override
  String get conversationSuggestionSocialGiveBack =>
      'मैं अपने आस-पास के लोगों और समुदाय के लिए क्या योगदान दे सकता/सकती हूँ?';

  @override
  String get conversationSuggestionWorkCareerGrowth =>
      'इस साल करियर में आगे बढ़ने के लिए मैं क्या कर सकता/सकती हूँ?';

  @override
  String get conversationSuggestionWorkRaise =>
      'क्या वेतन बढ़ाने की बात करने का यह अच्छा समय है?';

  @override
  String get conversationSuggestionWorkMeaningfulWork =>
      'मौजूदा काम में अब उत्साह नहीं मिलता। किस तरह का काम मुझे सार्थक लगेगा?';

  @override
  String get conversationSuggestionWorkStayOrLeave =>
      'मैं नौकरी में रहने और छोड़ने के बीच उलझा/उलझी हूँ। किन बातों पर गौर करूँ?';

  @override
  String get conversationSuggestionWorkJobSearch =>
      'मेरी अगली नौकरी की तलाश आसानी से कैसे पूरी हो सकती है?';

  @override
  String get conversationSuggestionWorkBossRelationship =>
      'मैं अपने बॉस के साथ कामकाजी रिश्ता कैसे बेहतर बनाऊँ?';

  @override
  String get conversationSuggestionWorkBiggerRole =>
      'मुझे बड़ी भूमिका मिली है, लेकिन टीम की प्रतिक्रिया की चिंता है। इसे कैसे सँभालूँ?';

  @override
  String get conversationSuggestionWorkLeadership =>
      'मैं स्वाभाविक रूप से कैसा नेतृत्व करता/करती हूँ और अपनी टीम की खूबियाँ कैसे उभारूँ?';

  @override
  String get conversationSuggestionWorkHeardIdeas =>
      'काम पर मैं अपने विचारों को कैसे सुना सकूँ?';

  @override
  String get conversationSuggestionWorkCareerDirection =>
      'इस साल मेरे करियर की कुल दिशा क्या है?';

  @override
  String get conversationSuggestionWorkNaturalTalents =>
      'किस तरह का काम मेरी सहज खूबियों से मेल खाता है?';

  @override
  String get conversationSuggestionWorkOwnBoss =>
      'क्या मुझमें अपना खुद का काम चलाने की क्षमता है?';

  @override
  String get conversationSuggestionWorkBusinessLaunch =>
      'मेरे पास व्यवसाय का एक विचार है। क्या उसे शुरू करने का यह सही समय है?';

  @override
  String get conversationSuggestionWorkBusinessPartner =>
      'किसी परिचित के साथ व्यवसाय शुरू करने से पहले किन बातों पर सोचूँ?';

  @override
  String get conversationSuggestionWorkBusinessRecovery =>
      'मेरा व्यवसाय अभी धीमा चल रहा है। उसे फिर आगे बढ़ाने में क्या मदद कर सकता है?';

  @override
  String get conversationSuggestionWorkBackToSchool =>
      'क्या फिर पढ़ाई शुरू करने से मेरे करियर को वह बढ़ावा मिलेगा जिसकी मुझे तलाश है?';

  @override
  String get conversationSuggestionWorkStudyStyle =>
      'मैं अपने दिमाग के काम करने के तरीके के अनुसार कैसे पढ़ाई करूँ?';

  @override
  String get conversationSuggestionWorkExam =>
      'एक बड़ी परीक्षा आने वाली है। मैं शांत रहकर अपना सबसे अच्छा कैसे करूँ?';

  @override
  String get conversationSuggestionWorkFinancialSecurity =>
      'पैसों को लेकर अधिक सुरक्षित महसूस करने के लिए कौन-से कदम मदद करेंगे?';

  @override
  String get conversationSuggestionWorkGrowSavings =>
      'मैंने कुछ पैसे बचाए हैं। उन्हें बढ़ाने के बारे में कैसे सोचूँ?';

  @override
  String get conversationComposeDescription =>
      'अपने मन की बात साझा करें। The Priest आपकी कुंडली के आधार पर संदर्भ और मार्गदर्शन देंगे।';

  @override
  String get conversationComposePlaceholder => 'अपना सवाल लिखें...';

  @override
  String get conversationComposeQuoteLabel => 'The Priest से पूछ रहे हैं';

  @override
  String get conversationComposeQuoteDismiss => 'उद्धरण हटाएँ';

  @override
  String conversationDetailQuoteSemantics(String quote) {
    return 'उद्धृत: $quote';
  }

  @override
  String get conversationListErrorTitle => 'बातचीत लोड नहीं हो सकी।';

  @override
  String get conversationListErrorDescription =>
      'अपना कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get conversationListRetry => 'फिर कोशिश करें';

  @override
  String get conversationComposeLocationUnavailable =>
      'आपकी मौजूदा लोकेशन पता नहीं चल सकी। लोकेशन की अनुमति चालू करके फिर कोशिश करें।';

  @override
  String get conversationDetailYourLabel => 'आप';

  @override
  String get conversationDetailPriestLabel => 'The Priest';

  @override
  String get conversationDetailPriestReadingLabel => 'The Priest पढ़ रहे हैं';

  @override
  String get conversationDetailChartGuidanceLabel =>
      'संदर्भ और मार्गदर्शन के लिए आपकी कुंडली देख रहे हैं';

  @override
  String get conversationWaitingReviewingShared =>
      'आपकी साझा की गई बातों को ध्यान से देख रहे हैं';

  @override
  String get conversationWaitingUnderstandingInterest =>
      'आपके लिए अहम बातों को समझ रहे हैं';

  @override
  String get conversationWaitingConnectingInformation =>
      'आपकी दी गई जानकारी को जोड़ रहे हैं';

  @override
  String get conversationWaitingConsideringPerspectives =>
      'आपके सवाल पर अलग-अलग नज़रियों से सोच रहे हैं';

  @override
  String get conversationWaitingGatheringHighlights =>
      'मुख्य बातों को एक साथ ला रहे हैं';

  @override
  String get conversationWaitingPreparingAnswer =>
      'आपके लिए जवाब तैयार कर रहे हैं';

  @override
  String get conversationWaitingReadingChart => 'आपकी जन्म कुंडली पढ़ रहे हैं';

  @override
  String get conversationWaitingQuestionInChart =>
      'आपकी कुंडली के संदर्भ में आपका सवाल देख रहे हैं';

  @override
  String get conversationWaitingConnectingChartElements =>
      'आपकी जन्म कुंडली के तत्वों को जोड़ रहे हैं';

  @override
  String get conversationWaitingFindingChartConnections =>
      'आपकी कुंडली में संबंधित जुड़ाव खोज रहे हैं';

  @override
  String get conversationWaitingExploringChartThemes =>
      'आपकी जन्म कुंडली के प्रमुख पहलुओं को समझ रहे हैं';

  @override
  String get conversationWaitingChartAndInterest =>
      'आपकी कुंडली को आपके लिए अहम बातों से जोड़ रहे हैं';

  @override
  String get conversationWaitingChartPerspectives =>
      'आपकी जन्म कुंडली में और नज़रिए खोज रहे हैं';

  @override
  String get conversationWaitingChartConsiderations =>
      'आपकी कुंडली में गौर करने लायक बातें खोज रहे हैं';

  @override
  String get conversationWaitingDistillingUseful =>
      'आपके काम आ सकने वाली बातें निकाल रहे हैं';

  @override
  String get conversationWaitingConnectingContext =>
      'नज़रियों को आपकी स्थिति से जोड़ रहे हैं';

  @override
  String get conversationWaitingClearExplanation =>
      'समझाने का साफ़ और आसान तरीका खोज रहे हैं';

  @override
  String get conversationWaitingSummarizingGuidance =>
      'आपके लिए नज़रिए और सुझाव एक साथ ला रहे हैं';

  @override
  String get conversationWaitingConsideringSuggestions =>
      'आपकी साझा की गई बातों के अनुसार सुझाव सोच रहे हैं';

  @override
  String get conversationWaitingOrganizingAnswer =>
      'आपके जवाब की मुख्य बातें व्यवस्थित कर रहे हैं';

  @override
  String get conversationDetailIncomplete => 'अधूरा जवाब';

  @override
  String get conversationDetailGenerationFailed => 'जवाब तैयार नहीं हो सका।';

  @override
  String get conversationDetailRetryGeneration => 'फिर पूछें';

  @override
  String get conversationDetailReconnecting =>
      'फिर कनेक्ट करने की कोशिश हो रही है...';

  @override
  String get conversationDetailOffline =>
      'आप सहेजे हुए संदेश देख रहे हैं। नया जवाब लोड करने के लिए फिर कनेक्ट करें।';

  @override
  String get conversationDetailLoadingOlder => 'पुराने संदेश लोड हो रहे हैं';

  @override
  String get conversationDetailRetryOlder => 'फिर कोशिश करें';

  @override
  String get conversationDetailJumpToLatest => 'सबसे नए पर जाएँ';

  @override
  String get conversationDetailLoadErrorTitle => 'यह बातचीत लोड नहीं हो सकी।';

  @override
  String get conversationDetailLoadErrorDescription =>
      'अपना कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get conversationDetailRetry => 'फिर कोशिश करें';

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
  String get settingsAstrologySystemTitle => 'ज्योतिष पद्धति';

  @override
  String get settingsNotificationsTitle => 'सूचनाएँ';

  @override
  String get settingsNotificationsStatusChecking => 'जाँच रहे हैं…';

  @override
  String get settingsNotificationsStatusEnabled => 'चालू';

  @override
  String get settingsNotificationsStatusProvisional => 'अस्थायी अनुमति';

  @override
  String get settingsNotificationsStatusNotDetermined => 'सेट नहीं है';

  @override
  String get settingsNotificationsStatusDisabled => 'बंद';

  @override
  String get settingsNotificationsStatusUnavailable => 'उपलब्ध नहीं';

  @override
  String get westernDescription =>
      'पाश्चात्य नज़रिए से आधुनिक बनाया गया निरयण ज्योतिष। व्यक्तिगत स्वभाव, भावनात्मक गहराई, रिश्तों और ग्रहों के आपसी प्रभावों पर केंद्रित';

  @override
  String get westernSystemName => 'निरयण ज्योतिष';

  @override
  String get vedicDescription =>
      'वैदिक ज्योतिष नक्षत्रों, दशाओं, जीवन चक्रों और अहम पहलुओं के समय पर केंद्रित है';

  @override
  String get settingsReadingVoiceTitle => 'व्याख्या का अंदाज़';

  @override
  String get settingsReadingVoicePoeticStoryteller => 'काव्यात्मक कहानीकार';

  @override
  String get onboardingReadingVoiceArchetypeDescription =>
      'अपनी ज्योतिषीय व्याख्या के लिए मार्गदर्शक शैली चुनें';

  @override
  String get settingsReadingDepthTitle => 'व्याख्या की गहराई';

  @override
  String get settingsReadingDepthBalanced => 'संतुलित';

  @override
  String get onboardingLifeMapDetailLevelDescription =>
      'अपने जीवन मानचित्र में आध्यात्मिक विवरण का स्तर तय करें';

  @override
  String get settingsJournalSecurityPinTitle => 'डायरी का सुरक्षा PIN';

  @override
  String get settingsJournalSecurityPinCreate => 'PIN बनाएँ';

  @override
  String get settingsJournalSecurityPinChange => 'PIN बदलें';

  @override
  String get settingsSubscriptionWalletSectionTitle => 'सदस्यता और वॉलेट';

  @override
  String get settingsCurrentSubscriptionTitle => 'मौजूदा सदस्यता';

  @override
  String get settingsCurrentSubscriptionFreeActive => 'मुफ़्त (सक्रिय)';

  @override
  String get settingsCurrentSubscriptionProActive => 'PRO (सक्रिय)';

  @override
  String get settingsRestorePurchasesTitle => 'खरीदारी बहाल करें';

  @override
  String get settingsLegalsSectionTitle => 'कानूनी';

  @override
  String get settingsTermsAndConditionsTitle => 'नियम और शर्तें';

  @override
  String get settingsPrivacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get settingsLogoutTitle => 'लॉग आउट करें';

  @override
  String get settingsDeleteAccountTitle => 'खाता मिटाएँ';

  @override
  String get settingsLanguageTitle => 'भाषा';

  @override
  String get settingsLanguageOptionEnglish => 'अंग्रेज़ी';

  @override
  String get settingsLanguageOptionVietnamese => 'वियतनामी';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हुई, कृपया फिर कोशिश करें।';

  @override
  String get updateSuccess => 'अपडेट हो गया।';

  @override
  String get logoutConfirmTitle => 'अभी के लिए जाना चाहते हैं?';

  @override
  String get logoutConfirmDescription =>
      'आप कभी भी फिर साइन इन कर सकते हैं। आपकी डायरी, व्याख्याएँ और यात्रा सुरक्षित रहेंगी।';

  @override
  String get logoutConfirmStay => 'यहीं रहें';

  @override
  String get deleteAccountConfirmTitle => 'अपना खाता मिटाएँ?';

  @override
  String get deleteAccountConfirmDescription =>
      'आपका खाता अभी निष्क्रिय हो जाएगा और 30 दिन बाद हमेशा के लिए मिट जाएगा। उससे पहले साइन इन करके दोबारा सक्रिय करने की पुष्टि करें तो मिटाना रद्द हो जाएगा। 30 दिन बाद आप खो देंगे:';

  @override
  String get deleteAccountJournalData =>
      'डायरी की सभी निजी प्रविष्टियाँ और नोट्स';

  @override
  String get deleteAccountAskHistory => 'ज्योतिषीय सवालों का पूरा इतिहास';

  @override
  String get deleteAccountSubscriptionData => 'सदस्यता का डेटा';

  @override
  String get deleteAccountPermanently => '30 दिन में खाता मिटाएँ';

  @override
  String get reactivateAccountTitle => 'अपना खाता फिर सक्रिय करें?';

  @override
  String get reactivateAccountDescription =>
      'आपका खाता मिटाने के लिए निर्धारित है। जारी रखने पर खाता फिर सक्रिय होगा, मिटाने का अनुरोध रद्द होगा और 30 दिन की उलटी गिनती रुक जाएगी। आपकी डायरी और व्याख्याएँ उपलब्ध रहेंगी।';

  @override
  String get reactivateAccountConfirm => 'फिर सक्रिय करके साइन इन करें';

  @override
  String get reactivateAccountCancel => 'मिटाने का अनुरोध जारी रखें';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get deleteAccountSuccess =>
      'आपका खाता निष्क्रिय है और 30 दिन में मिटाने के लिए निर्धारित है।';

  @override
  String get logoutSuccess => 'आप लॉग आउट हो गए हैं।';

  @override
  String get conversationLocationPermissionTitle =>
      'The Priest से पूछने के लिए लोकेशन की अनुमति दें';

  @override
  String get conversationLocationPermissionDescription =>
      'आपकी लोकेशन से The Priest को आपकी जगह के अनुसार मार्गदर्शन देने में मदद मिलती है। आपका सवाल और उसका विवरण यहीं सहेजे हैं और लोकेशन की अनुमति देने तक भेजे नहीं जाएँगे।';

  @override
  String get conversationLocationPermissionAction => 'लोकेशन की अनुमति दें';

  @override
  String get conversationLocationSettingsDescription =>
      'Astara के लिए लोकेशन का ऐक्सेस बंद है। सेटिंग्स में इसे चालू करें, फिर आगे बढ़ने के लिए लौटें। अनुमति मिलने तक आपका सवाल और उसका विवरण यहीं रहेगा।';

  @override
  String get onboardingLocationTitle => 'शुरू करने से पहले';

  @override
  String get onboardingLocationDescription =>
      'आपकी व्याख्याओं को अधिक सटीक बनाने के लिए हम कभी-कभी लोकेशन पूछ सकते हैं। हम आपकी लोकेशन कभी किसी तीसरे पक्ष से साझा नहीं करेंगे और न ही बेचेंगे।';

  @override
  String get onboardingLocationAllow => 'अनुमति दें';

  @override
  String get onboardingLocationSkip => 'अभी छोड़ें';

  @override
  String get locationPermissionSettingsTitle => 'लोकेशन का ऐक्सेस चालू करें';

  @override
  String get locationPermissionSettingsDescription =>
      'Astara के लिए लोकेशन बंद है। सेटिंग्स में इसे चालू करें ताकि व्याख्याएँ आपकी जगह के अनुसार हों।';

  @override
  String get locationPermissionSettingsOpenAction => 'सेटिंग्स खोलें';

  @override
  String get locationPermissionSettingsDismiss => 'अभी नहीं';

  @override
  String get notificationPermissionSettingsTitle => 'सूचनाएँ चालू करें';

  @override
  String get notificationPermissionSettingsDescription =>
      'Astara की सूचनाएँ बंद हैं। नई जानकारी पाने के लिए सेटिंग्स में इन्हें चालू करें।';

  @override
  String get notificationPermissionSettingsOpenAction => 'सेटिंग्स खोलें';

  @override
  String get rectificationScreenTitle => 'जन्म समय सुधार';

  @override
  String get rectificationIntroParagraph1 =>
      'सही जन्म समय आपकी जन्म कुंडली और जीवन मानचित्र की सटीकता बढ़ाने में मदद करता है।';

  @override
  String get rectificationIntroParagraph2 =>
      'हमारा AI आपके जीवन की पिछली अहम घटनाओं की तुलना करके उपलब्ध जानकारी से सबसे अधिक मेल खाने वाले जन्म समय का अनुमान लगाता है।';

  @override
  String get rectificationIntroPromoFirstFree =>
      'आपका पहला जन्म समय सुधार पूरी तरह मुफ़्त है।';

  @override
  String get rectificationIntroStartButton => 'शुरू करें';

  @override
  String get rectificationScreeningStepLabel => 'चरण 1/2: शुरुआती जाँच';

  @override
  String get rectificationScreeningTitle => 'क्या आपको अपना जन्म समय पता है?';

  @override
  String get rectificationScreeningSubtitle =>
      'यह जानकारी AI को विश्लेषण की सही दिशा तय करने में मदद करती है।';

  @override
  String get rectificationScreeningRangeTitle => 'केवल समय का दायरा पता है';

  @override
  String get rectificationScreeningRangeFromLabel => 'से';

  @override
  String get rectificationScreeningRangeToLabel => 'तक';

  @override
  String get rectificationScreeningRangeError =>
      'समय का दायरा 0 से अधिक और अधिकतम 4 घंटे होना चाहिए।';

  @override
  String get rectificationScreeningNoteAdd => 'नोट जोड़ें';

  @override
  String get rectificationScreeningNoteHide => 'नोट छिपाएँ';

  @override
  String get rectificationScreeningNotePlaceholder =>
      'उदाहरण: माँ ने बताया था कि मेरा जन्म दोपहर के खाने के आस-पास, लगभग सुबह 11 से दोपहर 1 बजे के बीच हुआ था।';

  @override
  String get rectificationScreeningContinueButton => 'जारी रखें';

  @override
  String get rectificationQaStepLabel => 'चरण 2/2: जानकारी';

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
      'आपकी जन्म कुंडली का विश्लेषण कर रहे हैं';

  @override
  String get rectificationQaComposerPlaceholder => 'अपना जवाब लिखें...';

  @override
  String get rectificationQaWaitingLabel =>
      'The Priest आपकी कुंडली पढ़ रहे हैं';

  @override
  String get rectificationQaQuotaExhausted =>
      'इस महीने जन्म समय सुधार का आपका मौका इस्तेमाल हो गया है। अपना जन्म समय फिर सुधारने के लिए अगले महीने आएँ।';

  @override
  String get rectificationQaUpgradeRequired =>
      'आप इस खाते का मुफ़्त जन्म समय सुधार इस्तेमाल कर चुके हैं। फिर सुधारने के लिए Pro लें।';

  @override
  String get rectificationQaResultLabel => 'शुरुआती नतीजा';

  @override
  String rectificationQaResultAscendantLabel(String ascSign) {
    return 'लग्न: $ascSign';
  }

  @override
  String get rectificationQaResultApplyButton => 'लागू करें';

  @override
  String get rectificationQaResultSkipButton => 'छोड़ें';

  @override
  String get rectificationApplySheetTimeLabel => 'चुना गया जन्म समय';

  @override
  String get rectificationApplySheetWarning =>
      'आप अपना चुना हुआ समय 2 दिन के भीतर बदल सकते हैं। उसके बाद आपकी कुंडली लॉक हो जाएगी और उसे और सटीक करने के लिए नया जन्म समय सुधार शुरू करना होगा।';

  @override
  String get rectificationApplySheetWarningHighlight => '2 दिन';

  @override
  String get rectificationApplySheetConfirmButton => 'पुष्टि करके लागू करें';

  @override
  String get rectificationApplySheetBackButton => 'वापस जाएँ';

  @override
  String get rectificationApplyToastSuccess =>
      '🎉 जीवन मानचित्र खुल गया! मुफ़्त में दूसरा विकल्प चुनने के लिए आपके पास 2 दिन हैं।';

  @override
  String get rectificationSwapCountdownLabel => 'बदलाव करने के लिए बचा समय';

  @override
  String rectificationSwapCountdownValue(int days) {
    return '$days दिन';
  }

  @override
  String get rectificationSwapExplanation =>
      'आप अभी 2 दिन की मुफ़्त बदलाव अवधि में हैं। और बदलाव करना चाहें तो नीचे दूसरा विकल्प चुनें:';

  @override
  String rectificationSwapConfidenceLabel(int score) {
    return '$score% विश्वास';
  }

  @override
  String get rectificationSwapApplyNewOptionButton => 'नया विकल्प लागू करें';

  @override
  String get rectificationSwapRectifyAgainPrompt =>
      'या फिर से शुरू करना चाहते हैं?';

  @override
  String get rectificationSwapRectifyAgainLink => 'फिर जन्म समय सुधारें';

  @override
  String get currentSubscriptionTitle => 'आपकी सदस्यता';

  @override
  String get currentSubscriptionSubtitle =>
      'अपनी योजना सँभालें और उसमें शामिल सुविधाएँ देखें';

  @override
  String get currentSubscriptionPlanMonthly => 'Pro मासिक';

  @override
  String get currentSubscriptionPlanYearly => 'Pro सालाना';

  @override
  String get currentSubscriptionStatusActive => 'सक्रिय';

  @override
  String get currentSubscriptionStatusGracePeriod => 'अतिरिक्त मोहलत';

  @override
  String get currentSubscriptionStatusBillingRetry => 'भुगतान की फिर कोशिश';

  @override
  String get currentSubscriptionStatusExpired => 'समाप्त';

  @override
  String currentSubscriptionNextRenewal(String date) {
    return 'अगला नवीनीकरण: $date';
  }

  @override
  String currentSubscriptionExpiresOn(String date) {
    return 'समाप्ति की तारीख: $date';
  }

  @override
  String get currentSubscriptionPerMonth => '/ महीना';

  @override
  String get currentSubscriptionPerYear => '/ साल';

  @override
  String get currentSubscriptionThanks =>
      'आपका Pro ऐक्सेस पूरी तरह सक्रिय है। Astara का हिस्सा बनने के लिए धन्यवाद।';

  @override
  String get currentSubscriptionIncludedFeatures => 'शामिल PRO सुविधाएँ';

  @override
  String get currentSubscriptionPurchased =>
      'आप Pro सदस्य हैं। हर प्रीमियम सुविधा खुल गई है।';

  @override
  String get vedicProUnlimitedAudioReadings =>
      'असीमित ज्योतिषी ऑडियो व्याख्याएँ';

  @override
  String get vedicProDeepBirthChartInsights => 'जन्म कुंडली की गहरी व्याख्याएँ';

  @override
  String get vedicProPriorityAstrologerSupport =>
      'प्राथमिकता पर ज्योतिषी की सहायता और मार्गदर्शन';

  @override
  String get vedicProAdFreeEnvironment => 'विज्ञापन-मुक्त अनुभव';

  @override
  String get vedicProEncryptedJournalBackup =>
      'एन्क्रिप्टेड ऑफ़लाइन डायरी बैकअप और सिंक';

  @override
  String get journalSignInToReset => 'रीसेट करने के लिए साइन इन करें';

  @override
  String get journalResetSuccessTitle => 'आपका PIN रीसेट हो गया है';

  @override
  String get journalResetSuccessDescription =>
      'आपका नया PIN तैयार है। अब आप इससे अपनी डायरी खोल सकते हैं।';

  @override
  String get journalResetSuccessSettingsDescription =>
      'आपकी डायरी का PIN अपडेट हो गया है। अगली बार डायरी खोलने के लिए नया PIN इस्तेमाल करें।';

  @override
  String get journalBackToSettings => 'सेटिंग्स पर लौटें';

  @override
  String get userNotAuthenticated => 'उपयोगकर्ता की पहचान सत्यापित नहीं है';

  @override
  String get commonSendFailedRetry => 'भेजा नहीं जा सका, फिर कोशिश करें';

  @override
  String get commonSending => 'भेज रहे हैं';

  @override
  String freeSwapRemainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingHourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '1 घंटा',
    );
    return '$_temp0';
  }

  @override
  String freeSwapRemainingDaysAndHours(String days, String hours) {
    return '$days $hours';
  }

  @override
  String get recoverCosmicAccessTitle => 'ज्योतिषीय ऐक्सेस वापस पाएँ';

  @override
  String get recoverCosmicAccessDescription =>
      'क्या इस App Store खाते या पिछले डिवाइस पर पहले Pro खरीदा है? खरीदारी बहाल और सत्यापित करने के लिए नीचे टैप करें।';

  @override
  String get synastryWindowOneYear => 'अगला 1 साल';

  @override
  String get synastryWindowThreeYears => '± 3 साल';

  @override
  String get synastryWindowSevenYears => 'अगले 7 साल';

  @override
  String get synastryEmptyProfiles => 'अपना तालमेल जानने के लिए साथी जोड़ें।';

  @override
  String get synastryAddProfile => 'साथी जोड़ें';

  @override
  String get synastryIntentLabel => 'रिश्ते का उद्देश्य';

  @override
  String get synastryIntentLove => 'प्रेम';

  @override
  String get synastryIntentFriendship => 'दोस्ती';

  @override
  String get synastryIntentPartnership => 'साझेदारी';

  @override
  String get synastrySubmit => 'तालमेल जानें';

  @override
  String synastryRemaining(int count) {
    return 'बची हुई व्याख्याएँ: $count';
  }

  @override
  String get synastryScreenTitle => 'कुंडली का तालमेल';

  @override
  String get synastryScreenSubtitle =>
      'अपने बीच तालमेल के ढर्रे समझने के लिए कुंडली मिलान के सिद्धांतों से दो जन्म कुंडलियों की तुलना करें।';

  @override
  String get synastryOwnChartLabel => 'आपकी कुंडली';

  @override
  String get synastryPartnerChartLabel => 'उनकी कुंडली';

  @override
  String get synastryAddChartAction => 'जोड़ें';

  @override
  String get synastryFeatureCompatibilityPoints => 'मिलान के अंक';

  @override
  String get synastryFeaturePlanetaryConjunctions => 'ग्रहों की युतियाँ';

  @override
  String get synastryFeatureKarmicBonding =>
      'आध्यात्मिक और कर्म संबंध के संकेत';

  @override
  String get synastryFeatureSealedRemedies =>
      'The Priest के मुहरबंद The Priestय उपाय';

  @override
  String get synastryHistoryTitle => 'वे साथी जिनका मिलान आपने देखा है';

  @override
  String synastryProfileCapFree(int count) {
    return 'आप $count प्रोफ़ाइल की सीमा तक पहुँच गए हैं (मुफ़्त)।';
  }

  @override
  String get synastryProfileCapUpgrade => 'Pro लें';

  @override
  String synastryProfileCapPro(int count) {
    return 'आप $count प्रोफ़ाइल की सीमा तक पहुँच गए हैं (Pro)।';
  }

  @override
  String get synastryReadingPendingLabel => 'लोड हो रहा है';

  @override
  String get synastryBirthDateHint => 'दिन / महीना / साल';

  @override
  String get synastryBirthTimeHint => 'घंटा : मिनट';

  @override
  String get synastryWindowLabel => 'व्याख्या की समय सीमा';

  @override
  String get synastrySheetTitle => 'नया व्यक्ति जोड़ें';

  @override
  String get synastrySheetSubtitle =>
      'सटीक अष्टकूट मिलान गणना के लिए जन्म का विवरण सही भरें।';

  @override
  String get synastryBirthDateLabel => 'जन्म तारीख';

  @override
  String get synastryBirthTimeLabel => 'जन्म समय';

  @override
  String get synastrySaveProfile => 'साथी सहेजें';

  @override
  String get synastryPendingTitle => 'तालमेल का विश्लेषण हो रहा है...';

  @override
  String get synastryPendingSubtitle =>
      'The Priest आपकी निजी व्याख्या तैयार करने के लिए विवरण पढ़कर जोड़ रहे हैं। इसमें कुछ मिनट लग सकते हैं!';

  @override
  String get synastryPendingPreparationTitle => 'विवरण जुटा रहे हैं';

  @override
  String get synastryPendingPreparationDescription =>
      'आपके मिलान के डेटा की तुलना कर रहे हैं';

  @override
  String get synastryPendingPreparationDescription2 =>
      'आप दोनों का विवरण व्यवस्थित कर रहे हैं';

  @override
  String get synastryPendingPreparationDescription3 =>
      'दोनों कुंडलियों को एक साथ ला रहे हैं';

  @override
  String get synastryPendingPreparationDescription4 =>
      'आपकी व्याख्या के लिए डेटा तैयार कर रहे हैं';

  @override
  String get synastryPendingNarrativeTitle => 'आपका तालमेल पढ़ रहे हैं';

  @override
  String get synastryPendingNarrativeDescription =>
      'आपकी व्याख्या के तत्व जोड़ रहे हैं';

  @override
  String get synastryPendingNarrativeDescription2 =>
      'आपके जुड़ाव के पहलू समझ रहे हैं';

  @override
  String get synastryPendingNarrativeDescription3 =>
      'समानताएँ और अंतर देख रहे हैं';

  @override
  String get synastryPendingNarrativeDescription4 =>
      'आपके आपसी संबंध पर गौर कर रहे हैं';

  @override
  String get synastryPendingFinalizationTitle => 'आखिरी तैयारी';

  @override
  String get synastryPendingFinalizationDescription =>
      'आपका नतीजा सूचनाओं में सहेजा जाएगा';

  @override
  String get synastryPendingLeaveHint =>
      'आप यह पेज छोड़कर बाद में लौट सकते हैं।';

  @override
  String get welcomeToPro => 'Astara Pro में आपका स्वागत है';

  @override
  String get synastryViewLabel => 'कुंडली मिलान देखें';

  @override
  String get lifeAspectUnlockReadingButton => 'पूरी व्याख्या खोलें';

  @override
  String get synastryLockedUnlockButton => 'पूरा पत्र खोलें';

  @override
  String get synastryLettersScreenTitle => 'पत्र';

  @override
  String get synastryLettersEmpty =>
      'अभी कोई मिलान पत्र नहीं है। शुरुआत के लिए कुंडली मिलान देखें।';

  @override
  String get synastryLettersErrorTitle => 'आपके पत्र लोड नहीं हो सके।';

  @override
  String get synastryLettersErrorDescription =>
      'अपना कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get synastryLettersRetry => 'फिर कोशिश करें';

  @override
  String synastryLetterSealedPreview(String intent, String name) {
    return 'मिलान पत्र — $name के साथ $intent';
  }

  @override
  String get synastryLetterStateSealed => 'मुहरबंद';

  @override
  String get synastryLetterStateOpened => 'खोला गया';

  @override
  String get synastryLetterStateLocked =>
      'आपकी योजना समाप्त हो गई है। यह पत्र खोलने के लिए फिर अपग्रेड करें।';

  @override
  String get synastryResultScreenTitle => 'कुंडली मिलान का नतीजा';

  @override
  String get synastryResultSealedTitle => 'अपनी व्याख्या खोलने के लिए टैप करें';

  @override
  String get synastryResultSealedSubtitle =>
      'जानें कि सितारे आपके जुड़ाव के बारे में क्या बताते हैं।';

  @override
  String get synastryResultOpenErrorTitle => 'यह पत्र खुल नहीं सका।';

  @override
  String get synastryReadingScreenTitle => 'मुहरबंद मिलान पत्र';

  @override
  String get synastryReadingTabOverview => 'सारांश';

  @override
  String get synastryReadingTabScore => 'मिलान के अंक';

  @override
  String get synastryReadingHighlightsHeading => 'व्याख्या की मुख्य बातें';

  @override
  String get synastryReadingKootaHeading => 'अष्टकूट का विवरण (8 कूट)';

  @override
  String get synastryReadingLockedTitle => 'यह पत्र लॉक है';

  @override
  String get synastryReadingLockedDescription =>
      'यह मिलान पत्र फिर पढ़ने के लिए Pro लें।';

  @override
  String get synastryReadingTightConjunctionsHeading => 'निकट युतियाँ';

  @override
  String get synastryReadingOverviewLabel => 'ज्योतिषीय कुंडली मिलान का सारांश';

  @override
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  ) {
    return 'आपका लग्न $signA में है\n$partnerName का लग्न $signB में है';
  }

  @override
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  ) {
    return '$partnerName के साथ लग्न स्वामियों का संबंध: $relationship';
  }

  @override
  String get synastryLordRelationshipSame => 'एक ही स्वामी';

  @override
  String get synastryLordRelationshipFriend => 'मित्र स्वामी';

  @override
  String get synastryLordRelationshipEnemy => 'शत्रु स्वामी';

  @override
  String get synastryLordRelationshipNeutral => 'तटस्थ स्वामी';

  @override
  String get synastryReadingLagnaSameSign => 'एक ही लग्न राशि';

  @override
  String get synastryReadingLunarMansionsHeading => 'चंद्र नक्षत्रों की राह';

  @override
  String get synastryDashaTagSupportive => 'अनुकूल';

  @override
  String get synastryDashaTagNeutral => 'सामान्य';

  @override
  String get synastryDashaTagCaution => 'सावधानी';

  @override
  String get synastryDashaJourneyThisYear => 'इस साल आपके रिश्ते का सफ़र';

  @override
  String get synastryDashaLevelMajor => 'मुख्य';

  @override
  String get synastryDashaLevelSub => 'उप';

  @override
  String get synastryDashaLevelSubSub => 'लघु उप';

  @override
  String synastryDashaEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घटनाएँ',
      one: '1 घटना',
    );
    return '$_temp0';
  }

  @override
  String get synastryConjunctionStrengthExact => 'असाधारण रूप से मज़बूत';

  @override
  String get synastryConjunctionStrengthStrong => 'गहरा आकर्षण';

  @override
  String get synastryConjunctionStrengthModerate => 'स्थिर प्रभाव';

  @override
  String get synastrySubmissionSuccess => 'प्रोफ़ाइल बन गई';

  @override
  String get synastryKootaSocialArchetype => 'सामाजिक स्वभाव';

  @override
  String get synastryKootaMutualAttractionType => 'आपसी आकर्षण का प्रकार';

  @override
  String get synastryKootaLunarFortuneCycle => 'चंद्र सौभाग्य चक्र';

  @override
  String get synastryKootaInstinctiveCompatibilityType =>
      'सहज प्रवृत्ति के तालमेल का प्रकार';

  @override
  String get synastryKootaMentalRapport => 'मानसिक तालमेल';

  @override
  String get synastryKootaTemperamentGroup => 'स्वभाव का समूह';

  @override
  String get synastryKootaMoonSignHarmony => 'चंद्र राशियों का तालमेल';

  @override
  String get synastryKootaElementalChannel => 'तत्वों का माध्यम';

  @override
  String get synastryKootaUnknown => 'मिलान का कारक';

  @override
  String get contentReadingLoadFailedTitle => 'आपकी व्याख्या लोड नहीं हो सकी';

  @override
  String get contentReadingLoadFailedDescription =>
      'कुछ गड़बड़ हुई। कृपया फिर कोशिश करें।';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get calendarPersonalPhases => 'निजी दौर';

  @override
  String get calendarPersonalIntervals => 'मूल निजी अंतराल';

  @override
  String get calendarMuhurtaWindows => 'उद्देश्य के अनुसार समय';

  @override
  String calendarQuoteOmittedHours(int count) {
    return '$count समय खंड उद्धरण में शामिल नहीं किए गए।';
  }

  @override
  String calendarQuoteOmittedIntervals(int count) {
    return '$count अंतराल उद्धरण में शामिल नहीं किए गए।';
  }

  @override
  String get onboardingUnknownTimeWarningTitle => 'जन्म समय के बिना जारी रखें?';

  @override
  String get onboardingUnknownTimeWarningDescription =>
      'आप अभी आगे बढ़ सकते हैं। अपना जीवन मानचित्र खोलने के लिए बाद में चक्र में जन्म समय पता करके लागू करें।';

  @override
  String get onboardingUnknownTimeAgree => 'सहमत हूँ';

  @override
  String get onboardingChooseLanguage => 'Choose your language';

  @override
  String get chartFindBirthTimeAction => 'जन्म समय पता करें';

  @override
  String get nakshatraAshwini => 'Ashwini (उपचार & नवीकरण)';

  @override
  String get nakshatraBharani => 'Bharani (धारण & रूपांतरण)';

  @override
  String get nakshatraKrittika => 'Krittika (कर्तन & शुद्धि)';

  @override
  String get nakshatraRohini => 'Rohini (विकास & उर्वरता)';

  @override
  String get nakshatraMrigashira => 'Mrigashira (खोज & अन्वेषण)';

  @override
  String get nakshatraArdra => 'Ardra (तूफ़ान & रूपांतरण)';

  @override
  String get nakshatraPunarvasu => 'Punarvasu (नवीकरण & वापसी)';

  @override
  String get nakshatraPushya => 'Pushya (पोषण & विकास)';

  @override
  String get nakshatraAshlesha => 'Ashlesha (आलिंगन & बंधन)';

  @override
  String get nakshatraMagha => 'Magha (राजत्व & वंशपरंपरा)';

  @override
  String get nakshatraPurvaPhalguni => 'Purva Phalguni (आनंद & सृजनशीलता)';

  @override
  String get nakshatraUttaraPhalguni =>
      'Uttara Phalguni (साझेदारी & प्रतिबद्धता)';

  @override
  String get nakshatraHasta => 'Hasta (कौशल & शिल्पकला)';

  @override
  String get nakshatraChitra => 'Chitra (सौंदर्य & दीप्ति)';

  @override
  String get nakshatraSwati => 'Swati (स्वतंत्रता & मुक्ति)';

  @override
  String get nakshatraVishakha => 'Vishakha (महत्त्वाकांक्षा & उपलब्धि)';

  @override
  String get nakshatraAnuradha => 'Anuradha (मित्रता & भक्ति)';

  @override
  String get nakshatraJyeshtha => 'Jyeshtha (नेतृत्व & अधिकार)';

  @override
  String get nakshatraMula => 'Mula (जड़ें & उद्गम)';

  @override
  String get nakshatraPurvaAshadha => 'Purva Ashadha (दृढ़ संकल्प & विजय)';

  @override
  String get nakshatraUttaraAshadha => 'Uttara Ashadha (धैर्य & सफलता)';

  @override
  String get nakshatraShravana => 'Shravana (श्रवण & अध्ययन)';

  @override
  String get nakshatraDhanishta => 'Dhanishta (धन & लय)';

  @override
  String get nakshatraShatabhisha => 'Shatabhisha (उपचार & रहस्य)';

  @override
  String get nakshatraUttaraBhadrapada => 'Uttara Bhadrapada (गहराई & प्रज्ञा)';

  @override
  String get nakshatraRevati => 'Revati (समृद्धि & संरक्षण)';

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
