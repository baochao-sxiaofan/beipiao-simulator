"""Run one image trial per confirmed model, resuming existing jobs."""
import sys, json, time, struct, base64, subprocess, shutil
from pathlib import Path
import hy3d_sedan as api
from car_ab import D
def run(tag,model):
    api.MODEL=model
    dest=D/(tag+'.glb')
    state=D/(tag+'.id')
    if dest.exists():return
    key=api.credential()
    if not state.exists():
        payload=dict(enable_pbr=True,face_count=50000,image_base64=base64.b64encode((D/'A.png').read_bytes()).decode())
        state.touch(exist_ok=False)
        result=api.request('submit',key,payload)
        if not result.get('id'):
            print(tag,'missing id',list(result))
            err=result.get('error',{})
            if isinstance(err,dict):print(str(err.get('code',''))[:70],str(err.get('message','')).replace(key,'***')[:180])
            return
        state.write_text(str(result['id']))
    if not state.read_text().strip():return
    for i in range(100):
        result=api.request('query',key,dict(id=state.read_text().strip()))
        if result.get('status') not in ['in_progress','queued']:break
        time.sleep(5)
    print(tag,model,result.get('status'),result.get('result_credit_consumed'),flush=True)
    if result.get('status')!='completed':return
    (D/(tag+'.credits')).write_text(str(result.get('result_credit_consumed')))
    url=next(m['url'] for m in result['data'] if m['type'].lower()=='glb')
    assert url.startswith('https://')
    raw=api.urlopen(url,timeout=120).read()
    assert raw[:4]==b'glTF' and struct.unpack_from('<I',raw,8)[0]==len(raw)
    dest.write_bytes(raw)
for tag,model in [('C','hy-3d-3.6'),('A','hy-3d-3.6-flash')]:
    try:run(tag,model)
    except Exception as e: print(tag,type(e).__name__,getattr(e,'code',''))
subprocess.run(['godot','--script','res://tools/car_trials.gd','--quit-after','300'],check=True)
