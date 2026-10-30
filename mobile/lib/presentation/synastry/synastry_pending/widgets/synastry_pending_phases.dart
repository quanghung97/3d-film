import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';

/// Generation milestones from Figma 2790:7090; only the active phase animates.
class SynastryPendingPhases extends StatefulWidget {
  const SynastryPendingPhases({required this.progressPercent, super.key});

  final int progressPercent;

  @override
  State<SynastryPendingPhases> createState() => _SynastryPendingPhasesState();
}

class _SynastryPendingPhasesState extends State<SynastryPendingPhases> {
  late final int _preparationVariant;
  late final int _narrativeVariant;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _preparationVariant = random.nextInt(4);
    _narrativeVariant = random.nextInt(4);
  }

  @override
  Widget build(BuildContext context) {
    final progressPercent = widget.progressPercent;
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final color = context.appColors.text.base.white;
    final active = progressPercent >= 90 ? 2 : (progressPercent >= 45 ? 1 : 0);
    final phases = [
      (
        l10n.synastryPendingPreparationTitle,
        [
          l10n.synastryPendingPreparationDescription,
          l10n.synastryPendingPreparationDescription2,
          l10n.synastryPendingPreparationDescription3,
          l10n.synastryPendingPreparationDescription4,
        ][_preparationVariant],
      ),
      (
        l10n.synastryPendingNarrativeTitle,
        [
          l10n.synastryPendingNarrativeDescription,
          l10n.synastryPendingNarrativeDescription2,
          l10n.synastryPendingNarrativeDescription3,
          l10n.synastryPendingNarrativeDescription4,
        ][_narrativeVariant],
      ),
      (
        l10n.synastryPendingFinalizationTitle,
        l10n.synastryPendingFinalizationDescription,
      ),
    ];
    return Semantics(
      key: SynastryKey.pendingProgress,
      value: '$progressPercent%',
      child: SizedBox(
        width: 273.w,
        child: Column(
          children: [
            for (var phase = 0; phase < phases.length; phase++) ...[
              if (phase > 0) SizedBox(height: 16.h),
              AnimatedOpacity(
                key: SynastryKey.pendingPhase(phase),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                opacity: phase <= active ? 1 : 0.5,
                child: AnimatedSlide(
                  offset: phase <= active
                      ? Offset.zero
                      : const Offset(0, -0.08),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 40.w,
                            height: 40.h,
                            child: Center(
                              child: Image.asset(
                                phase == 1
                                    ? 'assets/images/synastry/pending_magnifier.webp'
                                    : 'assets/images/synastry/pending_envelope.webp',
                                width: phase == 1 ? 26.67.w : 40.w,
                                height: phase == 1 ? 40.h : 34.51.h,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  phases[phase].$1,
                                  style: body.text4Intrinsic.copyWith(
                                    color: color,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  phases[phase].$2,
                                  key: SynastryKey.pendingPhaseDescription(
                                    phase,
                                  ),
                                  style: body.text5Intrinsic128.copyWith(
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        right: -(8.w + 12.r),
                        child: SizedBox(
                          width: 12.r,
                          height: 12.r,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeInOut,
                            switchOutCurve: Curves.easeInOut,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, -0.25),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: phase == active
                                ? CircularProgressIndicator(
                                    key: SynastryKey.pendingIndicator(phase),
                                    strokeWidth: 2.r,
                                    color: color,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
