from pathlib import Path
import subprocess as sp
from concurrent.futures import ThreadPoolExecutor
D=Path(__file__).resolve().parents[1]/'review/hy3d/views'
keys='sedan_executive sedan_sport sedan_hybrid van_body shared shared_blue ebike_parked classic_scooter_parked market_trike village_trike wheelie_green sorting_bin bin'.split()
def draw(item):
 k,description=item
 route=['/usr/bin/python3','-I',str(Path.home()/'.codex/imagegen-router/route.py')]
 if sp.check_output(route+['status'],text=True).strip()!='easy88ai':raise ValueError('provider')
 p=D/(k+'.png')
 if p.exists() or p.with_suffix('.request').exists():return
 prompt='Photorealistic orthographic product turnaround sheet for 3D reconstruction of ONE original object. '+description+' Arrange exactly THREE separate complete views of this same object on seamless white. TOP HALF entire width: one exact side profile facing RIGHT, center y=25%. BOTTOM LEFT quadrant: head-on FRONT view centered at x=25%, y=75%. BOTTOM RIGHT quadrant: direct BACK view at x=75%, y=75%. Leave broad blank white gutters at y=50% and between bottom views. All three objects fully contained with margins. No text, arrows, lines, labels, logos, ground shadows, people, perspective or scenery. Matching colors parts and proportions. Even soft studio light, immaculate smooth curved panels, unbroken reflections, no dents or hard creases. Straight wheels if applicable. Neutral blank plates.'
 p.with_suffix('.request').write_text(prompt)
 r=sp.run(route+['generate','--model','gpt-image-2.6','--size','1536x1024','--prompt',prompt,'--out',str(p)],capture_output=True)
 print(k,r.returncode,flush=True)
if __name__=='__main__':
 D.mkdir(exist_ok=True,parents=True)
 desc=[
  "行政轿车。墨黑长轴距，长后门，水平行李箱，立式细条格栅，矩形透镜灯，银色密辐轮圈，细镀铬窗框。",
  "运动轿车。石榴红低矮四门溜背，宽轮距，短尾，窄灯，深色蜂窝下进气口，枪灰双五辐轮毂。",
  "混动轿车。珍珠白水滴形车顶，高短尾，半封闭前脸，细条灯，低风阻双色轮盖，浅灰玻璃。",
  "面包车。暖银微型平头厢式客车，短机盖，高顶，侧滑门，三段侧窗，深灰树脂保险杠，钢制轮圈。",
  "中国街头常见的扫码共享单车，脚踏自行车，非电动，24英寸实心黑胎，黑色可调座椅，车把中央扫码牌，双撑脚架，无后货架，封闭链罩，无品牌，橙色五辐一体轮圈、哑银粗管低跨车架，黑色金属网前筐，黑色后轮智能环锁，宽短挡泥板",
  "中国街头常见的扫码共享单车，脚踏自行车，非电动，24英寸实心黑胎，黑色可调座椅，车把中央扫码牌，双撑脚架，无后货架，封闭链罩，无品牌，天蓝色粗管低跨车架、白色前叉、蓝色五辐一体轮圈，白色半圆后轮广告护板与黑色智能环锁，无前筐",
  "电瓶车。奶油白踏板电动车，平脚踏，宽黑坐垫，方形透镜灯，双后视镜，深灰电池舱，加厚小轮胎。",
  "复古电瓶车。鼠尾草绿弧面前罩，镀铬圆灯，棕色长鞍座，后扶手，圆润包覆后轮的侧壳。",
  "小吃三轮车。单前轮双后轮，蓝色货厢，拉丝不锈钢操作台，四角棚杆，敞开侧面，留出独立篷布和招牌安装空间。",
  "盒饭三轮车。青绿色电动三轮车，后箱带米色平顶雨棚，铝合金立柱，折叠侧板和不锈钢台面。",
  "带轮垃圾桶。深绿注塑桶体，上宽下窄，翻盖，后方双轮，踏板，正面平整预留分类标识。黑色版共用几何。",
  "分类垃圾桶。双联金属市政垃圾箱，蓝灰分仓，矩形投口，弧顶防雨罩，底部通风孔，正面留白。",
  "圆桶。圆柱形深灰金属街道果皮箱，竖向窄板，圆口压边，内胆可见，沉稳实心底座。"
]
 with ThreadPoolExecutor(3) as pool:list(pool.map(draw,zip(keys,desc)))
