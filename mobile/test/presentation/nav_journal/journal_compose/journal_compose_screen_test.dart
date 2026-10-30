import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_compose/journal_compose_screen.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_journal/keys/nav_journal_key.dart';
import '../../../core/analytics/fake_analytics_service.dart';

const _pinRequiredError = AppFailure(AppFailureReason.journalPinRequired);

JournalEntry _entry({String title = 'My day', String body = 'It was good.'}) =>
    JournalEntry(
      id: 'entry-1',
      calendarDayId: 'day-1',
      body: body,
      title: title,
      entryTimestamp: DateTime(2026, 3, 14, 9, 30),
      createdAt: DateTime(2026, 3, 14, 9, 30),
      updatedAt: DateTime(2026, 3, 14, 9, 30),
    );

void main() {
  setUp(() {
    // Without a phone-sized view the test renders at the default 2400x1800,
    // where `.w`-scaled widths land far outside a real screen and modal
    // buttons stop being hit-testable.
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('create mode renders empty fields and a save button', (
    tester,
  ) async {
    await _pumpCompose(tester, repository: _FakeJournalRepository());

    expect(find.byKey(NavJournalKey.composeTitleField), findsOneWidget);
    expect(find.byKey(NavJournalKey.composeBodyField), findsOneWidget);
    expect(find.byKey(NavJournalKey.composeSaveButton), findsOneWidget);

    final titleField = tester.widget<TextField>(
      find.byKey(NavJournalKey.composeTitleField),
    );
    expect(titleField.controller!.text, isEmpty);
  });

  testWidgets('writes straight on the night sky in the Figma styles', (
    tester,
  ) async {
    // Figma `2174:26289`: no paper sheet and no timestamp; the title and body
    // sit on the page, their placeholders in tx-base-white secondary.
    await _pumpCompose(tester, repository: _FakeJournalRepository());
    final colors = AppTheme.western.extension<AppColors>()!;

    expect(find.byKey(NavJournalKey.composeTimestamp), findsNothing);
    final title = tester.widget<TextField>(
      find.byKey(NavJournalKey.composeTitleField),
    );
    expect(title.style!.color, colors.text.base.white);
    expect(title.decoration!.hintStyle!.color, colors.text.base.whiteSecondary);
    final body = tester.widget<TextField>(
      find.byKey(NavJournalKey.composeBodyField),
    );
    expect(body.style!.color, colors.text.base.white);
    expect(body.decoration!.hintStyle!.color, colors.text.base.whiteSecondary);
  });

  testWidgets('Save is dimmed until the entry has a body', (tester) async {
    await _pumpCompose(tester, repository: _FakeJournalRepository());
    final save = find.byKey(NavJournalKey.composeSaveOpacity);

    expect(tester.widget<Opacity>(save).opacity, 0.5);

    await tester.enterText(
      find.byKey(NavJournalKey.composeBodyField),
      'Moonrise over the river.',
    );
    await tester.pump();

    expect(tester.widget<Opacity>(save).opacity, 1);
  });

  testWidgets('edit mode hydrates the fields from the given entry', (
    tester,
  ) async {
    await _pumpCompose(
      tester,
      repository: _FakeJournalRepository(),
      entry: _entry(),
    );

    final titleField = tester.widget<TextField>(
      find.byKey(NavJournalKey.composeTitleField),
    );
    final bodyField = tester.widget<TextField>(
      find.byKey(NavJournalKey.composeBodyField),
    );
    expect(titleField.controller!.text, 'My day');
    expect(bodyField.controller!.text, 'It was good.');
  });

  testWidgets('typing then saving creates a new entry and pops', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(createResult: _entry());
    await _pumpCompose(tester, repository: repo);

    await tester.enterText(
      find.byKey(NavJournalKey.composeTitleField),
      'A good day',
    );
    await tester.enterText(
      find.byKey(NavJournalKey.composeBodyField),
      'Today was good.',
    );
    await tester.pump();
    await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
  });

  for (final title in ['', '   ']) {
    testWidgets('saves a meaningful body with optional title "$title"', (
      tester,
    ) async {
      final repo = _FakeJournalRepository();
      await _pumpCompose(tester, repository: repo);
      await tester.enterText(
        find.byKey(NavJournalKey.composeTitleField),
        title,
      );
      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        'A meaningful journal entry.',
      );
      await tester.pump();
      await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
      await tester.pumpAndSettle();

      expect(repo.createCalls, 1);
      expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
    });
  }

  testWidgets('edit can clear its title and save through back confirmation', (
    tester,
  ) async {
    final repo = _FakeJournalRepository();
    await _pumpCompose(tester, repository: repo, entry: _entry());
    await tester.enterText(find.byKey(NavJournalKey.composeTitleField), '');
    await tester.tap(find.byKey(NavJournalKey.composeBackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavJournalKey.saveConfirmSaveCta));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(repo.updatedTitle, isNull);
    expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
  });

  testWidgets('editing the body preserves an existing title', (tester) async {
    final repo = _FakeJournalRepository();
    await _pumpCompose(tester, repository: repo, entry: _entry());
    await tester.enterText(
      find.byKey(NavJournalKey.composeBodyField),
      'Updated meaningful body.',
    );
    await tester.pump();
    await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(repo.updatedTitle, 'My day');
  });

  testWidgets('does not save a whitespace-only body', (tester) async {
    final repo = _FakeJournalRepository();
    await _pumpCompose(tester, repository: repo);
    await tester.enterText(find.byKey(NavJournalKey.composeBodyField), '   ');
    await tester.pump();
    await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 0);
    expect(find.byKey(NavJournalKey.composeScreen), findsOneWidget);
  });

  testWidgets(
    'save reporting journal_pin_required pushes the PIN route without losing the draft',
    (tester) async {
      final repo = _FakeJournalRepository(createError: _pinRequiredError);
      final router = await _pumpCompose(tester, repository: repo);

      await tester.enterText(
        find.byKey(NavJournalKey.composeTitleField),
        'Draft title',
      );
      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        'Draft body.',
      );
      await tester.pump();
      await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
      await tester.pumpAndSettle();

      expect(find.text('pin-route-placeholder'), findsOneWidget);

      // Simulate returning from the unlock screen: the compose screen (and
      // its draft) is still underneath, untouched.
      router.pop();
      await tester.pumpAndSettle();

      final bodyField = tester.widget<TextField>(
        find.byKey(NavJournalKey.composeBodyField),
      );
      expect(bodyField.controller!.text, 'Draft body.');
    },
  );

  testWidgets(
    'back button with unsaved changes shows the discard confirmation',
    (tester) async {
      await _pumpCompose(tester, repository: _FakeJournalRepository());

      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        'Some draft.',
      );
      await tester.tap(find.byKey(NavJournalKey.composeBackButton));
      await tester.pumpAndSettle();

      expect(find.byKey(NavJournalKey.cancelModal), findsOneWidget);
      expect(
        tester
            .element(find.byKey(NavJournalKey.cancelKeepWritingCta))
            .findAncestorWidgetOfExactType<AppButton>()!
            .variant,
        AppButtonVariant.link,
      );
      expect(
        tester
            .element(find.byKey(NavJournalKey.cancelDiscardCta))
            .findAncestorWidgetOfExactType<AppButton>()!
            .variant,
        AppButtonVariant.primary,
      );

      await tester.tap(find.byKey(NavJournalKey.cancelDiscardCta));
      await tester.pumpAndSettle();

      expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
    },
  );

  testWidgets(
    'back button in edit mode with unsaved changes shows the save-confirm '
    'modal and saves when confirmed',
    (tester) async {
      final repo = _FakeJournalRepository(createResult: _entry());
      await _pumpCompose(tester, repository: repo, entry: _entry());

      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        'Edited body.',
      );
      await tester.tap(find.byKey(NavJournalKey.composeBackButton));
      await tester.pumpAndSettle();

      expect(find.byKey(NavJournalKey.saveConfirmModal), findsOneWidget);
      expect(find.byKey(NavJournalKey.cancelModal), findsNothing);
      expect(
        tester
            .element(find.byKey(NavJournalKey.saveConfirmDiscardCta))
            .findAncestorWidgetOfExactType<AppButton>()!
            .variant,
        AppButtonVariant.link,
      );
      expect(
        tester
            .element(find.byKey(NavJournalKey.saveConfirmSaveCta))
            .findAncestorWidgetOfExactType<AppButton>()!
            .variant,
        AppButtonVariant.primary,
      );

      await tester.tap(find.byKey(NavJournalKey.saveConfirmSaveCta));
      await tester.pumpAndSettle();

      expect(repo.updateCalls, 1);
      expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
    },
  );
}

/// Pumps [JournalComposeScreen] on top of a placeholder "home" route (the
/// real app always pushes G-14..G-16 on top of the list/detail screen) so
/// the screen's own pop (on save/discard) behaves the same way it does in
/// the app, instead of erroring on an empty GoRouter stack. Pushing only
/// after the router is mounted avoids a similar "no pages left" assertion
/// from pushing before `MaterialApp.router` attaches it.
Future<GoRouter> _pumpCompose(
  WidgetTester tester, {
  required IJournalRepository repository,
  JournalEntry? entry,
}) async {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            const Scaffold(body: Text('home-route-placeholder')),
      ),
      GoRoute(
        path: Routes.journalCompose,
        // Both blocs are ancestors in production (the Home ShellRoute owns
        // JournalListBloc); the screen tells the list to refresh after a
        // successful save, so the harness has to supply it too.
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<JournalComposeBloc>(
              create: (_) =>
                  JournalComposeBloc(repository, FakeAnalyticsService()),
            ),
            BlocProvider<JournalListBloc>(
              create: (_) => JournalListBloc(repository),
            ),
          ],
          child: JournalComposeScreen(entry: entry),
        ),
      ),
      GoRoute(
        path: Routes.journalPin,
        builder: (context, state) =>
            const Scaffold(body: Text('pin-route-placeholder')),
      ),
    ],
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  router.push(Routes.journalCompose);
  await tester.pumpAndSettle();
  return router;
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({this.createResult, this.createError});

  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  final JournalEntry? createResult;
  final AppFailure? createError;

  int createCalls = 0;
  int updateCalls = 0;
  String? updatedTitle;

  @override
  Future<JournalEntry> createEntry({
    required String body,
    String? title,
  }) async {
    createCalls++;
    if (createError != null) throw createError!;
    return createResult ?? _entry(body: body, title: title ?? '');
  }

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) async {
    updateCalls++;
    updatedTitle = title;
    return _entry(body: body, title: title ?? '');
  }

  @override
  Future<void> deleteEntry(String id) async {}

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  // Reached after a successful save: the screen asks the list to refresh.
  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => const JournalEntryPage(
    entries: [],
    page: 1,
    limit: 20,
    total: 0,
    totalPages: 0,
    hasNextPage: false,
    hasPrevPage: false,
  );

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) => throw UnimplementedError();

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<JournalPinStatus> getPinStatus() {
    throw UnimplementedError();
  }

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) {
    throw UnimplementedError();
  }
}
