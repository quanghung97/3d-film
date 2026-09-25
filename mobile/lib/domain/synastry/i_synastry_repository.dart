import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'entities/synastry_profile.dart';
import 'entities/synastry_stream_event.dart';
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
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  });

  /// Reads one turn without opening it — the poll target the pending view
  /// uses to learn a queued reading has been answered. Never carries reading
  /// content: revealing that is [openTurn]'s job.
  Future<SynastryTurn> getTurn(String turnId);
  Future<SynastryTurn> openTurn(String turnId);

  /// Replays the opened reading's narrative as it is generated, resuming
  /// after [after]. Cold: listening opens the request, cancelling closes it.
  /// Only an opened, unlocked turn streams; presentation access is decided by
  /// the returned turn and the reading screen.
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after});
}
