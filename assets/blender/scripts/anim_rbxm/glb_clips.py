"""Extract a skinned GLB's bones and animation clips (Roblox space, sampled at 30 fps) to JSON.

Step 1 of the Studio-free animation source build (Prompt 06.2, D-080):
    python3 assets/blender/scripts/anim_rbxm/glb_clips.py <export.glb> <out.json> [<manifest.asset.json>]
    lune run assets/blender/scripts/anim_rbxm/build_rbxm.luau <out.json> <out_dir>
The .rbxm files are KeyframeSequences an owner inserts in Studio and saves to Roblox.
Roblox space: glTF +Z forward is mirrored to Roblox -Z (x and z negated), as in the importer.
With a manifest, clips that declare an "rbxm" block (loop, priority, markers {name: frame}) carry it
as "meta"; clips without one keep the defaults the published Idle/Walk were built with (looping,
Core priority, no markers), so their .rbxm files rebuild byte-identically.
"""
import json, math, struct, sys

R = sys.argv[1]
d=open(R,'rb').read(); jl=struct.unpack_from('<I',d,12)[0]; doc=json.loads(d[20:20+jl]); b=d[20+jl+8:]
CT={5126:('f',4),5121:('B',1),5123:('H',2),5125:('I',4)}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def acc(i):
    a=doc['accessors'][i]; bv=doc['bufferViews'][a['bufferView']]; f,s=CT[a['componentType']]; n=NC[a['type']]
    off=bv.get('byteOffset',0)+a.get('byteOffset',0); st=bv.get('byteStride',s*n)
    return [struct.unpack_from('<'+f*n,b,off+k*st) for k in range(a['count'])]
nodes=doc['nodes']; skin=doc['skins'][0]; joints=skin['joints']
parent={c:i for i,n in enumerate(nodes) for c in n.get('children',[])}
rb=lambda p:(-p[0],p[1],-p[2]); rq=lambda q:(-q[0],q[1],-q[2],q[3])
r=lambda v:round(v,5)
names=[nodes[j]['name'] for j in joints]
bones=[]
for j in joints:
    n=nodes[j]; p=parent.get(j); pn=nodes[p]['name'] if p in joints else ''
    t=rb(n.get('translation',[0,0,0])); q=rq(n.get('rotation',[0,0,0,1]))
    bones.append({'name': n['name'], 'parent': pn, 'p': [r(v) for v in t], 'q': [r(v) for v in q]})
def sample(times, vals, interp, t, quat):
    if t<=times[0]: return vals[0]
    if t>=times[-1]: return vals[-1]
    for i in range(len(times)-1):
        if times[i]<=t<=times[i+1]:
            if interp=='STEP': return vals[i]
            a=(t-times[i])/(times[i+1]-times[i]); v0,v1=vals[i],vals[i+1]
            if quat and sum(x*y for x,y in zip(v0,v1))<0: v1=[-x for x in v1]
            v=[x+(y-x)*a for x,y in zip(v0,v1)]
            if quat: m=math.sqrt(sum(x*x for x in v)); v=[x/m for x in v]
            return v
anims={}
for an in doc['animations']:
    ch={}
    end=0
    for c in an['channels']:
        s=an['samplers'][c['sampler']]; ts=[x[0] for x in acc(s['input'])]; vs=acc(s['output']); end=max(end,ts[-1])
        ch.setdefault(nodes[c['target']['node']]['name'],{})[c['target']['path']]=(ts,vs,s['interpolation'])
    start=min(v[0][0] for c in ch.values() for v in c.values())
    nf=round((end-start)*30)+1; frames={}
    for bn in names:
        c=ch.get(bn,{}); rows=[]
        for f in range(nf):
            t=start+f/30
            n=nodes[joints[names.index(bn)]]
            tr=sample(*c['translation'],t,False) if 'translation' in c else n.get('translation',[0,0,0])
            ro=sample(*c['rotation'],t,True) if 'rotation' in c else n.get('rotation',[0,0,0,1])
            rows+= [r(v) for v in rb(tr)]+[r(v) for v in rq(ro)]
        frames[bn] = rows
    anims[an['name']] = {'frames': nf, 'bones': frames}
meta={}
if len(sys.argv)>3:
    man=json.load(open(sys.argv[3]))
    model=man['modelName']
    for a in man.get('animations',[]):
        if a.get('rbxm'):
            meta[f"{model}_{a['clip']}"]=a['rbxm']
out={'bones': bones, 'anims': anims}
if meta:
    out['meta']=meta
json.dump(out, open(sys.argv[2], 'w'))
print(sys.argv[2], [b['name'] for b in bones], {k: v['frames'] for k, v in anims.items()})
