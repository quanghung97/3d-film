/// Stable, low-cardinality names for Firebase's built-in screen dimensions.
/// Never include route ids, query strings or user-entered content here.
enum AnalyticsScreen {
  splash('splash', 'SplashScreen'),
  login('login', 'LoginScreen'),
  onboarding('onboarding', 'OnboardingScreen'),
  home('home', 'HomeTransitOrbitScreen'),
  calendar('calendar', 'CalendarScreen'),
  journalLocked('journal_locked', 'CalendarScreen'),
  journalList('journal_list', 'JournalListScreen'),
  ask('ask', 'ConversationAskScreen'),
  chart('chart', 'ChartScreen'),
  profile('profile', 'ProfileScreen'),
  astara3d('astara_3d', 'Astara3dScreen'),
  transitDetail('transit_detail', 'TransitOrbitDetailScreen'),
  lifeMap('life_map', 'LifeMapScreen'),
  lifeMapHouseDetail('life_map_house_detail', 'LifeMapHouseDetailScreen'),
  lifeMapPlanetDetail('life_map_planet_detail', 'LifeMapPlanetDetailScreen'),
  conversationHistory('conversation_history', 'ConversationListScreen'),
  conversationQuestions('conversation_questions', 'ConversationQuestionsPage'),
  conversationDetail('conversation_detail', 'ConversationDetailScreen'),
  notifications('notifications', 'NotificationScreen'),
  synastry('synastry', 'SynastryScreen'),
  synastryPending('synastry_pending', 'SynastryPendingScreen'),
  synastryLetters('synastry_letters', 'SynastryLettersScreen'),
  synastryEnvelope('synastry_envelope', 'SynastrySealedEnvelopeScreen'),
  synastryReadingLaunch(
    'synastry_reading_launch',
    'SynastryReadingLaunchScreen',
  ),
  synastryReading('synastry_reading', 'SynastryReadingScreen'),
  paywall('paywall', 'PaywallScreen'),
  currentSubscription('current_subscription', 'CurrentSubscriptionScreen'),
  restorePurchase('restore_purchase_confirm', 'RestorePurchaseConfirmScreen'),
  ahaMoment('aha_moment', 'AhaMomentScreen'),
  journalPin('journal_pin', 'JournalPinScreen'),
  journalPinReauth('journal_pin_reauth', 'JournalPinReauthScreen'),
  journalChangePin('journal_change_pin', 'JournalChangePinScreen'),
  journalCompose('journal_compose', 'JournalComposeScreen'),
  journalDetail('journal_detail', 'JournalDetailScreen'),
  settingReadingVoice('settings_reading_voice', 'SettingReadingVoiceScreen'),
  settingReadingDepth('settings_reading_depth', 'SettingReadingDepthScreen'),
  rectificationIntro('rectification_intro', 'RectificationIntroScreen'),
  rectificationScreening(
    'rectification_screening',
    'RectificationScreeningScreen',
  ),
  rectificationQa('rectification_qa', 'RectificationQaScreen'),
  rectificationSwap('rectification_swap', 'RectificationSwapScreen');

  const AnalyticsScreen(this.screenName, this.screenClass);

  final String screenName;
  final String screenClass;
}
