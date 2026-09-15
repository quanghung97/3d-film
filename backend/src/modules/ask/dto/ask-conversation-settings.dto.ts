import { AskLanguage, AskMode, AskPersonaId } from '../enums';

/** Immutable first-turn settings snapshotted on a conversation. */
export class AskConversationSettingsDto {
  mode!: AskMode;
  personaId!: AskPersonaId;
  language!: AskLanguage;
  currentLatitude!: number;
  currentLongitude!: number;
}
