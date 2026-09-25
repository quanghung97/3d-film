import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card.dart';

void main() {
  testWidgets('renders the headline, interpretation, and window', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitCard('moon')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTitle('moon'))).data,
      'Moon in Rohini',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardSubtitle('moon'))).data,
      'Emotional abundance & harmony',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTiming('moon'))).data,
      'Active next 14h',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keys each card by its own transit id', (tester) async {
    await tester.pumpWidget(
      _harness(
        children: [
          HomeTransitCard(
            cardKey: HomeKey.transitCard('moon'),
            titleKey: HomeKey.transitCardTitle('moon'),
            subtitleKey: HomeKey.transitCardSubtitle('moon'),
            timingKey: HomeKey.transitCardTiming('moon'),
            title: 'Moon in Rohini',
            subtitle: 'Emotional abundance & harmony',
            timing: 'Active next 14h',
          ),
          HomeTransitCard(
            cardKey: HomeKey.transitCard('venus'),
            titleKey: HomeKey.transitCardTitle('venus'),
            subtitleKey: HomeKey.transitCardSubtitle('venus'),
            timingKey: HomeKey.transitCardTiming('venus'),
            title: 'Venus in Ashlesha',
            subtitle: 'Tender negotiation',
            timing: 'Active next 6h',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitCard('moon')), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('venus')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTitle('venus'))).data,
      'Venus in Ashlesha',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a long interpretation inside the card', (tester) async {
    await tester.pumpWidget(
      _harness(
        children: [
          HomeTransitCard(
            cardKey: HomeKey.transitCard('moon'),
            titleKey: HomeKey.transitCardTitle('moon'),
            subtitleKey: HomeKey.transitCardSubtitle('moon'),
            timingKey: HomeKey.transitCardTiming('moon'),
            title: 'Moon in Rohini',
            subtitle:
                'Emotional abundance and harmony across every waking hour of '
                'this unusually long and rather over-described transit window',
            timing: 'Active next 14h',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

Widget _harness({List<Widget>? children}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children:
              children ??
              [
                HomeTransitCard(
                  cardKey: HomeKey.transitCard('moon'),
                  titleKey: HomeKey.transitCardTitle('moon'),
                  subtitleKey: HomeKey.transitCardSubtitle('moon'),
                  timingKey: HomeKey.transitCardTiming('moon'),
                  title: 'Moon in Rohini',
                  subtitle: 'Emotional abundance & harmony',
                  timing: 'Active next 14h',
                ),
              ],
        ),
      ),
    ),
  ),
);
