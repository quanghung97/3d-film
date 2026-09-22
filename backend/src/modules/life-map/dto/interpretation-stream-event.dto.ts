import { InterpretationDto } from './interpretation.dto';

/** Public SSE frame emitted while an interpretation is generated. */
export type InterpretationStreamEventDto =
  | {
      sequence: number;
      kind: 'text_delta';
      content: string;
    }
  | {
      sequence: number;
      kind: 'done';
      interpretation: InterpretationDto;
    }
  | {
      sequence: number;
      kind: 'error';
      code: string;
    };
