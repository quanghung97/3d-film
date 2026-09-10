import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// One selectable wheel column used by [AppDatePicker].
class AppDatePickerWheel extends StatelessWidget {
  const AppDatePickerWheel({
    required this.controller,
    required this.values,
    required this.selectedIndex,
    required this.selectedWidth,
    required this.labelBuilder,
    required this.onSelectedItemChanged,
    required this.wheelKey,
    required this.selectedValueKey,
    required this.semanticLabel,
    this.selectedValueContainerKey,
    super.key,
  });

  /// Scroll controller whose centered item is the selected value.
  final FixedExtentScrollController controller;

  /// Values rendered by this wheel in ascending order.
  final List<int> values;

  /// Index of the value currently selected by the date.
  final int selectedIndex;

  /// Width of the selected background in design pixels.
  final double selectedWidth;

  /// Converts a value into its visible label.
  final String Function(int value) labelBuilder;

  /// Called with the newly centered value index.
  final ValueChanged<int> onSelectedItemChanged;

  /// Key for the wheel's scrollable control.
  final Key wheelKey;

  /// Key for the visible selected label.
  final Key selectedValueKey;

  /// Optional key for the selected label's background container.
  final Key? selectedValueContainerKey;

  /// Accessibility label for the column.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    final wheel = CupertinoPicker.builder(
      key: wheelKey,
      scrollController: controller,
      itemExtent: 36.r,
      diameterRatio: 1.1,
      useMagnifier: true,
      magnification: 1.1,
      selectionOverlay: null,
      onSelectedItemChanged: onSelectedItemChanged,
      childCount: values.length,
      itemBuilder: (context, index) {
        final selected = index == selectedIndex;
        final textStyle = typography.body.compact.copyWith(
          color: selected ? colors.text.onPrimary : colors.text.muted,
          fontSize: (selected ? 20 : 14).sp,
          height: (selected ? 25.6 / 20 : 17.92 / 14),
        );

        return SizedBox(
          height: 36.r,
          child: Center(
            child: Container(
              key: selected ? selectedValueContainerKey : null,
              width: selected ? selectedWidth.r : null,
              height: selected ? 42.r : null,
              alignment: Alignment.center,
              decoration: selected
                  ? BoxDecoration(
                      color: colors.action.secondaryTint.withValues(
                        alpha: 0.15,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    )
                  : null,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  labelBuilder(values[index]),
                  key: selected ? selectedValueKey : null,
                  style: textStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
    );

    if (semanticLabel == null) return wheel;

    return Semantics(
      container: true,
      label: semanticLabel,
      value: labelBuilder(values[selectedIndex]),
      child: wheel,
    );
  }
}
