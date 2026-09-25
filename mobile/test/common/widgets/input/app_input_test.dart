import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/common/widgets/keys/app_input_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  for (final type in AppInputType.values) {
    testWidgets('renders $type without exception', (tester) async {
      await tester.pumpWidget(_harness(AppInput(type: type)));
      await tester.pumpAndSettle();

      expect(find.byKey(AppInputKey.field), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a read-only field reports taps without taking the keyboard', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        AppInput(
          type: AppInputType.calendar,
          readOnly: true,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byKey(AppInputKey.field));
    expect(field.readOnly, isTrue);

    await tester.tap(find.byKey(AppInputKey.field));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('stays editable by default', (tester) async {
    await tester.pumpWidget(_harness(const AppInput()));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(AppInputKey.field)).readOnly,
      isFalse,
    );
  });

  testWidgets('shows the placeholder when empty', (tester) async {
    await tester.pumpWidget(
      _harness(const AppInput(placeholder: '28 / 09 / 1996')),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byKey(AppInputKey.field));
    expect(field.decoration!.hintText, '28 / 09 / 1996');
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders and updates its initial value', (tester) async {
    await tester.pumpWidget(_harness(const AppInput(initialValue: 'Linh')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(AppInputKey.field)).controller?.text,
      'Linh',
    );

    await tester.pumpWidget(_harness(const AppInput(initialValue: 'Mai')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(AppInputKey.field)).controller?.text,
      'Mai',
    );
  });

  testWidgets('accepts typed text and reports it', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(_harness(AppInput(onChanged: changes.add)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(AppInputKey.field), 'Ha Noi');
    await tester.pumpAndSettle();

    expect(changes.last, 'Ha Noi');
    expect(tester.takeException(), isNull);
  });

  testWidgets('unfocuses when tapping outside the field', (tester) async {
    await tester.pumpWidget(
      _harness(
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppInput(placeholder: 'Your name'),
              GestureDetector(
                key: const ValueKey<String>('input.outside'),
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: const SizedBox(height: 80, width: 100),
              ),
            ],
          ),
        ),
      ),
    );

    final field = find.byKey(AppInputKey.field);
    await tester.tap(field);
    await tester.pump();
    final focusedNode = tester.binding.focusManager.primaryFocus;
    expect(focusedNode, isNotNull);

    await tester.tap(find.byKey(const ValueKey<String>('input.outside')));
    await tester.pump();

    expect(focusedNode!.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled input rejects input and dims its background', (
    tester,
  ) async {
    late Color disabledBackground;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            disabledBackground = context.appColors.input.disabledBackground;
            return const AppInput(enabled: false);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byKey(AppInputKey.field));
    expect(field.enabled, isFalse);
    expect(field.decoration!.fillColor, disabledBackground);
    expect(tester.takeException(), isNull);
  });

  testWidgets('enabled input uses the standard input background', (
    tester,
  ) async {
    late Color background;
    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            background = context.appColors.input.background;
            return const AppInput();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byKey(AppInputKey.field));
    expect(field.decoration!.fillColor, background);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no input type renders a border', (tester) async {
    for (final type in AppInputType.values) {
      await tester.pumpWidget(_harness(AppInput(type: type)));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byKey(AppInputKey.field));
      final border = field.decoration!.enabledBorder;
      expect(
        border is OutlineInputBorder ? border.borderSide.width : 0.0,
        0.0,
        reason: '$type should render no visible border',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar and time render a trailing icon; text does not', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppInput(type: AppInputType.calendar)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppInputKey.trailingIcon), findsOneWidget);

    await tester.pumpWidget(_harness(const AppInput(type: AppInputType.time)));
    await tester.pumpAndSettle();
    expect(find.byKey(AppInputKey.trailingIcon), findsOneWidget);

    await tester.pumpWidget(_harness(const AppInput()));
    await tester.pumpAndSettle();
    expect(find.byKey(AppInputKey.trailingIcon), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('textarea shows a live character counter', (tester) async {
    await tester.pumpWidget(
      _harness(const AppInput(type: AppInputType.textarea, maxLength: 250)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppInputKey.counter)).data,
      '0/250 characters',
    );

    await tester.enterText(find.byKey(AppInputKey.field), 'Sinh vao buoi trua');
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppInputKey.counter)).data,
      '18/250 characters',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('localizes the textarea character counter', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppInput(type: AppInputType.textarea, maxLength: 250),
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppInputKey.counter)).data,
      '0/250 ký tự',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('textarea blocks typing past maxLength', (tester) async {
    await tester.pumpWidget(
      _harness(const AppInput(type: AppInputType.textarea, maxLength: 5)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(AppInputKey.field), '123456789');
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(AppInputKey.field)).controller?.text,
      '12345',
    );
    expect(
      tester.widget<Text>(find.byKey(AppInputKey.counter)).data,
      '5/5 characters',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('accepts a counterKey override so two textareas can coexist', (
    tester,
  ) async {
    const counterKeyA = ValueKey<String>('input.counterA');
    const counterKeyB = ValueKey<String>('input.counterB');
    await tester.pumpWidget(
      _harness(
        const Column(
          children: [
            AppInput(
              type: AppInputType.textarea,
              maxLength: 250,
              counterKey: counterKeyA,
            ),
            AppInput(
              type: AppInputType.textarea,
              maxLength: 250,
              counterKey: counterKeyB,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(counterKeyA), findsOneWidget);
    expect(find.byKey(counterKeyB), findsOneWidget);
    expect(find.byKey(AppInputKey.counter), findsNothing);
  });

  testWidgets('non-textarea types show no counter', (tester) async {
    await tester.pumpWidget(_harness(const AppInput(maxLength: 250)));
    await tester.pumpAndSettle();

    expect(find.byKey(AppInputKey.counter), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('textarea is multi-line, other types are single-line', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const AppInput(type: AppInputType.textarea)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byKey(AppInputKey.field)).maxLines,
      greaterThan(1),
    );

    await tester.pumpWidget(_harness(const AppInput()));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(AppInputKey.field)).maxLines, 1);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child, {Locale locale = const Locale('en')}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
