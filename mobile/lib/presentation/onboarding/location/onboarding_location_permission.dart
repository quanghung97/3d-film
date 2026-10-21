import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/location/onboarding_location_settings_content.dart';

/// Optional location introduction from Figma `2676:24503`.
class OnboardingLocationPermission extends StatefulWidget {
  const OnboardingLocationPermission({
    required this.locationManager,
    required this.onComplete,
    super.key,
  });

  final ILocationManager locationManager;
  final VoidCallback onComplete;

  @override
  State<OnboardingLocationPermission> createState() =>
      _OnboardingLocationPermissionState();
}

class _OnboardingLocationPermissionState
    extends State<OnboardingLocationPermission>
    with WidgetsBindingObserver {
  bool _requesting = false;
  bool _returningFromSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _returningFromSettings) {
      _returningFromSettings = false;
      unawaited(_allow(showSettings: false));
    }
  }

  Future<void> _allow({bool showSettings = true}) async {
    if (_requesting) return;
    setState(() => _requesting = true);
    final permission = await widget.locationManager.ensureLocationPermission();
    if (!mounted) return;
    setState(() => _requesting = false);
    if (permission.isGranted) {
      widget.onComplete();
      return;
    }
    if (!showSettings ||
        (permission != LocationPermissionState.deniedForever &&
            permission != LocationPermissionState.unableToDetermine)) {
      return;
    }
    final openSettings = await AppDialogWrapper.showOrnamentalDialog<bool>(
      context: context,
      fitContent: true,
      content: (dialogContext) => OnboardingLocationSettingsContent(
        onChoice: (open) => Navigator.of(dialogContext).pop(open),
      ),
    );
    if (!mounted || openSettings != true) return;
    _returningFromSettings = true;
    await widget.locationManager.openLocationSettings();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.appColors.text.base.white;
    return SizedBox.expand(
      key: OnboardingKey.locationPermission,
      child: Stack(
        fit: StackFit.expand,
        children: [
          //* Star Background Section: Full-bleed artwork behind system chrome.
          Positioned(
            left: -138.w,
            top: -144.h,
            width: 667.w,
            height: 1155.h,
            child: Assets.images.onboardingLocationBackground.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: 63.h),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 390.w.clamp(0, 440),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.xl,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  //* Location Explanation Section: Why location is optional.
                                  Text(
                                    l10n.onboardingLocationTitle,
                                    key: OnboardingKey.locationTitle,
                                    textAlign: TextAlign.center,
                                    style: context.textTheme.body.text1Intrinsic
                                        .copyWith(color: color),
                                  ),
                                  SizedBox(height: AppSpacing.lg),
                                  Text(
                                    l10n.onboardingLocationDescription,
                                    key: OnboardingKey.locationDescription,
                                    textAlign: TextAlign.center,
                                    style: context.textTheme.body.text4Intrinsic
                                        .copyWith(color: color),
                                  ),
                                  SizedBox(height: AppSpacing.lg),
                                  //* Permission Illustration Section: The native prompt with a live Allow action.
                                  SizedBox(
                                    height: 193.43.h,
                                    child: LayoutBuilder(
                                      builder: (context, illustration) {
                                        final scale =
                                            illustration.maxWidth / 358;
                                        return Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Positioned(
                                              left: 65.55 * scale,
                                              top: -20 * scale,
                                              width: 227 * scale,
                                              height: 241 * scale,
                                              child: Assets
                                                  .images
                                                  .onboardingLocationIllustration
                                                  .image(
                                                    key: OnboardingKey
                                                        .locationIllustration,
                                                    fit: BoxFit.fill,
                                                    excludeFromSemantics: true,
                                                  ),
                                            ),
                                            Positioned(
                                              top: 128 * scale,
                                              left: 53 * scale,
                                              right: 44.33 * scale,
                                              child: CupertinoButton(
                                                key:
                                                    OnboardingKey.locationAllow,
                                                color:
                                                    CupertinoColors.systemGrey4,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadius.full,
                                                    ),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: AppSpacing.lg,
                                                  vertical: AppSpacing.md,
                                                ),
                                                onPressed: _requesting
                                                    ? null
                                                    : _allow,
                                                child: Text(
                                                  l10n.onboardingLocationAllow,
                                                  style:
                                                      CupertinoTheme.of(context)
                                                          .textTheme
                                                          .actionTextStyle
                                                          .copyWith(
                                                            color:
                                                                CupertinoColors
                                                                    .black,
                                                          ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              left: 293 * scale,
                                              top: 186 * scale,
                                              width: 31 * scale,
                                              height: 67 * scale,
                                              child: Assets
                                                  .images
                                                  .onboardingLocationArrow
                                                  .svg(),
                                            ),
                                          ],
                                        );
                                      },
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
                //* Skip Section: Permission never blocks the onboarding checkpoints.
                Padding(
                  padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, 36.h),
                  child: AppButton(
                    buttonKey: OnboardingKey.locationSkip,
                    label: l10n.onboardingLocationSkip,
                    size: AppButtonSize.l,
                    variant: AppButtonVariant.secondary,
                    wrapLabel: true,
                    onPressed: widget.onComplete,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
