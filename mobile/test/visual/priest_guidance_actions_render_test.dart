import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:lifelight/common/widgets/keys/app_ask_priest_button_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';

import '../presentation/nav_chart/life_map_house_detail_screen_test.dart'
    show houseDetailFixture;
import '../presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen_test.dart'
    show vedicSunFixture;
import '../support/fake_life_map_basic_info_repository.dart';
import 'ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  for (final section in ['component', 'house', 'planet']) {
    testWidgets('renders $section Priest guidance action', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(780, 1688);
      addTearDown(tester.view.reset);
      final info = LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository());
      addTearDown(info.close);
      final content = switch (section) {
        'house' => const LifeMapHouseDetailScreen(detail: houseDetailFixture),
        'planet' => const LifeMapPlanetDetailScreen(detail: vedicSunFixture),
        _ => const AppAskPriestButton.guidance(
          label: 'Ask The Priest',
          description:
              'Ask about your Personalized Calendar and receive '
              'guidance from the Priest',
          onPressed: _noop,
          actionKey: AppAskPriestButtonKey.action,
          descriptionKey: AppAskPriestButtonKey.description,
        ),
      };
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider.value(
              value: info,
              child: section == 'component'
                  ? Scaffold(
                      body: Center(
                        child: SizedBox(
                          width: 358,
                          child: RepaintBoundary(
                            key: AppAskPriestButtonKey.captureBoundary,
                            child: content,
                          ),
                        ),
                      ),
                    )
                  : RepaintBoundary(
                      key: AppAskPriestButtonKey.captureBoundary,
                      child: content,
                    ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final root = tester.element(
          find.byKey(AppAskPriestButtonKey.captureBoundary),
        );
        final images = <ImageProvider>[];
        void collect(Element element) {
          final widget = element.widget;
          if (widget is Image) images.add(widget.image);
          element.visitChildren(collect);
        }

        collect(root);
        for (final image in images) {
          await precacheImage(image, root).timeout(const Duration(seconds: 5));
        }
      });
      await tester.pumpAndSettle();
      if (section != 'component') {
        await tester.ensureVisible(
          find.byKey(
            section == 'house'
                ? ChartKey.housePriestDescription
                : ChartKey.planetPriestDescription,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          AppAskPriestButtonKey.captureBoundary,
          screen: '$section-priest-guidance',
          state: 'wide-action-caption',
          locale: 'en',
          theme: 'western',
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}

void _noop() {}
