"""Blender 5.3 background export of HY Rigging presets on two fixed skeletons."""
from pathlib import Path
import bpy,struct,json
D=Path(__file__).resolve().parents[1]/'review/h35/hy-motion'
def load(name):
    before=set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(D/(name+'.fbx')),ignore_leaf_bones=True)
    added=set(bpy.data.objects)-before
    return next(o for o in added if o.type=='ARMATURE'),added

for role,height in [('player',1.76),('qiao_ya',1.64)]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    rig,keep=load(role+'_rigging')
    mesh=next(o for o in keep if o.type=='MESH')
    rig.scale*=height/mesh.dimensions.z
    rig.name='Skeleton'
    scene=bpy.context.scene
    rig.animation_data_create()
    for clip in ['Idle','Walk','Run']:
        src,objs=load(role+'_preset_'+clip.lower())
        assert set(src.pose.bones.keys())==set(rig.pose.bones.keys())
        act=src.animation_data.action
        start,end=map(round,act.frame_range)
        dest=bpy.data.actions.new(clip)
        dest.use_fake_user=True
        rig.animation_data.action=dest
        prev={}
        for frame in range(start,end+1):
            scene.frame_set(frame)
            rotations={}
            for bone in rig.pose.bones:
                ref=src.pose.bones[bone.name]
                rest=bone.bone.matrix_local.to_quaternion()
                rot=ref.matrix.to_quaternion() @ ref.bone.matrix_local.to_quaternion().inverted()
                rotations[bone.name]=rot
                if bone.parent:rot=rotations[bone.parent.name].inverted() @ rot
                q=rest.inverted() @ rot @ rest
                if bone.name in prev:q.make_compatible(prev[bone.name])
                prev[bone.name]=q
                bone.rotation_mode='QUATERNION'
                bone.rotation_quaternion=q
                bone.keyframe_insert('rotation_quaternion',frame=frame)
                if bone.name in ('root','Hips'):
                    bone.location=ref.location
                    bone.keyframe_insert('location',frame=frame)
        rig.animation_data.action=None
        for obj in objs:bpy.data.objects.remove(obj,do_unlink=True)
        bpy.data.actions.remove(act)
    rig.animation_data.action=bpy.data.actions['Idle']
    scene.frame_set(1)
    path=D/(role+'_HY.glb')
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_animation_mode='ACTIONS',export_force_sampling=True,export_anim_single_armature=True)
    raw=path.read_bytes()
    doc=json.loads(raw[20:20+struct.unpack_from('<I',raw,12)[0]])
    print('RESULT',role,len(doc['skins'][0]['joints']),len(doc.get('images',[])),[(a['name'],len(a['channels'])) for a in doc['animations']])
    assert {a['name'] for a in doc['animations']}=={'Idle','Walk','Run'} and doc['images']
