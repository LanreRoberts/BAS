import bpy, sys, numpy as np, math
from mathutils import Vector, Euler

INP=sys.argv[-2]; OUT=sys.argv[-1]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=INP)
mesh=next(o for o in bpy.data.objects if o.type=='MESH')
bpy.context.view_layer.objects.active=mesh; mesh.select_set(True)
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=0.002)
bpy.ops.object.mode_set(mode='OBJECT')

vs=np.array([v.co[:] for v in mesh.data.vertices]); nv=len(vs)
ext=vs.max(0)-vs.min(0)
U=int(np.argmax(ext))                     # up = tallest axis
rem=[i for i in range(3) if i!=U]
La=rem[0] if ext[rem[0]]>=ext[rem[1]] else rem[1]   # lateral = wider of rest
De=rem[1] if La==rem[0] else rem[0]
print("axes up,lat,dep =",U,La,De)
umin,umax=vs[:,U].min(),vs[:,U].max(); h=umax-umin
cl=(vs[:,La].min()+vs[:,La].max())/2; cd=(vs[:,De].min()+vs[:,De].max())/2
def UH(f): return umin+f*h
def P(u,l,d):
    p=[0.0,0.0,0.0]; p[U]=u; p[La]=l; p[De]=d; return Vector(p)
def side_l(lo,hi,sign):
    m=(vs[:,U]>=UH(lo))&(vs[:,U]<=UH(hi)); s=vs[m]; s=s[(s[:,La]-cl)*sign>0]
    return cl+sign*(np.percentile(np.abs(s[:,La]-cl),70) if len(s) else 0.1*h)
arm_l=max(side_l(0.55,0.70,1),cl+0.09*h); sh_l=max(side_l(0.76,0.82,1),cl+0.07*h)
leg_l=max(side_l(0.15,0.40,1),cl+0.04*h)

arm_data=bpy.data.armatures.new("rig"); arm_obj=bpy.data.objects.new("Armature",arm_data)
bpy.context.collection.objects.link(arm_obj); bpy.context.view_layer.objects.active=arm_obj
bpy.ops.object.mode_set(mode='EDIT'); eb=arm_data.edit_bones; bones=[]
def bone(n,hd,tl,p=None,c=False):
    b=eb.new(n); b.head=hd; b.tail=tl
    if p: b.parent=p; b.use_connect=c
    bones.append((n,np.array(hd[:]),np.array(tl[:]))); return b
hips=bone("Hips",P(UH(0.50),cl,cd),P(UH(0.58),cl,cd))
spine=bone("Spine",P(UH(0.58),cl,cd),P(UH(0.68),cl,cd),hips,True)
chest=bone("Chest",P(UH(0.68),cl,cd),P(UH(0.80),cl,cd),spine,True)
neck=bone("Neck",P(UH(0.80),cl,cd),P(UH(0.86),cl,cd),chest,True)
bone("Head",P(UH(0.86),cl,cd),P(umax,cl,cd),neck,True)
for s,sfx in ((1,"R"),(-1,"L")):
    al=cl+s*(arm_l-cl); shl=cl+s*(sh_l-cl)
    sh=bone("Shoulder."+sfx,P(UH(0.80),cl+s*0.03*h,cd),P(UH(0.80),shl,cd),chest,False)
    ua=bone("UpperArm."+sfx,P(UH(0.80),shl,cd),P(UH(0.64),al,cd),sh,True)
    lar=bone("LowerArm."+sfx,P(UH(0.64),al,cd),P(UH(0.50),al,cd),ua,True)
    bone("Hand."+sfx,P(UH(0.50),al,cd),P(UH(0.44),al,cd),lar,True)
for s,sfx in ((1,"R"),(-1,"L")):
    ll=cl+s*(leg_l-cl)
    ul=bone("UpLeg."+sfx,P(UH(0.50),ll,cd),P(UH(0.27),ll,cd),hips,False)
    lg=bone("Leg."+sfx,P(UH(0.27),ll,cd),P(UH(0.05),ll,cd),ul,True)
    bone("Foot."+sfx,P(UH(0.05),ll,cd),P(umin,ll,cd+0.05*h),lg,True)
bpy.ops.object.mode_set(mode='OBJECT')

# custom skin weights (inverse point-to-seg distance, top-4)
A=np.array([b[1] for b in bones]); B=np.array([b[2] for b in bones]); nb=len(bones)
AB=B-A; L2=np.einsum('ij,ij->i',AB,AB); L2[L2==0]=1e-9
D=np.empty((nv,nb))
for k in range(nb):
    t=np.clip(((vs-A[k])@AB[k])/L2[k],0,1); pr=A[k]+t[:,None]*AB[k]
    D[:,k]=np.linalg.norm(vs-pr,axis=1)
W=1.0/(D**3.0+1e-6); order=np.argsort(-W,axis=1)[:,:4]
Wt=np.take_along_axis(W,order,axis=1); Wt/=Wt.sum(1,keepdims=True)
mesh.parent=arm_obj; md=mesh.modifiers.new("Armature",'ARMATURE'); md.object=arm_obj
vgs=[mesh.vertex_groups.new(name=b[0]) for b in bones]
for i in range(nv):
    for j in range(4):
        w=float(Wt[i,j])
        if w>1e-4: vgs[int(order[i,j])].add([i],w,'REPLACE')

# ---- shared animation library (rotations only; proportion-independent) ----
bpy.context.view_layer.objects.active=arm_obj
arm_obj.animation_data_create()
def setkey(act,bone,axis,frames,degs,loc=None):
    pb=arm_obj.pose.bones.get(bone)
    if pb is None: return
    pb.rotation_mode='XYZ'
    ai={'rx':0,'ry':1,'rz':2}[axis]
    for f,dg in zip(frames,degs):
        bpy.context.scene.frame_set(f)
        e=[0,0,0]; e[ai]=math.radians(dg); pb.rotation_euler=Euler(e,'XYZ')
        pb.keyframe_insert("rotation_euler",frame=f)

bpy.ops.object.mode_set(mode='POSE')
# IDLE (48f): breathing + sway
idle=bpy.data.actions.new("idle"); idle.use_fake_user=True
arm_obj.animation_data.action=idle
F=[1,13,25,37,49]
setkey(idle,"Spine","rx",F,[0,2.2,0,-1.4,0])
setkey(idle,"Chest","rx",F,[0,1.6,0,-1.0,0])
setkey(idle,"Neck","rx",F,[0,-1.2,0,0.8,0])
setkey(idle,"UpperArm.R","rz",F,[0,1.6,0,0.6,0])
setkey(idle,"UpperArm.L","rz",F,[0,-1.6,0,-0.6,0])

# WALK (25f, in-place): alternating legs + arm counter-swing + knee bend + bob
walk=bpy.data.actions.new("walk"); walk.use_fake_user=True
arm_obj.animation_data.action=walk
Fw=[1,7,13,19,25]
setkey(walk,"UpLeg.R","rx",Fw,[25,0,-25,0,25])
setkey(walk,"UpLeg.L","rx",Fw,[-25,0,25,0,-25])
setkey(walk,"Leg.R","rx",Fw,[-5,-35,-5,-5,-5])
setkey(walk,"Leg.L","rx",Fw,[-5,-5,-5,-35,-5])
setkey(walk,"UpperArm.R","rx",Fw,[-22,0,22,0,-22])
setkey(walk,"UpperArm.L","rx",Fw,[22,0,-22,0,22])
setkey(walk,"Spine","rx",Fw,[3,0,3,0,3])
bpy.ops.object.mode_set(mode='OBJECT')
bpy.context.scene.frame_set(1)

bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=OUT,export_format='GLB',export_skins=True,
    export_animations=True,export_animation_mode='ACTIONS',use_selection=True)
print("EXPORTED",OUT,"bones",nb)
