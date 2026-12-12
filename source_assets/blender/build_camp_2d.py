"""Camp and buildings 2D props (Fase 2, lote 2): static models -> sprites.

Same pipeline as the vegetation props: blib models in the closed palette,
one locked ORTHOGRAPHIC front camera (model faces -Y), transparent film,
feet at z=0. compose_camp_props.py downscales to locked cells:
tent 128x128, logs 128x128, campfire 128x128, flame 64x128,
workbench 128x128, nest 128x128.
Run: blender --background --factory-startup --python build_camp_2d.py
"""
import bpy
import math
import os
import sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

FRAMES_DIR = os.path.join(HERE, "camp2d_frames")
os.makedirs(FRAMES_DIR, exist_ok=True)
RENDER_SIZE = 480

PROPS = {
    "tent": (2.6, Vector((0, 0, 0.62))),
    "logs": (1.8, Vector((0, 0, 0.30))),
    "campfire": (1.6, Vector((0, 0, 0.22))),
    "flame": (1.1, Vector((0, 0, 0.42))),
    "workbench": (2.2, Vector((0, 0, 0.48))),
    "nest": (1.7, Vector((0, 0, 0.28))),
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


def add_tri_prism(name, half_width, peak_z, depth, material, y_center=0.0):
    """Triangular prism: ridge along Y, apex up (tent silhouette from front)."""
    hw = half_width
    y0 = y_center - depth / 2.0
    y1 = y_center + depth / 2.0
    bm = blib.bmesh.new()
    verts = [
        bm.verts.new((-hw, y0, 0.02)),
        bm.verts.new((hw, y0, 0.02)),
        bm.verts.new((0.0, y0, peak_z)),
        bm.verts.new((-hw, y1, 0.02)),
        bm.verts.new((hw, y1, 0.02)),
        bm.verts.new((0.0, y1, peak_z)),
    ]
    for tri in ((0, 2, 1), (3, 4, 5), (0, 3, 5, 2), (2, 5, 4, 1), (1, 4, 3, 0)):
        bm.faces.new(tuple(verts[i] for i in tri))
    blib.bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return blib.obj_from_bm(bm, name, material)


def add_teardrop(name, center, radius, material):
    """Cone-topped blob: sphere scaled, verts pulled up past mid-height."""
    bm = blib.bmesh.new()
    blib.bmesh.ops.create_icosphere(bm, subdivisions=2, radius=radius)
    sx, sy, sz = 0.75, 0.55, 1.55
    cx, cy, cz = center
    for vert in bm.verts:
        t = vert.co.z / radius
        pull = 1.0 + 0.55 * max(0.0, t)
        vert.co.x *= sx
        vert.co.y *= sy
        vert.co.z = vert.co.z * sz * pull + cz
        vert.co.x += cx
        vert.co.y += cy
    return blib.obj_from_bm(bm, name, material, smooth=True)


def build_tent(m):
    objs = []
    objs.append(add_tri_prism("TentBody", 0.85, 1.05, 1.35, m["canvas"]))
    objs.append(add_tri_prism("TentFront", 0.60, 0.78, 0.10, m["canvas_dark"], y_center=-0.70))
    objs.append(add_tri_prism("TentDoor", 0.30, 0.52, 0.08, m["ink"], y_center=-0.76))
    objs.append(blib.add_tube("TentRidge",
                              [Vector((0, -0.72, 1.06)), Vector((0, 0.72, 1.06))],
                              [0.045, 0.045], m["wood_dark"], sides=7))
    objs.append(blib.add_blob("TentTop", (0.0, -0.70, 1.10), 0.075, m["wood_dark"],
                              subdiv=2, smooth=True))
    objs.append(blib.add_blob("TentPatch", (-0.48, -0.76, 0.42), 0.13, m["cream"],
                              subdiv=2, scale=(1.0, 0.35, 1.0), smooth=True))
    return objs


def build_logs(m):
    objs = []
    objs.append(blib.add_tube("LogA",
                              [Vector((-0.55, -0.20, 0.16)), Vector((0.55, -0.20, 0.16))],
                              [0.16, 0.16], m["wood_dark"], sides=9))
    objs.append(blib.add_tube("LogB",
                              [Vector((-0.45, 0.18, 0.16)), Vector((0.45, 0.18, 0.16))],
                              [0.16, 0.16], m["wood_light"], sides=9))
    objs.append(blib.add_tube("LogTop",
                              [Vector((-0.30, 0.0, 0.42)), Vector((0.30, 0.0, 0.42))],
                              [0.14, 0.14], m["wood_dark"], sides=9))
    for i, x in enumerate((-0.55, 0.45, -0.30)):
        objs.append(blib.add_blob("LogEnd%d" % i, (x, -0.36, 0.16), 0.13, m["wood_light"],
                                  subdiv=2, scale=(1.0, 0.35, 1.0), smooth=True))
    return objs


def build_campfire(m):
    objs = []
    for i in range(2):
        objs.append(blib.add_tube("FireLog%d" % i,
                                  [Vector((-0.42, -0.10 + i * 0.20, 0.10)),
                                   Vector((0.42, 0.10 - i * 0.20, 0.12))],
                                  [0.09, 0.07], m["wood_dark"], sides=8))
    for i in range(5):
        ang = 2.0 * math.pi * i / 5.0 + 0.3
        objs.append(blib.add_blob("FireStone%d" % i,
                                  (0.48 * math.cos(ang), 0.30 * math.sin(ang), 0.12),
                                  0.15, m["stone_dark"], subdiv=2,
                                  scale=(1.1, 0.9, 0.7), noise=0.12, seed=81 + i))
    objs.append(blib.add_blob("EmberBed", (0.0, 0.0, 0.14), 0.26, m["ink"],
                              subdiv=2, scale=(1.2, 0.9, 0.45), smooth=True))
    return objs


def build_flame(m):
    objs = []
    objs.append(add_teardrop("FlameOuter", (0.0, 0.0, 0.34), 0.26, m["flame_orange"]))
    objs.append(add_teardrop("FlameMid", (0.02, -0.05, 0.30), 0.185, m["amber"]))
    objs.append(add_teardrop("FlameCore", (0.0, -0.09, 0.24), 0.115, m["amber_light"]))
    return objs


def build_workbench(m):
    objs = []
    objs.append(blib.add_blob("BenchTop", (0.0, 0, 0.78), 0.62, m["wood_light"],
                              subdiv=2, scale=(1.55, 0.85, 0.22), smooth=True))
    objs.append(blib.add_tube("BenchLegL",
                              [Vector((-0.70, -0.15, 0.02)), Vector((-0.70, -0.15, 0.70))],
                              [0.10, 0.09], m["wood_dark"], sides=8))
    objs.append(blib.add_tube("BenchLegR",
                              [Vector((0.70, -0.15, 0.02)), Vector((0.70, -0.15, 0.70))],
                              [0.10, 0.09], m["wood_dark"], sides=8))
    objs.append(blib.add_tube("BenchBrace",
                              [Vector((-0.70, -0.15, 0.22)), Vector((0.70, -0.15, 0.22))],
                              [0.06, 0.06], m["wood_dark"], sides=7))
    objs.append(blib.add_blob("BenchPlank", (-0.30, -0.28, 0.95), 0.30, m["wood_dark"],
                              subdiv=2, scale=(1.3, 0.6, 0.18), smooth=True))
    objs.append(blib.add_blob("BenchTool", (0.42, -0.30, 1.00), 0.12, m["stone"],
                              subdiv=2, scale=(1.2, 0.7, 0.5), smooth=True))
    objs.append(blib.add_blob("BenchLeaves", (0.55, -0.25, 1.02), 0.14, m["leaf_base"],
                              subdiv=2, scale=(1.0, 0.8, 0.6), noise=0.15, seed=91))
    return objs


def build_nest(m):
    objs = []
    objs.append(blib.add_blob("NestBowl", (0.0, 0, 0.20), 0.48, m["wood_light"],
                              subdiv=3, scale=(1.25, 1.0, 0.5), noise=0.15, seed=101))
    objs.append(blib.add_blob("NestInner", (0.0, -0.05, 0.32), 0.36, m["leaf_mid"],
                              subdiv=2, scale=(1.2, 0.95, 0.45), noise=0.15, seed=102))
    objs.append(blib.add_blob("NestCushion", (0.0, -0.08, 0.40), 0.26, m["cream"],
                              subdiv=2, scale=(1.15, 0.9, 0.4), smooth=True))
    for i in range(4):
        ang = 2.0 * math.pi * i / 4.0 + 0.5
        objs.append(blib.add_tube("NestStick%d" % i,
                                  [Vector((0.45 * math.cos(ang), -0.28, 0.18 + 0.06 * i)),
                                   Vector((0.62 * math.cos(ang + 0.4), -0.34, 0.14 + 0.06 * i))],
                                  [0.04, 0.025], m["wood_dark"], sides=6))
    return objs


def build_all():
    blib.reset_scene()
    m = {
        "wood_dark": blib.make_material("WoodDark", srgb("#5C4028"), roughness=0.9),
        "wood_light": blib.make_material("WoodLight", srgb("#9A7350"), roughness=0.9),
        "canvas": blib.make_material("Canvas", srgb("#8A7A52"), roughness=0.95),
        "canvas_dark": blib.make_material("CanvasDark", srgb("#6B5B3A"), roughness=0.95),
        "ink": blib.make_material("Ink", srgb("#16261D"), roughness=0.9),
        "amber": blib.make_material("Amber", srgb("#F2B761"), roughness=0.6,
                                    emission=srgb("#F2B761"), emission_strength=0.7),
        "amber_light": blib.make_material("AmberLight", srgb("#FFD98A"), roughness=0.6,
                                          emission=srgb("#FFD98A"), emission_strength=0.9),
        "flame_orange": blib.make_material("FlameOrange", srgb("#D95F26"), roughness=0.6,
                                           emission=srgb("#D95F26"), emission_strength=0.8),
        "cream": blib.make_material("Cream", srgb("#D9D9A8"), roughness=0.85),
        "leaf_mid": blib.make_material("LeafMid", srgb("#4E7D4C"), roughness=0.85),
        "leaf_base": blib.make_material("LeafBase", srgb("#5D8A4F"), roughness=0.85),
        "stone": blib.make_material("Stone", srgb("#8B9299"), roughness=0.95),
        "stone_dark": blib.make_material("StoneShadow", srgb("#5F666D"), roughness=0.95),
    }
    groups = {
        "tent": build_tent(m),
        "logs": build_logs(m),
        "campfire": build_campfire(m),
        "flame": build_flame(m),
        "workbench": build_workbench(m),
        "nest": build_nest(m),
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

    world = bpy.data.worlds.new("Camp2DWorld")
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
    blib.save_blend(os.path.join(HERE, "camp_2d.blend"))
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
    print("CAMP_2D_DONE props=%d" % len(groups))


if __name__ == "__main__":
    main()
