"""Typeset the two LED masks with the game's font at one pixel per diode."""
from pathlib import Path
from PIL import Image,ImageFont,ImageDraw
root=Path(__file__).resolve().parents[1]
font=ImageFont.truetype(str(root/'assets/NotoSansSC.ttf'),32)
font.set_variation_by_axes([720])
for name,minimum,message in [
    ('queue',748,'请 A013 号到 2 号窗口办理       请准备好本人有效证件'),
    ('vacancies',1067,'春风行动  ·  送岗位进社区       今日岗位    电工 6 名   /   焊工 4 名   /   厨师 3 名       兴华县人力资源市场    免费求职登记')]:
    w=max(minimum,round(font.getlength(message))+100)
    image=Image.new('L',(w,42))
    draw=ImageDraw.Draw(image)
    draw.text((12,21),message,font=font,fill=255,anchor='lm')
    image.save(root/f'street/textures/labor/{name}.png')
