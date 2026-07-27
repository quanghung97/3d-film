import { status as GrpcStatus } from '@grpc/grpc-js';

/** Base class for all typed errors this SDK throws. */
export class JyotishError extends Error {
  constructor(
    public readonly code: number,
    message: string,
  ) {
    super(message);
    this.name = new.target.name;
  }
}

export class JyotishAuthError extends JyotishError {}
export class JyotishInvalidArgumentError extends JyotishError {}
export class JyotishSessionNotFoundError extends JyotishError {}
export class JyotishModelError extends JyotishError {}
export class JyotishInternalError extends JyotishError {}

interface GrpcServiceErrorLike {
  code?: number;
  message?: string;
}

/** Maps a raw `@grpc/grpc-js` `ServiceError` to a typed `JyotishError`. */
export function mapGrpcError(err: GrpcServiceErrorLike): JyotishError {
  const message = err.message ?? 'Unknown gRPC error';
  switch (err.code) {
    case GrpcStatus.UNAUTHENTICATED:
      return new JyotishAuthError(err.code, message);
    case GrpcStatus.INVALID_ARGUMENT:
      return new JyotishInvalidArgumentError(err.code, message);
    case GrpcStatus.NOT_FOUND:
      return new JyotishSessionNotFoundError(err.code, message);
    case GrpcStatus.UNAVAILABLE:
      return new JyotishModelError(err.code, message);
    default:
      return new JyotishInternalError(err.code ?? GrpcStatus.INTERNAL, message);
  }
}
