import hy3d_sedan as h, subprocess as sp, json, time,os,sys,re,struct,html
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen,Request
D=h.ROOT/'comparison'
D.mkdir(exist_ok=True)
def web(url):
 try:
  data=urlopen(Request(url,headers={'User-Agent':'VehicleDesignReference/1.0'}),timeout=10).read().decode(errors='ignore')
  return ' '.join(html.unescape(re.sub('<[^>]+>',' ',data)).split())
 except Exception as e:
  print(type(e).__name__)
  return ''
def refs():
 search=web('https://www.google.com/search?'+urlencode({'q':'Toyota Corolla sedan dimensions wheelbase 2700 mm length width height 2024'}))
 print('search',search[:180])
 for url in ['https://en.wikipedia.org/wiki/Toyota_Corolla_(E210)','https://en.wikipedia.org/wiki/Mazda3','https://en.wikipedia.org/wiki/Honda_Civic_(eleventh_generation)']:
  data=web(url)
  ix=data.find('Wheelbase')
  if ix<0:continue
  part=data[ix:ix+650]
  print(url,part)
  (D/'sources.txt').write_text(url+'\n'+part)
  return part
 return search[:600]
brief='一辆原创深海蓝金属漆四门紧凑型三厢家用轿车，长约4.63米，宽1.78米，高1.44米，轴距2.70米。平缓弧形车顶，短尾箱，水平椭圆灯，窄横格栅，银色五辐轮毂，黑色正圆轮胎，前轮回正，深灰玻璃，车门表面光滑连续无折痕无凹陷，柔和均匀反光，细窄门缝，左右对称，空白车牌，无标志，无文字，无人物，无地面背景，写实工业产品。'
def art():
 if (D/'A.png').exists():return
 route=['/usr/bin/python3','-I',str(Path.home()/'.codex/imagegen-router/route.py')]
 if sp.check_output(route+['status'],text=True).strip()!='easy88ai':return
 part=refs()
 if not part:return
 measures=re.findall(r'[1-4],?\d{3}\s?mm',part)[:6]
 prompt=brief+' Single isolated studio photograph, front three quarter view showing mostly driver side, nose right, beltline camera 85 mm lens, neutral white background, no scenery, all wheels visible on near side, centered complete silhouette with 8 percent margin, broad softbox ribbons over perfectly smooth doors, realistic paint, no sharp styling creases. Use compact sedan proportions only, original design. '+('Scale cues from published vehicle dimensions '+', '.join(measures) if measures else '')
 (D/'image_prompt.txt').write_text(prompt)
 (D/'image.request').touch(exist_ok=False)
 print('image status',sp.run(route+['generate','--model','gpt-image-2.6','--prompt',prompt,'--size','1536x1024','--out',str(D/'A.png')],stdout=sp.DEVNULL,stderr=sp.DEVNULL).returncode)
def job(k):
 dest=D/(k+'.glb')
 if dest.exists():return
 state=D/(k+'.id')
 payload=dict(enable_pbr=True,face_count=50000)
 if k=='A':payload['image_base64']=h.base64.b64encode((D/'A.png').read_bytes()).decode()
 else:payload['prompt']=brief
 key=h.credential()
 if not state.exists():
  state.touch(exist_ok=False)
  r=h.request('submit',key,payload)
  if not r.get('id'):
   print(k,'response fields',list(r))
   err=r.get('error',r)
   if isinstance(err,dict):print(str(err.get('code')),str(err.get('message','')).replace(key,'***')[:220])
   return
  state.write_text(str(r['id']))
 if not state.read_text():return
 for _ in range(75):
  r=h.request('query',key,{'id':state.read_text().strip()})
  if r.get('status') not in ('queued','in_progress'):break
  time.sleep(4)
 print(k,r.get('status'),r.get('result_credit_consumed'))
 if r.get('status')!='completed':return
 (D/(k+'.credits')).write_text(str(r['result_credit_consumed']))
 url=next(a['url'] for a in r['data'] if a['type'].lower()=='glb')
 assert url.startswith('https://')
 data=urlopen(url,timeout=100).read()
 assert data[:4]==b'glTF' and len(data)==struct.unpack_from('<I',data,8)[0]
 dest.write_bytes(data)
def main():
 (D/'text_prompt.txt').write_text(brief)
 for f in [art,lambda:job('B'),lambda:job('A') if (D/'A.png').exists() and (not (D/'B.credits').exists() or float((D/'B.credits').read_text())<=25) else None]:
  try:f()
  except Exception as e:print(type(e).__name__,getattr(e,'code',''))
 if list(D.glob('*.glb')):
  sp.run(['godot','--script','res://tools/car_ab.gd','--quit-after','400'])
if __name__=='__main__':main()
