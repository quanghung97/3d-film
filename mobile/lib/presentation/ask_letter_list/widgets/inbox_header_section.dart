import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';

/// Renders the inbox heading and opens the Ask-letter composer.
class InboxHeaderSection extends StatelessWidget {
  const InboxHeaderSection({required this.onCompose, super.key});

  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppBarWrapper(
      hasLeading: false,
      title: l10n.askLetterListTitle,
      description: l10n.askLetterListSubtitle,
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 0, 16.h),
      trailing: Semantics(
        label: l10n.askLetterListComposeSemantics,
        button: true,
        child: IconButton(
          key: AskLetterListKey.composeButton,
          onPressed: onCompose,
          icon: Assets.images.askLetterCompose.image(
            width: 30.w,
            height: 39.h,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
