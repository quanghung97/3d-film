/// Centralized route path constants for the app's GoRouter.
///
/// Reference these instead of duplicating raw path strings at call sites or
/// in the router definition. New routes add a constant here first.
abstract final class Routes {
  /// Cold-start loading screen shown while `AuthBloc` resolves the session.
  static const String splash = '/splash';

  static const String onboarding = '/onboarding';

  static const String login = '/login';

  /// Post-auth landing screen.
  static const String home = '/home';

  static const String conversationList = '/conversations';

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

  static const String paywall = '/paywall';

  static const String ahaMoment = '/aha-moment';

  static const String pinSetup = '/pin-setup';

  /// Developer-only design-system gallery, reached from the welcome screen.
  /// Not part of any user journey.
  static const String componentAudit = '/component-audit';
}
