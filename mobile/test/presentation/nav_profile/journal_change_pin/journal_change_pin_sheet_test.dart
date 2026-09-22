import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_sheet.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

final _wrongCurrentPin = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'wrong_current_pin'}),
  ),
);

/// Taps a full 6-digit PIN on the rendered keypad.
Future<void> _tapPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.byKey(NavProfileKey.changePinDigit(int.parse(digit))));
    await tester.pump();
  }
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 1400);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('walks the three steps and reports the change', (tester) async {
    var changed = false;
    final repo = _FakeJournalRepository();
    await _pumpSheet(tester, repo: repo, onChanged: () => changed = true);

    // Step 1 of 3 — the label tracks the step, so it is the behavioural proof
    // that the sheet advanced rather than a key merely existing.
    final l10n = _l10nOf(tester);
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinCurrentStep,
    );

    await _tapPin(tester, '123456');
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinNewStep,
    );

    await _tapPin(tester, '654321');
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinConfirmStep,
    );

    await _tapPin(tester, '654321');
    await tester.pumpAndSettle();

    expect(repo.changePinCalls, [('123456', '654321', '654321')]);
    expect(changed, isTrue);
  });

  testWidgets('shows the mismatch error and returns to the new-PIN step', (
    tester,
  ) async {
    final repo = _FakeJournalRepository();
    await _pumpSheet(tester, repo: repo);

    await _tapPin(tester, '123456');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '000000');
    await tester.pump();

    final l10n = _l10nOf(tester);
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinError)).data,
      l10n.journalChangePinMismatchError,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinNewStep,
    );
    expect(repo.changePinCalls, isEmpty);
  });

  testWidgets('shows the wrong-current-PIN error from the backend', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(changePinError: _wrongCurrentPin);
    await _pumpSheet(tester, repo: repo);

    await _tapPin(tester, '000000');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '654321');
    await tester.pumpAndSettle();

    final l10n = _l10nOf(tester);
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinError)).data,
      l10n.journalChangePinWrongCurrentError,
    );
    // Back to step 1: a refused attempt retains nothing.
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinCurrentStep,
    );
  });

  testWidgets('the forgot-PIN link reports out to the caller', (tester) async {
    var forgot = false;
    await _pumpSheet(
      tester,
      repo: _FakeJournalRepository(),
      onForgotPin: () => forgot = true,
    );

    await tester.tap(find.byKey(NavProfileKey.changePinForgotButton));
    await tester.pump();

    expect(forgot, isTrue);
  });
}

AppLocalizations _l10nOf(WidgetTester tester) => AppLocalizations.of(
  tester.element(find.byKey(NavProfileKey.changePinSheet)),
)!;

Future<void> _pumpSheet(
  WidgetTester tester, {
  required _FakeJournalRepository repo,
  VoidCallback? onChanged,
  VoidCallback? onForgotPin,
}) async {
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider<JournalChangePinBloc>(
              create: (_) => JournalChangePinBloc(repo),
              child: JournalChangePinSheet(
                onChanged: onChanged ?? () {},
                onForgotPin: onForgotPin ?? () {},
                onLocked: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({this.changePinError});

  final ApiException? changePinError;
  final changePinCalls = <(String, String, String)>[];

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) async {
    changePinCalls.add((currentPin, newPin, confirmNewPin));
    if (changePinError != null) throw changePinError!;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) => throw UnimplementedError();

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> createEntry({required String body, String? title}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();
}
