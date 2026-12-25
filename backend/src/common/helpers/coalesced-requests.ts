type SharedRequest<T> = {
  controller: AbortController;
  promise: Promise<T>;
  subscribers: number;
  settled: boolean;
};

/** Equal cache misses share one request, with cancellation scoped to its consumers. */
export class CoalescedRequests<T> {
  private readonly pending = new Map<string, SharedRequest<T>>();

  async run(
    key: string,
    start: (signal: AbortSignal) => Promise<T>,
    signal?: AbortSignal,
  ): Promise<T> {
    signal?.throwIfAborted();
    let request = this.pending.get(key);
    if (!request) {
      const controller = new AbortController();
      request = {
        controller,
        promise: start(controller.signal),
        subscribers: 0,
        settled: false,
      };
      const created = request;
      this.pending.set(key, created);
      const finish = () => {
        created.settled = true;
        if (this.pending.get(key) === created) this.pending.delete(key);
      };
      void created.promise.then(finish, finish);
    }

    const active = request;
    active.subscribers++;
    let abort: (() => void) | undefined;
    try {
      if (!signal) return await active.promise;
      return await new Promise<T>((resolve, reject) => {
        abort = () => reject(signal.reason);
        signal.addEventListener('abort', abort, { once: true });
        active.promise.then(resolve, reject);
        if (signal.aborted) abort();
      });
    } finally {
      if (abort) signal?.removeEventListener('abort', abort);
      active.subscribers--;
      if (active.subscribers === 0 && !active.settled) {
        if (this.pending.get(key) === active) this.pending.delete(key);
        active.controller.abort(signal?.reason);
      }
    }
  }
}
