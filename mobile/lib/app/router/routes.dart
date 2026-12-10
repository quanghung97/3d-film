/// Centralized route path constants for the app's GoRouter.
///
/// Reference these instead of duplicating raw path strings at call sites or
/// in the router definition. New routes add a constant here first.
abstract final class Routes {
  /// Cold-start loading screen shown while `AuthBloc` resolves the session.
  static const String splash = '/splash';

  static const String onboarding = '/onboarding';

  static const String login = '/login';

  /// Upcoming Events; the default landing for returning sessions.
  static const String home = '/home';

  /// Film birth chart, selected after completing onboarding.
  static const String birthChart = '/birth-chart';

  /// Personalized Calendar tab, including arrival from the daily digest.
  static const String calendarTab = '/calendar';

  /// The chart's house and planetary-placement glossary.
  static const String lifeMap = '/life-map';

  static const String lifeMapHouseDetail = '/life-map/house-detail';

  static const String lifeMapPlanetDetail = '/life-map/planet-detail';

  /// Ask-tab entry retained as the parent of the existing chat routes.
  static const String conversationList = '/conversations';

  /// Full-screen history reusing the existing conversation list.
  static const String conversationHistory = '/conversation-history';

  /// Suggested questions without a proactive chat composer.
  static const String conversationQuestions = '/conversation-questions';

  /// Id segment that opens the detail route as an unsent draft.
  static const String draftConversationId = 'new';

  /// Detail route for a Conversation that does not exist on the server yet.
  static const String conversationDraft = '/conversations/new';

  /// Existing Conversation detail route with a backend-owned id segment.
  static const String conversationDetail = '/conversations/:conversationId';

  static const String settingReadingVoice = '/settings-reading-voice';
  static const String settingReadingDepth = '/settings-reading-depth';

  /// Builds a concrete detail location for a stable Conversation id.
  static String conversationDetailPath(String conversationId) =>
      '/conversations/${Uri.encodeComponent(conversationId)}';

  /// Whether [location] is a concrete Conversation detail location.
  static bool isConversationDetailPath(String location) {
    const prefix = '/conversations/';
    if (!location.startsWith(prefix)) return false;
    final id = location.substring(prefix.length);
    return id.isNotEmpty && !id.contains('/');
  }

  static const String notifications = '/notifications';

  /// Synastry letters, optionally focused on one notified turn.
  static const String synastryLetters = '/synastry/letters';

  static String synastryLettersPath(String turnId) => Uri(
    path: synastryLetters,
    queryParameters: {'turnId': turnId},
  ).toString();

  /// F-06: the sealed envelope for one answered turn, opened from a letters
  /// inbox row.
  static const String synastryResult = '/synastry/letters/:turnId';

  static String synastryResultPath(String turnId) =>
      '/synastry/letters/${Uri.encodeComponent(turnId)}';

  /// Whether [location] is a resolved [synastryResult] path. The `:turnId`
  /// template never matches an actual location, so the redirect guard needs
  /// this the same way [isConversationDetailPath] serves conversations.
  static bool isSynastryResultPath(String location) {
    const prefix = '$synastryLetters/';
    if (!location.startsWith(prefix)) return false;
    final id = location.substring(prefix.length);
    return id.isNotEmpty && !id.contains('/');
  }

  /// F-07: the opened reading, pushed once F-06's envelope opens it. Takes
  /// the opened `SynastryTurn` (wrapped in `SynastryReadingArgs`) as a
  /// required `extra` — this screen never re-fetches, the same shape
  /// [journalDetail] uses for its entry.
  static const String synastryReading = '/synastry/reading';

  /// Opens an already-opened Synastry turn directly from its notification id.
  static const String synastryReadingLaunch = '/synastry/reading/open/:turnId';

  static String synastryReadingLaunchPath(String turnId) =>
      '/synastry/reading/open/${Uri.encodeComponent(turnId)}';

  /// Whether [location] is a reading-launch path with one encoded turn id.
  static bool isSynastryReadingLaunchPath(String location) {
    const prefix = '$synastryReading/open/';
    if (!location.startsWith(prefix)) return false;
    final id = location.substring(prefix.length);
    return id.isNotEmpty && !id.contains('/');
  }

  static const String paywall = '/paywall';

  static const String restorePurchaseConfirm = '/restore-purchase-confirm';

  static const String ahaMoment = '/aha-moment';

  /// Home opened on the Journal tab.
  ///
  /// Journal is a tab inside `HomePageView`, not a standalone screen, so a
  /// deep link has to land on the shell with that tab selected — the same
  /// shape [conversationList] uses for Ask. Distinct from [journalPin], which
  /// is the PIN gate rather than a destination.
  static const String journalTab = '/journal';

  /// Flow G journal PIN gate (G-01..G-06): full-screen route, no bottom-nav
  /// in Figma (Q-8).
  static const String journalPinReauth = '/journal-pin/reauth';
  static const String journalPin = '/journal-pin';

  /// Change journal PIN (UC-JOUR-W-03), pushed from the Profile settings row.
  ///
  /// A full-screen route rather than a sheet: Figma `601:9553`/`601:9480`/
  /// `860:9221` draw the three steps as the same chrome-free PIN screen the
  /// gate uses. Distinct from [journalPin] — that one gates access, this one
  /// rewrites the secret.
  static const String journalChangePin = '/journal-change-pin';

  /// Flow G write/edit (G-14..G-16): full-screen route pushed from the list
  /// (new entry) or the detail screen (edit). Takes an optional
  /// `JournalEntry` `extra` — present for edit, absent for a new entry.
  static const String journalCompose = '/journal-compose';

  /// Flow G detail (G-17): full-screen route pushed from the list. Takes the
  /// tapped `JournalEntry` as a required `extra` (Q-5 — no re-fetch).
  static const String journalDetail = '/journal-detail';

  /// Developer-only design-system gallery, reached from the welcome screen.
  /// Not part of any user journey.
  static const String componentAudit = '/component-audit';

  /// Flow E — birth time rectification. Reached from the Home CTA
  /// (`AppLifemapCta`); auth-gated and onboarding-complete-gated like
  /// `home`. No `GoRoute` yet — the screen ships with the intro-screen task.
  static const String rectification = '/rectification';

  /// Screen E2 of the rectification flow (SRS `V-01`/`V-03`/`V-05`
  /// screening question), reached from the intro screen's Start button.
  static const String rectificationScreening = '/rectification/screening';

  /// Screen E3 reached forward from the screening screen, before any
  /// session exists: Continue navigates here immediately and passes the
  /// screening selection as a `RectificationQaStartArgs` `extra`, so the
  /// user sees their own summary bubble while `startSession` is still
  /// streaming. Distinct from [rectificationQa], which hydrates an
  /// already-started session by id.
  static const String rectificationQaStart = '/rectification/qa';

  /// Screen E3 of the rectification flow (Q&A with The Priest), for a
  /// session that already exists — a deep link or a return visit.
  static const String rectificationQa = '/rectification/qa/:sessionId';

  /// Builds a concrete Screen E3 location for a started session id.
  static String rectificationQaPath(String sessionId) =>
      '/rectification/qa/${Uri.encodeComponent(sessionId)}';

  /// Whether [location] is a concrete Screen E3 Q&A session location, the
  /// same shape [isConversationDetailPath] resolves for conversations —
  /// [rectificationQa]'s `:sessionId` template never matches an actual
  /// navigated location.
  static bool isRectificationQaPath(String location) {
    const prefix = '/rectification/qa/';
    if (!location.startsWith(prefix)) return false;
    final id = location.substring(prefix.length);
    return id.isNotEmpty && !id.contains('/');
  }

  /// Screen E8 of the rectification flow (đổi phương án / swap list).
  /// The screen hydrates the applied session through
  /// `GET /rectification/recommended`, so no session id is passed in the
  /// route.
  static const String rectificationSwap = '/rectification/swap';
}
