from market_views import STALLS, split_sheet
from street_views import D,keys
from PIL import Image,ImageOps
import numpy as np,base64,io,time,sys,struct
import hy3d_sedan as h
def views(k):
 im=Image.open(D/(k+'.png')).convert('RGB')
 w,y=im.size
 a=np.array(im).min(2)<190
 mid=min(range(int(y*.43),int(y*.58)),key=lambda i:(a[i].sum(),abs(i-y*.5)))
 for name,box in [('front',(0,mid,w//2,y)),('back',(w//2,mid,w,y)),('right',(0,0,w,mid))]:
  v=im.crop(box)
  mask=np.array(v).min(2)<180
  yy,xx=np.where(mask)
  v=v.crop((xx.min(),yy.min(),xx.max()+1,yy.max()+1))
  v=ImageOps.pad(v,(960,960),color='white')
  v=ImageOps.expand(v,32,'white')
  v.save(D/(k+'.'+name+'.jpg'),quality=96)
def run(k):
 assert k in STALLS or k in keys+['shared','shared_blue','fruit_stall'] and not k.startswith('bicycle')
 h.MODEL='hy-3d-3.6-flash' if k in STALLS or k in ('bin','fruit_stall') else 'hy-3d-3.6'
 p=D/(k+'.id')
 out=D/(k+'.glb')
 if out.exists():return
 key=h.credential()
 if not p.exists():
  if k in STALLS: split_sheet(k)
  else: views(k)
  def img(n):return base64.b64encode((D/(k+'.'+n+'.jpg')).read_bytes()).decode()
  p.touch(exist_ok=False)
  payload=dict(image_base64=img('front'),multi_view_images=[dict(view_type=n,view_image_base64=img(n)) for n in ['right','back']],enable_pbr=True,face_count=15000 if k in STALLS or k=="fruit_stall" else 50000)
  try:
   r=h.request('submit',key,payload)
  except h.HTTPError as exc:
   if exc.code in (400,401,402,403,413,429): p.unlink()
   raise
  if (r.get('error') or {}).get('code')=='RequestLimitExceeded.JobNumExceed':
   p.unlink()
   time.sleep(20)
   return run(k)
  if not r.get('id'):
   print(k,str(r.get('error'))[:250],flush=True)
   sys.exit(1)
  p.write_text(str(r['id']))
  print(k,'submitted',flush=True)
 assert p.read_text()
 for i in range(120):
  r=h.request('query',key,dict(id=p.read_text()))
  if r.get('status') not in ('queued','in_progress'):break
  time.sleep(5)
 print(k,r.get('status'),r.get('result_credit_consumed'),flush=True)
 if r.get('status')!='completed':
  if r.get('status')=='failed':
   print(r.get('error'),flush=True)
   p.rename(D/f'{k}.{p.read_text()}.failed-id')
  sys.exit(1)
 (D/(k+'.credits')).write_text(str(r['result_credit_consumed']))
 url=next(a['url'] for a in r['data'] if a['type'].lower()=='glb')
 assert url.startswith('https://')
 raw=h.urlopen(url,timeout=120).read()
 assert raw[:4]==b'glTF' and len(raw)==struct.unpack_from('<I',raw,8)[0]
 out.write_bytes(raw)
if __name__=='__main__':
 for k in sys.argv[1:]:run(k)
