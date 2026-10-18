// Controlled Synastry timeline fixture: production widgets, no network.
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';

void main() => runApp(
  ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.western,
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.appColors.bg.scaffold,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SynastryDashaTimelineCard(
                timeline: SynastryDashaTimeline(
                  windowPreset: SynastryWindowPreset.threeYears,
                  granularity: SynastryDashaGranularity.year,
                  anchorDate: '2027-01-01',
                  from: '2026-01-01',
                  to: '2028-01-01',
                  points: [
                    for (final (date, tag, meaning) in const [
                      (
                        '2027-01-01',
                        SynastryDashaTag.supportive,
                        '**Lắng nghe và chia sẻ** giúp hai bạn hiểu nhau.\n\n'
                            '- Nói rõ điều bạn cần.\n- Đáp lại với *sự quan tâm*.',
                      ),
                      (
                        '2027-06-01',
                        SynastryDashaTag.neutral,
                        'Giữ nhịp trao đổi đều đặn và dành thời gian cho nhau.',
                      ),
                    ])
                      SynastryDashaPoint(
                        startDate: date,
                        endDate: date.startsWith('2027-01')
                            ? '2027-03-31'
                            : '2027-08-31',
                        representativeDate: date,
                        mahaLordA: AstrologyPlanet.jupiter,
                        antarLordA: AstrologyPlanet.venus,
                        pratyantarLordA: AstrologyPlanet.mercury,
                        mahaLordB: AstrologyPlanet.saturn,
                        antarLordB: AstrologyPlanet.mars,
                        pratyantarLordB: AstrologyPlanet.moon,
                        tag: tag,
                        score: 5,
                        meaning: meaning,
                        signals: const SynastryDashaSignals(
                          relationship: 'friend',
                          strength: 'moderate',
                          varga: 'D9',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);
