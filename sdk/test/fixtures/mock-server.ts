import * as grpc from '@grpc/grpc-js';
import { loadInterpretationPackage } from '../../src/grpc-loader';
import { SDK_PROTO_PATH } from '../../scripts/sync-proto';

export type ScriptedWireEvent = Record<string, unknown>;

export interface MockServerHandlerArgs {
  /** PascalCase RPC name the call arrived on (Chat, DeepDive, ListPersonas, …). */
  method: string;
  request: Record<string, unknown>;
  metadata: grpc.Metadata;
}

export type MockServerHandlerResult =
  | { events: ScriptedWireEvent[] }
  | { response: unknown }
  | { error: { code: number; message: string } };

export type MockServerHandler = (args: MockServerHandlerArgs) => MockServerHandlerResult;

export interface MockServer {
  port: number;
  /** Replace the scripted response for the next call(s). Applies to every RPC
   *  unless a method-specific handler was set via `setHandlerFor`. */
  setHandler(handler: MockServerHandler): void;
  /** Replace the scripted response for one RPC only. Takes precedence over the
   *  default set by `setHandler`. */
  setHandlerFor(method: string, handler: MockServerHandler): void;
  /** Metadata captured from the most recent call. */
  lastMetadata: grpc.Metadata | undefined;
  shutdown(): Promise<void>;
}

/**
 * Starts a local `InterpretationChatService` gRPC server on an ephemeral
 * port, backed by a scriptable handler, so client tests can drive any RPC
 * (`chat`, `deepDive`, `listPersonas`, …) against a real gRPC connection
 * without depending on the actual backend process.
 *
 * The same handler shape covers both streaming and unary RPCs: return
 * `{ events }` for a server-streaming method, `{ response }` for a unary
 * method, or `{ error }` to fail the call with a gRPC status code.
 */
export function startMockServer(): Promise<MockServer> {
  return new Promise((resolve, reject) => {
    const pkg = loadInterpretationPackage(SDK_PROTO_PATH);
    const serviceDef = (pkg as any).InterpretationChatService.service as Record<
      string,
      { requestStream: boolean; responseStream: boolean }
    >;

    let defaultHandler: MockServerHandler = () => ({ events: [] });
    const methodHandlers = new Map<string, MockServerHandler>();
    let lastMetadata: grpc.Metadata | undefined;

    const implementation: Record<string, (...args: unknown[]) => void> = {};
    for (const [method, attrs] of Object.entries(serviceDef)) {
      if (attrs.responseStream) {
        implementation[method] = (
          call: grpc.ServerWritableStream<Record<string, unknown>, ScriptedWireEvent>,
        ) => {
          lastMetadata = call.metadata;
          const outcome = runHandler(method, call.request, call.metadata);
          if ('error' in outcome) {
            call.emit('error', {
              code: outcome.error.code,
              message: outcome.error.message,
            } as grpc.ServiceError);
            return;
          }
          for (const event of 'events' in outcome ? outcome.events : []) {
            call.write(event);
          }
          call.end();
        };
      } else {
        implementation[method] = (
          call: grpc.ServerUnaryCall<Record<string, unknown>, unknown>,
          callback: grpc.sendUnaryData<unknown>,
        ) => {
          lastMetadata = call.metadata;
          const outcome = runHandler(method, call.request, call.metadata);
          if ('error' in outcome) {
            callback(
              {
                code: outcome.error.code,
                message: outcome.error.message,
              } as grpc.ServiceError,
              undefined,
            );
            return;
          }
          callback(null, 'response' in outcome ? outcome.response : undefined);
        };
      }
    }

    function runHandler(
      method: string,
      request: Record<string, unknown>,
      metadata: grpc.Metadata,
    ): MockServerHandlerResult {
      const handler = methodHandlers.get(method) ?? defaultHandler;
      return handler({ method, request, metadata });
    }

    const server = new grpc.Server();
    server.addService(serviceDef, implementation);

    server.bindAsync('127.0.0.1:0', grpc.ServerCredentials.createInsecure(), (err, port) => {
      if (err) {
        reject(err);
        return;
      }
      resolve({
        port,
        setHandler(handler) {
          defaultHandler = handler;
        },
        setHandlerFor(method, handler) {
          methodHandlers.set(method, handler);
        },
        get lastMetadata() {
          return lastMetadata;
        },
        shutdown() {
          return new Promise<void>((res) => server.tryShutdown(() => res()));
        },
      } as MockServer);
    });
  });
}
