/**
 * App content language, shared across auth (request body), llm (prompt locale),
 * and users (onboarding + bootstrap config). Stored/transmitted as the lowercase
 * ISO-639-1 string value.
 */
export enum Language {
  VI = 'vi',
  EN = 'en',
}
