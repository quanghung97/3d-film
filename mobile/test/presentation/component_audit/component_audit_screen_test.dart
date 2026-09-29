import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/component_audit/component_audit_screen.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';
import '../../support/test_auth_bloc.dart';

/// Every component the gallery is expected to catalogue. Kept here so adding a
/// shared widget without listing it in the gallery fails a test rather than
/// silently leaving the component un-auditable.
const _expectedEntries = <String>[
  'appButton',
  'appCheckbox',
  'appChip',
  'appInput',
  'appCardSelect',
  'appCardSelectOption',
  'appLifemapCta',
  'appBottomNav',
  'appSearchIcon',
  'appBtnBg',
  'appCardBg',
  'appDialogBg',
  'appParchmentSheet',
  'appSegmentedProgress',
  'appMessageBubble',
  'appStreamingMarkdown',
  'appStreamingMarkdownV2',
  'conversationMessageStates',
  'appToast',
  'homeTransitOverview',
  'notificationCard',
  'synastryReadingKootaRow',
  'synastryReadingKootaPanel',
  'synastryReadingDividerOrnament',
  'synastryDashaTimelineCard',
  'synastryReadingTightConjunctionsCard',
  'synastryReadingOverviewCard',
  'synastryReadingHeader',
  'synastryReadingKootaCard',
  'synastryReadingNarrative',
];

void main() {
  /// The default 800x600 test surface is neither phone-shaped nor the canvas
  /// these components are designed against, so pin it to the design size.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('lists every catalogued component', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (final id in _expectedEntries) {
      // `continuous: true` keeps one gesture down across every drag step in
      // this call, instead of releasing (and re-gripping) between steps.
      // With the gallery now 20+ entries deep, a released drag lets bouncing
      // scroll physics fling past a short row before the next check runs,
      // so `dragUntilVisible` overshoots straight to the list end and never
      // finds it.
      await tester.scrollUntilVisible(
        find.byKey(ComponentAuditKey.entry(id)),
        200,
        continuous: true,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.list),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(ComponentAuditKey.entry(id)),
        findsOneWidget,
        reason: '$id should be listed in the component audit',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists both streaming markdown versions for comparison', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final v1Entry = find.byKey(ComponentAuditKey.entry('appStreamingMarkdown'));
    await tester.scrollUntilVisible(
      v1Entry,
      200,
      continuous: true,
      scrollable: find.descendant(
        of: find.byKey(ComponentAuditKey.list),
        matching: find.byType(Scrollable),
      ),
    );

    expect(v1Entry, findsOneWidget);
    final v2Entry = find.byKey(
      ComponentAuditKey.entry('appStreamingMarkdownV2'),
    );
    await _dragToKeyedScroll(tester, v2Entry, ComponentAuditKey.list);
    expect(
      v2Entry,
      findsOneWidget,
      reason: 'V2 should be available beside V1 for direct comparison',
    );
  });

  testWidgets('V2 audit compares custom styles, streaming dots, and retry', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    final v2Entry = find.byKey(
      ComponentAuditKey.entry('appStreamingMarkdownV2'),
    );
    await _dragToKeyedScroll(tester, v2Entry, ComponentAuditKey.list);
    expect(v2Entry, findsOneWidget);
    await tester.tap(v2Entry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final waitingPreview = find.byKey(
      ComponentAuditKey.statePreview('Waiting for the first chunk'),
    );
    await _dragToKeyedScroll(
      tester,
      waitingPreview,
      ComponentAuditKey.detailBody,
    );
    expect(
      find.descendant(
        of: waitingPreview,
        matching: find.byKey(AppStreamingMarkdownV2Key.waitingLabel),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: waitingPreview,
        matching: find.byKey(AppStreamingMarkdownV2Key.caret),
      ),
      findsOneWidget,
    );

    final stylePreview = find.byKey(
      ComponentAuditKey.statePreview('Custom assistant styles'),
    );
    await _dragToKeyedScroll(
      tester,
      stylePreview,
      ComponentAuditKey.detailBody,
    );
    expect(
      find.descendant(
        of: stylePreview,
        matching: find.byKey(AppStreamingMarkdownV2Key.body),
      ),
      findsOneWidget,
    );

    final errorPreview = find.byKey(
      ComponentAuditKey.statePreview('Error: retry'),
    );
    await _dragToKeyedScroll(
      tester,
      errorPreview,
      ComponentAuditKey.detailBody,
    );
    final retry = find.descendant(
      of: errorPreview,
      matching: find.byKey(AppStreamingMarkdownV2Key.errorRetry),
    );
    expect(retry, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final id in _expectedEntries) {
    testWidgets('opens $id and renders its states without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      final entry = find.byKey(ComponentAuditKey.entry(id));
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.list),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(ComponentAuditKey.detailBody), findsOneWidget);
      // A RenderFlex overflow surfaces here as a caught framework exception.
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'streaming markdown audit shows waiting, inline and finished states',
    (tester) async {
      await tester.pumpWidget(_harness());
      final entry = find.byKey(ComponentAuditKey.entry('appStreamingMarkdown'));
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.list),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(ComponentAuditKey.stateGroup('Waiting for the first chunk')),
        findsOneWidget,
      );
      expect(
        find.byKey(ComponentAuditKey.stateGroup('Streaming: short line')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          ComponentAuditKey.stateGroup('Streaming: wrapped and formatted'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(ComponentAuditKey.stateGroup('Finished')),
        findsOneWidget,
      );
      expect(find.byKey(AppStreamingMarkdownKey.waitingLabel), findsOneWidget);
      expect(find.byKey(AppStreamingMarkdownKey.caret), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'conversation message audit covers delivery and assistant failure states',
    (tester) async {
      await tester.pumpWidget(_harness());
      final entry = find.byKey(
        ComponentAuditKey.entry('conversationMessageStates'),
      );
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.list),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      for (final label in const [
        'User: sending',
        'User: send failed',
        'Assistant: waiting',
        'Assistant: streaming markdown',
        'Assistant: completed markdown',
        'Assistant: failed before content',
        'Assistant: failed with partial markdown',
        'Assistant V2: waiting for the first chunk',
        'Assistant V2: streaming markdown',
        'Assistant V2: completed markdown',
        'Assistant V2: failed before content',
      ]) {
        final stateGroup = find.byKey(ComponentAuditKey.stateGroup(label));
        final scrollable = find.descendant(
          of: find.byKey(ComponentAuditKey.detailBody),
          matching: find.byType(Scrollable),
        );
        expect(scrollable, findsOneWidget);
        await tester.scrollUntilVisible(
          stateGroup,
          200,
          scrollable: scrollable,
        );
        expect(stateGroup, findsOneWidget);
      }
      final v2Streaming = find.byKey(
        ComponentAuditKey.statePreview('Assistant V2: streaming markdown'),
      );
      await tester.scrollUntilVisible(
        v2Streaming,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.detailBody),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.descendant(
          of: v2Streaming,
          matching: find.byKey(AppStreamingMarkdownV2Key.body),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'overview card audit exercises the streaming narrative lifecycle, not '
    'a single half-baked snapshot',
    (tester) async {
      await tester.pumpWidget(_harness());
      final entry = find.byKey(
        ComponentAuditKey.entry('synastryReadingOverviewCard'),
      );
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.list),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final detailScrollable = find.descendant(
        of: find.byKey(ComponentAuditKey.detailBody),
        matching: find.byType(Scrollable),
      );
      for (final label in const [
        'Waiting for the first chunk',
        'Streaming: short line',
        'Streaming: long content',
        'Streaming: mid-markdown syntax',
        'Streaming: settled',
        'V2 narrative: waiting for the first chunk',
        'V2 narrative: streaming markdown',
        'V2 narrative: settled markdown',
      ]) {
        final stateGroup = find.byKey(ComponentAuditKey.stateGroup(label));
        await tester.scrollUntilVisible(
          stateGroup,
          200,
          scrollable: detailScrollable,
        );
        expect(
          stateGroup,
          findsOneWidget,
          reason: '$label should be one of the streaming lifecycle states',
        );
      }
      final v2Settled = find.byKey(
        ComponentAuditKey.statePreview('V2 narrative: settled markdown'),
      );
      await tester.scrollUntilVisible(
        v2Settled,
        200,
        scrollable: detailScrollable,
      );
      expect(
        find.descendant(
          of: v2Settled,
          matching: find.byKey(AppStreamingMarkdownV2Key.body),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home transit audit previews shimmer, rows, empty and failure', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    final entry = find.byKey(ComponentAuditKey.entry('homeTransitOverview'));
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.descendant(
        of: find.byKey(ComponentAuditKey.list),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    for (final label in const ['Loading', 'Loaded', 'Empty', 'Failure']) {
      final group = find.byKey(ComponentAuditKey.stateGroup(label));
      await tester.scrollUntilVisible(
        group,
        200,
        scrollable: find.descendant(
          of: find.byKey(ComponentAuditKey.detailBody),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(group);
      await tester.pump(const Duration(milliseconds: 100));
      expect(group, findsOneWidget);
      expect(find.byKey(ComponentAuditKey.statePreview(label)), findsOneWidget);
      if (label == 'Loading') {
        expect(
          find.descendant(
            of: find.byKey(ComponentAuditKey.statePreview(label)),
            matching: find.byKey(HomeKey.transitCardPlaceholder(0)),
          ),
          findsOneWidget,
        );
      }
      if (label == 'Loaded') {
        expect(
          find.descendant(
            of: find.byKey(ComponentAuditKey.statePreview(label)),
            matching: find.byKey(HomeKey.transitCard('audit-moon')),
          ),
          findsOneWidget,
        );
      }
      if (label == 'Empty' || label == 'Failure') {
        final message = tester.widget<Text>(
          find.descendant(
            of: find.byKey(ComponentAuditKey.statePreview(label)),
            matching: find.byKey(HomeKey.transitStatusMessage),
          ),
        );
        expect(
          message.data,
          label == 'Empty'
              ? 'No transits to show right now. Try loading again later.'
              : "We couldn't load the transit overview. Please try again.",
        );
        expect(
          find.descendant(
            of: find.byKey(ComponentAuditKey.statePreview(label)),
            matching: find.byKey(HomeKey.transitRetryButton),
          ),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    }
  }, timeout: const Timeout(Duration(seconds: 15)));

  testWidgets('notification audit shows unread and opened notice cards', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    final entry = find.byKey(ComponentAuditKey.entry('notificationCard'));
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.descendant(
        of: find.byKey(ComponentAuditKey.list),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final scrollable = find.descendant(
      of: find.byKey(ComponentAuditKey.detailBody),
      matching: find.byType(Scrollable),
    );
    for (final label in const ['Unread', 'Opened']) {
      final group = find.byKey(ComponentAuditKey.stateGroup(label));
      await tester.scrollUntilVisible(group, 200, scrollable: scrollable);
      expect(
        find.byKey(NotificationKey.turnItem('audit-$label')),
        findsOneWidget,
      );
      expect(
        find.byKey(NotificationKey.turnUnreadDot('audit-$label')),
        label == 'Unread' ? findsOneWidget : findsNothing,
      );
    }
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 15)));

  testWidgets('notification audit can open a real notice detail', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    final entry = find.byKey(ComponentAuditKey.entry('notificationCard'));
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.descendant(
        of: find.byKey(ComponentAuditKey.list),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byKey(ComponentAuditKey.detailBody), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(ComponentAuditKey.stateGroup('Unread')),
      200,
      scrollable: find.descendant(
        of: find.byKey(ComponentAuditKey.detailBody),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(
      find.byKey(NotificationKey.turnItem('audit-Unread')),
    );
    await tester.pump();
    await tester.tap(find.byKey(NotificationKey.turnItem('audit-Unread')));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(NotificationKey.detailTitle)).data,
      'Synastry reading ready',
    );
    await tester.ensureVisible(find.byKey(NotificationKey.detailCloseButton));
    await tester.pump();
    await tester.tap(find.byKey(NotificationKey.detailCloseButton));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsNothing);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 15)));

  testWidgets('backdrop toggle switches the detail page ground', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    Future<Color?> detailBackground() async {
      final entry = find.byKey(ComponentAuditKey.entry('appButton'));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      final scaffold = tester.widget<Scaffold>(
        find.ancestor(
          of: find.byKey(ComponentAuditKey.detailBody),
          matching: find.byType(Scaffold),
        ),
      );
      final color = scaffold.backgroundColor;
      await tester.pageBack();
      await tester.pumpAndSettle();
      return color;
    }

    final light = await detailBackground();
    await tester.tap(find.byKey(ComponentAuditKey.backdropToggle));
    await tester.pumpAndSettle();
    final dark = await detailBackground();

    expect(dark, isNot(light));
    expect(tester.takeException(), isNull);
  });

  testWidgets('state preview uses a contrasting frame surface', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ComponentAuditKey.entry('appButton')));
    await tester.pumpAndSettle();

    final preview = find.byKey(
      ComponentAuditKey.statePreview('Variant: primary'),
    );
    expect(preview, findsOneWidget);
    final decoration = tester.widget<DecoratedBox>(preview).decoration;
    final colors = AppTheme.western.extension<AppColors>()!;
    expect((decoration as BoxDecoration).color, colors.surface.frame);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => BlocProvider<AuthBloc>(
    create: (_) => TestAuthBloc(),
    child: MaterialApp(
      theme: AppTheme.western,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ComponentAuditScreen(),
    ),
  ),
);

Future<void> _dragToKeyedScroll(
  WidgetTester tester,
  Finder target,
  Key scrollKey,
) async {
  for (var attempt = 0; attempt < 20 && target.evaluate().isEmpty; attempt++) {
    await tester.drag(find.byKey(scrollKey), const Offset(0, -180));
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (target.evaluate().isNotEmpty) {
    await tester.ensureVisible(target);
    await tester.pump();
  }
}
