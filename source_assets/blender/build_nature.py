"""Nature assets: temperate tree, boulder, fern and berry bush.

Run: blender --background --factory-startup --python build_nature.py
"""
import bpy
import bmesh
import math
import os
import random
import sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import blib

OUT_MODELS = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "models", "nature"))
OUT_TEXTURES = os.path.abspath(os.path.join(HERE, "..", "..", "assets", "textures", "nature"))
OUT_BLEND = HERE
os.makedirs(OUT_MODELS, exist_ok=True)
os.makedirs(OUT_TEXTURES, exist_ok=True)


def leaf_texture():
    """A painted leaf: pointed blade, midrib, soft edge."""
    import numpy as np
    size = 256
    img = bpy.data.images.new("leaf_atlas", width=size, height=size, alpha=True)
    pixels = np.zeros((size, size, 4), dtype=np.float32)
    for y in range(size):
        v = y / (size - 1)
        for x in range(size):
            u = x / (size - 1)
            half = 0.46 * math.sin(math.pi * min(1.0, max(0.0, v))) ** 0.65
            dx = abs(u - 0.5)
            if dx >= half:
                continue
            edge = 1.0 - (dx / max(half, 1e-4))
            vein = 1.0 - min(1.0, dx / 0.03)
            base = (0.16, 0.28, 0.11)
            light = (0.30, 0.45, 0.20)
            shade = 0.55 + 0.45 * edge
            color = [base[i] * shade + light[i] * (1.0 - shade) for i in range(3)]
            color = [color[i] + vein * 0.09 for i in range(3)]
            pixels[y, x] = (color[0], color[1], color[2], 1.0)
    img.pixels = pixels.ravel().tolist()
    path = os.path.join(OUT_TEXTURES, "leaf_atlas.png")
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    print("TEXTURE", path)
    return img


def frond_texture():
    """A fern frond: central rachis with paired leaflets, alpha cutout."""
    import numpy as np
    size = 256
    img = bpy.data.images.new("fern_frond", width=size, height=size, alpha=True)
    pixels = np.zeros((size, size, 4), dtype=np.float32)
    for y in range(size):
        v = y / (size - 1)
        for x in range(size):
            u = x / (size - 1)
            dx = abs(u - 0.5)
            alpha = 0.0
            if dx < 0.018:
                alpha = 1.0
            for k in range(13):
                vk = 0.06 + k * 0.072
                for side in (-1.0, 1.0):
                    lx = (u - 0.5) * side
                    if lx <= 0.0:
                        continue
                    ly = v - vk - lx * 0.55
                    if (lx / 0.24) ** 2 + (ly / 0.032) ** 2 < 1.0:
                        alpha = 1.0
            if alpha <= 0.0:
                continue
            shade = 0.55 + 0.45 * (1.0 - dx * 2.0)
            pixels[y, x] = (0.12 * shade + 0.06, 0.24 * shade + 0.08, 0.09 * shade + 0.03, 1.0)
    img.pixels = pixels.ravel().tolist()
    path = os.path.join(OUT_TEXTURES, "fern_frond.png")
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    print("TEXTURE", path)
    return img


def build_tree(seed=7):
    blib.reset_scene()
    rnd = random.Random(seed)
    image = leaf_texture()
    bark = blib.make_material("Bark", (0.13, 0.09, 0.06), roughness=0.95)
    bark_light = blib.make_material("BarkLight", (0.19, 0.14, 0.09), roughness=0.95)
    leaf_dark = blib.make_material("LeafDark", (0.09, 0.18, 0.07), roughness=0.9)
    leaf_mid = blib.make_material("LeafMid", (0.14, 0.25, 0.10), roughness=0.9)
    leaf_light = blib.make_material("LeafLight", (0.20, 0.33, 0.14), roughness=0.9)
    leaf_card = blib.make_leaf_material("TreeLeafCard", image)

    parts = []
    trunk_points = [
        Vector((0.0, 0.0, 0.0)),
        Vector((0.06, 0.02, 1.0)),
        Vector((0.14, 0.05, 2.0)),
        Vector((0.10, 0.10, 3.0)),
        Vector((0.02, 0.14, 3.8)),
        Vector((-0.04, 0.16, 4.4)),
    ]
    trunk_radii = [0.36, 0.27, 0.21, 0.16, 0.12, 0.09]
    parts.append(blib.add_tube("Trunk", trunk_points, trunk_radii, bark, sides=10))

    for i in range(4):
        angle = i * math.pi * 0.5 + rnd.uniform(-0.3, 0.3)
        start = Vector((math.cos(angle) * 0.22, math.sin(angle) * 0.22, 0.05))
        end = Vector((math.cos(angle) * 0.75, math.sin(angle) * 0.75, -0.12))
        parts.append(blib.add_tube("Root%d" % i, [start, end], [0.16, 0.05], bark, sides=6))

    branch_specs = [
        (1.9, 1.0, 0.6, 0.2),
        (2.4, 1.7, 0.9, 1.9),
        (2.9, 2.4, 0.8, 3.6),
        (3.3, 2.8, 0.6, 5.1),
        (3.7, 3.1, 0.4, 2.7),
        (2.1, 1.9, 0.5, 4.4),
    ]
    for i, (height, reach, rise, angle) in enumerate(branch_specs):
        start = Vector((math.cos(angle) * 0.12, math.sin(angle) * 0.12, height))
        end = Vector((math.cos(angle) * reach, math.sin(angle) * reach, height + rise))
        mid = (start + end) * 0.5 + Vector((0, 0, 0.14))
        parts.append(blib.add_tube("Branch%d" % i, [start, mid, end],
                                   [0.10, 0.07, 0.03], bark_light, sides=6))

    # Canopy: many small clusters, not a few balloons.
    clusters = []
    for i in range(20):
        angle = rnd.uniform(0, math.tau)
        radius = rnd.uniform(0.0, 2.4)
        z = rnd.uniform(4.0, 6.3) - radius * 0.12
        size = rnd.uniform(0.55, 1.1)
        material = [leaf_dark, leaf_mid, leaf_light][i % 3]
        clusters.append((math.cos(angle) * radius, math.sin(angle) * radius, z, size, material))
    for i, (x, y, z, radius, material) in enumerate(clusters):
        parts.append(blib.add_blob("Canopy%d" % i, (x, y, z), radius, material,
                                   subdiv=1, scale=(1.05, 1.0, 0.8),
                                   noise=0.3, seed=seed * 31 + i))

    # Leaf cards on the canopy surface break the silhouette into foliage.
    for i, (x, y, z, radius, _material) in enumerate(clusters):
        for k in range(8):
            theta = rnd.uniform(0, math.tau)
            phi = rnd.uniform(-0.6, 1.0)
            normal = Vector((math.cos(theta) * math.cos(phi),
                             math.sin(theta) * math.cos(phi),
                             math.sin(phi))).normalized()
            center = Vector((x, y, z)) + normal * radius * 1.04
            parts.append(blib.add_leaf_card("Leaf%d_%d" % (i, k), center, normal,
                                            rnd.uniform(0.18, 0.32), leaf_card,
                                            roll=rnd.uniform(0, math.tau)))

    tree = blib.join(parts, "Tree_Temperate")
    blib.uv_unwrap(tree)
    blib.save_blend(os.path.join(OUT_BLEND, "tree_temperate.blend"))
    blib.export_glb(os.path.join(OUT_MODELS, "tree_temperate.glb"))
    blib.render_preview(os.path.join(OUT_BLEND, "preview_tree.png"),
                        location=(8.0, -10.0, 6.0), look_at=(0, 0, 3.4))


def build_rock(seed=3, name="Rock_Boulder", radius=0.85, scale=(1.25, 1.0, 0.72)):
    blib.reset_scene()
    stone = blib.make_material("Stone", (0.26, 0.25, 0.22), roughness=0.95)
    stone_dark = blib.make_material("StoneDark", (0.16, 0.16, 0.14), roughness=0.95)
    moss = blib.make_material("Moss", (0.10, 0.15, 0.07), roughness=0.95)

    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=radius)
    rnd = random.Random(seed)
    for vert in bm.verts:
        vert.co += vert.co.normalized() * rnd.uniform(-0.22, 0.22) * radius
        vert.co.x *= scale[0]
        vert.co.y *= scale[1]
        vert.co.z *= scale[2]
        vert.co.z = max(vert.co.z, -radius * 0.3)
    bmesh.ops.translate(bm, vec=Vector((0, 0, radius * scale[2] * 0.55)), verts=bm.verts)
    rock = blib.obj_from_bm(bm, name, stone, smooth=False)
    # Moss grows on the upward faces only: no floating green lid.
    rock.data.materials.append(moss)
    for poly in rock.data.polygons:
        if poly.normal.z > 0.66 and poly.center.z > radius * 0.66:
            poly.material_index = 1
    # A smaller boulder leaning against the main one.
    chunk = blib.add_blob("RockChunk", (radius * 0.95, radius * 0.35, radius * 0.18),
                          radius * 0.42, stone_dark, subdiv=2,
                          scale=(1.0, 0.9, 0.7), noise=0.22, seed=seed + 5, smooth=False)
    rock = blib.join([rock, chunk], name)
    blib.uv_unwrap(rock)
    blib.save_blend(os.path.join(OUT_BLEND, "rock_boulder.blend"))
    blib.export_glb(os.path.join(OUT_MODELS, "rock_boulder.glb"))
    blib.render_preview(os.path.join(OUT_BLEND, "preview_rock.png"),
                        location=(3.0, -3.5, 2.2), look_at=(0, 0, 0.5))


def build_fern(seed=11):
    blib.reset_scene()
    image = frond_texture()
    leaf_mat = blib.make_leaf_material("FernLeaf", image)
    stem_mat = blib.make_material("FernStem", (0.12, 0.19, 0.08), roughness=0.9)
    rnd = random.Random(seed)
    parts = []
    for i in range(12):
        angle = (i / 12.0) * math.tau + rnd.uniform(-0.15, 0.15)
        length = rnd.uniform(0.6, 1.0)
        rise = rnd.uniform(0.45, 0.75)
        segments = 6
        points = []
        for s in range(segments + 1):
            t = s / segments
            r = length * t
            z = rise * math.sin(t * math.pi * 0.62) - 0.12 * t * t
            points.append(Vector((math.cos(angle) * r, math.sin(angle) * r, z)))
        parts.append(blib.add_tube("Stem%d" % i, points,
                                   [0.016 * (1.0 - 0.75 * s / segments) for s in range(segments + 1)],
                                   stem_mat, sides=4))
        # One continuous blade per frond, UV mapped along its length so the
        # frond texture reads as a single leaf rather than stacked stamps.
        for s in range(segments):
            t0 = s / segments
            t1 = (s + 1) / segments
            p0 = points[s]
            p1 = points[s + 1]
            width0 = 0.20 * math.sin(math.pi * min(1.0, t0 * 1.05)) + 0.015
            width1 = 0.20 * math.sin(math.pi * min(1.0, t1 * 1.05)) + 0.015
            side = Vector((-math.sin(angle), math.cos(angle), 0))
            corners = [
                p0 - side * width0,
                p0 + side * width0,
                p1 + side * width1,
                p1 - side * width1,
            ]
            blade = blib.add_quad("Blade%d_%d" % (i, s), corners, leaf_mat)
            mesh = blade.data
            uv_layer = mesh.uv_layers.active.data
            coords = [(0.0, t0), (1.0, t0), (1.0, t1), (0.0, t1)]
            for loop_index, coord in enumerate(coords):
                uv_layer[loop_index].uv = coord
            parts.append(blade)
    fern = blib.join(parts, "Fern")
    blib.save_blend(os.path.join(OUT_BLEND, "fern.blend"))
    blib.export_glb(os.path.join(OUT_MODELS, "fern.glb"))
    blib.render_preview(os.path.join(OUT_BLEND, "preview_fern.png"),
                        location=(2.2, -2.6, 1.6), look_at=(0, 0, 0.35))


def build_bush(seed=19):
    blib.reset_scene()
    image = leaf_texture()
    leaf_mat = blib.make_leaf_material("BushLeaf", image)
    berry_mat = blib.make_material("Berry", (0.50, 0.10, 0.08), roughness=0.45)
    stem_mat = blib.make_material("BushStem", (0.14, 0.11, 0.07), roughness=0.95)
    rnd = random.Random(seed)
    parts = []
    for i in range(5):
        angle = (i / 5.0) * math.tau + rnd.uniform(-0.2, 0.2)
        start = Vector((0, 0, 0.05))
        end = Vector((math.cos(angle) * 0.35, math.sin(angle) * 0.35, rnd.uniform(0.45, 0.7)))
        parts.append(blib.add_tube("Stem%d" % i, [start, (start + end) * 0.5, end],
                                   [0.035, 0.025, 0.012], stem_mat, sides=5))
    for i in range(64):
        theta = rnd.uniform(0, math.tau)
        phi = rnd.uniform(-0.5, 1.1)
        radius = rnd.uniform(0.25, 0.62)
        center = Vector((math.cos(theta) * math.cos(phi) * radius,
                         math.sin(theta) * math.cos(phi) * radius,
                         0.42 + math.sin(phi) * radius * 0.75))
        normal = Vector((math.cos(theta) * math.cos(phi),
                         math.sin(theta) * math.cos(phi),
                         math.sin(phi) + 0.35)).normalized()
        parts.append(blib.add_leaf_card("Leaf%d" % i, center, normal,
                                        rnd.uniform(0.14, 0.24), leaf_mat,
                                        roll=rnd.uniform(0, math.tau)))
    for i in range(9):
        angle = rnd.uniform(0, math.tau)
        radius = rnd.uniform(0.2, 0.5)
        parts.append(blib.add_blob("Berry%d" % i,
                                   (math.cos(angle) * radius, math.sin(angle) * radius,
                                    rnd.uniform(0.3, 0.65)),
                                   0.055, berry_mat, subdiv=2, smooth=True))
    bush = blib.join(parts, "Bush")
    blib.save_blend(os.path.join(OUT_BLEND, "bush.blend"))
    blib.export_glb(os.path.join(OUT_MODELS, "bush.glb"))
    blib.render_preview(os.path.join(OUT_BLEND, "preview_bush.png"),
                        location=(2.4, -2.8, 1.7), look_at=(0, 0, 0.45))


if __name__ == "__main__":
    build_tree()
    build_rock()
    build_fern()
    build_bush()
    print("NATURE_DONE")
