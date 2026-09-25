import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

abstract interface class IInterpretationPreferencesRepository {
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode);

  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice);

  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth);
}
