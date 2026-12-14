import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_credits_sheet.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_explore_sheet.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../visual/ui_evidence_capture.dart';

const _creditsEvidence = ValueKey('film.creditsEvidence');
const _exploreEvidence = ValueKey('film.exploreEvidence');

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('Film credits use a fixed close control and fit their content', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844)
      ..padding = const FakeViewPadding(top: 44, bottom: 34);
    addTearDown(tester.view.reset);
    final count = ValueNotifier(1);
    addTearDown(count.dispose);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => RepaintBoundary(
          key: _creditsEvidence,
          child: MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('vi'),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              backgroundColor: Colors.black,
              body: Builder(
                builder: (context) => TextButton(
                  key: FilmKey.imageInformation,
                  onPressed: () => AppBottomSheet.show<void>(
                    context: context,
                    builder: (_) => ValueListenableBuilder(
                      valueListenable: count,
                      builder: (_, length, _) => FilmCreditsSheet(
                        key: FilmKey.creditsSheet,
                        entries: [
                          for (var i = 0; i < length; i++)
                            {
                              'title': 'Mặt Trời ${i + 1}',
                              'creator': 'NASA',
                              'license': 'Public domain',
                              'sourceUrl': 'https://example.test/source',
                              'licenseUrl': 'https://example.test/license',
                            },
                        ],
                      ),
                    ),
                  ),
                  child: const Text('Thông tin hình ảnh'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(FilmKey.imageInformation));
    await tester.pumpAndSettle();
    final sheet = find.byKey(FilmKey.creditsSheet);
    final close = find.byKey(FilmKey.creditsClose);
    final list = find.byKey(FilmKey.creditsList);
    expect(find.byKey(FilmKey.creditsTitle), findsOneWidget);
    expect(close.hitTestable(), findsOneWidget);
    final short = tester.getSize(sheet).height;
    expect(short, lessThan(260));
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _creditsEvidence,
        screen: 'film-image-information',
        state: 'short-credits',
        locale: 'vi',
        theme: 'western',
      ),
    );
    count.value = 25;
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, greaterThan(short));
    final closeBeforeScroll = tester.getTopLeft(close);
    await tester.fling(list, const Offset(0, -1000), 2500);
    await tester.pumpAndSettle();
    expect(close.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(close), closeBeforeScroll);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Explore fits short lists and scrolls when the list grows', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
    final count = ValueNotifier(1);
    final commands = <(FilmAction, Object?)>[];
    addTearDown(count.dispose);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => RepaintBoundary(
          key: _exploreEvidence,
          child: MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('vi'),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              backgroundColor: Colors.black,
              body: ValueListenableBuilder(
                valueListenable: count,
                builder: (_, length, _) => FilmExploreSheet(
                  state: FilmUiState({
                    'overviewFilm': true,
                    'playStatus': 'ready',
                    'labels': {'close': 'Đóng'},
                    'groups': [
                      {
                        'title': 'Hành tinh',
                        'entries': [
                          for (var index = 0; index < length; index++)
                            {
                              'id': 'aspect-$index',
                              'title': 'Bài đọc ${index + 1}',
                              'description':
                                  'Xem các vị trí trong lá số của bạn',
                            },
                        ],
                      },
                    ],
                  }),
                  action: (action, [value]) => commands.add((action, value)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final sheet = find.byKey(FilmKey.exploreSheet);
    final list = find.byKey(FilmKey.exploreList);
    final heading = find.byKey(FilmKey.exploreFirstGroupTitle);
    final firstReading = find.byKey(FilmKey.readingEntry('aspect-0'));
    final close = find.byKey(FilmKey.exploreClose);
    final corners = tester.widget<Material>(sheet).borderRadius!;
    expect(
      corners.resolve(TextDirection.ltr).bottomLeft.x,
      closeTo(21.48, 0.1),
    );
    expect(
      tester.getTopLeft(firstReading).dy - tester.getBottomLeft(heading).dy,
      16,
    );
    expect(find.byKey(FilmKey.exploreOverviewFilm), findsNothing);
    await tester.tap(firstReading);
    await tester.tap(close);
    expect(commands, [
      (FilmAction.reading, 'aspect-0'),
      (FilmAction.readings, false),
    ]);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _exploreEvidence,
        screen: 'film-explore',
        state: 'after-compact',
        locale: 'vi',
        theme: 'western',
      ),
    );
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
    final fixedClose = tester.getTopLeft(close);
    await tester.fling(list, const Offset(0, -2400), 4200);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(close), fixedClose);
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
