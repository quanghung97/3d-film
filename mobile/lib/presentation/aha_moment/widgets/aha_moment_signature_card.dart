import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// Personal insight and question in Figma card `2522:20244`.
class AhaMomentSignatureCard extends StatelessWidget {
  const AhaMomentSignatureCard({required this.signature, super.key});

  final OnboardingSignature signature;

  static final _heading = RegExp(
    r'^\s{0,3}#{1,6}[ \t]+(.+?)[ \t]*#*[ \t]*(?:\r?\n|$)',
  );
  static final _blocks = RegExp(
    r'(^|\n) {0,3}(#{1,6}[ \t]+|[-+*][ \t]+|\d+[.)][ \t]+|>[ \t]+|```|~~~)',
  );
  static final _inline = RegExp(
    r'(?<!\\)(\*\*[^\n]+?\*\*|__[^\n]+?__|\*[^*\n]+?\*|(?<!\w)_[^_\n]+?_(?!\w)|`[^`\n]+`|~~[^\n]+?~~|!?\[[^\]\n]+\]\([^\)\n]+\))',
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final heading = _heading.firstMatch(signature.insight);
    final body = heading == null
        ? signature.insight
        : signature.insight.substring(heading.end).trimLeft();
    final bodyStyle = typography.body.compact.copyWith(
      color: colors.text.darkBlue.primary,
    );
    final titleStyle = typography.body.text1Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
    );
    final markdown = _blocks.hasMatch(body) || _inline.hasMatch(body);

    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(child: AppDialogBg()),
        SingleChildScrollView(
          key: AhaMomentKey.signatureScroll(signature.id),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (heading != null) ...[
                Text(
                  heading.group(1)!,
                  key: AhaMomentKey.signatureTitle(signature.id),
                  style: titleStyle,
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: colors.border.secondary,
                ),
                const SizedBox(height: 16),
              ],
              if (markdown)
                AppMarkdown(
                  body,
                  rendererKey: AhaMomentKey.signatureContent(signature.id),
                  style: bodyStyle,
                  isStreaming: false,
                  styleSheet: LifelightMarkdownStyleSheet(
                    blockSpacing: 16,
                    strongStyle: bodyStyle.bold,
                    emphasisStyle: bodyStyle.italic,
                    heading: HeadingStyle(
                      levelTextStyles: {
                        for (var level = 1; level <= 6; level++)
                          level: titleStyle,
                      },
                      showDivider: false,
                    ),
                    list: ListStyle(
                      bulletColor: colors.text.darkBlue.primary,
                      markerTextStyle: bodyStyle,
                      indent: 4,
                      gapAfterMarker: 8,
                    ),
                  ),
                )
              else
                Text(
                  body,
                  key: AhaMomentKey.signatureContent(signature.id),
                  style: bodyStyle,
                ),
              if (signature.question.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.ahaMomentQuestionPrefix,
                      style: typography.body.text4Intrinsic.copyWith(
                        color: AppColors.firstGlimpseQuestion,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        signature.question,
                        key: AhaMomentKey.signatureQuestion(signature.id),
                        style: typography.body.text4Intrinsic.copyWith(
                          color: AppColors.firstGlimpseQuestion,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
