"""Dongxiang street market. Use Blender background mode and STREET_MODEL_STAGING."""
import os
import sys
from math import sin, cos, tau, pi
from pathlib import Path
from random import Random

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import numpy as np
import build_starlight as m
from build_district_assets import molded

box, rod, lathe = m.part, m.extrusion, m.turn
paint = m.material("CargoEnamel", (.026,.195,.193), .38, .32)
steel = m.material("Stainless", (.41,.44,.43), .29,.64)
tire = m.material("RoadRubber", (.023,.022,.021), .85)
trim = m.material("CreamBinding", (.69,.57,.39), .84)
red = m.material("Reflector", (.52,.05,.021), .21)
amber = m.material("TurnSignal", (.75,.31,.046), .26)


def road_wheel(x,z,front):
    def circle(a,r,w=0):
        return x+w,.258+r*cos(a),z+r*sin(a)
    def rim(profile,mat):
        m.loft([[circle(tau*i/36,r,dx) for dx,r in profile] for i in range(37)],mat,capped=False,smooth=True)
    rim([(-.043,.176),(-.052,.205),(-.048,.24),(-.03,.255),(.03,.255),
         (.048,.24),(.052,.205),(.043,.176)],tire)
    rim([(-.043,.184),(-.047,.168),(-.032,.156),(.032,.156),(.047,.168),(.043,.184)],steel)
    rod([(x-.063,.258,z),(x+.063,.258,z)],.051 if front else .103,m.STEEL, sides=16)
    for side in (-1,1):
        for i in range(12):
            a=tau*i/12+.13*side
            rod([circle(a,.16,.019*side),circle(a+.54*side,.04,.032*side)],.004 if front else .009,steel, sides=5)
        rod([circle(0,0,.06*side),circle(0,0,.083*side)],.023,steel)
    if front:
        m.loft([[circle(-1.42+i*.121,r,dx) for dx,r in
                 [(-.074,.29),(-.057,.314),(.057,.314),(.074,.29),(.063,.28),(-.063,.28)]]
                for i in range(22)],paint,smooth=True)


def trike():
    for s in [-1,1]:
        road_wheel(s*.434,-.62,False)
        box((s*.255,.36,-.279),(.053,.081,1.59),m.STEEL,.009)
        box((s*.258,.431,.435),(.17,.047,.48),paint,.012)
        for j in range(5):
            box((s*.26,.46,.367+j*.05),(.149,.007,.021),tire,.002)
        rod([(s*.083,.258,.89),(s*.083,.63,.761),(s*.052,.95,.682)],.024,steel)
        rod([(s*.083,.275,.884),(s*.083,.497,.807)],.035,m.STEEL)
        rod([(s*.105,.918,.749),(s*.20,.918,.749)],.043,amber)
        rod([(s*.193,1.19,.68),(s*.222,1.37,.741),(s*.32,1.41,.735)],.008,m.STEEL)
        box((s*.33,1.41,.735),(.134,.086,.042),m.STEEL,.02)
        box((s*.33,1.41,.711),(.12,.071,.009),steel,.004)
        rod([(s*.215,1.19,.655),(s*.365,1.19,.611)],.022,tire)
        rod([(s*.20,1.19,.655),(s*.25,1.166,.711),(s*.344,1.166,.706)],.007,steel)
    road_wheel(0,.89,True)
    rod([(-.49,.258,-.62),(.49,.258,-.62)],.039,m.STEEL)
    box((0,.37,.27),(.36,.105,.94),paint,.023)
    box((0,.57,.30),(.392,.37,.287),paint,.027)
    molded(0,.30,[(.745,.41,.31,.035),(.79,.463,.36,.084),(.844,.402,.302,.068)],tire)
    rod([(0,.402,.74),(0,.97,.668),(0,1.13,.667)],.065,paint)
    rod([(-.244,1.19,.645),(-.16,1.19,.683),(0,1.086,.675),(.16,1.19,.683),(.244,1.19,.645)],.018,steel)
    rod([(0,.955,.704),(0,.955,.86)],.097,paint, sides=24)
    rod([(0,.955,.862),(0,.955,.874)],.083,steel, sides=24)
    rod([(0,.955,.875),(0,.955,.896)],.069,trim, sides=24)
    # Cargo box, drawer fronts, drop-side ribs, hinges and rear lamps.
    box((0,.674,-.5),(1.043,.288,1.343),paint,.016)
    box((0,.833,-.5),(1.092,.042,1.392),steel,.009)
    for s in [-1,1]:
        for y in [.543,.796]:
            box((s*.527,y,-.50),(.031,.027,1.34),steel,.005)
        for z in [-1.14,-.8,-.50,-.20,.14]:
            box((s*.527,.671,z),(.033,.24,.037),paint,.006)
        for z in [-1.0,.01]:
            box((s*.54,.552,z),(.031,.052,.105),m.STEEL,.008)
        box((s*.345,.459,-1.125),(.204,.086,.067),red,.014)
        box((s*.446,.459,-1.125),(.061,.077,.066),amber,.008)
        box((s*.432,.308,-.948),(.159,.263,.014),tire,.004)
        for z in [-1.122,.115]:
            rod([(s*.49,.845,z),(s*.49,1.94,z)],.017,steel)
            rod([(s*.49,1.64,z),(s*.49,1.935,z-(.21 if z>0 else -.21))],.011,steel)
        rod([(s*.565,1.935,-1.23),(s*.565,1.935,.213)],.014,steel)
    for z in [-1.122,-.48,.115]:
        rod([(-.56,1.936,z),(0,2.055,z),(.56,1.936,z)],.013,steel)


def fabric(name,color):
    # Faded woven acrylic with cross threads, broad bleach marks and matching relief.
    rng=np.random.default_rng(71)
    y,x=np.mgrid[0:512,0:512]/512
    weave=.027*cos_array(119*x)+.024*cos_array(103*y)+.023*cos_array(59*x+51*y)
    stain=.91+.034*cos_array(2*x+3*y)+.029*cos_array(5*x-y)+.081*rng.normal(size=x.shape)
    m.maps[name]=tuple(cloth_image(name,arr,normal) for arr,normal in
                       [(stain+weave,False),(weave,True)])
    mat=m.material(name,color,.91,pattern=name)
    mat.use_backface_culling=False
    return mat


def cos_array(a):
    return np.cos(a*tau)


def cloth_image(name,arr,normal):
    img=bpy.data.images.new(name+("Normal" if normal else "Weave"),512,512,alpha=False)
    if normal:
        img.colorspace_settings.name="Non-Color"
        gx,gy=np.gradient(arr)
        rgb=(.5+gx,.5+gy,np.ones_like(arr)*.995)
    else:
        rgb=(arr,arr,arr)
    img.pixels.foreach_set(np.stack((*rgb,np.ones_like(arr)),-1).astype('f').ravel())
    img.pack()
    return img


def canopy():
    rust=fabric("ChilliCanvas",(.43,.058,.034))
    cream=fabric("EcruCanvas",(.73,.58,.358))
    def patch(nx,ny,coord,mat):
        m.mesh([coord(i/nx,j/ny) for j in range(ny+1) for i in range(nx+1)],
               [(k,k+1,k+nx+2,k+nx+1) for j in range(ny) for i in range(nx) for k in [j*(nx+1)+i]],
               mat,smooth=True)
    def top(u,v):
        x,z=1.24*(u-.5),1.60*v-1.30
        sag=.034*sin(2*pi*v)**2
        ripple=(.006*sin(48*u+3*v)+.004*sin(116*u-8*v))*sin(pi*v)
        return x,2.084-.134*abs(2*u-1)-sag+ripple,z
    for i in range(9):
        patch(10,24,lambda u,v:top(u,(v+i)/9),rust if i%2==0 else cream)
    for side in (0,1):
        for end in (False,True):
            def edge(t,h):
                x,y,z=top(t,side) if end else top(side,t)
                fold=(side*2-1)*h*(.014+.014*sin(57*t)+.008*cos(124*t))
                return (x if end else x+fold,y-h*(.122+.052*abs(sin(pi*t*9))+.007*cos(t*50)),z+fold if end else z)
            for i in range(9):
                patch(12,6,lambda t,h:edge((t+i)/9,h),rust if end or i%2==0 else cream)
            for h in (0,1):
                rod([edge(i/108,h) for i in range(109)],.006,trim,sides=5)
    rod([top(.5,i/28) for i in range(29)],.005,trim,sides=5)


def fish():
    scales=m.material("Carp",(.20,.254,.216),.32,.27)
    fin=m.material("Fin",(.078,.091,.076),.43)
    fin.use_backface_culling=False
    belly=m.material("Belly",(.58,.60,.52),.35,.31)
    profile=[(-.14,.008,.012),(-.10,.017,.026),(-.04,.029,.053),(.033,.034,.059),(.092,.028,.047),(.14,.009,.009)]
    for s,mat in [(1,scales),(-1,belly)]:
        m.loft([[(x,s*h*sin(pi*i/8),w*cos(pi*i/8)) for i in range(9)] for x,w,h in profile],mat,smooth=True)
    for side in [-1,1]:
        rod([(.096,.012,.022*side),(.096,.012,.031*side)],.009,trim)
        rod([(.096,.012,.03*side),(.096,.012,.033*side)],.006,tire)
        m.mesh([(.065,0,.028*side),(.031,-.039,.055*side),(.0,-.031,.047*side)],[(0,1,2)],fin)
    m.mesh([(-.126,.013,0),(-.189,.049,.014),(-.172,0,.009),(-.19,-.051,.014),(-.126,-.014,0),
            (-.073,.036,0),(.02,.08,0),(.043,.051,0)],[(0,1,2,3,4),(5,6,7)],fin)


def vegetables(kind):
    rng=Random(42+kind)
    foliage=m.material("Leaf",(.052,.22,.027),.68)
    foliage.use_backface_culling=False
    heart=m.material("Lime",(.314,.493,.081),.59)
    heart.use_backface_culling=False
    colors=[(.64,.057,.012),(.84,.258,.018),(.44,.27,.119),(.046,.174,.037),(.15,.305,.053),(.119,.038,.112)]
    base=m.material("Harvest",colors[kind],.53)
    alt=m.material("Sun",tuple(c*.73 for c in colors[kind]),.63)
    # Tray envelope 54 cm x 38 cm. Irregular stacked rows above a dark liner.
    for layer in [0,1]:
        n=6-layer if kind!=4 else 4-layer
        rows=(4 if kind in (0,2) else 2)-layer
        for i in range(n):
            for j in range(rows):
                x=(i-(n-1)*.5)*(.084 if kind!=4 else .123)+rng.uniform(-.007,.007)
                z=(j-(rows-1)*.5)*(.087 if kind in (0,2) else .166)+rng.uniform(-.01,.01)
                y=layer*(.065 if kind in (0,2) else .052)+rng.uniform(.006,.022)
                mat=rng.choice((base,base,alt))
                if kind in (0,2):
                    r=rng.uniform(.036,.045)
                    lathe((x,y,z),[(0,0),(.86*r,.009),(r,r),(.8*r,r*1.49),(.34*r,r*1.71),(0,r*1.66)],mat,steps=9)
                    if kind==0:
                        lathe((x,y+r*1.65,z),[(.014,0),(.004,.006),(.002,.011)],foliage,steps=5)
                elif kind==4:
                    for k in range(9):
                        a=k*2.4
                        length=.042+.034*(k/9)
                        verts=[]
                        for b,r,w in [(0,0,.006),(.048,.02,.018),(.099,length,.037),(.129,length*1.1,.022),(.136,length,.002)]:
                            for d in [-1,0,1]:
                                verts.append((x+r*cos(a)+w*d*sin(a),y+b+.012*abs(d),z+r*sin(a)-w*d*cos(a)-b*.41))
                        m.mesh(verts,[(a,a+1,a+4,a+3) for a in range(12) if a%3!=2],heart if k<4 else foliage,smooth=True)
                else:
                    radii={1:[.003,.012,.022,.025,.017],3:[.009,.024,.023,.021,.006],5:[.004,.029,.033,.022,.012]}[kind]
                    m.loft([[(x+cos(a*tau/9)*r+.013*sin(t*.94+j),y+.03+sin(a*tau/9)*r,z+.077-t*.04)
                             for a in range(9)] for t,r in enumerate(radii)],mat,smooth=True)
                    rod([(x-.007,y+.03,z-.074),(x-.013,y+.04,z-.097)],.006,foliage,sides=5)


if __name__=="__main__":
    m.OUTPUT=Path(os.environ["STREET_MODEL_STAGING"]).resolve()
    m.OUTPUT.mkdir(parents=True,exist_ok=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj,do_unlink=True)
    for name, build in (("market_trike",trike),("market_canvas",canopy),("market_carp",fish)):
        m.export(name,build)
    for i,kind in enumerate(["tomato","carrot","potato","cucumber","greens","aubergine"]):
        m.export("market_"+kind,lambda: vegetables(i))
