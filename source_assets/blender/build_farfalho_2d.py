"""Farfalho 2D pilot: a rigged, poseable Farfalho rendered to sprite frames.

Pipeline (docs/PIPELINE_2D.md): the 3D Farfalho is modelled with separate
parts under a Root pivot at ground level, posed by a pure function
pose(clip, frame, count) -- idle breathing, walk cycle with diagonal leg
pairs, a happy jump with squash & stretch, and a tired slump with drooping
leaf ears and closed eyes -- then rendered with a locked ORTHOGRAPHIC camera
in 3 azimuths (front/back/profile; the 4th direction is a horizontal flip in
the engine) on a transparent background at 320x320. compose_farfalho_sheets.py
turns the frames into 128px sprite sheets.

Run: blender --background --factory-startup --python build_farfalho_2d.py
"""
import bpy
import math
import os
import random
import sys
from mathutils import Vector, Euler, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

FRAMES_DIR = os.path.join(HERE, "farfalho2d_frames")
os.makedirs(FRAMES_DIR, exist_ok=True)

CLIPS = {"idle": 4, "walk": 6, "happy": 6, "tired": 4}
DIRECTIONS = {
    "down": Vector((0.0, -6.0, 0.55)),   # front: model faces -Y
    "up": Vector((0.0, 6.0, 0.55)),      # back
    "side": Vector((6.0, 0.0, 0.55)),    # profile (+X side)
}
RENDER_SIZE = 320
ORTHO_SCALE = 1.45
TARGET = Vector((0.0, 0.0, 0.50))


def srgb(hex_color):
    """'#F2B761' -> linear RGB tuple for Principled BSDF."""
    h = hex_color.lstrip("#")
    channels = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
                 for c in channels)


def reparent(obj, parent):
    obj.parent = parent
    obj.matrix_parent_inverse = Matrix.Identity(4)


def set_pivot(obj, pivot, bake_euler=None):
    """Move the object origin to `pivot` (world == local before parenting)."""
    pivot = Vector(pivot)
    rot = Euler(bake_euler).to_matrix() if bake_euler else None
    for vert in obj.data.vertices:
        vert.co -= pivot
        if rot is not None:
            vert.co = rot @ vert.co
    obj.location = pivot
    return obj


def build_farfalho_2d(seed=5):
    blib.reset_scene()
    moss = blib.make_material("FarfalhoMoss", srgb("#5D8A4F"), roughness=0.85)
    moss_dark = blib.make_material("FarfalhoMossDark", srgb("#2E4A33"), roughness=0.9)
    belly_m = blib.make_material("FarfalhoBelly", srgb("#D9D9A8"), roughness=0.8)
    leaf = blib.make_material("FarfalhoLeaf", srgb("#4E7D4C"), roughness=0.8)
    eye_m = blib.make_material("FarfalhoEye", srgb("#16261D"), roughness=0.25)
    glint_m = blib.make_material("FarfalhoGlint", srgb("#FFD98A"), roughness=0.1,
                                 emission=srgb("#FFD98A"), emission_strength=1.2)
    core_m = blib.make_material("FarfalhoCore", srgb("#F2B761"), roughness=0.4,
                                emission=srgb("#F2B761"), emission_strength=4.0)
    foot_m = blib.make_material("FarfalhoFoot", srgb("#5C4028"), roughness=0.9)

    root = bpy.data.objects.new("Root", None)
    root.empty_display_type = "PLAIN_AXES"
    bpy.context.scene.collection.objects.link(root)

    parts = {"root": root, "core_mat": core_m}
    body = blib.add_blob("Body", (0, 0, 0.40), 0.34, moss, subdiv=3,
                         scale=(1.0, 0.95, 0.9), noise=0.03, seed=seed)
    reparent(body, root)
    parts["body"] = body

    belly = blib.add_blob("Belly", (0, -0.16, 0.34), 0.24, belly_m, subdiv=2,
                          scale=(0.9, 0.55, 0.85), noise=0.02, seed=seed + 1)
    reparent(belly, root)
    parts["belly"] = belly

    back = blib.add_blob("BackMoss", (0, 0.12, 0.58), 0.22, moss_dark, subdiv=2,
                         scale=(1.0, 0.9, 0.35), noise=0.25, seed=seed + 2)
    reparent(back, root)
    parts["back"] = back

    tail = blib.add_blob("Tail", (0, 0.31, 0.34), 0.10, moss_dark, subdiv=2,
                         scale=(0.8, 1.0, 0.9), noise=0.2, seed=seed + 4)
    reparent(tail, root)
    parts["tail"] = tail

    # Leaf ears: pivot at the base so poses can flap/droop them.
    for side, label in ((-1.0, "L"), (1.0, "R")):
        base = Vector((side * 0.14, 0.02, 0.62))
        ear = blib.add_blob("Ear" + label, (side * 0.19, 0.02, 0.74), 0.20, leaf,
                            subdiv=2, scale=(0.45, 0.16, 1.25), noise=0.05,
                            seed=seed + 3)
        set_pivot(ear, base, bake_euler=(math.radians(-8), 0, math.radians(side * -22)))
        reparent(ear, root)
        parts["ear_" + label] = ear
        parts["ear_side_" + label] = side

    # Eyes + glints: pivot at their centers so tired can squash them shut.
    for side, label in ((-1.0, "L"), (1.0, "R")):
        center = Vector((side * 0.115, -0.285, 0.46))
        eye = blib.add_blob("Eye" + label, tuple(center), 0.058, eye_m,
                            subdiv=2, scale=(1.0, 0.7, 1.0), smooth=True)
        set_pivot(eye, center)
        reparent(eye, root)
        parts["eye_" + label] = eye

        gcenter = Vector((side * 0.125, -0.325, 0.478))
        glint = blib.add_blob("Glint" + label, tuple(gcenter), 0.016, glint_m,
                              subdiv=1, smooth=True)
        set_pivot(glint, gcenter)
        reparent(glint, root)
        parts["glint_" + label] = glint

    core = blib.add_blob("Core", (0, -0.30, 0.34), 0.075, core_m, subdiv=2,
                         scale=(1.0, 0.7, 1.0), smooth=True)
    reparent(core, root)
    parts["core"] = core

    # Legs: pivot at the hip; diagonal pairs swing together in walk.
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            label = "%s%s" % ("L" if sx < 0 else "R", "F" if sy < 0 else "B")
            hip = Vector((sx * 0.17, sy * 0.14, 0.18))
            leg = blib.add_tube("Leg" + label,
                                [Vector((sx * 0.16, sy * 0.13, 0.16)),
                                 Vector((sx * 0.18, sy * 0.15, 0.02))],
                                [0.055, 0.045], foot_m, sides=6)
            set_pivot(leg, hip)
            reparent(leg, root)
            parts["leg_" + label] = leg
            parts["leg_pair_" + label] = 1.0 if sx * sy > 0 else -1.0

    return parts


def pose(parts, clip, index, count):
    """Apply one sampled pose. Pure function of (clip, index, count)."""
    root = parts["root"]
    root.location = Vector((0.0, 0.0, 0.0))
    root.rotation_euler = Euler((0.0, 0.0, 0.0))
    root.scale = Vector((1.0, 1.0, 1.0))
    for label in ("L", "R"):
        parts["ear_" + label].rotation_euler = Euler((0.0, 0.0, 0.0))
        parts["eye_" + label].scale = Vector((1.0, 1.0, 1.0))
        parts["glint_" + label].scale = Vector((1.0, 1.0, 1.0))
    for label in ("LF", "LB", "RF", "RB"):
        parts["leg_" + label].rotation_euler = Euler((0.0, 0.0, 0.0))

    core_bsdf = parts["core_mat"].node_tree.nodes["Principled BSDF"]
    pulse = 3.6 + 0.8 * math.sin(index * 1.7)
    core_bsdf.inputs["Emission Strength"].default_value = pulse

    if clip == "idle":
        phase = 2.0 * math.pi * index / count
        breath = math.sin(phase)
        root.scale = Vector((1.0 + 0.02 * breath, 1.0 + 0.02 * breath,
                             1.0 - 0.025 * breath))
        root.location.z = 0.008 * breath
        for label in ("L", "R"):
            side = parts["ear_side_" + label]
            parts["ear_" + label].rotation_euler.y = side * 0.05 * math.sin(phase + 0.6)
    elif clip == "walk":
        phase = 2.0 * math.pi * index / count
        root.location.z = 0.02 * abs(math.sin(phase))
        root.rotation_euler.x = 0.05 * math.sin(phase * 2.0)
        root.rotation_euler.y = 0.06 * math.sin(phase)
        for label in ("LF", "LB", "RF", "RB"):
            pair = parts["leg_pair_" + label]
            parts["leg_" + label].rotation_euler.x = 0.55 * pair * math.sin(phase)
        for label in ("L", "R"):
            side = parts["ear_side_" + label]
            parts["ear_" + label].rotation_euler.y = side * (0.08 + 0.07 * math.sin(phase * 2.0))
    elif clip == "happy":
        t = index / max(1, count - 1)
        heights = [-0.03, 0.03, 0.17, 0.25, 0.10, -0.02]
        squashes = [0.90, 1.04, 1.07, 1.05, 0.98, 0.89]
        i = min(index, len(heights) - 1)
        root.location.z = heights[i]
        root.scale = Vector((2.0 - squashes[i], 2.0 - squashes[i], squashes[i]))
        for label in ("L", "R"):
            side = parts["ear_side_" + label]
            flap = -0.35 * math.sin(math.pi * t)
            parts["ear_" + label].rotation_euler.y = side * flap
    elif clip == "tired":
        phase = 2.0 * math.pi * index / count
        breath = math.sin(phase)
        root.rotation_euler.x = 0.20
        root.location.z = -0.02 + 0.005 * breath
        root.scale = Vector((1.02, 1.02, 0.94 + 0.01 * breath))
        for label in ("L", "R"):
            side = parts["ear_side_" + label]
            parts["ear_" + label].rotation_euler.y = side * 0.62
            parts["eye_" + label].scale = Vector((1.0, 1.0, 0.15))
            parts["glint_" + label].scale = Vector((1.0, 1.0, 0.15))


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

    world = bpy.data.worlds.new("Farfalho2DWorld")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.02, 0.03, 0.02, 1.0)
    bg.inputs[1].default_value = 0.0
    scene.world = world

    cam_data = bpy.data.cameras.new("SpriteCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ORTHO_SCALE
    cam_data.clip_end = 50.0
    cam = bpy.data.objects.new("SpriteCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    lights = {}
    for name in DIRECTIONS:
        key_data = bpy.data.lights.new("Key_" + name, type="AREA")
        key_data.energy = 900
        key_data.shape = "DISK"
        key_data.size = 3.0
        key = bpy.data.objects.new("Key_" + name, key_data)
        scene.collection.objects.link(key)
        fill_data = bpy.data.lights.new("Fill_" + name, type="AREA")
        fill_data.energy = 260
        fill_data.shape = "DISK"
        fill_data.size = 4.0
        fill = bpy.data.objects.new("Fill_" + name, fill_data)
        scene.collection.objects.link(fill)
        lights[name] = (key, fill)
    return cam, lights


def place_camera(cam, lights, direction_name):
    position = DIRECTIONS[direction_name]
    cam.location = position
    cam.rotation_euler = (TARGET - position).to_track_quat("-Z", "Y").to_euler()

    key, fill = lights[direction_name]
    outward = (position - TARGET).normalized()
    side_vec = outward.cross(Vector((0, 0, 1))).normalized()
    if side_vec.length < 0.01:
        side_vec = Vector((1, 0, 0))
    key.location = TARGET + outward * 4.0 + side_vec * 1.6 + Vector((0, 0, 2.2))
    key.rotation_euler = (TARGET - key.location).to_track_quat("-Z", "Y").to_euler()
    fill.location = TARGET + outward * 4.0 - side_vec * 2.0 + Vector((0, 0, 0.8))
    fill.rotation_euler = (TARGET - fill.location).to_track_quat("-Z", "Y").to_euler()
    key.hide_render = False
    fill.hide_render = False
    for other, (k, f) in lights.items():
        if other != direction_name:
            k.hide_render = True
            f.hide_render = True


def main():
    parts = build_farfalho_2d()
    pose(parts, "idle", 0, CLIPS["idle"])
    blib.save_blend(os.path.join(HERE, "farfalho_2d.blend"))

    cam, lights = setup_camera_and_lights()
    scene = bpy.context.scene
    rendered = 0
    for clip, count in CLIPS.items():
        for index in range(count):
            pose(parts, clip, index, count)
            for direction_name in DIRECTIONS:
                place_camera(cam, lights, direction_name)
                path = os.path.join(
                    FRAMES_DIR, "%s_%s_%02d.png" % (clip, direction_name, index))
                scene.render.filepath = path
                bpy.ops.render.render(write_still=True)
                rendered += 1
                print("RENDERED", clip, direction_name, index, path)
    print("FARFALHO_2D_DONE frames=%d" % rendered)


if __name__ == "__main__":
    main()
