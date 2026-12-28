"""Original night market reference sheets, in front / right / back order."""
from pathlib import Path
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageOps
import numpy as np

D = Path(__file__).resolve().parents[1] / 'review/hy3d/views'
STALLS = {
    'sausage_stall': ((1.88,1.11,.76), '炭火烤肠小推车。枣红色搪瓷柜体，前板压出横筋，黑色四只小脚轮。拉丝钢包边，台面左边低矮黑色炭烤炉，整齐铺满红褐油亮带焦痕的烤肠，右边黄色和红色挤酱瓶及一筒竹签。背面双柜门。'),
    'pancake_stall': ((2.04,2.18,1.05), '鸡蛋灌饼餐车。姜黄色短垂边平篷，四根结实方钢柱，通透开窗。哑银不锈钢柜体，有小脚轮。左边圆形黑煎盘上金黄葱花蛋饼，右边不锈钢盆装生菜、鸡蛋和红色酱料壶。背面抽屉柜门。'),
    'garment_stall': ((2.34,1.63,.68), '服装地摊。一座厚实镀锌钢管落地衣架，底部实木鞋架托板，四个小脚轮。横杆上木衣架正面朝顾客密实错叠挂着五件短袖棉质上衣，靛蓝、杏黄、米白、砖红、灰蓝。自然布褶，底板整齐码放牛仔裤。'),
    'towel_stall': ((1.94,1.69,.74), '杂货摊。墨绿色折叠铁框架背板上分两层搭挂厚实的粉白蓝黄条纹毛巾。前面一体式矮木货台摆满多摞彩色塑料脸盆和成套漱口杯。后视图可见绿色木背板和金属斜撑。'),
    'clothes_stall': ((2.54,.61,1.12), '平价衣摊。很宽的低矮木台铺下垂深靛蓝粗帆布，边沿有细白滚边。台面前后两排整齐叠放多摞彩色棉质短袖和牛仔夹克，水洗蓝、锈红、乳白、芥黄、森林绿，有领口、纽扣、袖口，前排稍矮，厚软布料。'),
    'wares_stall': ((2.34,2.28,1.65), '日用百货摊。褪色湖蓝与奶白相间八角遮阳伞，一根粗银色中柱穿过橘黄帆布围裙的长方形售货桌，围布接近落地。台面整齐摆满彩色保温瓶、成摞不锈钢碗、套叠的红蓝塑料收纳筐。')
}

def draw(k):
    route = ['/usr/bin/python3','-I',str(Path.home()/'.codex/imagegen-router/route.py')]
    if subprocess.check_output(route+['status'],text=True).strip() != 'easy88ai':
        raise RuntimeError('Check ImageGen provider')
    p = D / (k+'.png')
    if p.exists(): return
    (w,h,d), desc = STALLS[k]
    prompt = f"""中国县城真实夜市，原创地摊单品棚拍，真实略有磨损的材质，柔和均匀光。{desc} 宽{w}高{h}深{d}米。无字无标牌无人物无环境。Exactly THREE orthographic photographs of the SAME stand on pure white, ONE horizontal row. Left third straight FRONT customer view, middle third exact RIGHT SIDE profile (customer edge to right), right third straight REAR vendor view. Each whole object centered in its own equal third with clear wide white margins. Consistent construction, realistic proportions, matching scale, no perspective, no captions, no dividers or shadows."""
    with p.with_suffix('.request').open('x') as f: f.write(prompt)
    r = subprocess.run(route+['generate','--model','gpt-image-2.6','--size','1536x1024','--prompt',prompt,'--out',str(p)],capture_output=True)
    print(k,r.returncode,flush=True)
    if r.returncode: print(r.stderr.decode(errors='replace')[-350:],flush=True)

def split_sheet(k):
    im = Image.open(D/(k+'.png')).convert('RGB')
    if k == "towel_stall" and im.size == (1536,1024):
        # Separate the stray diagonal joining two views.
        im.paste("white",(894,0,1003,620))
        im.paste("white",(894,620,985,1024))
        im.paste("white",(887,488,894,850))
    mask = np.array(im).min(2)<190
    w = im.width
    cuts = [0]
    for x in (.39,.635):
        cut = min(range(round(w*(x-.05)), round(w*(x+.05))), key=lambda j: (mask[:,j].sum(),abs(j-w*x)))
        if mask[:,cut].sum()>3: raise ValueError((k,cut))
        cuts.append(cut)
    for name,l,r in zip(('front','right','back'),cuts,cuts[1:]+[w]):
        y,x = np.where(mask[:,l:r])
        view = im.crop((l+x.min(),y.min(),l+x.max()+1,y.max()+1))
        view = ImageOps.expand(ImageOps.pad(view,(960,960),color='white'),32,'white')
        view.save(D/f'{k}.{name}.jpg',quality=96)


if __name__ == '__main__':
    D.mkdir(parents=True,exist_ok=True)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(draw,sys.argv[1:] or STALLS))
    for k in sys.argv[1:] or STALLS:
        split_sheet(k)
