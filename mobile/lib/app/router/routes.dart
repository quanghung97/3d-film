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

  static const String askConversationList = '/ask/conversations';

  static const String askConversationComposer = '/ask/conversations/new';

  static const String notifications = '/notifications';

  static const String paywall = '/paywall';

  static const String ahaMoment = '/aha-moment';

  static const String pinSetup = '/pin-setup';

  /// Developer-only design-system gallery, reached from the welcome screen.
  /// Not part of any user journey.
  static const String componentAudit = '/component-audit';
}
