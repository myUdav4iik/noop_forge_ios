#!/usr/bin/env python3
"""The alternate Forge app icons, made from the primary one.

- White: the mark on plain white. The primary icon turns dark with the phone; this one stays white, so its asset set
  carries the same picture for the dark appearance.
- ASCII: the mark set in the app's own character ramp (`ForgeAsciiRamp`), on paper by day and on graphite by night.

Everything is read from `AppIcon.appiconset/icon_1024.png`, so a new primary mark only needs this run again. Icons are
written without an alpha channel: iOS renders an alternate icon with one wrongly (#708). Needs Pillow and numpy, and the
Menlo font of a Mac.

Usage: python3 Tools/make_forge_icons.py
"""
import json
import pathlib

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ASSETS = pathlib.Path(__file__).resolve().parent.parent / "StrandiOS/Resources/Assets.xcassets"
PRIMARY = ASSETS / "AppIcon.appiconset"
SIZE = 1024
INFO = {"author": "xcode", "version": 1}
FONT = ("/System/Library/Fonts/Menlo.ttc", 1)  # Menlo Bold

# Characters across the tile. More read as texture but blur to grey on the Home Screen, fewer lose the shape of the mark.
COLUMNS = 23
# Characters need more room than the solid mark to stay readable, so the mark fills more of the tile, centred.
ENLARGE = 1.2
GLYPHS = ".:-=+*#%@@"
PAPER, GRAPHITE = (255, 255, 255), (13, 14, 17)
INK_DAY, INK_NIGHT = (24, 27, 34), (232, 234, 240)


def mark_on_white() -> np.ndarray:
    """The primary icon with its paper lifted to plain white: each row divided by its own background colour."""
    art = np.asarray(Image.open(PRIMARY / "icon_1024.png").convert("RGB"), float)
    paper = np.median(art[:, :150], axis=1, keepdims=True)
    lifted = np.clip(art / paper * 255, 0, 255)
    lifted[lifted.min(axis=2) > 246] = 255
    return lifted


def enlarged(mark: np.ndarray) -> np.ndarray:
    """The mark on white, `ENLARGE` times as large and in the middle of the tile."""
    drawn = np.argwhere(mark.min(axis=2) < 200)
    (top, left), (bottom, right) = drawn.min(axis=0), drawn.max(axis=0)
    half = SIZE / ENLARGE / 2
    cx, cy = (left + right) / 2, (top + bottom) / 2
    picture = Image.fromarray(mark.round().astype(np.uint8), "RGB")
    # Outside the tile is paper too, so a window past its edge must not bring in black.
    sheet = Image.new("RGB", (SIZE * 3, SIZE * 3), PAPER)
    sheet.paste(picture, (SIZE, SIZE))
    box = tuple(round(SIZE + v) for v in (cx - half, cy - half, cx + half, cy + half))
    return np.asarray(sheet.crop(box).resize((SIZE, SIZE), Image.LANCZOS), float)


def cell_hash(x: int, y: int) -> float:
    """`ForgeAscii.hash`: a stable value in 0...1 per cell, so specks fall in the same places on every run."""
    h = (x * 374_761_393 + y * 668_265_263) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1_274_126_177) & 0xFFFFFFFF
    return (h ^ (h >> 16)) / 0xFFFFFFFF


def ascii_icon(mark: np.ndarray, night: bool) -> Image.Image:
    """The mark in characters: light falls from the upper right, so the glyphs thin out towards the lower left."""
    scale = 2
    cell_w = SIZE * scale / COLUMNS
    cell_h = cell_w * 1.26
    rows = round(SIZE * scale / cell_h)
    cell_h = SIZE * scale / rows
    font = ImageFont.truetype(FONT[0], round(cell_w * 1.6), index=FONT[1])
    image = Image.new("RGB", (SIZE * scale, SIZE * scale), GRAPHITE if night else PAPER)
    draw = ImageDraw.Draw(image)
    cover = 1 - mark.min(axis=2) / 255
    for row in range(rows):
        for col in range(COLUMNS):
            y0, y1 = int(row * SIZE / rows), int((row + 1) * SIZE / rows)
            x0, x1 = int(col * SIZE / COLUMNS), int((col + 1) * SIZE / COLUMNS)
            inside = cover[y0:y1, x0:x1] > 0.4
            share = inside.mean()
            if share < 0.38:
                continue
            pixels = mark[y0:y1, x0:x1][inside]
            glowing = pixels[pixels[:, 0] - pixels[:, 2] > 90]
            # A cell on the fold holds both colours: it takes the one that covers more, never the brown between them.
            ember = len(glowing) * 2 > len(pixels)
            x, y = (col + 0.5) / COLUMNS, (row + 0.5) / rows
            light = min(1.0, max(0.0, 0.5 + 0.75 * (x - 0.42) - 0.55 * (y - 0.5)))
            density = (0.62 + 0.38 * light) * (0.55 + 0.45 * share) - 0.16 * cell_hash(col, row)
            glyph = GLYPHS[min(len(GLYPHS) - 1, max(2, int(density * len(GLYPHS))))]
            ink = tuple(int(v) for v in glowing.mean(axis=0)) if ember else (INK_NIGHT if night else INK_DAY)
            draw.text(((col + 0.5) * cell_w, (row + 0.5) * cell_h), glyph, font=font, fill=ink, anchor="mm",
                      stroke_width=round(cell_w * 0.022), stroke_fill=ink)
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def write_preview(name: str, light: Image.Image, dark: Image.Image) -> None:
    """The small copy the picker in Settings shows, in both appearances."""
    folder = ASSETS / f"{name}.imageset"
    folder.mkdir(exist_ok=True)
    images = []
    for file, look, picture in (("icon.png", None, light), ("icon_dark.png", "dark", dark)):
        picture.convert("RGB").resize((180, 180), Image.LANCZOS).save(folder / file, optimize=True)
        entry = {"filename": file, "idiom": "universal"}
        if look:
            entry = {"appearances": [{"appearance": "luminosity", "value": look}], **entry}
        images.append(entry)
    (folder / "Contents.json").write_text(json.dumps({"images": images, "info": INFO}, indent=2) + "\n")


def write_icon(name: str, light: Image.Image, dark: Image.Image, tinted: Image.Image) -> None:
    folder = ASSETS / f"{name}.appiconset"
    folder.mkdir(exist_ok=True)
    images = []
    for suffix, look, picture in (("", None, light), ("_dark", "dark", dark), ("_tinted", "tinted", tinted)):
        file = f"icon_1024{suffix}.png"
        picture.convert("RGB").save(folder / file, optimize=True)
        entry = {"filename": file, "idiom": "universal", "platform": "ios", "size": "1024x1024"}
        if look:
            entry = {"appearances": [{"appearance": "luminosity", "value": look}], **entry}
        images.append(entry)
    (folder / "Contents.json").write_text(json.dumps({"images": images, "info": INFO}, indent=2) + "\n")


def main() -> None:
    mark = mark_on_white()
    white = Image.fromarray(mark.round().astype(np.uint8), "RGB")
    write_icon("AppIcon-White", white, white, Image.open(PRIMARY / "icon_1024_tinted.png"))
    write_preview("icon-preview-white", white, white)
    mark = enlarged(mark)
    night = ascii_icon(mark, night=True)
    day = ascii_icon(mark, night=False)
    write_icon("AppIcon-ASCII", day, night, night.convert("L"))
    write_preview("icon-preview-ascii", day, night)
    write_preview("icon-preview-default", Image.open(PRIMARY / "icon_1024.png"), Image.open(PRIMARY / "icon_1024_dark.png"))
    print("wrote AppIcon-White, AppIcon-ASCII and the previews in Settings")


if __name__ == "__main__":
    main()
