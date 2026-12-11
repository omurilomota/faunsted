"""Shared modelling helpers for the FAUNSTEAD Blender pipeline.

Everything is built with bmesh so the pipeline runs headless and reproducibly:
no manual editing, no operator-context surprises, and every asset can be
regenerated from source.
"""
import bpy
import bmesh
import math
import random
from mathutils import Vector, Euler


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_material(name, color, roughness=0.85, metallic=0.0,
                  emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if emission is not None:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def make_leaf_material(name, image, tint=(1.0, 1.0, 1.0)):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = 0.75
    bsdf.inputs["Metallic"].default_value = 0.0
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
    bsdf.inputs["Base Color"].default_value = (*tint, 1.0)
    # Alpha clip: the glTF exporter turns this into alphaMode MASK.
    if hasattr(mat, "blend_method"):
        mat.blend_method = "CLIP"
    if hasattr(mat, "surface_render_method"):
        mat.surface_render_method = "DITHERED"
    mat.use_backface_culling = False
    return mat


def obj_from_bm(bm, name, material, smooth=False):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    if material is not None:
        obj.data.materials.append(material)
    if smooth:
        for poly in mesh.polygons:
            poly.use_smooth = True
    return obj


def add_box(name, center, size, material, rot=(0.0, 0.0, 0.0), bevel=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    if bevel > 0.0:
        bmesh.ops.bevel(bm, geom=list(bm.verts) + list(bm.edges),
                        offset=bevel, segments=2, affect="EDGES")
    bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Euler(rot).to_matrix(), verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector(center), verts=bm.verts)
    return obj_from_bm(bm, name, material)


def add_tube(name, points, radii, material, sides=9, smooth=True, cap=True):
    """A tapered tube through a polyline: trunks, branches, limbs, handles."""
    bm = bmesh.new()
    rings = []
    count = len(points)
    for i, point in enumerate(points):
        if i == 0:
            direction = (points[1] - points[0]).normalized()
        elif i == count - 1:
            direction = (points[-1] - points[-2]).normalized()
        else:
            direction = (points[i + 1] - points[i - 1]).normalized()
        up = Vector((0, 0, 1))
        if abs(direction.dot(up)) > 0.94:
            up = Vector((1, 0, 0))
        side = direction.cross(up).normalized()
        other = direction.cross(side).normalized()
        ring = []
        for s in range(sides):
            angle = 2.0 * math.pi * s / sides
            offset = side * math.cos(angle) * radii[i] + other * math.sin(angle) * radii[i]
            ring.append(bm.verts.new(point + offset))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for s in range(sides):
            a = rings[i][s]
            b = rings[i][(s + 1) % sides]
            c = rings[i + 1][s]
            d = rings[i + 1][(s + 1) % sides]
            bm.faces.new((a, b, d, c))
    if cap:
        bm.faces.new(tuple(reversed(rings[0])))
        bm.faces.new(tuple(rings[-1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(bm, name, material, smooth)


def add_blob(name, center, radius, material, subdiv=2, scale=(1, 1, 1),
             noise=0.0, seed=0, smooth=True):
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
    return obj_from_bm(bm, name, material, smooth)


def add_leaf_card(name, center, normal, size, material, roll=0.0):
    """A single textured leaf card, oriented along a surface normal."""
    n = Vector(normal).normalized()
    side = n.cross(Vector((0, 0, 1)))
    if side.length < 0.01:
        side = Vector((1, 0, 0))
    side.normalize()
    up = side.cross(n).normalized()
    if roll != 0.0:
        cos_r = math.cos(roll)
        sin_r = math.sin(roll)
        side, up = side * cos_r + up * sin_r, up * cos_r - side * sin_r
    c = Vector(center)
    corners = [
        c - side * size - up * size,
        c + side * size - up * size,
        c + side * size + up * size,
        c - side * size + up * size,
    ]
    return add_quad(name, corners, material)


def add_quad(name, corners, material, uv=True):
    bm = bmesh.new()
    verts = [bm.verts.new(Vector(c)) for c in corners]
    face = bm.faces.new(verts)
    bmesh.ops.recalc_face_normals(bm, faces=[face])
    if uv:
        layer = bm.loops.layers.uv.new("UVMap")
        coords = [(0, 0), (1, 0), (1, 1), (0, 1)]
        for loop, coord in zip(face.loops, coords):
            loop[layer].uv = coord
    return obj_from_bm(bm, name, material)


def join(objects, name):
    """Join meshes into one object, preserving materials."""
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = name
    return joined


def uv_unwrap(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    try:
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
    except Exception as exc:
        print("UV unwrap fallback:", exc)
    bpy.ops.object.mode_set(mode="OBJECT")


def export_glb(path):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
        export_image_format="AUTO",
    )
    print("EXPORTED", path)


def save_blend(path):
    bpy.ops.wm.save_as_mainfile(filepath=path)
    print("SAVED", path)


def render_preview(path, size=640, location=(6.0, -8.0, 5.0), look_at=(0, 0, 1.6)):
    """Cycles CPU preview: reliable headless, good enough to judge silhouette."""
    import os
    if os.environ.get("SKIP_PREVIEW") == "1":
        return
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 24
    scene.render.resolution_x = size
    scene.render.resolution_y = size
    scene.render.film_transparent = False
    scene.world = bpy.data.worlds.new("PreviewWorld")
    scene.world.use_nodes = True
    bg = scene.world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.05, 0.06, 0.07, 1.0)
    bg.inputs[1].default_value = 1.0

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = Vector(location)
    direction = Vector(look_at) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam_data.lens = 50

    key = bpy.data.lights.new("Key", type="AREA")
    key.energy = 420
    key.size = 5
    key_obj = bpy.data.objects.new("Key", key)
    scene.collection.objects.link(key_obj)
    key_obj.location = (5, -6, 8)
    key_obj.rotation_euler = (math.radians(40), 0, math.radians(35))

    fill = bpy.data.lights.new("Fill", type="AREA")
    fill.energy = 120
    fill.size = 6
    fill_obj = bpy.data.objects.new("Fill", fill)
    scene.collection.objects.link(fill_obj)
    fill_obj.location = (-6, -3, 4)
    fill_obj.rotation_euler = (math.radians(70), 0, math.radians(-50))

    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("PREVIEW", path)
