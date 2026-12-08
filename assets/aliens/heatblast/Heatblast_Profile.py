"""Depth fields in the neutral Blender coordinate system (+Y toward the back)."""
import numpy as np

def smooth(a,b,v):
    u=np.clip((v-a)/(b-a),0,1)
    return u*u*(3-2*u)

def band(z,a,b,c,d):
    return smooth(a,b,z)*(1-smooth(c,d,z))

def heatblast(x,y,z):
    # Expand the rib cage under the basalt and fade out below the neck joint.
    inner=1-smooth(.40,.71,np.abs(x))
    thorax=band(z,1.64,2.12,2.46,2.67)
    waist=band(z,1.30,1.75,1.93,2.23)
    return y+(y-.002)*(.225*thorax*inner+.10*waist*inner+.08*thorax*(1-inner))

CHARACTER='Heatblast'
KEEP_ORIGINAL=[]
PROFILE=heatblast

# Run on a copy of this character to adjust its front-to-back profile.
# Baseline depths make repeated runs idempotent and preserve the editable mesh.
def apply_profile():
    import bpy
    meshes=[ob for ob in bpy.context.scene.objects if ob.type=='MESH'
            and (ob.name==CHARACTER or ob.name.startswith(CHARACTER+'_'))
            and (ob.vertex_groups or ob.name.startswith(CHARACTER+'_'))]
    if not meshes:
        raise ValueError('No character meshes found for '+CHARACTER)
    for ob in meshes:
        if ob.name in KEEP_ORIGINAL:
            continue
        me=ob.data
        xyz=np.empty(3*len(me.vertices),dtype='f')
        me.vertices.foreach_get('co',xyz)
        xyz=xyz.reshape(-1,3)
        base=me.attributes.get('Original profile Y')
        if base is None:
            base=me.attributes.new('Original profile Y','FLOAT','POINT')
            base.data.foreach_set('value',np.ascontiguousarray(xyz[:,1]))
        ys=np.empty(len(xyz),dtype='f')
        base.data.foreach_get('value',ys)
        xyz[:,1]=PROFILE(xyz[:,0],ys,xyz[:,2])
        me.vertices.foreach_set('co',xyz.ravel())
        me.update()
    bpy.context.view_layer.update()
apply_profile()
