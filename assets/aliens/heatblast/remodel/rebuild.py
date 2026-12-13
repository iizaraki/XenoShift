"""Build the alternate Heatblast skin from the project's editable armature.
Run from Heatblast_Actions.blend. All outputs live beside this script.
The embedded rebuild block can run again on the remodeled file itself.
"""
import bpy
import bmesh
import math
import json
import numpy as np
from mathutils import Vector as V, Matrix
from pathlib import Path
from math import sin, cos, pi, tau, copysign

P = dict(atlas=2048, armature="Heatblast_Rig", mesh="Heatblast")
disk = "__file__" in globals() and Path(__file__).is_file()
folder = Path(__file__).resolve().parent if disk else Path(bpy.data.filepath).parent
scene = bpy.context.scene
rig = bpy.data.objects[P["armature"]]
bones = rig.data.bones
source = bpy.data.objects[P["mesh"]]
rig.animation_data.action = None
for bone in rig.pose.bones:
    bone.matrix_basis = Matrix.Identity(4)
scene.frame_set(1)
rig.data.pose_position = "POSE"
bones["FX_Crown"].use_deform=True

# Retain the project's modeled chest dial, including the two original inlays.
# Store ONLY those vertices on the rig, to keep in-file rebuilds self-contained.
if "dial_geometry" not in rig:
    m = source.data
    base = len(m.vertices) - 222
    pts = [tuple(v.co) for v in list(m.vertices)[base:]]
    assert all(abs(x) < .14 and 2.26 < z < 2.55 for x,y,z in pts)
    polys = []
    for poly in m.polygons:
        if min(poly.vertices) >= base:
            uv = m.uv_layers.active.data[poly.loop_start].uv
            color = "sign" if min(poly.vertices) >= base+200 else "steel" if uv.x > .6 else "onyx"
            polys.append(([i-base for i in poly.vertices],color))
    rig["dial_geometry"] = json.dumps([pts,polys])
dial_points, dial_faces = json.loads(rig["dial_geometry"])

# A single wrap per region. Coordinates are turns from the front and row
# numbers along the surface. Branches cross the back seam without breaking.
verts, weights, faces, maps, vents = [], [], [], [], []
tiles = {"body":(0,0), "arm":(1,0), "leg":(2,0), "head":(0,1), "palm":(1,1)}
colors = {"lava":(255,232,103), "sun":(255,246,165), "eye":(255,255,205),
          "rock":(119,17,15), "steel":(77,76,85), "onyx":(19,19,27),
          "sign":(245,247,242),"crown":(255,213,64),"tip":(255,171,44)}
steady = {"lava":(255,186,26), "sun":(255,208,72), "eye":(255,254,154),
          "rock":(5,0,0),"onyx":(0,0,0),"steel":(0,0,0),"sign":(8,8,8),
          "crown":(255,148,11),"tip":(249,73,5)}
def vertex(pos,weight):
    verts.append(V(pos))
    weights.append({weight:1.} if isinstance(weight,str) else weight)
    return len(verts)-1

def face(ids,col):
    faces.append(tuple(ids))
    maps.append(col)

def skin(weight,p):
    return weight(p) if callable(weight) else weight

def blend(a,b,f):
    f = max(0,min(1,f))
    f = f*f*(3-2*f)
    if f < .001: return {a:1.}
    if f > .999: return {b:1.}
    return {a:1-f,b:f}

def vent(bone, pos, normal, kind="seam"):
    def studio(v):
        return "Vector3.new(%.6f, %.6f, %.6f)" % (-v.x,v.z,v.y)
    p = V(pos)-bones[bone].head_local
    n = V(normal).normalized()
    vents.append(('    {bone = "%s", point = %s, normal = %s, kind = "%s"},' %
                  (bone, studio(p), studio(n), kind)))

def spow(x,p):
    return copysign(abs(x)**p,x)

def section(key, rows, count, point, weight, cap="rock", pinch=None):
    length=len(rows)-1
    grid=[]
    for j,row in enumerate(rows):
        ring=[]
        for k in range(count):
            u=(k/count-.5)*tau
            p=V(point(j,row,u))
            ring.append(vertex(p,skin(weight,p)))
        if grid:
            prev=grid[-1]
            for i in range(count):
                a,b=i,(i+1)%count
                x0,x1=i/count,(i+1)/count
                y0,y1=(j-1)/length,j/length
                uv=(key,((x0,y0),(x1,y0),(x1,y1),(x0,y1)))
                face([prev[a],prev[b],ring[b],ring[a]],uv if key in tiles else key)
        grid.append(ring)
    for i,ring in enumerate((grid[0],grid[-1])):
        c=cap[i] if isinstance(cap,tuple) else cap
        center=sum((verts[n] for n in ring),V())/count
        if pinch: center.z+=pinch[i]
        idx=vertex(center,skin(weight,center))
        for n in range(count): face((ring[n-1],ring[n],idx),c)
    return grid

def nozzle(grid, j, u, name):
    ring=grid[j]
    n=len(ring)
    t=(u+.5)*n
    i=int(t)
    p=verts[ring[i%n]].lerp(verts[ring[(i+1)%n]],t-i)
    normal=(p-sum((verts[z] for z in ring),V())/n).normalized()
    vent(name,p+normal*.002,normal)

def torso_weight(p):
    if p.z < 1.96: return blend("Pelvis","Spine",(p.z-1.61)/.32)
    if p.z < 2.35: return blend("Spine","Chest",(p.z-1.965)/.34)
    if p.z > 2.60: return blend("Chest","Neck",(p.z-2.595)/.115)
    return "Chest"

def trunk(j,row,u):
    z,r,d,y=row
    # Strong pectoral shelf, side taper, full back and a raised rear collar.
    a=abs(u)
    x=r*spow(sin(u),.91)
    v=y-d*spow(cos(u),.91)
    if j in (9,10,11,12):
        v-=.049*math.exp(-((a-.47)/.38)**2)
        v+=.018*math.exp(-((a-2.5)/.31)**2)
    if j in (2,3,4): z+=.064*sin(u)**2
    if j in (9,10): z+=.045*math.sin(2*a)**2
    if j>12:
        z+=max(0,-cos(u))*.068*(j-12)/4
        z-=max(0,cos(u))*.053
    return (x,v,z)

body=section("body",[
    (1.357,.124,.133,.017),(1.411,.21,.165,.02),(1.51,.282,.209,.025),
    (1.585,.298,.214,.022),(1.675,.282,.197,.01),(1.802,.257,.187,.006),
    (1.92,.258,.19,.003),(2.013,.272,.201,0),(2.124,.322,.226,-.004),
    (2.211,.381,.245,-.012),(2.301,.428,.269,-.012),(2.427,.451,.28,-.01),
    (2.537,.467,.255,.013),(2.627,.406,.224,.021),(2.667,.248,.187,.015),
    (2.742,.201,.177,-.002),(2.814,.164,.152,-.032)],
    32,trunk,torso_weight)
for j,u,b in [(12,.098,"Chest"),(13,-.137,"Chest"),(12,.495,"Chest"),
              (10,-.437,"Chest"),(7,-.037,"Spine"),(6,.154,"Spine")]:
    nozzle(body,j,u,b)

def limb(s,leg):
    suffix=".L" if s==1 else ".R"
    labels=("Thigh","Shin","Foot") if leg else ("UpperArm","Forearm","Hand")
    joints=[bones[b+suffix].head_local.copy() for b in labels]
    def weights(p):
        for n in (0,1):
            start,end=joints[n:n+2]
            t=(p-end).dot((end-start).normalized())
            w=.145 if n==0 else .087
            if t < w: return blend(labels[n]+suffix,labels[n+1]+suffix,(t+w)/(2*w))
        return labels[2]+suffix
    if leg:
        rows=[(-.06,.116,.125,.015),(.038,.151,.178,.013),
            (.14,.169,.198,.012),(.32,.172,.201,-.003),(.51,.16,.178,-.012),
            (.72,.133,.15,-.01),(.9,.106,.127,-.005),(.99,.11,.13,-.011),
            (1.09,.104,.12,-.008),(1.22,.127,.151,.016),(1.359,.132,.159,.032),
            (1.5,.112,.141,.031),(1.63,.094,.114,.022),(1.83,.074,.083,.012),
            (1.98,.071,.08,0),(2.13,.084,.088,-.008)]
    else:
        rows=[(-.271,.05,.073,.009),(-.205,.118,.141,.009),(-.08,.168,.186,.005),
            (.064,.194,.208,.002),(.199,.181,.19,.006),(.305,.161,.175,.003),
            (.414,.14,.147,-.007),(.537,.147,.168,-.011),(.699,.143,.161,-.006),
            (.85,.119,.131,0),(.969,.108,.111,.006),(1.076,.115,.123,-.004),
            (1.214,.139,.149,-.004),(1.362,.158,.155,-.009),(1.574,.151,.145,-.009),
            (1.73,.141,.133,-.007),(1.886,.12,.117,-.003),(2.056,.11,.098,0)]
    def point(j,row,u):
        t,r,d,dy=row
        i=int(t>1)
        axis=(joints[i+1]-joints[i]).normalized()
        out=V((-axis.z*s,0,axis.x*s)).normalized()
        front=axis.cross(out)*s
        base=joints[i].lerp(joints[i+1],t-i)
        base.y+=dy
        if not leg and j<6:
            base.x+=s*.026
            base.z+=.025*(1-j/6)
        # Let the upper arm sweep into the deltoid, with a planar outer forearm.
        cross=.845 if not leg and j>=11 else .937
        return base+out*r*spow(sin(u),cross)+front*d*spow(cos(u),cross)
    grid=section("leg" if leg else "arm",rows,20,point,weights,("rock","lava"))
    if leg: nozzle(grid,8,.121,"Shin"+suffix)
    else:
        nozzle(grid,5,.075,"UpperArm"+suffix)
        nozzle(grid,14,.093,"Forearm"+suffix)

def hand(s):
    suffix=".L" if s==1 else ".R"
    name="Hand"+suffix
    def palm(j,row,u):
        x,y,z,r,d=row
        return (s*(x+r*spow(sin(u),.81)),y-d*spow(cos(u),.78),z+.012*sin(u))
    section("palm",[(.876,-.033,1.775,.097,.083),(.891,-.037,1.702,.124,.109),
        (.919,-.047,1.635,.143,.121),(.95,-.062,1.56,.169,.13),
        (.973,-.075,1.486,.185,.123),(.987,-.093,1.433,.178,.099),
        (.992,-.106,1.395,.145,.074)],20,palm,name,"lava")
    for n in ("Finger1","Finger2","Finger3","Thumb"):
        b=bones[n+suffix]
        start,end=b.head_local.copy(),b.tail_local.copy()
        radius=.073 if n=="Thumb" else .061
        def finger(j,row,u):
            t,a=row
            center=start.lerp(end,t)
            center.y+=.041*sin(pi*t)
            if n!="Thumb": center.x+=s*(int(n[-1])-2)*.027*max(0,t)
            else: center.x-=s*.021*max(0,t)
            return center+V((sin(u)*radius*a,-cos(u)*radius*a*1.15,0))
        # Each digit has its own pivot inside the palm. A rigid weight per
        # finger keeps the small rings from collapsing during the fist curl.
        section("lava",[(-.18,.61),(.03,1.04),(.26,.97),(.53,.89),(.71,.82),
                (.9,.75),(1,.54),(1.025,.27)],10,finger,b.name,"lava")

def foot(s):
    bone="Foot"+(".L" if s>0 else ".R")
    def shoe(j,row,a):
        y,z,w,h=row
        return (s*(.247+.012*j/6+w*spow(sin(a),.77)),y,max(.034,z-h*spow(cos(a),.86)))
    section("lava",[(.134,.106,.064,.061),(.097,.114,.097,.083),
        (.026,.147,.11,.115),(-.025,.142,.114,.115),(-.084,.124,.126,.093),
        (-.145,.108,.139,.077),(-.209,.09,.132,.057),(-.246,.077,.104,.038)],
        14,shoe,bone,"lava")
    for n in (-1,1):
        def toe(j,row,u):
            t,w,h,z=row
            return (s*(.26+n*(.053+.023*t)+w*sin(u)),-.174-t*.202,max(.034,z+h*cos(u)))
        section("lava",[(0,.066,.071,.096),(.33,.075,.056,.087),(.59,.066,.047,.083),
            (.81,.049,.036,.072),(.96,.023,.023,.059),(1,.009,.012,.05)],10,toe,bone,"lava")

    # Backward ankle spur above the two splayed toes.
    def spur(j,row,a):
        z,y,w=row
        return (s*.247+w*sin(a),y+w*cos(a)*.78,z)
    section("lava",[(.137,.07,.066),(.175,.1,.052),(.224,.134,.031),
        (.277,.162,.005)],8,spur,bone,"lava")

for sign in (-1,1):
    limb(sign,False)
    limb(sign,True)
    hand(sign)
    foot(sign)

# The face is mapped onto a rounded skull. Narrow the jaw and hollow the
# temples so there are no floating eye pieces or projecting helmet edges.
def skull(j,row,u):
    z,y,r,d=row
    return (r*spow(sin(u),.91),y-d*spow(cos(u),.87),z-.019*cos(u)-.066)
section("head",[(2.762,-.147,.071,.081),(2.786,-.142,.111,.115),
    (2.827,-.126,.144,.144),(2.872,-.112,.161,.161),
    (2.923,-.1,.175,.176),(2.979,-.094,.183,.19),
    (3.03,-.089,.193,.19),(3.086,-.079,.198,.186),
    (3.138,-.071,.19,.177),(3.191,-.065,.176,.159),
    (3.25,-.052,.139,.139),(3.30,-.038,.089,.081)],32,skull,"Head","sun")

def plume(dims, side, col, count, depth=1.):
    def cross(j,row,u):
        x,y,z,r,w=row
        return (x*side+r*sin(u),y+depth*w*cos(u),z+.18*r*sin(u)*side-.066)
    def flow(p):
        return blend("Head","FX_Crown",(p.z-3.09)/.432)
    section(col,dims,count,cross,flow,("sun",col))

# Asymmetric curling flame core. The same rig's crown socket carries the
# flexible tip weights while Studio layers live fire and point light on top.
plume([(0,-.047,3.084,.146,.15),(.007,-.036,3.191,.179,.165),
    (.001,-.032,3.303,.168,.154),(.008,-.027,3.395,.121,.122),
    (-.03,-.018,3.474,.088,.097),(-.082,.004,3.536,.069,.077),
    (-.127,.028,3.602,.055,.058),(-.142,.045,3.664,.032,.04),
    (-.119,.068,3.713,.016,.02),(-.084,.09,3.765,.001,.002)],1,"lava",18)
plume([(.09,-.071,3.107,.075,.103),(.117,-.066,3.222,.109,.121),
    (.133,-.058,3.32,.095,.107),(.169,-.047,3.40,.071,.084),
    (.178,-.038,3.475,.047,.059),(.152,-.026,3.537,.028,.031),
    (.10,-.019,3.581,.003,.006)],1,"lava",14)
plume([(.07,.022,3.183,.119,.125),(.133,.025,3.265,.096,.087),
    (.179,.021,3.311,.071,.068),(.22,.006,3.365,.041,.05),
    (.236,.004,3.434,.025,.027),(.218,.006,3.492,.003,.004)],-1,"lava",14)
for i in (-1,1):
    delta=.032*i
    plume([(.099,-.06,2.954,.059,.101),(.154,-.058,3.044,.054,.098),
        (.186,-.048,3.119,.048,.081),(.225,-.03,3.19+delta,.031,.052),
        (.242,-.018,3.255+delta,.013,.018),(.221,.019,3.291+delta,.002,.004)],
        i,"lava",10)
    vent("Head",(.133*i,-.04,3.199+.046*i),(.39*i,0,1),"crown")
vent("Head",(0,-.058,3.257),(0,.18,1),"crown")
dial_base=len(verts)
for x,y,z in dial_points:
    vertex((x*1.04,y+.013-(.013 if len(verts)-dial_base>=200 else 0),(z-2.405)*1.04+2.417),"Chest")
for indices,mat in dial_faces:
    face([dial_base+i for i in indices],mat)


# Draw the asymmetric hooked chest channel, the continuous back route,
# wrist forks and molten cuffs in each surface's wrap. Paths may leave
# the u range and cross the UV join on the opposite side.
def pattern(key):
    size=P["atlas"]//3
    row_count={"body":16,"arm":17,"leg":15,"palm":6,"head":11}[key]
    y,x=np.mgrid[0:size,0:size].astype(np.float32)
    x=(x+0.5-8)/(size-16)-.5
    y=(y+.5-8)/(size-16)*row_count
    mask=np.zeros_like(x)
    extra=np.zeros_like(x)
    def line(points,thick,aspect,period=True):
        for (x0,y0),(x1,y1) in zip(points,points[1:]):
            dx=x1-x0
            dy=(y1-y0)*aspect
            a=x-x0
            b=(y-y0)*aspect
            if period: a-=np.round(a)
            f=np.clip((dx*a+dy*b)/(dx*dx+dy*dy+1e-12),0,1)
            e=np.hypot(a-f*dx,b-f*dy)
            np.maximum(mask,np.clip((thick-e)*size*.75+.5,0,1),out=mask)
    def fill(points,level=1,where=None):
        val=np.zeros_like(x,dtype=bool)
        for (xa,ya),(xb,yb) in zip(points,points[1:]+points[:1]):
            if ya==yb: continue
            val^=((y>=ya)!=(y>=yb)) & (x<xa+(xb-xa)*(y-ya)/(yb-ya))
        (mask if where is None else where)[val]=level
    if key=="body":
        line([(-.5,13.1),(-.41,13.1),(-.316,13.58),(-.209,13.91),(-.13,12.86),
            (-.061,12.38),(.015,12.23),(.087,12.53),(.139,13.16),(.221,13.9),
            (.32,13.6),(.411,13.08),(.5,13.1)],.010,.062)
        line([(-.13,12.86),(-.168,12.02),(-.206,10.47),(-.25,10.07),
            (-.344,9.59),(-.429,10.23),(-.505,11.75),(-.5,13.1)],.009,.062)
        line([(.087,12.53),(.119,11.32),(.168,11.08),(.226,10.29),(.35,9.22),
            (.405,9.1),(.495,11.75)],.009,.062)
        line([(-.216,9.64),(-.143,9.66),(-.081,9.76),(-.03,9.13),
            (.026,9.04),(.064,9.58),(.119,11.32)],.010,.058)
        line([(.004,9.065),(-.019,8.1),(-.037,7.01),(.018,6.32),
            (.106,5.95),(.204,5.78),(.325,5.48),(.39,4.9),(.423,4.38)],.011,.056)
        line([(-.5,.3),(-.393,2.3),(-.284,3.28),(-.206,3.83),(-.147,4.24),
            (-.088,3.73),(-.049,2.19),(.003,.35),(.071,1.43),(.128,2.74),
            (.233,3.51),(.32,3.61),(.423,4.38),(.461,2.94),(.5,.3)],.012,.056)
    if key=="arm":
        line([(-.5,5.4),(-.328,5.87),(-.191,5.47),(-.094,4.88),(-.035,4.44),
            (.093,5.29),(.176,5.53),(.25,5.66),(.404,5.14),(.5,5.4)],.021,.069)
        line([(-.5,10.4),(-.342,9.85),(-.191,10.72),(-.05,10.89),
            (.08,9.58),(.175,9.38),(.28,9.07),(.395,10.64),(.5,10.4)],.022,.069)
        line([(-.5,15.72),(-.31,15.27),(-.227,16.25),(-.04,16.13),(.153,14.73),
            (.289,15.94),(.396,16.29),(.5,15.72)],.023,.068)
        line([(.111,9.45),(.079,10.84),(.096,12.03),(.092,15.19)],.023,.073)
        line([(-.345,9.86),(-.39,12.54),(-.31,15.27)],.018,.07)
    if key=="palm":
        mask.fill(1)
        for s in (-1,1):
            fill([(s*a,b) for a,b in [(0,-1),(.19,-1),(.176,1.15),(.113,2.06),(.019,1.72),(-.01,1.38)]],0)
            fill([(s*a,b) for a,b in [(.36,-1),(.53,-1),(.53,1.61),(.425,2.12),(.362,1.86)]],0)
            fill([(s*a,b) for a,b in [(.167,3.18),(.224,2.71),(.303,3.31),(.289,4.42),(.196,4.5),(.149,3.98)]],0)
    if key=="leg":
        line([(-.5,6.68),(-.39,6.8),(-.225,6.21),(-.143,6.01),(-.055,6.68),
            (.019,6.95),(.142,6.71),(.27,6.05),(.39,6.06),(.5,6.68)],.024,.092)
        line([(.143,6.7),(.12,8),(.156,9.36),(.108,10.64),(.041,11.76)],.019,.088)
        line([(-.5,10.62),(-.309,10.32),(-.179,9.51),(-.046,10.13),(.108,10.64),
            (.259,9.6),(.383,10.7),(.5,10.62)],.021,.091)
        mask[y>11.65-.59*np.cos(x*tau*3)+.18*np.sin(x*tau*5)]=1
        fill([(.115,11.62),(.172,11.04),(.292,11.27),(.27,12.53),(.197,12.73),(.142,12.25)],0)
        fill([(-.051,12.14),(.011,11.84),(.072,12.53),(.032,13.24),(-.05,13.09)],0)
        fill([(-.39,11.25),(-.2,11.66),(-.17,12.71),(-.22,13.31),(-.36,12.62)],0)
    # Isolated cooled spots on the knuckles.
    if key=="palm":
        fill([(-.063,2.96),(-.013,2.52),(.057,2.97),(.058,3.89),(.016,4.29),(-.056,4.02)],0)
        for s in (-1,1):
            fill([(s*a,b) for a,b in [(.442,3.24),(.494,2.87),(.544,3.3),(.54,3.98),(.478,4.14)]],0)
    if key=="head":
        mask.fill(1)
        # A single continuous mask wraps around the forehead, temples and
        # recessed cheek cuts. The two eye apertures are separate hot regions.
        outline=[(0,7.91),(.054,7.94),(.096,8.81),(.122,8.35),(.151,7.51),
            (.162,6.52),(.16,5.69),(.144,4.97),(.125,4.47),(.111,4.68),
            (.082,4.85),(.075,4.62),(.106,4.3),(.111,4.05),(.084,3.44),
            (.067,3.28),(.058,3.67),(.043,3.62),(.031,3.05),(0,3.02)]
        fill(outline+[(-a,b) for a,b in outline[-2:0:-1]],0)
        fill([(-.047,2.65),(.047,2.65),(.059,2.35),(.044,1.75),(.024,1.43),
              (0,1.38),(-.024,1.43),(-.044,1.75),(-.059,2.35)],0)
        for s in (1,-1):
            eye=[(.025,4.92),(.029,5.35),(.041,5.82),(.058,6.12),
                 (.082,6.45),(.104,6.69),(.108,6.15),(.104,5.73),
                 (.091,5.32),(.068,5.14),(.047,5.03)]
            eye=[(a*s,b) for a,b in eye]
            fill(eye,1)
            fill(eye,1,extra)
    # A thin, heated rim and a mild roughness variation keep the channels
    # readable at fixed gameplay zoom without a noisy all-over crack grid.
    def smooth(buf,steps):
        b=buf
        for _ in range(steps):
            b=(b*4+np.roll(b,1,0)+np.roll(b,-1,0)+np.roll(b,1,1)+np.roll(b,-1,1))*.125
        return b
    heat=smooth(mask,14)
    seam=smooth(mask,2)
    rim=np.maximum(0,heat-seam)
    rock=np.array((129,14,9) if key!="head" else (103,7,9))
    gold=np.array((255,235,114) if key!="head" else (255,239,134))
    tint=.975+.04*np.cos(11*x+y*.42)+.014*np.sin(5*y+10*x)*np.cos(13*x)
    base=rock*tint[:,:,None]+rim[:,:,None]*[185,86,12]
    base=base*(1-seam[:,:,None])+gold*seam[:,:,None]+extra[:,:,None]*[0,15,88]
    emit=np.array([5,0,0])+seam[:,:,None]*[247,175,25]+rim[:,:,None]*[164,42,3]
    if key=="head": emit+=seam[:,:,None]*[0,10,11]+extra[:,:,None]*[0,66,132]
    return base,emit

def textures():
    n=P["atlas"]; q=n//3
    raw=np.zeros((2,n,n,3),np.float32)
    for key,(x,y) in tiles.items():
        raw[:,y*q:(y+1)*q,x*q:(x+1)*q,:]=np.array(pattern(key))
    for i,key in enumerate(colors):
        raw[:,2*q:,i*192:i*192+192,:]=np.array([colors[key],steady[key]])[:,None,None,:]
    images=[]
    for k,name in enumerate(("Heatblast_Crust","Heatblast_Fissures")):
        prev=bpy.data.images.get(name)
        if prev: bpy.data.images.remove(prev)
        img=bpy.data.images.new(name,n,n,alpha=False)
        arr=np.ones((n,n,4),np.float32)
        arr[:,:,:3]=np.clip(raw[k]/255,0,1)
        img.pixels.foreach_set(arr.ravel())
        img.filepath_raw=str(folder/(name+".png"))
        img.file_format="PNG"
        img.update()
        if disk: img.save()
        img.pack()
        images.append(img)
    return images

generated=textures()
mat_name="Heatblast | Ember and scoria"
material = bpy.data.materials.get(mat_name) or bpy.data.materials.new(mat_name)
material.use_nodes=True
nodes = material.node_tree.nodes
links = material.node_tree.links
nodes.clear()
bs = nodes.new("ShaderNodeBsdfPrincipled")
bs.inputs["Roughness"].default_value=.68
bs.inputs["Specular IOR Level"].default_value=.23
bs.inputs["Emission Strength"].default_value=.94
out = nodes.new("ShaderNodeOutputMaterial")
out.location=(330,0)
links.new(bs.outputs[0],out.inputs["Surface"])
for slot,socket in enumerate(("Base Color","Emission Color")):
    tex=nodes.new("ShaderNodeTexImage")
    tex.location=(-340,80-slot*350)
    tex.image=generated[slot]
    links.new(tex.outputs["Color"],bs.inputs[socket])

old_data = source.data
mesh = bpy.data.meshes.new("Heatblast_Remodel")
mesh.from_pydata(verts,[],faces)
mesh.update()
mesh.materials.append(material)
atlas_uv = mesh.uv_layers.new(name="Scoria")
for poly,swatch in zip(mesh.polygons,maps):
    poly.use_smooth = min(poly.vertices)<dial_base
    if isinstance(swatch,tuple):
        key,uvs=swatch
        u,v=tiles[key]
        q=P["atlas"]//3
        for loop,(a,b) in zip(poly.loop_indices,uvs):
            atlas_uv.data[loop].uv=((u*q+8+(q-16)*a)/P["atlas"],(v*q+8+(q-16)*b)/P["atlas"])
    else:
        i=list(colors).index(swatch)
        for n,loop in enumerate(poly.loop_indices):
            a=tau*n/len(poly.loop_indices)
            atlas_uv.data[loop].uv=((192*i+96+45*sin(a))/P["atlas"],.834+.043*cos(a))
bm=bmesh.new()
bm.from_mesh(mesh)
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bmesh.ops.triangulate(bm,faces=list(bm.faces),quad_method='BEAUTY',ngon_method='BEAUTY')
bm.to_mesh(mesh)
bm.free()
mesh.update()
source.data = mesh
if old_data.users==0: bpy.data.meshes.remove(old_data)
source.vertex_groups.clear()
for b in bones:
    source.vertex_groups.new(name=b.name)
for i,w in enumerate(weights):
    for bone,value in w.items():
        source.vertex_groups[bone].add([i],float(value),"REPLACE")
for mod in list(source.modifiers):
    source.modifiers.remove(mod)
mod=source.modifiers.new("Heatblast skin","ARMATURE")
mod.object=rig
source["HeatblastRemodel"]=True
source["Crown"]="Live fire and seam emitters are assigned in Studio"
rig["actions"]="24 fps punches and guard, 60 fps locomotion and casts"
for act in bpy.data.actions:
    if act.name.startswith("Heatblast_"): act.use_fake_user=True
scene.render.fps=60
scene.frame_start=1
scene.frame_end=145
scene.frame_set(1)
bpy.context.view_layer.update()
print("Rebuilt",len(verts),"vertices",len(mesh.polygons),"tris",len(vents),"vents")

if disk:
    for name in ("rebuild.py","present.py"):
        src = folder/name
        if not src.exists(): continue
        label="heatblast_"+name
        text=bpy.data.texts.get(label) or bpy.data.texts.new(label)
        text.clear()
        text.write(src.read_text(encoding="utf-8"))
    target=folder.parents[3]/"src"/"shared"/"HeatblastVents.luau"
    data="-- Generated by assets/aliens/heatblast/remodel/rebuild.py in rest axes.\nreturn {\n"+"\n".join(vents)+"\n}\n"
    target.write_text(data,encoding="utf-8",newline="\n")
    bpy.ops.object.select_all(action="DESELECT")
    for obj in (source,rig): obj.select_set(True)
    bpy.context.view_layer.objects.active=source
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.export_scene.gltf(filepath=str(folder/"Heatblast_Remodel.glb"),export_format="GLB",
        use_selection=True,export_animations=False,export_skins=True,export_extras=True,
        export_yup=True,export_image_format="AUTO",export_materials="EXPORT",
        export_rest_position_armature=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/"Heatblast_Remodel.blend"),copy=True,compress=True)
