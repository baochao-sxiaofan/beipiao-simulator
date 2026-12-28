"""Build unskinned copies and request HY rigging or motion. Job ids are resumable."""
import json,struct,sys,time,os
from pathlib import Path
import hy3d_sedan as h
from urllib.error import HTTPError
root=Path(__file__).resolve().parents[1]
dest=root/'review/h35/hy-motion'
roles={'player':'male','qiao_ya':'female'}
actions={'idle':'站立待机，自然呼吸，双臂放松，双脚固定。','walk':'原地自然行走，双臂随步伐前后摆动。','run':'原地匀速跑步，屈肘自然摆臂，循环动作。'}
def prompt(role,task):
 return ('一名成年男子' if role=='player' else '一名成年女子')+actions[task]

def prepare(role):
 b=(root/f'street/avatars/h35/{role}.glb').read_bytes()
 n=struct.unpack_from('<I',b,12)[0]
 d=json.loads(b[20:20+n])
 assert len(d['meshes'])==1 and set(d['nodes'][79])=={'name','children'}
 d.update(nodes=[dict(mesh=0,name=role)],scenes=[dict(nodes=[0])],scene=0)
 d.pop('skins')
 d.pop('animations',None)
 blob=bytearray()
 views=[]
 acc=[]
 def copyview(i):
  v=d['bufferViews'][i].copy()
  start=28+n+v.get('byteOffset',0)
  blob.extend(bytes(-len(blob)%4))
  v['byteOffset']=len(blob)
  blob.extend(b[start:start+v['byteLength']])
  views.append(v)
  return len(views)-1
 def copyacc(i):
  a=d['accessors'][i].copy()
  a['bufferView']=copyview(a['bufferView'])
  acc.append(a)
  return len(acc)-1
 for p in d['meshes'][0]['primitives']:
  p['attributes']={k:copyacc(i) for k,i in p['attributes'].items() if not k.startswith(('JOINTS','WEIGHTS'))}
  p['indices']=copyacc(p['indices'])
 for im in d['images']:im['bufferView']=copyview(im['bufferView'])
 blob.extend(bytes(-len(blob)%4))
 d.update(bufferViews=views,accessors=acc,buffers=[dict(byteLength=len(blob))])
 j=json.dumps(d,separators=(',',':')).encode()
 j+=b' '*(-len(j)%4)
 path=dest/(role+'.glb')
 path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(j)+len(blob),len(j),b'JSON')+j+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
 return path
def job(role,task,preset=None):
 rig=task=='rigging' or preset is not None
 model='hy-3d-'+('rigging' if rig else 'motion')
 stem=dest/(role+'_'+task)
 state=stem.with_suffix('.id')
 key=h.credential()
 if not state.exists():
  var=role.upper()+('_GLB_URL' if rig else '_RIG_URL')
  url=os.environ.get(var,'')
  if not url.startswith('https://'):
   raise SystemExit('Missing signed HTTPS download URL in '+var)
  if rig:
   payload={'file_3d':{'type':'GLB','url':url}}
   if preset is not None:payload['motion_type']=preset
  else:
   payload={'prompt':prompt(role,task),'retarget_file':{'type':os.getenv(role.upper()+'_RIG_TYPE','FBX'),'url':url},'enable_mesh':True}
  state.touch(exist_ok=False)
  req=h.Request(h.API+'submit',json.dumps(dict(model=model,**payload)).encode(),headers={'Authorization':'Bearer '+key,'Content-Type':'application/json'})
  try:r=json.load(h.urlopen(req,timeout=90))
  except HTTPError as e:
   msg=e.read().decode().replace(key,'***')[:350]
   if e.code in [400,401,402,403,413,429]:state.unlink()
   print(role,task,e.code,msg[:130],flush=True)
   return False
  if not r.get('id'):
   print(str(r.get('error'))[:300],flush=True)
   if r.get('status')=='failed':state.unlink()
   return False
  state.write_text(str(r['id']))
 assert state.read_text()
 for i in range(50):
  r=json.load(h.urlopen(h.Request(h.API+"query",json.dumps(dict(id=state.read_text(),model=model)).encode(),headers={"Authorization":"Bearer "+key,"Content-Type":"application/json"}),timeout=90))
  if r['status'] not in ('queued','in_progress'):break
  time.sleep(4)
 print(role,task,r['status'],r.get('result_credit_consumed'),r.get('error'),[a['type'] for a in r.get('data') or []],flush=True)
 stem.with_suffix('.json').write_text(json.dumps({k:r.get(k) for k in ['id','status','error','result_credit_consumed','request_id']},ensure_ascii=False))
 if r['status']!='completed':return False
 for a in r['data']:
  ext=a['type'].lower()
  if ext in ['glb','fbx','zip','bvh'] and a['url'].startswith('https://'):
   raw=h.urlopen(a['url'],timeout=120).read()
   assert len(raw)>1000
   stem.with_suffix('.'+ext).write_bytes(raw)
 return True
if __name__=='__main__':
 dest.mkdir(parents=True,exist_ok=True)
 for role in roles:print(prepare(role))
 (dest/'actions.json').write_text(json.dumps({r:{a:prompt(r,a) for a in actions} for r in roles},ensure_ascii=False,indent=2))
 if '--submit' in sys.argv:
  for task in ['rigging',*actions]:
   for role in roles:
    if not job(role,task):raise SystemExit(1)
