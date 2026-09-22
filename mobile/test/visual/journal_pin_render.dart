// Visual-capture harness for the Flow G journal PIN handoff: renders one gate
// state to a PNG at the Figma canvas size so it can be diffed against the
// Figma export.
//
//   flutter test test/visual/journal_pin_render.dart --dart-define=pinScreen=setPin
//
// Writes .ui-workspace/journal-flow-g/app_screenshots/<node>.png at 780x1688 —
// the same 390x844 @2x the reference exports use, so compare_screenshots.py
// can diff them without rescaling either side.
//
// The screen is driven through the REAL JournalGateBloc, reaching each state
// the way the app does (the startup probe's outcome selects the state), so a
// capture cannot show a combination the state machine would never produce.
//
// Not an acceptance test: behaviour lives in test/presentation/nav_journal/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import '../core/analytics/fake_analytics_service.dart';

const _boundary = ValueKey<String>('journalPin.captureBoundary');

/// Figma node ids (audit §1.1) used as output filenames, so each capture sits
/// next to the reference it is compared with.
const _nodeFor = <String, String>{
  'setPin': '860_9050',
  'confirmPin': '860_9124',
  'enterPin': '860_8765',
  'locked': '325_3072',
  'forgotPin': '331_9715',
};

ApiException _errorWith(String code, [Map<String, dynamic> meta = const {}]) =>
    ApiException.fromResponse(
      ApiResponse<dynamic>(
        success: false,
        message: '',
        error: ApiError(code: code, meta: meta),
      ),
    );

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the selected PIN screen to a PNG', (tester) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    // The full design canvas: ScreenUtil's `.r` takes the min of the width and
    // height scale factors, so a short viewport silently shrinks every padding
    // and makes the capture disagree with the real app.
    view.physicalSize = const Size(390 * 2, 844 * 2);
    // The screens wrap their content in SafeArea, and the Figma frames budget
    // for the same chrome: a 44dp status bar and a 34dp home indicator. With
    // no padding configured the test view reports zero insets, SafeArea
    // subtracts nothing, and every element sits 44dp higher than the design.
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetViewPadding();
      view.resetPadding();
    });

    const screen = String.fromEnvironment('pinScreen', defaultValue: 'setPin');

    // Each screen is reached by the probe outcome that produces it, exactly as
    // `_onStarted` branches on the wire contract.
    final probeError = switch (screen) {
      'setPin' || 'confirmPin' => _errorWith('VAL-001', const {
        'reason': 'journal_pin_required',
      }),
      'enterPin' || 'forgotPin' => _errorWith('AUTH-013'),
      'locked' => _errorWith('AUTH-004', {
        'lockedUntil': DateTime.now()
            .toUtc()
            .add(const Duration(hours: 2, minutes: 47))
            .toIso8601String(),
      }),
      _ => throw ArgumentError('unknown pinScreen: $screen'),
    };

    final bloc = JournalGateBloc(
      _StubJournalRepository(probeError),
      _UnusedSocialAuthService(),
      _UnusedAuthRepository(),
      AuthBloc(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      ),
      LocalAuthSessionStore(_InMemorySecureStore()),
      FakeAnalyticsService(),
    );
    addTearDown(bloc.close);

    bloc.add(const JournalGateEvent.started());
    await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

    if (screen == 'confirmPin') {
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
    }
    if (screen == 'forgotPin') {
      bloc.add(const JournalGateEvent.forgotPinRequested());
      await bloc.stream.firstWhere((s) => s is JournalGateReauth);
    }

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          // The screens read copy through the context-free `l10n` getter,
          // which resolves AppLocalizations from the root navigator — without
          // this key that lookup throws and the capture records Flutter's red
          // error screen instead of the UI.
          navigatorKey: rootNavigatorKey,
          home: RepaintBoundary(
            key: _boundary,
            child: BlocProvider<JournalGateBloc>.value(
              value: bloc,
              child: const JournalPinScreen(),
            ),
          ),
        ),
      ),
    );

    // Image and SVG decoding resolve asynchronously off the test's fake async
    // zone. `runAsync` lets those real futures actually complete — without it
    // the background artwork never decodes and the capture shows text on bare
    // white instead of the full-bleed art. pumpAndSettle is not an option:
    // the locked screen's 1s countdown means there is never a quiet frame.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        final image = element.widget as Image;
        await precacheImage(image.image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = boundary.toImageSync(pixelRatio: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    // Undisposed images keep the test binding alive to its timeout.
    image.dispose();

    final file = File(
      '../.ui-workspace/journal-flow-g/app_screenshots/${_nodeFor[screen]}.png',
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());

    expect(file.existsSync(), isTrue);

    // The SVG cache retains decoded pictures past the test, which otherwise
    // keeps the binding alive until the timeout.
    svg.cache.clear();
  });
}

final class _StubJournalRepository implements IJournalRepository {
  _StubJournalRepository(this._probeError);

  final ApiException _probeError;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) => Future<JournalEntryPage>.error(_probeError);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _InMemorySecureStore implements SecureStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
