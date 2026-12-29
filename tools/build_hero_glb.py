#!/usr/bin/env python3
"""Build two reference-locked, skinned humanoid GLB prototypes using only Python stdlib."""
import json, math, os, struct

BONES = ["Root","Hips","Spine","Chest","Head","LeftUpperArm","LeftForearm","RightUpperArm","RightForearm","LeftThigh","LeftCalf","RightThigh","RightCalf"]
PARENTS = [-1,0,1,2,3,2,5,2,7,1,9,1,11]
GLOBALS = [(0,0,0),(0,.92,0),(0,1.25,0),(0,1.52,0),(0,1.92,0),(-.34,1.52,0),(-.58,1.18,0),(.34,1.52,0),(.58,1.18,0),(-.16,.88,0),(-.16,.43,0),(.16,.88,0),(.16,.43,0)]
LOCAL = [p if i == 0 else tuple(p[j]-GLOBALS[PARENTS[i]][j] for j in range(3)) for i,p in enumerate(GLOBALS)]

def build(hero, out_path):
    parts=[]
    def part(c,s,b,color): parts.append((c,s,b,color))
    suit=(.24,.018,.065,1) if hero=="youssef" else (.035,.04,.045,1)
    black=(.018,.02,.024,1); skin=(.68,.44,.33,1) if hero=="youssef" else (.06,.06,.065,1)
    cream=(.78,.75,.68,1); red=(.68,.025,.045,1); white=(.9,.88,.82,1)
    part((0,1.39,0),(.38,.52,.22),2,suit); part((0,.98,0),(.34,.25,.2),1,suit)
    part((0,1.52,-.205),(.22,.26,.025),2,white if hero=="youssef" else black)
    part((0,1.77,0),(.105,.15,.11),3,skin); part((0,1.99,0),(.22,.28,.19),4,skin)
    if hero=="youssef":
        part((0,2.19,.01),(.235,.16,.205),4,black)
        for i in range(9):
            a=2*math.pi*i/9; part((.19*math.cos(a),2.2,.16*math.sin(a)),(.065,.065,.065),4,black)
        part((-.105,2.02,-.176),(.105,.065,.035),4,black); part((.105,2.02,-.176),(.105,.065,.035),4,black)
        part((0,1.43,-.235),(.055,.23,.035),2,suit)
        part((-.12,1.58,-.226),(.1,.22,.025),2,white); part((.12,1.58,-.226),(.1,.22,.025),2,white)
    else:
        part((0,2,-.018),(.232,.285,.205),4,cream); part((0,2.055,-.205),(.205,.055,.025),4,black)
        part((-.075,2.055,-.231),(.035,.014,.008),4,cream); part((.075,2.055,-.231),(.035,.014,.008),4,cream)
        for i in range(6): part((-.15+i*.06,2,-.212),(.008,.18,.008),4,(.62,.59,.54,1))
        part((-.39,1.42,-.01),(.05,.10,.12),5,red); part((.12,1.54,-.23),(.08,.07,.025),2,red)
        part((-.25,1.03,-.16),(.1,.13,.07),1,black); part((.25,1.03,-.16),(.1,.13,.07),1,black)
    for sign,ua,fa,th,ca in [(-1,5,6,9,10),(1,7,8,11,12)]:
        part((sign*.39,1.51,0),(.17,.18,.18),ua,suit); part((sign*.46,1.32,0),(.115,.25,.12),ua,suit)
        part((sign*.58,1.16,0),(.10,.10,.10),fa,skin); part((sign*.61,1.02,0),(.095,.21,.10),fa,suit)
        part((sign*.63,.82,-.005),(.09,.12,.08),fa,skin if hero=="youssef" else black)
        part((sign*.16,.76,0),(.15,.29,.16),th,suit); part((sign*.16,.48,-.005),(.13,.12,.14),ca,suit)
        part((sign*.16,.28,0),(.115,.23,.13),ca,suit); part((sign*.16,.08,-.07),(.14,.10,.25),ca,black)
    part((0,1.02,-.01),(.36,.055,.22),1,black)

    pos=[]; normals=[]; colors=[]; joints=[]; weights=[]; indices=[]
    rings,segments=6,8
    for center,scale,bone,color in parts:
        start=len(pos)//3
        for r in range(rings+1):
            phi=math.pi*r/rings
            for s in range(segments+1):
                theta=2*math.pi*s/segments
                n=(math.sin(phi)*math.cos(theta),math.cos(phi),math.sin(phi)*math.sin(theta))
                pos.extend(center[k]+n[k]*scale[k] for k in range(3)); normals.extend(n)
                colors.extend(color); joints.extend((bone,0,0,0)); weights.extend((1.,0.,0.,0.))
        for r in range(rings):
            for s in range(segments):
                a=start+r*(segments+1)+s; b=a+segments+1
                indices.extend((a,b,a+1,a+1,b,b+1))

    blob=bytearray(); views=[]; accessors=[]
    def add_view(raw,target=None):
        while len(blob)%4: blob.append(0)
        offset=len(blob); blob.extend(raw)
        v={"buffer":0,"byteOffset":offset,"byteLength":len(raw)}
        if target: v["target"]=target
        views.append(v); return len(views)-1
    def accessor(raw,typ,component,count,target=None,extra=None):
        vi=add_view(raw,target); a={"bufferView":vi,"componentType":component,"count":count,"type":typ}
        if extra: a.update(extra)
        accessors.append(a); return len(accessors)-1
    def floats(values): return struct.pack("<"+"f"*len(values),*values)
    def uint16(values): return struct.pack("<"+"H"*len(values),*values)
    def uint32(values): return struct.pack("<"+"I"*len(values),*values)
    ap=accessor(floats(pos),"VEC3",5126,len(pos)//3,34962,{"min":[min(pos[0::3]),min(pos[1::3]),min(pos[2::3])],"max":[max(pos[0::3]),max(pos[1::3]),max(pos[2::3])]})
    an=accessor(floats(normals),"VEC3",5126,len(normals)//3,34962)
    ac=accessor(floats(colors),"VEC4",5126,len(colors)//4,34962)
    aj=accessor(uint16(joints),"VEC4",5123,len(joints)//4,34962)
    aw=accessor(floats(weights),"VEC4",5126,len(weights)//4,34962)
    ai=accessor(uint32(indices),"SCALAR",5125,len(indices),34963)
    ibm=[]
    for p in GLOBALS: ibm.extend((1,0,0,0,0,1,0,0,0,0,1,0,-p[0],-p[1],-p[2],1))
    aib=accessor(floats(ibm),"MAT4",5126,len(BONES))
    animations=[]
    clips=[("idle",2.,.035),("walk",.8,.55),("run",.52,.9),("jump",.55,.42),("slide",.58,.3),("dodge",.55,.7),("melee",.42,1.0),("melee_2",.4,.9),("melee_3",.48,1.15),("youssef_melee_1",.34,1.12),("youssef_melee_2",.32,1.0),("youssef_melee_3",.46,1.48),("togeet_melee_1",.48,1.28),("togeet_melee_2",.52,1.42),("togeet_melee_3",.62,1.68),("youssef_heavy",.52,1.58),("togeet_heavy",.66,1.88),("finisher_youssef",.56,1.75),("finisher_togeet",.72,2.05),("hit_react",.34,.4),("reload",.9,.25),("shoot",.24,.15)]
    for clip,duration,amp in clips:
        times=[0,duration*.25,duration*.5,duration*.75,duration]
        at=accessor(floats(times),"SCALAR",5126,len(times))
        samplers=[]; channels=[]
        for bone,phase,mul in [(5,0,1),(7,math.pi,-1),(9,math.pi,-1),(11,0,1)]:
            qs=[]
            for t in times:
                angle=amp*mul*math.sin(2*math.pi*t/duration+phase)
                qs.extend((math.sin(angle/2),0,0,math.cos(angle/2)))
            out=accessor(floats(qs),"VEC4",5126,len(times))
            samplers.append({"input":at,"output":out,"interpolation":"LINEAR"})
            channels.append({"sampler":len(samplers)-1,"target":{"node":bone+1,"path":"rotation"}})
        animations.append({"name":clip,"samplers":samplers,"channels":channels})
    nodes=[{"name":"HeroMesh","mesh":0,"skin":0}]
    for i,name in enumerate(BONES): nodes.append({"name":name,"translation":LOCAL[i],"children":[]})
    for i in range(1,len(BONES)): nodes[PARENTS[i]+1]["children"].append(i+1)
    doc={"asset":{"version":"2.0","generator":"Cairo Shadows skinned hero builder"},"scene":0,"scenes":[{"nodes":[0,1]}],"nodes":nodes,
         "meshes":[{"name":hero+"_skinned_mesh","primitives":[{"attributes":{"POSITION":ap,"NORMAL":an,"COLOR_0":ac,"JOINTS_0":aj,"WEIGHTS_0":aw},"indices":ai,"material":0,"mode":4}]}],
         "materials":[{"name":"Hero_PBR_VertexColors","pbrMetallicRoughness":{"baseColorFactor":[1,1,1,1],"metallicFactor":.04,"roughnessFactor":.76}}],
         "skins":[{"name":hero+"_humanoid_skin","inverseBindMatrices":aib,"joints":[i+1 for i in range(len(BONES))],"skeleton":1}],
         "animations":animations,"accessors":accessors,"bufferViews":views,"buffers":[{"byteLength":len(blob)}]}
    js=json.dumps(doc,separators=(",",":")).encode("utf-8")
    while len(js)%4: js+=b" "
    while len(blob)%4: blob.append(0)
    total=12+8+len(js)+8+len(blob)
    with open(out_path,"wb") as f:
        f.write(struct.pack("<4sII",b"glTF",2,total)); f.write(struct.pack("<I4s",len(js),b"JSON")); f.write(js)
        f.write(struct.pack("<I4s",len(blob),b"BIN\0")); f.write(blob)

if __name__=="__main__":
    os.makedirs("generated",exist_ok=True)
    build("youssef","generated/hero_youssef.glb")
    build("togeet","generated/hero_togeet.glb")
    print("Generated skinned Youssef and Togeet GLB assets.")
