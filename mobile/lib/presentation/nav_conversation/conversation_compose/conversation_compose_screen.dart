import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/entitlement_gate.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/bloc/conversation_compose_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_body.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_input_bar.dart';

/// Route-level composition for a new Conversation message.
class ConversationComposeScreen extends StatefulWidget {
  const ConversationComposeScreen({super.key});

  @override
  State<ConversationComposeScreen> createState() =>
      _ConversationComposeScreenState();
}

class _ConversationComposeScreenState extends State<ConversationComposeScreen> {
  final _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _refreshEntitlementCount() {
    context.read<AuthBloc>().add(const AuthEvent.entitlementRefreshRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<ConversationComposeBloc, ConversationComposeState>(
      listenWhen: (previous, current) =>
          previous.outcome != current.outcome ||
          previous.error != current.error,
      listener: (context, state) {
        switch (state.outcome) {
          case ConversationComposeOutcome.success:
            final seed = state.acceptedSeed;
            if (seed != null) {
              context.pushReplacement(
                Routes.conversationDetailPath(seed.conversationId),
                extra: seed,
              );
            }
            _refreshEntitlementCount();
          case null:
            if (state.error != null) {
              AppToast.show(
                message: state.error!.displayError(l10n),
                type: AppToastType.error,
              );
            }
        }
      },
      child: Scaffold(
        key: ConversationComposeKey.screen,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            const ConversationComposeBody(),

            Positioned(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 0,
              right: 0,
              child:
                  BlocBuilder<
                    ConversationComposeBloc,
                    ConversationComposeState
                  >(
                    buildWhen: (previous, current) =>
                        previous.isSubmitting != current.isSubmitting,
                    builder: (context, state) => EntitlementGate(
                      builder: (context, isReady) =>
                          ConversationComposeInputBar(
                            controller: _questionController,
                            placeholder: l10n.conversationComposePlaceholder,
                            isSending: state.isSubmitting,
                            isLoading: !isReady,
                            onSend: () {
                              context.read<ConversationComposeBloc>().add(
                                ConversationComposeEvent.submitted(
                                  _questionController.text,
                                ),
                              );
                            },
                          ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
