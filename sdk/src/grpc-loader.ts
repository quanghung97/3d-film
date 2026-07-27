import * as grpc from '@grpc/grpc-js';
import * as protoLoader from '@grpc/proto-loader';

/**
 * Loads the interpretation-chat proto at runtime and returns the loaded
 * package definition object (a `grpc.GrpcObject`), mirroring the loader
 * options the backend uses in `backend/src/main.ts` for the server side.
 * `oneofs: true` is required for the `ChatEvent` payload oneof to resolve
 * as a discriminated field on the wire message.
 */
export function loadInterpretationPackage(protoPath: string): grpc.GrpcObject {
  const packageDefinition = protoLoader.loadSync(protoPath, {
    keepCase: false,
    longs: String,
    enums: String,
    defaults: true,
    oneofs: true,
  });

  const loaded = grpc.loadPackageDefinition(packageDefinition) as any;
  return loaded.core_vedic.interpretation.v1;
}
