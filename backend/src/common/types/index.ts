// TypeScript types
export type TenantContext = {
  companyId: string;
  schema: string;
  userId: string;
};

export type ApiResponse<T> = {
  success: true;
  message: string;
  data: T | null;
  meta?: Record<string, unknown>;
};
