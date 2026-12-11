"""Compose Farfalho 2D sprite sheets from blib-rendered frames (Pillow).

Input : source_assets/blender/farfalho2d_frames/<clip>_<dir>_<frame>.png (320px)
Output: prototype-2d/assets/sprites/farfalho/farfalho_<clip>.png
        3 rows [down(front), up(back), side(profile)] x N frame columns,
        cells of 128x128 with fixed framing; the engine flips the profile
        row horizontally for the 4th direction.
Prints the verification checks used in the docs (size, alpha, frame variety).
"""
import hashlib
import os
import sys

from PIL import Image, ImageStat

HERE = os.path.dirname(os.path.abspath(__file__))
FRAMES = os.path.join(HERE, "farfalho2d_frames")
OUT = os.path.abspath(os.path.join(
    HERE, "..", "..", "prototype-2d", "assets", "sprites", "farfalho"))
os.makedirs(OUT, exist_ok=True)

CELL = 128
CLIPS = {"idle": 4, "walk": 6, "happy": 6, "tired": 4}
ROWS = ["down", "up", "side"]


def compose(clip, count):
    sheet = Image.new("RGBA", (CELL * count, CELL * len(ROWS)), (0, 0, 0, 0))
    hashes = []
    for row, direction in enumerate(ROWS):
        for col in range(count):
            path = os.path.join(FRAMES, "%s_%s_%02d.png" % (clip, direction, col))
            if not os.path.exists(path):
                raise SystemExit("missing frame: " + path)
            frame = Image.open(path).convert("RGBA")
            if frame.size != (320, 320):
                raise SystemExit("unexpected frame size %s for %s" % (frame.size, path))
            cell = frame.resize((CELL, CELL), Image.LANCZOS)
            sheet.paste(cell, (col * CELL, row * CELL))
            if direction == "down":
                region = cell.crop(cell.getbbox() or (0, 0, CELL, CELL))
                hashes.append(hashlib.md5(region.tobytes()).hexdigest()[:8])
    out_path = os.path.join(OUT, "farfalho_%s.png" % clip)
    sheet.save(out_path)

    alpha = sheet.getchannel("A")
    lo, hi = alpha.getextrema()
    distinct = len(set(hashes))
    print("SHEET %s size=%s alpha_min=%d alpha_max=%d down_frames_distinct=%d/%d %s"
          % (out_path, sheet.size, lo, hi, distinct, count, hashes))
    if sheet.size != (CELL * count, CELL * 3):
        raise SystemExit("bad sheet size for " + clip)
    if lo != 0 or hi != 255:
        raise SystemExit("alpha extremas must be 0/255 for real transparency: " + clip)
    if clip == "walk" and distinct < 3:
        raise SystemExit("walk frames look identical -- pose/render problem")
    return out_path


if __name__ == "__main__":
    for clip_name, frame_count in CLIPS.items():
        compose(clip_name, frame_count)
    print("COMPOSE_DONE")
