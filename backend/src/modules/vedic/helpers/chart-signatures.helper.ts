import { Language } from '@common/enums';
import type {
  LocalizedChartSignature,
  PartnerChartSignature,
} from '../interfaces/chart-signature.interface';

export function localizeChartSignatures(
  signatures: PartnerChartSignature[] | undefined,
  language?: string,
): LocalizedChartSignature[] {
  const locale = language === Language.VI ? Language.VI : Language.EN;
  return (signatures ?? []).map(({ content, ...signature }) => ({
    ...signature,
    ...content[locale],
  }));
}
