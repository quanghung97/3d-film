import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_pin_indicator/app_pin_indicator.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/presentation/pin_setup/widgets/pin_setup_header.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  late final ValueNotifier<String> _pinNotifier = ValueNotifier<String>('');

  @override
  void dispose() {
    _pinNotifier.dispose();
    super.dispose();
  }

  void _onNumberPressed(int number) {
    if (_pinNotifier.value.length < AppConstants.pinSetupMaxLength) {
      _pinNotifier.value += number.toString();
      //* Reach Max Length - trigger PIN complete if necessary
      if (_pinNotifier.value.length == AppConstants.pinSetupMaxLength) {
        _onPinComplete();
      }
    }
  }

  void _onNumberDeletePressed() {
    if (_pinNotifier.value.isNotEmpty) {
      _pinNotifier.value = _pinNotifier.value.substring(
        0,
        _pinNotifier.value.length - 1,
      );
    }
  }

  void _onPinComplete() {
    // Handle PIN complete logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ..._buildBackgroundWithBackButton(context),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            height: double.infinity,
            width: double.infinity,
            child: SafeArea(
              child: Column(
                children: [
                  //* HEADER IMAGE + TITLE + DESCRIPTION
                  const PinSetupHeader(),
                  8.verticalSpace,
                  ValueListenableBuilder(
                    valueListenable: _pinNotifier,
                    builder: (context, value, child) {
                      return AppPinIndicator(value: value);
                    },
                  ),
                  const Spacer(),
                  AppPinKeyboard(
                    onNumberPressed: _onNumberPressed,
                    onDeletePressed: _onNumberDeletePressed,
                  ),
                  40.verticalSpace,
                  Text(
                    l10n.journalPinRequiredHint,
                    style: context.textTheme.body.text4.copyWith(
                      color: context.appColors.text.base.white,
                      fontFamily: AppTokenFontFamilies.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBackgroundWithBackButton(BuildContext context) {
    return [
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
      Positioned(
        top: MediaQuery.of(context).padding.top + 16.h,
        left: 24.w,
        child: const AppBackButton(),
      ),
    ];
  }
}
