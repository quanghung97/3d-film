import http from 'node:http';
import net from 'node:net';
import { performance } from 'node:perf_hooks';

const connection = Symbol('prepared HTTP connection');
const pause = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

export async function prepareHttpUsers(url, users) {
  const target = new URL(url);
  if (target.protocol !== 'http:')
    throw new Error('Only local HTTP is supported');
  if (!['127.0.0.1', '[::1]'].includes(target.hostname)) {
    throw new Error(
      'HTTP performance target must be a literal loopback address',
    );
  }
  const startedAt = performance.now();
  const prepared = [];
  const sockets = [];
  try {
    for (let offset = 0; offset < users.length; offset += 16) {
      const batch = await Promise.all(
        users.slice(offset, offset + 16).map(async (user) => {
          const socket = await new Promise((resolve, reject) => {
            const stream = net.createConnection({
              host: target.hostname.replace(/^\[|\]$/g, ''),
              port: Number(target.port || 80),
            });
            sockets.push(stream);
            stream.setTimeout(10_000, () => {
              const error = new Error(
                'TCP preparation timed out after 10000ms',
              );
              error.code = 'ETIMEDOUT';
              stream.destroy(error);
            });
            stream.once('error', reject);
            stream.once('connect', () => {
              stream.setTimeout(0);
              stream.off('error', reject);
              // An idle prepared socket can close before the request starts.
              stream.on('error', () => {});
              resolve(stream);
            });
          });
          const agent = new http.Agent({ keepAlive: false, maxSockets: 1 });
          let available = socket;
          // Agent.createConnection may return a connected stream directly.
          agent.createConnection = () => {
            if (!available || available.destroyed)
              throw new Error('Prepared TCP socket is unavailable');
            const ready = available;
            available = undefined;
            return ready;
          };
          return {
            ...user,
            [connection]: { url: target.href, socket, agent, used: false },
          };
        }),
      );
      prepared.push(...batch);
      await pause(5);
    }
    return { users: prepared, prepMs: performance.now() - startedAt };
  } catch (error) {
    closeHttpUsers(prepared);
    for (const socket of sockets) socket.destroy();
    throw error;
  }
}

export async function callUpcoming(user, { signal } = {}) {
  const state = user[connection];
  if (!state) throw new Error('User has no prepared HTTP connection');
  if (state.used) throw new Error('Prepared HTTP connection was already used');
  state.used = true;
  const target = new URL('/api/v1/home/upcoming-transits', state.url);
  target.searchParams.set('language', user.language);
  let status;
  try {
    return await new Promise((resolve, reject) => {
      const request = http.request(
        target,
        {
          method: 'GET',
          agent: state.agent,
          signal,
          headers: { 'x-performance-user': user.userId },
        },
        (response) => {
          status = response.statusCode;
          const chunks = [];
          response.on('data', (chunk) => chunks.push(chunk));
          response.once('error', reject);
          response.once('end', () => {
            try {
              const body = JSON.parse(Buffer.concat(chunks).toString('utf8'));
              if (status < 200 || status >= 300)
                throw new Error(
                  String(body.message ?? body.code ?? 'request failed').slice(
                    0,
                    150,
                  ),
                );
              if (!Array.isArray(body.cards) || typeof body.asOf !== 'string')
                throw new Error('Unexpected upcoming response contract');
              resolve({
                cards: body.cards.length,
                pages: Number(response.headers['x-performance-grpc-pages']),
              });
            } catch (error) {
              reject(error);
            }
          });
        },
      );
      request.once('error', reject);
      request.end();
    });
  } catch (error) {
    const detail = [
      error.code,
      error.message,
      error.cause?.code,
      error.cause?.message,
    ]
      .filter(Boolean)
      .join(': ');
    const wrapped = new Error(`HTTP ${status ?? 'transport'}: ${detail}`, {
      cause: error,
    });
    wrapped.status = status;
    wrapped.code = error.code ?? error.cause?.code;
    throw wrapped;
  } finally {
    state.agent.destroy();
    state.socket.destroy();
  }
}

export function closeHttpUsers(users) {
  for (const user of users) {
    user[connection]?.agent.destroy();
    user[connection]?.socket.destroy();
  }
}
