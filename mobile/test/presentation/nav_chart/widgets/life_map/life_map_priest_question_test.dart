import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_priest_question.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test(
    'house question uses its actual number, sign and original occupants',
    () {
      const detail = LifeMapHouseDetail(
        mode: AstrologyMode.western,
        number: 8,
        name: 'Untrusted display heading',
        sign: ZodiacSign.capricorn,
        planets: [
          WesternPartnerChartPlanet(planet: AstrologyPlanet.venus),
          WesternPartnerChartPlanet(planet: AstrologyPlanet.ketu),
        ],
      );
      final draft = detail.priestQuestion(l10n);
      expect(
        draft.question,
        'What is House 8 in Capricorn, with the planets Venus, South Node, '
        'highlighting in my birth chart?',
      );
      expect(draft.quote, 'House 8 · Capricorn\nVenus, South Node');
      expect(draft.mode, AstrologyMode.western);
      expect(draft.submitImmediately, isTrue);
      expect(draft.transit, isNull);
    },
  );

  test('house and planet questions retain their supplied descriptions', () {
    const house = LifeMapHouseDetail(mode: AstrologyMode.western, number: 1);
    const planet = LifeMapPlanetDetail(
      mode: AstrologyMode.vedic,
      planet: VedicPartnerChartPlanet(planet: AstrologyPlanet.sun),
    );
    expect(
      house
          .priestQuestion(l10n, description: 'House and sign descriptions')
          .quote,
      contains('House and sign descriptions'),
    );
    expect(
      planet
          .priestQuestion(l10n, description: 'The selected planet description')
          .quote,
      contains('The selected planet description'),
    );
  });

  test('missing sign and house are not inferred from a planet placement', () {
    const detail = LifeMapHouseDetail(
      mode: AstrologyMode.vedic,
      planets: [
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.aries,
        ),
      ],
    );
    final draft = detail.priestQuestion(l10n);
    expect(draft.question, contains('House details in —'));
    expect(draft.question, isNot(contains('Mesha')));
  });

  test('long mansion names keep both message and quote within API limits', () {
    final detail = LifeMapPlanetDetail(
      mode: AstrologyMode.vedic,
      house: 9,
      planet: VedicPartnerChartPlanet(
        planet: AstrologyPlanet.sun,
        sign: ZodiacSign.leo,
        nakshatra: List.filled(300, '🌙').join(),
        pada: 2,
      ),
    );
    final draft = detail.priestQuestion(l10n);
    expect(draft.question!.length, lessThanOrEqualTo(500));
    expect(draft.quote!.length, lessThanOrEqualTo(500));
    expect(draft.question!.runes, isNot(contains(0xFFFD)));
    expect(draft.quote!.runes, isNot(contains(0xFFFD)));
    final input = CreateConversationInput(
      clientMessageId: '00000000-0000-4000-8000-000000000001',
      message: draft.question!,
      quote: draft.quote,
      language: 'en',
      mode: draft.mode!,
    );
    expect(input.mode, AstrologyMode.vedic);
  });
}
