"""Vegetation 2D props (Fase 2): static models rendered to single sprites.

Same pipeline as the Farfalho pilot (docs/PIPELINE_2D.md): each prop is
modelled with blib.py from the closed palette, rendered once with a locked
ORTHOGRAPHIC camera (front view, model faces -Y) on a transparent
background, and feet-anchored. compose_vegetation_props.py downscales the
frames to the locked cells (tree 192x256, rock 128x128, ...; see the
PROPS table below).
Run: blender --background --factory-startup --python build_vegetation_2d.py
"""
import bpy
import math
import os
import sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

FRAMES_DIR = os.path.join(HERE, "vegetation2d_frames")
os.makedirs(FRAMES_DIR, exist_ok=True)
RENDER_SIZE = 480

# prop -> (ortho_scale, target) -- fixed framing per prop, feet at z=0.
PROPS = {
    "tree": (3.6, Vector((0, 0, 1.45))),
    "tree_stump": (1.8, Vector((0, 0, 0.34))),
    "rock": (2.3, Vector((0, 0, 0.55))),
    "rock_depleted": (1.4, Vector((0, 0, 0.28))),
    "bush": (1.9, Vector((0, 0, 0.55))),
    "bush_depleted": (1.9, Vector((0, 0, 0.45))),
    "fern": (1.5, Vector((0, 0, 0.42))),
    "moss_stone": (1.4, Vector((0, 0, 0.30))),
    "sapling": (1.6, Vector((0, 0, 0.55))),
    "glowshroom": (1.3, Vector((0, 0, 0.40))),
}


def srgb(hex_color):
    h = hex_color.lstrip("#")
    channels = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
                 for c in channels)


def hide_all(objects):
    for obj in objects:
        obj.hide_render = True


def show_only(objects, keep):
    for obj in objects:
        obj.hide_render = obj not in keep


# ---------------------------------------------------------------------------
# Prop builders (each returns its objects; feet at z=0, front faces -Y)
# ---------------------------------------------------------------------------

def build_tree(m):
    objs = []
    objs.append(blib.add_tube("Trunk",
                              [Vector((0, 0, 0)), Vector((0.03, 0, 1.15)),
                               Vector((0.0, 0, 2.05))],
                              [0.30, 0.22, 0.13], m["wood_dark"], sides=9))
    objs.append(blib.add_tube("BranchL",
                              [Vector((0.02, 0, 1.45)),
                               Vector((-0.55, 0.05, 1.95))],
                              [0.09, 0.05], m["wood_dark"], sides=7))
    objs.append(blib.add_tube("BranchR",
                              [Vector((0.02, 0, 1.60)),
                               Vector((0.60, -0.05, 2.10))],
                              [0.09, 0.05], m["wood_dark"], sides=7))
    canopy = [
        ((0.0, 0.0, 2.45), 1.02, m["leaf_dark"]),
        ((-0.62, 0.08, 2.20), 0.68, m["leaf_mid"]),
        ((0.60, -0.08, 2.30), 0.72, m["leaf_mid"]),
        ((0.05, 0.12, 2.95), 0.66, m["leaf_light"]),
        ((-0.45, -0.15, 2.62), 0.50, m["leaf_light"]),
        ((0.55, 0.18, 2.68), 0.52, m["leaf_base"]),
        ((0.0, -0.30, 2.10), 0.58, m["leaf_base"]),
    ]
    for i, (pos, radius, mat) in enumerate(canopy):
        objs.append(blib.add_blob("Canopy%d" % i, pos, radius, mat, subdiv=3,
                                  scale=(1.0, 0.9, 0.78), noise=0.12, seed=21 + i))
    for i in range(5):
        ang = 2.0 * math.pi * i / 5.0 + 0.4
        pos = (0.55 * math.cos(ang), -0.45, 2.35 + 0.35 * math.sin(ang * 2.0))
        objs.append(blib.add_blob("Berry%d" % i, pos, 0.09, m["amber"],
                                  subdiv=2, smooth=True))
    return objs


def build_tree_stump(m):
    objs = [blib.add_tube("Stump",
                          [Vector((0, 0, 0)), Vector((0, 0, 0.62))],
                          [0.34, 0.30], m["wood_dark"], sides=10)]
    objs.append(blib.add_blob("StumpTop", (0, 0, 0.63), 0.30, m["wood_light"],
                              subdiv=2, scale=(1.0, 1.0, 0.14), smooth=True))
    objs.append(blib.add_tube("Root",
                              [Vector((0.1, -0.1, 0.10)),
                               Vector((0.45, -0.3, 0.02))],
                              [0.09, 0.04], m["wood_dark"], sides=7))
    return objs


def build_rock(m, depleted=False):
    objs = []
    big = blib.add_blob("RockBig", (0, 0, 0.52), 0.62, m["stone"], subdiv=3,
                        scale=(1.15, 0.9, 0.85), noise=0.16, seed=31)
    objs.append(big)
    if not depleted:
        objs.append(blib.add_blob("RockSmall", (0.58, -0.18, 0.30), 0.36,
                                  m["stone_dark"], subdiv=2, scale=(1.05, 0.9, 0.75),
                                  noise=0.15, seed=32))
        objs.append(blib.add_blob("RockMoss", (-0.20, -0.30, 0.95), 0.28,
                                  m["leaf_base"], subdiv=2, scale=(1.2, 0.7, 0.35),
                                  noise=0.2, seed=33))
    else:
        objs.append(blib.add_blob("RockShard", (0.45, -0.15, 0.18), 0.24,
                                  m["stone_dark"], subdiv=2, scale=(1.1, 0.9, 0.6),
                                  noise=0.15, seed=34))
    return objs


def build_bush(m, depleted=False):
    objs = []
    blobs = [
        ((0.0, 0, 0.52), 0.52, m["leaf_dark"]),
        ((-0.42, 0.05, 0.42), 0.40, m["leaf_mid"]),
        ((0.44, -0.05, 0.46), 0.42, m["leaf_base"]),
        ((-0.15, -0.20, 0.78), 0.36, m["leaf_light"]),
        ((0.30, 0.15, 0.72), 0.34, m["leaf_mid"]),
    ]
    if depleted:
        blobs = [b[0:2] + (m["leaf_dark"],) for b in blobs[:3]]
    for i, (pos, radius, mat) in enumerate(blobs):
        objs.append(blib.add_blob("BushBlob%d" % i, pos, radius, mat, subdiv=3,
                                  scale=(1.0, 0.9, 0.8), noise=0.14, seed=41 + i))
    objs.append(blib.add_tube("BushStem",
                              [Vector((0, 0, 0.1)), Vector((0, 0, 0.45))],
                              [0.07, 0.05], m["wood_dark"], sides=7))
    if not depleted:
        for i in range(6):
            ang = 2.0 * math.pi * i / 6.0 + 0.3
            pos = (0.48 * math.cos(ang), -0.38, 0.55 + 0.28 * math.sin(ang * 2.0))
            objs.append(blib.add_blob("BushBerry%d" % i, pos, 0.085, m["amber"],
                                      subdiv=2, smooth=True))
    return objs


def build_fern(m):
    objs = []
    for i in range(7):
        ang = math.radians(-70 + i * 23)
        tip = Vector((math.sin(ang) * 0.62, -0.12 - 0.10 * math.cos(ang),
                      0.72 - 0.28 * abs(math.sin(ang))))
        mid = Vector((math.sin(ang) * 0.30, -0.05, 0.52))
        objs.append(blib.add_tube("Frond%d" % i,
                                  [Vector((math.sin(ang) * 0.06, 0, 0.05)), mid, tip],
                                  [0.045, 0.035, 0.015],
                                  m["leaf_mid"] if i % 2 else m["leaf_base"],
                                  sides=6))
    objs.append(blib.add_blob("FernCore", (0, 0, 0.18), 0.20, m["leaf_dark"],
                              subdiv=2, scale=(1.1, 0.9, 0.6), noise=0.1, seed=51))
    return objs


def build_moss_stone(m):
    objs = [blib.add_blob("MossStone", (0, 0, 0.30), 0.42, m["stone_dark"],
                          subdiv=3, scale=(1.15, 0.9, 0.7), noise=0.12, seed=61)]
    objs.append(blib.add_blob("MossStoneTop", (-0.08, -0.10, 0.52), 0.30,
                              m["leaf_base"], subdiv=2, scale=(1.2, 0.8, 0.35),
                              noise=0.18, seed=62))
    objs.append(blib.add_blob("MossStoneSide", (0.35, -0.22, 0.22), 0.18,
                              m["stone"], subdiv=2, scale=(1.0, 0.8, 0.6),
                              noise=0.12, seed=63))
    return objs


def build_sapling(m):
    objs = [blib.add_tube("SaplingTrunk",
                          [Vector((0, 0, 0)), Vector((0.02, 0, 0.85))],
                          [0.09, 0.05], m["wood_dark"], sides=8)]
    objs.append(blib.add_blob("SaplingLeafA", (-0.30, 0, 1.05), 0.34,
                              m["leaf_mid"], subdiv=2, scale=(1.0, 0.8, 0.7),
                              noise=0.1, seed=71))
    objs.append(blib.add_blob("SaplingLeafB", (0.28, -0.05, 1.18), 0.30,
                              m["leaf_light"], subdiv=2, scale=(1.0, 0.8, 0.7),
                              noise=0.1, seed=72))
    objs.append(blib.add_blob("SaplingLeafC", (0.0, 0.08, 1.38), 0.26,
                              m["leaf_base"], subdiv=2, scale=(1.0, 0.8, 0.7),
                              noise=0.1, seed=73))
    objs.append(blib.add_blob("SaplingTop", (0.02, 0, 1.58), 0.07, m["amber"],
                              subdiv=2, smooth=True))
    return objs


def build_glowshroom(m):
    objs = []
    caps = [((0.0, 0, 0.62), 0.34), ((-0.42, 0.08, 0.42), 0.24),
            ((0.40, -0.06, 0.48), 0.27)]
    for i, (pos, radius) in enumerate(caps):
        objs.append(blib.add_tube("ShroomStem%d" % i,
                                  [Vector((pos[0] * 0.7, pos[1], 0.0)),
                                   Vector((pos[0], pos[1], pos[2] - 0.05))],
                                  [0.09, 0.07], m["cream"], sides=8))
        objs.append(blib.add_blob("ShroomCap%d" % i, pos, radius, m["glow"],
                                  subdiv=2, scale=(1.15, 1.05, 0.55), smooth=True))
    return objs


def build_all():
    blib.reset_scene()
    m = {
        "wood_dark": blib.make_material("WoodDark", srgb("#5C4028"), roughness=0.9),
        "wood_light": blib.make_material("WoodLight", srgb("#9A7350"), roughness=0.9),
        "leaf_dark": blib.make_material("LeafDark", srgb("#2E4A33"), roughness=0.9),
        "leaf_mid": blib.make_material("LeafMid", srgb("#4E7D4C"), roughness=0.85),
        "leaf_base": blib.make_material("LeafBase", srgb("#5D8A4F"), roughness=0.85),
        "leaf_light": blib.make_material("LeafLight", srgb("#8FBF6F"), roughness=0.8),
        "stone": blib.make_material("Stone", srgb("#8B9299"), roughness=0.95),
        "stone_dark": blib.make_material("StoneShadow", srgb("#5F666D"), roughness=0.95),
        "cream": blib.make_material("Cream", srgb("#D9D9A8"), roughness=0.85),
        "amber": blib.make_material("Amber", srgb("#F2B761"), roughness=0.6),
        "glow": blib.make_material("GlowCap", srgb("#8FE8D8"), roughness=0.5,
                                  emission=srgb("#8FE8D8"), emission_strength=1.6),
    }
    groups = {
        "tree": build_tree(m),
        "tree_stump": build_tree_stump(m),
        "rock": build_rock(m),
        "rock_depleted": build_rock(m, depleted=True),
        "bush": build_bush(m),
        "bush_depleted": build_bush(m, depleted=True),
        "fern": build_fern(m),
        "moss_stone": build_moss_stone(m),
        "sapling": build_sapling(m),
        "glowshroom": build_glowshroom(m),
    }
    return groups


def setup_camera_and_lights():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.render.resolution_x = RENDER_SIZE
    scene.render.resolution_y = RENDER_SIZE
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"

    world = bpy.data.worlds.new("Vegetation2DWorld")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.02, 0.03, 0.02, 1.0)
    bg.inputs[1].default_value = 0.0
    scene.world = world

    cam_data = bpy.data.cameras.new("SpriteCam")
    cam_data.type = "ORTHO"
    cam_data.clip_end = 50.0
    cam = bpy.data.objects.new("SpriteCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    key_data = bpy.data.lights.new("Key", type="AREA")
    key_data.energy = 900
    key_data.shape = "DISK"
    key_data.size = 3.0
    key = bpy.data.objects.new("Key", key_data)
    scene.collection.objects.link(key)
    fill_data = bpy.data.lights.new("Fill", type="AREA")
    fill_data.energy = 260
    fill_data.shape = "DISK"
    fill_data.size = 5.0
    fill = bpy.data.objects.new("Fill", fill_data)
    scene.collection.objects.link(fill)
    return cam, key, fill


def main():
    groups = build_all()
    blib.save_blend(os.path.join(HERE, "vegetation_2d.blend"))
    all_objs = [obj for objs in groups.values() for obj in objs]

    cam, key, fill = setup_camera_and_lights()
    scene = bpy.context.scene
    cam_data = cam.data
    for name, objs in groups.items():
        show_only(all_objs, set(objs))
        ortho_scale, target = PROPS[name]
        cam_data.ortho_scale = ortho_scale
        position = target + Vector((0.0, -6.0, 0.0))
        cam.location = position
        cam.rotation_euler = (target - position).to_track_quat("-Z", "Y").to_euler()
        key.location = target + Vector((1.6, -4.0, 2.2))
        key.rotation_euler = (target - key.location).to_track_quat("-Z", "Y").to_euler()
        fill.location = target + Vector((-2.0, -4.0, 0.8))
        fill.rotation_euler = (target - fill.location).to_track_quat("-Z", "Y").to_euler()
        path = os.path.join(FRAMES_DIR, "%s.png" % name)
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        print("RENDERED", name, path)
    print("VEGETATION_2D_DONE props=%d" % len(groups))


if __name__ == "__main__":
    main()
