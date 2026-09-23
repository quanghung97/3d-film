import 'entities/synastry_profile.dart';
import 'entities/synastry_turn.dart';
import 'entities/synastry_turn_page.dart';
import 'entities/synastry_wallet.dart';

abstract interface class ISynastryRepository {
  static const defaultPageSize = 20;

  Future<List<SynastryProfile>> getProfiles();
  Future<SynastryProfile> createProfile(CreateSynastryProfile input);
  Future<SynastryWallet> getWallet();
  Future<SynastryTurnPage> getTurns({
    int page = 1,
    int limit = defaultPageSize,
  });
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    SynastryAstrologyMode astrologyMode = SynastryAstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  });
  Future<SynastryTurn> openTurn(String turnId);
}
