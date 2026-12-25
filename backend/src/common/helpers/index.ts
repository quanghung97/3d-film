import { ConfigService } from '@nestjs/config';

export * from './pagination.helper';
export * from './coalesced-requests';

// Helper functions
export const formatSchemaName = (companyId: string): string => {
  return `company_${companyId.replace(/-/g, '_')}`;
};

export const extractTenantFromToken = (token: string): string | null => {
  void token;
  // TODO: Implement JWT parsing
  return null;
};

/**
 * Type-safe getter for environment variables
 */
export const getEnvVar = <T = unknown>(
  configService: ConfigService<Record<string, unknown>>,
  key: string,
  defaultValue: T,
): T => {
  return configService.get<T>(key) ?? defaultValue;
};
