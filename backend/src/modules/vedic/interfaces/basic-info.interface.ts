import type { BASIC_INFO_PLANET_IDS } from '../constants';

export type BasicInfoMode = 'vedic' | 'western';
export type BasicInfoLanguage = 'en' | 'vi';
export type BasicInfoPlanetId = (typeof BASIC_INFO_PLANET_IDS)[number];

export interface BasicInfoQuery<TId extends number | string> {
  mode: BasicInfoMode;
  ids?: TId[];
}

export interface BasicInfoItem<TId extends number | string = number | string> {
  id: TId;
  name: string;
  meaning: string;
}

export interface BasicInfoMansion extends BasicInfoItem<number> {
  segments: Array<{ number: 1 | 2 | 3 | 4; meaning: string }>;
}

export interface BasicInfoCatalog<TItem extends BasicInfoItem = BasicInfoItem> {
  mode: BasicInfoMode;
  language: BasicInfoLanguage;
  items: TItem[];
}
