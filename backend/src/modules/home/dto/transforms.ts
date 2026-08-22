import type { TransformFnParams } from 'class-transformer';

/**
 * Splits a comma-separated query string into a `string[]` (trimmed, empties
 * dropped). Already-array values are normalized in place; a missing/empty value
 * yields `undefined` so the field stays `@IsOptional`. Mirrors the partner core
 * vedic query-array convention (e.g. `planets=sun,moon` → ['sun','moon']).
 */
export const toArray = ({ value }: TransformFnParams): string[] | undefined => {
  if (value === undefined || value === null || value === '') {
    return undefined;
  }
  const list = Array.isArray(value) ? value : String(value).split(',');
  return list.map((v) => String(v).trim()).filter((v) => v.length > 0);
};
