// TypeScript types
export type TenantContext = {
  companyId: string;
  schema: string;
  userId: string;
};

export type ApiResponse<T> = {
  data: T;
  message: string;
  statusCode: number;
};
