import { join } from 'node:path';
import { Inject, Injectable, OnModuleDestroy } from '@nestjs/common';
import {
  Client,
  credentials,
  loadPackageDefinition,
  Metadata,
  type ServiceError,
  type CallOptions,
} from '@grpc/grpc-js';
import { loadSync } from '@grpc/proto-loader';
import type { AppConfig } from '@/config/app.config';
import type { ChartFilmDto } from '../dto/chart-film.dto';

type FilmRequest = Omit<ChartFilmDto, 'notifyWhenReady'> & {
  customerId: string;
  chartId: string;
};
type FilmResponse =
  | { status: 'pending'; retryAfterMs: number }
  | { status: 'ready'; manifest: Record<string, unknown> }
  | { status: 'failed'; errorCode: string };

interface FilmClient extends Client {
  requestFilm(
    request: FilmRequest,
    metadata: Metadata,
    options: CallOptions,
    callback: (error: ServiceError | null, response?: FilmResponse) => void,
  ): void;
}

@Injectable()
export class VedicChartFilmClient implements OnModuleDestroy {
  private client?: FilmClient;

  constructor(@Inject('APP_CONFIG') private readonly config: AppConfig) {}

  requestFilm(request: FilmRequest): Promise<FilmResponse> {
    return new Promise((resolve, reject) => {
      const vedic = this.config.vedic;
      const client = (this.client ??= this.createClient(vedic));
      const authorization = new Metadata();
      authorization.set('authorization', `Bearer ${vedic.partnerApiKey}`);

      client.requestFilm(
        request,
        authorization,
        { deadline: Date.now() + vedic.grpcUnaryTimeoutMs },
        (error, response) => {
          if (error) reject(error);
          else if (response) resolve(response);
          else reject(new Error('Empty chart film response'));
        },
      );
    });
  }

  onModuleDestroy(): void {
    this.client?.close();
  }

  private createClient(vedic: AppConfig['vedic']): FilmClient {
    const definition = loadSync(join(__dirname, '../proto/chart-film.proto'), {
      arrays: true,
    });
    const pkg = loadPackageDefinition(definition) as unknown as {
      core_vedic: {
        interpretation: {
          v1: {
            ChartFilmService: new (
              ...args: ConstructorParameters<typeof Client>
            ) => FilmClient;
          };
        };
      };
    };
    const { ChartFilmService } = pkg.core_vedic.interpretation.v1;
    return new ChartFilmService(
      `${vedic.grpcHost}:${vedic.grpcPort}`,
      vedic.grpcUseTls ? credentials.createSsl() : credentials.createInsecure(),
    );
  }
}
