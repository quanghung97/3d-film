import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/bloc/ask_read_reply_bloc.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_read_reply_content.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_read_reply_header.dart';
import 'package:share_plus/share_plus.dart';

/// Displays the question and the reply revealed by opening an Ask envelope.
class AskReadReplyScreen extends StatelessWidget {
  const AskReadReplyScreen({this.sharePlus, super.key});

  final SharePlus? sharePlus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: AskReadReplyKey.screen,
      body: BlocListener<AskReadReplyBloc, AskReadReplyState>(
        listenWhen: (previous, current) =>
            previous.error != current.error &&
            current.status.isFailure &&
            current.error != null,
        listener: (context, state) {
          AppToast.show(
            message: state.error!.displayError(l10n),
            type: AppToastType.error,
          );
        },
        child: _AskReadReplyLayout(sharePlus: sharePlus),
      ),
    );
  }
}

class _AskReadReplyLayout extends StatelessWidget {
  const _AskReadReplyLayout({this.sharePlus});

  final SharePlus? sharePlus;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _AskReadReplyBackground(),
        Padding(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 0),
          child: SafeArea(
            child: BlocBuilder<AskReadReplyBloc, AskReadReplyState>(
              builder: (context, state) => Column(
                children: [
                  //* Top Bar Section: identifies the opened reply and its arrival time.
                  AskReadReplyHeader(replyTurn: state.turn),
                  //* Reply Content Section: renders loading, error, and revealed-letter states.
                  Expanded(
                    child: AskReadReplyContent(
                      state: state,
                      sharePlus: sharePlus,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AskReadReplyBackground extends StatelessWidget {
  const _AskReadReplyBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Assets.images.imageOnboardingBackground.image(
          key: AskReadReplyKey.background,
          fit: BoxFit.fill,
        ),
        const Positioned(
          left: 60,
          top: 120,
          width: 180,
          height: 180,
          child: _AskReadReplyGlow(
            key: AskReadReplyKey.backgroundGlowOne,
            color: Color(0xFF8B5CF6),
            opacity: 0.15,
            blurRadius: 80,
          ),
        ),
        const Positioned(
          left: 180,
          top: 380,
          width: 220,
          height: 220,
          child: _AskReadReplyGlow(
            key: AskReadReplyKey.backgroundGlowTwo,
            color: Color(0xFFEC4899),
            opacity: 0.12,
            blurRadius: 100,
          ),
        ),
      ],
    );
  }
}

class _AskReadReplyGlow extends StatelessWidget {
  const _AskReadReplyGlow({
    required this.color,
    required this.opacity,
    required this.blurRadius,
    super.key,
  });

  final Color color;
  final double opacity;
  final double blurRadius;

  @override
  Widget build(BuildContext context) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    ),
  );
}
