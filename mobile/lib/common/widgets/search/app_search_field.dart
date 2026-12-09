import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';

/// A text field with an optional anchored area for search suggestions.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.hintText,
    required this.onChanged,
    this.dropdownBuilder,
    this.showDropdown = false,
    this.initialValue,
    this.controller,
    this.focusNode,
    this.fieldKey,
    this.dropdownWidth,
    this.style,
    this.onDarkSurface = false,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Key? fieldKey;

  /// Text rendered when the field manages its own controller.
  final String? initialValue;
  final String hintText;
  final TextStyle? style;
  final bool onDarkSurface;
  final ValueChanged<String> onChanged;
  final bool showDropdown;
  final double? dropdownWidth;
  final Widget Function(VoidCallback closeDropdown)? dropdownBuilder;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  OverlayEntry? _overlayEntry;
  bool _syncScheduled = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null &&
        widget.initialValue != oldWidget.initialValue &&
        _ownedController != null &&
        widget.initialValue != _ownedController!.text) {
      final value = widget.initialValue ?? '';
      _ownedController!.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
      _focusNode.unfocus();
    }
    _scheduleOverlaySync();
  }

  @override
  void dispose() {
    _hideDropdown();
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _scheduleOverlaySync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      if (widget.showDropdown) {
        _showDropdown();
      } else {
        _hideDropdown();
      }
    });
  }

  void _showDropdown() {
    if (widget.dropdownBuilder == null) return;
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
      return;
    }
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (context) => TapRegion(
        onTapOutside: (_) => _hideDropdown(),
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, context.h(widget.onDarkSurface ? 50 : 54)),
          child: UnconstrainedBox(
            alignment: Alignment.topLeft,
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: widget.dropdownWidth ?? 310.w,
                child:
                    widget.dropdownBuilder?.call(_hideDropdown) ??
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
    _overlayEntry = entry;
    overlay.insert(entry);
  }

  void _hideDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  final LayerLink _layerLink = LayerLink();

  @override
  Widget build(BuildContext context) {
    _scheduleOverlaySync();
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final textStyle = widget.onDarkSurface
        ? typography.body.text4Intrinsic.copyWith(color: colors.text.onOverlay)
        : typography.body.compact.copyWith(
            color: colors.text.primary,
            fontSize: 14.sp,
            height: 20 / 14,
          );

    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        height: 46.h,
        child: TextField(
          key: widget.fieldKey,
          controller: _controller,
          focusNode: _focusNode,
          onChanged: widget.onChanged,
          onTapOutside: (_) => _focusNode.unfocus(),
          style: widget.style ?? textStyle,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: textStyle.copyWith(
              color: widget.onDarkSurface
                  ? colors.text.onOverlaySecondary
                  : colors.text.primary.withValues(alpha: 0.35),
            ),
            filled: true,
            fillColor: widget.onDarkSurface
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.5),
            contentPadding: EdgeInsets.symmetric(horizontal: 14.r),
            enabledBorder: _border,
            focusedBorder: _border,
            border: _border,
          ),
        ),
      ),
    );
  }

  InputBorder get _border => widget.onDarkSurface
      ? UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.border.onOverlay),
        )
      : OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          borderSide: BorderSide.none,
        );
}
