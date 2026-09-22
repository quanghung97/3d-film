import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/app_pin_indicator/app_pin_indicator.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_header.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/gen/assets.gen.dart';

class JournalPinEntryView extends StatelessWidget {
  const JournalPinEntryView({
    required this.title,
    required this.description,
    required this.pin,
    required this.hasError,
    required this.fill,
    required this.showHint,
    super.key,
    this.appBarTitle,
    this.attemptsLeft,
  });

  final String? appBarTitle;
  final String title;
  final String description;
  final String pin;
  final bool hasError;

  /// R-01 countdown from the backend's `VAL-001` refusal. `null` renders
  /// nothing — it means "no countdown available", never zero attempts.
  final int? attemptsLeft;
  final AppPinKeyboardFill fill;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<JournalGateBloc>();
    final numberKeys = {
      for (var digit = 0; digit <= 9; digit++)
        digit: NavJournalKey.pinDigit(digit),
    };

    return Stack(
      children: [
        Positioned.fill(
          child: Assets.images.pinSetupBackground.image(fit: BoxFit.cover),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Assets.images.imgGlowSpot2.svg(),
          ),
        ),

        if (appBarTitle case final appBarTitle?)
          Positioned(
            top: MediaQuery.of(context).padding.top + 16.h,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                appBarTitle,
                style: context.textTheme.body.text3Intrinsic.semibold.copyWith(
                  color: context.appColors.text.base.white,
                ),
              ),
            ),
          ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          height: double.infinity,
          width: double.infinity,
          child: SafeArea(
            // The gaps below come from Figma's fixed stack, which budgets for
            // its own text metrics. Real text is a few pixels taller, and a
            // longer localization or a larger text scale adds more, so the
            // column scrolls rather than overflowing — the layout keeps the
            // design's spacing without being brittle about it.
            child: SingleChildScrollView(
              child: Column(
                children: [
                  JournalPinHeader(title: title, description: description),
                  8.verticalSpace,
                  AppPinIndicator(
                    key: NavJournalKey.pinIndicator,
                    value: pin,
                    hasError: hasError,
                  ),
                  if (attemptsLeft != null) ...[
                    8.verticalSpace,
                    Text(
                      l10n.journalPinAttemptsLeft(attemptsLeft!),
                      key: NavJournalKey.pinAttemptsLeft,
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text4Intrinsic.copyWith(
                        color: context.appColors.status.error,
                      ),
                    ),
                  ],
                  // Figma `860:9050` stacks these at fixed gaps rather than
                  // pushing the keypad to the bottom; a Spacer here (inherited
                  // from the old pin_setup screen) put the keypad 73dp too low.
                  //
                  // pin-dots end at y=421 and the first key row starts at
                  // y=497. The 76dp gap is the design's 48dp plus the 28dp of
                  // padding its `keypad` frame carries above row-0 — padding
                  // AppPinKeyboard does not reproduce, since it renders the
                  // rows alone (4x54 + 3x12 = 252dp).
                  76.verticalSpace,
                  AppPinKeyboard(
                    key: NavJournalKey.pinKeypad,
                    fill: fill,
                    numberKeys: numberKeys,
                    deleteKey: NavJournalKey.pinDelete,
                    onNumberPressed: (digit) =>
                        bloc.add(JournalGateEvent.digitEntered(digit)),
                    onDeletePressed: () =>
                        bloc.add(const JournalGateEvent.deletePressed()),
                  ),
                  if (showHint) ...[
                    // Row-3 ends at y=749 and the hint starts at y=788: 39dp,
                    // of which 27dp is the keypad frame's bottom padding.
                    39.verticalSpace,
                    Text(
                      l10n.journalPinRequiredHint,
                      style: context.textTheme.body.text4
                          .copyWith(color: context.appColors.text.base.white)
                          .fontNormal,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16.h,
          left: 24.w,
          child: AppBackButton(
            key: NavJournalKey.pinBackButton,
            onPressed: () => context.pop(false),
          ),
        ),
      ],
    );
  }
}
