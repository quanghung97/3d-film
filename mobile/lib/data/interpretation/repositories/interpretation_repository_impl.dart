import 'package:injectable/injectable.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Backend-backed implementation of the life-map interpretation contract.
@LazySingleton(as: IInterpretationRepository)
class InterpretationRepositoryImpl implements IInterpretationRepository {
  InterpretationRepositoryImpl(
    this._api,
    this._streamDataSource,
    this._languageManager,
  );

  final InterpretationApi _api;
  final InterpretationStreamDataSource _streamDataSource;
  final AppLanguageManager _languageManager;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async => guardFailure(() async {
    final request = InterpretationDeepDiveRequest.fromUser(
      domain,
      userEntity: user,
      language: ConversationLanguage.fromWireValue(
        _languageManager.languageCode,
      ),
    );
    return (await _api.getInterpretation(request)).requireData().toEntity();
  });

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => _streamDataSource.streamInterpretation(
    InterpretationDeepDiveRequest.fromUser(
      domain,
      userEntity: user,
      language: ConversationLanguage.fromWireValue(
        _languageManager.languageCode,
      ),
    ),
  );
}
