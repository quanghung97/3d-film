import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/synastry/apis/synastry_api.dart';
import 'package:lifelight/data/synastry/datasources/synastry_stream_data_source.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_profile_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_wallet_response.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';

@LazySingleton(as: ISynastryRepository)
class SynastryRepositoryImpl implements ISynastryRepository {
  SynastryRepositoryImpl(
    this._api,
    this._streamSource,
    this._sessionStore,
    this._appLanguageManager,
  );

  final SynastryApi _api;
  final SynastryStreamDataSource _streamSource;
  final LocalAuthSessionStore _sessionStore;
  final AppLanguageManager _appLanguageManager;

  @override
  Future<List<SynastryProfile>> getProfiles() async => guardFailure(() async {
    return (await _api.getProfiles())
        .requireData()
        .map((profile) => profile.toEntity())
        .toList(growable: false);
  });

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async =>
      guardFailure(() async {
        return (await _api.createProfile(
          input.toRequest(),
        )).requireData().toEntity();
      });

  @override
  Future<SynastryWallet> getWallet() async => guardFailure(() async {
    return (await _api.getWallet()).requireData().toEntity();
  });

  @override
  Future<SynastryTurnPage> getTurns({
    int page = 1,
    int limit = ISynastryRepository.defaultPageSize,
  }) async => guardFailure(() async {
    final response = await _api.getTurns(page: page, limit: limit);
    return SynastryTurnPage(
      turns: response
          .requireData()
          .map((turn) => turn.toEntity())
          .toList(growable: false),
      hasNextPage: response.meta?.hasNextPage ?? false,
    );
  });

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async => guardFailure(() async {
    final language = _appLanguageManager.languageCode;
    final readingVoice =
        (await _sessionStore.read())?.cachedUser.readingVoice ??
        ReadingVoiceEnum.beginnerFriendly;
    return (await _api.submitTurn(
      CreateSynastryTurnRequest(
        profileId: profileId,
        relationshipIntent: relationshipIntent,
        astrologyMode: astrologyMode,
        dashaWindowPreset: windowPreset,
        readingVoice: readingVoice,
        language: language,
      ),
    )).requireData().toEntity();
  });

  @override
  Future<SynastryTurn> getTurn(String turnId) async => guardFailure(() async {
    return (await _api.getTurn(turnId)).requireData().toEntity();
  });

  @override
  Future<SynastryTurn> openTurn(String turnId) async => guardFailure(() async {
    return (await _api.openTurn(turnId)).requireData().toEntity();
  });

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      _streamSource.streamTurn(turnId, after: after);
}
