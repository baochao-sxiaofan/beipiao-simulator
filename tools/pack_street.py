"""Normalize HY3D output to metres and package independently rotating wheels."""
from pathlib import Path
import numpy as np,io,struct,json,sys
from PIL import Image
root=Path(__file__).resolve().parents[1]
D=root/'review/hy3d/views'
out=root/'street/models/starlight'
sizes=dict(fruit_stall=(2.09,2.29,1.26),sedan_body=(4.58,1.45,1.98),sedan_executive=(4.77,1.44,2.08),sedan_sport=(4.58,1.36,2.03),sedan_hybrid=(4.57,1.49,2.02),van_body=(3.97,1.92,1.9),shared=(.58,1.15,1.79),shared_blue=(.58,1.14,1.79),ebike_parked=(.66,1.24,1.69),classic_scooter_parked=(.66,1.23,1.75),market_trike=(1.14,2.04,2.41),village_trike=(1.13,1.96,2.32),wheelie_green=(.60,.96,.74),wheelie_black=(.60,.96,.74),sorting_bin=(.94,1.03,.46),bin=(.47,.69,.47))
from market_views import STALLS
sizes.update({k: spec[0] for k,spec in STALLS.items()})
def pack(k):
 path=D.parent/'comparison/A.glb' if k=='sedan_body' else D/(k.replace('wheelie_black','wheelie_green')+'.glb')
 if not path.exists():return
 raw=path.read_bytes()
 n=struct.unpack_from('<I',raw,12)[0]
 src=json.loads(raw[20:20+n])
 def buf(i):
  b=src['bufferViews'][i];o=28+n+b.get('byteOffset',0)
  return raw[o:o+b['byteLength']]
 def arr(i):
  a=src['accessors'][i]
  return np.frombuffer(buf(a['bufferView']),{5126:'<f',5125:'<I',5123:'<H'}[a['componentType']]).reshape(a['count'],-1).copy()
 prim=src['meshes'][0]['primitives'][0]
 v,nor,uv=[arr(prim['attributes'][s]) for s in ['POSITION','NORMAL','TEXCOORD_0']]
 tri=arr(prim['indices']).reshape(-1,3)
 car=k.startswith(('sedan','van'))
 cycle=k.startswith(('shared','ebike'))
 if car:
  v=v[:,[2,1,0]];v[:,2]*=-1
  nor=nor[:,[2,1,0]];nor[:,2]*=-1
 scale=np.array(sizes[k])/np.ptp(v,0)
 v=(v-v.min(0))*scale-np.array(sizes[k])*[.5,0,.5]
 nor=nor/scale
 nor/=np.maximum(1e-7,np.linalg.norm(nor,axis=1,keepdims=True))
 doc={a:src[a] for a in ['asset','materials','textures','images','samplers'] if a in src}
 doc.update(scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[])
 blob=bytearray()
 def store(data):
  blob.extend(bytes(-len(blob)%4))
  doc['bufferViews'].append(dict(buffer=0,byteOffset=len(blob),byteLength=len(data)))
  blob.extend(data)
  return len(doc['bufferViews'])-1
 def acc(a,index=False):
  x=dict(bufferView=store(a.astype('<I' if index else '<f').tobytes()),componentType=5125 if index else 5126,count=len(a),type='SCALAR' if index else 'VEC'+str(a.shape[1]),min=a.min(0).tolist(),max=a.max(0).tolist())
  doc['accessors'].append(x)
  return len(doc['accessors'])-1
 def part(name,faces,center):
  ids,ix=np.unique(faces.flatten(),return_inverse=True)
  m=dict(attributes=dict(POSITION=acc(v[ids]-center),NORMAL=acc(nor[ids]),TEXCOORD_0=acc(uv[ids])),indices=acc(ix.reshape(-1,1),True),material=0)
  doc['scenes'][0]['nodes'].append(len(doc['nodes']))
  doc['nodes'].append(dict(name=name,mesh=len(doc['meshes']),translation=list(center)))
  doc['meshes'].append(dict(name=name,primitives=[m]))
 mat=doc['materials'][0]
 mat['name']='StreetPBR_'+k
 mat['doubleSided']=True
 if 'normalTexture' in mat:mat['normalTexture']['scale']=.48 if car else .72
 for i,img in enumerate(doc['images']):
  im=Image.open(io.BytesIO(buf(img['bufferView']))).convert('RGB')
  size=1024 if car or 'trike' in k or k.endswith('_stall') else 512
  im.thumbnail((size,size),Image.Resampling.LANCZOS)
  if i==0 and k=='wheelie_black':im=ImageOps.grayscale(im).point(lambda x:x*.65).convert('RGB')
  stream=io.BytesIO();im.save(stream,'JPEG',quality=94,subsampling=0)
  img.update(bufferView=store(stream.getvalue()),mimeType='image/jpeg')
 centers= v[tri].mean(1)
 group=np.zeros(len(tri),int)
 if car or cycle:
  axis=0 if car else 2
  r=.278 if k=='van_body' else .315 if car else .215 if k.startswith('ebike') else .325
  for sign in [-1,1]:
   for side in ([-1,1] if car else [1]):
    low=v[(v[:,1]<r*.29)&(v[:,axis]*sign>.22)&((v[:,2]*side>.4) if car else True)]
    if len(low)<4:raise ValueError(k)
    x=(np.quantile(low[:,axis],.02)+np.quantile(low[:,axis],.98))/2
    z=np.median(low[:,2]) if car else 0.
    center=[x,r,z] if car else [0.,r,x]
    rad=np.hypot(centers[:,axis]-x,centers[:,1]-r)
    mask=(rad<r*1.015)&(centers[:,2]*side>abs(z)-.14 if car else abs(centers[:,0])<.046)
    if cycle:mask &= ~((centers[:,1]>r)&(abs(centers[:,2]-x)<.055)&(abs(centers[:,0])>.023))
    print(k,sign,side,round(x,3),round(z,3),mask.sum())
    group[mask]=1
    part(('RollingWheel%d%d'%(sign>0,side>0)) if car else ('FrontTyre' if sign>0 else 'RearTyre'),tri[mask],center)
 if cycle:
  mask=(group==0)&(centers[:,2]>.32)&(centers[:,1]>.72)
  group[mask]=2
  part('Handle',tri[mask],[0.,.8,.37])
 part('Shell',tri[group==0],[0.,0.,0.])
 blob.extend(bytes(-len(blob)%4))
 doc['buffers']=[dict(byteLength=len(blob))]
 header=json.dumps(doc,separators=(',',':')).encode()
 header+=b' '*(-len(header)%4)
 key={'shared':'bicycle_parked','shared_blue':'bicycle_parked_no_basket'}.get(k,k)
 target=out/(key+'.glb')
 target.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(blob),len(header),b'JSON')+header+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
 import_path=target.with_suffix('.glb.import')
 if import_path.exists(): import_path.write_text(import_path.read_text().replace('embedded_image_handling=1','embedded_image_handling=3'))
from PIL import ImageOps
for key in sys.argv[1:] or sizes:pack(key)
