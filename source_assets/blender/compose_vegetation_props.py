"""Compose Vegetation 2D prop sprites from rendered frames (Pillow).

Input : source_assets/blender/vegetation2d_frames/<prop>.png (480px)
Output: prototype-2d/assets/sprites/<prop>.png in the locked cells of
docs/ART_BIBLE.md (tree 192x256, rock 128x128, the rest sized to the asset).
The alpha bbox is anchored so its bottom sits 4px above the cell bottom
(feet pivot) and centered horizontally; full and depleted variants share
the same cell, so HarvestNode texture swaps keep the same framing.
Prints the verification checks used in the docs (size, alpha, edge touch).
"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FRAMES = os.path.join(HERE, "vegetation2d_frames")
OUT = os.path.abspath(os.path.join(
    HERE, "..", "..", "prototype-2d", "assets", "sprites"))
os.makedirs(OUT, exist_ok=True)

# prop -> (cell_w, cell_h) locked in ART_BIBLE / sized to the asset.
CELLS = {
    "tree": (192, 256),
    "tree_stump": (128, 128),
    "rock": (128, 128),
    "rock_depleted": (128, 128),
    "bush": (128, 128),
    "bush_depleted": (128, 128),
    "fern": (128, 128),
    "moss_stone": (128, 128),
    "sapling": (128, 160),
    "glowshroom": (128, 128),
}
FOOT_MARGIN = 4


def compose(prop, cell_w, cell_h):
    path = os.path.join(FRAMES, "%s.png" % prop)
    if not os.path.exists(path):
        raise SystemExit("missing frame: " + path)
    frame = Image.open(path).convert("RGBA")
    if frame.size != (480, 480):
        raise SystemExit("unexpected frame size %s for %s" % (frame.size, path))
    bbox = frame.getchannel("A").getbbox()
    if bbox is None:
        raise SystemExit("prop rendered fully transparent: " + prop)
    crop = frame.crop(bbox)
    scale = min((cell_w - 16) / crop.width, (cell_h - FOOT_MARGIN - 8) / crop.height)
    new_size = (max(1, round(crop.width * scale)), max(1, round(crop.height * scale)))
    resized = crop.resize(new_size, Image.LANCZOS)
    cell = Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    x = (cell_w - new_size[0]) // 2
    y = cell_h - FOOT_MARGIN - new_size[1]
    cell.paste(resized, (x, y), resized)
    out_path = os.path.join(OUT, "%s.png" % prop)
    cell.save(out_path)

    alpha = cell.getchannel("A")
    lo, hi = alpha.getextrema()
    art = alpha.getbbox()
    touches = bool(art and (art[0] <= 0 or art[1] <= 0
                             or art[2] >= cell_w or art[3] >= cell_h))
    print("PROP %s size=%s alpha_min=%d alpha_max=%d art_bbox=%s touches_edge=%s %s"
          % (prop, cell.size, lo, hi, art, touches, out_path))
    if cell.size != (cell_w, cell_h):
        raise SystemExit("bad cell size for " + prop)
    if lo != 0 or hi != 255:
        raise SystemExit("alpha extremas must be 0/255 for real transparency: " + prop)
    if touches:
        raise SystemExit("art touches the cell edge (cropped?): " + prop)
    return out_path


if __name__ == "__main__":
    for prop_name, (w, h) in CELLS.items():
        compose(prop_name, w, h)
    print("COMPOSE_DONE")
