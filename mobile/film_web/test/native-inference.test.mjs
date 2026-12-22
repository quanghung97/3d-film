import assert from "node:assert/strict";
import { test } from "node:test";
import { Tensor } from "onnxruntime-web/wasm";
import { encodeTensors, decodeTensors, openNativeSession } from "../interactive/src/voice/native-inference.ts";

test("native Film tensors retain their dimensions and exact typed samples across unaligned buffers", () => {
  const tensors = {
    pad: new Tensor("bool", new Uint8Array([1, 0, 1]), [1, 3]),
    ids: new Tensor("int64", new BigInt64Array([1n, 400n, -1n]), [1, 3]),
    speech: new Tensor("float32", new Float32Array([0.5, -0.25]), [1, 2]),
  };
  const packed = encodeTensors(tensors, ["speech"]);
  const decoded = decodeTensors(packed.buffer);
  for (const [name, tensor] of Object.entries(tensors)) {
    assert.equal(decoded[name].type, tensor.type);
    assert.deepEqual(decoded[name].dims, tensor.dims);
    assert.deepEqual(decoded[name].data, tensor.data);
  }
  assert.throws(() => decodeTensors(packed.buffer.slice(0, packed.byteLength - 1)));
});

test("the native session requests only the specified outputs over the loopback transport", async () => {
  const previous = globalThis.fetch;
  const requests = [];
  globalThis.fetch = async (url, options) => {
    requests.push([url, options]);
    if (url.endsWith("/open")) {
      return Response.json({ session: 1, outputs: ["waveform", "durations"] });
    }
    return new Response(encodeTensors({ waveform: new Tensor("float32", new Float32Array([0.25]), [1]) }));
  };
  try {
    const session = await openNativeSession("/native-voice/token", "en", "model.onnx");
    const output = await session.run({ ids: new Tensor("int64", new BigInt64Array([1n]), [1]) }, ["waveform"]);
    assert.deepEqual(JSON.parse(requests[0][1].body), { locale: "en", name: "model.onnx" });
    assert.equal(requests[1][0], "/native-voice/token/run/1");
    const payload = requests[1][1].body;
    const length = new DataView(payload.buffer).getUint32(0, true);
    assert.deepEqual(JSON.parse(new TextDecoder().decode(payload.slice(4, 4 + length))).outputs, ["waveform"]);
    assert.deepEqual(output.waveform.data, new Float32Array([0.25]));
  } finally {
    globalThis.fetch = previous;
  }
});
