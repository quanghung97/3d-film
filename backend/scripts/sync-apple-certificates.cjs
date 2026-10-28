const { createHash, randomUUID, X509Certificate } = require('node:crypto');
const { mkdir, rename, rm, writeFile } = require('node:fs/promises');
const { join } = require('node:path');

const PKI_URL = 'https://www.apple.com/certificateauthority/';
const DEFAULT_DIRECTORY = join(
  __dirname,
  '../src/modules/payment/adapters/apple/certs',
);

function discoverRootCertificateUrls(html) {
  const headings = [...html.matchAll(/<h2\b[^>]*>([\s\S]*?)<\/h2\s*>/gi)];
  const heading = headings.find(
    (heading) =>
      heading[1]
        .replace(/<[^>]*>/g, '')
        .replace(/\s+/g, ' ')
        .trim() === 'Apple Root Certificates',
  );
  if (!heading) throw new Error('Missing Apple Root Certificates section');
  const section = html
    .slice(heading.index + heading[0].length)
    .split(/<h2\b/i, 1)[0];
  const urls = new Set();
  for (const [tag] of section.matchAll(/<a\b[^>]*>/gi)) {
    const href = tag.match(
      /\shref\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))/i,
    );
    if (!href) continue;
    const value = href[1] ?? href[2] ?? href[3];
    const url = new URL(value, PKI_URL);
    if (
      url.origin !== 'https://www.apple.com' ||
      url.username ||
      url.password ||
      !/^\/(?:certificateauthority|appleca)\/.+\.cer$/.test(url.pathname) ||
      url.search ||
      url.hash
    ) {
      throw new Error(`Unsupported Apple root certificate URL: ${value}`);
    }
    urls.add(url.href);
  }
  if (!urls.size) throw new Error('Empty Apple Root Certificates section');
  return [...urls];
}

async function fetchApple(url, fetchImpl) {
  const response = await fetchImpl(url, {
    redirect: 'error',
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok || response.redirected) {
    throw new Error(
      `Apple PKI request failed: ${url} (HTTP ${response.status})`,
    );
  }
  return response;
}

async function writeAtomic(path, contents) {
  const temporary = `${path}.${randomUUID()}.tmp`;
  try {
    await writeFile(temporary, contents, { flag: 'wx' });
    await rename(temporary, path);
  } finally {
    await rm(temporary, { force: true });
  }
}

async function syncAppleCertificates({
  directory = DEFAULT_DIRECTORY,
  fetchImpl = globalThis.fetch,
  now = Date.now(),
} = {}) {
  const response = await fetchApple(PKI_URL, fetchImpl);
  const urls = discoverRootCertificateUrls(await response.text());
  const certificates = [];
  const assets = new Map();
  for (const source of urls) {
    const downloaded = await fetchApple(source, fetchImpl);
    const cert = new X509Certificate(
      Buffer.from(await downloaded.arrayBuffer()),
    );
    if (
      !cert.ca ||
      cert.subject !== cert.issuer ||
      !cert.verify(cert.publicKey)
    ) {
      throw new Error(`Invalid self-signed Apple root certificate: ${source}`);
    }
    const validFrom = new Date(cert.validFrom);
    const validTo = new Date(cert.validTo);
    if (validFrom.getTime() > now) {
      throw new Error(`Apple root certificate is not yet valid: ${source}`);
    }
    const sha256 = createHash('sha256').update(cert.raw).digest('hex');
    console.log(
      `${validTo.getTime() <= now ? 'Skipping expired' : 'Selected'} Apple root: ` +
        `SHA-256 ${sha256}; subject ${cert.subject}; expires ${validTo.toISOString()}`,
    );
    if (validTo.getTime() <= now || assets.has(sha256)) continue;
    const file = `${sha256}.cer`;
    certificates.push({
      file,
      sha256,
      source,
      subject: cert.subject,
      validFrom: validFrom.toISOString(),
      validTo: validTo.toISOString(),
    });
    assets.set(sha256, cert.raw);
  }
  if (!certificates.length) {
    throw new Error('Apple PKI did not provide any usable root certificates');
  }

  await mkdir(directory, { recursive: true });
  for (const { file, sha256 } of certificates) {
    await writeAtomic(join(directory, file), assets.get(sha256));
  }
  const manifest = { certificates };
  await writeAtomic(
    join(directory, 'roots.json'),
    `${JSON.stringify(manifest, null, 2)}\n`,
  );
  return manifest;
}

module.exports = { syncAppleCertificates, discoverRootCertificateUrls };

if (require.main === module) {
  syncAppleCertificates().catch((error) => {
    console.error(`Apple root certificate sync failed: ${error.message}`);
    process.exitCode = 1;
  });
}
