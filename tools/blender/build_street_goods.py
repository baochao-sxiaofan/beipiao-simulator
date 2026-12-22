"""Compact retail props. Every model uses a single vertex-coloured draw surface."""
from pathlib import Path
from math import sin, cos, tau
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import build_starlight as m

paint = m.material("ShopGoods", (1,1,1), .55)
attribute = paint.node_tree.nodes.new("ShaderNodeVertexColor")
attribute.layer_name = "Color"
paint.node_tree.links.new(attribute.outputs["Color"],paint.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
steel = "7e8c8b"
iron = "303d3c"
ivory = "fff2d2"
oak = "b07743"
jade = "258d78"
red = "bd4335"
amber = "efb849"
blue = "38739a"
colors = [red,amber,jade,blue,"d8774c","88a14d"]


def colour(obj, hex_value):
    rgb = tuple((v/255)**2.2 for v in bytes.fromhex(hex_value))
    values = obj.data.color_attributes.new(name="Color",type='FLOAT_COLOR',domain='POINT')
    for pt in values.data:
        pt.color = (*rgb,1)


def box(x,y,z,w,h,d,tint,bevel=0):
    colour(m.part((x,y,z),(w,h,d),paint,bevel),tint)


def turn(x,y,z,profile,tint,segments=10):
    rings=[[(x+r*cos(tau*k/segments),y+dy,z+r*sin(tau*k/segments))
            for k in range(segments)] for dy,r in profile]
    colour(m.loft(rings,paint,smooth=True),tint)


def bottle(x,y,z,tint,h=.24):
    turn(x,y,z,[(h*t,r) for t,r in [(0,.037),(.67,.037),(.85,.018),(1,.017)]],tint,8)
    turn(x,y,z,[(.21*h,.038),(.54*h,.038)],ivory,8)
    box(x,y+h*.39,z+.038,.043,.037,.002,tint)
    turn(x,y,z,[(.94*h,.019),(1.02*h,.019)],red if tint!=red else amber,8)


def drinks():
    # Deep refrigerated case with wire shelf lips and split sliding doors.
    box(0,1,-.232,1.36,2,.056,iron)
    for x in (-.671,.671):
        box(x,1,0,.035,2,.51,steel)
    box(0,.095,0,1.35,.19,.5,iron)
    for i in range(5):
        box(0,.043+i*.024,.254,1.24,.008,.006,steel)
    for j in range(5):
        y=.21+j*.317
        box(0,y,0,1.33,.036,.49,ivory)
        box(0,y,.24,1.33,.046,.017,steel)
        for i in range(12):
            x=-.583+i*.106
            c=colors[(i//3+j*2)%len(colors)]
            if j%2:
                bottle(x,y+.018,.14,c,.263 if i<6 else .222)
            else:
                box(x,y+.119,.137,.088,.203,.15,c)
                box(x,y+.139,.215,.082,.066,.009,ivory)
                box(x,y+.206,.215,.068,.012,.008,amber)
                box(x,y+.23,.137,.087,.024,.04,ivory)
            if i%3==1:
                box(x,y,.252,.113,.044,.01,amber)
                box(x,y,.26,.067,.012,.007,iron)
    for x in (-.032,.032):
        box(x,1,.255,.023,1.61,.032,ivory)
        box(x*2,1,.289,.025,.38,.033,iron,.004)
    box(0,1.888,0,1.37,.235,.51,jade,.012)
    box(0,1.788,.263,1.28,.018,.013,ivory)


def lunch():
    box(0,.018,0,.72,.036,.34,oak,.009)
    for x in (-.235,-.034):
        turn(x,.036,0,[(0,.051),(.025,.068),(.091,.093),(.10,.092)],ivory,16)
        turn(x,.036,0,[(.077,.091),(.085,.093)],blue,16)
        turn(x,.036,0,[(.099,.083),(.103,.083)],"a05529",16)
        for i in range(7):
            t=tau*i/7
            box(x+.052*cos(t),.145,.042*sin(t),.019,.013,.015,"719147" if i%2 else amber)
    bottle(.163,.036,.04,red,.171)
    turn(.261,.036,-.035,[(0,.045),(.117,.05)],steel)
    for i in range(7):
        box(.239+i*.007,.207,-.036+.014*cos(i),.005,.187+.01*sin(i),.005,oak)


def tea():
    box(0,.015,0,.95,.03,.274,oak,.006)
    for i in range(5):
        x=-.376+i*.187
        turn(x,.03,0,[(0,.049),(.148,.065),(.166,.065)],colors[i],12)
        turn(x,.03,0,[(.042,.055),(.09,.061)],ivory,12)
        turn(x,.03,0,[(.163,.07),(.174,.07),(.194,.056)],ivory,12)
        box(x+.019,.263,0,.009,.094,.009,red)


def market_cart():
    # Slatted wheelbarrow fruit stall with a striped canvas roll-out awning.
    for x in (-.81,.81):
        for z in (-.38,.38):
            box(x,1.13,z,.046,2.26,.046,iron)
        box(x,.38,0,.03,.052,.88,iron)
    box(0,.625,0,1.91,.10,1,iron)
    for i in range(6):
        box(0,.12+i*.088,.435,1.75,.081,.056,oak)
    for j in range(3):
        x=(j-1)*.59
        box(x,.72,0,.57,.116,.84,"815533")
        for z in (-.405,.405):
            box(x,.82,z,.573,.093,.035,oak)
        for dx in (-.27,.27):
            box(x+dx,.816,0,.036,.105,.81,oak)
        for i in range(4):
            for k in range(6):
                turn(x-.182+i*.12,.77+.016*cos(i*5+k),-.30+k*.12,
                     [(0,.033),(.044,.065),(.099,.044),(.104,.015)],[amber,"a6ba59",red][j],7)
        box(x,.867,.434,.215,.107,.015,ivory)
        box(x,.874,.445,.126,.03,.006,iron)
    for i in range(11):
        x=(i-5)*.19
        c=red if i%2==0 else ivory
        box(x,2.266,0,.19,.051,1.26,c)
        box(x,2.177,.60,.19,.16,.04,c)
    box(0,1.94,-.383,1.66,.31,.044,iron)


if __name__=="__main__":
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj,do_unlink=True)
    for name,builder in (("drinks_case",drinks),("lunch_tray",lunch),("tea_flight",tea),("fruit_stall",market_cart)):
        m.export(name,builder)
