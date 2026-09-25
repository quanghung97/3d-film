import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/component_audit/component_audit_screen.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';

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
  'appToast',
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
      // The waiting state is the only one with no revealed text yet, so it
      // is the only place the waiting dots/caret render alone.
      expect(find.byKey(AppStreamingMarkdownKey.caret), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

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
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const ComponentAuditScreen(),
  ),
);
