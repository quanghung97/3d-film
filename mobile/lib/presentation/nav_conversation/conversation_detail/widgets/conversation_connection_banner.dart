import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

/// Non-blocking status banner shown only once the connection is lost, as a
/// messaging app does: while the stream reconnects, or when the reply cannot
/// be loaded. An ordinary connect or a refresh behind cached messages shows
/// nothing.
class ConversationConnectionBanner extends StatelessWidget {
  /// Creates a banner for one detail state.
  const ConversationConnectionBanner({required this.state, super.key});

  /// State supplying the visible connection condition.
  final ConversationDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = switch (state.connectionState) {
      ConversationConnectionState.reconnecting =>
        l10n.conversationDetailReconnecting,
      ConversationConnectionState.offline => l10n.conversationDetailOffline,
      ConversationConnectionState.idle ||
      ConversationConnectionState.connecting ||
      ConversationConnectionState.live => null,
    };
    if (text == null) return const SizedBox.shrink();

    final colors = context.appColors;
    return Container(
      key: ConversationDetailKey.connectionBanner,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      color: colors.surface.overlay.withValues(alpha: 0.86),
      child: Text(
        text,
        key: ConversationDetailKey.connectionBannerText,
        textAlign: TextAlign.center,
        style: AppTypography.of(
          context,
        ).body.text5Intrinsic.copyWith(color: colors.text.base.whiteSecondary),
      ),
    );
  }
}
