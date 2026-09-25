import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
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
  SynastryRepositoryImpl(this._api, this._streamSource);

  final SynastryApi _api;
  final SynastryStreamDataSource _streamSource;

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    try {
      return (await _api.getProfiles())
          .requireData()
          .map((profile) => profile.toEntity())
          .toList(growable: false);
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async {
    try {
      return (await _api.createProfile(
        input.toRequest(),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryWallet> getWallet() async {
    try {
      return (await _api.getWallet()).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryTurnPage> getTurns({
    int page = 1,
    int limit = ISynastryRepository.defaultPageSize,
  }) async {
    try {
      final response = await _api.getTurns(page: page, limit: limit);
      return SynastryTurnPage(
        turns: response
            .requireData()
            .map((turn) => turn.toEntity())
            .toList(growable: false),
        hasNextPage: response.meta?.hasNextPage ?? false,
      );
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    try {
      return (await _api.submitTurn(
        CreateSynastryTurnRequest(
          profileId: profileId,
          relationshipIntent: relationshipIntent,
          astrologyMode: astrologyMode,
          dashaWindowPreset: windowPreset,
        ),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryTurn> getTurn(String turnId) async {
    try {
      return (await _api.getTurn(turnId)).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    try {
      return (await _api.openTurn(turnId)).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      _streamSource.streamTurn(turnId, after: after);
}
