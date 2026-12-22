"""Reimport staged GLBs, report dimensions and render front, side and oblique proofs.

Run with Blender --background --factory-startup --python-exit-code 1
--python tools/blender/preview_district_assets.py -- STAGING_DIRECTORY PREVIEW_DIRECTORY.
"""
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

STAGING, PREVIEW = (Path(arg).resolve() for arg in sys.argv[sys.argv.index("--") + 1:])
PREVIEW.mkdir(parents=True, exist_ok=True)


def bounds(meshes):
    points = [item.matrix_world @ Vector(corner) for item in meshes for corner in item.bound_box]
    assert points and all(math.isfinite(c) for point in points for c in point)
    low = Vector([min(point[i] for point in points) for i in range(3)])
    high = Vector([max(point[i] for point in points) for i in range(3)])
    return low, high


def label(text, at, size):
    curve = bpy.data.curves.new(text, "FONT")
    curve.body, curve.size, curve.align_x = text, size, "CENTER"
    obj = bpy.data.objects.new(text, curve)
    bpy.context.collection.objects.link(obj)
    obj.location = at
    obj.rotation_euler.x = math.pi / 2
    curve.materials.append(ink)


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
ink = bpy.data.materials.new("Preview ink")
ink.diffuse_color = (.03,.045,.07,1)
records = {}
roots = []
rail_parts = {}
files = sorted(STAGING.glob("*.glb"))
assert files, STAGING
columns = 4
row_count = math.ceil(len(files)/columns)
for i, path in enumerate(files):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    added = set(bpy.data.objects) - before
    bpy.context.view_layer.update()
    parts = [obj for obj in added if obj.type == "MESH"]
    for part in parts:
        assert all(math.isfinite(c) for vertex in part.data.vertices for c in vertex.normal)
    if path.stem.startswith("river_rail_"):
        rail_parts[path.stem] = [(obj.data, obj.matrix_world.copy()) for obj in parts]
    low, high = bounds(parts)
    size = high - low
    records[path.stem] = [round(x, 4) for x in (size.x, size.z, size.y)]
    if path.stem == "village_powerpole":
        shaft = [obj for obj in parts if obj.name.startswith("Shaft_")]
        start, end = bounds(shaft)
        assert 4.95 <= end.z - start.z <= 5.0 and max(end.x-start.x,end.y-start.y) <= .26
    if path.stem in {"school_portico","estate_gate","estate_pavilion","estate_tower_base","estate_villa"}:
        start, end = bounds([obj for obj in parts if obj.name.startswith("Columns_")])
        assert 2.6 <= end.z - start.z <= 5.1, path
    assert size.z > .02, path
    pivot = bpy.data.objects.new(path.stem, None)
    bpy.context.collection.objects.link(pivot)
    center = (high + low) * .5
    for item in added:
        if item.parent not in added:
            world = item.matrix_world.copy()
            item.parent = pivot
            item.matrix_basis = Matrix.Translation(-center) @ world
    x, z = (i % columns - 1.5)*3.7, ((row_count-1)*.5-i//columns)*2.9
    scale = 2.30 / max(size)
    pivot.location, pivot.scale = (x,0,z+.15), (scale,)*3
    roots.append(pivot)
    label(path.stem, (x,-1.8,z-1.12),.18)
    label(f"{size.x:.2f} x {size.z:.2f} x {size.y:.2f} m", (x,-1.8,z-1.35),.135)

scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 10
scene.cycles.use_denoising = True
scene.world.use_nodes = True
scene.world.node_tree.nodes.get("Background").inputs["Color"].default_value = (.45,.48,.54,1)
scene.world.node_tree.nodes.get("Background").inputs["Strength"].default_value = .63
ink.use_nodes = True
ink.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = (.022,.028,.04,1)
light_data = bpy.data.lights.new("Broad review light", "AREA")
light_data.energy = 2900
light_data.shape, light_data.size = "DISK", 10
light = bpy.data.objects.new("Broad review light", light_data)
bpy.context.collection.objects.link(light)
light.location = (-3,-9,7)
light.rotation_euler = (-light.location).to_track_quat("-Z","Y").to_euler()
scene.render.resolution_x = 1680
scene.render.resolution_y = int(1680 * row_count * 2.9 / (columns*3.7))
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
camera_data = bpy.data.cameras.new("Review camera")
camera_data.type = "ORTHO"
camera_data.ortho_scale = columns*3.7 + .2
camera = bpy.data.objects.new("Review camera", camera_data)
bpy.context.collection.objects.link(camera)
camera.location, camera.rotation_euler.x = (0,-26,0), math.pi/2
scene.camera = camera
for name, yaw, tilt in [("front",0,0),("side",90,0),("oblique",30,20)]:
    for root in roots:
        root.rotation_euler = (math.radians(tilt),0,math.radians(yaw))
    scene.render.filepath = str(PREVIEW / (name + ".png"))
    bpy.ops.render.render(write_still=True)
if len(rail_parts) == 4:
    for item in bpy.data.objects:
        if item.type == "MESH" or item.type == "FONT":
            item.hide_render = True
    for asset, parts in rail_parts.items():
        centers = (-2.0,0,2.0) if asset.endswith("_post") else (-1.0,1.0)
        for x in centers:
            for mesh, placement in parts:
                part = bpy.data.objects.new(asset, mesh)
                bpy.context.collection.objects.link(part)
                part.matrix_world = Matrix.Translation(Vector((x,0,0))) @ placement
    camera.location = (3.2,-7.2,2.0)
    view = Vector((0,0,.51)) - camera.location
    camera.rotation_euler = view.to_track_quat("-Z","Y").to_euler()
    camera_data.ortho_scale = 5.4
    scene.render.resolution_x, scene.render.resolution_y = 1200, 650
    scene.render.filepath = str(PREVIEW / "railing-assembled.png")
    bpy.ops.render.render(write_still=True)
(PREVIEW / "dimensions.json").write_text(json.dumps(records,indent=2) + "\n")
