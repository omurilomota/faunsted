"""Farfalho anchor 3D (DEC-012): authored low-poly creature with a real rig.

Replaces the single joined blob from build_character.py. The model is built
as separate parts parented to bones, skinned to an armature, and animated
with 4 skeletal clips (idle, walk, interact, tired) exported as glTF
actions. Flat shading (no smooth polys) and the closed 3D-slice palette
(scripts/art/palette.gd) are the look; nothing here smooths the silhouette.

Run: blender --background --factory-startup --python build_farfalho_3d_anchor.py
Outputs: farfalho_anchor.blend (source), ../../assets/models/creatures/
farfalho_anchor.glb, preview_farfalho_anchor.png.

Orientation: Blender -Y is the creature's front. The glTF exporter flips to
Godot's -Z forward, matching the old farfalho.glb (same blib.export path
with animations enabled). The creature is ~0.9 m tall before the 0.78
runtime scale applied by farfalho.gd, like the old model.
"""
import bpy
import bmesh
import math
import os
import random
import sys
from mathutils import Matrix, Vector, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

OUT_CREATURES = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "creatures"))
os.makedirs(OUT_CREATURES, exist_ok=True)

# Closed palette -- 3D slice colors (palette.gd). Linear values for Blender.
# FOLIAGE #527443, FOLIAGE_LIGHT #62854d, FOLIAGE_DARK #3c5a31, PINE #31503a,
# CLOTH_CREAM belly #e2d6bd (warmed), AMBER #ffb45a core, BERRY #c9553f accent.
MOSS = (0.322, 0.455, 0.263, 1.0)
MOSS_LIGHT = (0.384, 0.522, 0.302, 1.0)
MOSS_DARK = (0.216, 0.353, 0.180, 1.0)
BELLY = (0.820, 0.770, 0.620, 1.0)
LEAF = (0.165, 0.282, 0.188, 1.0)
EYE = (0.020, 0.035, 0.030, 1.0)
GLINT = (1.0, 0.920, 0.700, 1.0)
CORE = (1.0, 0.700, 0.320, 1.0)
FOOT = (0.290, 0.227, 0.153, 1.0)
CHEEK = (0.796, 0.333, 0.247, 1.0)


def srgb(hexstr):
    """#rrggbb -> linear tuple (Principled Base Color expects linear)."""
    h = hexstr.lstrip('#')
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [pow(v, 2.2) for v in vals]
    return (lin[0], lin[1], lin[2], 1.0)


def mat(name, hexcolor, roughness=0.85, emission_hex=None, emission_strength=0.0):
    return blib.make_material(name, srgb(hexcolor)[:3], roughness=roughness,
                              emission=srgb(emission_hex)[:3] if emission_hex else None,
                              emission_strength=emission_strength)


def add_icosphere(name, center, radius, material, scale=(1, 1, 1), subdiv=1,
                  noise=0.0, seed=0):
    """Flat-shaded icosphere (subdiv 1 = authored low-poly look)."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=radius)
    rnd = random.Random(seed)
    for vert in bm.verts:
        if noise > 0.0:
            vert.co += vert.co.normalized() * rnd.uniform(-noise, noise) * radius
        vert.co.x *= scale[0]
        vert.co.y *= scale[1]
        vert.co.z *= scale[2]
    bmesh.ops.translate(bm, vec=Vector(center), verts=bm.verts)
    return blib.obj_from_bm(bm, name, material, smooth=False)


def bake_world(obj):
    """Bake the object's world transform into its mesh verts (object at
    origin, no parent). Needed so bone-less skinned meshes keep their pose
    through the glTF round-trip (export_apply must not double-transform)."""
    mw = obj.matrix_world.copy()
    bpy.context.view_layer.update()
    mesh = obj.data
    for v in mesh.vertices:
        v.co = mw @ v.co
    obj.matrix_world = Matrix.Identity(4)
    bpy.context.view_layer.update()
    return obj


def finish_part(obj, part_name, bone_name, armature):
    """Weight a part fully to a bone. The mesh stays in world space (bind
    pose): NO bone parenting (bone-parented meshes export without skin) and
    NO object-scale tricks -- the armature modifier does the posing."""
    obj.name = part_name
    bake_world(obj)
    if obj.vertex_groups.get(bone_name) is None:
        obj.vertex_groups.new(name=bone_name)
    vg = obj.vertex_groups[bone_name]
    vg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')
    mod = obj.modifiers.new(name="Armature", type='ARMATURE')
    mod.object = armature
    return obj




def set_pose_bone(arm, bone_name, loc=None, rot_euler=None):
    pb = arm.data.bones  # not used; placeholder to keep linters quiet
    pose = arm.pose.bones[bone_name]
    if loc is not None:
        pose.location = loc
    if rot_euler is not None:
        pose.rotation_mode = 'XYZ'
        pose.rotation_euler = Euler(rot_euler)
    return pose


def key_bone(arm, bone_name, frame, loc=None, rot_euler=None):
    pose = arm.pose.bones[bone_name]
    if loc is not None:
        pose.location = loc
        pose.keyframe_insert(data_path="location", frame=frame)
    if rot_euler is not None:
        pose.rotation_mode = 'XYZ'
        pose.rotation_euler = Euler(rot_euler)
        pose.keyframe_insert(data_path="rotation_euler", frame=frame)


def build():
    blib.reset_scene()
    rnd = random.Random(5)

    moss = mat("FarfalhoMoss", "#527443", 0.85)
    moss_light = mat("FarfalhoMossLight", "#62854d", 0.85)
    moss_dark = mat("FarfalhoMossDark", "#3c5a31", 0.9)
    belly_m = mat("FarfalhoBelly", "#e2d6bd", 0.8)
    leaf_m = mat("FarfalhoLeaf", "#31503a", 0.8)
    eye_m = mat("FarfalhoEye", "#0a1f14", 0.25)
    glint_m = mat("FarfalhoGlint", "#ffedb3", 0.1, emission_hex="#ffd98a", emission_strength=2.0)
    core_m = mat("FarfalhoCore", "#ffb45a", 0.4, emission_hex="#ff9a3d", emission_strength=6.0)
    foot_m = mat("FarfalhoFoot", "#4a3a2a", 0.9)
    cheek_m = mat("FarfalhoCheek", "#c9553f", 0.7)

    # ---- Armature: hips -> spine -> head; ear/leg/tail branches ----
    arm_data = bpy.data.armatures.new("FarfalhoRig")
    arm = bpy.data.objects.new("FarfalhoRig", arm_data)
    bpy.context.scene.collection.objects.link(arm)

    head_z = 0.96
    hips = (0.0, 0.0, 0.34)
    chest = (0.0, 0.0, 0.55)
    head_b = (0.0, -0.02, 0.78)

    def edit_bone(name, head, tail, parent=None, roll=0.0):
        eb = arm_data.edit_bones.new(name)
        eb.head = head
        eb.tail = tail
        eb.roll = roll
        if parent:
            eb.parent = arm_data.edit_bones[parent]
        eb.use_connect = False
        return eb

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    edit_bone("hips", hips, chest)
    edit_bone("chest", chest, head_b, parent="hips")
    edit_bone("head", head_b, (0.0, -0.02, head_z), parent="chest")
    for side, tag in ((-1.0, "L"), (1.0, "R")):
        edit_bone("ear_" + tag, (side * 0.10, 0.03, 0.86),
                  (side * 0.30, 0.10, 1.08), parent="head")
        edit_bone("leg_" + tag, (side * 0.15, 0.0, 0.30),
                  (side * 0.17, 0.0, 0.03), parent="hips")
        edit_bone("foot_" + tag, (side * 0.17, -0.02, 0.05),
                  (side * 0.17, -0.16, 0.02), parent="leg_" + tag)
    edit_bone("tail", (0.0, 0.24, 0.40), (0.0, 0.42, 0.52), parent="hips")
    bpy.ops.object.mode_set(mode='OBJECT')

    # ---- Parts (built in world space, then bound to bones) ----
    parts = []

    body = add_icosphere("Body", (0, 0, 0.42), 0.34, moss, scale=(1.0, 0.95, 0.95),
                         subdiv=2, noise=0.012, seed=5)
    parts.append(finish_part(body, "Body", "hips", arm))

    belly = add_icosphere("Belly", (0, -0.17, 0.38), 0.235, belly_m,
                          scale=(0.92, 0.55, 0.88), subdiv=2, noise=0.006, seed=6)
    parts.append(finish_part(belly, "Belly", "hips", arm))

    back = add_icosphere("BackMoss", (0, 0.13, 0.60), 0.21, moss_dark,
                         scale=(1.0, 0.9, 0.38), subdiv=1, noise=0.06, seed=7)
    parts.append(finish_part(back, "BackMoss", "chest", arm))

    crown = add_icosphere("CrownTuft", (0, 0.02, 0.88), 0.13, moss_light,
                          scale=(1.0, 0.85, 0.6), subdiv=1, noise=0.05, seed=8)
    parts.append(finish_part(crown, "CrownTuft", "head", arm))

    for side, tag in ((-1.0, "L"), (1.0, "R")):
        ear = add_icosphere("Ear" + tag, (side * 0.21, 0.06, 0.97), 0.20, leaf_m,
                            scale=(0.42, 0.15, 1.15), subdiv=1, noise=0.02, seed=9)
        ear.rotation_euler = Euler((math.radians(-8), 0, math.radians(side * -18)))
        bpy.context.view_layer.update()
        parts.append(finish_part(ear, "Ear" + tag, "ear_" + tag, arm))

        eye = add_icosphere("Eye" + tag, (side * 0.115, -0.29, 0.47), 0.060, eye_m,
                            scale=(1.0, 0.7, 1.05), subdiv=1)
        parts.append(finish_part(eye, "Eye" + tag, "head", arm))

        glint = add_icosphere("Glint" + tag, (side * 0.128, -0.332, 0.492), 0.017, glint_m,
                              scale=(1.0, 0.7, 1.0), subdiv=1)
        parts.append(finish_part(glint, "Glint" + tag, "head", arm))

        cheek = add_icosphere("Cheek" + tag, (side * 0.17, -0.24, 0.37), 0.055, cheek_m,
                              scale=(1.0, 0.55, 0.8), subdiv=1)
        parts.append(finish_part(cheek, "Cheek" + tag, "head", arm))

        leg = blib.add_tube("Leg" + tag, [Vector((side * 0.15, 0.0, 0.30)),
                                          Vector((side * 0.17, 0.0, 0.04))],
                            [0.062, 0.052], foot_m, sides=6, smooth=False)
        parts.append(finish_part(leg, "Leg" + tag, "leg_" + tag, arm))

        foot = add_icosphere("Foot" + tag, (side * 0.17, -0.07, 0.045), 0.075, foot_m,
                             scale=(0.95, 1.25, 0.55), subdiv=1)
        parts.append(finish_part(foot, "Foot" + tag, "foot_" + tag, arm))

    core = add_icosphere("Core", (0, -0.315, 0.36), 0.078, core_m,
                         scale=(1.0, 0.7, 1.0), subdiv=1)
    parts.append(finish_part(core, "Core", "chest", arm))

    tail = add_icosphere("Tail", (0, 0.33, 0.44), 0.105, moss_dark,
                         scale=(0.8, 1.05, 0.9), subdiv=1, noise=0.04, seed=11)
    parts.append(finish_part(tail, "Tail", "tail", arm))

    # ---- Animation: 4 authorial clips (fake-user actions, exported) ----
    # NOTE (measured fixes, see IMPLEMENTATION_LOG): actions keyed without a
    # fake user vanish on save/load; bone-parented meshes export no skin.
    # Both are avoided here: clips carry use_fake_user and parts are baked
    # world-space with weights only.
    scene = bpy.context.scene
    scene.frame_start = 1
    scene.frame_end = 96
    if arm.animation_data is None:
        arm.animation_data_create()
    ad = arm.animation_data

    DEG = math.radians
    all_bones = ["hips", "chest", "head", "ear_L", "ear_R",
                 "leg_L", "leg_R", "foot_L", "foot_R", "tail"]

    def pose_all(vals):
        for b in all_bones:
            pb = arm.pose.bones[b]
            loc, rot = vals.get(b, ((0, 0, 0), (0, 0, 0)))
            pb.location = loc
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler(rot)

    def make_clip(name, frames):
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        for f, vals in frames:
            pose_all(vals)
            ad.action = act
            for b in all_bones:
                pb = arm.pose.bones[b]
                pb.keyframe_insert(data_path="location", frame=f)
                pb.keyframe_insert(data_path="rotation_euler", frame=f)
        act.use_frame_range = True
        act.frame_range = (frames[0][0], frames[-1][0])
        return act

    def V(loc=(0, 0, 0), rot=(0, 0, 0)):
        return (loc, rot)

    idle = []
    for f in (1, 12, 24, 36, 48):
        t = (f - 1) / 48.0 * 2 * math.pi
        idle.append((f, {
            "chest": V(rot=(DEG(1.5) * math.sin(t), 0, 0)),
            "head": V(rot=(0, DEG(4) * math.sin(t * 0.5), DEG(2) * math.sin(t))),
            "ear_L": V(rot=(0, 0, DEG(3) * math.sin(t + 0.6))),
            "ear_R": V(rot=(0, 0, DEG(-3) * math.sin(t + 0.6))),
            "tail": V(rot=(DEG(4) * math.sin(t * 2), 0, 0)),
            "hips": V(loc=(0, 0, 0.008 * math.sin(t * 2))),
        }))
    make_clip("idle", idle)

    walk = []
    for f in (1, 6, 12, 18, 24):
        ph = (f - 1) / 24.0 * 2 * math.pi
        sw = math.sin(ph)
        walk.append((f, {
            "leg_L": V(rot=(DEG(26) * sw, 0, 0)),
            "leg_R": V(rot=(DEG(-26) * sw, 0, 0)),
            "foot_L": V(rot=(DEG(10) * math.sin(ph - 0.5), 0, 0)),
            "foot_R": V(rot=(DEG(10) * math.sin(ph + math.pi - 0.5), 0, 0)),
            "hips": V(loc=(0, 0, 0.025 * abs(math.sin(ph))), rot=(0, 0, DEG(3) * sw)),
            "chest": V(rot=(DEG(3), 0, DEG(-3) * sw)),
            "head": V(rot=(DEG(-2), 0, DEG(2) * sw)),
            "ear_L": V(rot=(DEG(6) * abs(math.sin(ph)), 0, DEG(3))),
            "ear_R": V(rot=(DEG(6) * abs(math.sin(ph + math.pi)), 0, DEG(-3))),
            "tail": V(rot=(0, DEG(8) * math.sin(ph), 0)),
        }))
    make_clip("walk", walk)

    interact = []
    for f, hop, nod, perk in ((1, 0.0, 0, 0), (8, 0.10, -8, 10), (16, 0.0, 6, 4),
                              (24, 0.08, -6, 8), (36, 0.0, 0, 0)):
        interact.append((f, {
            "hips": V(loc=(0, 0, hop)),
            "head": V(rot=(DEG(nod), 0, 0)),
            "ear_L": V(rot=(0, 0, DEG(perk))),
            "ear_R": V(rot=(0, 0, DEG(-perk))),
            "tail": V(rot=(DEG(-12) * (hop * 10), 0, 0)),
        }))
    make_clip("interact", interact)

    tired = []
    for f in (1, 24, 48, 72):
        t = (f - 1) / 72.0 * 2 * math.pi
        tired.append((f, {
            "head": V(rot=(DEG(14), 0, DEG(3) * math.sin(t))),
            "ear_L": V(rot=(DEG(10), 0, DEG(16))),
            "ear_R": V(rot=(DEG(10), 0, DEG(-16))),
            "chest": V(rot=(DEG(6) + DEG(1.5) * math.sin(t * 2), 0, 0)),
            "hips": V(loc=(0, 0, -0.02 + 0.005 * math.sin(t * 2))),
            "tail": V(rot=(DEG(10), 0, 0)),
        }))
    make_clip("tired", tired)

    pose_all({})
    ad.action = None

    blib.save_blend(os.path.join(HERE, "farfalho_anchor.blend"))

    # ---- Export with animations (ACTIONS mode, one clip per action) ----
    bpy.ops.object.select_all(action="SELECT")
    out_path = os.path.join(OUT_CREATURES, "farfalho_anchor.glb")
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
        export_image_format="AUTO",
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_nla_strips=False,
        export_skins=True,
        export_def_bones=False,
    )
    print("EXPORTED", out_path)

    # ---- Preview at rest pose (bind pose, frame 1) ----
    scene.frame_set(1)
    blib.render_preview(os.path.join(HERE, "preview_farfalho_anchor.png"),
                        size=640, location=(1.7, -2.1, 1.15), look_at=(0, 0, 0.45))
    print("FARFALHO_ANCHOR_DONE")


if __name__ == "__main__":
    build()
