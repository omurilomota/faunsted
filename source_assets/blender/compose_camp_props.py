"""Compose camp/building prop sprites from the Blender frames.

Same rules as compose_vegetation_props.py: locked cells, feet anchored
4 px above the cell bottom, 16 px side margin, alpha must span 0..255
and the art must not touch the cell edge.
Cells: tent 128x128, logs 128x128, campfire 128x128, flame 64x128,
workbench 128x128, nest 128x128.
"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FRAMES_DIR = os.path.join(HERE, "camp2d_frames")
OUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(HERE)), "prototype-2d", "assets", "sprites")
FOOT_MARGIN = 4
SIDE_MARGIN = 16

CELLS = {
    "tent": (128, 128),
    "logs": (128, 128),
    "campfire": (128, 128),
    "flame": (64, 128),
    "workbench": (128, 128),
    "nest": (128, 128),
}


def fail(msg):
    print("ERROR", msg, file=sys.stderr)
    raise SystemExit(1)


def compose_one(name):
    src = os.path.join(FRAMES_DIR, "%s.png" % name)
    if not os.path.exists(src):
        fail("missing frame: %s" % src)
    im = Image.open(src).convert("RGBA")
    alpha = im.getchannel("A")
    lo, hi = alpha.getextrema()
    if lo != 0 or hi != 255:
        fail("alpha extrema not 0/255 for %s: %s" % (name, (lo, hi)))
    bbox = alpha.getbbox()
    if bbox is None:
        fail("empty art for %s" % name)
    crop = im.crop(bbox)
    cell_w, cell_h = CELLS[name]
    scale = min((cell_w - SIDE_MARGIN) / crop.width,
                (cell_h - FOOT_MARGIN - 8) / crop.height)
    new_w = max(1, round(crop.width * scale))
    new_h = max(1, round(crop.height * scale))
    art = crop.resize((new_w, new_h), Image.LANCZOS)
    cell = Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    x = (cell_w - new_w) // 2
    y = cell_h - FOOT_MARGIN - new_h
    cell.alpha_composite(art, (x, y))
    out_alpha = cell.getchannel("A")
    out_bbox = out_alpha.getbbox()
    touches = False
    if out_bbox is not None:
        touches = (out_bbox[0] <= 0 or out_bbox[1] <= 0
                   or out_bbox[2] >= cell_w or out_bbox[3] >= cell_h)
    if touches:
        fail("art touches the cell edge (cropped?): %s bbox=%s" % (name, out_bbox))
    out_path = os.path.join(OUT_DIR, "%s.png" % name)
    cell.save(out_path)
    print("PROP %s size=%s alpha_min=%d alpha_max=%d art_bbox=%s touches_edge=%s %s"
          % (name, cell.size, lo, hi, out_bbox, touches, out_path))


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    for name in CELLS:
        compose_one(name)
    print("COMPOSE_DONE")


if __name__ == "__main__":
    main()
