import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Read-only daily allowance; the send endpoint remains authoritative.
class ConversationAskQuota extends StatelessWidget {
  const ConversationAskQuota({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.paymentState?.conversationQuota !=
          current.paymentState?.conversationQuota,
      builder: (context, state) {
        final quota = state.paymentState?.conversationQuota;
        if (quota == null) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(top: context.h(8)),
          child: Text(
            AppLocalizations.of(
              context,
            )!.conversationAskQuota(quota.remaining, quota.limit),
            key: ConversationComposeKey.askQuota,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text5Normal140.fontNormal.copyWith(
              color: context.appColors.text.base.whiteSecondary,
            ),
          ),
        );
      },
    );
  }
}
