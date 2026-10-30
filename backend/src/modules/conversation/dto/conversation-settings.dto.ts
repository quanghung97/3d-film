import {
  ConversationLanguage,
  ConversationMode,
  ConversationPersonaId,
} from '../enums';

/**
 * Immutable first-turn settings snapshotted on a conversation. All three
 * enums are closed; consumers reject unknown values rather than substituting
 * another engine, persona, or language.
 */
export class ConversationSettingsDto {
  mode!: ConversationMode;
  personaId!: ConversationPersonaId;
  language!: ConversationLanguage;
  currentLatitude!: number | null;
  currentLongitude!: number | null;
}
