import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/bloc/conversation_compose_bloc.dart';

import '../../../support/conversation_repository_test_stubs.dart';

void main() {
  test('posts the current coordinate with the active language', () async {
    final current = _coordinate(latitude: 10.8231, longitude: 106.6297);
    final location = _FakeLocationManager(current);
    final repository = _FakeConversationRepository();
    final ids = _FakeClientMessageIdGenerator(
      '550e8400-e29b-41d4-a716-446655440000',
    );
    final language = AppLanguageManager()..updateLanguage('en');
    final bloc = _bloc(repository, location, language, ids);
    addTearDown(bloc.close);

    bloc.add(
      const ConversationComposeEvent.submitted('  What should I focus on?  '),
    );
    await _settle();

    expect(location.ownerUserIds, ['user-1']);
    expect(repository.inputs, hasLength(1));
    final input = repository.inputs.single;
    expect(input.clientMessageId, ids.generatedIds.single);
    expect(input.message, 'What should I focus on?');
    expect(input.language, 'en');
    expect(input.currentLatitude, current.latitude);
    expect(input.currentLongitude, current.longitude);
    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.outcome, ConversationComposeOutcome.success);
    expect(bloc.state.acceptedSeed?.userMessage, 'What should I focus on?');
    expect(bloc.state.acceptedSeed?.conversationId, 'conversation-1');
  });

  test('forwards a persisted fallback coordinate to POST', () async {
    final persisted = _coordinate(latitude: 21.0278, longitude: 105.8342);
    final location = _FakeLocationManager(persisted);
    final repository = _FakeConversationRepository();
    final bloc = _bloc(repository, location);
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('Use my saved place'));
    await _settle();

    expect(repository.inputs.single.currentLatitude, persisted.latitude);
    expect(repository.inputs.single.currentLongitude, persisted.longitude);
  });

  test('forwards a last-known fallback coordinate to POST', () async {
    final lastKnown = _coordinate(latitude: 40.7128, longitude: -74.0060);
    final location = _FakeLocationManager(lastKnown);
    final repository = _FakeConversationRepository();
    final bloc = _bloc(repository, location);
    addTearDown(bloc.close);

    bloc.add(
      const ConversationComposeEvent.submitted('Use my last known place'),
    );
    await _settle();

    expect(repository.inputs.single.currentLatitude, lastKnown.latitude);
    expect(repository.inputs.single.currentLongitude, lastKnown.longitude);
  });

  test('submits without coordinates when no fresh location exists', () async {
    final location = _FakeLocationManager(null);
    final repository = _FakeConversationRepository();
    final bloc = _bloc(repository, location);
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('No location is okay'));
    await _settle();

    expect(repository.inputs, hasLength(1));
    expect(repository.inputs.single.currentLatitude, isNull);
    expect(repository.inputs.single.currentLongitude, isNull);
    expect(bloc.state.status, AppBlocStatus.success);
  });

  test('submits without coordinates when location lookup fails', () async {
    final location = _FakeLocationManager(null)..error = StateError('gps');
    final repository = _FakeConversationRepository();
    final bloc = _bloc(repository, location);
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('Needs a location'));
    await _settle();

    expect(repository.inputs, hasLength(1));
    expect(repository.inputs.single.currentLatitude, isNull);
    expect(repository.inputs.single.currentLongitude, isNull);
    expect(bloc.state.status, AppBlocStatus.success);
  });

  test('does not wait for a slow location lookup before submitting', () async {
    final repository = _FakeConversationRepository();
    final location = _DelayedLocationManager(const Duration(seconds: 2));
    final bloc = _bloc(repository, location);
    addTearDown(bloc.close);

    final stopwatch = Stopwatch()..start();
    bloc.add(const ConversationComposeEvent.submitted('Send promptly'));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    stopwatch.stop();

    expect(repository.inputs, hasLength(1));
    expect(repository.inputs.single.currentLatitude, isNull);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });

  test('reuses the logical client id when unchanged text is retried', () async {
    final repository = _FakeConversationRepository()
      ..error = ApiException.customError(errorMessage: 'offline');
    final ids = _FakeClientMessageIdGenerator(
      '550e8400-e29b-41d4-a716-446655440000',
    );
    final bloc = _bloc(
      repository,
      _FakeLocationManager(_coordinate()),
      _language(),
      ids,
    );
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('Retry me'));
    await _settle();
    bloc.add(const ConversationComposeEvent.submitted('  Retry me  '));
    await _settle();

    expect(ids.generateCount, 1);
    expect(repository.inputs, hasLength(2));
    expect(repository.inputs[0].clientMessageId, ids.generatedIds.single);
    expect(repository.inputs[1].clientMessageId, ids.generatedIds.single);
  });

  test('generates a new client id when the normalized text changes', () async {
    final repository = _FakeConversationRepository()
      ..error = ApiException.customError(errorMessage: 'offline');
    final ids = _FakeClientMessageIdGenerator.sequence([
      '550e8400-e29b-41d4-a716-446655440000',
      '550e8400-e29b-41d4-a716-446655440001',
    ]);
    final bloc = _bloc(
      repository,
      _FakeLocationManager(_coordinate()),
      _language(),
      ids,
    );
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('First message'));
    await _settle();
    bloc.add(const ConversationComposeEvent.submitted('Second message'));
    await _settle();

    expect(ids.generateCount, 2);
    expect(repository.inputs.map((input) => input.clientMessageId), [
      '550e8400-e29b-41d4-a716-446655440000',
      '550e8400-e29b-41d4-a716-446655440001',
    ]);
  });

  test('retains the typed API exception after POST fails', () async {
    final error = ApiException.customError(errorMessage: 'offline');
    final repository = _FakeConversationRepository()..error = error;
    final bloc = _bloc(repository, _FakeLocationManager(_coordinate()));
    addTearDown(bloc.close);

    bloc.add(const ConversationComposeEvent.submitted('Show the error'));
    await _settle();

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(identical(bloc.state.error, error), isTrue);
    expect(bloc.state.outcome, isNull);
  });
}

ConversationComposeBloc _bloc(
  IConversationRepository repository,
  ILocationManager location, [
  AppLanguageManager? language,
  IClientMessageIdGenerator? ids,
]) => ConversationComposeBloc(
  repository,
  location,
  language ?? _language(),
  ids ?? _FakeClientMessageIdGenerator('550e8400-e29b-41d4-a716-446655440000'),
  'user-1',
);

AppLanguageManager _language() => AppLanguageManager()..updateLanguage('vi');

LocationCoordinate _coordinate({double latitude = 10, double longitude = 20}) =>
    LocationCoordinate(
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime.utc(2026, 9, 16),
    );

Future<void> _settle() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

final class _FakeConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final inputs = <CreateConversationInput>[];
  ApiException? error;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    inputs.add(input);
    if (error case final failure?) throw failure;
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }
}

final class _FakeLocationManager implements ILocationManager {
  _FakeLocationManager(this.coordinate);

  final LocationCoordinate? coordinate;
  Object? error;
  final ownerUserIds = <String?>[];

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    ownerUserIds.add(ownerUserId);
    if (error case final failure?) throw failure;
    return coordinate;
  }

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _DelayedLocationManager implements ILocationManager {
  _DelayedLocationManager(this.delay);

  final Duration delay;

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    await Future<void>.delayed(delay);
    return LocationCoordinate(
      latitude: 10,
      longitude: 20,
      timestamp: DateTime.utc(2026, 9, 16),
    );
  }

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _FakeClientMessageIdGenerator implements IClientMessageIdGenerator {
  _FakeClientMessageIdGenerator(String id) : _ids = [id];

  _FakeClientMessageIdGenerator.sequence(List<String> ids) : _ids = [...ids];

  final List<String> _ids;
  final generatedIds = <String>[];
  int generateCount = 0;

  @override
  String generate() {
    generateCount++;
    final id = _ids.removeAt(0);
    generatedIds.add(id);
    return id;
  }
}
