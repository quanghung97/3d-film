import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_reading_markdown_style.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'chart_life_aspect_preview.dart';

/// The selected Life Aspect's streamed reading (Figma `Text` `2174:27435`),
/// set straight on the night sky rather than on a card.
class ChartLifeAspectContent extends StatelessWidget {
  const ChartLifeAspectContent({
    required this.interpretationDeepDiveBloc,
    required this.onRetry,
    this.horizontalPadding,
    super.key,
  });

  final InterpretationDeepDiveBloc interpretationDeepDiveBloc;
  final VoidCallback onRetry;
  final double? horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ChartKey.lifeAspectContent,
      width: double.infinity,
      padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
      child:
          BlocBuilder<InterpretationDeepDiveBloc, InterpretationDeepDiveState>(
            bloc: interpretationDeepDiveBloc,
            buildWhen: (previous, current) =>
                previous.content != current.content ||
                previous.isBusy != current.isBusy ||
                previous.status.isFailure != current.status.isFailure,
            builder: (context, state) {
              return AuthUserWrapper(
                builder: (context, user) {
                  final previewEnabled =
                      !user.isPro &&
                      interpretationDeepDiveBloc.domain !=
                          InterpretationDomain.summary &&
                      !state.status.isFailure;
                  final bodyStyle = AppReadingMarkdownStyle.body(context);
                  return ChartLifeAspectPreview(
                    enabled: previewEnabled,
                    bodyStyle: bodyStyle,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding ?? 12.w,
                    ),
                    child: _LifeAspectReading(
                      key: ObjectKey(interpretationDeepDiveBloc),
                      domain: interpretationDeepDiveBloc.domain,
                      state: state,
                      previewEnabled: previewEnabled,
                      onRetry: onRetry,
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}

class _LifeAspectReading extends StatefulWidget {
  const _LifeAspectReading({
    required this.domain,
    required this.state,
    required this.previewEnabled,
    required this.onRetry,
    super.key,
  });

  final InterpretationDomain domain;
  final InterpretationDeepDiveState state;
  final bool previewEnabled;
  final VoidCallback onRetry;

  @override
  State<_LifeAspectReading> createState() => _LifeAspectReadingState();
}

class _LifeAspectReadingState extends State<_LifeAspectReading> {
  final _random = Random();
  final _remainingMessages = <int>[];
  Timer? _timer;
  int _message = -1;

  bool get _isWaiting => widget.state.isBusy && widget.state.content.isEmpty;

  @override
  void initState() {
    super.initState();
    _syncWaiting();
  }

  @override
  void didUpdateWidget(covariant _LifeAspectReading oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncWaiting();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncWaiting() {
    if (!_isWaiting) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_timer != null) return;
    _message = -1;
    _remainingMessages.clear();
    _nextMessage();
    _schedule();
  }

  void _nextMessage() {
    if (_remainingMessages.isEmpty) {
      _remainingMessages.addAll([0, 1, 2]..shuffle(_random));
      if (_remainingMessages.last == _message) {
        final first = _remainingMessages.first;
        _remainingMessages[0] = _remainingMessages.last;
        _remainingMessages[2] = first;
      }
    }
    _message = _remainingMessages.removeLast();
  }

  void _schedule() {
    _timer = Timer(Duration(milliseconds: 3500 + _random.nextInt(2001)), () {
      setState(_nextMessage);
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final domain = widget.domain.name;
    final messages = [
      l10n.chartReadingWaitingFocus(domain),
      l10n.chartReadingWaitingConnections(domain),
      l10n.chartReadingWaitingPreparing(domain),
    ];
    return AppStreamingMarkdownV2(
      surface: AppMarkdownSurface.dark,
      text: widget.state.content,
      isStreaming: widget.state.isBusy,
      revealText: widget.state.isBusy,
      tapToSkip: !widget.previewEnabled,
      isError: widget.state.status.isFailure,
      onRetryWhenError: widget.onRetry,
      errorSurface: StreamingErrorSurface.conversationDark,
      waitingLabel: _isWaiting ? messages[_message] : null,
      indicatorColor: context.appColors.text.base.whiteSecondary,
      bodyStyle: AppReadingMarkdownStyle.body(context),
      styleSheet: AppReadingMarkdownStyle.styleSheet(context),
    );
  }
}
