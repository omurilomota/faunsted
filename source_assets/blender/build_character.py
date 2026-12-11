"""Creature and tool assets: Farfalho and a working axe.

Run: blender --background --factory-startup --python build_character.py
"""
import bpy
import bmesh
import math
import os
import random
import sys
from mathutils import Vector, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

OUT_CREATURES = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "creatures"))
OUT_TOOLS = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "tools"))
os.makedirs(OUT_CREATURES, exist_ok=True)
os.makedirs(OUT_TOOLS, exist_ok=True)


def build_farfalho(seed=5):
    blib.reset_scene()
    rnd = random.Random(seed)
    moss = blib.make_material("FarfalhoMoss", (0.20, 0.32, 0.13), roughness=0.85)
    moss_dark = blib.make_material("FarfalhoMossDark", (0.13, 0.23, 0.09), roughness=0.9)
    belly = blib.make_material("FarfalhoBelly", (0.55, 0.60, 0.36), roughness=0.8)
    leaf = blib.make_material("FarfalhoLeaf", (0.24, 0.38, 0.15), roughness=0.8)
    eye = blib.make_material("FarfalhoEye", (0.03, 0.05, 0.04), roughness=0.25)
    glint = blib.make_material("FarfalhoGlint", (1.0, 0.92, 0.70), roughness=0.1,
                               emission=(1.0, 0.85, 0.55), emission_strength=2.0)
    core = blib.make_material("FarfalhoCore", (1.0, 0.70, 0.32), roughness=0.4,
                              emission=(1.0, 0.62, 0.22), emission_strength=6.0)
    foot = blib.make_material("FarfalhoFoot", (0.30, 0.24, 0.15), roughness=0.9)

    parts = []
    # Body: a pear-shaped mass, wider at the bottom.
    body = blib.add_blob("Body", (0, 0, 0.40), 0.34, moss, subdiv=3,
                         scale=(1.0, 0.95, 0.9), noise=0.03, seed=seed)
    parts.append(body)
    parts.append(blib.add_blob("Belly", (0, -0.16, 0.34), 0.24, belly, subdiv=2,
                               scale=(0.9, 0.55, 0.85), noise=0.02, seed=seed + 1))
    # Mossy back patch.
    parts.append(blib.add_blob("BackMoss", (0, 0.12, 0.58), 0.22, moss_dark, subdiv=2,
                               scale=(1.0, 0.9, 0.35), noise=0.25, seed=seed + 2))
    # Leaf ears, angled outward.
    for side in (-1.0, 1.0):
        ear = blib.add_blob("Ear%s" % ("L" if side < 0 else "R"),
                            (side * 0.19, 0.02, 0.74), 0.20, leaf, subdiv=2,
                            scale=(0.45, 0.16, 1.25), noise=0.05, seed=seed + 3)
        ear.rotation_euler = Euler((math.radians(-8), 0, math.radians(side * -22)), "XYZ")
        parts.append(ear)
    # Eyes and glints.
    for side in (-1.0, 1.0):
        parts.append(blib.add_blob("Eye%s" % ("L" if side < 0 else "R"),
                                   (side * 0.115, -0.285, 0.46), 0.058, eye,
                                   subdiv=2, scale=(1.0, 0.7, 1.0), smooth=True))
        parts.append(blib.add_blob("Glint%s" % ("L" if side < 0 else "R"),
                                   (side * 0.125, -0.325, 0.478), 0.016, glint,
                                   subdiv=1, smooth=True))
    # Glowing seed core.
    parts.append(blib.add_blob("Core", (0, -0.30, 0.34), 0.075, core, subdiv=2,
                               scale=(1.0, 0.7, 1.0), smooth=True))
    # Four stubby legs.
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            parts.append(blib.add_tube("Leg%s%s" % (sx, sy),
                                       [Vector((sx * 0.16, sy * 0.13, 0.16)),
                                        Vector((sx * 0.18, sy * 0.15, 0.02))],
                                       [0.055, 0.045], foot, sides=6))
    # Tail tuft.
    parts.append(blib.add_blob("Tail", (0, 0.31, 0.34), 0.10, moss_dark, subdiv=2,
                               scale=(0.8, 1.0, 0.9), noise=0.2, seed=seed + 4))

    creature = blib.join(parts, "Farfalho")
    blib.uv_unwrap(creature)
    blib.save_blend(os.path.join(HERE, "farfalho.blend"))
    blib.export_glb(os.path.join(OUT_CREATURES, "farfalho.glb"))
    blib.render_preview(os.path.join(HERE, "preview_farfalho.png"),
                        location=(1.6, -1.9, 1.1), look_at=(0, 0, 0.42))


def build_axe(seed=9):
    blib.reset_scene()
    wood = blib.make_material("AxeHandle", (0.28, 0.18, 0.10), roughness=0.85)
    steel = blib.make_material("AxeSteel", (0.42, 0.44, 0.45), roughness=0.35, metallic=0.85)
    steel_dark = blib.make_material("AxeSteelDark", (0.24, 0.26, 0.27), roughness=0.5, metallic=0.8)
    leather = blib.make_material("AxeWrap", (0.22, 0.13, 0.08), roughness=0.95)

    parts = []
    # Handle with a gentle curve and a flared pommel.
    handle_points = [
        Vector((0.0, 0.0, 0.0)),
        Vector((0.012, 0.0, 0.22)),
        Vector((0.02, 0.0, 0.45)),
        Vector((0.012, 0.0, 0.68)),
        Vector((0.0, 0.0, 0.86)),
    ]
    parts.append(blib.add_tube("Handle", handle_points,
                               [0.040, 0.034, 0.030, 0.028, 0.026], wood, sides=8))
    parts.append(blib.add_blob("Pommel", (0, 0, 0.015), 0.05, wood, subdiv=1,
                               scale=(1.0, 1.0, 0.7), smooth=True))
    # Leather grip rings.
    for i in range(4):
        parts.append(blib.add_tube("Wrap%d" % i,
                                   [Vector((0.01, 0, 0.10 + i * 0.055)),
                                    Vector((0.01, 0, 0.13 + i * 0.055))],
                                   [0.038, 0.038], leather, sides=8))

    # Axe head: a wedge with a thick poll and a thin blade edge.
    # Axe head: a swept profile extruded in Y, thinning to a real cutting edge.
    profile = [
        (-0.06, 0.80, 0.050),
        (-0.06, 1.00, 0.050),
        (0.02, 1.04, 0.042),
        (0.15, 1.01, 0.022),
        (0.21, 0.90, 0.007),
        (0.16, 0.77, 0.020),
        (0.04, 0.73, 0.034),
    ]
    bm = bmesh.new()
    left = [bm.verts.new((x, -t, z)) for x, z, t in profile]
    right = [bm.verts.new((x, t, z)) for x, z, t in profile]
    bm.faces.new(list(reversed(left)))
    bm.faces.new(right)
    count = len(profile)
    for i in range(count):
        j = (i + 1) % count
        bm.faces.new((left[i], left[j], right[j], right[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    head = blib.obj_from_bm(bm, "Head", steel, smooth=False)
    parts.append(head)
    # A darker cheek plate inset on both sides of the head.
    for side in (-1.0, 1.0):
        parts.append(blib.add_box("Cheek%s" % side,
                                  (0.045, side * 0.048, 0.89),
                                  (0.09, 0.008, 0.11), steel_dark, bevel=0.005))

    axe = blib.join(parts, "Axe")
    blib.uv_unwrap(axe)
    blib.save_blend(os.path.join(HERE, "axe.blend"))
    blib.export_glb(os.path.join(OUT_TOOLS, "axe.glb"))
    blib.render_preview(os.path.join(HERE, "preview_axe.png"),
                        location=(1.1, -1.3, 1.0), look_at=(0.08, 0, 0.5))


if __name__ == "__main__":
    build_farfalho()
    build_axe()
    print("CHARACTER_DONE")
