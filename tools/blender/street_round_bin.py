"""Fluted steel litter bin, based on the new orthographic sheet."""
import bpy, math
from pathlib import Path
from math import sin,cos,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
def finish(name,c,metal,rough):
 m=bpy.data.materials.new(name)
 m.diffuse_color=(*c,1)
 m.metallic=metal
 m.roughness=rough
 m.use_nodes=True
 shader=m.node_tree.nodes.get('Principled BSDF')
 shader.inputs['Base Color'].default_value=(*c,1)
 shader.inputs['Metallic'].default_value=metal
 shader.inputs['Roughness'].default_value=rough
 return m
coat=finish('Graphite steel',(.055,.063,.069),.53,.42)
rim=finish('Rolled lip',(.16,.17,.18),.79,.32)
inside=finish('Inner lining',(.013,.015,.018),.15,.78)
def profile(name,points,mat):
 verts=[];faces=[]
 for r,z in points:
  for i in range(80):
   a=i*pi/40
   verts.append((r*cos(a),r*sin(a),z))
 for j in range(len(points)-1):
  for i in range(80):
   k=j*80+i;l=j*80+(i+1)%80
   faces.append((k,l,l+80,k+80))
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(verts,[],faces)
 mesh.materials.append(mat)
 obj=bpy.data.objects.new(name,mesh)
 bpy.context.collection.objects.link(obj)
profile('Liner',[(.198,.02),(.198,.664),(.189,.664),(.189,.08),(.001,.08)],inside)
profile('Lip',[(.211,.63),(.222,.648),(.222,.68),(.217,.689),(.174,.689),(.17,.68),(.17,.65),(.195,.64)],rim)
profile('Foot',[(.19,0),(.217,.012),(.221,.066),(.208,.082),(.197,.082)],coat)
for i in range(36):
 a=i*pi/18
 bpy.ops.mesh.primitive_cube_add(size=1,location=(.205*cos(a),.205*sin(a),.358))
 obj=bpy.context.object
 obj.dimensions=(.018,.031,.582)
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 obj.rotation_euler.z=a
 obj.data.materials.append(coat)
 mod=obj.modifiers.new('Soft edges','BEVEL')
 mod.width=.003
 mod.segments=2
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[2]/'street/models/starlight/bin.glb'),export_apply=True)
