import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_explore_sheet.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Explore fits short lists and scrolls when the list grows', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
    final count = ValueNotifier(1);
    addTearDown(count.dispose);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: count,
              builder: (_, length, _) => FilmExploreSheet(
                state: FilmUiState({
                  'labels': {'aspects': 'Aspects', 'close': 'Close'},
                  'groups': [
                    {
                      'title': 'Aspects',
                      'entries': [
                        for (var index = 0; index < length; index++)
                          {
                            'id': 'aspect-$index',
                            'title': 'Jupiter aspects House ${index + 1}',
                            'description': 'Jupiter → House ${index + 1}',
                          },
                      ],
                    },
                  ],
                }),
                action: (_, [_]) {},
                onTools: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final sheet = find.byKey(FilmKey.exploreSheet);
    final list = find.byKey(FilmKey.exploreList);
    final short = tester.getSize(sheet).height;
    expect(short, lessThan(300));
    expect(tester.getBottomLeft(sheet).dy, 844);
    expect(
      find.byKey(FilmKey.readingEntry('aspect-0')).hitTestable(),
      findsOne,
    );

    count.value = 40;
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, greaterThan(short));
    expect(tester.getTopLeft(sheet).dy, greaterThanOrEqualTo(44));
    await tester.fling(list, const Offset(0, -2400), 4200);
    await tester.pumpAndSettle();
    expect(
      find.byKey(FilmKey.readingEntry('aspect-0')).hitTestable(),
      findsNothing,
    );

    count.value = 1;
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, lessThan(short));
    expect(
      find.byKey(FilmKey.readingEntry('aspect-0')).hitTestable(),
      findsOne,
    );
    expect(tester.takeException(), isNull);
  });
}
