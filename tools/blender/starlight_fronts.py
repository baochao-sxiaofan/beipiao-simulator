"""Seven millwork and lettering designs for Starlight storefronts."""
from math import cos, pi, sin, tau
from pathlib import Path

TITLES = ("MOON 慢摇吧", "老木烧烤 · 精酿", "邻里优选 24h", "照野咖啡",
          "ECHO 夜店", "星光量贩 KTV", "星际电玩")


def design(m, i):
    palettes = [
        ((.045,.18,.13),(.93,.65,.27)), ((.19,.081,.037),(.97,.40,.12)),
        ((.055,.34,.17),(.72,1,.83)), ((.66,.47,.27),(1,.82,.63)),
        ((.077,.073,.12),(.85,.072,.53)), ((.40,.21,.064),(1,.69,.23)),
        ((.034,.18,.22),(.11,.93,.81)),
    ]
    base, light = palettes[i]
    back = m.material(f"StoreSign_{i}",base,.52, .31 if i in (0,4,5,6) else 0,
                      "oak" if i in (1,3) else None)
    glow = m.material(f"GlowStoreAccent_{i}",light,.31,glow=.52)
    plain = m.material(f"StoreCanvas_{i}",base,.94)
    cream = m.material(f"StoreCanvasStripe_{i}",(.74,.67,.48),.90)
    for mat in (plain,cream):
        mat.use_backface_culling=False
    return back,glow,plain,cream


def fascia(m, i, material):
    back,glow,cloth,streak=design(m,i)
    if i in (0,3):
        # Fabric follows bowed transverse rafters. The front valance is an
        # independent curved strip whose hem is sewn into the side panel.
        bands=19 if i==0 else 13
        width=8.56 if i==0 else 8.55
        for band in range(bands):
            left=-width/2+band*width/bands
            step=width/bands
            rings=[]
            for k in range(10):
                t=k/9
                z=-.12+t*(1.45 if i==0 else 1.22)
                y=3.26-(.26 if i==0 else .53)*t**(1.65 if i==0 else .94)
                rings.append([(left+u*step,y+.016*cos(u*pi*2)*t,z) for u in (0,.25,.5,.75,1)])
            panel=streak if (band%4 in (0,1) if i==0 else True) else cloth
            vertices=[p for ring in rings for p in ring]
            faces=[(j,j+1,j+6,j+5) for j in range(45) if j%5!=4]
            m.mesh(vertices,faces,panel,smooth=True)
            hem=rings[-1]
            drape=[(x,y-.10-.032*sin(j*pi/4),z+.018) for j,(x,y,z) in enumerate(hem)]
            m.mesh(hem+drape,[(j,j+1,j+6,j+5) for j in range(4)],panel,smooth=True)
        for x in (-width*.49,width*.49):
            m.extrusion([(x,2.58,-.17),(x,2.67,.65),(x,2.98,1.25)],.031,m.BRASS if i==0 else m.STEEL)
    elif i == 1:
        for x in (-4.10,-2.10,0,2.10,4.10):
            m.beam((x,3.21,-.22),(x,3.06,1.45),(.067,.096),m.STEEL)
            m.beam((x,2.66,-.22),(x,3.08,1.14),(.050,.065),m.STEEL)
        for z in (.14,.55,.95,1.40):
            m.beam((-4.27,3.14-.045*z,z),(4.27,3.14-.045*z,z),(.064,.052),m.STEEL)
        for x in (-3.70,-1.86,0,1.86,3.70):
            m.extrusion([(x,3.14,1.08),(x,2.99,1.08)],.009,m.BRASS)
            m.turn((x,2.72,1.08),[(.037,0),(.127,.035),(.162,.12),(.139,.235),(.049,.27)],glow,steps=16)
            for y in (2.73,2.97):
                m.turn((x,y,1.08),[(.082,0),(.082,.021)],m.WALNUT,steps=16)
    elif i == 2:
        footprint=m.round_rect(0,.47,8.68,1.68,.17)
        m.prism(footprint,2.99,3.21,m.IVORY,radius=.032)
        m.extrusion([(-4.28,3.048,1.32),(4.28,3.048,1.32)],.036,glow)
        m.extrusion([(-4.28,3.174,1.32),(4.28,3.174,1.32)],.030,back)
    elif i == 4:
        sectors=[(-4.34,-1.85,1.52),(-1.87,1.58,1.20),(1.57,4.34,1.55)]
        for k,(l,r,d) in enumerate(sectors):
            frame=[(l,-.17),(r,-.17),(r,d-.37),(r-.39,d),(l+.37,d),(l,d-.29)]
            m.prism(frame,2.98+k*.075,3.14+k*.075,back,radius=.043)
            line=[(x,2.97+k*.075,z) for x,z in frame[2:]]
            m.extrusion(line,.027,glow,sides=8)
    elif i == 5:
        shape=m.round_rect(0,.70,8.36,1.89,.22)
        m.prism(shape,3.10,3.31,m.STONE,radius=.071)
        for x in (-3.57,3.57):
            m.turn((x,0,.93),[(.19,0),(.19,.16),(.146,.21),(.132,2.84),(.173,2.98),(.19,3.10)],m.STONE,steps=18)
            m.extrusion([(x,2.85,1.07),(x,3.10,1.07)],.025,m.BRASS)
        m.extrusion([(-4.05,3.14,1.65),(4.05,3.14,1.65)],.034,glow)
    else:
        points=[(-4.32,-.18),(4.32,-.18),(4.32,.65),(3.97,1.16),(2.8,1.16),
                (2.4,1.48),(-2.4,1.48),(-2.8,1.16),(-3.97,1.16),(-4.32,.65)]
        m.prism(points,3.03,3.20,back,radius=.025)
        m.extrusion([(x,3.02,z) for x,z in points[2:]],.030,glow)
    back_w=[7.2,8.92,9.67,6.95,8.87,8.62,8.77][i]
    sign=[(-back_w/2,.11),(back_w/2,.11),(back_w/2,.40),(-back_w/2,.40)]
    if i in (0,4,6):
        w=back_w/2
        sign=[(-w,.11),(w,.11),(w,.28),(w-.38,.44),(-w+.38,.44),(-w,.28)]
    m.prism(sign,3.42,4.21,back,radius=.04)
    if i in (0,1,3,5):
        m.extrusion([(-back_w/2+.12,4.181,.435),(back_w/2-.12,4.181,.435)],.013,m.BRASS)
    if i==5:
        for side in (-1,1):
            for dx in (.09,.19,.29):
                m.extrusion([(side*(3.86+dx),3.41,.444),(side*(3.86+dx),4.17,.444)],.013,m.BRASS)
    if i==6:
        # Actual apertures in narrow vent strip, rather than circles printed on.
        for row in range(2):
            for col in range(22):
                x=(col-10.5)*.37
                for z in (.34,.40):
                    m.extrusion([(x,3.43+row*.069,z),(x+.19,3.43+row*.069,z)],.013,m.INOX,sides=5)
    # Cast Chinese lettering pairs with a shop-specific Latin headline.
    names=("MOON",None,"24 h","Zhaoye Coffee","ECHO","KTV","ARCADE")
    chinese=("慢 摇 吧","老木烧烤 · 精酿","邻 里 优 选","照 野 咖 啡","夜 店","星 光 量 贩","星 际 电 玩")
    lettering=("Copperplate.ttc",None,"Arial Rounded Bold.ttf","Georgia.ttf",
               "Arial Black.ttf","Didot.ttc","Courier New Bold.ttf")
    if i==1:
        brush=m.bpy.data.fonts.load(str(m.ROOT/"assets/MaShanZheng-Regular.ttf"),check_existing=True)
        m.type_mesh("老木烧烤",(-1.37,3.87,.466),.75,glow,face=brush)
        m.extrusion([(1.18,3.85,.410),(1.18,3.85,.489)],.051,glow,sides=16)
        m.type_mesh("精酿",(2.54,3.87,.466),.73,glow,face=brush)
        return
    path=Path("/System/Library/Fonts/Supplemental")/lettering[i]
    face=m.bpy.data.fonts.load(str(path),check_existing=True) if path.is_file() else m.TYPEFACE
    offset=[1.15,0,1.4,0,.92,1.52,1.47][i]
    if i==3:
        m.type_mesh(names[i],(0,3.99,.466),.45,glow,face=face)
        m.type_mesh(chinese[i],(0,3.62,.466),.38,glow)
    else:
        m.type_mesh(names[i],(-offset,3.88,.467),[.60,0,.54,0,.72,.69,.57][i],glow,face=face)
        m.type_mesh(chinese[i],(offset+.67,3.86,.467),[.51,0,.49,0,.58,.52,.55][i],glow)


def blade(m,i):
    back,glow,cloth,streak=design(m,i)
    if i in (0,3):
        h,w=(.75,.48) if i==0 else (.50,.39)
        contour=[(h*cos(j*tau/32),.90+w*sin(j*tau/32)) for j in range(32)]
    else:
        h,w=[(.7,.48),(.81,.43),(.63,.52),(.5,.39),(1.04,.43),(1.45,.46),(.92,.47)][i]
        chamfer=.16 if i in (4,6) else .075
        contour=[(-h,.90-w+chamfer),(-h,.90+w-chamfer),(-h+chamfer,.90+w),(h-chamfer,.90+w),
                  (h,.90+w-chamfer),(h,.90-w+chamfer),(h-chamfer,.90-w),(-h+chamfer,.90-w)]
    m.loft([[(x,y,z) for y,z in contour] for x in (-.107,.107)],back)
    for side in (-1,1):
        points=[(side*.116,y,z) for y,z in contour]
        m.extrusion(points+[points[0]],.019,glow,sides=7)
        if i==2:
            panel=[(side*.112,y*.89,.90+(z-.90)*.88) for y,z in contour]
            face=streak
            face.use_backface_culling=False
            m.mesh(panel,[tuple(range(len(panel)))],face)
        if i==5:
            for delta in (-.07,.07):
                m.extrusion([(side*.122,-h+.17,.90-w+delta),(side*.122,h-.17,.90-w+delta)],.008,m.BRASS)
    for y in (-h*.61,h*.61):
        m.beam((0,y,0),(0,y,.58),(.086,.084),m.STEEL)
