import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';

/// Everything the Home shell and its six tabs need from the container,
/// resolved once at the route composition boundary in `app_router.dart`.
///
/// The tabs own controllers with different lifetimes — the shell's own, one
/// per persistent tab body, one per opened sheet — so what travels down is the
/// *factory*, not the instance: each provider still decides when to create and
/// close what it owns. Passing this bundle rather than reaching for `sl`
/// inside the widgets is what lets a single tab be mounted in a test against
/// explicit fakes, with no global container to mutate and restore.
class HomeDependencies {
  const HomeDependencies({
    required this.createNotificationStatus,
    required this.createConversationAsk,
    required this.createUpcomingTransits,
    required this.createCalendarMuhurta,
    required this.createCalendarMonth,
    required this.createDeepDive,
    required this.createRectificationEntry,
    required this.createSynastryWorkflow,
    required this.createAddressSearch,
    required this.createUserProfile,
    required this.createInterpretationPreferences,
    required this.createLifeMapChart,
    required this.journalRepository,
    this.createAstara3dChart,
    this.loadAstara3dTransits,
    this.astara3dSceneBuilder,
    this.forceLocalizedRefresh = false,
  });

  /// Revalidate language-keyed API content after an explicit locale switch.
  final bool forceLocalizedRefresh;

  /// Ask tab: unread status and location consent, retained across tab visits.
  final ConversationAskCubit Function() createConversationAsk;

  /// Shell-owned: Profile's notification setting state, loaded on entry.
  final NotificationStatusCubit Function() createNotificationStatus;

  /// Shell-owned: the Home orbit's upcoming transits, refreshed at event
  /// boundaries, after 24 hours, or when chart/presentation context changes.
  final HomeUpcomingTransitsCubit Function() createUpcomingTransits;

  /// Shell-owned: the Personalized Calendar's hours per purpose, so what was
  /// read for the day outlives a tab switch.
  final CalendarMuhurtaCubit Function() createCalendarMuhurta;

  /// Shell-owned: daily guidance for the displayed Calendar month.
  final CalendarMonthCubit Function() createCalendarMonth;

  /// Home tab: one per [InterpretationDomain], all created together and
  /// closed together, because the Life Map tabs switch between them without
  /// re-reading a domain already streamed.
  final InterpretationDeepDiveBloc Function(InterpretationDomain domain)
  createDeepDive;

  /// Home tab: resolves where the rectification CTA leads, per tap.
  final RectificationEntryCubit Function() createRectificationEntry;

  /// Synastry tab.
  final SynastryWorkflowBloc Function() createSynastryWorkflow;

  /// Synastry tab: birth-place lookup inside the partner capture form.
  final AddressSearchBloc Function() createAddressSearch;

  /// Profile tab.
  final UserProfileBloc Function() createUserProfile;

  /// Profile tab: created per opened astrology-system sheet and closed with
  /// it, so a dismissed sheet leaves no half-changed selection behind.
  final InterpretationPreferencesBloc Function()
  createInterpretationPreferences;

  /// Life Map detail sheet: created when the sheet opens and closed with it.
  final LifeMapChartBloc Function() createLifeMapChart;

  /// Astara 3D reads the stored chart without the preference-scoped POST mode.
  /// Null keeps test harnesses on their existing chart repository factory.
  final LifeMapChartBloc Function()? createAstara3dChart;

  /// Loads current planet positions from the user's daily transit snapshots.
  final Astara3dTransitLoader? loadAstara3dTransits;

  /// Overrides the native renderer at the test composition boundary.
  final Astara3dSceneBuilder? astara3dSceneBuilder;

  /// Journal tab: the lease the shell renews while an authorized visit is in
  /// the foreground. A repository rather than a factory — it is a singleton
  /// holding the session's lease, not something the tab may re-create.
  final IJournalRepository journalRepository;
}
