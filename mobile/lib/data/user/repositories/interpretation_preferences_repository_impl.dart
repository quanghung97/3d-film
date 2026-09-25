import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/user/apis/user_api.dart';
import 'package:lifelight/data/user/models/update_interpretation_preferences_request.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';

@LazySingleton(as: IInterpretationPreferencesRepository)
class InterpretationPreferencesRepository
    implements IInterpretationPreferencesRepository {
  const InterpretationPreferencesRepository(this._userApi);

  final UserApi _userApi;

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async {
    try {
      final response = await _userApi.updateInterpretationPreferences(
        UpdateInterpretationPreferencesRequest(mode: mode),
      );
      return response.data!.toEntity();
    } catch (e) {
      throw ApiException.error(e);
    }
  }

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) async {
    try {
      final response = await _userApi.updateInterpretationPreferences(
        UpdateInterpretationPreferencesRequest(readingVoice: readingVoice),
      );
      return response.data!.toEntity();
    } catch (e) {
      throw ApiException.error(e);
    }
  }

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) async {
    try {
      final response = await _userApi.updateInterpretationPreferences(
        UpdateInterpretationPreferencesRequest(readingDepth: readingDepth),
      );
      return response.data!.toEntity();
    } catch (e) {
      throw ApiException.error(e);
    }
  }
}
