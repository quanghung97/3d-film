#!/usr/bin/env python3
"""Repack the pinned English voice assets without changing the speech inputs."""

import argparse
import ast
import gzip
import hashlib
import io
import json
import struct
import subprocess
import tempfile
import zipfile
from pathlib import Path

KITTEN = "https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/0843ae614780b04e4260c91b601e374c4b81250d"
PARADEE = "https://raw.githubusercontent.com/sahilmahendrakar/paradee/2de547e45da92840a636c499eb0782e988be1e47/paradee/data"
SOURCES = {
    "model.onnx": (f"{KITTEN}/kitten_tts_2_nano_en_int4.onnx", "f6a5c905c0cdc079c224dd569e934dd7aa1a3fd10b045624b34d3128779c21c2"),
    "vocab.json": (f"{KITTEN}/vocab.json", "f96ba7baac25095152c28d9d23bca33685cd7411aad802f9fb1c9a3d2b06d046"),
    "voices_en.npz": (f"{KITTEN}/voices_en.npz", "8dd673489b0130f23dd32d8c8b7cd49cf454cad029eaa6f0cd8c0f386c374e3e"),
    "cmudict.json": ("https://cdn.jsdelivr.net/npm/@piper-plus/g2p@0.5.0/data/cmudict_data.json", "f78ed3bfa40146b70b9de78a7c67ef3be6b6c11671bb2a050442f232252a3f01"),
    "g2p.onnx": (f"{PARADEE}/g2p.onnx", "121609f7860de960e329b882695b46b208232af0b05f8a00918dbd91bc3c5be8"),
    "g2p.json.gz": (f"{PARADEE}/g2p.json.gz", "021865a4b25641c47f110eec78d8f2bcab30dd8e5ebe6ca363e96624327234a5"),
}
OUTPUT = Path(__file__).resolve().parents[2] / "assets/film_web/voice_en"
STYLE_ROWS = 353  # 350 phonemes plus the model's three control tokens.
STYLE_WIDTH = 256


def repack(directory: Path) -> None:
    assets = {}
    for name, (_, digest) in SOURCES.items():
        data = (directory / name).read_bytes()
        if hashlib.sha256(data).hexdigest() != digest:
            raise ValueError(f"Checksum mismatch: {name}")
        assets[name] = data

    OUTPUT.mkdir(parents=True, exist_ok=True)

    def write_gzip(name: str, data: bytes) -> None:
        with (OUTPUT / name).open("wb") as stream:
            with gzip.GzipFile(filename="", mode="wb", fileobj=stream, mtime=0) as archive:
                archive.write(data)

    # Keep exact Float32 values for every style row the English worker can use.
    with zipfile.ZipFile(io.BytesIO(assets["voices_en.npz"])) as voices:
        for voice in ("eleanor", "iris", "vincent"):
            data = voices.read(f"{voice}.npy")
            if data[:8] != b"\x93NUMPY\x01\x00":
                raise ValueError(f"Unexpected NPY format: {voice}")
            header_length = struct.unpack_from("<H", data, 8)[0]
            offset = 10 + header_length
            header = ast.literal_eval(data[10:offset].decode("ascii"))
            if header != {"descr": "<f4", "fortran_order": False, "shape": (510, STYLE_WIDTH)}:
                raise ValueError(f"Unexpected voice shape: {voice}")
            if len(data) - offset != 510 * STYLE_WIDTH * 4:
                raise ValueError(f"Unexpected voice size: {voice}")
            write_gzip(f"{voice}.f32.gz", data[offset:offset + STYLE_ROWS * STYLE_WIDTH * 4])

    write_gzip("model.onnx.gz", assets["model.onnx"])
    (OUTPUT / "vocab.json").write_bytes(assets["vocab.json"])
    write_gzip("cmudict.json.gz", assets["cmudict.json"])
    write_gzip("g2p.onnx.gz", assets["g2p.onnx"])
    g2p = json.loads(gzip.decompress(assets["g2p.json.gz"]))
    english = {"vocab": g2p["vocab"], "lexicon": {"en-us": g2p["lexicon"]["en-us"]}}
    write_gzip("g2p.json.gz", json.dumps(english, ensure_ascii=False, separators=(",", ":")).encode())


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, help="Use local copies of the pinned inputs")
    args = parser.parse_args()
    if args.source_dir:
        repack(args.source_dir)
    else:
        with tempfile.TemporaryDirectory() as directory:
            sources = Path(directory)
            for name, (url, _) in SOURCES.items():
                subprocess.run(["curl", "-fLsS", "--retry", "2", "-o", str(sources / name), url], check=True)
            repack(sources)


if __name__ == "__main__":
    main()
