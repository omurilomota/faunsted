"""The player cabin: timber frame, plaster, shingled gable roof, porch.

Designed to the same footprint as the procedural house (7 x 6 m, door on +Z
after glTF conversion) so the village colliders and furniture still fit.

Run: blender --background --factory-startup --python build_house.py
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

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "buildings"))
os.makedirs(OUT, exist_ok=True)

W = 7.0
D = 6.0
WALL_H = 2.7
RIDGE_Z = 4.2
EAVE_Z = 2.8
HALF = W * 0.5
DEPTH_HALF = D * 0.5
ROOF_ANGLE = math.atan2(RIDGE_Z - EAVE_Z, HALF)


def gable_prism(y_center):
    bm = bmesh.new()
    t = 0.09
    verts = [
        bm.verts.new((-HALF, y_center - t, WALL_H)),
        bm.verts.new((HALF, y_center - t, WALL_H)),
        bm.verts.new((0.0, y_center - t, RIDGE_Z)),
        bm.verts.new((-HALF, y_center + t, WALL_H)),
        bm.verts.new((HALF, y_center + t, WALL_H)),
        bm.verts.new((0.0, y_center + t, RIDGE_Z)),
    ]
    for face in [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)]:
        bm.faces.new([verts[i] for i in face])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return blib.obj_from_bm(bm, "Gable", None, smooth=False)


def build_cabin(seed=21):
    blib.reset_scene()
    rnd = random.Random(seed)
    stone = blib.make_material("FoundationStone", (0.30, 0.29, 0.26), roughness=0.95)
    plaster = blib.make_material("Plaster", (0.52, 0.47, 0.37), roughness=0.92)
    timber = blib.make_material("Timber", (0.17, 0.12, 0.08), roughness=0.9)
    timber_light = blib.make_material("TimberLight", (0.24, 0.17, 0.11), roughness=0.9)
    plank = blib.make_material("Plank", (0.33, 0.23, 0.14), roughness=0.9)
    roof_mat = blib.make_material("RoofShingle", (0.30, 0.13, 0.10), roughness=0.88)
    roof_dark = blib.make_material("RoofShingleDark", (0.22, 0.10, 0.08), roughness=0.9)
    glass = blib.make_material("WindowGlass", (0.12, 0.16, 0.18), roughness=0.25)
    metal = blib.make_material("MetalDark", (0.14, 0.15, 0.15), roughness=0.5, metallic=0.7)

    shell = []
    roof = []

    # Foundation and floor.
    shell.append(blib.add_box("Plinth", (0, 0, -0.16), (W + 0.5, D + 0.5, 0.44), stone))
    shell.append(blib.add_box("Floor", (0, 0, 0.10), (W - 0.2, D - 0.2, 0.08), plank))

    # Walls: back, sides, front split around the door.
    door_w = 1.25
    door_h = 2.15
    shell.append(blib.add_box("WallBack", (0, DEPTH_HALF, WALL_H / 2), (W, 0.18, WALL_H), plaster))
    for side in (-1.0, 1.0):
        shell.append(blib.add_box("WallSide%s" % side, (side * HALF, 0, WALL_H / 2),
                                  (0.18, D, WALL_H), plaster))
    seg_w = (W - door_w) * 0.5
    for side in (-1.0, 1.0):
        shell.append(blib.add_box("WallFront%s" % side,
                                  (side * (door_w * 0.5 + seg_w * 0.5), -DEPTH_HALF, WALL_H / 2),
                                  (seg_w, 0.18, WALL_H), plaster))
    shell.append(blib.add_box("WallLintel", (0, -DEPTH_HALF, door_h + (WALL_H - door_h) * 0.5),
                              (door_w, 0.18, WALL_H - door_h), plaster))

    # Timber frame: corner posts, mid posts, rails and braces.
    post_positions = []
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            post_positions.append((sx * (HALF - 0.06), sy * (DEPTH_HALF - 0.06)))
    for sx in (-1.0, 1.0):
        post_positions.append((sx * 2.35, -DEPTH_HALF + 0.06))
        post_positions.append((sx * 2.35, DEPTH_HALF - 0.06))
    for sy in (-1.0, 1.0):
        post_positions.append((-HALF + 0.06, sy * 1.6))
        post_positions.append((HALF - 0.06, sy * 1.6))
    for x, y in post_positions:
        shell.append(blib.add_box("Post", (x, y, WALL_H / 2), (0.17, 0.17, WALL_H), timber))
    for z in (0.18, WALL_H - 0.12):
        shell.append(blib.add_box("RailBack", (0, DEPTH_HALF - 0.02, z), (W, 0.15, 0.16), timber_light))
        shell.append(blib.add_box("RailFront", (0, -DEPTH_HALF + 0.02, z), (W, 0.15, 0.16), timber_light))
        for side in (-1.0, 1.0):
            shell.append(blib.add_box("RailSide%s" % side, (side * (HALF - 0.02), 0, z),
                                      (0.15, D, 0.16), timber_light))
    # Diagonal braces on the side walls.
    for side in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            shell.append(blib.add_box("Brace%s%s" % (side, sy),
                                      (side * (HALF + 0.01), sy * 2.1, 1.35),
                                      (0.11, 0.11, 1.5), timber,
                                      rot=(math.radians(sy * 38), 0, 0)))

    # Gable ends, framed.
    for sy in (-1.0, 1.0):
        shell.append(blib.add_box("GableTrim%s" % sy, (0, sy * DEPTH_HALF, WALL_H + 0.75),
                                  (0.16, 0.16, 1.6), timber))
    # Door frame and open door.
    shell.append(blib.add_box("DoorFrameTop", (0, -DEPTH_HALF, door_h + 0.06),
                              (door_w + 0.16, 0.24, 0.14), timber))
    for side in (-1.0, 1.0):
        shell.append(blib.add_box("DoorFrame%s" % side,
                                  (side * (door_w * 0.5 + 0.04), -DEPTH_HALF, door_h / 2),
                                  (0.14, 0.24, door_h), timber))
    shell.append(blib.add_box("Door", (-door_w * 0.5 + 0.04, -DEPTH_HALF + 0.55, door_h / 2 - 0.03),
                              (0.07, door_w - 0.1, door_h - 0.08), timber_light))
    for i in range(3):
        shell.append(blib.add_box("DoorPlank%d" % i,
                                  (-door_w * 0.5 + 0.08, -DEPTH_HALF + 0.28 + i * 0.36,
                                   door_h / 2 - 0.03),
                                  (0.02, 0.26, door_h - 0.12), timber))
    shell.append(blib.add_blob("DoorHandle", (-door_w * 0.5 + 0.02, -DEPTH_HALF + 1.05, 1.05),
                               0.035, metal, subdiv=1, smooth=True))

    # Windows: frame + glass on the front and sides.
    def window(cx, cy, cz, along_y):
        frame_w = 0.95 if not along_y else 1.05
        frame_h = 0.95
        if along_y:
            shell.append(blib.add_box("WinGlass", (cx, cy, cz), (0.03, 0.8, 0.8), glass))
            for offset in (-0.44, 0.44):
                shell.append(blib.add_box("WinSide", (cx, cy + offset, cz),
                                          (0.07, 0.08, frame_h), timber))
            for offset in (-0.44, 0.44):
                shell.append(blib.add_box("WinTop", (cx, cy, cz + offset),
                                          (0.07, frame_w, 0.08), timber))
        else:
            shell.append(blib.add_box("WinGlass", (cx, cy, cz), (0.8, 0.03, 0.8), glass))
            for offset in (-0.44, 0.44):
                shell.append(blib.add_box("WinSide", (cx + offset, cy, cz),
                                          (0.08, 0.07, frame_h), timber))
            for offset in (-0.44, 0.44):
                shell.append(blib.add_box("WinTop", (cx, cy, cz + offset),
                                          (frame_w, 0.07, 0.08), timber))
            shell.append(blib.add_box("WinCross", (cx, cy, cz), (0.05, 0.04, 0.8), timber))
            shell.append(blib.add_box("WinCrossH", (cx, cy, cz), (0.8, 0.04, 0.05), timber))

    window(-2.25, -DEPTH_HALF - 0.06, 1.5, False)
    window(2.25, -DEPTH_HALF - 0.06, 1.5, False)
    for side in (-1.0, 1.0):
        window(side * (HALF + 0.06), -1.2, 1.5, True)
        window(side * (HALF + 0.06), 1.4, 1.5, True)

    # Porch: step, deck, posts and a small gable roof.
    shell.append(blib.add_box("Step", (0, -DEPTH_HALF - 0.35, 0.06), (1.8, 0.7, 0.14), plank))
    shell.append(blib.add_box("PorchDeck", (0, -DEPTH_HALF - 1.0, 0.09), (3.4, 1.4, 0.12), plank))
    for side in (-1.0, 1.0):
        shell.append(blib.add_box("PorchPost%s" % side,
                                  (side * 1.5, -DEPTH_HALF - 1.55, 1.15),
                                  (0.14, 0.14, 2.3), timber))
    roof.append(blib.add_box("PorchBeam", (0, -DEPTH_HALF - 1.55, 2.3),
                             (3.3, 0.16, 0.16), timber))
    porch_roof = blib.add_box("PorchRoof", (0, -DEPTH_HALF - 1.05, 2.52),
                              (3.8, 1.9, 0.1), roof_dark,
                              rot=(math.radians(-12), 0, 0))
    roof.append(porch_roof)

    # Roof planes, shingles, ridge, ceiling and chimney go into the Roof node.
    for side in (-1.0, 1.0):
        plane = blib.add_box("RoofPlane%s" % side,
                             (side * HALF * 0.5, 0, (RIDGE_Z + EAVE_Z) * 0.5 + 0.02),
                             (math.hypot(HALF + 0.4, RIDGE_Z - EAVE_Z), D + 0.9, 0.12),
                             roof_dark, rot=(0, side * ROOF_ANGLE, 0))
        roof.append(plane)
        rows = 9
        cols = 13
        for r in range(rows):
            t = (r + 0.5) / rows
            s = t * (math.hypot(HALF + 0.4, RIDGE_Z - EAVE_Z))
            for c in range(cols):
                y = -(D + 0.8) * 0.5 + (c + 0.5) * (D + 0.8) / cols
                x = side * s * math.cos(ROOF_ANGLE)
                z = RIDGE_Z - s * math.sin(ROOF_ANGLE) + 0.09
                shingle = blib.add_box("Shingle%d_%d_%s" % (r, c, side),
                                       (x, y, z), (0.42, 0.4, 0.06),
                                       roof_mat if (r + c) % 3 else roof_dark,
                                       rot=(0, side * ROOF_ANGLE, 0))
                roof.append(shingle)
    roof.append(blib.add_box("RidgeCap", (0, 0, RIDGE_Z + 0.14), (0.34, D + 0.9, 0.14), roof_dark))
    roof.append(blib.add_box("Ceiling", (0, 0, WALL_H + 0.04), (W - 0.3, D - 0.3, 0.08), timber))
    roof.append(blib.add_box("Chimney", (2.0, -1.0, 3.2), (0.62, 0.62, 1.9), stone))
    roof.append(blib.add_box("ChimneyCap", (2.0, -1.0, 4.2), (0.78, 0.78, 0.16), stone))

    shell_obj = blib.join(shell, "CabinShell")
    roof_obj = blib.join(roof, "CabinRoof")

    root = bpy.data.objects.new("Cabin", None)
    bpy.context.scene.collection.objects.link(root)
    shell_obj.parent = root
    roof_obj.parent = root

    blib.uv_unwrap(shell_obj)
    blib.uv_unwrap(roof_obj)
    blib.save_blend(os.path.join(HERE, "cabin.blend"))
    blib.export_glb(os.path.join(OUT, "cabin.glb"))
    blib.render_preview(os.path.join(HERE, "preview_cabin.png"),
                        location=(10.0, -12.0, 7.5), look_at=(0, -1.0, 2.2))


if __name__ == "__main__":
    build_cabin()
    print("HOUSE_DONE")
