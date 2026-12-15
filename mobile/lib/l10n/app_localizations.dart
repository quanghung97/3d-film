import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Vedic wisdom, personally yours'**
  String get splashTagline;

  /// Application title shown by the platform
  ///
  /// In en, this message translates to:
  /// **'Astara'**
  String get appTitle;

  /// Home screen title
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// Demo link from the Home screen to the Paywall
  ///
  /// In en, this message translates to:
  /// **'View Paywall'**
  String get homeViewPaywall;

  /// Personal greeting at the top of the Home screen
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String homeGreeting(String name);

  /// Home greeting used before a profile name is available
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get homeGreetingFallback;

  /// No description provided for @homeUpcomingPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get homeUpcomingPlay;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Event'**
  String get homeUpcomingTitle;

  /// No description provided for @homeChatWithPriest.
  ///
  /// In en, this message translates to:
  /// **'Chat with The Priest'**
  String get homeChatWithPriest;

  /// Shown in place of the Home transit orbit when the user has no upcoming transits in the next three months
  ///
  /// In en, this message translates to:
  /// **'No major transits in the next 3 months.'**
  String get homeUpcomingTransitsEmpty;

  /// Shown in place of the Home transit orbit when loading the upcoming transits fails; a retry button follows
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your upcoming transits. Please try again.'**
  String get homeUpcomingTransitsLoadFailed;

  /// Accessibility label for the Home transit orbit; swiping up or down moves between transits
  ///
  /// In en, this message translates to:
  /// **'Transit timeline'**
  String get homeTransitOrbitLabel;

  /// Date label shown for an ongoing transit in the Home orbit
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get homeTransitOrbitToday;

  /// Badge beside the date or upper-item title on the transit orbit when its entity timing is just_happened
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get homeTransitOrbitTimingPast;

  /// Badge beside the date or upper-item title on the transit orbit when its entity timing is ongoing
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get homeTransitOrbitTimingOngoing;

  /// Badge beside the date or upper-item title on the transit orbit when its entity timing is future
  ///
  /// In en, this message translates to:
  /// **'Future'**
  String get homeTransitOrbitTimingFuture;

  /// Underlined link under the focused transit on the Home orbit that opens its detail
  ///
  /// In en, this message translates to:
  /// **'View detail'**
  String get homeTransitOrbitViewDetail;

  /// Underlined link under the focused transit on the Home orbit that starts a question about it
  ///
  /// In en, this message translates to:
  /// **'Ask about this transit'**
  String get homeTransitOrbitAsk;

  /// Home transit detail house label
  ///
  /// In en, this message translates to:
  /// **'House {house}'**
  String homeTransitHouseLabel(int house);

  /// Home transit detail milestone label
  ///
  /// In en, this message translates to:
  /// **'ENTRY'**
  String get homeTransitMilestoneEntry;

  /// Home transit detail milestone label
  ///
  /// In en, this message translates to:
  /// **'EXACT'**
  String get homeTransitMilestoneExact;

  /// Home transit detail milestone label
  ///
  /// In en, this message translates to:
  /// **'EXIT'**
  String get homeTransitMilestoneExit;

  /// Home transit detail structured chart connection: Header
  ///
  /// In en, this message translates to:
  /// **'Chart connection · {mode, select, vedic {Vedic chart} other {Sidereal Astrology chart}}'**
  String homeTransitChartHeader(String mode);

  /// Home transit detail structured chart connection: Fact
  ///
  /// In en, this message translates to:
  /// **'{planet} in {sign}, linked to house {house} through {source, select, aspect {an aspect} ingress {an event} event {an event} other {{source}}}.'**
  String homeTransitChartFact(
    String planet,
    String sign,
    int house,
    String source,
  );

  /// Home transit detail structured chart connection: Tier
  ///
  /// In en, this message translates to:
  /// **'{mode, select, vedic {{tier, select, maha {Mahadasha} antar {Antardasha} praty {Pratyantardasha} other {Period}}} other {{tier, select, maha {Period} antar {Sub-period} praty {Minor period} other {Period}}}}'**
  String homeTransitChartTier(String mode, String tier);

  /// Home transit detail structured chart connection: Period
  ///
  /// In en, this message translates to:
  /// **'{tier}: {lord}'**
  String homeTransitChartPeriod(String tier, String lord);

  /// Home transit detail structured chart connection: GovernedHouses
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {governs house {houses}} other {governs houses {houses}}}'**
  String homeTransitChartGovernedHouses(int count, String houses);

  /// Home transit detail structured chart connection: NatalHouse
  ///
  /// In en, this message translates to:
  /// **'natal placement: house {house}'**
  String homeTransitChartNatalHouse(int house);

  /// Home transit detail structured chart connection: Match
  ///
  /// In en, this message translates to:
  /// **'{relation, select, direct {Direct} indirect {Indirect} other {Chart}} link through {lord} ({tier}) as {planet} moves through {sign}, house {house}.'**
  String homeTransitChartMatch(
    String relation,
    String lord,
    String tier,
    String planet,
    String sign,
    int house,
  );

  /// Home transit detail structured chart connection: HouseTheme
  ///
  /// In en, this message translates to:
  /// **'House {house}: {theme}'**
  String homeTransitChartHouseTheme(int house, String theme);

  /// Tag in the top bar of a Home transit's detail screen, marking the reading as one for a period of time
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get homeTransitOrbitDetailPeriod;

  /// Heading above the astrological note below the description in a Home transit's detail screen
  ///
  /// In en, this message translates to:
  /// **'Why this matters to you'**
  String get homeTransitOrbitDetailAstroNoteTitle;

  /// Copies the selected text to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Countdown on a Home transit's detail while its moment is still days away: how many calendar days until it happens
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String homeTransitOrbitActiveIn(int count);

  /// Shown on a Home transit's detail once its day has come: when the transit happens, as a localized time (or date and time once past)
  ///
  /// In en, this message translates to:
  /// **'Active at {time}'**
  String homeTransitOrbitActiveAt(String time);

  /// Action in the toolbar shown over text selected in a Home transit's detail: ask The Priest about the selected passage
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get homeTransitOrbitDetailAskPriest;

  /// Headline of a Home transit card: which planet is where. The position is a nakshatra or a sign depending on what the event was
  ///
  /// In en, this message translates to:
  /// **'{planet} in {position}'**
  String homeTransitTitle(String planet, String position);

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from {fromSign} to {toSign}.'**
  String transitDetailEventMovementSign(
    String planet,
    String fromSign,
    String toSign,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} entered {toSign}.'**
  String transitDetailEventMovementSignUnknown(String planet, String toSign);

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} turned retrograde in {sign}.'**
  String transitDetailEventMovementRetrograde(String planet, String sign);

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} resumed direct motion in {sign}.'**
  String transitDetailEventMovementDirect(String planet, String sign);

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} is in {sign} and moving through a new phase of the transit.'**
  String transitDetailEventMovementUnknown(String planet, String sign);

  /// Fallback interpretation for an event whose concrete type is unavailable; never expose technical unknown-state wording to users.
  ///
  /// In en, this message translates to:
  /// **'{planet} is currently in {sign}, bringing the themes of {focus} into the context of this sign.'**
  String transitDetailEventReadingUnknown(
    String planet,
    String sign,
    String focus,
  );

  /// Optional transition context appended when fromPosition and toPosition are available.
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from {fromPosition} to {toPosition}, showing the transit shifting from one context into another.'**
  String transitDetailEventContextTransition(
    String planet,
    String fromPosition,
    String toPosition,
  );

  /// Optional nakshatra context appended when nakshatra data is available.
  ///
  /// In en, this message translates to:
  /// **'{planet} is now moving through {nakshatra}. This position adds another layer to how the themes of {focus} are expressed.'**
  String transitDetailEventContextNakshatra(
    String planet,
    String nakshatra,
    String focus,
  );

  /// Optional nakshatra-ruler context appended when ruler data is available.
  ///
  /// In en, this message translates to:
  /// **'{nakshatra} is ruled by {ruler}, so the influence of {ruler} adds another layer to the transit of {planet}.'**
  String transitDetailEventContextNakshatraRuler(
    String nakshatra,
    String ruler,
    String planet,
  );

  /// Optional Pada/division context appended when division data is available.
  ///
  /// In en, this message translates to:
  /// **'{planet} is in Pada {division} of {nakshatra}, further refining how this influence is expressed within the nakshatra.'**
  String transitDetailEventContextPada(
    String planet,
    String division,
    String nakshatra,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from nakshatra {fromNakshatra} to {toNakshatra}.'**
  String transitDetailEventMovementVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} entered nakshatra {toNakshatra}.'**
  String transitDetailEventMovementVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
  );

  /// Vedic nakshatra-change interpretation composed from structured transit data.
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from {fromNakshatra} to {toNakshatra} in {sign}. The transit remains within the same sign, while the themes of {focus} now take on the tone of {toNakshatra}.'**
  String transitDetailEventReadingVedicNakshatra(
    String planet,
    String fromNakshatra,
    String toNakshatra,
    String sign,
    String focus,
  );

  /// Vedic nakshatra interpretation when the previous nakshatra is unavailable.
  ///
  /// In en, this message translates to:
  /// **'{planet} is now in {toNakshatra} within {sign}. The themes of {focus} are therefore being expressed through the tone of this nakshatra.'**
  String transitDetailEventReadingVedicNakshatraUnknown(
    String planet,
    String toNakshatra,
    String sign,
    String focus,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{toNakshatra} is ruled by {ruler}, so the influence of {ruler} adds another layer to how this transit is expressed.'**
  String transitDetailEventReadingVedicNakshatraRuler(
    String toNakshatra,
    String ruler,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} is now in Pada {pada} of {toNakshatra}, refining how the influence of this nakshatra is expressed.'**
  String transitDetailEventReadingVedicNakshatraPada(
    String planet,
    String pada,
    String toNakshatra,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from Pada {fromPada} to Pada {toPada} of {nakshatra}.'**
  String transitDetailEventMovementVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} entered Pada {toPada} of {nakshatra}.'**
  String transitDetailEventMovementVedicPadaUnknown(
    String planet,
    String toPada,
    String nakshatra,
  );

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{planet} changed Pada within {nakshatra}.'**
  String transitDetailEventMovementVedicPadaNoNumber(
    String planet,
    String nakshatra,
  );

  /// Vedic Pada-change interpretation composed from structured transit data.
  ///
  /// In en, this message translates to:
  /// **'{planet} moved from Pada {fromPada} to Pada {toPada} of {nakshatra} in {sign}. This is a subtler shift within the same nakshatra, changing how the themes of {focus} are expressed.'**
  String transitDetailEventReadingVedicPada(
    String planet,
    String fromPada,
    String toPada,
    String nakshatra,
    String sign,
    String focus,
  );

  /// Vedic Pada interpretation when the previous Pada is unavailable.
  ///
  /// In en, this message translates to:
  /// **'{planet} is now in a new Pada of {nakshatra} in {sign}. This position further refines how the themes of {focus} are expressed without changing the nakshatra.'**
  String transitDetailEventReadingVedicPadaUnknown(
    String planet,
    String nakshatra,
    String sign,
    String focus,
  );

  /// No description provided for @transitDetailEventGuidance.
  ///
  /// In en, this message translates to:
  /// **'Use this change as a point of reflection on the themes this planet is bringing into focus.'**
  String get transitDetailEventGuidance;

  /// Deterministic transit reading from structured partner data
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} casts its {house} Drishti toward {aspected} in {aspectedSign}. This casting places the themes of {aspecting} in direct relationship with the themes of {aspected}.'**
  String transitDetailAspectReadingVedic(
    String aspecting,
    String aspectingSign,
    String house,
    String aspected,
    String aspectedSign,
  );

  /// Remaining window at the end of a Home transit card, in hours
  ///
  /// In en, this message translates to:
  /// **'Active next {count}h'**
  String homeTransitTimingHours(int count);

  /// Accessibility label of the transit detail sheet close button
  ///
  /// In en, this message translates to:
  /// **'Close transit detail'**
  String get transitDetailClose;

  /// No description provided for @transitDetailWesternNorthNode.
  ///
  /// In en, this message translates to:
  /// **'North Node'**
  String get transitDetailWesternNorthNode;

  /// No description provided for @transitDetailWesternSouthNode.
  ///
  /// In en, this message translates to:
  /// **'South Node'**
  String get transitDetailWesternSouthNode;

  /// No description provided for @transitDetailFocusSun.
  ///
  /// In en, this message translates to:
  /// **'purpose, vitality, and self-expression'**
  String get transitDetailFocusSun;

  /// No description provided for @transitDetailFocusMoon.
  ///
  /// In en, this message translates to:
  /// **'emotions, security, and how you respond'**
  String get transitDetailFocusMoon;

  /// No description provided for @transitDetailFocusMercury.
  ///
  /// In en, this message translates to:
  /// **'thinking, communication, and how you process information'**
  String get transitDetailFocusMercury;

  /// No description provided for @transitDetailFocusVenus.
  ///
  /// In en, this message translates to:
  /// **'relationships, harmony, and what you value'**
  String get transitDetailFocusVenus;

  /// No description provided for @transitDetailFocusMars.
  ///
  /// In en, this message translates to:
  /// **'drive, action, and how you use your energy'**
  String get transitDetailFocusMars;

  /// No description provided for @transitDetailFocusJupiter.
  ///
  /// In en, this message translates to:
  /// **'growth, beliefs, and how you search for meaning'**
  String get transitDetailFocusJupiter;

  /// No description provided for @transitDetailFocusSaturn.
  ///
  /// In en, this message translates to:
  /// **'responsibility, limits, and what needs to be built with care'**
  String get transitDetailFocusSaturn;

  /// No description provided for @transitDetailFocusRahu.
  ///
  /// In en, this message translates to:
  /// **'ambition, attention, and experiences you feel drawn toward'**
  String get transitDetailFocusRahu;

  /// No description provided for @transitDetailFocusKetu.
  ///
  /// In en, this message translates to:
  /// **'release, detachment, and what has become familiar'**
  String get transitDetailFocusKetu;

  /// No description provided for @transitDetailFocusUranus.
  ///
  /// In en, this message translates to:
  /// **'change, freedom, and the need to do things differently'**
  String get transitDetailFocusUranus;

  /// No description provided for @transitDetailFocusNeptune.
  ///
  /// In en, this message translates to:
  /// **'intuition, ideals, and what is not yet fully clear'**
  String get transitDetailFocusNeptune;

  /// No description provided for @transitDetailFocusPluto.
  ///
  /// In en, this message translates to:
  /// **'transformation, power, and deeper change'**
  String get transitDetailFocusPluto;

  /// No description provided for @transitDetailFocusUnknown.
  ///
  /// In en, this message translates to:
  /// **'the themes this planet is bringing into focus'**
  String get transitDetailFocusUnknown;

  /// Western summary for a partner subdivision event; do not name Vedic nakshatras or padas
  ///
  /// In en, this message translates to:
  /// **'{planet} continues through {sign}.'**
  String transitDetailEventMovementWesternWithinSign(
    String planet,
    String sign,
  );

  /// Reflective Western sign-change reading; focus is the planet's subject, not a prediction
  ///
  /// In en, this message translates to:
  /// **'{planet} has entered {sign}, bringing the themes of {focus} into a new context.'**
  String transitDetailEventReadingWesternSignChange(
    String planet,
    String sign,
    String focus,
  );

  /// Vedic sign-change reading without claiming a natal-house effect
  ///
  /// In en, this message translates to:
  /// **'{planet} has entered {sign}, opening a new context for the themes of {focus}.'**
  String transitDetailEventReadingVedicSignChange(
    String planet,
    String sign,
    String focus,
  );

  /// Western retrograde reading; apparent motion only
  ///
  /// In en, this message translates to:
  /// **'{planet} has turned retrograde in {sign}, bringing the themes of {focus} back into closer review.'**
  String transitDetailEventReadingWesternRetrograde(
    String planet,
    String sign,
    String focus,
  );

  /// Vedic retrograde reading without predicting a personal outcome
  ///
  /// In en, this message translates to:
  /// **'{planet} has turned retrograde in {sign}, bringing the themes of {focus} back into focus for closer review.'**
  String transitDetailEventReadingVedicRetrograde(
    String planet,
    String sign,
    String focus,
  );

  /// Western direct-motion reading without assuming a previous difficulty
  ///
  /// In en, this message translates to:
  /// **'{planet} has resumed direct motion in {sign}, marking a new phase for the themes of {focus}.'**
  String transitDetailEventReadingWesternDirect(
    String planet,
    String sign,
    String focus,
  );

  /// Vedic direct-motion reading
  ///
  /// In en, this message translates to:
  /// **'{planet} has resumed direct motion in {sign}, moving the themes of {focus} into a new phase.'**
  String transitDetailEventReadingVedicDirect(
    String planet,
    String sign,
    String focus,
  );

  /// Western rendering of a partner subdivision event: sign is real, but no Western subdivision was calculated
  ///
  /// In en, this message translates to:
  /// **'{planet} is still moving through {sign}. The themes of {focus} remain in the same sign context, while the transit shifts in emphasis.'**
  String transitDetailEventReadingWesternWithinSign(
    String planet,
    String sign,
    String focus,
  );

  /// No description provided for @transitDetailEventGuidanceRetrograde.
  ///
  /// In en, this message translates to:
  /// **'Is there something within this theme that is worth revisiting more carefully right now?'**
  String get transitDetailEventGuidanceRetrograde;

  /// No description provided for @transitDetailEventGuidanceDirect.
  ///
  /// In en, this message translates to:
  /// **'Is there something within this theme that now feels ready to move forward?'**
  String get transitDetailEventGuidanceDirect;

  /// No description provided for @transitDetailEventGuidanceWesternWithinSign.
  ///
  /// In en, this message translates to:
  /// **'Do you notice any subtle shift within the same overall theme?'**
  String get transitDetailEventGuidanceWesternWithinSign;

  /// No description provided for @transitDetailEventGuidanceVedicNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Notice how the emphasis changes as the planet moves into a new nakshatra.'**
  String get transitDetailEventGuidanceVedicNakshatra;

  /// No description provided for @transitDetailEventGuidanceVedicPada.
  ///
  /// In en, this message translates to:
  /// **'Which smaller detail within this theme deserves a little more attention?'**
  String get transitDetailEventGuidanceVedicPada;

  /// Reflective fallback based on the planet focus, without mentioning an unrecognized event type.
  ///
  /// In en, this message translates to:
  /// **'Notice how the themes of {focus} may be showing up differently during this phase.'**
  String transitDetailEventGuidanceUnknown(String focus);

  /// Relationship reading for Jupiter casting on Moon; avoid generic aspect guidance
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} is reaching toward {aspected} in {aspectedSign}. The themes of growth, belief, and meaning carried by {aspecting} meet the emotions and inner responses represented by {aspected}.'**
  String transitDetailAspectReadingWesternJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Directional Jupiter-to-Moon reading
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} casts its ninth Drishti toward {aspected} in {aspectedSign}. The themes of growth, belief, and meaning carried by {aspecting} are directed toward the emotions and inner responses represented by {aspected}.'**
  String transitDetailAspectReadingVedicJupiterMoon(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Planet-pair topics, applied after the observed relationship rather than claiming a personal outcome
  ///
  /// In en, this message translates to:
  /// **'The themes of {castingFocus} are interacting with the themes of {receivingFocus}.'**
  String transitDetailAspectSubjects(
    String castingFocus,
    String receivingFocus,
  );

  /// No description provided for @transitDetailAspectGuidanceJupiterMoon.
  ///
  /// In en, this message translates to:
  /// **'Could a wider perspective help you understand what you are feeling more clearly?'**
  String get transitDetailAspectGuidanceJupiterMoon;

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} are bringing their influences together. This connection makes the themes of both planets more prominent at the same time.'**
  String transitDetailAspectReadingWesternConjunction(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} form a supportive connection. The themes of the two planets tend to cooperate and create room for constructive movement.'**
  String transitDetailAspectReadingWesternSextile(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} form a more tense connection. Differences between the themes of the two planets become clearer and may call for a more active response.'**
  String transitDetailAspectReadingWesternSquare(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} form a harmonious connection. The themes of the two planets tend to support one another more naturally.'**
  String transitDetailAspectReadingWesternTrine(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} place two influences on opposite sides. This connection highlights the need to see both sides clearly and find balance between their themes.'**
  String transitDetailAspectReadingWesternOpposition(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} and {aspected} in {aspectedSign} form a connection that does not fit together easily. The themes of the two planets may need adjustment to work together more effectively.'**
  String transitDetailAspectReadingWesternQuincunx(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Display-level Drishti equivalent, not a measured longitude aspect
  ///
  /// In en, this message translates to:
  /// **'{aspecting} in {aspectingSign} is connected with {aspected} in {aspectedSign}. This relationship brings the themes of both planets into focus at the same time.'**
  String transitDetailAspectReadingWesternUnknown(
    String aspecting,
    String aspectingSign,
    String aspected,
    String aspectedSign,
  );

  /// Reflect on the directional casting-to-receiving pair
  ///
  /// In en, this message translates to:
  /// **'As the influence of {aspecting} reaches toward {aspected}, which theme feels most emphasized right now?'**
  String transitDetailAspectGuidanceVedic(String aspecting, String aspected);

  /// Reflect on this particular planet pair rather than generic adjustment
  ///
  /// In en, this message translates to:
  /// **'As the themes of {aspecting} and {aspected} come into focus together, what deserves more of your attention?'**
  String transitDetailAspectGuidanceWestern(String aspecting, String aspected);

  /// No description provided for @transitDetailReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'What this transit means'**
  String get transitDetailReadingLabel;

  /// No description provided for @transitDetailGuidanceLabel.
  ///
  /// In en, this message translates to:
  /// **'A gentle suggestion'**
  String get transitDetailGuidanceLabel;

  /// Remaining window at the end of a Home transit card when under an hour is left
  ///
  /// In en, this message translates to:
  /// **'Active next {count}m'**
  String homeTransitTimingMinutes(int count);

  /// Trailing label of a Home transit card whose window has already closed. Reachable because the feed spans a fortnight around today
  ///
  /// In en, this message translates to:
  /// **'Just ended'**
  String get homeTransitTimingEnded;

  /// Name of the Sun in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get astrologyPlanetSun;

  /// Name of the Moon in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get astrologyPlanetMoon;

  /// Name of Mercury in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Mercury'**
  String get astrologyPlanetMercury;

  /// Name of Venus in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Venus'**
  String get astrologyPlanetVenus;

  /// Name of Mars in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Mars'**
  String get astrologyPlanetMars;

  /// Name of Jupiter in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Jupiter'**
  String get astrologyPlanetJupiter;

  /// Name of Saturn in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Saturn'**
  String get astrologyPlanetSaturn;

  /// Name of the north lunar node in astrology copy. A Vedic engine reports it routinely
  ///
  /// In en, this message translates to:
  /// **'Rahu'**
  String get astrologyPlanetRahu;

  /// Name of the south lunar node in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Ketu'**
  String get astrologyPlanetKetu;

  /// Name of Uranus in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Uranus'**
  String get astrologyPlanetUranus;

  /// Name of Neptune in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Neptune'**
  String get astrologyPlanetNeptune;

  /// Name of Pluto in astrology copy
  ///
  /// In en, this message translates to:
  /// **'Pluto'**
  String get astrologyPlanetPluto;

  /// Stand-in for a celestial body this build has no name for. The partner engine owns that value set, so a new body must still render
  ///
  /// In en, this message translates to:
  /// **'A body'**
  String get astrologyPlanetUnknown;

  /// Vedic/Jyotish name of the zodiac sign Aries (Mesha Rashi)
  ///
  /// In en, this message translates to:
  /// **'Mesha'**
  String get vedicZodiacSignMesha;

  /// Vedic/Jyotish name of the zodiac sign Taurus (Vrishabha Rashi)
  ///
  /// In en, this message translates to:
  /// **'Vrishabha'**
  String get vedicZodiacSignVrishabha;

  /// Vedic/Jyotish name of the zodiac sign Gemini (Mithuna Rashi)
  ///
  /// In en, this message translates to:
  /// **'Mithuna'**
  String get vedicZodiacSignMithuna;

  /// Vedic/Jyotish name of the zodiac sign Cancer (Karka Rashi)
  ///
  /// In en, this message translates to:
  /// **'Karka'**
  String get vedicZodiacSignKarka;

  /// Vedic/Jyotish name of the zodiac sign Leo (Simha Rashi)
  ///
  /// In en, this message translates to:
  /// **'Simha'**
  String get vedicZodiacSignSimha;

  /// Vedic/Jyotish name of the zodiac sign Virgo (Kanya Rashi)
  ///
  /// In en, this message translates to:
  /// **'Kanya'**
  String get vedicZodiacSignKanya;

  /// Vedic/Jyotish name of the zodiac sign Libra (Tula Rashi)
  ///
  /// In en, this message translates to:
  /// **'Tula'**
  String get vedicZodiacSignTula;

  /// Vedic/Jyotish name of the zodiac sign Scorpio (Vrishchika Rashi)
  ///
  /// In en, this message translates to:
  /// **'Vrishchika'**
  String get vedicZodiacSignVrishchika;

  /// Vedic/Jyotish name of the zodiac sign Sagittarius (Dhanu Rashi)
  ///
  /// In en, this message translates to:
  /// **'Dhanu'**
  String get vedicZodiacSignDhanu;

  /// Vedic/Jyotish name of the zodiac sign Capricorn (Makara Rashi)
  ///
  /// In en, this message translates to:
  /// **'Makara'**
  String get vedicZodiacSignMakara;

  /// Vedic/Jyotish name of the zodiac sign Aquarius (Kumbha Rashi)
  ///
  /// In en, this message translates to:
  /// **'Kumbha'**
  String get vedicZodiacSignKumbha;

  /// Vedic/Jyotish name of the zodiac sign Pisces (Meena Rashi)
  ///
  /// In en, this message translates to:
  /// **'Meena'**
  String get vedicZodiacSignMeena;

  /// Stand-in for a Vedic Rashi name this build does not recognise
  ///
  /// In en, this message translates to:
  /// **'their Rashi'**
  String get vedicZodiacSignUnknown;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Purva Bhadrapada (Intensity & Transformation)'**
  String get purvaBhadrapadaNakshatra;

  /// Name of the zodiac sign Aries
  ///
  /// In en, this message translates to:
  /// **'Aries'**
  String get zodiacSignAries;

  /// Name of the zodiac sign Taurus
  ///
  /// In en, this message translates to:
  /// **'Taurus'**
  String get zodiacSignTaurus;

  /// Name of the zodiac sign Gemini
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get zodiacSignGemini;

  /// Name of the zodiac sign Cancer
  ///
  /// In en, this message translates to:
  /// **'Cancer'**
  String get zodiacSignCancer;

  /// Name of the zodiac sign Leo
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get zodiacSignLeo;

  /// Name of the zodiac sign Virgo
  ///
  /// In en, this message translates to:
  /// **'Virgo'**
  String get zodiacSignVirgo;

  /// Name of the zodiac sign Libra
  ///
  /// In en, this message translates to:
  /// **'Libra'**
  String get zodiacSignLibra;

  /// Name of the zodiac sign Scorpio
  ///
  /// In en, this message translates to:
  /// **'Scorpio'**
  String get zodiacSignScorpio;

  /// Name of the zodiac sign Sagittarius
  ///
  /// In en, this message translates to:
  /// **'Sagittarius'**
  String get zodiacSignSagittarius;

  /// Name of the zodiac sign Capricorn
  ///
  /// In en, this message translates to:
  /// **'Capricorn'**
  String get zodiacSignCapricorn;

  /// Name of the zodiac sign Aquarius
  ///
  /// In en, this message translates to:
  /// **'Aquarius'**
  String get zodiacSignAquarius;

  /// Name of the zodiac sign Pisces
  ///
  /// In en, this message translates to:
  /// **'Pisces'**
  String get zodiacSignPisces;

  /// Stand-in for a sign name this build does not recognise. Phrased to read naturally inside 'Moon in {sign}'
  ///
  /// In en, this message translates to:
  /// **'their sign'**
  String get zodiacSignUnknown;

  /// Title of the Home card that opens the birth-time rectification flow
  ///
  /// In en, this message translates to:
  /// **'Rectification'**
  String get homeRectificationCtaTitle;

  /// Subtitle of the Home rectification call-to-action
  ///
  /// In en, this message translates to:
  /// **'Update your birth time'**
  String get homeRectificationCtaSubtitle;

  /// Heading of the toast shown when a subscriber taps the Home rectification CTA with their monthly allowance already spent
  ///
  /// In en, this message translates to:
  /// **'No rectifications left this month'**
  String get homeRectificationQuotaBlockedTitle;

  /// Body of the quota-blocked toast. Deliberately not an upgrade prompt: this is only reached by a caller who already subscribes, so there is nothing to sell them — only a moment to wait for
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your rectification for this month. You can refine your birth time again at {time} {date}.'**
  String homeRectificationQuotaBlockedDescription(String time, String date);

  /// Notification-center screen title and bell accessibility label
  ///
  /// In en, this message translates to:
  /// **'Sealed Reply'**
  String get notificationScreenTitle;

  /// Empty state shown in the notification center
  ///
  /// In en, this message translates to:
  /// **'No sealed replies yet'**
  String get notificationScreenEmpty;

  /// Label for an unread Ask letter in the notification center
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notificationNew;

  /// Relative timestamp for a sealed reply created minutes ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String notificationElapsedMinutes(int count);

  /// Relative timestamp for a sealed reply created hours ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} hr'**
  String notificationElapsedHours(int count);

  /// Relative timestamp for a sealed reply created days ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String notificationElapsedDays(int count);

  /// Relative timestamp for a sealed reply created weeks ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} wk'**
  String notificationElapsedWeeks(int count);

  /// Relative timestamp for a sealed reply created months ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} mo'**
  String notificationElapsedMonths(int count);

  /// Relative timestamp for a sealed reply created years ago in the notification center
  ///
  /// In en, this message translates to:
  /// **'{count} yr'**
  String notificationElapsedYears(int count);

  /// Title on the ribbon banner at the top of the notification detail sheet
  ///
  /// In en, this message translates to:
  /// **'Notification details'**
  String get notificationDetailBannerLabel;

  /// Accessibility label for the close button on the notification detail sheet
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get notificationDetailClose;

  /// Fallback screen message for an unknown route
  ///
  /// In en, this message translates to:
  /// **'Not found: {route}'**
  String routeNotFound(String route);

  /// Title of the Life Map
  ///
  /// In en, this message translates to:
  /// **'Life Map'**
  String get lifeMap;

  /// Ordinal label for each of the twelve houses in the chart glossary
  ///
  /// In en, this message translates to:
  /// **'House {number}'**
  String lifeMapHouseNumber(int number);

  /// No description provided for @chartLifeCyclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Life cycles'**
  String get chartLifeCyclesTitle;

  /// Cycle vocabulary follows the chart calculation mode, not the app language.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, vedic {{tier, select, maha {Mahadasha} antar {Antardasha} other {Pratyantardasha}}} other {{tier, select, maha {Period} antar {Sub-Period} other {Minor-Period}}}}'**
  String chartCycleLevel(String mode, String tier);

  /// No description provided for @chartCyclesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No life cycle data is available yet.'**
  String get chartCyclesUnavailable;

  /// No description provided for @chartCycleLevelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No data is available for this cycle level.'**
  String get chartCycleLevelUnavailable;

  /// No description provided for @chartCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'{planet} {level}'**
  String chartCycleTitle(String planet, String level);

  /// Calendar duration for the selected cycle; omit zero units.
  ///
  /// In en, this message translates to:
  /// **'{duration} remaining'**
  String chartCycleRemainingDuration(String duration);

  /// Calendar duration for the selected cycle; omit zero units.
  ///
  /// In en, this message translates to:
  /// **'Starts in {duration}'**
  String chartCycleStartsInDuration(String duration);

  /// No description provided for @chartCycleYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String chartCycleYears(int count);

  /// No description provided for @chartCycleMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String chartCycleMonths(int count);

  /// No description provided for @chartCycleDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String chartCycleDays(int count);

  /// Life-cycle card action and editable chat draft copy.
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get chartCycleAskPriest;

  /// Life-cycle card action and editable chat draft copy.
  ///
  /// In en, this message translates to:
  /// **'Ask about this life cycle and receive guidance from The Priest.'**
  String get chartCycleAskPriestDescription;

  /// Astrology-mode vocabulary used in the question sent from the life-cycle card.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, vedic {{tier, select, maha {mahadasha} antar {antardasha} other {pratyantardasha}}} other {{tier, select, maha {Period} antar {Sub-Period} other {Minor-Period}}}}'**
  String chartCycleQuestionLevel(String mode, String tier);

  /// Localized planet and life-cycle level phrase used in an automatically sent question.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, vedic {{planet} {level}} other {{planet} {level}}}'**
  String chartCycleQuestionPeriodName(String mode, String planet, String level);

  /// Question automatically sent when asking The Priest about a major life-cycle period.
  ///
  /// In en, this message translates to:
  /// **'How does {period} from {dateRange} affect me?'**
  String chartCycleQuestionMajor(String period, String dateRange);

  /// Question automatically sent when asking The Priest about a sub-period within its major period.
  ///
  /// In en, this message translates to:
  /// **'How does {period} from {dateRange} in {majorPeriod} affect me?'**
  String chartCycleQuestionSub(
    String period,
    String dateRange,
    String majorPeriod,
  );

  /// Question automatically sent when asking The Priest about a minor period within its sub-period and major period.
  ///
  /// In en, this message translates to:
  /// **'How does {period} from {dateRange} in {subPeriod}, in {majorPeriod} affect me?'**
  String chartCycleQuestionMinor(
    String period,
    String dateRange,
    String subPeriod,
    String majorPeriod,
  );

  /// No description provided for @chartCycleRemainingDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day remaining} other{{count} days remaining}}'**
  String chartCycleRemainingDays(int count);

  /// No description provided for @chartCycleStartsInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Starts in 1 day} other{Starts in {count} days}}'**
  String chartCycleStartsInDays(int count);

  /// No description provided for @chartCycleEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get chartCycleEnded;

  /// No description provided for @chartCycleElapsedPercent.
  ///
  /// In en, this message translates to:
  /// **'Elapsed {percent}%'**
  String chartCycleElapsedPercent(int percent);

  /// No description provided for @chartCycleRemainingPercent.
  ///
  /// In en, this message translates to:
  /// **'Remaining {percent}%'**
  String chartCycleRemainingPercent(int percent);

  /// No description provided for @chartLifeMapHousesTab.
  ///
  /// In en, this message translates to:
  /// **'12 houses'**
  String get chartLifeMapHousesTab;

  /// No description provided for @chartLifeMapPlanetsTab.
  ///
  /// In en, this message translates to:
  /// **'9 planets'**
  String get chartLifeMapPlanetsTab;

  /// No description provided for @chartLifeMapPlanetPosition.
  ///
  /// In en, this message translates to:
  /// **'{sign}  {degree} · {house}'**
  String chartLifeMapPlanetPosition(String sign, String degree, String house);

  /// No description provided for @chartLifeMapNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra: {name} (Pada {pada})'**
  String chartLifeMapNakshatra(String name, String pada);

  /// No description provided for @chartLifeMapLunarMansion.
  ///
  /// In en, this message translates to:
  /// **'Lunar mansion: {name} (Quarter {quarter})'**
  String chartLifeMapLunarMansion(String name, String quarter);

  /// No description provided for @chartLifeMapPlanetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No planetary placements are available yet.'**
  String get chartLifeMapPlanetsEmpty;

  /// No description provided for @lifeMapChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chart details are available yet.'**
  String get lifeMapChartEmpty;

  /// No description provided for @lifeMapChartFailure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your chart details.'**
  String get lifeMapChartFailure;

  /// Fallback shown when a chart house has no title or meaning.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get lifeMapChartValueUnavailable;

  /// Basic-info catalog load error; natal chart facts remain available.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this explanation. Please try again.'**
  String get lifeMapBasicInfoFailure;

  /// Uppercase introduction for the selected house
  ///
  /// In en, this message translates to:
  /// **'{house, select, 1 {YOUR FIRST HOUSE} 2 {YOUR SECOND HOUSE} 3 {YOUR THIRD HOUSE} 4 {YOUR FOURTH HOUSE} 5 {YOUR FIFTH HOUSE} 6 {YOUR SIXTH HOUSE} 7 {YOUR SEVENTH HOUSE} 8 {YOUR EIGHTH HOUSE} 9 {YOUR NINTH HOUSE} 10 {YOUR TENTH HOUSE} 11 {YOUR ELEVENTH HOUSE} 12 {YOUR TWELFTH HOUSE} other {YOUR HOUSE}}'**
  String houseDetailEyebrow(String house);

  /// No description provided for @houseDetailZodiacLabel.
  ///
  /// In en, this message translates to:
  /// **'Zodiac sign'**
  String get houseDetailZodiacLabel;

  /// No description provided for @houseDetailPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets in this house'**
  String get houseDetailPlanets;

  /// Consultation card for the selected house; house is its localized title, including the unknown-house fallback.
  ///
  /// In en, this message translates to:
  /// **'Ask about {house} in your chart and receive guidance from The Priest'**
  String houseDetailAskPriestDescription(String house);

  /// Localized overview themes for each selected house, not a chart calculation or personalized interpretation.
  ///
  /// In en, this message translates to:
  /// **'{house, select, 1 {Identity · Appearance · Life Path} 2 {Values · Resources · Security} 3 {Communication · Learning · Connections} 4 {Roots · Home · Belonging} 5 {Creativity · Romance · Joy} 6 {Routines · Work · Wellbeing} 7 {Partnerships · Cooperation · Commitment} 8 {Transformation · Intimacy · Shared resources} 9 {Beliefs · Exploration · Higher learning} 10 {Direction · Career · Responsibility} 11 {Friendships · Community · Aspirations} 12 {Inner life · Solitude · Letting go} other {Your personal birth chart}}'**
  String houseDetailKeywords(String house);

  /// Immediately sent question about the selected house's actual placements. Distinguishes an empty house from unavailable occupant data.
  ///
  /// In en, this message translates to:
  /// **'What is {house} in {sign}, {occupancy, select, populated {with the planets {planets}} empty {with no resident planets} other {with planetary data unavailable}}, highlighting in my birth chart?'**
  String houseDetailAskPriestQuestion(
    String house,
    String sign,
    String occupancy,
    String planets,
  );

  /// No description provided for @houseDetailPlanetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no planets in this house.'**
  String get houseDetailPlanetsEmpty;

  /// No description provided for @houseDetailPlanetsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Planet data for this house is not available yet.'**
  String get houseDetailPlanetsUnavailable;

  /// No description provided for @houseDetailUnknownHouse.
  ///
  /// In en, this message translates to:
  /// **'House details'**
  String get houseDetailUnknownHouse;

  /// No description provided for @houseDetailDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get houseDetailDirect;

  /// No description provided for @houseDetailRetrograde.
  ///
  /// In en, this message translates to:
  /// **'Retrograde'**
  String get houseDetailRetrograde;

  /// Mock house theme until house-detail narrative API is available
  ///
  /// In en, this message translates to:
  /// **'{house, select, 1 {Identity and how\nyou meet the world} 2 {Values and the resources you build} 3 {Communication and everyday connections} 4 {Roots and your inner home} 5 {Creativity and what brings you joy} 6 {Daily rhythms and caring for yourself} 7 {Partnerships and meaningful connection} 8 {Transformation and what lies beneath} 9 {Beliefs and expanding your horizons} 10 {Direction and your place in the world} 11 {Community and hopes for the future} 12 {Inner life and letting go} other {A closer look at your birth chart}}'**
  String houseDetailSubtitle(String house);

  /// Mock overview, not a server-provided interpretation
  ///
  /// In en, this message translates to:
  /// **'{house, select, 1 {The first house explores identity, presence and the way you begin. It invites you to notice how you express yourself and approach new experiences.} 2 {The second house concerns personal resources, values and a sense of security. It offers a way to reflect on what you build, keep and consider worthwhile.} 3 {The third house relates to learning, communication and nearby connections. It draws attention to how you exchange ideas and find your voice in daily life.} 4 {The fourth house concerns home, roots and emotional foundations. It invites reflection on belonging and the private space in which you feel supported.} 5 {The fifth house explores creativity, affection and enjoyment. It offers a lens on how you express yourself, play and connect with what feels meaningful.} 6 {The sixth house concerns daily routines, work and care. It invites you to notice how small habits support your wellbeing and responsibilities.} 7 {The seventh house explores close partnerships and cooperation. It draws attention to how you meet others, make agreements and balance different needs.} 8 {The eighth house concerns deep change, shared resources and what is hidden. It offers a space to reflect on trust, intimacy and the ways you grow through transition.} 9 {The ninth house explores beliefs, higher learning and broader horizons. It invites you to consider how experience shapes your outlook and sense of meaning.} 10 {The tenth house concerns direction, responsibility and public life. It offers a lens on what you contribute and the path you choose to develop over time.} 11 {The eleventh house explores friendships, community and shared aspirations. It invites reflection on the people and hopes that connect you to a wider world.} 12 {The twelfth house concerns solitude, inner life and letting go. It offers a quiet space to reflect on rest, unfinished feelings and patterns beneath awareness.} other {—}}'**
  String houseDetailMockMeaning(String house);

  /// Mock sign overview using actual chart sign, pending narrative API
  ///
  /// In en, this message translates to:
  /// **'{sign, select, aries {This sign brings themes of initiative, courage and direct expression. In this house, it invites reflection on how you begin and act on what matters.} taurus {This sign brings themes of steadiness, patience and tangible values. In this house, it invites reflection on what helps you feel grounded.} gemini {This sign brings themes of curiosity, exchange and adaptability. In this house, it invites reflection on the ideas and conversations you explore.} cancer {This sign brings themes of care, belonging and emotional memory. In this house, it invites reflection on how you create safety and connection.} leo {This sign brings themes of creativity, warmth and self-expression. In this house, it invites reflection on what you share with confidence and heart.} virgo {This sign brings themes of discernment, practical care and improvement. In this house, it invites reflection on the details and habits that support you.} libra {This sign brings themes of balance, cooperation and fairness. In this house, it invites reflection on how you make room for different perspectives.} scorpio {This sign brings themes of depth, trust and transformation. In this house, it invites reflection on what you are ready to understand more honestly.} sagittarius {This sign brings themes of exploration, belief and a wider perspective. In this house, it invites reflection on what helps you grow beyond familiar limits.} capricorn {This sign brings themes of responsibility, structure and patient growth. In this house, it invites reflection on how you build lasting foundations without losing touch with your needs.} aquarius {This sign brings themes of independence, community and fresh perspectives. In this house, it invites reflection on how your individuality connects with a larger whole.} pisces {This sign brings themes of imagination, sensitivity and compassion. In this house, it invites reflection on how you listen to subtle feelings while keeping healthy boundaries.} other {—}}'**
  String houseDetailMockZodiacMeaning(String sign);

  /// General themes of the selected planet shown under the Life Map planet detail title; not an interpretation of its sign or house.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun {Vitality • Identity • Purpose} moon {Emotions • Instinct • Nurture} mercury {Mind • Communication • Learning} venus {Harmony • Love • Values} mars {Drive • Courage • Action} jupiter {Growth • Wisdom • Abundance} saturn {Discipline • Structure • Responsibility} rahu {Desire • Ambition • New paths} ketu {Release • Insight • Past lessons} uranus {Change • Originality • Awakening} neptune {Imagination • Intuition • Dreams} pluto {Transformation • Power • Rebirth} other {Your personal birth chart}}'**
  String planetDetailKeywords(String planet);

  /// Heading of the card holding the basic-info API description of the selected planet.
  ///
  /// In en, this message translates to:
  /// **'About {planet}'**
  String planetDetailAbout(String planet);

  /// Heading of the card listing the selected planet's chart facts.
  ///
  /// In en, this message translates to:
  /// **'Your placement'**
  String get planetDetailPlacements;

  /// No description provided for @planetDetailSign.
  ///
  /// In en, this message translates to:
  /// **'Zodiac sign'**
  String get planetDetailSign;

  /// No description provided for @planetDetailDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get planetDetailDegree;

  /// No description provided for @planetDetailHouse.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get planetDetailHouse;

  /// No description provided for @planetDetailNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get planetDetailNakshatra;

  /// No description provided for @planetDetailPada.
  ///
  /// In en, this message translates to:
  /// **'Pada'**
  String get planetDetailPada;

  /// No description provided for @planetDetailLunarMansion.
  ///
  /// In en, this message translates to:
  /// **'Lunar mansion'**
  String get planetDetailLunarMansion;

  /// No description provided for @planetDetailQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get planetDetailQuarter;

  /// Label for the provider-authored planet status shown verbatim in Life Map planet detail.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get planetDetailStatus;

  /// Immediately sent question about the selected planet's actual sign, house and system-specific mansion/quarter. Mansion and quarter include their localized labels.
  ///
  /// In en, this message translates to:
  /// **'How is {planet} in {sign} in {house}, at {mansion}, {quarter}, influencing my birth chart?'**
  String planetDetailAskPriestQuestion(
    String planet,
    String sign,
    String house,
    String mansion,
    String quarter,
  );

  /// Consultation card for the selected Life Map planet; planet is its localized name.
  ///
  /// In en, this message translates to:
  /// **'Explore how {planet}’s placement influences your chart and receive guidance from The Priest'**
  String planetDetailAskPriestDescription(String planet);

  /// Overview tab of the Life Map
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// Bottom navigation Home label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get bottomNavHome;

  /// Bottom navigation Ask label
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get bottomNavAsk;

  /// Bottom navigation Calendar label
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get bottomNavCalendar;

  /// Calendar tab top-bar title
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// Calendar tab top-bar subtitle
  ///
  /// In en, this message translates to:
  /// **'Vedic counsel inbox'**
  String get calendarSubtitle;

  /// Calendar sub-tab with the reader's lucky and unlucky hours
  ///
  /// In en, this message translates to:
  /// **'Personalized Calendar'**
  String get calendarTabPersonalized;

  /// Calendar sub-tab holding the PIN-locked journal
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get calendarTabJournal;

  /// Accessible label and Ask Priest quote for the HighlySuitable Muhurta badge
  ///
  /// In en, this message translates to:
  /// **'Very lucky hour'**
  String get calendarWindowVeryLucky;

  /// Accessible label and Ask Priest quote for the Suitable Muhurta badge
  ///
  /// In en, this message translates to:
  /// **'Lucky hour'**
  String get calendarWindowLucky;

  /// Accessible label and Ask Priest quote for the Mixed Muhurta badge, not the day-level status
  ///
  /// In en, this message translates to:
  /// **'Neutral hour'**
  String get calendarWindowNeutral;

  /// Accessible label and Ask Priest quote for the Caution Muhurta badge
  ///
  /// In en, this message translates to:
  /// **'Caution hour'**
  String get calendarWindowCaution;

  /// Names an unfavourable time window; read out for the BAD LUCK badge and used in the Ask Priest quote
  ///
  /// In en, this message translates to:
  /// **'Less suitable hour'**
  String get calendarWindowBadLuck;

  /// Button under the Personalized Calendar that asks The Priest about the shown day
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get calendarAskPriest;

  /// Helper text below the Personalized Calendar's ornate Priest action
  ///
  /// In en, this message translates to:
  /// **'Ask about your Personalized Calendar and receive guidance from The Priest'**
  String get calendarAskPriestCaption;

  /// No description provided for @calendarStatusSupportive.
  ///
  /// In en, this message translates to:
  /// **'Supportive'**
  String get calendarStatusSupportive;

  /// No description provided for @calendarStatusNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get calendarStatusNeutral;

  /// No description provided for @calendarStatusCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get calendarStatusCaution;

  /// Inline monthly overview error; purpose-specific hours remain independently available
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this month\'s daily guidance. Please try again.'**
  String get calendarMonthLoadFailed;

  /// Muhurta purpose chip on the Personalized Calendar: hours for signing a contract
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get calendarPurposeContract;

  /// Muhurta purpose chip: hours for starting construction
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get calendarPurposeConstruction;

  /// Muhurta purpose chip: hours for business dealings
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get calendarPurposeBusiness;

  /// Muhurta purpose chip: hours for property matters
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get calendarPurposeProperty;

  /// Muhurta purpose chip: hours for weddings
  ///
  /// In en, this message translates to:
  /// **'Weddings'**
  String get calendarPurposeWeddings;

  /// Muhurta purpose chip: hours for a grand opening
  ///
  /// In en, this message translates to:
  /// **'Grand opening'**
  String get calendarPurposeGrandOpening;

  /// Muhurta purpose chip: hours for a long journey
  ///
  /// In en, this message translates to:
  /// **'Long travel'**
  String get calendarPurposeLongTravel;

  /// Muhurta purpose chip: hours for legal proceedings
  ///
  /// In en, this message translates to:
  /// **'Litigation'**
  String get calendarPurposeLitigation;

  /// Muhurta purpose chip: hours for medical treatment
  ///
  /// In en, this message translates to:
  /// **'Medical treatment'**
  String get calendarPurposeMedicalTreatment;

  /// Muhurta purpose chip: hours for study
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get calendarPurposeStudy;

  /// Muhurta purpose chip: hours for financial matters
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get calendarPurposeFinance;

  /// Muhurta purpose chip: hours for other activities
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get calendarPurposeOther;

  /// Shown in place of the Personalized Calendar's hours when loading them fails; a retry button follows
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your hours for this day. Please try again.'**
  String get calendarMuhurtaLoadFailed;

  /// Shown in place of the Personalized Calendar's hours when neither the device location nor the birthplace is known; a retry button follows
  ///
  /// In en, this message translates to:
  /// **'Turn on location so we can work out your hours where you are.'**
  String get calendarMuhurtaNoLocation;

  /// Shown when the Personalized Calendar has no hours for the chosen day and purpose
  ///
  /// In en, this message translates to:
  /// **'No hours to show for this day.'**
  String get calendarMuhurtaEmpty;

  /// Button under the journal entries that opens a new entry
  ///
  /// In en, this message translates to:
  /// **'Write your journal'**
  String get journalWriteCta;

  /// Bottom navigation Cycles label
  ///
  /// In en, this message translates to:
  /// **'Cycles'**
  String get bottomNavChart;

  /// Cycles page title
  ///
  /// In en, this message translates to:
  /// **'Life Cycles'**
  String get chartTitle;

  /// Chart tab top-bar subtitle
  ///
  /// In en, this message translates to:
  /// **'Explore Your Life Chart'**
  String get chartSubtitle;

  /// Line above the Rectification card for a reader who already has a Life Map
  ///
  /// In en, this message translates to:
  /// **'For more accurate insights, update your birth time!'**
  String get chartRectificationHint;

  /// Line above the Rectification card for a reader without a Life Map yet
  ///
  /// In en, this message translates to:
  /// **'Update your birth time to see Life Map and Life Aspects'**
  String get chartRectificationRequiredHint;

  /// Title of the Chart tab card that opens Synastry
  ///
  /// In en, this message translates to:
  /// **'Synastry'**
  String get chartSynastryTitle;

  /// Subtitle of the Chart tab card that opens Synastry
  ///
  /// In en, this message translates to:
  /// **'Couple chart'**
  String get chartSynastrySubtitle;

  /// Topic-specific waiting copy for a Life Aspects reading. Local presentation only, not engine progress; animated dots are rendered separately.
  ///
  /// In en, this message translates to:
  /// **'{domain, select, health {Exploring themes of energy and well-being in your chart} career {Exploring your strengths and career direction} finance {Exploring how you relate to money and resources} love {Exploring emotional themes and relationships in your chart} spiritual {Exploring themes of meaning and inner growth} other {Exploring the overall picture in your birth chart}}'**
  String chartReadingWaitingFocus(String domain);

  /// Second topic-specific Life Aspects waiting message; does not claim a prediction or medical/financial outcome.
  ///
  /// In en, this message translates to:
  /// **'{domain, select, health {Connecting chart patterns with your everyday balance} career {Connecting chart patterns with opportunities to grow at work} finance {Connecting chart patterns with your financial priorities} love {Connecting chart patterns with how you build relationships} spiritual {Connecting chart patterns with your path of self-discovery} other {Bringing together the main themes in your chart}}'**
  String chartReadingWaitingConnections(String domain);

  /// Third topic-specific waiting message for a Life Aspects reading; no estimated completion time.
  ///
  /// In en, this message translates to:
  /// **'{domain, select, health {Gathering perspectives on caring for your well-being} career {Gathering perspectives for your career journey} finance {Gathering perspectives on managing your resources} love {Gathering perspectives on connection and understanding} spiritual {Gathering perspectives for your inner journey} other {Gathering perspectives for your personal reading}}'**
  String chartReadingWaitingPreparing(String domain);

  /// Heading above the Chart tab's per-domain readings
  ///
  /// In en, this message translates to:
  /// **'Life Aspects'**
  String get chartLifeAspectsTitle;

  /// Bottom navigation Profile label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get bottomNavProfile;

  /// Film tab label for the fixed chart demo
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get bottomNavFilm;

  /// No description provided for @filmYourSky.
  ///
  /// In en, this message translates to:
  /// **'YOUR SKY'**
  String get filmYourSky;

  /// No description provided for @filmOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'A chart built from your details.'**
  String get filmOverviewTitle;

  /// No description provided for @filmExploreHint.
  ///
  /// In en, this message translates to:
  /// **'Tap ASC or a planet to explore its placement. Tap a zodiac glyph or house number to open that house, or browse every detail in Explore.'**
  String get filmExploreHint;

  /// No description provided for @filmViewAspect.
  ///
  /// In en, this message translates to:
  /// **'View Aspect'**
  String get filmViewAspect;

  /// No description provided for @filmHideAspect.
  ///
  /// In en, this message translates to:
  /// **'Hide aspect'**
  String get filmHideAspect;

  /// No description provided for @filmAskNow.
  ///
  /// In en, this message translates to:
  /// **'Ask now'**
  String get filmAskNow;

  /// No description provided for @filmViewOverview.
  ///
  /// In en, this message translates to:
  /// **'View overview'**
  String get filmViewOverview;

  /// No description provided for @filmImageInformation.
  ///
  /// In en, this message translates to:
  /// **'Image information'**
  String get filmImageInformation;

  /// No description provided for @filmExploreMenu.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get filmExploreMenu;

  /// No description provided for @filmSidebarBirthChart.
  ///
  /// In en, this message translates to:
  /// **'Birth chart'**
  String get filmSidebarBirthChart;

  /// No description provided for @filmSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get filmSettingsTitle;

  /// No description provided for @filmSettingsVoice.
  ///
  /// In en, this message translates to:
  /// **'Video Voice'**
  String get filmSettingsVoice;

  /// No description provided for @filmSettingsStyle.
  ///
  /// In en, this message translates to:
  /// **'Video style'**
  String get filmSettingsStyle;

  /// No description provided for @filmLineColor.
  ///
  /// In en, this message translates to:
  /// **'Line color'**
  String get filmLineColor;

  /// No description provided for @filmPreferenceChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get filmPreferenceChange;

  /// No description provided for @filmLineGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get filmLineGreen;

  /// No description provided for @filmLineBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get filmLineBlue;

  /// No description provided for @filmLineWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get filmLineWhite;

  /// No description provided for @filmLinePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get filmLinePink;

  /// No description provided for @filmVoiceDownloadStay.
  ///
  /// In en, this message translates to:
  /// **'Downloading your voice. Stay on this screen.'**
  String get filmVoiceDownloadStay;

  /// No description provided for @filmVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Film voice'**
  String get filmVoiceTitle;

  /// No description provided for @filmVoiceVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Quỳnh Anh · Vietnamese'**
  String get filmVoiceVietnamese;

  /// No description provided for @filmVoiceChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the voice pack…'**
  String get filmVoiceChecking;

  /// No description provided for @filmVoiceDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'Download {size} MB to use this voice offline.'**
  String filmVoiceDownloadSize(String size);

  /// No description provided for @filmVoiceDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {progress}'**
  String filmVoiceDownloading(String progress);

  /// No description provided for @filmVoiceInstalled.
  ///
  /// In en, this message translates to:
  /// **'Ready for your next Film playback.'**
  String get filmVoiceInstalled;

  /// No description provided for @filmVoiceDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download could not finish. Check your connection or available storage.'**
  String get filmVoiceDownloadFailed;

  /// No description provided for @filmVoicePreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice preview could not play on this device.'**
  String get filmVoicePreviewFailed;

  /// No description provided for @filmVoiceRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice pack could not be removed.'**
  String get filmVoiceRemoveFailed;

  /// No description provided for @filmVoiceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download voice'**
  String get filmVoiceDownload;

  /// No description provided for @filmVoicePreview.
  ///
  /// In en, this message translates to:
  /// **'Play sample'**
  String get filmVoicePreview;

  /// No description provided for @filmVoiceStopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop sample'**
  String get filmVoiceStopPreview;

  /// No description provided for @filmVoiceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove voice pack'**
  String get filmVoiceRemove;

  /// No description provided for @filmVoiceClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get filmVoiceClose;

  /// No description provided for @filmVoiceSample.
  ///
  /// In en, this message translates to:
  /// **'Every birth chart offers a different perspective. On October 15, look up and find Jupiter in the night sky.'**
  String get filmVoiceSample;

  /// No description provided for @filmGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'The film service could not generate your chart film. Please try again.'**
  String get filmGenerationFailed;

  /// No description provided for @filmInvalidManifest.
  ///
  /// In en, this message translates to:
  /// **'The film data does not match your chart or could not be read. Please try again.'**
  String get filmInvalidManifest;

  /// No description provided for @filmServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The film service is temporarily unavailable. Please try again later.'**
  String get filmServiceUnavailable;

  /// Message shown when chart film data or the embedded Film scene fails to load
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your chart film. Please try again.'**
  String get filmLoadFailed;

  /// Message shown when the signed-in user has no persisted chart for Film
  ///
  /// In en, this message translates to:
  /// **'Your chart isn\'t available for Film yet.'**
  String get filmChartUnavailable;

  /// Toast shown when Play waits for Film narration to finish preparing
  ///
  /// In en, this message translates to:
  /// **'Preparing narration. Film will play when the voice is ready.'**
  String get filmNarrationPreparing;

  /// Toast shown when Play waits for the Film to finish generating on the server
  ///
  /// In en, this message translates to:
  /// **'Film is being created. It will play automatically when ready.'**
  String get filmGenerating;

  /// Toast shown when Film narration could not be generated and playback is blocked
  ///
  /// In en, this message translates to:
  /// **'Narration could not be prepared. Tap Retry to try again.'**
  String get filmNarrationFailed;

  /// Ask The Priest screen title
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get askPriestTitle;

  /// Remaining daily questions
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} remaining today'**
  String askPriestRemainingToday(int remaining, int limit);

  /// Paid-tier badge on a selectable card
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get cardSelectPro;

  /// Textarea character counter
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} characters'**
  String inputCharacterCount(int count, int max);

  /// Debug-only action to dismiss the loading dialog
  ///
  /// In en, this message translates to:
  /// **'Hide loading'**
  String get loadingHide;

  /// Onboarding paywall action to start a paid Pro plan
  ///
  /// In en, this message translates to:
  /// **'Start with Pro'**
  String get paywallStartWithPro;

  /// Weekly subscription plan title
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get paywallPlanWeekly;

  /// Monthly subscription plan title
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallPlanMonthly;

  /// Annual subscription plan title
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get paywallPlanAnnual;

  /// Annual subscription trial description
  ///
  /// In en, this message translates to:
  /// **'3-day free trial'**
  String get paywallAnnualTrial;

  /// Hero title on the Welcome screen
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// Hero subtitle on the Welcome screen — placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Everything you need, in one simple app.'**
  String get welcomeSubtitle;

  /// Primary CTA on the Welcome screen
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// Leading text before the Log in link
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get welcomeAlreadyHaveAccount;

  /// Tappable link to the Login screen
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get welcomeLogIn;

  /// Skip button on the onboarding carousel
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Advance-to-next-slide button label
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Final carousel slide CTA, continues to the onboarding profile
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// Onboarding carousel slide 1 title
  ///
  /// In en, this message translates to:
  /// **'Meet The Priest'**
  String get onboardingSlide1Title;

  /// Onboarding carousel slide 1 description
  ///
  /// In en, this message translates to:
  /// **'The Priest delivers ancient insights in an approachable voice. You don\'t need to know about astrology or Vedic to fully understand the messages.'**
  String get onboardingSlide1Description;

  /// Onboarding carousel slide 2 title
  ///
  /// In en, this message translates to:
  /// **'Discover Your Destiny'**
  String get onboardingSlide2Title;

  /// Onboarding carousel slide 2 description
  ///
  /// In en, this message translates to:
  /// **'Be aware of cosmic movement and strategize your life, career and love life'**
  String get onboardingSlide2Description;

  /// Onboarding carousel slide 3 title
  ///
  /// In en, this message translates to:
  /// **'Sacred Letters'**
  String get onboardingSlide3Title;

  /// Onboarding carousel slide 3 description
  ///
  /// In en, this message translates to:
  /// **'Answers tailored to your questions and your favorite tone.'**
  String get onboardingSlide3Description;

  /// Onboarding carousel birth-time discovery slide title
  ///
  /// In en, this message translates to:
  /// **'Find Your True Birth Time'**
  String get onboardingSlide4Title;

  /// Onboarding carousel birth-time discovery slide description
  ///
  /// In en, this message translates to:
  /// **'\"Why doesn\'t astrology seem accurate to me?\"\nYour birth time could be one factor—explore how.'**
  String get onboardingSlide4Description;

  /// Onboarding carousel relationship compatibility slide title
  ///
  /// In en, this message translates to:
  /// **'See How Your Fate Aligns'**
  String get onboardingSlide5Title;

  /// Onboarding carousel relationship compatibility slide description
  ///
  /// In en, this message translates to:
  /// **'Explore your cosmic chemistry, emotional patterns, and long-term potential with someone special.'**
  String get onboardingSlide5Description;

  /// Onboarding carousel favorable daily timing slide title
  ///
  /// In en, this message translates to:
  /// **'Time It With the Stars'**
  String get onboardingSlide6Title;

  /// Onboarding carousel favorable daily timing slide description
  ///
  /// In en, this message translates to:
  /// **'Always be confident enough to act at the right moment and seize the best opportunity with Vedic guidance.'**
  String get onboardingSlide6Description;

  /// No description provided for @onboardingAstrologyAlignment.
  ///
  /// In en, this message translates to:
  /// **'Astrology Alignment'**
  String get onboardingAstrologyAlignment;

  /// Current onboarding step progress label
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStepOneOfEight(int step, int total);

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingYourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name *'**
  String get onboardingYourName;

  /// No description provided for @onboardingNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get onboardingNamePlaceholder;

  /// No description provided for @onboardingGender.
  ///
  /// In en, this message translates to:
  /// **'Gender *'**
  String get onboardingGender;

  /// No description provided for @onboardingGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingGenderFemale;

  /// No description provided for @onboardingGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingGenderMale;

  /// No description provided for @onboardingGenderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get onboardingGenderOther;

  /// No description provided for @onboardingGenderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get onboardingGenderPreferNotToSay;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Primary action on the final onboarding carousel slide.
  ///
  /// In en, this message translates to:
  /// **'Create your birth chart'**
  String get onboardingCreateBirthChart;

  /// No description provided for @onboardingCompleteFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete your profile. Please check your connection and try again.'**
  String get onboardingCompleteFailed;

  /// No description provided for @onboardingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before we begin'**
  String get onboardingConsentTitle;

  /// No description provided for @onboardingConsentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Vedic Wisdom & Guidance'**
  String get onboardingConsentCardTitle;

  /// No description provided for @onboardingConsentDescription.
  ///
  /// In en, this message translates to:
  /// **'Astara provides astrological calculations and interpretations based on the Sidereal Astrology system.\n\nThis content is intended for self-reflection and personal exploration only. Astrology is not a substitute for medical, legal, or financial advice.'**
  String get onboardingConsentDescription;

  /// No description provided for @onboardingConsentAcknowledgement.
  ///
  /// In en, this message translates to:
  /// **'I understand how these calculations are used and agree to the terms for personalized spiritual guidance.'**
  String get onboardingConsentAcknowledgement;

  /// No description provided for @onboardingConsentReadOur.
  ///
  /// In en, this message translates to:
  /// **'Read our '**
  String get onboardingConsentReadOur;

  /// No description provided for @onboardingTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get onboardingTermsOfService;

  /// No description provided for @onboardingConsentAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get onboardingConsentAnd;

  /// No description provided for @onboardingPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get onboardingPrivacyPolicy;

  /// No description provided for @ahaMomentEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your Free Celestial Reading'**
  String get ahaMomentEyebrow;

  /// No description provided for @ahaMomentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your First Glimpse'**
  String get ahaMomentTitle;

  /// No description provided for @ahaMomentQuestionPrefix.
  ///
  /// In en, this message translates to:
  /// **'Q:'**
  String get ahaMomentQuestionPrefix;

  /// Shown when onboarding returns no chart signatures, including unknown birth time.
  ///
  /// In en, this message translates to:
  /// **'Your first insights aren’t available yet. You can continue and explore Astara.'**
  String get ahaMomentEmpty;

  /// No description provided for @ahaMomentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Astrology Interpretation'**
  String get ahaMomentCardTitle;

  /// No description provided for @ahaMomentContent.
  ///
  /// In en, this message translates to:
  /// **'At the exact moment of your birth, the cosmic alignment initiated a powerful spiritual path in the house of relationships and devotion.\n\nThe Priest shares this wisdom: \"That which you seek is also seeking you with the speed of light.\"'**
  String get ahaMomentContent;

  /// Question title on the onboarding birthdate step
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get onboardingBirthDateTitle;

  /// Decorative title above the birthdate wheel picker
  ///
  /// In en, this message translates to:
  /// **'The Book of Birth Days'**
  String get onboardingBirthDateCardTitle;

  /// No description provided for @onboardingAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Where were you born?'**
  String get onboardingAddressTitle;

  /// No description provided for @onboardingAddressCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City of Birth'**
  String get onboardingAddressCityLabel;

  /// No description provided for @onboardingAddressSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get onboardingAddressSearchHint;

  /// No description provided for @onboardingAddressSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get onboardingAddressSelect;

  /// No description provided for @onboardingAddressSearchLoading.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get onboardingAddressSearchLoading;

  /// No description provided for @onboardingAddressSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get onboardingAddressSearchEmpty;

  /// No description provided for @onboardingAddressSearchError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load cities'**
  String get onboardingAddressSearchError;

  /// No description provided for @onboardingBirthTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you know your exact birth time?'**
  String get onboardingBirthTimeTitle;

  /// No description provided for @onboardingBirthTimeKnownTitle.
  ///
  /// In en, this message translates to:
  /// **'Yes, I know my birth time'**
  String get onboardingBirthTimeKnownTitle;

  /// No description provided for @onboardingBirthTimeKnownDescription.
  ///
  /// In en, this message translates to:
  /// **'A precise birth time helps calculate your ascendant, Nakshatras, and unlock the full interactive Life Map.'**
  String get onboardingBirthTimeKnownDescription;

  /// No description provided for @onboardingBirthTimeUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'No, I don\'t know my time'**
  String get onboardingBirthTimeUnknownTitle;

  /// No description provided for @onboardingBirthTimeUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'You can continue now. Find and apply your birth time in Cycles later to unlock your Life Map.'**
  String get onboardingBirthTimeUnknownDescription;

  /// No description provided for @onboardingBirthTimePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'What time were you born?'**
  String get onboardingBirthTimePickerTitle;

  /// No description provided for @onboardingBirthTimePickerEyebrow.
  ///
  /// In en, this message translates to:
  /// **'STEP 1/2: SCREENING'**
  String get onboardingBirthTimePickerEyebrow;

  /// No description provided for @onboardingBirthTimePickerDescription.
  ///
  /// In en, this message translates to:
  /// **'Your birth time affects your ascendant (Lagna) and other chart calculations. More accurate data leads to more precise readings.'**
  String get onboardingBirthTimePickerDescription;

  /// No description provided for @onboardingBirthTimePickerUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know my birth time'**
  String get onboardingBirthTimePickerUnknownTitle;

  /// No description provided for @onboardingBirthTimePickerUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'You can continue now and refine your birth time later through rectification.'**
  String get onboardingBirthTimePickerUnknownDescription;

  /// No description provided for @onboardingInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What draws you most?'**
  String get onboardingInterestsTitle;

  /// No description provided for @onboardingInterestsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the areas of life you want to focus on. These choices will shape your first free reading.'**
  String get onboardingInterestsDescription;

  /// No description provided for @onboardingInterestsPrompt.
  ///
  /// In en, this message translates to:
  /// **'This will be your main focus on Home.'**
  String get onboardingInterestsPrompt;

  /// No description provided for @onboardingInterestHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get onboardingInterestHealth;

  /// No description provided for @onboardingInterestCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get onboardingInterestCareer;

  /// No description provided for @onboardingInterestFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get onboardingInterestFinance;

  /// No description provided for @onboardingInterestSpirituality.
  ///
  /// In en, this message translates to:
  /// **'Spirituality'**
  String get onboardingInterestSpirituality;

  /// No description provided for @onboardingInterestLovePartnership.
  ///
  /// In en, this message translates to:
  /// **'Love/Partnership'**
  String get onboardingInterestLovePartnership;

  /// No description provided for @onboardingInterestFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get onboardingInterestFamily;

  /// No description provided for @onboardingInterestFengShuiLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Feng Shui/Lifestyle'**
  String get onboardingInterestFengShuiLifestyle;

  /// No description provided for @onboardingReadingVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your reading voice'**
  String get onboardingReadingVoiceTitle;

  /// No description provided for @onboardingReadingVoiceDigitalSoulmateTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Soulmate'**
  String get onboardingReadingVoiceDigitalSoulmateTitle;

  /// No description provided for @onboardingReadingVoiceDigitalSoulmateDescription.
  ///
  /// In en, this message translates to:
  /// **'Intuitive, warm & empathetic'**
  String get onboardingReadingVoiceDigitalSoulmateDescription;

  /// No description provided for @onboardingReadingVoiceWarmFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm Friend'**
  String get onboardingReadingVoiceWarmFriendTitle;

  /// No description provided for @onboardingReadingVoiceWarmFriendDescription.
  ///
  /// In en, this message translates to:
  /// **'Conversational & supportive'**
  String get onboardingReadingVoiceWarmFriendDescription;

  /// No description provided for @onboardingReadingVoicePracticalCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'Practical Coach'**
  String get onboardingReadingVoicePracticalCoachTitle;

  /// No description provided for @onboardingReadingVoicePracticalCoachDescription.
  ///
  /// In en, this message translates to:
  /// **'Action-oriented & direct'**
  String get onboardingReadingVoicePracticalCoachDescription;

  /// No description provided for @onboardingReadingVoiceClassicJyotishiTitle.
  ///
  /// In en, this message translates to:
  /// **'Classic Jyotishi'**
  String get onboardingReadingVoiceClassicJyotishiTitle;

  /// No description provided for @onboardingReadingVoiceClassicJyotishiDescription.
  ///
  /// In en, this message translates to:
  /// **'Grounded in traditional Vedic interpretation'**
  String get onboardingReadingVoiceClassicJyotishiDescription;

  /// No description provided for @onboardingReadingVoicePoeticStorytellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Poetic Storyteller'**
  String get onboardingReadingVoicePoeticStorytellerTitle;

  /// No description provided for @onboardingReadingVoicePoeticStorytellerDescription.
  ///
  /// In en, this message translates to:
  /// **'Narrative, rich & symbolic'**
  String get onboardingReadingVoicePoeticStorytellerDescription;

  /// No description provided for @onboardingReadingVoiceBeginnerFriendlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner Friendly'**
  String get onboardingReadingVoiceBeginnerFriendlyTitle;

  /// No description provided for @onboardingReadingVoiceBeginnerFriendlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Clear, simple explanation'**
  String get onboardingReadingVoiceBeginnerFriendlyDescription;

  /// Heading for the reading-length onboarding page
  ///
  /// In en, this message translates to:
  /// **'How detailed should readings be?'**
  String get onboardingReadingLengthTitle;

  /// Free reading-length option title
  ///
  /// In en, this message translates to:
  /// **'Brief'**
  String get onboardingReadingLengthBriefTitle;

  /// Free reading-length option description
  ///
  /// In en, this message translates to:
  /// **'Quick overview'**
  String get onboardingReadingLengthBriefDescription;

  /// Paid reading-length option title
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get onboardingReadingLengthBalancedTitle;

  /// Paid reading-length option description
  ///
  /// In en, this message translates to:
  /// **'Deeper context'**
  String get onboardingReadingLengthBalancedDescription;

  /// Paid practical coach reading-length option title
  ///
  /// In en, this message translates to:
  /// **'In-Depth Reading'**
  String get onboardingReadingLengthPracticalCoachTitle;

  /// Paid practical coach reading-length option description
  ///
  /// In en, this message translates to:
  /// **'More detail and nuance'**
  String get onboardingReadingLengthPracticalCoachDescription;

  /// No description provided for @onboardingTimePickerHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get onboardingTimePickerHour;

  /// No description provided for @onboardingTimePickerMinute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get onboardingTimePickerMinute;

  /// No description provided for @onboardingTimePickerPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get onboardingTimePickerPeriod;

  /// No description provided for @onboardingTimePickerAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get onboardingTimePickerAm;

  /// No description provided for @onboardingTimePickerPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get onboardingTimePickerPm;

  /// No description provided for @onboardingMonthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get onboardingMonthJanuary;

  /// No description provided for @onboardingMonthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get onboardingMonthFebruary;

  /// No description provided for @onboardingMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get onboardingMonthMarch;

  /// No description provided for @onboardingMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get onboardingMonthApril;

  /// No description provided for @onboardingMonthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get onboardingMonthMay;

  /// No description provided for @onboardingMonthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get onboardingMonthJune;

  /// No description provided for @onboardingMonthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get onboardingMonthJuly;

  /// No description provided for @onboardingMonthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get onboardingMonthAugust;

  /// No description provided for @onboardingMonthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get onboardingMonthSeptember;

  /// No description provided for @onboardingMonthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get onboardingMonthOctober;

  /// No description provided for @onboardingMonthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get onboardingMonthNovember;

  /// No description provided for @onboardingMonthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get onboardingMonthDecember;

  /// No description provided for @onboardingDatePickerDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get onboardingDatePickerDay;

  /// No description provided for @onboardingDatePickerMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get onboardingDatePickerMonth;

  /// No description provided for @onboardingDatePickerYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get onboardingDatePickerYear;

  /// Login screen title
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// Login screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose a way to continue.'**
  String get loginSubtitle;

  /// Subtitle on the welcome and social sign-up screen
  ///
  /// In en, this message translates to:
  /// **'Understand yourself at such level  that'**
  String get loginWelcomeSubtitle;

  /// Emphasized second part of the welcome subtitle, displayed after loginWelcomeSubtitle
  ///
  /// In en, this message translates to:
  /// **'you have never been experienced'**
  String get loginWelcomeSubtitleEmphasis;

  /// Welcome screen sign-up button for Apple (iOS only)
  ///
  /// In en, this message translates to:
  /// **'Sign up with Apple'**
  String get loginSignUpWithApple;

  /// Welcome screen sign-up button for Google
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get loginSignUpWithGoogle;

  /// Welcome screen sign-up button for Facebook
  ///
  /// In en, this message translates to:
  /// **'Sign up with Facebook'**
  String get loginSignUpWithFacebook;

  /// Google sign-in button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginContinueWithGoogle;

  /// Facebook sign-in button
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get loginContinueWithFacebook;

  /// Apple sign-in button, iOS only
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get loginContinueWithApple;

  /// Checkbox label gating the sign-in buttons
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get loginTermsAgreement;

  /// Toast shown when signing in without accepting Terms
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms to continue'**
  String get loginTermsRequired;

  /// Fallback error toast when sign-in fails with no message
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get loginFailedGeneric;

  /// No description provided for @deepenYourCosmicJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Deepen Your Cosmic Journey'**
  String get deepenYourCosmicJourneyTitle;

  /// No description provided for @deepenYourCosmicJourneyDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock deep metaphysical calculations and daily horoscopes.'**
  String get deepenYourCosmicJourneyDescription;

  /// No description provided for @proAskPriestDaily.
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest 8× every day'**
  String get proAskPriestDaily;

  /// No description provided for @proExplorePersonalProfiles.
  ///
  /// In en, this message translates to:
  /// **'Save 4 Synastry profiles total (1 free + 3 with Pro)'**
  String get proExplorePersonalProfiles;

  /// No description provided for @proDiscoverSynastry.
  ///
  /// In en, this message translates to:
  /// **'Discover relationship dynamics with Synastry'**
  String get proDiscoverSynastry;

  /// No description provided for @proFreeBirthChartRectification.
  ///
  /// In en, this message translates to:
  /// **'Refine your birth chart with free rectification'**
  String get proFreeBirthChartRectification;

  /// No description provided for @lifetimeAskPriestDaily.
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest 10× every day'**
  String get lifetimeAskPriestDaily;

  /// No description provided for @lifetimeExploreProfiles.
  ///
  /// In en, this message translates to:
  /// **'Explore up to 8 profiles'**
  String get lifetimeExploreProfiles;

  /// No description provided for @lifetimePayOnceForever.
  ///
  /// In en, this message translates to:
  /// **'Pay once. Keep exploring forever.'**
  String get lifetimePayOnceForever;

  /// No description provided for @lifetimeDiscoverSynastry.
  ///
  /// In en, this message translates to:
  /// **'Discover deeper connections with Synastry'**
  String get lifetimeDiscoverSynastry;

  /// No description provided for @lifetimeFreeBirthChartRectification.
  ///
  /// In en, this message translates to:
  /// **'Refine your birth chart with free rectification'**
  String get lifetimeFreeBirthChartRectification;

  /// No description provided for @planTypeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planTypeMonthly;

  /// No description provided for @planTypeAnnual.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planTypeAnnual;

  /// No description provided for @billedMonthly.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get billedMonthly;

  /// No description provided for @billedAnnual.
  ///
  /// In en, this message translates to:
  /// **'Billed annually'**
  String get billedAnnual;

  /// No description provided for @proAstrologer.
  ///
  /// In en, this message translates to:
  /// **'Pro Astrologer'**
  String get proAstrologer;

  /// No description provided for @startWithProTrial.
  ///
  /// In en, this message translates to:
  /// **'Start with Pro ({days}-Day Trial)'**
  String startWithProTrial(int days);

  /// No description provided for @trialCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'No commitment. Cancel trial anytime in settings.'**
  String get trialCancelAnytime;

  /// No description provided for @continueWithFree.
  ///
  /// In en, this message translates to:
  /// **'Continue with Free'**
  String get continueWithFree;

  /// Paywall screen title — placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Deepen Your Cosmic Journey'**
  String get paywallTitle;

  /// Mock benefit 1 title, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Unlimited access'**
  String get paywallBenefit1Title;

  /// Mock benefit 1 description, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Use every feature without limits.'**
  String get paywallBenefit1Description;

  /// Mock benefit 2 title, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallBenefit2Title;

  /// Mock benefit 2 description, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Enjoy a distraction-free experience.'**
  String get paywallBenefit2Description;

  /// Mock benefit 3 title, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Priority support'**
  String get paywallBenefit3Title;

  /// Mock benefit 3 description, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Get help faster when you need it.'**
  String get paywallBenefit3Description;

  /// Mock benefit 4 title, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Early access'**
  String get paywallBenefit4Title;

  /// Mock benefit 4 description, placeholder copy
  ///
  /// In en, this message translates to:
  /// **'Try new features before anyone else.'**
  String get paywallBenefit4Description;

  /// Primary purchase button
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get paywallCta;

  /// Annual plan savings compared with twelve monthly renewals, using current Store prices.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String paywallAnnualSavings(String amount);

  /// Restore purchases button
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get paywallRestore;

  /// Toast shown after a successful mock purchase
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get paywallPurchaseSuccess;

  /// Error toast when a purchase fails
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. Please try again.'**
  String get paywallPurchaseFailed;

  /// Error toast when there are no purchases to restore
  ///
  /// In en, this message translates to:
  /// **'No purchases to restore.'**
  String get paywallNoPurchases;

  /// ApiException fallback message for ApiExceptionKind.network
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get apiErrorNetwork;

  /// ApiException fallback message for ApiExceptionKind.timeout
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get apiErrorTimeout;

  /// ApiException fallback message for ApiExceptionKind.server
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end.'**
  String get apiErrorServer;

  /// ApiException fallback message for ApiExceptionKind.unauthorized
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get apiErrorUnauthorized;

  /// ApiException fallback message for ApiExceptionKind.forbidden
  ///
  /// In en, this message translates to:
  /// **'You do not have access to do that.'**
  String get apiErrorForbidden;

  /// ApiException fallback message for ApiExceptionKind.notFound
  ///
  /// In en, this message translates to:
  /// **'We could not find what you were looking for.'**
  String get apiErrorNotFound;

  /// ApiException fallback message for ApiExceptionKind.validation
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get apiErrorValidation;

  /// ApiException fallback message for ApiExceptionKind.rateLimited
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again shortly.'**
  String get apiErrorRateLimited;

  /// ApiException fallback message for badRequest, client, cancelled, and unknown kinds
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get apiErrorGeneric;

  /// No description provided for @welcomeGivingJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start Your Giving Journey'**
  String get welcomeGivingJourneyTitle;

  /// No description provided for @apiErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with the current state. Please refresh and try again.'**
  String get apiErrorConflict;

  /// No description provided for @apiErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'This action is temporarily locked. Please try again later.'**
  String get apiErrorLocked;

  /// AUTH-009 / AUTH-010 — session revoked, or the account is being deleted. Terminal: route to sign-in.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get apiErrorAuthSessionRevoked;

  /// AUTH-011 — sign-in identity belongs to an account whose purge has not finished.
  ///
  /// In en, this message translates to:
  /// **'This account is being deleted. Please try again later.'**
  String get apiErrorAuthDeletionInProgress;

  /// AUTH-012 — quota identity already owned by another active account.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is already linked to another account.'**
  String get apiErrorAuthQuotaIdentityConflict;

  /// No description provided for @apiErrorAuthInvalidSession.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer valid. Please try again.'**
  String get apiErrorAuthInvalidSession;

  /// No description provided for @apiErrorAuthIdentityConflict.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is already associated with another account.'**
  String get apiErrorAuthIdentityConflict;

  /// No description provided for @apiErrorAuthAccessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Your account currently cannot access this feature.'**
  String get apiErrorAuthAccessRestricted;

  /// No description provided for @apiErrorAuthJournalLocked.
  ///
  /// In en, this message translates to:
  /// **'Your journal is temporarily locked after too many incorrect attempts. Please try again later.'**
  String get apiErrorAuthJournalLocked;

  /// No description provided for @apiErrorAuthInvalidSocialCredential.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify your social sign-in. Please sign in again.'**
  String get apiErrorAuthInvalidSocialCredential;

  /// No description provided for @apiErrorAuthSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get apiErrorAuthSessionExpired;

  /// No description provided for @apiErrorAuthSessionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer available. Please sign in again.'**
  String get apiErrorAuthSessionUnavailable;

  /// No description provided for @apiErrorAuthProviderAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This social account is already linked to another account.'**
  String get apiErrorAuthProviderAlreadyLinked;

  /// No description provided for @apiErrorAuthLastSignInMethod.
  ///
  /// In en, this message translates to:
  /// **'You can\'t remove your only sign-in method. Add another sign-in method first.'**
  String get apiErrorAuthLastSignInMethod;

  /// ApiException message for PaywallErrorCode.noPurchases
  ///
  /// In en, this message translates to:
  /// **'You have no purchases to restore.'**
  String get apiErrorNoPurchases;

  /// No description provided for @apiErrorPaymentUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This payment method is not supported.'**
  String get apiErrorPaymentUnsupported;

  /// No description provided for @apiErrorPaymentInvalidReceipt.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify this purchase. Please try again.'**
  String get apiErrorPaymentInvalidReceipt;

  /// No description provided for @apiErrorPaymentExpiredReceipt.
  ///
  /// In en, this message translates to:
  /// **'This purchase is no longer active.'**
  String get apiErrorPaymentExpiredReceipt;

  /// No description provided for @apiErrorPaymentProductMismatch.
  ///
  /// In en, this message translates to:
  /// **'The purchased product does not match the selected plan.'**
  String get apiErrorPaymentProductMismatch;

  /// No description provided for @apiErrorPaymentPlanNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find the subscription plan for this purchase.'**
  String get apiErrorPaymentPlanNotFound;

  /// No description provided for @apiErrorPaymentVerificationLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many purchase verification attempts. Please try again later.'**
  String get apiErrorPaymentVerificationLimit;

  /// No description provided for @apiErrorPaymentGatewayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The payment service is temporarily unavailable. Please try again later.'**
  String get apiErrorPaymentGatewayUnavailable;

  /// No description provided for @apiErrorPaymentInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t validate the payment information.'**
  String get apiErrorPaymentInvalid;

  /// No description provided for @apiErrorPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is still being processed. Please try again shortly.'**
  String get apiErrorPaymentPending;

  /// No description provided for @apiErrorPaymentEntitlementFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t activate your purchase. Please try again.'**
  String get apiErrorPaymentEntitlementFailed;

  /// No description provided for @apiErrorSubscriptionOwnedByAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'This subscription is already linked to another account.'**
  String get apiErrorSubscriptionOwnedByAnotherAccount;

  /// No description provided for @apiErrorAffirmationLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s affirmation regeneration limit.'**
  String get apiErrorAffirmationLimit;

  /// No description provided for @apiErrorPremiumRequired.
  ///
  /// In en, this message translates to:
  /// **'This feature requires a Premium subscription.'**
  String get apiErrorPremiumRequired;

  /// No description provided for @apiErrorQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the current usage limit. Please try again later.'**
  String get apiErrorQuotaExceeded;

  /// No description provided for @apiErrorStoryQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your story limit.'**
  String get apiErrorStoryQuotaExceeded;

  /// No description provided for @apiErrorResourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item could not be found or is no longer available.'**
  String get apiErrorResourceNotFound;

  /// No description provided for @apiErrorInvalidResourceState.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available in the item\'s current state.'**
  String get apiErrorInvalidResourceState;

  /// No description provided for @apiErrorTooManyGoals.
  ///
  /// In en, this message translates to:
  /// **'You can select up to 3 goals.'**
  String get apiErrorTooManyGoals;

  /// No description provided for @apiErrorGoalTooLong.
  ///
  /// In en, this message translates to:
  /// **'This goal is too long. Please shorten it.'**
  String get apiErrorGoalTooLong;

  /// No description provided for @apiErrorContentTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 50 characters.'**
  String get apiErrorContentTooShort;

  /// No description provided for @apiErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t upload or access this file. Please try again.'**
  String get apiErrorStorage;

  /// No description provided for @apiErrorAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The reading service is temporarily unavailable. Please try again later.'**
  String get apiErrorAiUnavailable;

  /// No description provided for @apiErrorJobDispatch.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start this request. Please try again.'**
  String get apiErrorJobDispatch;

  /// No description provided for @journalPinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new PIN'**
  String get journalPinSetupTitle;

  /// No description provided for @journalPinSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a 6-digit PIN to keep your journal private.'**
  String get journalPinSetupDescription;

  /// No description provided for @journalPinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get journalPinConfirmTitle;

  /// No description provided for @journalPinConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN again to make sure it\'s correct.'**
  String get journalPinConfirmDescription;

  /// No description provided for @journalPinRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is required each time you open Journal.'**
  String get journalPinRequiredHint;

  /// No description provided for @journalPinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'PINs don’t match. Please try again.'**
  String get journalPinMismatchError;

  /// No description provided for @journalPinSetupFailedError.
  ///
  /// In en, this message translates to:
  /// **'Unable to set your PIN. Please try again.'**
  String get journalPinSetupFailedError;

  /// No description provided for @journalPinDeleteSemantics.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get journalPinDeleteSemantics;

  /// G-04 unlock screen title
  ///
  /// In en, this message translates to:
  /// **'Enter Your PIN'**
  String get journalEnterPinTitle;

  /// G-04 unlock screen description
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to unlock your journal'**
  String get journalEnterPinDescription;

  /// G-04 app bar title
  ///
  /// In en, this message translates to:
  /// **'Journal Security'**
  String get journalSecureLedgerTitle;

  /// G-03 success modal title
  ///
  /// In en, this message translates to:
  /// **'Your Journal Is Protected'**
  String get journalProtectedTitle;

  /// G-03 success modal description
  ///
  /// In en, this message translates to:
  /// **'Your PIN has been created. Your private reflections are now protected.'**
  String get journalProtectedDescription;

  /// G-03 success modal CTA
  ///
  /// In en, this message translates to:
  /// **'View Journal'**
  String get journalProtectedCta;

  /// G-05 app bar title
  ///
  /// In en, this message translates to:
  /// **'Access Suspended'**
  String get journalLockedAppBarTitle;

  /// G-05 headline
  ///
  /// In en, this message translates to:
  /// **'Journal Locked'**
  String get journalLockedTitle;

  /// G-05 countdown label
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Please wait:'**
  String get journalLockedCountdownLabel;

  /// G-05 supporting copy
  ///
  /// In en, this message translates to:
  /// **'For security, journal access is temporarily locked.'**
  String get journalLockedDescription;

  /// G-05 primary action
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get journalLockedBackHome;

  /// Link shown on G-04/G-05 to start forgot-PIN re-auth
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get journalForgotPin;

  /// G-06 app bar title
  ///
  /// In en, this message translates to:
  /// **'Reset Journal PIN'**
  String get journalResetPinAppBarTitle;

  /// G-06 headline
  ///
  /// In en, this message translates to:
  /// **'Reset Your PIN'**
  String get journalResetPinTitle;

  /// G-06 supporting copy
  ///
  /// In en, this message translates to:
  /// **'Sign in again to create a new PIN. Your current PIN will be replaced.'**
  String get journalResetPinDescription;

  /// G-06 warning copy
  ///
  /// In en, this message translates to:
  /// **'For your privacy, your old PIN cannot be recovered once it has been replaced.'**
  String get journalResetPinWarning;

  /// Shown on G-04 after a wrong-PIN unlock attempt
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Please try again.'**
  String get journalPinWrongError;

  /// Shown on G-06 when the re-authenticated identity differs from the signed-in account
  ///
  /// In en, this message translates to:
  /// **'That sign-in belongs to a different account. Sign in with the account whose journal you want to unlock.'**
  String get journalReauthAccountMismatchError;

  /// R-01 countdown under the PIN dots after a wrong attempt
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt left} other{{count} attempts left}}'**
  String journalPinAttemptsLeft(num count);

  /// S-07-01 AI opt-in row title
  ///
  /// In en, this message translates to:
  /// **'Let The Priest read your journal'**
  String get journalAiOptinTitle;

  /// S-07-01 AI opt-in row subtitle
  ///
  /// In en, this message translates to:
  /// **'Personalizes readings with what you write.'**
  String get journalAiOptinSubtitle;

  /// N-LEGAL-02 consent dialog title (REQ-JOUR-003)
  ///
  /// In en, this message translates to:
  /// **'Let The Priest read your journal?'**
  String get journalAiOptinConsentTitle;

  /// N-LEGAL-02 consent dialog body, per srs/10-notifications.md
  ///
  /// In en, this message translates to:
  /// **'Allow The Priest to read your journal to personalize your readings? You can turn this off at any time.'**
  String get journalAiOptinConsentDescription;

  /// N-LEGAL-02 consent dialog confirm action
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get journalAiOptinConsentAccept;

  /// N-LEGAL-02 consent dialog dismiss action
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get journalAiOptinConsentDecline;

  /// S-07-01 change-PIN sheet title
  ///
  /// In en, this message translates to:
  /// **'Change journal PIN'**
  String get journalChangePinTitle;

  /// Change-PIN step 1 of 3 title (Figma 601:9585)
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get journalChangePinCurrentStep;

  /// Change-PIN step 1 of 3 description. Figma 601:9553 draws no description under this title; the slot is filled so the three steps do not shift vertically as the user advances
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you before choosing a new PIN.'**
  String get journalChangePinCurrentDescription;

  /// Change-PIN success dialog title (Figma 601:9765)
  ///
  /// In en, this message translates to:
  /// **'Journal PIN Updated'**
  String get journalChangePinUpdatedTitle;

  /// Change-PIN success dialog description (Figma 601:9766)
  ///
  /// In en, this message translates to:
  /// **'Your journal is now protected with your new PIN.'**
  String get journalChangePinUpdatedDescription;

  /// Change-PIN success dialog CTA (Figma I743:10607;704:7250)
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get journalChangePinUpdatedCta;

  /// Change-PIN sheet: the confirmation did not match the new PIN
  ///
  /// In en, this message translates to:
  /// **'Those PINs do not match. Enter the new PIN again.'**
  String get journalChangePinMismatchError;

  /// Change-PIN sheet: VAL-001 wrong_current_pin
  ///
  /// In en, this message translates to:
  /// **'Your current PIN is incorrect.'**
  String get journalChangePinWrongCurrentError;

  /// Change-PIN sheet: confirmation after a successful change
  ///
  /// In en, this message translates to:
  /// **'Your journal PIN has been changed.'**
  String get journalChangePinSuccess;

  /// Change-PIN sheet: link to the forgot-PIN re-auth flow
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get journalChangePinForgotCta;

  /// Shown on G-06 when resetPin is refused with AUTH-003 reauth_required — the re-auth proof is missing or older than the backend's 5-minute window
  ///
  /// In en, this message translates to:
  /// **'That sign-in took too long to confirm. Sign in again to reset your PIN.'**
  String get journalReauthExpiredError;

  /// G-11/G-12 empty-state title
  ///
  /// In en, this message translates to:
  /// **'Your journal is waiting.'**
  String get journalEmptyTitle;

  /// G-11/G-12 empty-state supporting copy
  ///
  /// In en, this message translates to:
  /// **'Capture your thoughts, emotions, dreams, or reflections. Every entry becomes part of your personal journey.'**
  String get journalEmptyDescription;

  /// G-11/G-12 empty-state primary action
  ///
  /// In en, this message translates to:
  /// **'Write your first journal'**
  String get journalEmptyCta;

  /// G-13 shown under the date label when the selected calendar day has no entries
  ///
  /// In en, this message translates to:
  /// **'No entries on this day.'**
  String get journalCalendarDayEmpty;

  /// Shown on the Journal tab after the PIN popup is dismissed without unlocking
  ///
  /// In en, this message translates to:
  /// **'Please enter your PIN to access this feature.'**
  String get journalLockedPromptMessage;

  /// Shown on the Journal tab after the PIN popup is dismissed without unlocking
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get journalLockedPromptCta;

  /// G-11/G-13 shown when the list or calendar fails to load for an ordinary (non-re-lock) reason
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your journal.'**
  String get journalLoadFailedMessage;

  /// G-11/G-13 retry action on the load-failed block
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get journalRetryCta;

  /// Calendar weekday header abbreviation, Sunday
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get journalCalendarWeekdaySu;

  /// Calendar weekday header abbreviation, Monday
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get journalCalendarWeekdayMo;

  /// Calendar weekday header abbreviation, Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get journalCalendarWeekdayTu;

  /// Calendar weekday header abbreviation, Wednesday
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get journalCalendarWeekdayWe;

  /// Calendar weekday header abbreviation, Thursday
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get journalCalendarWeekdayTh;

  /// Calendar weekday header abbreviation, Friday
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get journalCalendarWeekdayFr;

  /// Calendar weekday header abbreviation, Saturday
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get journalCalendarWeekdaySa;

  /// G-13 shown under the calendar when the selected day has no entries
  ///
  /// In en, this message translates to:
  /// **'No entries for this day.'**
  String get journalCalendarDayEntriesEmpty;

  /// G-14/G-15 write app-bar title
  ///
  /// In en, this message translates to:
  /// **'Write Journal'**
  String get journalComposeWriteTitle;

  /// G-16 edit app-bar title
  ///
  /// In en, this message translates to:
  /// **'Edit Journal'**
  String get journalComposeEditTitle;

  /// G-14..G-16 top-bar save action
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get journalComposeSave;

  /// G-14..G-16 title field placeholder
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get journalComposeTitlePlaceholder;

  /// G-14..G-16 body field placeholder
  ///
  /// In en, this message translates to:
  /// **'Write what\'s on your mind...'**
  String get journalComposeBodyPlaceholder;

  /// G-17 detail app-bar title
  ///
  /// In en, this message translates to:
  /// **'View Journal'**
  String get journalDetailTitle;

  /// G-17 bottom action opening the edit flow
  ///
  /// In en, this message translates to:
  /// **'Edit journal'**
  String get journalDetailEditCta;

  /// G-20 delete-confirm modal title
  ///
  /// In en, this message translates to:
  /// **'Delete Entry?'**
  String get journalDeleteConfirmTitle;

  /// G-20 delete-confirm modal description
  ///
  /// In en, this message translates to:
  /// **'This entry will be permanently deleted from your journal. This can\'t be undone.'**
  String get journalDeleteConfirmDescription;

  /// G-20 delete-confirm modal CTA that dismisses the modal
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get journalDeleteConfirmCancelCta;

  /// G-20 delete-confirm modal CTA that deletes the entry
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get journalDeleteConfirmCta;

  /// G-21 save-confirm modal title
  ///
  /// In en, this message translates to:
  /// **'Journal saved'**
  String get journalSaveConfirmTitle;

  /// G-21 save-confirm modal description
  ///
  /// In en, this message translates to:
  /// **'Your reflection is ready whenever you\'d like to revisit it.'**
  String get journalSaveConfirmDescription;

  /// G-21 save-confirm modal primary CTA opening the saved entry
  ///
  /// In en, this message translates to:
  /// **'View Journal'**
  String get journalSaveConfirmSaveCta;

  /// G-21 save-confirm modal secondary CTA returning to the list
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get journalSaveConfirmDiscardCta;

  /// G-22 cancel modal title
  ///
  /// In en, this message translates to:
  /// **'Discard this journal entry?'**
  String get journalCancelTitle;

  /// G-22 cancel modal description
  ///
  /// In en, this message translates to:
  /// **'If you discard this entry, your unsaved changes will be lost.'**
  String get journalCancelDescription;

  /// G-22 cancel modal secondary CTA that dismisses the modal
  ///
  /// In en, this message translates to:
  /// **'Keep Writing'**
  String get journalCancelKeepWritingCta;

  /// G-22 cancel modal primary CTA that discards the draft
  ///
  /// In en, this message translates to:
  /// **'Discard entry'**
  String get journalCancelDiscardCta;

  /// Message shown when the journal is saved successfully
  ///
  /// In en, this message translates to:
  /// **'Your journal has been saved successfully.'**
  String get journalSaveSuccessMessage;

  /// Message shown when the journal body is empty
  ///
  /// In en, this message translates to:
  /// **'Journal body cannot be empty.'**
  String get journalBodyCannotBeEmpty;

  /// Message shown when the journal title is empty
  ///
  /// In en, this message translates to:
  /// **'Journal title cannot be empty.'**
  String get journalTitleCannotBeEmpty;

  /// No description provided for @deleteJournalLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete Journal'**
  String get deleteJournalLabel;

  /// No description provided for @conversationAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get conversationAskTitle;

  /// No description provided for @conversationAskDescription.
  ///
  /// In en, this message translates to:
  /// **'Share what you’re wondering about. The Priest will look to your chart for insight and guidance.'**
  String get conversationAskDescription;

  /// No description provided for @conversationAskPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask your question...'**
  String get conversationAskPlaceholder;

  /// No description provided for @conversationAskQuotaExhausted.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all your questions for today. Please come back tomorrow.'**
  String get conversationAskQuotaExhausted;

  /// No description provided for @conversationAskQuotaFreeExhausted.
  ///
  /// In en, this message translates to:
  /// **'You’ve used all your questions for The Priest today'**
  String get conversationAskQuotaFreeExhausted;

  /// No description provided for @conversationAskQuotaUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Astara Pro to talk with The Priest and receive guidance just for you.'**
  String get conversationAskQuotaUpgrade;

  /// Authoritative remaining and total daily Ask allowance below the question field
  ///
  /// In en, this message translates to:
  /// **'{remaining}/{total} questions remaining today'**
  String conversationAskQuota(int remaining, int total);

  /// No description provided for @conversationAskSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Don’t know what to ask?'**
  String get conversationAskSuggestions;

  /// No description provided for @conversationAskSendSemantics.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get conversationAskSendSemantics;

  /// No description provided for @conversationAskHistoryUnreadSemantics.
  ///
  /// In en, this message translates to:
  /// **'History, unread reply'**
  String get conversationAskHistoryUnreadSemantics;

  /// No description provided for @conversationFilmGuide.
  ///
  /// In en, this message translates to:
  /// **'Your cosmic guide'**
  String get conversationFilmGuide;

  /// No description provided for @conversationGuideTextOrMeet.
  ///
  /// In en, this message translates to:
  /// **'Should I text or meet in person today to achieve my goal?'**
  String get conversationGuideTextOrMeet;

  /// No description provided for @conversationGuideTravelOrSave.
  ///
  /// In en, this message translates to:
  /// **'Should I travel/save money in the near future?'**
  String get conversationGuideTravelOrSave;

  /// No description provided for @conversationGuideExReturn.
  ///
  /// In en, this message translates to:
  /// **'Could my ex come back?'**
  String get conversationGuideExReturn;

  /// No description provided for @conversationFilmMoreQuestions.
  ///
  /// In en, this message translates to:
  /// **'More question'**
  String get conversationFilmMoreQuestions;

  /// No description provided for @conversationHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get conversationHistoryTitle;

  /// No description provided for @conversationQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get conversationQuestionsTitle;

  /// Ask letter inbox title
  ///
  /// In en, this message translates to:
  /// **'Your Letters'**
  String get askLetterListTitle;

  /// Ask letter inbox subtitle
  ///
  /// In en, this message translates to:
  /// **'Vedic counsel inbox'**
  String get askLetterListSubtitle;

  /// Header for Ask letters created today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get askLetterListToday;

  /// Header for Ask letters created yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get askLetterListYesterday;

  /// Empty Ask letter inbox message
  ///
  /// In en, this message translates to:
  /// **'Your letters will appear here.'**
  String get askLetterListEmpty;

  /// Accessible label for the Ask letter compose action
  ///
  /// In en, this message translates to:
  /// **'Ask The Priest'**
  String get askLetterListComposeSemantics;

  /// Title shown when the conversation list has no entries
  ///
  /// In en, this message translates to:
  /// **'Your mailbox is quiet.'**
  String get conversationListEmptyTitle;

  /// Supporting copy shown when the conversation list has no entries
  ///
  /// In en, this message translates to:
  /// **'Send your first question to receive a response from The Priest.'**
  String get conversationListEmptyDescription;

  /// Primary action that opens the conversation composer
  ///
  /// In en, this message translates to:
  /// **'Start Asking'**
  String get conversationListStartAsking;

  /// No description provided for @conversationSuggestionTopicGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get conversationSuggestionTopicGeneral;

  /// No description provided for @conversationSuggestionTopicSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get conversationSuggestionTopicSelf;

  /// No description provided for @conversationSuggestionTopicLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get conversationSuggestionTopicLove;

  /// No description provided for @conversationSuggestionTopicSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get conversationSuggestionTopicSocial;

  /// No description provided for @conversationSuggestionTopicWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get conversationSuggestionTopicWork;

  /// No description provided for @conversationSuggestionGeneralUnexpectedTurns.
  ///
  /// In en, this message translates to:
  /// **'What unexpected turns might show up in my week, and how can I prepare for them?'**
  String get conversationSuggestionGeneralUnexpectedTurns;

  /// No description provided for @conversationSuggestionGeneralImportantDay.
  ///
  /// In en, this message translates to:
  /// **'I have something important on my plate today. What energy is on my side?'**
  String get conversationSuggestionGeneralImportantDay;

  /// No description provided for @conversationSuggestionGeneralPlanWeek.
  ///
  /// In en, this message translates to:
  /// **'How should I plan my week to make the most of my best days?'**
  String get conversationSuggestionGeneralPlanWeek;

  /// No description provided for @conversationSuggestionGeneralTomorrowFocus.
  ///
  /// In en, this message translates to:
  /// **'What one thing should I focus on to make tomorrow go well?'**
  String get conversationSuggestionGeneralTomorrowFocus;

  /// No description provided for @conversationSuggestionGeneralWeeklyTheme.
  ///
  /// In en, this message translates to:
  /// **'What theme is running through my week, and where should my attention go?'**
  String get conversationSuggestionGeneralWeeklyTheme;

  /// No description provided for @conversationSuggestionGeneralTurningPoints.
  ///
  /// In en, this message translates to:
  /// **'Looking at the rest of this year, where are my turning points?'**
  String get conversationSuggestionGeneralTurningPoints;

  /// No description provided for @conversationSuggestionGeneralMajorChoice.
  ///
  /// In en, this message translates to:
  /// **'I\'m weighing a major life choice. When will I have the clearest head for it?'**
  String get conversationSuggestionGeneralMajorChoice;

  /// No description provided for @conversationSuggestionGeneralGetaway.
  ///
  /// In en, this message translates to:
  /// **'I\'m craving a getaway. Which part of the year is best for a trip?'**
  String get conversationSuggestionGeneralGetaway;

  /// No description provided for @conversationSuggestionGeneralNewCity.
  ///
  /// In en, this message translates to:
  /// **'I\'m thinking about starting fresh in a new city. Is my timing right?'**
  String get conversationSuggestionGeneralNewCity;

  /// No description provided for @conversationSuggestionGeneralOwnHome.
  ///
  /// In en, this message translates to:
  /// **'What should I consider before putting down roots in a home of my own?'**
  String get conversationSuggestionGeneralOwnHome;

  /// No description provided for @conversationSuggestionGeneralBigPurchase.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been eyeing a big purchase. Should I go ahead or hold off for now?'**
  String get conversationSuggestionGeneralBigPurchase;

  /// No description provided for @conversationSuggestionGeneralRefreshLook.
  ///
  /// In en, this message translates to:
  /// **'I want to refresh my look. Is this a good moment for a change?'**
  String get conversationSuggestionGeneralRefreshLook;

  /// No description provided for @conversationSuggestionGeneralGrowthChapter.
  ///
  /// In en, this message translates to:
  /// **'Which chapter of my life holds the most growth and reward?'**
  String get conversationSuggestionGeneralGrowthChapter;

  /// No description provided for @conversationSuggestionGeneralRepeatingPattern.
  ///
  /// In en, this message translates to:
  /// **'I keep running into the same situation. What pattern am I meant to break?'**
  String get conversationSuggestionGeneralRepeatingPattern;

  /// No description provided for @conversationSuggestionGeneralRoughPatch.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been in a rough patch. What will help me turn the corner?'**
  String get conversationSuggestionGeneralRoughPatch;

  /// No description provided for @conversationSuggestionGeneralAnchor.
  ///
  /// In en, this message translates to:
  /// **'So much in my life is shifting right now. What can anchor me?'**
  String get conversationSuggestionGeneralAnchor;

  /// No description provided for @conversationSuggestionGeneralGoodSeason.
  ///
  /// In en, this message translates to:
  /// **'Things are going well for me. How do I protect this good season?'**
  String get conversationSuggestionGeneralGoodSeason;

  /// No description provided for @conversationSuggestionGeneralDream.
  ///
  /// In en, this message translates to:
  /// **'A dream from last night is still on my mind. What message could it hold?'**
  String get conversationSuggestionGeneralDream;

  /// No description provided for @conversationSuggestionGeneralRituals.
  ///
  /// In en, this message translates to:
  /// **'What small rituals or lucky symbols could lift my energy this week?'**
  String get conversationSuggestionGeneralRituals;

  /// No description provided for @conversationSuggestionGeneralYearLesson.
  ///
  /// In en, this message translates to:
  /// **'What is this year asking me to learn?'**
  String get conversationSuggestionGeneralYearLesson;

  /// No description provided for @conversationSuggestionSelfTrueSelf.
  ///
  /// In en, this message translates to:
  /// **'Who am I at my core, beneath the roles I play every day?'**
  String get conversationSuggestionSelfTrueSelf;

  /// No description provided for @conversationSuggestionSelfNaturalGifts.
  ///
  /// In en, this message translates to:
  /// **'Which of my natural gifts am I underusing, and what habits hold me back?'**
  String get conversationSuggestionSelfNaturalGifts;

  /// No description provided for @conversationSuggestionSelfSelfTrust.
  ///
  /// In en, this message translates to:
  /// **'What would help me trust myself more and stand firm in who I am?'**
  String get conversationSuggestionSelfSelfTrust;

  /// No description provided for @conversationSuggestionSelfSelfAcceptance.
  ///
  /// In en, this message translates to:
  /// **'There are parts of me I struggle to like. How can I make peace with them?'**
  String get conversationSuggestionSelfSelfAcceptance;

  /// No description provided for @conversationSuggestionSelfNextGrowth.
  ///
  /// In en, this message translates to:
  /// **'Which area of my life is ready for me to grow next?'**
  String get conversationSuggestionSelfNextGrowth;

  /// No description provided for @conversationSuggestionSelfJoy.
  ///
  /// In en, this message translates to:
  /// **'What truly brings me joy, and how can I make more room for it?'**
  String get conversationSuggestionSelfJoy;

  /// No description provided for @conversationSuggestionSelfOverthinking.
  ///
  /// In en, this message translates to:
  /// **'I tend to overthink my choices. How can I decide with more ease?'**
  String get conversationSuggestionSelfOverthinking;

  /// No description provided for @conversationSuggestionSelfIntuition.
  ///
  /// In en, this message translates to:
  /// **'How can I tell the difference between my intuition and my fears?'**
  String get conversationSuggestionSelfIntuition;

  /// No description provided for @conversationSuggestionSelfQuietPractice.
  ///
  /// In en, this message translates to:
  /// **'What kind of quiet practice would calm my mind the most?'**
  String get conversationSuggestionSelfQuietPractice;

  /// No description provided for @conversationSuggestionSelfCenteredTime.
  ///
  /// In en, this message translates to:
  /// **'When during the day do I naturally feel most centered?'**
  String get conversationSuggestionSelfCenteredTime;

  /// No description provided for @conversationSuggestionSelfSteadyMood.
  ///
  /// In en, this message translates to:
  /// **'My mood swings from high to low. What can keep me steady day to day?'**
  String get conversationSuggestionSelfSteadyMood;

  /// No description provided for @conversationSuggestionSelfMotivation.
  ///
  /// In en, this message translates to:
  /// **'My energy for getting things done has dipped. What can reignite my drive?'**
  String get conversationSuggestionSelfMotivation;

  /// No description provided for @conversationSuggestionSelfLighterLoad.
  ///
  /// In en, this message translates to:
  /// **'I feel weighed down by everything I have to handle. How can I lighten the load?'**
  String get conversationSuggestionSelfLighterLoad;

  /// No description provided for @conversationSuggestionSelfDirection.
  ///
  /// In en, this message translates to:
  /// **'I\'ve lost my sense of direction lately. What small step could help me find it again?'**
  String get conversationSuggestionSelfDirection;

  /// No description provided for @conversationSuggestionSelfUnwind.
  ///
  /// In en, this message translates to:
  /// **'What\'s the healthiest way for me to unwind after a tense day?'**
  String get conversationSuggestionSelfUnwind;

  /// No description provided for @conversationSuggestionSelfDailyRoutine.
  ///
  /// In en, this message translates to:
  /// **'What daily routine would help me feel my best?'**
  String get conversationSuggestionSelfDailyRoutine;

  /// No description provided for @conversationSuggestionSelfMoneyRelationship.
  ///
  /// In en, this message translates to:
  /// **'What is my relationship with money really about, deep down?'**
  String get conversationSuggestionSelfMoneyRelationship;

  /// No description provided for @conversationSuggestionSelfEmotionalNeeds.
  ///
  /// In en, this message translates to:
  /// **'What does my birth chart say about my emotional needs?'**
  String get conversationSuggestionSelfEmotionalNeeds;

  /// No description provided for @conversationSuggestionSelfSelfKindness.
  ///
  /// In en, this message translates to:
  /// **'How can I be kinder to myself when I make mistakes?'**
  String get conversationSuggestionSelfSelfKindness;

  /// No description provided for @conversationSuggestionSelfSelfCare.
  ///
  /// In en, this message translates to:
  /// **'Which self-care habits match my chart best?'**
  String get conversationSuggestionSelfSelfCare;

  /// No description provided for @conversationSuggestionLoveDeepLove.
  ///
  /// In en, this message translates to:
  /// **'What season of my life is most open to finding deep love?'**
  String get conversationSuggestionLoveDeepLove;

  /// No description provided for @conversationSuggestionLoveComingLove.
  ///
  /// In en, this message translates to:
  /// **'Is love on its way to me in the coming months?'**
  String get conversationSuggestionLoveComingLove;

  /// No description provided for @conversationSuggestionLoveYearAhead.
  ///
  /// In en, this message translates to:
  /// **'What\'s in store for my heart over the next twelve months?'**
  String get conversationSuggestionLoveYearAhead;

  /// No description provided for @conversationSuggestionLoveRightPerson.
  ///
  /// In en, this message translates to:
  /// **'What might be keeping me from finding the right person?'**
  String get conversationSuggestionLoveRightPerson;

  /// No description provided for @conversationSuggestionLoveUnnoticedFeelings.
  ///
  /// In en, this message translates to:
  /// **'Could someone around me have feelings I haven\'t noticed?'**
  String get conversationSuggestionLoveUnnoticedFeelings;

  /// No description provided for @conversationSuggestionLoveNewConnection.
  ///
  /// In en, this message translates to:
  /// **'I just met someone who caught my attention. Is this worth exploring?'**
  String get conversationSuggestionLoveNewConnection;

  /// No description provided for @conversationSuggestionLoveFuturePartner.
  ///
  /// In en, this message translates to:
  /// **'Could my future partner already be part of my circle?'**
  String get conversationSuggestionLoveFuturePartner;

  /// No description provided for @conversationSuggestionLoveOpenUp.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been holding back my feelings for someone. How should I open up?'**
  String get conversationSuggestionLoveOpenUp;

  /// No description provided for @conversationSuggestionLoveDate.
  ///
  /// In en, this message translates to:
  /// **'What kind of date would help me make a real connection?'**
  String get conversationSuggestionLoveDate;

  /// No description provided for @conversationSuggestionLovePartnerQualities.
  ///
  /// In en, this message translates to:
  /// **'What qualities should I look for in a life partner?'**
  String get conversationSuggestionLovePartnerQualities;

  /// No description provided for @conversationSuggestionLoveCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Where do my partner and I naturally click, and where do we clash?'**
  String get conversationSuggestionLoveCompatibility;

  /// No description provided for @conversationSuggestionLoveGrowCloser.
  ///
  /// In en, this message translates to:
  /// **'How can we grow closer and build something deeper together?'**
  String get conversationSuggestionLoveGrowCloser;

  /// No description provided for @conversationSuggestionLoveHarmfulHabits.
  ///
  /// In en, this message translates to:
  /// **'What habits could quietly hurt my relationship?'**
  String get conversationSuggestionLoveHarmfulHabits;

  /// No description provided for @conversationSuggestionLoveSharedFuture.
  ///
  /// In en, this message translates to:
  /// **'Do my partner and I share the kind of future we both want?'**
  String get conversationSuggestionLoveSharedFuture;

  /// No description provided for @conversationSuggestionLoveReconnect.
  ///
  /// In en, this message translates to:
  /// **'Things feel different between us lately. How can I reconnect with my partner?'**
  String get conversationSuggestionLoveReconnect;

  /// No description provided for @conversationSuggestionLovePushPull.
  ///
  /// In en, this message translates to:
  /// **'Our closeness seems to come and go. What\'s behind this push and pull?'**
  String get conversationSuggestionLovePushPull;

  /// No description provided for @conversationSuggestionLoveSharedHome.
  ///
  /// In en, this message translates to:
  /// **'Are we ready to share a home together?'**
  String get conversationSuggestionLoveSharedHome;

  /// No description provided for @conversationSuggestionLoveMarriage.
  ///
  /// In en, this message translates to:
  /// **'When might marriage become part of my path?'**
  String get conversationSuggestionLoveMarriage;

  /// No description provided for @conversationSuggestionLovePastRelationship.
  ///
  /// In en, this message translates to:
  /// **'What can my last relationship teach me about what I need in love?'**
  String get conversationSuggestionLovePastRelationship;

  /// No description provided for @conversationSuggestionLoveBreakupHealing.
  ///
  /// In en, this message translates to:
  /// **'My heart is still hurting from a breakup. What will help me heal?'**
  String get conversationSuggestionLoveBreakupHealing;

  /// No description provided for @conversationSuggestionSocialSupportiveRelationships.
  ///
  /// In en, this message translates to:
  /// **'Which relationships in my life lift me up, and which ones wear me down?'**
  String get conversationSuggestionSocialSupportiveRelationships;

  /// No description provided for @conversationSuggestionSocialExpectations.
  ///
  /// In en, this message translates to:
  /// **'I often feel let down by others. Are my expectations realistic?'**
  String get conversationSuggestionSocialExpectations;

  /// No description provided for @conversationSuggestionSocialFirstImpression.
  ///
  /// In en, this message translates to:
  /// **'How do others see me when they first meet me?'**
  String get conversationSuggestionSocialFirstImpression;

  /// No description provided for @conversationSuggestionSocialGathering.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been invited to a gathering. Will it be worth showing up?'**
  String get conversationSuggestionSocialGathering;

  /// No description provided for @conversationSuggestionSocialFriendMoney.
  ///
  /// In en, this message translates to:
  /// **'How can I handle money matters with friends without hurting the friendship?'**
  String get conversationSuggestionSocialFriendMoney;

  /// No description provided for @conversationSuggestionSocialAskSupport.
  ///
  /// In en, this message translates to:
  /// **'I need support but find it hard to ask. How should I reach out?'**
  String get conversationSuggestionSocialAskSupport;

  /// No description provided for @conversationSuggestionSocialFamilyExpectations.
  ///
  /// In en, this message translates to:
  /// **'My family has plans for me that don\'t fit who I am. How can I share my own path with them?'**
  String get conversationSuggestionSocialFamilyExpectations;

  /// No description provided for @conversationSuggestionSocialNewFriends.
  ///
  /// In en, this message translates to:
  /// **'How can I make new friends more easily?'**
  String get conversationSuggestionSocialNewFriends;

  /// No description provided for @conversationSuggestionSocialCompatibleFriends.
  ///
  /// In en, this message translates to:
  /// **'What kind of people am I most compatible with as friends?'**
  String get conversationSuggestionSocialCompatibleFriends;

  /// No description provided for @conversationSuggestionSocialBetterFriend.
  ///
  /// In en, this message translates to:
  /// **'How can I be a better friend to the people I care about?'**
  String get conversationSuggestionSocialBetterFriend;

  /// No description provided for @conversationSuggestionSocialMakeAmends.
  ///
  /// In en, this message translates to:
  /// **'A close friend and I had a falling out. How can we make things right?'**
  String get conversationSuggestionSocialMakeAmends;

  /// No description provided for @conversationSuggestionSocialFamilyRelationship.
  ///
  /// In en, this message translates to:
  /// **'How can I improve my relationship with my family?'**
  String get conversationSuggestionSocialFamilyRelationship;

  /// No description provided for @conversationSuggestionSocialRelatives.
  ///
  /// In en, this message translates to:
  /// **'How should I handle tension with relatives or in-laws?'**
  String get conversationSuggestionSocialRelatives;

  /// No description provided for @conversationSuggestionSocialBoundaries.
  ///
  /// In en, this message translates to:
  /// **'How can I set boundaries without hurting the people I love?'**
  String get conversationSuggestionSocialBoundaries;

  /// No description provided for @conversationSuggestionSocialLoneliness.
  ///
  /// In en, this message translates to:
  /// **'Why do I sometimes feel lonely even when I\'m surrounded by people?'**
  String get conversationSuggestionSocialLoneliness;

  /// No description provided for @conversationSuggestionSocialExpression.
  ///
  /// In en, this message translates to:
  /// **'How can I express my thoughts and feelings more clearly to others?'**
  String get conversationSuggestionSocialExpression;

  /// No description provided for @conversationSuggestionSocialGentleRejection.
  ///
  /// In en, this message translates to:
  /// **'Someone keeps showing interest in me, but I don\'t feel the same. How can I let them down gently?'**
  String get conversationSuggestionSocialGentleRejection;

  /// No description provided for @conversationSuggestionSocialCommunity.
  ///
  /// In en, this message translates to:
  /// **'Is now a good time to join a new community, club, or group?'**
  String get conversationSuggestionSocialCommunity;

  /// No description provided for @conversationSuggestionSocialReunion.
  ///
  /// In en, this message translates to:
  /// **'When is a good time to plan a family gathering or reunion with old friends?'**
  String get conversationSuggestionSocialReunion;

  /// No description provided for @conversationSuggestionSocialGiveBack.
  ///
  /// In en, this message translates to:
  /// **'How can I give back to the people and community around me?'**
  String get conversationSuggestionSocialGiveBack;

  /// No description provided for @conversationSuggestionWorkCareerGrowth.
  ///
  /// In en, this message translates to:
  /// **'What can I do this year to move up in my career?'**
  String get conversationSuggestionWorkCareerGrowth;

  /// No description provided for @conversationSuggestionWorkRaise.
  ///
  /// In en, this message translates to:
  /// **'Is this a good time to ask for a raise?'**
  String get conversationSuggestionWorkRaise;

  /// No description provided for @conversationSuggestionWorkMeaningfulWork.
  ///
  /// In en, this message translates to:
  /// **'My current role doesn\'t excite me anymore. What kind of work would feel meaningful?'**
  String get conversationSuggestionWorkMeaningfulWork;

  /// No description provided for @conversationSuggestionWorkStayOrLeave.
  ///
  /// In en, this message translates to:
  /// **'I\'m torn between staying and leaving my job. What should I weigh?'**
  String get conversationSuggestionWorkStayOrLeave;

  /// No description provided for @conversationSuggestionWorkJobSearch.
  ///
  /// In en, this message translates to:
  /// **'How can I make my next job search go smoothly?'**
  String get conversationSuggestionWorkJobSearch;

  /// No description provided for @conversationSuggestionWorkBossRelationship.
  ///
  /// In en, this message translates to:
  /// **'How can I build a better working relationship with my boss?'**
  String get conversationSuggestionWorkBossRelationship;

  /// No description provided for @conversationSuggestionWorkBiggerRole.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been offered a bigger role but worry about how my team will react. How should I approach it?'**
  String get conversationSuggestionWorkBiggerRole;

  /// No description provided for @conversationSuggestionWorkLeadership.
  ///
  /// In en, this message translates to:
  /// **'What kind of leader am I naturally, and how can I bring out the best in my team?'**
  String get conversationSuggestionWorkLeadership;

  /// No description provided for @conversationSuggestionWorkHeardIdeas.
  ///
  /// In en, this message translates to:
  /// **'How can I get my ideas heard at work?'**
  String get conversationSuggestionWorkHeardIdeas;

  /// No description provided for @conversationSuggestionWorkCareerDirection.
  ///
  /// In en, this message translates to:
  /// **'What\'s the overall direction of my career this year?'**
  String get conversationSuggestionWorkCareerDirection;

  /// No description provided for @conversationSuggestionWorkNaturalTalents.
  ///
  /// In en, this message translates to:
  /// **'What kind of work fits my natural talents?'**
  String get conversationSuggestionWorkNaturalTalents;

  /// No description provided for @conversationSuggestionWorkOwnBoss.
  ///
  /// In en, this message translates to:
  /// **'Do I have what it takes to be my own boss?'**
  String get conversationSuggestionWorkOwnBoss;

  /// No description provided for @conversationSuggestionWorkBusinessLaunch.
  ///
  /// In en, this message translates to:
  /// **'I have a business idea. Is the timing right to launch it?'**
  String get conversationSuggestionWorkBusinessLaunch;

  /// No description provided for @conversationSuggestionWorkBusinessPartner.
  ///
  /// In en, this message translates to:
  /// **'What should I think through before going into business with someone I know?'**
  String get conversationSuggestionWorkBusinessPartner;

  /// No description provided for @conversationSuggestionWorkBusinessRecovery.
  ///
  /// In en, this message translates to:
  /// **'My business is going through a slow period. What can help it bounce back?'**
  String get conversationSuggestionWorkBusinessRecovery;

  /// No description provided for @conversationSuggestionWorkBackToSchool.
  ///
  /// In en, this message translates to:
  /// **'Would going back to school give my career the boost I\'m looking for?'**
  String get conversationSuggestionWorkBackToSchool;

  /// No description provided for @conversationSuggestionWorkStudyStyle.
  ///
  /// In en, this message translates to:
  /// **'How can I study in a way that suits how my mind works?'**
  String get conversationSuggestionWorkStudyStyle;

  /// No description provided for @conversationSuggestionWorkExam.
  ///
  /// In en, this message translates to:
  /// **'A big test is coming up. How can I stay calm and do my best?'**
  String get conversationSuggestionWorkExam;

  /// No description provided for @conversationSuggestionWorkFinancialSecurity.
  ///
  /// In en, this message translates to:
  /// **'What steps would help me feel more secure with money?'**
  String get conversationSuggestionWorkFinancialSecurity;

  /// No description provided for @conversationSuggestionWorkGrowSavings.
  ///
  /// In en, this message translates to:
  /// **'I\'ve put some money aside. How should I approach growing it?'**
  String get conversationSuggestionWorkGrowSavings;

  /// Supporting copy shown in the empty conversation composer
  ///
  /// In en, this message translates to:
  /// **'Share what\'s on your mind. The Priest will use your chart to offer context and guidance.'**
  String get conversationComposeDescription;

  /// Placeholder for the conversation composer question field
  ///
  /// In en, this message translates to:
  /// **'Enter your question...'**
  String get conversationComposePlaceholder;

  /// Header above the question field when the question will quote a passage selected in a Home transit's reading
  ///
  /// In en, this message translates to:
  /// **'Asking The Priest'**
  String get conversationComposeQuoteLabel;

  /// Accessibility label of the × that drops the quoted passage above the question field
  ///
  /// In en, this message translates to:
  /// **'Remove quote'**
  String get conversationComposeQuoteDismiss;

  /// Accessibility label of the passage a question quotes from a Home transit's reading; tapping it shows the whole passage
  ///
  /// In en, this message translates to:
  /// **'Quoted: {quote}'**
  String conversationDetailQuoteSemantics(String quote);

  /// Title shown when the conversation list cannot load and has no cached data
  ///
  /// In en, this message translates to:
  /// **'Unable to load conversations.'**
  String get conversationListErrorTitle;

  /// Supporting copy shown when the conversation list cannot load and has no cached data
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get conversationListErrorDescription;

  /// Retry action for a failed conversation-list load
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get conversationListRetry;

  /// Feedback when a conversation message cannot use a current or cached device location
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t determine your current location. Turn on location access and try again.'**
  String get conversationComposeLocationUnavailable;

  /// Sender label for the authenticated user's Conversation message
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get conversationDetailYourLabel;

  /// Sender label for an assistant Conversation message
  ///
  /// In en, this message translates to:
  /// **'The Priest'**
  String get conversationDetailPriestLabel;

  /// Sender label for an assistant Conversation message that is still queued or generating
  ///
  /// In en, this message translates to:
  /// **'The Priest is reading'**
  String get conversationDetailPriestReadingLabel;

  /// Status label shown beside the animated dots before an assistant answer has produced any text
  ///
  /// In en, this message translates to:
  /// **'Reviewing your chart for context and guidance'**
  String get conversationDetailChartGuidanceLabel;

  /// General conversation waiting copy; rotated locally, not a server progress report.
  ///
  /// In en, this message translates to:
  /// **'Taking a closer look at what you\'ve shared'**
  String get conversationWaitingReviewingShared;

  /// No description provided for @conversationWaitingUnderstandingInterest.
  ///
  /// In en, this message translates to:
  /// **'Exploring what matters to you'**
  String get conversationWaitingUnderstandingInterest;

  /// No description provided for @conversationWaitingConnectingInformation.
  ///
  /// In en, this message translates to:
  /// **'Connecting the information you\'ve provided'**
  String get conversationWaitingConnectingInformation;

  /// No description provided for @conversationWaitingConsideringPerspectives.
  ///
  /// In en, this message translates to:
  /// **'Considering different perspectives on your question'**
  String get conversationWaitingConsideringPerspectives;

  /// No description provided for @conversationWaitingGatheringHighlights.
  ///
  /// In en, this message translates to:
  /// **'Bringing together the key points'**
  String get conversationWaitingGatheringHighlights;

  /// No description provided for @conversationWaitingPreparingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Preparing a response for you'**
  String get conversationWaitingPreparingAnswer;

  /// Waiting copy for the chart-backed conversation flow; rotated locally, not a server progress report.
  ///
  /// In en, this message translates to:
  /// **'Reading your birth chart'**
  String get conversationWaitingReadingChart;

  /// No description provided for @conversationWaitingQuestionInChart.
  ///
  /// In en, this message translates to:
  /// **'Looking at your question in the context of your chart'**
  String get conversationWaitingQuestionInChart;

  /// No description provided for @conversationWaitingConnectingChartElements.
  ///
  /// In en, this message translates to:
  /// **'Connecting the elements in your birth chart'**
  String get conversationWaitingConnectingChartElements;

  /// No description provided for @conversationWaitingFindingChartConnections.
  ///
  /// In en, this message translates to:
  /// **'Finding relevant connections in your chart'**
  String get conversationWaitingFindingChartConnections;

  /// No description provided for @conversationWaitingExploringChartThemes.
  ///
  /// In en, this message translates to:
  /// **'Exploring the prominent themes in your birth chart'**
  String get conversationWaitingExploringChartThemes;

  /// No description provided for @conversationWaitingChartAndInterest.
  ///
  /// In en, this message translates to:
  /// **'Connecting your chart with what matters to you'**
  String get conversationWaitingChartAndInterest;

  /// No description provided for @conversationWaitingChartPerspectives.
  ///
  /// In en, this message translates to:
  /// **'Finding more perspectives in your birth chart'**
  String get conversationWaitingChartPerspectives;

  /// No description provided for @conversationWaitingChartConsiderations.
  ///
  /// In en, this message translates to:
  /// **'Exploring your chart for things you might consider'**
  String get conversationWaitingChartConsiderations;

  /// Answer-oriented waiting copy; does not promise a completion time.
  ///
  /// In en, this message translates to:
  /// **'Drawing out what may be useful to you'**
  String get conversationWaitingDistillingUseful;

  /// No description provided for @conversationWaitingConnectingContext.
  ///
  /// In en, this message translates to:
  /// **'Connecting perspectives with your situation'**
  String get conversationWaitingConnectingContext;

  /// No description provided for @conversationWaitingClearExplanation.
  ///
  /// In en, this message translates to:
  /// **'Finding a clear and approachable way to explain'**
  String get conversationWaitingClearExplanation;

  /// No description provided for @conversationWaitingSummarizingGuidance.
  ///
  /// In en, this message translates to:
  /// **'Bringing together perspectives and suggestions for you'**
  String get conversationWaitingSummarizingGuidance;

  /// No description provided for @conversationWaitingConsideringSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Considering suggestions that fit what you\'ve shared'**
  String get conversationWaitingConsideringSuggestions;

  /// No description provided for @conversationWaitingOrganizingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Organizing the key points for your answer'**
  String get conversationWaitingOrganizingAnswer;

  /// Footer shown below an assistant response that ended before completion
  ///
  /// In en, this message translates to:
  /// **'Incomplete response'**
  String get conversationDetailIncomplete;

  /// Explains that the assistant never answered the user message above it
  ///
  /// In en, this message translates to:
  /// **'The answer couldn\'t be generated.'**
  String get conversationDetailGenerationFailed;

  /// Button that re-runs the failed generation for the user message above it
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get conversationDetailRetryGeneration;

  /// Non-blocking status while a Conversation SSE connection is retried
  ///
  /// In en, this message translates to:
  /// **'Trying to reconnect...'**
  String get conversationDetailReconnecting;

  /// Non-blocking status when a cached Conversation cannot be refreshed
  ///
  /// In en, this message translates to:
  /// **'You\'re viewing saved messages. Reconnect to load the latest response.'**
  String get conversationDetailOffline;

  /// Accessibility label for the older Conversation page loader
  ///
  /// In en, this message translates to:
  /// **'Loading older messages'**
  String get conversationDetailLoadingOlder;

  /// Retry action for an older Conversation page failure
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get conversationDetailRetryOlder;

  /// Action that returns the Conversation transcript to its newest message
  ///
  /// In en, this message translates to:
  /// **'Jump to latest'**
  String get conversationDetailJumpToLatest;

  /// Title shown when a Conversation has no cached content and cannot load
  ///
  /// In en, this message translates to:
  /// **'Unable to load this conversation.'**
  String get conversationDetailLoadErrorTitle;

  /// Supporting copy shown when a Conversation has no cached content and cannot load
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get conversationDetailLoadErrorDescription;

  /// Retry action for an initial Conversation load failure
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get conversationDetailRetry;

  /// Combined accessibility label for one Conversation message
  ///
  /// In en, this message translates to:
  /// **'{sender}, {time}: {content}'**
  String conversationDetailMessageSemantics(
    String sender,
    String time,
    String content,
  );

  /// Accessibility label for an accepted Conversation message awaiting server metadata
  ///
  /// In en, this message translates to:
  /// **'{sender}: {content}'**
  String conversationDetailAcceptedMessageSemantics(
    String sender,
    String content,
  );

  /// Title for the astrology system selection section in settings
  ///
  /// In en, this message translates to:
  /// **'Astrology System'**
  String get settingsAstrologySystemTitle;

  /// Title for the notification permission setting in profile preferences
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsNotificationsStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get settingsNotificationsStatusChecking;

  /// No description provided for @settingsNotificationsStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get settingsNotificationsStatusEnabled;

  /// No description provided for @settingsNotificationsStatusProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get settingsNotificationsStatusProvisional;

  /// No description provided for @settingsNotificationsStatusNotDetermined.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNotificationsStatusNotDetermined;

  /// No description provided for @settingsNotificationsStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsNotificationsStatusDisabled;

  /// No description provided for @settingsNotificationsStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get settingsNotificationsStatusUnavailable;

  /// No description provided for @westernDescription.
  ///
  /// In en, this message translates to:
  /// **'Sidereal Astrology modernized through a Western lens. Focusing on individual personality, emotional depth, relationships, and planetary interactions'**
  String get westernDescription;

  /// No description provided for @westernSystemName.
  ///
  /// In en, this message translates to:
  /// **'Sidereal Astrology'**
  String get westernSystemName;

  /// No description provided for @vedicDescription.
  ///
  /// In en, this message translates to:
  /// **'Vedic astrology (Jyotish) focused on Nakshatras, Dashas, life cycles, and the timing of significant themes'**
  String get vedicDescription;

  /// No description provided for @settingsReadingVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading Voice'**
  String get settingsReadingVoiceTitle;

  /// No description provided for @settingsReadingVoicePoeticStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Poetic Storyteller'**
  String get settingsReadingVoicePoeticStoryteller;

  /// Description for selecting the archetype that guides the user's cosmic interpretation
  ///
  /// In en, this message translates to:
  /// **'Select the archetype that guides your cosmic interpretation'**
  String get onboardingReadingVoiceArchetypeDescription;

  /// No description provided for @settingsReadingDepthTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading Depth'**
  String get settingsReadingDepthTitle;

  /// No description provided for @settingsReadingDepthBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get settingsReadingDepthBalanced;

  /// Description for selecting the spiritual detail level of the Life Map generation
  ///
  /// In en, this message translates to:
  /// **'Decide the spiritual detail level of your Life Map generation'**
  String get onboardingLifeMapDetailLevelDescription;

  /// No description provided for @settingsJournalSecurityPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal Security PIN'**
  String get settingsJournalSecurityPinTitle;

  /// No description provided for @settingsJournalSecurityPinCreate.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get settingsJournalSecurityPinCreate;

  /// No description provided for @settingsJournalSecurityPinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get settingsJournalSecurityPinChange;

  /// No description provided for @settingsSubscriptionWalletSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'SUBSCRIPTION & WALLET'**
  String get settingsSubscriptionWalletSectionTitle;

  /// No description provided for @settingsCurrentSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Subscription'**
  String get settingsCurrentSubscriptionTitle;

  /// No description provided for @settingsCurrentSubscriptionFreeActive.
  ///
  /// In en, this message translates to:
  /// **'Free (Active)'**
  String get settingsCurrentSubscriptionFreeActive;

  /// No description provided for @settingsCurrentSubscriptionProActive.
  ///
  /// In en, this message translates to:
  /// **'PRO (Active)'**
  String get settingsCurrentSubscriptionProActive;

  /// No description provided for @settingsRestorePurchasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get settingsRestorePurchasesTitle;

  /// No description provided for @settingsLegalsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'LEGAL'**
  String get settingsLegalsSectionTitle;

  /// No description provided for @settingsTermsAndConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get settingsTermsAndConditionsTitle;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get settingsLogoutTitle;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageOptionEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageOptionEnglish;

  /// No description provided for @settingsLanguageOptionVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get settingsLanguageOptionVietnamese;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again.'**
  String get somethingWentWrong;

  /// No description provided for @updateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully.'**
  String get updateSuccess;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave for now?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in anytime. Your journal, readings, and journey will remain safe.'**
  String get logoutConfirmDescription;

  /// No description provided for @logoutConfirmStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get logoutConfirmStay;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Your Account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deactivated now and permanently deleted after 30 days. Sign in before then and confirm reactivation to cancel deletion. After 30 days, you will lose:'**
  String get deleteAccountConfirmDescription;

  /// No description provided for @deleteAccountJournalData.
  ///
  /// In en, this message translates to:
  /// **'All custom journal logs & notes'**
  String get deleteAccountJournalData;

  /// No description provided for @deleteAccountAskHistory.
  ///
  /// In en, this message translates to:
  /// **'Complete Astrological Ask history'**
  String get deleteAccountAskHistory;

  /// No description provided for @deleteAccountSubscriptionData.
  ///
  /// In en, this message translates to:
  /// **'Subscription data'**
  String get deleteAccountSubscriptionData;

  /// No description provided for @deleteAccountPermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Account in 30 Days'**
  String get deleteAccountPermanently;

  /// No description provided for @reactivateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate your account?'**
  String get reactivateAccountTitle;

  /// No description provided for @reactivateAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account is scheduled for deletion. Continuing will reactivate it, cancel the deletion request, and stop the 30-day countdown. Your journal and readings will remain available.'**
  String get reactivateAccountDescription;

  /// No description provided for @reactivateAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reactivate and sign in'**
  String get reactivateAccountConfirm;

  /// No description provided for @reactivateAccountCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep deletion scheduled'**
  String get reactivateAccountCancel;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account is deactivated and scheduled for deletion in 30 days.'**
  String get deleteAccountSuccess;

  /// No description provided for @logoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'You have been successfully logged out.'**
  String get logoutSuccess;

  /// No description provided for @conversationLocationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location to ask The Priest'**
  String get conversationLocationPermissionTitle;

  /// No description provided for @conversationLocationPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Your location helps The Priest give guidance for where you are. Your question and its description are saved here and will not be sent until you allow location access.'**
  String get conversationLocationPermissionDescription;

  /// No description provided for @conversationLocationPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get conversationLocationPermissionAction;

  /// No description provided for @conversationLocationSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Location access is turned off for Astara. Enable it in Settings, then return to continue. Your question and its description will stay here until access is granted.'**
  String get conversationLocationSettingsDescription;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Before we begin'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'We may occasionally ask for your location to make your readings more accurate. We will never share or sell your location to any third party.'**
  String get onboardingLocationDescription;

  /// No description provided for @onboardingLocationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get onboardingLocationAllow;

  /// No description provided for @onboardingLocationSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingLocationSkip;

  /// No description provided for @locationPermissionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location access'**
  String get locationPermissionSettingsTitle;

  /// No description provided for @locationPermissionSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Astara. Turn it on in Settings so your readings reflect where you are.'**
  String get locationPermissionSettingsDescription;

  /// No description provided for @locationPermissionSettingsOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get locationPermissionSettingsOpenAction;

  /// No description provided for @locationPermissionSettingsDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get locationPermissionSettingsDismiss;

  /// No description provided for @notificationPermissionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notificationPermissionSettingsTitle;

  /// No description provided for @notificationPermissionSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Astara. Turn them on in Settings to stay up to date.'**
  String get notificationPermissionSettingsDescription;

  /// No description provided for @notificationPermissionSettingsOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get notificationPermissionSettingsOpenAction;

  /// Top-bar title on every Flow E screen (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Birth Time Rectification'**
  String get rectificationScreenTitle;

  /// E1 intro screen, first paragraph
  ///
  /// In en, this message translates to:
  /// **'An accurate birth time helps improve the precision of your birth chart and Life Map.'**
  String get rectificationIntroParagraph1;

  /// E1 intro screen, second paragraph
  ///
  /// In en, this message translates to:
  /// **'Our AI compares important past life events to estimate the birth time that best fits the available information.'**
  String get rectificationIntroParagraph2;

  /// E1 intro screen promo box (REQ-RECT-01, first-session-free)
  ///
  /// In en, this message translates to:
  /// **'Your first rectification is completely free.'**
  String get rectificationIntroPromoFirstFree;

  /// E1 intro screen primary CTA (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get rectificationIntroStartButton;

  /// E2/E3 screening screen eyebrow (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'STEP 1/2: SCREENING'**
  String get rectificationScreeningStepLabel;

  /// E2/E3 screening screen heading (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Do you know your birth time?'**
  String get rectificationScreeningTitle;

  /// E2/E3 screening screen sub-heading
  ///
  /// In en, this message translates to:
  /// **'This information helps AI determine the right analysis direction.'**
  String get rectificationScreeningSubtitle;

  /// Screening section label above the From/To birth-time range fields
  ///
  /// In en, this message translates to:
  /// **'Only know a time range'**
  String get rectificationScreeningRangeTitle;

  /// Label of the range-start time field
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rectificationScreeningRangeFromLabel;

  /// Label of the range-end time field
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rectificationScreeningRangeToLabel;

  /// Inline error under the range fields when the window is empty or exceeds 4 hours
  ///
  /// In en, this message translates to:
  /// **'The range must be longer than 0 and at most 4 hours.'**
  String get rectificationScreeningRangeError;

  /// Expandable free-text note trigger, collapsed state (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get rectificationScreeningNoteAdd;

  /// Expandable free-text note trigger, expanded state (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Hide note'**
  String get rectificationScreeningNoteHide;

  /// Placeholder text for the screening note textarea (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'E.g., my mom said I was born around lunchtime, approximately 11 a.m. to 1 p.m.'**
  String get rectificationScreeningNotePlaceholder;

  /// E2/E3 screening screen primary CTA (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get rectificationScreeningContinueButton;

  /// No description provided for @rectificationQaStepLabel.
  ///
  /// In en, this message translates to:
  /// **'STEP 2/2: INFORMATION'**
  String get rectificationQaStepLabel;

  /// First user bubble on the Q&A screen, recapping the declared birth-time range in 24-hour HH:MM
  ///
  /// In en, this message translates to:
  /// **'{caseLabel} · {start} – {end}'**
  String rectificationQaScreeningSummaryRange(
    String caseLabel,
    String start,
    String end,
  );

  /// Q&A assistant persona name (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'The Priest'**
  String get rectificationQaPriestName;

  /// Q&A assistant persona subtitle
  ///
  /// In en, this message translates to:
  /// **'Analyzing your birth chart'**
  String get rectificationQaPriestSubtitle;

  /// Q&A composer text-field placeholder
  ///
  /// In en, this message translates to:
  /// **'Enter your answer...'**
  String get rectificationQaComposerPlaceholder;

  /// Status label beside the animated dots in the pending assistant bubble, shown while a rectification turn is streaming but has produced no text yet
  ///
  /// In en, this message translates to:
  /// **'The Priest is reading your chart'**
  String get rectificationQaWaitingLabel;

  /// QUOTA-001/402 on POST /rectification/sessions — a subscribed user has spent their monthly re-rectification allowance. Deliberately not an upgrade prompt: a user without a subscription is blocked with 429 instead, and the first session of every account is always free
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your rectification for this month. Please come back next month to refine your birth time again.'**
  String get rectificationQaQuotaExhausted;

  /// QUOTA-001/429 on POST /rectification/sessions — the caller's tier allows no re-rectification at all (limit 0), so only a subscription unblocks it. Reached only on a 2nd+ session: every account's first one is free regardless of tier
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used the free rectification for this account. Upgrade to Pro to refine your birth time again.'**
  String get rectificationQaUpgradeRequired;

  /// Terminal result card label (Figma copy: "Kết quả sơ bộ")
  ///
  /// In en, this message translates to:
  /// **'Preliminary result'**
  String get rectificationQaResultLabel;

  /// Terminal result card ascendant line (Figma copy: "Cung Mọc / Lagna: {ascSign}") — no ARB key existed for this dynamic line; added by Task 4
  ///
  /// In en, this message translates to:
  /// **'Ascendant / Lagna: {ascSign}'**
  String rectificationQaResultAscendantLabel(String ascSign);

  /// Terminal result card primary action (REQ-RECT-02)
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get rectificationQaResultApplyButton;

  /// Terminal result card secondary action (REQ-RECT-03)
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get rectificationQaResultSkipButton;

  /// E7 apply confirm sheet header label (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Selected Birth Time'**
  String get rectificationApplySheetTimeLabel;

  /// E7 apply confirm sheet warning plate (REQ-RECT-02, free-swap window)
  ///
  /// In en, this message translates to:
  /// **'You can change your selected time within 2 days. After that, your chart will be locked and you\'ll need to start a new rectification to refine it.'**
  String get rectificationApplySheetWarning;

  /// E7 apply confirm sheet warning plate's styled run (Figma HAS_RICH_RUNS, gradient fill) — first occurrence of this phrase inside rectificationApplySheetWarning
  ///
  /// In en, this message translates to:
  /// **'2 days'**
  String get rectificationApplySheetWarningHighlight;

  /// E7 apply confirm sheet primary action (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Confirm & Apply'**
  String get rectificationApplySheetConfirmButton;

  /// E7 apply confirm sheet secondary action (Figma copy)
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get rectificationApplySheetBackButton;

  /// N-RECT-02 in-app toast shown after a successful apply (REQ-RECT-02)
  ///
  /// In en, this message translates to:
  /// **'🎉 Life Map unlocked! You have 2 days to switch to another option for free.'**
  String get rectificationApplyToastSuccess;

  /// E8 swap list promo-box label (Figma copy: "Thời gian chỉnh sửa còn lại")
  ///
  /// In en, this message translates to:
  /// **'Time remaining to edit'**
  String get rectificationSwapCountdownLabel;

  /// E8 swap list countdown value, day-only per SRS S-02-01 (G-05 Option B)
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String rectificationSwapCountdownValue(int days);

  /// E8 swap list explanatory paragraph
  ///
  /// In en, this message translates to:
  /// **'You\'re still within the 2-day free-swap window. Please pick another option below if you\'d like to adjust further:'**
  String get rectificationSwapExplanation;

  /// E8 swap list per-option confidence label (D-3, confidenceScore)
  ///
  /// In en, this message translates to:
  /// **'{score}% Confidence'**
  String rectificationSwapConfidenceLabel(int score);

  /// E8 swap list primary CTA (Figma copy: "Áp dụng phương án mới")
  ///
  /// In en, this message translates to:
  /// **'Apply new option'**
  String get rectificationSwapApplyNewOptionButton;

  /// E8 swap list static prompt before the Rectify-again link (Figma copy: "Hoặc muốn bắt đầu lại?") — missing from the original ARB pass, added here (see handoff report)
  ///
  /// In en, this message translates to:
  /// **'Or want to start over?'**
  String get rectificationSwapRectifyAgainPrompt;

  /// E8 swap list link CTA to start a new session (Figma copy: "Rectify lại")
  ///
  /// In en, this message translates to:
  /// **'Rectify again'**
  String get rectificationSwapRectifyAgainLink;

  /// Current Subscription screen app-bar title (Figma 601:9972)
  ///
  /// In en, this message translates to:
  /// **'Your Subscription'**
  String get currentSubscriptionTitle;

  /// Current Subscription screen app-bar description (Figma 601:9973)
  ///
  /// In en, this message translates to:
  /// **'Manage your plan and see what\'s included'**
  String get currentSubscriptionSubtitle;

  /// Plan name on the subscription card for the monthly product
  ///
  /// In en, this message translates to:
  /// **'Pro Monthly'**
  String get currentSubscriptionPlanMonthly;

  /// Plan name on the subscription card for the annual product (Figma 601:10132)
  ///
  /// In en, this message translates to:
  /// **'Pro Yearly'**
  String get currentSubscriptionPlanYearly;

  /// Badge on the subscription card while the Store subscription is live (Figma 601:10135)
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get currentSubscriptionStatusActive;

  /// Badge shown when the Store reports a grace period after a failed renewal
  ///
  /// In en, this message translates to:
  /// **'GRACE PERIOD'**
  String get currentSubscriptionStatusGracePeriod;

  /// Badge shown when the Store is retrying a failed payment
  ///
  /// In en, this message translates to:
  /// **'BILLING RETRY'**
  String get currentSubscriptionStatusBillingRetry;

  /// Badge shown when the Store subscription has lapsed
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get currentSubscriptionStatusExpired;

  /// Renewal line under the plan name (Figma 601:10133); date is the current period end formatted in the active locale
  ///
  /// In en, this message translates to:
  /// **'Next renewal: {date}'**
  String currentSubscriptionNextRenewal(String date);

  /// Replaces the renewal line when the Store reports auto-renew is off
  ///
  /// In en, this message translates to:
  /// **'Expires on: {date}'**
  String currentSubscriptionExpiresOn(String date);

  /// Billing-period suffix beside the price for the monthly product
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get currentSubscriptionPerMonth;

  /// Billing-period suffix beside the price for the annual product (Figma 601:10139)
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get currentSubscriptionPerYear;

  /// Closing note inside the subscription card (Figma 601:10140)
  ///
  /// In en, this message translates to:
  /// **'Your Pro access is fully active. Thanks for being part of Astara.'**
  String get currentSubscriptionThanks;

  /// Section heading above the Pro feature list (Figma 601:10144)
  ///
  /// In en, this message translates to:
  /// **'INCLUDED PRO FEATURES'**
  String get currentSubscriptionIncludedFeatures;

  /// Success toast after the backend verifies a Store purchase on the paywall
  ///
  /// In en, this message translates to:
  /// **'You\'re Pro. Every premium feature is unlocked.'**
  String get currentSubscriptionPurchased;

  /// Vedic-mode Pro feature line (Figma 669:8699)
  ///
  /// In en, this message translates to:
  /// **'Unlimited Jyotishi audio readings'**
  String get vedicProUnlimitedAudioReadings;

  /// Vedic-mode Pro feature line (Figma 669:8702)
  ///
  /// In en, this message translates to:
  /// **'In-depth birth chart readings'**
  String get vedicProDeepBirthChartInsights;

  /// Vedic-mode Pro feature line (Figma 669:8705)
  ///
  /// In en, this message translates to:
  /// **'Priority astrologer support and guidance'**
  String get vedicProPriorityAstrologerSupport;

  /// Vedic-mode Pro feature line (Figma 669:8708)
  ///
  /// In en, this message translates to:
  /// **'Ad-free experience'**
  String get vedicProAdFreeEnvironment;

  /// Vedic-mode Pro feature line (Figma 669:8711)
  ///
  /// In en, this message translates to:
  /// **'Encrypted offline journal backup & sync'**
  String get vedicProEncryptedJournalBackup;

  /// No description provided for @journalSignInToReset.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Reset'**
  String get journalSignInToReset;

  /// No description provided for @journalResetSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your PIN Has Been Reset'**
  String get journalResetSuccessTitle;

  /// No description provided for @journalResetSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your new PIN is ready. You can now open your journal with it.'**
  String get journalResetSuccessDescription;

  /// No description provided for @journalResetSuccessSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Your journal PIN has been updated. Use your new PIN the next time you unlock your journal.'**
  String get journalResetSuccessSettingsDescription;

  /// No description provided for @journalBackToSettings.
  ///
  /// In en, this message translates to:
  /// **'Back to Settings'**
  String get journalBackToSettings;

  /// No description provided for @userNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'User not authenticated'**
  String get userNotAuthenticated;

  /// No description provided for @commonSendFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Send failed, retry'**
  String get commonSendFailedRetry;

  /// No description provided for @commonSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get commonSending;

  /// No description provided for @freeSwapRemainingDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 day} other {{count} days}}'**
  String freeSwapRemainingDayCount(int count);

  /// No description provided for @freeSwapRemainingHourCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 hour} other {{count} hours}}'**
  String freeSwapRemainingHourCount(int count);

  /// No description provided for @freeSwapRemainingDaysAndHours.
  ///
  /// In en, this message translates to:
  /// **'{days} {hours}'**
  String freeSwapRemainingDaysAndHours(String days, String hours);

  /// No description provided for @recoverCosmicAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover Cosmic Access'**
  String get recoverCosmicAccessTitle;

  /// No description provided for @recoverCosmicAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Already purchased Pro on this App Store account or a previous device? Tap below to restore and verify your purchases.'**
  String get recoverCosmicAccessDescription;

  /// No description provided for @synastryWindowOneYear.
  ///
  /// In en, this message translates to:
  /// **'Next 1 year'**
  String get synastryWindowOneYear;

  /// No description provided for @synastryWindowThreeYears.
  ///
  /// In en, this message translates to:
  /// **'± 3 years'**
  String get synastryWindowThreeYears;

  /// No description provided for @synastryWindowSevenYears.
  ///
  /// In en, this message translates to:
  /// **'Next 7 years'**
  String get synastryWindowSevenYears;

  /// No description provided for @synastryEmptyProfiles.
  ///
  /// In en, this message translates to:
  /// **'Add a partner to discover your compatibility.'**
  String get synastryEmptyProfiles;

  /// No description provided for @synastryAddProfile.
  ///
  /// In en, this message translates to:
  /// **'Add partner'**
  String get synastryAddProfile;

  /// No description provided for @synastryIntentLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship intention'**
  String get synastryIntentLabel;

  /// No description provided for @synastryIntentLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get synastryIntentLove;

  /// No description provided for @synastryIntentFriendship.
  ///
  /// In en, this message translates to:
  /// **'Friendship'**
  String get synastryIntentFriendship;

  /// No description provided for @synastryIntentPartnership.
  ///
  /// In en, this message translates to:
  /// **'Partnership'**
  String get synastryIntentPartnership;

  /// No description provided for @synastrySubmit.
  ///
  /// In en, this message translates to:
  /// **'Explore compatibility'**
  String get synastrySubmit;

  /// No description provided for @synastryRemaining.
  ///
  /// In en, this message translates to:
  /// **'Readings remaining: {count}'**
  String synastryRemaining(int count);

  /// No description provided for @synastryScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Chart Compatibility'**
  String get synastryScreenTitle;

  /// No description provided for @synastryScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare two birth charts using Kundli Milan principles to explore patterns of compatibility between you.'**
  String get synastryScreenSubtitle;

  /// No description provided for @synastryOwnChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Your chart'**
  String get synastryOwnChartLabel;

  /// No description provided for @synastryPartnerChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Their chart'**
  String get synastryPartnerChartLabel;

  /// No description provided for @synastryAddChartAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get synastryAddChartAction;

  /// No description provided for @synastryFeatureCompatibilityPoints.
  ///
  /// In en, this message translates to:
  /// **'Compatibility points'**
  String get synastryFeatureCompatibilityPoints;

  /// No description provided for @synastryFeaturePlanetaryConjunctions.
  ///
  /// In en, this message translates to:
  /// **'Planetary conjunctions'**
  String get synastryFeaturePlanetaryConjunctions;

  /// No description provided for @synastryFeatureKarmicBonding.
  ///
  /// In en, this message translates to:
  /// **'Spiritual and karmic bonding indicators'**
  String get synastryFeatureKarmicBonding;

  /// No description provided for @synastryFeatureSealedRemedies.
  ///
  /// In en, this message translates to:
  /// **'Sealed astrological remedies from The Priest'**
  String get synastryFeatureSealedRemedies;

  /// No description provided for @synastryHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Partners you\'ve checked'**
  String get synastryHistoryTitle;

  /// Informational Free-tier saved-profile cap from the wallet response
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the {count}-profile limit (Free).'**
  String synastryProfileCapFree(int count);

  /// Inline action after the Free saved-profile limit notice; opens the subscription paywall
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get synastryProfileCapUpgrade;

  /// Pro-tier saved-partner cap; informational only, must not imply a purchasable slot
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the {count}-profile limit (Pro).'**
  String synastryProfileCapPro(int count);

  /// No description provided for @synastryReadingPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get synastryReadingPendingLabel;

  /// No description provided for @synastryBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'DD / MM / YYYY'**
  String get synastryBirthDateHint;

  /// No description provided for @synastryBirthTimeHint.
  ///
  /// In en, this message translates to:
  /// **'HH : MM'**
  String get synastryBirthTimeHint;

  /// No description provided for @synastryWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading window'**
  String get synastryWindowLabel;

  /// No description provided for @synastrySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a new person'**
  String get synastrySheetTitle;

  /// No description provided for @synastrySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter birth details accurately for precise Ashtakoota compatibility calculations.'**
  String get synastrySheetSubtitle;

  /// No description provided for @synastryBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get synastryBirthDateLabel;

  /// No description provided for @synastryBirthTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time of birth'**
  String get synastryBirthTimeLabel;

  /// No description provided for @synastrySaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save partner'**
  String get synastrySaveProfile;

  /// No description provided for @synastryPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing compatibility...'**
  String get synastryPendingTitle;

  /// No description provided for @synastryPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The Priest is reading and connecting the details to prepare a personal reading for you. This may take a few minutes!'**
  String get synastryPendingSubtitle;

  /// No description provided for @synastryPendingPreparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Gathering the details'**
  String get synastryPendingPreparationTitle;

  /// No description provided for @synastryPendingPreparationDescription.
  ///
  /// In en, this message translates to:
  /// **'Comparing your compatibility data'**
  String get synastryPendingPreparationDescription;

  /// No description provided for @synastryPendingPreparationDescription2.
  ///
  /// In en, this message translates to:
  /// **'Organizing both of your details'**
  String get synastryPendingPreparationDescription2;

  /// No description provided for @synastryPendingPreparationDescription3.
  ///
  /// In en, this message translates to:
  /// **'Bringing both charts together'**
  String get synastryPendingPreparationDescription3;

  /// No description provided for @synastryPendingPreparationDescription4.
  ///
  /// In en, this message translates to:
  /// **'Preparing the data for your reading'**
  String get synastryPendingPreparationDescription4;

  /// No description provided for @synastryPendingNarrativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your compatibility'**
  String get synastryPendingNarrativeTitle;

  /// No description provided for @synastryPendingNarrativeDescription.
  ///
  /// In en, this message translates to:
  /// **'Connecting the elements of your reading'**
  String get synastryPendingNarrativeDescription;

  /// No description provided for @synastryPendingNarrativeDescription2.
  ///
  /// In en, this message translates to:
  /// **'Exploring where you connect'**
  String get synastryPendingNarrativeDescription2;

  /// No description provided for @synastryPendingNarrativeDescription3.
  ///
  /// In en, this message translates to:
  /// **'Looking at similarities and differences'**
  String get synastryPendingNarrativeDescription3;

  /// No description provided for @synastryPendingNarrativeDescription4.
  ///
  /// In en, this message translates to:
  /// **'Considering how you relate'**
  String get synastryPendingNarrativeDescription4;

  /// No description provided for @synastryPendingFinalizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Finishing up'**
  String get synastryPendingFinalizationTitle;

  /// No description provided for @synastryPendingFinalizationDescription.
  ///
  /// In en, this message translates to:
  /// **'Your result will be saved in Notifications'**
  String get synastryPendingFinalizationDescription;

  /// No description provided for @synastryPendingLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'You can leave this page and come back later.'**
  String get synastryPendingLeaveHint;

  /// Message shown to the user when they successfully purchase a Pro plan.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Astara Pro'**
  String get welcomeToPro;

  /// No description provided for @synastryViewLabel.
  ///
  /// In en, this message translates to:
  /// **'View synastry'**
  String get synastryViewLabel;

  /// Upgrade action at the top of the blurred Free Life Aspect reading.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full reading'**
  String get lifeAspectUnlockReadingButton;

  /// No description provided for @synastryLockedUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full letter'**
  String get synastryLockedUnlockButton;

  /// No description provided for @synastryLettersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get synastryLettersScreenTitle;

  /// No description provided for @synastryLettersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No compatibility letters yet. Explore Synastry to start one.'**
  String get synastryLettersEmpty;

  /// No description provided for @synastryLettersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your letters.'**
  String get synastryLettersErrorTitle;

  /// No description provided for @synastryLettersErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get synastryLettersErrorDescription;

  /// No description provided for @synastryLettersRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get synastryLettersRetry;

  /// Sealed S-10-02 row headline; never accompanied by resultText
  ///
  /// In en, this message translates to:
  /// **'Compatibility letter — {intent} with {name}'**
  String synastryLetterSealedPreview(String intent, String name);

  /// No description provided for @synastryLetterStateSealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed'**
  String get synastryLetterStateSealed;

  /// No description provided for @synastryLetterStateOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get synastryLetterStateOpened;

  /// No description provided for @synastryLetterStateLocked.
  ///
  /// In en, this message translates to:
  /// **'Your access has expired. Renew or reactivate an eligible plan to unlock this letter.'**
  String get synastryLetterStateLocked;

  /// No description provided for @synastryResultScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Synastry Result'**
  String get synastryResultScreenTitle;

  /// No description provided for @synastryResultSealedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to open your reading'**
  String get synastryResultSealedTitle;

  /// No description provided for @synastryResultSealedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover what the stars reveal about your connection.'**
  String get synastryResultSealedSubtitle;

  /// No description provided for @synastryResultOpenErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this letter.'**
  String get synastryResultOpenErrorTitle;

  /// No description provided for @synastryReadingScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Sealed Compatibility Letter'**
  String get synastryReadingScreenTitle;

  /// No description provided for @synastryReadingTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get synastryReadingTabOverview;

  /// No description provided for @synastryReadingTabScore.
  ///
  /// In en, this message translates to:
  /// **'Compatibility Score'**
  String get synastryReadingTabScore;

  /// No description provided for @synastryReadingHighlightsHeading.
  ///
  /// In en, this message translates to:
  /// **'Reading Highlights'**
  String get synastryReadingHighlightsHeading;

  /// No description provided for @synastryReadingKootaHeading.
  ///
  /// In en, this message translates to:
  /// **'Ashta Koota Details (8 Kootas)'**
  String get synastryReadingKootaHeading;

  /// No description provided for @synastryReadingLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This letter is locked'**
  String get synastryReadingLockedTitle;

  /// No description provided for @synastryReadingLockedDescription.
  ///
  /// In en, this message translates to:
  /// **'To read this compatibility letter again, renew or reactivate an eligible subscription.'**
  String get synastryReadingLockedDescription;

  /// No description provided for @synastryReadingTightConjunctionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Tight Conjunctions'**
  String get synastryReadingTightConjunctionsHeading;

  /// No description provided for @synastryReadingOverviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Astrological Synastry Overview'**
  String get synastryReadingOverviewLabel;

  /// F-07a synastry overview headline, bound to SynastryLagnaComparison.signA/signB and the resolved partner name
  ///
  /// In en, this message translates to:
  /// **'Your Ascendant is in {signA}\n{partnerName}\'s Ascendant is in {signB}'**
  String synastryReadingOverviewHeadline(
    String signA,
    String partnerName,
    String signB,
  );

  /// F-07a synastry overview supporting line; relationship is the localized SynastryLordRelationship (or same-sign) label
  ///
  /// In en, this message translates to:
  /// **'Ascendant lord relationship with {partnerName}: {relationship}'**
  String synastryReadingOverviewSupportingLine(
    String partnerName,
    String relationship,
  );

  /// No description provided for @synastryLordRelationshipSame.
  ///
  /// In en, this message translates to:
  /// **'Same lord'**
  String get synastryLordRelationshipSame;

  /// No description provided for @synastryLordRelationshipFriend.
  ///
  /// In en, this message translates to:
  /// **'Friendly lords'**
  String get synastryLordRelationshipFriend;

  /// No description provided for @synastryLordRelationshipEnemy.
  ///
  /// In en, this message translates to:
  /// **'Adversarial lords'**
  String get synastryLordRelationshipEnemy;

  /// No description provided for @synastryLordRelationshipNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral lords'**
  String get synastryLordRelationshipNeutral;

  /// No description provided for @synastryReadingLagnaSameSign.
  ///
  /// In en, this message translates to:
  /// **'Same Ascendant sign'**
  String get synastryReadingLagnaSameSign;

  /// F-07b title for the dasha timeline card (Figma 461:9509)
  ///
  /// In en, this message translates to:
  /// **'Lunar Mansions Path'**
  String get synastryReadingLunarMansionsHeading;

  /// F-07b legend label for SynastryDashaTag.supportive periods
  ///
  /// In en, this message translates to:
  /// **'Favorable'**
  String get synastryDashaTagSupportive;

  /// F-07b legend label for SynastryDashaTag.neutral periods
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get synastryDashaTagNeutral;

  /// F-07b legend label for SynastryDashaTag.caution periods
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get synastryDashaTagCaution;

  /// F-08 title for a selected lunar-mansion year or period detail sheet
  ///
  /// In en, this message translates to:
  /// **'Your relationship journey this year'**
  String get synastryDashaJourneyThisYear;

  /// F-08 label for the maha dasha level
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get synastryDashaLevelMajor;

  /// F-08 label for the antar dasha level
  ///
  /// In en, this message translates to:
  /// **'Sub'**
  String get synastryDashaLevelSub;

  /// F-08 label for the pratyantar dasha level
  ///
  /// In en, this message translates to:
  /// **'Sub-sub'**
  String get synastryDashaLevelSubSub;

  /// F-08 category count for lunar-mansion periods
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 event} other {{count} events}}'**
  String synastryDashaEventsCount(int count);

  /// F-07a strength phrase for a tight conjunction under 1 degree of orb
  ///
  /// In en, this message translates to:
  /// **'Exceptionally strong'**
  String get synastryConjunctionStrengthExact;

  /// F-07a strength phrase for a tight conjunction between 1 and 3 degrees of orb
  ///
  /// In en, this message translates to:
  /// **'Strong pull'**
  String get synastryConjunctionStrengthStrong;

  /// F-07a strength phrase for a tight conjunction of 3 degrees of orb or wider
  ///
  /// In en, this message translates to:
  /// **'Steady influence'**
  String get synastryConjunctionStrengthModerate;

  /// No description provided for @synastrySubmissionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile created successfully'**
  String get synastrySubmissionSuccess;

  /// Western-facing display name for the Varna Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Social Archetype'**
  String get synastryKootaSocialArchetype;

  /// Western-facing display name for the Vashya Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Mutual Attraction Type'**
  String get synastryKootaMutualAttractionType;

  /// Western-facing display name for the Tara Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Lunar Fortune Cycle'**
  String get synastryKootaLunarFortuneCycle;

  /// Western-facing display name for the Yoni Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Instinctive Compatibility Type'**
  String get synastryKootaInstinctiveCompatibilityType;

  /// Western-facing display name for the Graha Maitri Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Mental Rapport'**
  String get synastryKootaMentalRapport;

  /// Western-facing display name for the Gana Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Temperament Group'**
  String get synastryKootaTemperamentGroup;

  /// Western-facing display name for the Bhakoot Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Moon-Sign Harmony'**
  String get synastryKootaMoonSignHarmony;

  /// Western-facing display name for the Nadi Ashta Koota factor
  ///
  /// In en, this message translates to:
  /// **'Elemental Channel'**
  String get synastryKootaElementalChannel;

  /// Fallback label for an unrecognized Ashta Koota compatibility factor
  ///
  /// In en, this message translates to:
  /// **'Compatibility Factor'**
  String get synastryKootaUnknown;

  /// No description provided for @contentReadingLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your reading'**
  String get contentReadingLoadFailedTitle;

  /// No description provided for @contentReadingLoadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get contentReadingLoadFailedDescription;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @calendarPersonalPhases.
  ///
  /// In en, this message translates to:
  /// **'Personal phases'**
  String get calendarPersonalPhases;

  /// No description provided for @calendarPersonalIntervals.
  ///
  /// In en, this message translates to:
  /// **'Original personal intervals'**
  String get calendarPersonalIntervals;

  /// No description provided for @calendarMuhurtaWindows.
  ///
  /// In en, this message translates to:
  /// **'Purpose-specific hours'**
  String get calendarMuhurtaWindows;

  /// No description provided for @calendarQuoteOmittedHours.
  ///
  /// In en, this message translates to:
  /// **'{count} time windows omitted from quote.'**
  String calendarQuoteOmittedHours(int count);

  /// No description provided for @calendarQuoteOmittedIntervals.
  ///
  /// In en, this message translates to:
  /// **'{count} intervals omitted from quote.'**
  String calendarQuoteOmittedIntervals(int count);

  /// No description provided for @onboardingUnknownTimeWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue without your birth time?'**
  String get onboardingUnknownTimeWarningTitle;

  /// No description provided for @onboardingUnknownTimeWarningDescription.
  ///
  /// In en, this message translates to:
  /// **'You can continue now. Find and apply your birth time in Cycles later to unlock your Life Map.'**
  String get onboardingUnknownTimeWarningDescription;

  /// No description provided for @onboardingUnknownTimeAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get onboardingUnknownTimeAgree;

  /// No description provided for @onboardingChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingChooseLanguage;

  /// No description provided for @chartFindBirthTimeAction.
  ///
  /// In en, this message translates to:
  /// **'Find birth time'**
  String get chartFindBirthTimeAction;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Ashwini (Healing & Renewal)'**
  String get nakshatraAshwini;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Bharani (Bearing & Transformation)'**
  String get nakshatraBharani;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Krittika (Cutting & Purification)'**
  String get nakshatraKrittika;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Rohini (Growth & Fertility)'**
  String get nakshatraRohini;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Mrigashira (Seeking & Discovery)'**
  String get nakshatraMrigashira;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Ardra (Storm & Transformation)'**
  String get nakshatraArdra;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Punarvasu (Renewal & Return)'**
  String get nakshatraPunarvasu;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Pushya (Nourishment & Growth)'**
  String get nakshatraPushya;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Ashlesha (Embrace & Binding)'**
  String get nakshatraAshlesha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Magha (Royalty & Ancestry)'**
  String get nakshatraMagha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Purva Phalguni (Pleasure & Creativity)'**
  String get nakshatraPurvaPhalguni;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Uttara Phalguni (Partnership & Commitment)'**
  String get nakshatraUttaraPhalguni;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Hasta (Skill & Craftsmanship)'**
  String get nakshatraHasta;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Chitra (Beauty & Brilliance)'**
  String get nakshatraChitra;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Swati (Independence & Freedom)'**
  String get nakshatraSwati;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Vishakha (Ambition & Achievement)'**
  String get nakshatraVishakha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Anuradha (Friendship & Devotion)'**
  String get nakshatraAnuradha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Jyeshtha (Leadership & Authority)'**
  String get nakshatraJyeshtha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Mula (Roots & Origins)'**
  String get nakshatraMula;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Purva Ashadha (Determination & Victory)'**
  String get nakshatraPurvaAshadha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Uttara Ashadha (Endurance & Triumph)'**
  String get nakshatraUttaraAshadha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Shravana (Listening & Learning)'**
  String get nakshatraShravana;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Dhanishta (Wealth & Rhythm)'**
  String get nakshatraDhanishta;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Shatabhisha (Healing & Mystery)'**
  String get nakshatraShatabhisha;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Uttara Bhadrapada (Depth & Wisdom)'**
  String get nakshatraUttaraBhadrapada;

  /// Nakshatra display label in both astrology modes. Keep the Sanskrit proper name unchanged; translate only the symbolic meaning in parentheses.
  ///
  /// In en, this message translates to:
  /// **'Revati (Prosperity & Protection)'**
  String get nakshatraRevati;

  /// No description provided for @adsMeasurementTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad measurement'**
  String get adsMeasurementTitle;

  /// No description provided for @adsMeasurementDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow Astara to share install, trial and purchase events with Google, Meta and TikTok to measure ads. Your choice does not affect app access. You can change it in Profile.'**
  String get adsMeasurementDescription;

  /// No description provided for @adsMeasurementAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow measurement'**
  String get adsMeasurementAllow;

  /// No description provided for @adsMeasurementDecline.
  ///
  /// In en, this message translates to:
  /// **'Do not allow'**
  String get adsMeasurementDecline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'th',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
