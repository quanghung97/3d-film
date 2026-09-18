import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

abstract interface class IInterpretationPreferencesRepository {
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice);

  Future<UserEntity> updateReadingDepth(ReadingLengthEnum readingDepth);
}
