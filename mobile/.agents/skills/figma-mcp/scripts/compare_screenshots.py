#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageEnhance


def threshold_mask(difference: Image.Image, tolerance: int) -> Image.Image:
    channels = difference.convert("RGBA").split()
    maximum = channels[0]
    for channel in channels[1:]:
        maximum = ImageChops.lighter(maximum, channel)
    return maximum.point(lambda value: 255 if value > tolerance else 0)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--reference", required=True)
    parser.add_argument("--actual", required=True)
    parser.add_argument("--output-dir", required=True)
    parser.add_argument("--channel-tolerance", type=int, default=8)
    parser.add_argument("--alpha", type=float, default=0.5)
    args = parser.parse_args()

    if not 0 <= args.channel_tolerance <= 255:
        raise SystemExit("channel tolerance must be between 0 and 255")
    if not 0 <= args.alpha <= 1:
        raise SystemExit("overlay alpha must be between 0 and 1")

    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    with Image.open(args.reference) as image:
        reference = image.convert("RGBA")
    with Image.open(args.actual) as image:
        actual = image.convert("RGBA")

    if reference.size != actual.size:
        raise SystemExit(
            f"Image sizes differ: reference={reference.size}, "
            f"actual={actual.size}"
        )

    difference = ImageChops.difference(reference, actual)
    difference.save(output_dir / "absolute_difference.png")
    ImageEnhance.Contrast(difference).enhance(2.0).save(
        output_dir / "enhanced_difference.png"
    )
    Image.blend(reference, actual, args.alpha).save(output_dir / "overlay.png")

    mask = threshold_mask(difference, args.channel_tolerance)
    mask.save(output_dir / "threshold_mask.png")

    changed = 0
    total_difference = 0
    maximum_difference = 0

    for reference_pixel, actual_pixel in zip(
        reference.getdata(),
        actual.getdata(),
    ):
        differences = [
            abs(int(reference_channel) - int(actual_channel))
            for reference_channel, actual_channel in zip(
                reference_pixel,
                actual_pixel,
            )
        ]
        pixel_max = max(differences)
        total_difference += sum(differences)
        maximum_difference = max(maximum_difference, pixel_max)
        if pixel_max > args.channel_tolerance:
            changed += 1

    pixel_count = reference.width * reference.height
    metrics = {
        "width": reference.width,
        "height": reference.height,
        "pixel_count": pixel_count,
        "channel_tolerance": args.channel_tolerance,
        "changed_pixels": changed,
        "changed_pixel_percentage": (
            changed / pixel_count * 100 if pixel_count else 0
        ),
        "mean_absolute_channel_difference": (
            total_difference / (pixel_count * 4) if pixel_count else 0
        ),
        "maximum_channel_difference": maximum_difference,
        "raw_difference_bounding_box": threshold_mask(difference, 0).getbbox(),
        "tolerance_difference_bounding_box": mask.getbbox(),
    }

    (output_dir / "metrics.json").write_text(
        json.dumps(metrics, indent=2),
        encoding="utf-8",
    )
    print(json.dumps(metrics, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
