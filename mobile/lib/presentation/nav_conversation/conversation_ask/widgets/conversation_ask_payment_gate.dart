import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer_box.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Initial server payment hydration; never substitutes a local quota.
class ConversationAskPaymentGate extends StatelessWidget {
  const ConversationAskPaymentGate({
    required this.failed,
    required this.onRetry,
    super.key,
  });

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.r(24)),
        child: failed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.somethingWentWrong,
                    key: ConversationComposeKey.askPaymentError,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text4Normal140.fontNormal
                        .copyWith(color: context.appColors.text.base.white),
                  ),
                  TextButton(
                    key: ConversationComposeKey.askPaymentRetry,
                    onPressed: onRetry,
                    child: Text(
                      l10n.tryAgain,
                      style: context.textTheme.body.text4Normal140.fontNormal
                          .copyWith(color: context.appColors.text.base.white),
                    ),
                  ),
                ],
              )
            : AppShimmer(
                key: ConversationComposeKey.askPaymentLoading,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppShimmerBox(width: context.w(220), height: context.h(24)),
                    SizedBox(height: context.h(24)),
                    AppShimmerBox(
                      width: double.infinity,
                      height: context.h(160),
                    ),
                    SizedBox(height: context.h(16)),
                    AppShimmerBox(width: context.w(180), height: context.h(16)),
                  ],
                ),
              ),
      ),
    );
  }
}
