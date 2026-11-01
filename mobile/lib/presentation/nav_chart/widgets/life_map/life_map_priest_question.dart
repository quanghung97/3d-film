import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/life_map_house_detail.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/life_map_house_detail_content.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

extension LifeMapHousePriestQuestionX on LifeMapHouseDetail {
  ConversationDraftArgs priestQuestion(
    AppLocalizations l10n, {
    String? description,
  }) {
    final house = number == null
        ? title(l10n)
        : l10n.lifeMapHouseNumber(number!);
    final sign = signLabel(l10n);
    final occupants = planets;
    final names = occupants
        ?.map(
          (planet) => (planet.planet ?? AstrologyPlanet.unknown).displayName(
            l10n,
            mode: mode,
          ),
        )
        .join(', ');
    final occupancy = occupants == null
        ? 'unavailable'
        : occupants.isEmpty
        ? 'empty'
        : 'populated';
    return ConversationDraftArgs(
      question: CreateConversationInput.messageFromSuggestion(
        l10n.houseDetailAskPriestQuestion(house, sign, occupancy, names ?? ''),
      ),
      quote: CreateConversationInput.quoteFromSelection(
        '$house · $sign\n${switch (occupancy) {
          'empty' => l10n.houseDetailPlanetsEmpty,
          'unavailable' => l10n.houseDetailPlanetsUnavailable,
          _ => names!,
        }}${description?.trim().isNotEmpty == true ? '\n\n${description!.trim()}' : ''}',
      ),
      mode: mode,
      submitImmediately: true,
    );
  }
}

extension LifeMapPlanetPriestQuestionX on LifeMapPlanetDetail {
  ConversationDraftArgs priestQuestion(
    AppLocalizations l10n, {
    String? description,
  }) {
    final unavailable = l10n.lifeMapChartValueUnavailable;
    String text(String? value) =>
        value == null || value.trim().isEmpty ? unavailable : value.trim();
    final name = (planet.planet ?? AstrologyPlanet.unknown).displayName(
      l10n,
      mode: mode,
    );
    final sign = planet.sign.displayNameOrNull(l10n, mode: mode) ?? unavailable;
    final houseLabel = house == null
        ? '${l10n.planetDetailHouse} $unavailable'
        : l10n.lifeMapHouseNumber(house!);
    final (
      mansionLabel,
      mansionName,
      quarterLabel,
      quarterNumber,
    ) = switch (planet) {
      VedicPartnerChartPlanet(:final nakshatra, :final pada) => (
        l10n.planetDetailNakshatra,
        nakshatra,
        l10n.planetDetailPada,
        pada,
      ),
      WesternPartnerChartPlanet(:final lunarMansion, :final mansionQuarter) => (
        l10n.planetDetailLunarMansion,
        lunarMansion,
        l10n.planetDetailQuarter,
        mansionQuarter,
      ),
      _ => (
        l10n.planetDetailLunarMansion,
        null,
        l10n.planetDetailQuarter,
        null,
      ),
    };
    final mansion =
        '$mansionLabel ${text(mansionName?.nakshatraDisplayName(l10n))}';
    final quarter = '$quarterLabel ${quarterNumber ?? unavailable}';
    return ConversationDraftArgs(
      question: CreateConversationInput.messageFromSuggestion(
        l10n.planetDetailAskPriestQuestion(
          name,
          sign,
          houseLabel,
          mansion,
          quarter,
        ),
      ),
      quote: CreateConversationInput.quoteFromSelection(
        '$name · $sign · $houseLabel\n$mansion · $quarter'
        '${description?.trim().isNotEmpty == true ? '\n\n${description!.trim()}' : ''}',
      ),
      mode: mode,
      submitImmediately: true,
    );
  }
}
