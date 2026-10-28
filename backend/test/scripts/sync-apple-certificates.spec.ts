// @ts-nocheck
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { createHash, X509Certificate } from 'node:crypto';
import { mkdtemp, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { jest } from '@jest/globals';

const require = createRequire(import.meta.url);
const scriptPath = fileURLToPath(
  new URL('../../scripts/sync-apple-certificates.cjs', import.meta.url),
);
const { discoverRootCertificateUrls, syncAppleCertificates } = require(
  scriptPath,
);
const PKI_URL = 'https://www.apple.com/certificateauthority/';
const ROOT_URL = 'https://www.apple.com/appleca/root.cer';
const NEXT_ROOT_URL = 'https://www.apple.com/certificateauthority/new-root.cer';
const NOW = Date.UTC(2026, 9, 28);
const fixture = (file) =>
  readFile(new URL(`./fixtures/${file}`, import.meta.url));
const page = (...urls) =>
  `<h2>Apple Root Certificates</h2>${urls
    .map((url) => `<a href="${url}">Root</a>`)
    .join('')}<h2>Apple Intermediate Certificates</h2>`;
const fetchResponses = (responses) =>
  jest.fn(async (url) => {
    const response = responses[url];
    if (response instanceof Error) throw response;
    if (response === undefined)
      throw new Error(`Unexpected fetch: ${String(url)}`);
    return new Response(response);
  });

describe('discoverRootCertificateUrls', () => {
  it('discovers roots only within the Apple Root Certificates h2 section', () => {
    const html = `
      <h2>Before</h2><a href="/certificateauthority/before.cer">Other</a>
      <h2 class="title"><span>Apple Root Certificates</span></h2>
      <a href="/appleca/new-root.cer">New root</a>
      <a href="https://www.apple.com/certificateauthority/root.cer">Root</a>
      <h2>Apple Intermediate Certificates</h2>
      <a href="/certificateauthority/intermediate.cer">Intermediate</a>`;

    expect(discoverRootCertificateUrls(html)).toEqual([
      'https://www.apple.com/appleca/new-root.cer',
      'https://www.apple.com/certificateauthority/root.cer',
    ]);
  });

  it.each([
    [
      'missing',
      '<h2>Other Certificates</h2><a href="/appleca/root.cer">Root</a>',
    ],
    ['empty', '<h2>Apple Root Certificates</h2><h2>Other</h2>'],
    [
      'malformed',
      '<h2>Apple Root Certificates<a href="/appleca/root.cer">Root</a>',
    ],
  ])('rejects a %s root section', (_, html) => {
    expect(() => discoverRootCertificateUrls(html)).toThrow(
      /Apple Root Certificates/,
    );
  });

  it.each([
    'http://www.apple.com/appleca/root.cer',
    'https://apple.com/appleca/root.cer',
    'https://www.apple.com.example.org/appleca/root.cer',
    'https://example.org/appleca/root.cer',
    'https://user@www.apple.com/appleca/root.cer',
    'https://user:password@www.apple.com/appleca/root.cer',
    'https://www.apple.com/other/root.cer',
    'https://www.apple.com/appleca-other/root.cer',
    'https://www.apple.com/appleca/root.pem',
    'https://www.apple.com/appleca/root.cer?version=2',
    'https://www.apple.com/appleca/root.cer#root',
    'https://www.apple.com:444/appleca/root.cer',
    'javascript:alert(1)',
  ])('rejects unsupported link %s instead of silently omitting it', (url) => {
    expect(() => discoverRootCertificateUrls(page(ROOT_URL, url))).toThrow(
      /Unsupported Apple root certificate URL/,
    );
  });

  it('accepts relative hrefs and removes duplicate URLs', () => {
    expect(
      discoverRootCertificateUrls(
        page('root.cer', '/certificateauthority/root.cer'),
      ),
    ).toEqual(['https://www.apple.com/certificateauthority/root.cer']);
  });

  it('rejects unsupported unquoted hrefs inside the selected section', () => {
    expect(() =>
      discoverRootCertificateUrls(
        '<h2>Apple Root Certificates</h2><a href=https://example.org/root.cer>Root</a>',
      ),
    ).toThrow(/Unsupported Apple root certificate URL/);
  });

  it('ends the selected section at the next h2 opening tag', () => {
    expect(
      discoverRootCertificateUrls(
        `<h2>Apple Root Certificates</h2><a href="${ROOT_URL}">Root</a>
        <h2>Other section<a href="https://example.org/other.cer">Other</a>`,
      ),
    ).toEqual([ROOT_URL]);
  });
});

describe('syncAppleCertificates', () => {
  let directory;
  let root;
  let nextRoot;
  let log;

  beforeEach(async () => {
    directory = await mkdtemp(join(tmpdir(), 'apple-cert-sync-'));
    root = await fixture('apple-root.cer');
    nextRoot = await fixture('apple-root-g2.cer');
    log = jest.spyOn(console, 'log').mockImplementation(() => {});
  });

  afterEach(async () => {
    log.mockRestore();
    await rm(directory, { recursive: true, force: true });
  });

  const sync = (directory, fetchImpl) =>
    syncAppleCertificates({ directory, fetchImpl, now: NOW });

  it('automatically publishes a newly discovered valid root without an allowlist', async () => {
    const fetchImpl = fetchResponses({
      [PKI_URL]: page(NEXT_ROOT_URL),
      [NEXT_ROOT_URL]: nextRoot,
    });

    const manifest = await sync(directory, fetchImpl);
    const cert = new X509Certificate(nextRoot);
    const sha256 = createHash('sha256').update(cert.raw).digest('hex');

    expect(manifest).toEqual({
      certificates: [
        {
          file: `${sha256}.cer`,
          sha256,
          source: NEXT_ROOT_URL,
          subject: cert.subject,
          validFrom: new Date(cert.validFrom).toISOString(),
          validTo: new Date(cert.validTo).toISOString(),
        },
      ],
    });
    expect(
      JSON.parse(await readFile(join(directory, 'roots.json'), 'utf8')),
    ).toEqual(manifest);
    expect(
      await readFile(join(directory, manifest.certificates[0].file)),
    ).toEqual(cert.raw);
    expect(log.mock.calls.flat().join('\n')).toEqual(
      expect.stringContaining(sha256),
    );
    expect(log.mock.calls.flat().join('\n')).toEqual(
      expect.stringContaining(cert.subject),
    );
    expect(log.mock.calls.flat().join('\n')).toEqual(
      expect.stringContaining(new Date(cert.validTo).toISOString()),
    );
    for (const [, options] of fetchImpl.mock.calls) {
      expect(options.redirect).toBe('error');
      expect(options.signal).toBeInstanceOf(AbortSignal);
    }
    expect(fetchImpl.mock.calls.map(([url]) => url)).toEqual([
      PKI_URL,
      NEXT_ROOT_URL,
    ]);
    expect(await readdir(directory)).toEqual(
      expect.arrayContaining(['roots.json', `${sha256}.cer`]),
    );
    expect(
      (await readdir(directory)).some((file) => file.endsWith('.tmp')),
    ).toBe(false);
  });

  it('deduplicates certificates by their actual DER SHA-256 fingerprint', async () => {
    const fetchImpl = fetchResponses({
      [PKI_URL]: page(ROOT_URL, NEXT_ROOT_URL),
      [ROOT_URL]: root,
      [NEXT_ROOT_URL]: new X509Certificate(root).toString(),
    });

    const manifest = await sync(directory, fetchImpl);

    expect(manifest.certificates).toHaveLength(1);
    expect(
      await readFile(join(directory, manifest.certificates[0].file)),
    ).toEqual(new X509Certificate(root).raw);
  });

  it.each(['download', 'invalid certificate', 'invalid self-signature'])(
    'preserves the previous manifest and selected root after a later %s failure',
    async (failure) => {
      const previous = await sync(
        directory,
        fetchResponses({ [PKI_URL]: page(ROOT_URL), [ROOT_URL]: root }),
      );
      const before = await readFile(join(directory, 'roots.json'));
      const selectedBefore = await readFile(
        join(directory, previous.certificates[0].file),
      );
      const invalidSignature = Buffer.from(nextRoot);
      invalidSignature[invalidSignature.length - 1] ^= 1;
      const failureResponse = {
        download: new Error('Download failed'),
        'invalid certificate': Buffer.from('not a certificate'),
        'invalid self-signature': invalidSignature,
      }[failure];
      const fetchImpl = fetchResponses({
        [PKI_URL]: page(NEXT_ROOT_URL, ROOT_URL),
        [NEXT_ROOT_URL]: nextRoot,
        [ROOT_URL]: failureResponse,
      });

      await expect(sync(directory, fetchImpl)).rejects.toThrow();

      expect(await readFile(join(directory, 'roots.json'))).toEqual(before);
      expect(
        await readFile(join(directory, previous.certificates[0].file)),
      ).toEqual(selectedBefore);
      expect(await readdir(directory)).toHaveLength(2);
    },
  );

  it('skips expired roots and reports their fingerprint and expiry', async () => {
    const expired = await fixture('apple-root-expired.cer');
    const fetchImpl = fetchResponses({
      [PKI_URL]: page(ROOT_URL, NEXT_ROOT_URL),
      [ROOT_URL]: expired,
      [NEXT_ROOT_URL]: nextRoot,
    });

    const manifest = await sync(directory, fetchImpl);

    expect(manifest.certificates).toHaveLength(1);
    expect(manifest.certificates[0].source).toBe(NEXT_ROOT_URL);
    expect(log.mock.calls.flat().join('\n')).toEqual(
      expect.stringContaining(
        createHash('sha256').update(expired).digest('hex'),
      ),
    );
    expect(log.mock.calls.flat().join('\n')).toMatch(/expired/i);
  });

  it('fails without publishing when every discovered root is expired', async () => {
    const fetchImpl = fetchResponses({
      [PKI_URL]: page(ROOT_URL),
      [ROOT_URL]: await fixture('apple-root-expired.cer'),
    });

    await expect(sync(directory, fetchImpl)).rejects.toThrow(/usable|valid/i);

    expect(await readdir(directory)).toEqual([]);
  });

  it('rejects a correctly self-signed CA whose validity begins in the future', async () => {
    const future = await fixture('future-root.cer');
    const cert = new X509Certificate(future);
    expect(cert.ca).toBe(true);
    expect(cert.subject).toBe(cert.issuer);
    expect(cert.verify(cert.publicKey)).toBe(true);
    const fetchImpl = fetchResponses({
      [PKI_URL]: page(ROOT_URL),
      [ROOT_URL]: future,
    });

    await expect(sync(directory, fetchImpl)).rejects.toThrow(
      /future|not yet valid/i,
    );

    expect(await readdir(directory)).toEqual([]);
  });

  it.each(['discovery', 'certificate'])(
    'rejects an HTTP error during %s',
    async (stage) => {
      const fetchImpl = jest.fn(async (url) =>
        stage === 'discovery' || url === ROOT_URL
          ? new Response('', { status: 503 })
          : new Response(page(ROOT_URL)),
      );

      await expect(sync(directory, fetchImpl)).rejects.toThrow(/503/);

      expect(await readdir(directory)).toEqual([]);
    },
  );

  it.each(['discovery', 'certificate'])(
    'rejects a redirect during %s',
    async (stage) => {
      const fetchImpl = jest.fn(async (url) => {
        if (stage === 'discovery' || url === ROOT_URL) {
          return new Response('', {
            status: 302,
            headers: { Location: 'https://example.org/root.cer' },
          });
        }
        return new Response(page(ROOT_URL));
      });

      await expect(sync(directory, fetchImpl)).rejects.toThrow(/302|redirect/i);

      expect(await readdir(directory)).toEqual([]);
    },
  );

  it('rejects a discovery failure before downloading or changing existing assets', async () => {
    await writeFile(join(directory, 'roots.json'), 'previous manifest');
    const fetchImpl = fetchResponses({
      [PKI_URL]: '<h2>Other section</h2>',
    });

    await expect(sync(directory, fetchImpl)).rejects.toThrow(
      /Apple Root Certificates/,
    );

    expect(await readFile(join(directory, 'roots.json'), 'utf8')).toBe(
      'previous manifest',
    );
    expect(fetchImpl).toHaveBeenCalledTimes(1);
  });
});
