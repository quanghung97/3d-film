import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

function jpegSize(bytes) {
  for (let offset = 2; offset + 8 < bytes.length;) {
    assert.equal(bytes[offset], 0xff, "JPEG segment marker");
    const kind = bytes[offset + 1];
    const length = bytes.readUInt16BE(offset + 2);
    if (kind === 0xc0 || kind === 0xc2) {
      return [bytes.readUInt16BE(offset + 7), bytes.readUInt16BE(offset + 5)];
    }
    offset += 2 + length;
  }
  throw new Error("JPEG has no size marker");
}

for (const planet of ["venus", "mars"]) {
  test(`${planet} close-up fits the Film texture upload budget`, () => {
    const file = readFileSync(new URL(`../../assets/film_web/models/${planet}.glb`, import.meta.url));
    const jsonEnd = 20 + file.readUInt32LE(12);
    const model = JSON.parse(file.toString("utf8", 20, jsonEnd));
    for (const image of model.images) {
      const { byteOffset = 0, byteLength } = model.bufferViews[image.bufferView];
      const start = jsonEnd + 8 + byteOffset;
      const [width, height] = jpegSize(file.subarray(start, start + byteLength));
      assert.ok(width <= 2048 && height <= 1024, `${width}×${height} exceeds the mobile texture budget`);
    }
  });
}
