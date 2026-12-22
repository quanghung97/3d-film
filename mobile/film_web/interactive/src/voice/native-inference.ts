import { Tensor, type InferenceSession } from "onnxruntime-web/wasm";

type TensorType = "float32" | "int32" | "int64" | "bool";
type TensorHeader = { name: string; type: TensorType; dims: number[]; offset: number; length: number };
const elementBytes: Record<TensorType, number> = { float32: 4, int32: 4, int64: 8, bool: 1 };

export type VoiceSession = {
  run(feeds: InferenceSession.FeedsType, outputs?: readonly string[]): Promise<InferenceSession.ReturnType>;
};

/** Little endian size, JSON tensor metadata and contiguous typed-array bytes. */
export function encodeTensors(feeds: InferenceSession.FeedsType, outputs?: readonly string[]) {
  const payload: Uint8Array[] = [];
  const tensors: TensorHeader[] = [];
  let offset = 0;
  for (const [name, value] of Object.entries(feeds)) {
    const tensor = value as Tensor;
    const type = tensor.type as TensorType;
    if (!(type in elementBytes) || !ArrayBuffer.isView(tensor.data)) throw new Error("Unsupported Film tensor");
    const data = tensor.data;
    const bytes = new Uint8Array(data.buffer, data.byteOffset, data.byteLength);
    tensors.push({ name, type, dims: [...tensor.dims], offset, length: bytes.byteLength });
    payload.push(bytes);
    offset += bytes.byteLength;
  }
  const header = new TextEncoder().encode(JSON.stringify({ outputs, tensors }));
  const packet = new Uint8Array(4 + header.byteLength + offset);
  new DataView(packet.buffer).setUint32(0, header.byteLength, true);
  packet.set(header, 4);
  let position = 4 + header.byteLength;
  for (const bytes of payload) {
    packet.set(bytes, position);
    position += bytes.byteLength;
  }
  return packet;
}

export function decodeTensors(packet: ArrayBuffer): InferenceSession.ReturnType {
  if (packet.byteLength < 4) throw new Error("Invalid Film tensor packet");
  const headerSize = new DataView(packet).getUint32(0, true);
  const start = 4 + headerSize;
  if (headerSize > 65536 || start > packet.byteLength) throw new Error("Invalid Film tensor header");
  const header = JSON.parse(new TextDecoder().decode(new Uint8Array(packet, 4, headerSize))) as { tensors: TensorHeader[] };
  const result: Record<string, Tensor> = Object.create(null);
  let offset = 0;
  for (const { name, type, dims, offset: next, length } of header.tensors) {
    if (!(type in elementBytes) || !Array.isArray(dims) || dims.length > 8 ||
        !dims.every(dim => Number.isSafeInteger(dim) && dim > 0) ||
        !name || Object.hasOwn(result, name) || next !== offset ||
        length !== dims.reduce((total, dim) => total * dim, elementBytes[type]) ||
        start + offset + length > packet.byteLength) {
      throw new Error("Invalid Film tensor payload");
    }
    // A preceding boolean tensor or the JSON header can leave a tensor unaligned.
    const bytes = packet.slice(start + offset, start + offset + length);
    switch (type) {
      case "float32": result[name] = new Tensor(type, new Float32Array(bytes), dims); break;
      case "int32": result[name] = new Tensor(type, new Int32Array(bytes), dims); break;
      case "int64": result[name] = new Tensor(type, new BigInt64Array(bytes), dims); break;
      case "bool": result[name] = new Tensor(type, new Uint8Array(bytes), dims); break;
    }
    offset += length;
  }
  if (start + offset !== packet.byteLength) throw new Error("Invalid Film tensor length");
  return result;
}

export async function openNativeSession(base: string, locale: string, name: string): Promise<VoiceSession> {
  const opened = await fetch(`${base}/open`, {
    method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ locale, name }),
  });
  if (!opened.ok) throw new Error("Film native ONNX could not open the model");
  const { session, outputs } = await opened.json() as { session: number; outputs: string[] };
  if (!Number.isSafeInteger(session) || !Array.isArray(outputs)) throw new Error("Invalid Film native ONNX session");
  return {
    async run(feeds, requested = outputs) {
      const response = await fetch(`${base}/run/${session}`, {
        method: "POST", headers: { "Content-Type": "application/octet-stream" },
        body: encodeTensors(feeds, requested),
      });
      if (!response.ok) throw new Error("Film native ONNX inference failed");
      return decodeTensors(await response.arrayBuffer());
    },
  };
}
