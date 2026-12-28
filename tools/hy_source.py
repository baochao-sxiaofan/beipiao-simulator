import subprocess,json,os,struct
from hy_character import dest,roles,h,job
def source(role):
 task=json.loads(next((dest.parent/role).glob('tripo-out/*/task.json')).read_text())['input']['original_model_id']
 d=json.loads(subprocess.check_output(['tripo','task','get',task,'--json']))
 print(role,d['status'],d['files_expired'],d['files_expire_at'],flush=True)
 url=d['output']['model_url']
 assert url.startswith('https://') and d['task_id']==task
 data=h.urlopen(url,timeout=40).read()
 assert data[:4]==b'glTF' and len(data)==struct.unpack_from('<I',data,8)[0]
 doc=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
 print(role,len(data),len(doc.get('skins',[])),flush=True)
 assert not doc.get('skins')
 (dest/(role+'_source.glb')).write_bytes(data)
 os.environ[role.upper()+'_GLB_URL']=url
if __name__=='__main__':
 for role in roles:source(role)
 for role in roles:
  if not job(role,'rigging'):break
