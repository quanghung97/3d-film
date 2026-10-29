// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_language_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateUserLanguageRequest _$UpdateUserLanguageRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['language'],
    disallowNullValues: const ['language'],
  );
  return UpdateUserLanguageRequest(
    language: $enumDecode(_$AppLanguageChoiceEnumMap, json['language']),
  );
}

Map<String, dynamic> _$UpdateUserLanguageRequestToJson(
  UpdateUserLanguageRequest instance,
) => <String, dynamic>{
  'language': _$AppLanguageChoiceEnumMap[instance.language]!,
};

const _$AppLanguageChoiceEnumMap = {
  AppLanguageChoice.en: 'en',
  AppLanguageChoice.es: 'es',
  AppLanguageChoice.fr: 'fr',
  AppLanguageChoice.zh: 'zh',
  AppLanguageChoice.ja: 'ja',
  AppLanguageChoice.ko: 'ko',
  AppLanguageChoice.vi: 'vi',
};
