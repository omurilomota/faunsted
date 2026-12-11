"""Plaza kit: well, bench, lamp post and notice board as real Blender assets.

These replace the ModelKit primitive versions used in village.gd
(_build_plaza) with modelled pieces: tapered stone well ring with rim and
inner wall, shingled roof slabs, crank and bucket; slatted bench with iron
frame; tapered lamp post with emissive lantern; notice board with papers.
Footprints match the old colliders so placement/gameplay don't change.

Run: blender --background --factory-startup --python build_plaza.py
"""
import bpy
import math
import os
import sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "plaza"))
os.makedirs(OUT, exist_ok=True)


def plaza_materials():
    mats = {
        "stone": blib.make_material("Stone", (0.42, 0.40, 0.36), roughness=0.95),
        "stone_dark": blib.make_material("StoneDark", (0.30, 0.29, 0.26), roughness=0.95),
        "timber": blib.make_material("TimberDark", (0.17, 0.12, 0.08), roughness=0.9),
        "plank": blib.make_material("Plank", (0.36, 0.25, 0.15), roughness=0.9),
        "plank_light": blib.make_material("PlankLight", (0.45, 0.32, 0.19), roughness=0.88),
        "roof": blib.make_material("RoofShingle", (0.32, 0.14, 0.10), roughness=0.88),
        "roof_dark": blib.make_material("RoofShingleDark", (0.23, 0.11, 0.08), roughness=0.9),
        "metal": blib.make_material("MetalDark", (0.13, 0.14, 0.14), roughness=0.45, metallic=0.75),
        "rope": blib.make_material("Rope", (0.45, 0.36, 0.22), roughness=0.95),
        "water": blib.make_material("Water", (0.10, 0.22, 0.24), roughness=0.15),
        "paper": blib.make_material("Paper", (0.78, 0.71, 0.56), roughness=0.95),
        "glass": blib.make_material("LampGlass", (1.0, 0.82, 0.50), roughness=0.4,
                                    emission=(1.0, 0.72, 0.38), emission_strength=0.9),
    }
    # The well ring is open (outer wall, rim, inner wall): render both sides.
    mats["stone"].use_backface_culling = False
    mats["stone_dark"].use_backface_culling = False
    return mats


def finish(parts, name, blend_file, glb_file, preview_location, preview_look):
    joined = blib.join(parts, name)
    blib.uv_unwrap(joined)
    blib.save_blend(os.path.join(HERE, blend_file))
    blib.export_glb(os.path.join(OUT, glb_file))
    blib.render_preview(os.path.join(HERE, "preview_" + blend_file.replace(".blend", ".png")),
                        size=512, location=preview_location, look_at=preview_look)


def build_well():
    blib.reset_scene()
    m = plaza_materials()
    parts = []
    # Stone ring: outer wall up, flat rim inward, inner wall down (one tube).
    parts.append(blib.add_tube(
        "WellRing",
        [Vector((0, 0, 0.02)), Vector((0, 0, 0.92)), Vector((0, 0, 0.92)), Vector((0, 0, 0.35))],
        [1.18, 1.02, 0.90, 0.90], m["stone"], sides=14, smooth=False, cap=False))
    # Individual cap stones on the rim.
    for i in range(10):
        angle = i / 10.0 * math.tau
        parts.append(blib.add_box(
            "CapStone%d" % i,
            (math.cos(angle) * 1.02, math.sin(angle) * 1.02, 0.97),
            (0.46, 0.26, 0.11), m["stone_dark"] if i % 2 else m["stone"],
            rot=(0, 0, angle), bevel=0.02))
    # Water surface seen from above.
    parts.append(blib.add_tube(
        "WellWater", [Vector((0, 0, 0.68)), Vector((0, 0, 0.74))],
        [0.90, 0.90], m["water"], sides=14, smooth=True, cap=True))
    # Posts, roof slabs and ridge.
    for side in (-1.0, 1.0):
        parts.append(blib.add_box("WellPost%s" % side, (side * 0.98, 0, 1.05),
                                  (0.16, 0.16, 2.1), m["timber"], bevel=0.02))
        parts.append(blib.add_box("WellRoof%s" % side, (side * 0.66, 0, 2.38),
                                  (1.55, 1.75, 0.09), m["roof"] if side < 0 else m["roof_dark"],
                                  rot=(0, math.radians(28) * side, 0), bevel=0.015))
        for i in range(3):
            parts.append(blib.add_box("WellShingle%d_%s" % (i, side),
                                      (side * (0.5 + i * 0.4), -0.4 + i * 0.4, 2.52 - i * 0.1),
                                      (0.34, 0.3, 0.05), m["roof_dark"],
                                      rot=(0, math.radians(28) * side, 0)))
    parts.append(blib.add_box("WellRidge", (0, 0, 2.63), (0.16, 1.8, 0.16), m["timber"], bevel=0.02))
    # Axle with crank, rope and bucket.
    parts.append(blib.add_tube("Axle", [Vector((-1.0, 0, 1.95)), Vector((1.0, 0, 1.95))],
                               [0.07, 0.07], m["plank"], sides=8, smooth=True))
    parts.append(blib.add_tube("CrankArm", [Vector((1.02, 0, 1.95)), Vector((1.02, 0, 1.68))],
                               [0.035, 0.035], m["metal"], sides=6, smooth=False))
    parts.append(blib.add_tube("CrankHandle", [Vector((1.02, 0, 1.68)), Vector((1.24, 0, 1.68))],
                               [0.035, 0.035], m["timber"], sides=6, smooth=False))
    parts.append(blib.add_tube("Rope", [Vector((0, 0, 1.95)), Vector((0, 0, 1.20))],
                               [0.018, 0.018], m["rope"], sides=6, smooth=False))
    parts.append(blib.add_tube("Bucket", [Vector((0, 0, 0.82)), Vector((0, 0, 1.10))],
                               [0.16, 0.20], m["plank_light"], sides=10, smooth=False, cap=False))
    parts.append(blib.add_tube("BucketBottom", [Vector((0, 0, 0.80)), Vector((0, 0, 0.84))],
                               [0.16, 0.16], m["plank"], sides=10, smooth=False, cap=True))
    for z in (0.90, 1.04):
        parts.append(blib.add_tube("BucketBand", [Vector((0, 0, z)), Vector((0, 0, z + 0.045))],
                                   [0.205, 0.208], m["metal"], sides=10, smooth=False, cap=False))
    handle_pts = []
    for i in range(7):
        a = math.pi * i / 6.0
        handle_pts.append(Vector((math.cos(a) * 0.19, 0, 1.10 + math.sin(a) * 0.17)))
    parts.append(blib.add_tube("BucketHandle", handle_pts, [0.014] * len(handle_pts),
                               m["metal"], sides=5, smooth=True, cap=False))
    finish(parts, "Well", "well.blend", "well.glb", (4.5, -5.5, 3.6), (0, 0, 1.2))


def build_bench():
    blib.reset_scene()
    m = plaza_materials()
    parts = []
    # Seat slats.
    for i, y in enumerate((-0.16, 0.0, 0.16)):
        parts.append(blib.add_box("SeatSlat%d" % i, (0, y, 0.45), (1.8, 0.13, 0.05),
                                  m["plank_light"], bevel=0.012))
    # Backrest slats, slightly reclined.
    for i, z in enumerate((0.70, 0.94)):
        parts.append(blib.add_box("BackSlat%d" % i, (0, 0.26, z), (1.8, 0.05, 0.17),
                                  m["plank"], rot=(math.radians(-10), 0, 0), bevel=0.012))
    # Iron side frames: legs, back uprights, armrests.
    for side in (-1.0, 1.0):
        x = side * 0.75
        for y in (-0.17, 0.17):
            parts.append(blib.add_box("BenchLeg", (x, y, 0.22), (0.08, 0.08, 0.44), m["metal"]))
        parts.append(blib.add_box("BenchUpright", (x, 0.27, 0.66), (0.08, 0.07, 0.55),
                                  m["metal"], rot=(math.radians(-10), 0, 0)))
        parts.append(blib.add_box("BenchArm", (side * 0.84, 0.0, 0.64), (0.06, 0.52, 0.05), m["plank"]))
        parts.append(blib.add_box("BenchArmPost", (side * 0.84, -0.18, 0.54), (0.06, 0.06, 0.2), m["metal"]))
    finish(parts, "Bench", "bench.blend", "bench.glb", (3.2, -3.4, 2.2), (0, 0, 0.6))


def build_lamp_post():
    blib.reset_scene()
    m = plaza_materials()
    parts = []
    # Flared base, tapered post and collar.
    parts.append(blib.add_tube("LampBase", [Vector((0, 0, 0.0)), Vector((0, 0, 0.14)), Vector((0, 0, 0.55))],
                               [0.24, 0.16, 0.10], m["metal"], sides=10, smooth=True))
    parts.append(blib.add_tube("LampPost", [Vector((0, 0, 0.4)), Vector((0, 0, 2.82))],
                               [0.075, 0.055], m["metal"], sides=8, smooth=True))
    parts.append(blib.add_tube("LampCollar", [Vector((0, 0, 1.15)), Vector((0, 0, 1.3))],
                               [0.10, 0.10], m["metal"], sides=10, smooth=False))
    # Ladder rest bar near the top.
    parts.append(blib.add_tube("LampBar", [Vector((-0.28, 0, 2.45)), Vector((0.28, 0, 2.45))],
                               [0.025, 0.025], m["metal"], sides=6, smooth=False))
    # Lantern: plates, corner posts, glowing glass and pyramid cap.
    parts.append(blib.add_box("LampPlateB", (0, 0, 2.80), (0.38, 0.38, 0.05), m["metal"]))
    parts.append(blib.add_box("LampGlass", (0, 0, 3.02), (0.27, 0.27, 0.36), m["glass"], bevel=0.01))
    parts.append(blib.add_box("LampPlateT", (0, 0, 3.24), (0.38, 0.38, 0.05), m["metal"]))
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            parts.append(blib.add_box("LampCorner", (sx * 0.17, sy * 0.17, 3.02),
                                      (0.035, 0.035, 0.44), m["metal"]))
    parts.append(blib.add_tube("LampCap", [Vector((0, 0, 3.26)), Vector((0, 0, 3.48)), Vector((0, 0, 3.58))],
                               [0.37, 0.18, 0.02], m["roof_dark"], sides=4, smooth=False))
    parts.append(blib.add_blob("LampFinial", (0, 0, 3.63), 0.045, m["metal"], subdiv=1, smooth=True))
    finish(parts, "LampPost", "lamp_post.blend", "lamp_post.glb", (3.4, -4.2, 4.2), (0, 0, 1.8))


def build_notice_board():
    blib.reset_scene()
    m = plaza_materials()
    parts = []
    for side in (-1.0, 1.0):
        parts.append(blib.add_box("NoticePost%s" % side, (side * 0.9, 0, 1.0),
                                  (0.13, 0.13, 2.05), m["timber"], bevel=0.015))
        parts.append(blib.add_box("NoticeRoof%s" % side, (0, side * 0.13, 2.14),
                                  (2.3, 0.48, 0.07), m["roof_dark"],
                                  rot=(math.radians(30) * side, 0, 0), bevel=0.01))
    parts.append(blib.add_box("NoticeBoardPanel", (0, 0, 1.5), (1.9, 0.09, 1.0), m["plank"], bevel=0.01))
    # Frame trim.
    parts.append(blib.add_box("NoticeTrimT", (0, -0.05, 2.0), (2.0, 0.06, 0.09), m["timber"]))
    parts.append(blib.add_box("NoticeTrimB", (0, -0.05, 1.0), (2.0, 0.06, 0.09), m["timber"]))
    for side in (-1.0, 1.0):
        parts.append(blib.add_box("NoticeTrimS%s" % side, (side * 0.97, -0.05, 1.5),
                                  (0.09, 0.06, 1.05), m["timber"]))
    # Pinned papers on the front face (-Y in Blender becomes +Z in Godot).
    for i, x in enumerate((-0.52, 0.0, 0.52)):
        parts.append(blib.add_box("NoticePaper%d" % i, (x, -0.065, 1.56),
                                  (0.36, 0.02, 0.44), m["paper"],
                                  rot=(0, 0, math.radians([-4, 2, -2][i]))))
    finish(parts, "NoticeBoard", "notice_board.blend", "notice_board.glb",
           (3.6, -4.4, 3.0), (0, 0, 1.3))


if __name__ == "__main__":
    build_well()
    build_bench()
    build_lamp_post()
    build_notice_board()
    print("PLAZA_DONE")
