import bpy, os, json, numpy as np
from pathlib import Path
assert bpy.app.background, "Run in a separate background Blender process"
assert Path(bpy.data.filepath).name=="XLR8_Actions.blend"
root=Path(bpy.data.filepath).parent
clips=json.loads((root/'clips.json').read_text())
s=bpy.context.scene
rig=bpy.data.objects["XLR8_Rig"]
ordered=sorted([b.name for b in rig.data.bones])
assert len(ordered)==32 and len(clips)==17 and len(bpy.data.actions)==17
def matrices(rig,span):
    bones=[rig.pose.bones[x] for x in ordered]
    result=[]
    for f in range(1,span+1):
        bpy.context.scene.frame_set(f)
        result.append([np.array(rig.matrix_world @ b.matrix @ b.bone.matrix_local.inverted() @ rig.matrix_world.inverted()) for b in bones])
    return np.array(result)
src={}
for name,clip in clips.items():
    rig.animation_data.action=bpy.data.actions[name]
    src[name]=matrices(rig,clip["frames"])
print("source",sum(v['frames'] for v in clips.values()),"edge count",len(bpy.data.objects["XLR8"].data.edges),flush=True)
diffs=[]
for name,clip in clips.items():
    bpy.data.batch_remove(list(bpy.data.objects))
    bpy.data.batch_remove(list(bpy.data.actions))
    bpy.context.scene.render.fps=60
    bpy.context.scene.render.fps_base=1.
    bpy.ops.import_scene.fbx(filepath=str(root/f'{name}.fbx'),use_anim=True,anim_offset=0,ignore_leaf_bones=False)
    a=next(o for o in bpy.context.scene.objects if o.type=="ARMATURE")
    assert sorted(b.name for b in a.data.bones)==ordered
    act=a.animation_data.action
    assert act and abs(act.frame_range[1]-clip['frames'])<.1,(name,act.frame_range[:],clip['frames'])
    err=np.abs(matrices(a,clip['frames'])-src[name])
    diffs.append(err.max())
    print(name,act.frame_range[:], float(err.max()), ordered[np.unravel_index(err.argmax(),err.shape)[1]],flush=True)
print('Maximum FBX matrix error',max(diffs))
assert max(diffs)<0.0002
