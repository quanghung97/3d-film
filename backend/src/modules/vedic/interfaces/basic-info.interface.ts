import type { Language } from '@common/enums';
import type { BASIC_INFO_PLANET_IDS } from '../constants';

export type BasicInfoMode = 'vedic' | 'western';
export type BasicInfoLanguage = `${Language}`;
export type BasicInfoPlanetId = (typeof BASIC_INFO_PLANET_IDS)[number];
export type BasicInfoGroup = 'houses' | 'signs' | 'planets' | 'mansions';

export interface BasicInfoSourceItem {
  name: string;
  meaning: string;
  segments?: Record<string, string>;
}

export type BasicInfoSource = Record<
  BasicInfoGroup,
  Record<string, BasicInfoSourceItem>
>;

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
