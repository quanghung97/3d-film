// Pagination / response envelopes
export * from './pagination-query.dto';
export * from './cursor-query.dto';
export * from './paginated-response.dto';
export * from './api-response.dto';

// Legacy plain-class pagination input — NOT bindable from @Query (constructor-based,
// no class-validator decorators). Use PaginationQueryDto for new endpoints.
export class PaginationDto {
  page: number = 1;
  limit: number = 20;
  skip: number = 0;

  constructor(page?: number, limit?: number) {
    this.page = page || 1;
    this.limit = Math.min(limit || 20, 100);
    this.skip = (this.page - 1) * this.limit;
  }
}

// Response DTO wrapper
export class ResponseDto<T> {
  data: T;
  message: string;
  statusCode: number;
  timestamp: Date;

  constructor(data: T, message: string = 'Success', statusCode: number = 200) {
    this.data = data;
    this.message = message;
    this.statusCode = statusCode;
    this.timestamp = new Date();
  }
}
