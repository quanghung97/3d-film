import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Daily allowance and upgrade action for exhausted Free accounts.
class ConversationAskQuota extends StatelessWidget {
  const ConversationAskQuota({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.paymentState?.conversationQuota !=
              current.paymentState?.conversationQuota ||
          previous.paymentState?.isPro != current.paymentState?.isPro,
      builder: (context, state) {
        final quota = state.paymentState?.conversationQuota;
        if (quota == null) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final exhaustedFree =
            state.paymentState?.isPro == false && quota.remaining == 0;
        final text = Text(
          exhaustedFree
              ? quota.limit == 0
                    ? l10n.conversationAskQuotaUpgrade
                    : l10n.conversationAskQuotaFreeExhausted
              : l10n.conversationAskQuota(quota.remaining, quota.limit),
          key: ConversationComposeKey.askQuota,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text5Normal140.fontNormal.copyWith(
            color: context.appColors.text.base.whiteSecondary,
          ),
        );
        return Padding(
          padding: EdgeInsets.only(top: context.h(8)),
          child: exhaustedFree
              ? TextButton(
                  key: ConversationComposeKey.askQuotaAction,
                  onPressed: () => context.push<void>(Routes.paywall),
                  child: text,
                )
              : text,
        );
      },
    );
  }
}
