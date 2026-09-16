import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'conversation_compose_event.dart';
import 'conversation_compose_state.dart';

export 'conversation_compose_event.dart';
export 'conversation_compose_state.dart';

/// Owns one route-scoped Conversation compose submission workflow.
@injectable
class ConversationComposeBloc
    extends Bloc<ConversationComposeEvent, ConversationComposeState> {
  /// Creates a composer for one authenticated owner.
  ConversationComposeBloc(
    this._repository,
    this._locationManager,
    this._languageManager,
    this._clientMessageIdGenerator,
    @factoryParam this._ownerUserId,
  ) : super(const ConversationComposeState()) {
    on<ConversationComposeSubmitted>(_onSubmitted);
  }

  final IConversationRepository _repository;
  final ILocationManager _locationManager;
  final AppLanguageManager _languageManager;
  final IClientMessageIdGenerator _clientMessageIdGenerator;
  final String _ownerUserId;
  static const _locationLookupTimeout = Duration(milliseconds: 500);
  String? _retryableMessage;
  String? _retryableClientMessageId;

  Future<void> _onSubmitted(
    ConversationComposeSubmitted event,
    Emitter<ConversationComposeState> emit,
  ) async {
    final message = event.message.trim();
    if (message.isEmpty || state.isSubmitting) return;

    final canReuseClientMessageId =
        _retryableMessage == message && _retryableClientMessageId != null;
    if (!canReuseClientMessageId) {
      _retryableMessage = null;
      _retryableClientMessageId = null;
    }

    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        outcome: null,
        error: null,
        result: null,
        acceptedSeed: null,
        clientMessageId: canReuseClientMessageId
            ? _retryableClientMessageId
            : null,
      ),
    );

    LocationCoordinate? coordinate;
    try {
      coordinate = await _locationManager
          .getLocationForMessage(ownerUserId: _ownerUserId)
          .timeout(_locationLookupTimeout, onTimeout: () => null);
    } on Object {
      // GPS/permission failures are best effort; the command can omit them.
      coordinate = null;
    }
    if (emit.isDone) return;

    final clientMessageId =
        _retryableClientMessageId ?? _clientMessageIdGenerator.generate();
    _retryableMessage = message;
    _retryableClientMessageId = clientMessageId;

    try {
      final result = await _repository.createConversation(
        CreateConversationInput(
          clientMessageId: clientMessageId,
          message: message,
          language: _languageManager.languageCode,
          currentLatitude: coordinate?.latitude,
          currentLongitude: coordinate?.longitude,
        ),
      );
      if (emit.isDone) return;

      _retryableMessage = null;
      _retryableClientMessageId = null;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          outcome: ConversationComposeOutcome.success,
          error: null,
          result: result,
          acceptedSeed: ConversationAcceptedSeed.fromResult(
            result: result,
            clientMessageId: clientMessageId,
            userMessage: message,
          ),
          clientMessageId: clientMessageId,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          outcome: null,
          error: error,
          result: null,
          clientMessageId: clientMessageId,
        ),
      );
    }
  }
}
