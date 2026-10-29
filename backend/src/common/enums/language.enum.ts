/**
 * App content language, shared across auth (request body), llm (prompt locale),
 * and users (onboarding + bootstrap config). Stored/transmitted as the lowercase
 * ISO-639-1 string value.
 */
export enum Language {
  VI = 'vi',
  EN = 'en',
  DE = 'de',
  ES = 'es',
  FR = 'fr',
  HI = 'hi',
  JA = 'ja',
  KO = 'ko',
  NL = 'nl',
  PL = 'pl',
  PT = 'pt',
  RU = 'ru',
  TH = 'th',
  TR = 'tr',
  ZH = 'zh',
  IT = 'it',
  AR = 'ar',
  ID = 'id',
}
