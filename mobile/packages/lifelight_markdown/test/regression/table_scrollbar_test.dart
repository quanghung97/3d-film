import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

// Reuse the owning app's shared component keys for this workspace regression.
// ignore: avoid_relative_lib_imports
import '../../../../lib/common/widgets/keys/app_markdown_key.dart';
import '../../../../test/support/markdown_table_expectations.dart';

const _wide =
    '| aaaaaaaaaaaaaaa | bbbbbbbbbbbbbbb | ccccccccccccccc |\n'
    '|---|---|---|\n'
    '| 111111111111111 | 222222222222222 | 333333333333333 |';

void main() {
  for (final platform in TargetPlatform.values) {
    for (final incremental in [true, false]) {
      testWidgets('$platform tables fit without scrolling: $incremental', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: platform),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 200,
                  child: LifelightMarkdown(
                    _wide,
                    key: AppMarkdownKey.body,
                    incremental: incremental,
                  ),
                ),
              ),
            ),
          ),
        );
        expectMarkdownTablesFit(
          tester,
          AppMarkdownKey.body,
          expectWrappedText: true,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('identical tables fit together without scroll state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SingleChildScrollView(
          child: SizedBox(
            width: 200,
            child: LifelightMarkdown(
              '$_wide\n\n$_wide',
              key: AppMarkdownKey.body,
            ),
          ),
        ),
      ),
    );
    expectMarkdownTablesFit(
      tester,
      AppMarkdownKey.body,
      expectWrappedText: true,
    );
    expect(tester.takeException(), isNull);
  });
}
