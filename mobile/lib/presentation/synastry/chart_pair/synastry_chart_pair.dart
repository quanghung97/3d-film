import 'package:flutter/material.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/chart_pair/widgets/synastry_chart_column.dart';
import 'package:lifelight/presentation/synastry/chart_pair/widgets/synastry_chart_pair_connector.dart';
import 'package:lifelight/presentation/synastry/chart_pair/widgets/synastry_empty_partner_column.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Figma `Frame 45`: the "Your chart" / "Their chart" pair with a 32x32
/// connector between them.
class SynastryChartPair extends StatelessWidget {
  const SynastryChartPair({
    required this.partner,
    required this.canAddPartner,
    required this.onAddPartner,
    super.key,
  });

  /// The selected partner, or null when none is selected yet.
  final SynastryProfile? partner;

  /// Whether the wallet still allows creating a new partner profile.
  final bool canAddPartner;
  final VoidCallback onAddPartner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.md,
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AuthUserWrapper(
              builder: (context, user) {
                return SynastryChartColumn(
                  label: l10n.synastryOwnChartLabel,
                  nameKey: SynastryKey.ownChart,
                  name: user.name ?? '',
                  birthDate: user.birthDate,
                  sign: user.birthDate?.tropicalSunSign(),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.lg),
              child: const SynastryChartPairConnector(),
            ),
            partner != null
                ? SynastryChartColumn(
                    label: l10n.synastryPartnerChartLabel,
                    nameKey: SynastryKey.partnerChart,
                    name: partner!.name,
                    birthDate: DateTime.parse(partner!.birthDate),
                    sign: DateTime.parse(partner!.birthDate).tropicalSunSign(),
                  )
                : SynastryEmptyPartnerColumn(
                    label: l10n.synastryPartnerChartLabel,
                    canAdd: canAddPartner,
                    onAdd: onAddPartner,
                  ),
          ],
        ),
      ),
    );
  }
}
