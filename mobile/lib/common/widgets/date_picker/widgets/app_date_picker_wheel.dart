import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';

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
    this.itemExtent = 36,
    this.squeeze = 1.45,
    this.selectedValueContainerKey,
    this.tone = AppTimePickerTone.light,
    this.uniformForeground = false,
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

  /// Height of each wheel row in design pixels.
  final double itemExtent;

  /// Vertical compression used by the native wheel perspective.
  final double squeeze;

  /// Which surface this wheel is drawn for; see [AppTimePickerTone].
  final AppTimePickerTone tone;
  final bool uniformForeground;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    final wheel = CupertinoPicker.builder(
      key: wheelKey,
      scrollController: controller,
      itemExtent: itemExtent.r,
      diameterRatio: uniformForeground ? 2 : 1.1,
      squeeze: squeeze,
      useMagnifier: !uniformForeground,
      magnification: 1.1,
      selectionOverlay: null,
      onSelectedItemChanged: onSelectedItemChanged,
      childCount: values.length,
      itemBuilder: (context, index) {
        final selected = index == selectedIndex;
        final textStyle = typography.body.compact.copyWith(
          color: selected || uniformForeground
              ? tone.selectedValueColor(colors)
              : tone.unselectedValueColor(colors),
          fontSize: (selected ? 20 : 14).sp,
          height: (selected ? 25.6 / 20 : 17.92 / 14),
        );

        return SizedBox(
          height: itemExtent.r,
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
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: selected ? 4.r : 0),
                  child: Text(
                    labelBuilder(values[index]),
                    key: selected ? selectedValueKey : null,
                    style: textStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    final clippedWheel = SizedBox.expand(child: ClipRect(child: wheel));

    if (semanticLabel == null) return clippedWheel;

    return Semantics(
      container: true,
      label: semanticLabel,
      value: labelBuilder(values[selectedIndex]),
      child: clippedWheel,
    );
  }
}
