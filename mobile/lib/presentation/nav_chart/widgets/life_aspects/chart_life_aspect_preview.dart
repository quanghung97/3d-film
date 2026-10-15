import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// Free reading preview using the blur layer in Figma `2174:27884`.
class ChartLifeAspectPreview extends StatelessWidget {
  const ChartLifeAspectPreview({
    required this.enabled,
    required this.bodyStyle,
    required this.child,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  });

  final bool enabled;
  final TextStyle bodyStyle;
  final Widget child;
  final EdgeInsets contentPadding;

  @override
  Widget build(BuildContext context) {
    final line = TextPainter(
      text: TextSpan(text: 'A body line', style: bodyStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final previewHeight = line.preferredLineHeight * 30;
    line.dispose();
    final buttonInset = 32.h;
    final buttonHeight = math.max(48.0, AppButtonSize.m.height.r);
    final minimumTail = buttonInset + buttonHeight + 24.h;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        _PreviewSemantics(
          key: ChartKey.lifeAspectPreviewSemantics,
          enabled: enabled,
          previewHeight: previewHeight,
          minimumTail: minimumTail,
          textDirection: Directionality.of(context),
          child: ExcludeFocus(
            excluding: enabled,
            child: IgnorePointer(
              ignoring: enabled,
              child: Padding(padding: contentPadding, child: child),
            ),
          ),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!enabled || constraints.maxHeight <= previewHeight + 0.5) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  IgnorePointer(
                    child: SizedBox(
                      key: ChartKey.lifeAspectPreview,
                      height: previewHeight,
                      width: double.infinity,
                    ),
                  ),
                  Expanded(
                    //* Locked Reading Section: Blur the remainder with a top unlock action.
                    child: Stack(
                      key: ChartKey.lifeAspectBlurredContent,
                      fit: StackFit.expand,
                      children: [
                        const ExcludeSemantics(child: _ReadingBlur()),
                        Positioned(
                          top: buttonInset,
                          left: contentPadding.left,
                          right: contentPadding.right,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: buttonHeight,
                            ),
                            child: AppButton(
                              buttonKey: ChartKey.lifeAspectUnlockButton,
                              leading: Assets.images.chart.lifeAspectUnlockCrown
                                  .image(
                                    key: ChartKey.lifeAspectUnlockIcon,
                                    width: 24,
                                    height: 24,
                                    fit: BoxFit.contain,
                                    excludeFromSemantics: true,
                                  ),
                              label: AppLocalizations.of(
                                context,
                              )!.lifeAspectUnlockReadingButton,
                              onPressed: () => context.push(Routes.paywall),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReadingBlur extends StatelessWidget {
  const _ReadingBlur();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Four bands approximate Figma's progressive radius 0→10 transition.
        final rampHeight = constraints.maxHeight * 0.0888594165;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var band = 0; band < 4; band++)
              SizedBox(
                height: rampHeight / 4,
                child: _BlurBand(sigma: 5 * (band + 1) / 4),
              ),
            const Expanded(child: _BlurBand(sigma: 5)),
          ],
        );
      },
    );
  }
}

class _BlurBand extends StatelessWidget {
  const _BlurBand({required this.sigma});

  final double sigma;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: const ColoredBox(color: Color.fromRGBO(136, 136, 136, 0.5)),
    ),
  );
}

class _PreviewSemantics extends SingleChildRenderObjectWidget {
  const _PreviewSemantics({
    required this.enabled,
    required this.previewHeight,
    required this.minimumTail,
    required this.textDirection,
    required super.child,
    super.key,
  });

  final bool enabled;
  final double previewHeight;
  final double minimumTail;
  final TextDirection textDirection;

  @override
  _RenderPreviewSemantics createRenderObject(BuildContext context) =>
      _RenderPreviewSemantics(
        enabled: enabled,
        previewHeight: previewHeight,
        minimumTail: minimumTail,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPreviewSemantics renderObject,
  ) {
    renderObject
      ..enabled = enabled
      ..previewHeight = previewHeight
      ..minimumTail = minimumTail
      ..textDirection = textDirection
      ..markNeedsLayout()
      ..markNeedsSemanticsUpdate();
  }
}

class _RenderPreviewSemantics extends RenderProxyBox {
  _RenderPreviewSemantics({
    required this.enabled,
    required this.previewHeight,
    required this.minimumTail,
    required this.textDirection,
  });

  bool enabled;
  double previewHeight;
  double minimumTail;
  TextDirection textDirection;
  String _visibleLabel = '';

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (enabled) {
      final label = _visibleText();
      if (_visibleLabel != label) {
        _visibleLabel = label;
        markNeedsSemanticsUpdate();
      }
    }
  }

  @override
  void performLayout() {
    super.performLayout();
    if (enabled && size.height > previewHeight + 0.5) {
      size = constraints.constrain(
        Size(size.width, math.max(size.height, previewHeight + minimumTail)),
      );
    }
    markNeedsSemanticsUpdate();
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (!enabled) {
      super.visitChildrenForSemantics(visitor);
    }
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (enabled) {
      config
        ..isSemanticBoundary = true
        ..textDirection = textDirection
        ..label = _visibleLabel;
    }
  }

  String _visibleText() {
    final paragraphs = <String>[];
    void visit(RenderObject node) {
      if (node is RenderParagraph) {
        final top = node.localToGlobal(Offset.zero, ancestor: this).dy;
        if (top >= previewHeight) return;
        final text = node.text.toPlainText(includeSemanticsLabels: false);
        var end = text.length;
        if (top + node.size.height > previewHeight) {
          // Use actual selection boxes, not the renderer's whole-document label.
          end = node
              .getPositionForOffset(Offset(0, previewHeight - top))
              .offset;
          while (end > 0) {
            final boxes = node.getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: end),
            );
            if (boxes.every((box) => top + box.bottom <= previewHeight)) {
              break;
            }
            end = node.getWordBoundary(TextPosition(offset: end - 1)).start;
          }
        }
        final visible = text.substring(0, end).replaceAll('￼', '').trim();
        if (visible.isNotEmpty) paragraphs.add(visible);
      }
      node.visitChildren(visit);
    }

    child?.visitChildren(visit);
    return paragraphs.join('\n');
  }
}
