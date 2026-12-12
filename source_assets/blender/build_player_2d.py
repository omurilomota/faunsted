"""Player 2D (Fase 2): a rigged, poseable gardener rendered to sprite frames.

Same pipeline as the Farfalho pilot (docs/PIPELINE_2D.md): separate parts
under a Root pivot at ground level, pure pose(clip, frame, count) -- idle
breathing and a walk cycle with opposite arm/leg swing -- locked
ORTHOGRAPHIC camera in 3 azimuths (front/back/profile; the engine flips
the profile for the 4th direction) on a transparent background at 320x320.
compose_player_sheets.py turns the frames into 128px sprite sheets.
The model front faces -Y, so the profile render faces screen-left.

Run: blender --background --factory-startup --python build_player_2d.py
"""
import bpy
import math
import os
import sys
from mathutils import Vector, Euler, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

FRAMES_DIR = os.path.join(HERE, "player2d_frames")
os.makedirs(FRAMES_DIR, exist_ok=True)

CLIPS = {"idle": 4, "walk": 6}
DIRECTIONS = {
    "down": Vector((0.0, -6.0, 0.85)),   # front: model faces -Y
    "up": Vector((0.0, 6.0, 0.85)),      # back
    "side": Vector((6.0, 0.0, 0.85)),    # profile (+X side)
}
RENDER_SIZE = 320
ORTHO_SCALE = 2.35
TARGET = Vector((0.0, 0.0, 0.85))
LIMB_PARTS = ("leg_L", "leg_R", "boot_L", "boot_R",
              "arm_L", "arm_R", "hand_L", "hand_R")


def srgb(hex_color):
    h = hex_color.lstrip("#")
    channels = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
                 for c in channels)


def reparent(obj, parent):
    obj.parent = parent
    obj.matrix_parent_inverse = Matrix.Identity(4)


def set_pivot(obj, pivot):
    """Move the object origin to `pivot` (world == local before parenting)."""
    pivot = Vector(pivot)
    for vert in obj.data.vertices:
        vert.co -= pivot
    obj.location = pivot
    return obj


def build_player_2d():
    blib.reset_scene()
    coat = blib.make_material("PlayerCoat", srgb("#2E4A33"), roughness=0.9)
    coat_dark = blib.make_material("PlayerCoatDark", srgb("#16261D"), roughness=0.95)
    pants = blib.make_material("PlayerPants", srgb("#5C4028"), roughness=0.95)
    skin = blib.make_material("PlayerSkin", srgb("#D9D9A8"), roughness=0.7)
    hair_m = blib.make_material("PlayerHair", srgb("#16261D"), roughness=0.95)
    scarf_m = blib.make_material("PlayerScarf", srgb("#F2B761"), roughness=0.8)
    shirt_m = blib.make_material("PlayerShirt", srgb("#D9D9A8"), roughness=0.85)
    wood_m = blib.make_material("PlayerWood", srgb("#7A5C3E"), roughness=0.9)
    wood_light = blib.make_material("PlayerWoodLight", srgb("#9A7350"), roughness=0.9)
    eye_m = blib.make_material("PlayerEye", srgb("#16261D"), roughness=0.3)
    lamp_m = blib.make_material("PlayerLamp", srgb("#FFD98A"), roughness=0.4,
                                emission=srgb("#FFD98A"), emission_strength=2.0)

    root = bpy.data.objects.new("Root", None)
    root.empty_display_type = "PLAIN_AXES"
    bpy.context.scene.collection.objects.link(root)
    parts = {"root": root}

    # Legs + boots: pivot at the hip so walk can swing them. The leg tops
    # start inside the belt/torso volume so nothing floats at the waist.
    for side, label in ((-1.0, "L"), (1.0, "R")):
        hip = Vector((side * 0.13, 0.0, 0.62))
        leg = blib.add_tube("Leg" + label,
                            [Vector((side * 0.13, 0.0, 0.68)),
                             Vector((side * 0.14, 0.0, 0.12))],
                            [0.10, 0.078], pants, sides=8)
        set_pivot(leg, hip)
        reparent(leg, root)
        parts["leg_" + label] = leg

        boot = blib.add_blob("Boot" + label, (side * 0.14, -0.05, 0.07), 0.11,
                             wood_m, subdiv=2, scale=(0.95, 1.5, 0.7))
        set_pivot(boot, hip)
        reparent(boot, root)
        parts["boot_" + label] = boot

        # Dark sole under the boot, parented to the boot so it follows the
        # walk swing around the same hip pivot.
        sole = blib.add_blob("Sole" + label, (side * 0.14, -0.06, 0.04), 0.105,
                             coat_dark, subdiv=2, scale=(0.98, 1.55, 0.35),
                             smooth=True)
        set_pivot(sole, hip)
        sole.location = Vector((0.0, 0.0, 0.0))
        reparent(sole, boot)

        # Arms + hands: pivot at the shoulder, embedded in the torso volume
        # (shoulder cap below covers the joint) so sleeves read as attached,
        # not floating beside the body.
        shoulder = Vector((side * 0.28, 0.0, 1.16))
        arm = blib.add_tube("Arm" + label,
                            [Vector((side * 0.28, 0.0, 1.18)),
                             Vector((side * 0.35, 0.0, 0.86))],
                            [0.09, 0.068], coat, sides=8)
        set_pivot(arm, shoulder)
        reparent(arm, root)
        parts["arm_" + label] = arm

        hand = blib.add_blob("Hand" + label, (side * 0.37, 0.0, 0.82), 0.075,
                             skin, subdiv=2, scale=(1.0, 1.0, 1.0), smooth=True)
        set_pivot(hand, shoulder)
        reparent(hand, root)
        parts["hand_" + label] = hand

        cap = blib.add_blob("Shoulder" + label, (side * 0.29, 0.0, 1.17), 0.115,
                            coat_dark, subdiv=2, scale=(1.0, 0.9, 0.9),
                            smooth=True)
        set_pivot(cap, shoulder)
        cap.location = Vector((0.0, 0.0, 0.0))
        reparent(cap, arm)

    torso = blib.add_blob("Torso", (0, 0, 0.98), 0.30, coat, subdiv=3,
                          scale=(1.02, 0.68, 1.12), noise=0.01, seed=11)
    reparent(torso, root)
    parts["torso"] = torso

    # Cream shirt front embedded in the torso (mostly inside the coat
    # volume, only a shallow front panel shows) so it reads as clothing,
    # not as a separate ball stuck on the chest.
    chest = blib.add_blob("ShirtFront", (0, -0.15, 1.03), 0.19, shirt_m,
                          subdiv=2, scale=(1.0, 0.55, 1.2), smooth=True)
    reparent(chest, root)
    parts["shirt_front"] = chest

    belt = blib.add_blob("Belt", (0, 0, 0.74), 0.28, wood_m, subdiv=2,
                         scale=(1.05, 0.78, 0.38), smooth=True)
    reparent(belt, root)
    parts["belt"] = belt

    # Front detail on the coat: brass buckle and two buttons, all small and
    # seated on the garment surface so the torso gains detail without new
    # silhouettes or new colors (amber/dark wood from the closed palette).
    buckle = blib.add_blob("Buckle", (0, -0.21, 0.73), 0.055, scarf_m,
                           subdiv=2, scale=(1.3, 0.5, 0.9), smooth=True)
    reparent(buckle, root)
    parts["buckle"] = buckle
    for bz in (1.12, 0.95):
        btn = blib.add_blob("Button", (0, -0.20, bz), 0.032, wood_m,
                            subdiv=2, scale=(1.0, 0.55, 1.0), smooth=True)
        reparent(btn, root)

    scarf = blib.add_blob("Scarf", (0, 0, 1.28), 0.21, scarf_m, subdiv=2,
                          scale=(1.18, 0.95, 0.44), smooth=True)
    reparent(scarf, root)
    parts["scarf"] = scarf

    # Backpack seated against the back (its front sinks into the torso
    # volume) with a darker flap band, so the up/side views read as a
    # load carried on the back, not a ball floating behind it.
    pack = blib.add_blob("Backpack", (0, 0.22, 1.02), 0.25, wood_light,
                         subdiv=2, scale=(1.05, 0.55, 1.2), noise=0.02, seed=12)
    reparent(pack, root)
    parts["backpack"] = pack
    flap = blib.add_blob("PackFlap", (0, 0.30, 1.14), 0.20, wood_m,
                         subdiv=2, scale=(1.1, 0.45, 0.55), smooth=True)
    reparent(flap, root)
    parts["pack_flap"] = flap

    # Lantern touching the right hand/hip area (the amber dot of the old
    # SVG), seated against the hand instead of floating off the hip.
    lamp = blib.add_blob("Lantern", (0.38, -0.08, 0.80), 0.085, lamp_m,
                         subdiv=2, scale=(1.0, 1.0, 1.15), smooth=True)
    reparent(lamp, root)
    parts["lantern"] = lamp

    # Bigger head at the top of the frame: at game scale the face is the
    # identity cue, so it grows relative to the torso (anchor proportions).
    head = blib.add_blob("Head", (0, 0, 1.52), 0.27, skin, subdiv=3,
                         scale=(0.98, 0.92, 1.06), smooth=True)
    reparent(head, root)
    parts["head"] = head

    # Hair cap pushed back (+Y) so the face stays visible from the front.
    hair = blib.add_blob("Hair", (0, 0.05, 1.63), 0.28, hair_m, subdiv=2,
                         scale=(1.0, 0.94, 0.8), noise=0.03, seed=13)
    reparent(hair, root)
    parts["hair"] = hair

    # Hair tuft: small dark peak that keeps the head from reading as a
    # plain ball in profile and from behind.
    tuft = blib.add_blob("HairTuft", (0.02, 0.06, 1.82), 0.09, hair_m,
                         subdiv=2, scale=(0.9, 0.9, 1.15), smooth=True)
    reparent(tuft, root)
    parts["hair_tuft"] = tuft

    for side, label in ((-1.0, "L"), (1.0, "R")):
        center = Vector((side * 0.10, -0.23, 1.52))
        eye = blib.add_blob("Eye" + label, tuple(center), 0.038, eye_m,
                            subdiv=2, scale=(1.0, 0.7, 1.3), smooth=True)
        reparent(eye, root)
        parts["eye_" + label] = eye

    return parts


def pose(parts, clip, index, count):
    """Apply one sampled pose. Pure function of (clip, index, count)."""
    root = parts["root"]
    root.location = Vector((0.0, 0.0, 0.0))
    root.rotation_euler = Euler((0.0, 0.0, 0.0))
    root.scale = Vector((1.0, 1.0, 1.0))
    for name in LIMB_PARTS:
        parts[name].rotation_euler = Euler((0.0, 0.0, 0.0))

    if clip == "idle":
        phase = 2.0 * math.pi * index / count
        breath = math.sin(phase)
        root.scale = Vector((1.0 + 0.008 * breath, 1.0 + 0.008 * breath,
                             1.0 - 0.012 * breath))
        root.location.z = 0.006 * breath
        for label in ("L", "R"):
            parts["arm_" + label].rotation_euler.x = 0.05 * breath
            parts["hand_" + label].rotation_euler.x = 0.05 * breath
    elif clip == "walk":
        phase = 2.0 * math.pi * index / count
        root.location.z = 0.025 * abs(math.sin(phase))
        root.rotation_euler.x = 0.04 * math.sin(phase * 2.0)
        # Opposite leg/arm pairs swing together (L leg with R arm).
        swing = {"L": math.sin(phase), "R": -math.sin(phase)}
        for label in ("L", "R"):
            parts["leg_" + label].rotation_euler.x = 0.5 * swing[label]
            parts["boot_" + label].rotation_euler.x = 0.5 * swing[label]
            parts["arm_" + label].rotation_euler.x = -0.42 * swing[label]
            parts["hand_" + label].rotation_euler.x = -0.42 * swing[label]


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

    world = bpy.data.worlds.new("Player2DWorld")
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
    parts = build_player_2d()
    pose(parts, "idle", 0, CLIPS["idle"])
    blib.save_blend(os.path.join(HERE, "player_2d.blend"))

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
    print("PLAYER_2D_DONE frames=%d" % rendered)


if __name__ == "__main__":
    main()
