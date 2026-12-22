declare module "@piper-plus/g2p/en" {
  export class EnglishG2P {
    constructor(options: { cmuDict: Record<string, string> });
    phonemize(text: string): { tokens: string[] };
  }
  export function normalizeAndTokenize(text: string): string[];
}
declare module "n2words/es" {
  export function toCardinal(value: string): string;
}
declare module "n2words/fr" {
  export function toCardinal(value: string): string;
}
declare module "n2words/ko" {
  export function toCardinal(value: string): string;
}
declare module "n2words/zh-Hans-CN" {
  export function toCardinal(value: string, options: { formal: boolean }): string;
}
