import {
  ConversationLanguage,
  ConversationMode,
  ConversationPersonaId,
} from '../enums';

/** Immutable first-turn settings snapshotted on a conversation. */
export class ConversationSettingsDto {
  mode!: ConversationMode;
  personaId!: ConversationPersonaId;
  language!: ConversationLanguage;
  currentLatitude!: number | null;
  currentLongitude!: number | null;
}
