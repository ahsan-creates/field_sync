#!/usr/bin/env python3
"""Draws the app icon and writes every size Android and iOS need.

Run from the project root: python3 tool/generate_icons.py
Uses only the standard library.
"""

import json
import math
import struct
import zlib
from pathlib import Path

# Matches AppColors.primary.
GREEN = (0x1B, 0x5E, 0x20)
WHITE = (0xFF, 0xFF, 0xFF)

# The drawing uses Android's 108 unit adaptive icon grid, of which the middle
# 72 units are what a launcher shows.
CANVAS = 108
VISIBLE = (18, 90)

ANDROID_RES = Path("android/app/src/main/res")
IOS_ICONS = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")


def arc(cx, cy, radius, start, end, steps=90):
    """Points on a circle from angle start to end, in degrees, y down."""
    for i in range(steps + 1):
        angle = math.radians(start + (end - start) * i / steps)
        yield cx + radius * math.cos(angle), cy + radius * math.sin(angle)


def pin():
    cx, cy, radius, tip = 54, 48, 19, 80
    spread = math.degrees(math.acos(radius / (tip - cy)))
    # Around the top of the head, between the two tangents to the tip.
    return [*arc(cx, cy, radius, 90 + spread, 450 - spread), (cx, tip)]


def rotate(points, cx, cy, degrees):
    c, s = math.cos(math.radians(degrees)), math.sin(math.radians(degrees))
    return [
        (cx + (x - cx) * c - (y - cy) * s, cy + (x - cx) * s + (y - cy) * c)
        for x, y in points
    ]


def leaf():
    """Two arcs meeting at points, tilted."""
    cx, cy, half_length, half_width = 54, 48, 13, 7.5
    radius = (half_length**2 + half_width**2) / (2 * half_width)
    offset = radius - half_width
    spread = math.degrees(math.asin(half_length / radius))
    right = arc(cx - offset, cy, radius, -spread, spread, 45)
    left = arc(cx + offset, cy, radius, 180 - spread, 180 + spread, 45)
    return rotate([*right, *left], cx, cy, 45)


def midrib():
    cx, cy = 54, 48
    bar = [(-0.8, -8.5), (0.8, -8.5), (0.8, 11.5), (-0.8, 11.5)]
    return rotate([(cx + x, cy + y) for x, y in bar], cx, cy, 45)


# Filled by the even-odd rule: the leaf is a hole in the pin, so the same
# shape works as a one-colour themed icon, and the midrib is filled again.
SHAPES = [pin(), leaf(), midrib()]


def coverage(size, view, samples=4):
    """How much of each pixel the white shape covers, 0 to 1."""
    low, high = view
    scale = size * samples / (high - low)
    edges = []
    for shape in SHAPES:
        points = [((x - low) * scale, (y - low) * scale) for x, y in shape]
        edges += zip(points, points[1:] + points[:1])

    rows = [[0] * size for _ in range(size)]
    for sub_y in range(size * samples):
        y = sub_y + 0.5
        crossings = sorted(
            x1 + (y - y1) * (x2 - x1) / (y2 - y1)
            for (x1, y1), (x2, y2) in edges
            if (y1 <= y) != (y2 <= y)
        )
        row = rows[sub_y // samples]
        for start, end in zip(crossings[::2], crossings[1::2]):
            for sub_x in range(math.ceil(start - 0.5), math.ceil(end - 0.5)):
                row[sub_x // samples] += 1
    return [[value / samples**2 for value in row] for row in rows]


def write_png(path, size, corner=None):
    """An opaque square, or with transparent rounded corners."""
    covered = coverage(size, VISIBLE)
    raw = bytearray()
    for y in range(size):
        raw.append(0)
        for x in range(size):
            a = covered[y][x]
            raw += bytes(round(g + (w - g) * a) for g, w in zip(GREEN, WHITE))
            if corner is not None:
                radius = corner * size
                dx = max(radius - (x + 0.5), (x + 0.5) - (size - radius), 0)
                dy = max(radius - (y + 0.5), (y + 0.5) - (size - radius), 0)
                edge = radius + 0.5 - math.hypot(dx, dy)
                raw.append(round(255 * min(max(edge, 0), 1)))

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    colour_type = 2 if corner is None else 6
    header = struct.pack(">IIBBBBB", size, size, 8, colour_type, 0, 0, 0)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + chunk(b"IEND", b"")
    )


def write_android():
    for density, size in {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }.items():
        write_png(ANDROID_RES / f"mipmap-{density}" / "ic_launcher.png", size, 0.18)

    path = " ".join(
        "M" + " L".join(f"{x:.2f},{y:.2f}" for x, y in shape) + " Z" for shape in SHAPES
    )
    (ANDROID_RES / "drawable" / "ic_launcher_foreground.xml").write_text(
        f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tool/generate_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{CANVAS}dp"
    android:height="{CANVAS}dp"
    android:viewportWidth="{CANVAS}"
    android:viewportHeight="{CANVAS}">
    <path
        android:fillColor="#FFFFFF"
        android:fillType="evenOdd"
        android:pathData="{path}" />
</vector>
"""
    )
    (ANDROID_RES / "values" / "ic_launcher_colors.xml").write_text(
        f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tool/generate_icons.py. -->
<resources>
    <color name="ic_launcher_background">#{bytes(GREEN).hex().upper()}</color>
</resources>
"""
    )
    adaptive = ANDROID_RES / "mipmap-anydpi-v26"
    adaptive.mkdir(exist_ok=True)
    (adaptive / "ic_launcher.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tool/generate_icons.py. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
"""
    )


def write_ios():
    contents = json.loads((IOS_ICONS / "Contents.json").read_text())
    for image in contents["images"]:
        points = float(image["size"].split("x")[0])
        size = round(points * int(image["scale"].rstrip("x")))
        # iOS rounds the corners itself and rejects transparency.
        write_png(IOS_ICONS / image["filename"], size)


if __name__ == "__main__":
    write_android()
    write_ios()
    print("Icons written.")
