import 'package:flutter/material.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

class ConversationLocationPermission extends StatelessWidget {
  const ConversationLocationPermission({
    required this.permission,
    required this.isRequesting,
    required this.onPressed,
    this.leading,
    super.key,
  });

  final LocationPermissionState? permission;
  final bool isRequesting;
  final VoidCallback onPressed;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = permission?.requiresSettingsRedirect == true;
    final body = context.textTheme.body;
    final colors = context.appColors;
    return SizedBox(
      key: ConversationDetailKey.locationPermissionGate,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.xl * 2).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leading case final child?) ...[
                      child,
                      SizedBox(height: AppSpacing.xl),
                    ],
                    Text(
                      l10n.conversationLocationPermissionTitle,
                      textAlign: TextAlign.center,
                      style: body.text2Intrinsic.semibold.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    Text(
                      settings
                          ? l10n.conversationLocationSettingsDescription
                          : l10n.conversationLocationPermissionDescription,
                      key: ConversationDetailKey.locationPermissionDescription,
                      textAlign: TextAlign.center,
                      style: body.text4Normal140.copyWith(
                        color: colors.text.base.whiteSecondary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    if (isRequesting)
                      const AppCircularProgress(size: 28)
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: AppButton(
                          buttonKey:
                              ConversationDetailKey.locationPermissionAction,
                          label: settings
                              ? l10n.locationPermissionSettingsOpenAction
                              : l10n.conversationLocationPermissionAction,
                          onPressed: onPressed,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
