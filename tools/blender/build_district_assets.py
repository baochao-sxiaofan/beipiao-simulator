"""Build the Bread Show, vocational district, village and Binjiang asset kits."""
import math
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import numpy as np
import build_starlight as m

from math import sin, cos, tau

p, pipe, turn = m.part, m.extrusion, m.turn


def beam(a,b,width,mat,radius=.012,group="Detail"):
    return m.beam(a,b,(width,width),mat,radius,group)

SKY = m.material("EnamelBlue", (.05, .26, .42), .47)
CREAM = m.material("IvoryStone", (.66, .68, .65), .73, pattern="stone")
RENDER = m.material("MineralRender", (.54, .57, .54), .85, pattern="plaster")
BRICK = m.material("FiredBrick", (.41, .22, .158), .85, pattern="brick")
SLATE = m.material("SlateTile", (.13, .175, .195), .69, pattern="stone")
PANE = m.material("ResidentialGlazing", (.13, .235, .267), .24, .30)
LIT_PANE = m.material("CurtainedWindow", (.48, .40, .29), .55)
CAKE = m.material("Buttercream", (.91, .77, .58), .84)
CRUST = m.material("EggWashCrust", (.64, .28, .066), .64)
CRUMB = m.material("BakedCrumb", (.81, .52, .20), .78)
BERRY = m.material("BerryRed", (.58, .05, .07), .42)
ORANGE = m.material("SafetyOrange", (.83, .19, .04), .43)
SCREEN = m.material("DisplayBacklight", (.12, .34, .43), .34, glow=.26)
WATER = m.material("ReflectingPool", (.075, .25, .28), .19, .21)
SLATE.use_backface_culling = False


def molded(x, z, sections, mat, group="Detail"):
    m.loft([[(xx, y, zz) for xx, zz in m.round_rect(x, z, w, d, rad)]
            for y, w, d, rad in sections], mat, group, smooth=True)


def wheel(x, y, z, r, width, tire=m.RUBBER):
    rings = [[(x+dx, y + radius*cos(a*tau/24), z + radius*sin(a*tau/24))
              for a in range(24)] for dx, radius in
             [(-width/2,r*.85),(-width*.32,r),(width*.32,r),(width/2,r*.85)]]
    m.loft(rings, tire, smooth=True)
    pipe([(x-width*.54,y,z),(x+width*.54,y,z)], r*.57, m.INOX, sides=16)


def wall_lamp():
    p((0,0,.024),(.19,.24,.051),m.STEEL,.021)
    pipe([(0,.015,.03),(0,.065,.14),(0,.105,.26),(0,.10,.37),(0,.075,.40)],.021,m.STEEL)
    turn((0,-.11,.40),[(.155,0),(.177,.026),(.154,.067),(.081,.128),(.023,.185)],m.STEEL, max_radius=.18, height_range=(.18,.19))
    turn((0,-.124,.40),[(0,0),(.085,0),(.126,.022)],m.GLOW, max_radius=.13, height_range=(.020,.025))


BIN_BLUE = m.material("BinBlue",(.047,.17,.255),.62,.24)
BIN_GREY = m.material("BinGrey",(.098,.123,.119),.65,.18)
HDPE_GREY = m.material("BinCharcoal",(.094,.112,.115),.58)
HDPE_GREEN = m.material("BinGreen",(.033,.23,.121),.58)
GALV = m.material("PoleSteel",(.23,.22,.186),.62,.45)
SHAFT = m.material("PoleCement",(.36,.342,.296),.89)


def sorting_bin():
    # Crisp welded rectangular steel base plinth + 4 bolt feet (sharp 2mm folded edges)
    p((0, .036, 0), (.88, .052, .38), m.STEEL, .002)
    for sx in (-.40, .40):
        for sz in (-.16, .16):
            p((sx, .008, sz), (.065, .016, .065), m.BLACK, .001)
    # Two crisp right-angle sheet-metal sorting compartments (blue 可回收 + green 其他垃圾)
    for x, color, title in [(-.198, BIN_BLUE, "可回收"), (.198, BIN_GREY, "其他垃圾")]:
        # Lower solid cabinet (below throw-in opening)
        p((x, .335, -.005), (.356, .546, .336), color, .003)
        # Back & side walls flanking the true recessed throw-in chute (y = 0.608 .. 0.742)
        p((x, .675, -.138), (.356, .134, .070), color, .002)
        for sx in (-.156, .156):
            p((x + sx, .675, .028), (.044, .134, .270), color, .002)
        # Crisp folded top cap panel above throw-in chute
        p((x, .760, -.005), (.360, .036, .344), color, .002)
        # True recessed dark interior cavity + angled chute baffle + brushed stainless rain lip
        p((x, .675, .035), (.268, .128, .225), m.BLACK, 0)
        p((x, .738, .166), (.276, .014, .024), m.INOX, .001)
        p((x, .610, .164), (.276, .012, .018), m.INOX, .001)
        # Front service door recessed relief seam + stainless key latch + foot pedal
        p((x, .335, .164), (.318, .480, .006), color, .0015)
        p((x + .128, .465, .169), (.018, .034, .008), m.INOX, .001)
        p((x, .088, .185), (.165, .018, .062), m.INOX, .0015)
        # Recessed perimeter seal, two piano hinges and formed vertical edge flutes.
        for dx in [-.162,.162]:
            p((x+dx,.335,.168),(.005,.475,.004),m.RUBBER,.001)
        for y in [.19,.48]:
            pipe([(x-.16,y-.035,.173),(x-.16,y+.035,.173)],.008,GALV)
        for i in range(4):
            p((x,.156+.019*i,.17),(.185,.007,.009),m.BLACK,.002)
    # Center stainless cigarette-butt extinguisher box between the two bins
    p((0, .795, .01), (.085, .065, .16), m.INOX, .002)
    p((0, .829, .01), (.062, .008, .12), m.BLACK, 0)
    # Crisp square steel side uprights + horizontal cross rail
    for sx in (-.415, .415):
        p((sx, .485, -.02), (.036, .89, .036), m.STEEL, .0015)
    p((0, .895, -.02), (.866, .032, .036), m.STEEL, .0015)
    # Sharp folded sheet-metal pitched rain canopy (crisp gable roof with 90-degree folded drip fascia)
    roof_prof = [
        (.910, -.235), (.940, -.235), (1.028, -.020), (.940, .195), (.910, .195),
        (.910, .180), (.932, .180), (1.012, -.020), (.932, -.220), (.910, -.220),
    ]
    m.loft([[(x, y, z) for y, z in roof_prof] for x in (-.465, .465)], GALV, smooth=False)
    for x in [-.435,.435]:
        for z in [-.14,.10]:
            beam((x,.805,-.02),(x,.955,z),.019,GALV,.002)
    for z in [-.23,.19]:
        p((0,.924,z),(.94,.018,.02),m.STEEL,.003)


def wheelie_bin(color):
    # Authentic 240L HDPE municipal wheelie bin: crisp tapered rectangular body, comb rim & reinforcement ribs
    # Rear steel axle + crisp solid rubber wheels (r = 0.100m)
    m.extrusion([(-.30, .100, -.230), (.30, .100, -.230)], .012, m.STEEL, sides=8)
    for sx in (-.278, .278):
        wheel(sx, .100, -.230, .100, .048)
    # Crisp front molded HDPE bottom wear feet
    for sx in (-.165, .165):
        p((sx, .048, .185), (.068, .096, .085), color, .003)
    # Tapered trapezoidal body (subtle 16mm injection-molded corner radius — crisp flat sides!)
    body_rings = [
        [(x, y, z) for x, z in m.round_rect(0, .018, w, d, r, steps=3)]
        for y, w, d, r in [
            (.092, .430, .445, .016),
            (.115, .445, .462, .016),
            (.835, .545, .585, .018),
            (.865, .552, .592, .016),
        ]
    ]
    m.loft(body_rings, color, smooth=False)
    # Sharp overhanging rectangular lifting collar rim (加强围边)
    rim_rings = [
        [(x, y, z) for x, z in m.round_rect(0, .018, w, d, r, steps=2)]
        for y, w, d, r in [
            (.832, .555, .596, .008),
            (.835, .592, .636, .008),
            (.892, .592, .636, .008),
            (.894, .540, .582, .008),
        ]
    ]
    m.loft(rim_rings, color, smooth=False)
    # Crisp vertical structural gusset ribs under the front & side collar lip
    for fx in (-.21, -.07, .07, .21):
        p((fx, .808, .322), (.016, .054, .024), color, .0015)
    for sx in (-.286, .286):
        for fz in (-.16, .02, .20):
            p((sx, .808, fz), (.024, .054, .016), color, .0015)
    # Domed lid, comb lip, two recessed hand grips, hinge bosses and axle shield.
    molded(0,.018,[(.897,.601,.654,.032),(.924,.601,.654,.032),
                    (.938,.558,.614,.044),(.954,.478,.539,.061)],color)
    p((0,.896,.019),(.579,.008,.632),m.RUBBER,.002)
    p((0,.927,-.354),(.48,.037,.036),color,.012)
    for sx in [-1,1]:
        p((sx*.215,.908,-.318),(.064,.069,.094),color,.014)
        pipe([(sx*.17,.923,-.353),(sx*.255,.923,-.353)],.029,color)
        pipe([(sx*.255,.923,-.353),(sx*.26,.923,-.353)],.012,GALV)
        p((sx*.162,.925,.359),(.135,.019,.056),color,.006)
        p((sx*.162,.939,.378),(.135,.019,.021),color,.004)
        for dz in [-.162,.15]:
            beam((sx*.218,.139,dz*.78),(sx*.269,.764,dz),.017,color,.004)
        pipe([(sx*.21,.105,-.23),(sx*.28,.105,-.23)],.037,m.RUBBER)
        p((sx*.232,.18,-.164),(.043,.055,.153),color,.008)
    for x in [-.193,-.142,.142,.193]:
        p((x,.953,.014),(.018,.016,.443),color,.006)
    for i in range(7):
        p(((i-3)*.029,.954,.207),(.014,.006,.061),color,.002)
    # Front stomp pedal, rubber tread and steel push linkage.
    p((0,.053,.272),(.216,.026,.078),GALV,.006)
    for i in range(6):
        p(((i-2.5)*.03,.068,.276),(.018,.009,.056),m.RUBBER,.002)
    for x in [-.091,.091]:
        pipe([(x,.049,.264),(x,.055,.068),(x,.102,-.171)],.009,GALV)


def pastry(at, kind, size=1):
    x,y,z=at
    if kind == 0:
        rings=[]
        for n in range(13):
            a=-1.38+n*.23
            r=.008+.053*sin(n*math.pi/12)**.77
            r*=1+.075*cos(n*1.8)
            rings.append([(x+size*sin(a)*(.13+r*cos(t*tau/12)),
                           y+size*(.06+r*sin(t*tau/12)),
                           z+size*(.11*cos(a)+r*cos(a)*cos(t*tau/12)))
                          for t in range(12)])
        m.loft(rings,CRUST,smooth=True)
    elif kind == 1:
        rings=[[(x+size*dx,y+size*(.064+r*sin(i*tau/12)),z+size*r*cos(i*tau/12))
                 for i in range(12)] for dx,r in [(-.18,.011),(-.157,.045),(-.085,.054),
                                                  (.08,.057),(.161,.048),(.183,.014)]]
        m.loft(rings,CRUST,smooth=True)
        for dx in [-.09,0,.086]:
            pipe([(x+size*(dx-.018),y+size*.109,z-size*.028),
                  (x+size*(dx+.018),y+size*.117,z+size*.028)],.005*size,CRUMB)
    elif kind == 2:
        shape=[(-.079,0),(.079,0),(.083,.091),(.082,.13),(.041,.16),
               (-.041,.16),(-.082,.13),(-.083,.091)]
        rings=[[(x+size*dx*k,y+size*dy*k,z+size*dz) for dx,dy in shape]
               for dz,k in [(-.090,.91),(-.075,1),(.08,1),(.092,.92)]]
        m.loft(rings,CRUST,smooth=True)
        m.mesh([(x+size*dx*.83,y+size*(.01+dy*.86),z+size*.0922) for dx,dy in shape],
               [tuple(range(len(shape)))],CRUMB)
    else:
        turn((x,y,z),[(.079*size,0),(.079*size,.045*size),(.075*size,.06*size),
                         (.063*size,.071*size)],CAKE)
        turn((x,y+.022*size,z),[(.080*size,0),(.080*size,.010*size)],CRUST)
        for dx in [-.032,.033]:
            turn((x+dx*size,y+.068*size,z),[(.018*size,0),(.014*size,.019*size),(0,.026*size)],BERRY,steps=9)


def bakery_case():
    molded(0,.01,[(0,2.61,.65,.11),(.15,2.64,.69,.11),(.45,2.72,.72,.13),
                   (.55,2.74,.71,.12)],m.WALNUT)
    profile=[(.55,.34),(.77,.347),(.95,.329),(1.13,.269),(1.24,.143),(1.27,-.02),(1.27,-.31)]
    p((0,.555,0),(2.77,.042,.73),m.BRASS,.013)
    m.mesh([(x,y,z) for x in (-1.33,1.33) for y,z in profile],
           [(i,i+len(profile),i+len(profile)+1,i+1) for i in range(len(profile)-1)],m.GLASS,
           smooth=True)
    for sx in [-1.33,1.33]:
        pipe([(sx,y,z) for y,z in profile],.016,m.BRASS)
        m.mesh([(sx,y,z) for y,z in [*profile,(.55,-.31)]],
               [tuple(range(len(profile)+1))],m.GLASS)
    pipe([(-1.33,1.271,-.30),(1.33,1.271,-.30)],.014,m.BRASS)
    for tier,(y,z) in enumerate([(.59,.11),(.82,.028),(1.046,-.085)]):
        p((0,y,z),(2.60,.027,.32),m.OAK,.012)
        pipe([(-1.27,y+.01,z+.151),(1.27,y+.01,z+.151)],.009,m.GLOW)
        for i in range(8):
            pastry((-1.116+i*.319,y+.019,z-.01),(i+2*tier)%4,.74)
    for x in [-1.27,1.27]:
        beam((x,.575,-.275),(x,1.26,-.275),.029,m.BRASS)


def stocked_shelf(bakery=False):
    for x in [-1.10,-.36,.36,1.10]:
        p((x,1.01,-.18),(.036,2.02,.37),m.OAK,.009)
    p((0,1.01,-.362),(2.22,2.01,.026),m.WALNUT,.006)
    for j in range(5):
        y=.14+j*.427
        p((0,y,-.18),(2.21,.034,.38),m.OAK,.009)
        if bakery:
            for k in range(8):
                pastry((-1.01+k*.288,y+.022,-.15),(k+j)%3,.72)
        else:
            for k in range(31):
                x=-1.053+k*.069
                if abs(abs(x)-.36)<.045 or (k+4*j)%11==5:
                    continue
                h=.21+.092*((k*11+j*17)%7)/6
                color=[SKY,m.WALNUT,BRICK,m.GREEN,CREAM,m.PAPER][(k+3*j)%6]
                p((x,y+.023+h/2,-.17-(k%3)*.012),(.045+.012*(k%2),h,.23),color,.008)
                if k%2:
                    p((x,y+.06,-.052-(k%3)*.012),(.032,.023,.003),m.PAPER,.001)
    p((0,2.01,-.18),(2.27,.066,.40),m.OAK,.013)


def showcase():
    molded(0,0,[(0,2.04,.52,.043),(.11,2.08,.53,.048),(.44,2.10,.55,.045)],m.STEEL)
    for x in [-1.0,1.0]:
        p((x,.765,0),(.018,.61,.53),m.GLASS,0)
        for z in [-.254,.254]:
            beam((x,.44,z),(x,1.082,z),.028,m.INOX)
    p((0,.757,.266),(2.0,.61,.011),m.GLASS,0)
    p((0,1.075,0),(2.04,.013,.555),m.GLASS,0)
    for j in range(2):
        y=.49+j*.285
        p((0,y,0),(2.04,.025,.53),m.INOX,.012)
        for i in range(9):
            x=-.87+i*.218
            z=(i%2)*.09-.08
            pipe([(x,y+.023,z-.064),(x,y+.095,z+.059)],.031,m.BLACK,sides=5)
            for material, offset, w, dep in [(m.BLACK,0,.091,.17),(SCREEN,.006,.074,.146)]:
                v=[(x+dx,y+.052+dz*.52+offset,z+dz)
                   for dx,dz in [(-w/2,-dep/2),(w/2,-dep/2),(w/2,dep/2),(-w/2,dep/2)]]
                m.mesh(v,[(0,1,2,3)],material,bevel=.003)


def gym_machine(kind):
    if kind == "treadmill":
        molded(0,-.09,[(.055,.75,1.70,.12),(.095,.85,1.83,.13),(.191,.83,1.85,.15),
                       (.225,.66,1.69,.14)],m.STEEL)
        molded(0,-.16,[(.206,.583,1.52,.076),(.236,.592,1.55,.082)],m.RUBBER)
        molded(0,.633,[(.194,.721,.427,.093),(.286,.695,.376,.124),(.318,.45,.29,.12)],m.BLACK)
        for x in [-.345,.345]:
            pipe([(x,.19,.62),(x,.55,.65),(x,1.02,.50),(x,1.14,.30),(x,1.14,-.32)],.042,m.STEEL)
            pipe([(x,1.14,.06),(x,1.14,-.30)],.051,m.RUBBER)
        beam((-.346,1.147,.36),(.346,1.147,.36),.061,m.INOX)
        p((0,1.26,.35),(.54,.23,.12),m.BLACK,.059)
        p((0,1.279,.281),(.396,.145,.019),SCREEN,.021)
    elif kind == "elliptical":
        for z in [-.73,.69]:
            pipe([(-.39,.067,z),(.39,.067,z)],.052,m.STEEL)
        for x in [-.27,.27]:
            pipe([(x,.10,-.73),(x,.14,.53),(x,.37,.70)],.043,m.STEEL)
            wheel(x*.47,.37,.59,.29,.134,m.BLACK)
            pipe([(x,.26,-.6),(x,.42,.45),(x,1.34,.39),(x*1.17,1.70,.20)],.035,m.INOX)
            pipe([(x*1.17,1.70,.20),(x*1.23,1.81,.14)],.046,m.RUBBER)
            p((x,.26,-.43),(.19,.075,.43),m.RUBBER,.031)
        pipe([(0,.31,.63),(0,1.28,.57),(0,1.40,.31)],.055,m.STEEL)
        p((0,1.43,.28),(.32,.169,.11),m.BLACK,.044)
        p((0,1.44,.218),(.23,.098,.017),SCREEN,.014)
    elif kind == "gantry":
        for x in [-.78,.78]:
            p((x,.055,0),(.39,.11,.89),m.STEEL,.037)
            pipe([(x,.11,-.24),(x,2.17,-.24),(x,2.28,-.14),(x,2.28,.30)],.054,m.STEEL)
            for dx in [-.12,.12]:
                beam((x+dx,.15,.08),(x+dx,2.18,.08),.036,m.INOX)
            for i in range(10):
                p((x,.182+i*.053,.08),(.31,.044,.329),m.RUBBER,.013)
            for y in [.76,1.94]:
                wheel(x,y,.23,.09,.049,m.BLACK)
            pipe([(x,1.94,.31),(x,1.39,.31),(x*.83,1.23,.42)],.008,m.INOX)
            pipe([(x*.87,1.18,.42),(x*.70,1.13,.43),(x*.84,1.28,.43)],.023,m.RUBBER)
        pipe([(-.78,2.28,-.14),(-.56,2.33,-.14),(.56,2.33,-.14),(.78,2.28,-.14)],.056,m.STEEL)
        pipe([(-.56,2.26,.34),(-.37,2.19,.42),(.37,2.19,.42),(.56,2.26,.34)],.032,m.INOX)
    else:
        for x in [-.93,.93]:
            pipe([(x,.063,-.27),(x,.063,.37),(x,.84,-.02)],.046,m.STEEL)
        for j in range(2):
            y=.31+j*.33
            z=.12-j*.15
            p((0,y,z),(2.02,.059,.33),m.STEEL,.022)
            for i in range(6):
                x=-.837+i*.335
                r=.066+i*.006
                pipe([(x-.121,y+r,z),(x+.121,y+r,z)],.023,m.INOX)
                for dx in [-.102,.102]:
                    pipe([(x+dx-.029,y+r,z),(x+dx+.029,y+r,z)],r,m.RUBBER,sides=6)


def gym_entry():
    for i in range(1,4):
        x=(i-1)*1.84-.91
        m.window(x,1.56,0,1.82,2.66,m.GLASS,"Facade")
        p((x,1.07,.006),(1.77,.076,.008),CREAM,.003)
        p((x,1.006,.009),(1.78,.017,.009),ORANGE,.003)
    for x in [-3.67,-1.85,3.67]:
        p((x,1.64,.028),(.127,2.84,.198),m.STEEL,.019)
    beam((-3.68,3.04,.025),(3.67,3.04,.025),.14,m.STEEL)
    m.window(-2.76,2.77,-.092,1.74,.43,m.GLASS,"Facade")
    p((-2.76,2.494,.055),(1.91,.085,.31),m.INOX,.024)
    pipe([(-3.50,2.452,.151),(-2.03,2.452,.151)],.014,m.GLOW)


def masonry_floor(width, depth, high, wall, layout=0, group="Shell", residence=False):
    """A window band, with actual cutouts, crisp aluminum sliding sashes and inset glazing."""
    lower=high*(.31 if residence else .26)
    upper=high*.80
    trim=high*.058
    p((0,trim/2,-depth/2),(width+.115,trim,depth+.16),CREAM,.004,group)
    for side in range(4):
        fw, offset = (width,depth/2) if side%2==0 else (depth,width/2)
        a=side*math.pi/2
        def face(x, y, reach=0):
            return (x*cos(a)+(offset+reach)*sin(a), y,
                    -x*sin(a)+(offset+reach)*cos(a)-depth/2)
        def strip(x0,x1,y0,y1,material,thickness=.152,reach=0,rad=.002):
            at=face((x0+x1)/2,(y0+y1)/2,reach)
            w,h=x1-x0,y1-y0
            p(at,(w,h,thickness) if side%2==0 else (thickness,h,w),material,rad,group)
        edge=fw/2-.08 if side%2 else fw/2+.055
        strip(-edge,edge,trim,lower,wall,rad=.003)
        strip(-edge,edge,upper,high,wall,rad=.003)
        count=(4 if fw>9 else 3) if residence else (3 if layout==2 else 2)
        step=(2*edge-.34)/count
        last=-edge
        for i in range(count):
            x=-edge+.17+(i+.5)*step
            w=step*(.77 if residence else [.66,.45,.68][(i+layout)%3])
            strip(last,x-w/2,lower,upper,wall,rad=.003)
            # Crisp recessed glazing + upper transom bar + twin offset aluminum sliding sashes
            pane_mat = LIT_PANE if (i+side+layout)%7==0 else PANE
            strip(x-w/2+.024,x+w/2-.024,lower+.024,upper-.024,pane_mat,.016,-.078,rad=0)
            # Outer perimeter frame (sharp 2mm architectural aluminum)
            for xx in [x-w/2+.018,x+w/2-.018]:
                strip(xx-.018,xx+.018,lower,upper,m.STEEL,.068,-.042,rad=.0015)
            for y in [lower+.018,upper-.018]:
                strip(x-w/2,x+w/2,y-.018,y+.018,m.STEEL,.072,-.040,rad=.0015)
            # Upper transom rail + inner sliding sash stiles (crisp right-angle aluminum)
            transom_y = lower + (upper - lower) * .72
            strip(x-w/2+.036,x+w/2-.036,transom_y-.014,transom_y+.014,m.INOX,.052,-.048,rad=.0012)
            strip(x-.015,x+.015,lower+.032,transom_y-.012,m.INOX,.034,-.054,rad=.0012)
            strip(x-w/2+.036,x+.012,lower+.032,lower+.054,m.INOX,.026,-.046,rad=.001)
            strip(x-.012,x+w/2-.036,lower+.032,lower+.054,m.INOX,.026,-.062,rad=.001)
            # Sharp concrete drip sill
            strip(x-w/2-.060,x+w/2+.060,lower-.042,lower+.006,CREAM,.20,.095,rad=.0025)
            if side==0 and (residence or i==0):
                reach=.41 if residence else .145
                height=lower+.39 if residence else upper-.03
                if residence:
                    strip(x-w/2-.089,x+w/2+.089,lower-.064,lower+.020,CREAM,.68,.26,rad=.003)
                    strip(x-w/2-.04,x+w/2+.04,lower+.065,height-.022,PANE,.018,reach+.12,rad=0)
                    reach+=.12
                    strip(x-w/2-.02,x+w/2+.02,height-.016,height+.016,m.STEEL,.032,reach,rad=.0015)
                else:
                    # Crisp welded square-tube stainless security cage (防盗网)
                    for k in range(5):
                        xx=x-w*.42+k*w*.21
                        strip(xx-.007,xx+.007,lower+.03,height,m.INOX,.014,reach,rad=.001)
                    for ry in [lower+.03, (lower+height)*.5, height]:
                        strip(x-w/2-.01,x+w/2+.01,ry-.008,ry+.008,m.INOX,.016,reach,rad=.001)
                    for sx in [x-w/2-.008, x+w/2+.008]:
                        for ry in [lower+.03, height]:
                            strip(sx-.008,sx+.008,ry-.008,ry+.008,m.INOX,reach+.03,reach*.5,rad=.001)
            last=x+w/2
        strip(last,edge,lower,upper,wall,rad=.003)


def roof(w, d, rise, tile=True, group="Detail"):
    covering = SLATE if tile else m.CANOPY
    for side in [-1,1]:
        half=d/2
        slope=[(-w/2,0,side*half),(w/2,0,side*half),(w/2,rise,0),(-w/2,rise,0)]
        m.mesh(slope,[(0,1,2,3) if side>0 else (3,2,1,0)],covering,group)
        count=round(w/(.30 if tile else .19))
        for j in range(count+1):
            x=w*(j/count-.5)
            if tile:
                for k in range(4):
                    t=k/4
                    pipe([(x,rise*(1-t)+.039,side*half*t),
                          (x,rise*(.736-t)+.061,side*half*(t+.264))],.042,covering,group,sides=6)
            else:
                pipe([(x,rise+.043,0),(x,.043,side*half)],.022,m.INOX,group,sides=5)
        beam((-w/2,-.017,side*half),(w/2,-.017,side*half),.095,m.STEEL,.012,group)
    pipe([(-w/2,rise+.03,0),(w/2,rise+.03,0)],.067,covering,group,sides=12)


def metal_lean():
    span=2.5
    def height(z):
        return (.5-.2*z)*.78
    p((0,-.035,2.47),(5.02,.08,.096),m.STEEL,.019)
    count=44
    for side in [-1,1]:
        m.mesh([(-span, height(side*span),side*span), (span,height(side*span),side*span),
                (span,.390,0),(-span,.390,0)],[(0,1,2,3)],m.CANOPY,"Shell")
    for i in range(count+1):
        x=(i/count-.5)*5
        r=.022 if i%8 else .034
        pipe([(x,height(-span)+.029,-span),(x,height(span)+.029,span)],r,
             m.INOX if i%8==0 else m.CANOPY,"Shell",sides=6)
    for x in [-span,span]:
        beam((x,height(-span),-span),(x,height(span),span),.066,m.STEEL,group="Shell")


def village_stool(mat):
    molded(0,0,[(.386,.276,.262,.047),(.423,.351,.328,.061),(.465,.343,.32,.071),
                (.474,.285,.261,.070)],mat)
    for x in [-1,1]:
        for z in [-1,1]:
            pipe([(x*.147,.016,z*.143),(x*.135,.232,z*.130),(x*.101,.404,z*.099)],.027,mat,sides=6)
        pipe([(x*.14,.161,-.125),(x*.14,.161,.125)],.017,mat,sides=6)


def estate_fence():
    # Local x covers 3 metres. The next bay owns the far end post.
    molded(-1.5,0,[(0,.45,.46,.046),(.12,.44,.46,.05),(.24,.39,.40,.04),
                   (2.30,.35,.35,.041),(2.36,.47,.46,.056),(2.45,.43,.43,.062)],CREAM)
    p((0,.19,0),(3.0,.38,.31),CREAM,.036)
    for y in [.60,1.91]:
        beam((-1.47,y,0),(1.51,y,0),.051,m.STEEL)
    for j in range(11):
        x=-1.22+j*.246
        pipe([(x,.39,0),(x,2.25,0)],.018,m.STEEL)
        turn((x,2.23,0),[(.032,0),(0,.062)],m.BRASS,steps=7)
    for x in [-.74,0,.74]:
        for sign in [-1,1]:
            pipe([(x+sign*(.075+.109*cos(a*tau/16)),1.22+.218*sin(a*tau/16),.002)
                  for a in range(17)],.015,m.STEEL)

def ground_shell(wall=RENDER):
    # Open vestibule module. Side piers are separate so the opening can match each building.
    molded(0,-2.5,[(0,5,5,.027),(.18,5,5,.027),(2.50,5,5,.031)],wall,"Shell")


def produce():
    for x,y,z in [(-.23,0,0),(.23,0,.035),(.0,.21,-.24)]:
        molded(x,z,[(y,.38,.30,.035),(y+.14,.41,.33,.044)],m.OAK)
        for i in range(10):
            xx=x+(i%4-1.5)*.086
            zz=z+(i//4-1)*.087
            r=.035+(i*7%4)*.004
            mat=[m.LEAF,ORANGE,BERRY][(i+(0 if x<0 else 2))%3]
            turn((xx,y+.128,zz),[(.012,0),(r,.013),(r*.83,.046),(.004,.063)],mat,steps=9)
        for dx in [-.183,.183]:
            pipe([(x+dx,y+.083,z-.11),(x+dx,y+.083,z+.11)],.018,m.WALNUT)


def cargo_trike():
    for x in [-.48,.48]:
        wheel(x,.265,-.64,.253,.125)
    wheel(0,.265,.89,.253,.115)
    molded(0,-.45,[(.28,.91,1.36,.054),(.42,1.02,1.42,.064),(.71,1.03,1.42,.064)],m.COLORS[6])
    molded(0,-.45,[(.72,1.07,1.46,.065),(.783,1.06,1.46,.066)],m.INOX)
    pipe([(0,.38,-.52),(0,.39,.21),(0,.50,.52),(0,.92,.77),(0,1.11,.78)],.061,m.COLORS[6])
    pipe([(-.34,1.245,.69),(-.16,1.23,.76),(0,1.14,.78),
          (.16,1.23,.76),(.34,1.245,.69)],.022,m.STEEL)
    molded(0,.28,[(.81,.26,.35,.092),(.875,.36,.46,.10),(.923,.31,.39,.11)],m.RUBBER)
    for x in [-.08,.08]:
        pipe([(x,.27,.89),(x,.62,.81),(x*.4,.82,.77)],.025,m.INOX)
    pipe([(0,.83,.83),(0,.83,.95)],.082,m.GLOW,sides=16)
    for x in [-.46,.46]:
        pipe([(x,.8,-1.03),(x,1.92,-1.03),(x,1.92,.15),(x,.8,.15)],.027,m.STEEL)
    p((0,1.95,-.45),(1.13,.044,1.31),m.CANOPY,.019)


def powerpole(high=False):
    # Tapered spun-concrete shaft and patched foot, zinc straps with through bolts.
    shaft=[(.127,0),(.118,.32),(.065,4.93)]
    if high:
        shaft += [(.061,6.81),(.058,6.93)]
        for y in [5.2,6.44]:
            turn((0,y,0),[(.071,0),(.071,.049)],GALV)
        p((0,6.47,0),(.067,.059,1.17),GALV,.004)
        for z in [-.42,.42]:
            beam((0,6.09,0),(0,6.45,z),.027,GALV,.002)
            pipe([(0,6.45,z),(0,6.677,z)],.018,m.STEEL)
            for i in range(3):
                turn((0,6.516+.047*i,z),[(.041,0),(.069,.012),(.065,.024),(.034,.047)],m.CERAMIC,steps=12)
    else:
        shaft += [(.061,4.965)]
    turn((0,0,0),shaft,SHAFT,steps=24)
    turn((0,0,0),[(.166,0),(.159,.048),(.129,.076)],SHAFT,steps=18)
    for y in [.79,2.39,2.71,3.21,3.82,4.07,4.55]:
        r=.132-.0115*y
        turn((0,y,0),[(r,0),(r,.044)],GALV)
        p((r,y+.022,0),(.048,.036,.036),GALV,.002)
        pipe([(r+.011,y+.022,-.031),(r+.011,y+.022,.031)],.009,m.STEEL,sides=6)
    for y in [3.83,4.56]:
        p((0,y,-.086),(1.07,.064,.034),GALV,.003)
        p((0,y+.027,-.114),(1.07,.014,.071),GALV,.002)
        for x in [-.42,0,.42]:
            pipe([(x,y-.041,-.118),(x,y+.19,-.118)],.014,m.STEEL)
            profile=[(.026,0),(.033,.026)]
            for k in range(3):
                profile += [(.053,.031+k*.037),(.051,.045+k*.037),(.03,.054+k*.037)]
            turn((x,y+.041,-.118),profile,m.CERAMIC,steps=12)
        for side in [-1,1]:
            beam((0,y-.237,-.085),(side*.392,y,-.085),.024,GALV,.002)
            pipe([(side*.42,y+.18,-.118),(side*.46,y+.123,-.014),
                  (side*.4,y+.03,.06),(side*.21,y,.05),(0,y+.031,.06)],.009,m.RUBBER)
    pipe([(0,4.10,.066),(0,4.19,.24),(0,4.42,.58),(0,4.52,.83),(0,4.52,1.06)],.024,GALV)
    pipe([(0,3.86,.063),(0,4.37,.65),(0,4.48,.83)],.012,GALV)
    turn((0,4.37,1.06),[(.197,0),(.213,.015),(.215,.026),(.146,.095),(.065,.119),(.046,.157)],GALV)
    turn((0,4.365,1.06),[(.208,0),(.208,.013)],m.STEEL)
    # Weather hood and hinged fibre termination box with downward cable glands.
    p((.219,2.959,0),(.332,.483,.23),GALV,.015)
    p((.223,2.961,.124),(.317,.458,.027),m.STEEL,.006)
    p((.223,2.961,.14),(.298,.435,.015),GALV,.005)
    p((.216,3.205,.023),(.378,.022,.31),m.STEEL,.005)
    for k in range(5):
        p((.177,2.82+k*.016,.153),(.117,.008,.014),m.STEEL,.002)
    p((.335,2.96,.159),(.017,.072,.017),m.BLACK,.003)
    for i in range(4):
        x=.108+i*.065
        turn((x,2.687,0),[(.018,0),(.019,.038)],m.RUBBER,steps=8)
        pipe([(x,2.7,0),(x,2.54-i*.041,.017),(.114,2.48-i*.041,.048),
              (.026,2.59,.108),(.022,3.39,.106),(0,3.8,.076)],.008,m.RUBBER,sides=6)
    for i in range(3):
        pipe([(-.21+.181*cos(k*tau/24),3.38+.199*sin(k*tau/24),.04+i*.022)
              for k in range(25)],.012,m.RUBBER,sides=6)
    pipe([(-.212,3.573,.054),(-.244,3.74,.012),(-.427,3.984,-.113)],.011,m.RUBBER)
    pipe([(-.245,3.185,.053),(-.24,3.073,.055),(-.076,2.77,.088),(.16,2.66,0)],.01,m.RUBBER)


def column(x,z,y,h,r,mat=CREAM):
    turn((x,y,z),[(r*1.31,0),(r*1.31,.06*h),(r,.085*h),(.86*r,.84*h),
                   (r,.91*h),(1.26*r,h)],mat, group="Columns", steps=20,
         max_radius=.14*h, height_range=(2.6,5.1))
    for k in range(12):
        a=k*tau/12
        pipe([(x+.97*r*cos(a),y+.09*h,z+.97*r*sin(a)),
              (x+.85*r*cos(a),y+.83*h,z+.85*r*sin(a))],.051*r,mat,sides=5)


def luxury_gate():
    for x in [-6.75,-3.82,3.82,6.75]:
        molded(x,0,[(0,1.41,1.52,.071),(.34,1.39,1.51,.072),
                     (.47,1.16,1.33,.061),(.54,1.08,1.27,.059)],CREAM)
        for dx in [-.26,.26]:
            column(x+dx,0,.54,4.68,.24)
        molded(x,0,[(5.18,1.29,1.45,.065),(5.34,1.35,1.54,.065),
                     (5.43,1.48,1.61,.074),(5.51,1.44,1.56,.067)],CREAM)
    molded(0,0,[(5.38,14.88,1.83,.09),(5.52,15.02,1.94,.09),
                 (6.18,14.94,1.96,.10),(6.27,15.21,2.13,.10)],CREAM)
    molded(0,0,[(6.27,9.42,1.90,.10),(6.50,8.73,1.65,.17),
                 (6.69,7.52,1.46,.26)],CREAM)
    p((0,5.883,1.003),(6.0,.67,.082),m.DARK,.069)
    for x in [-5.28,5.28]:
        for i in range(12):
            dx=(i-5.5)*.138
            top=1.63+.24*(1-(dx/.83)**2)
            pipe([(x+dx,.29,0),(x+dx,top,0)],.017,m.STEEL)
            turn((x+dx,top,0),[(.034,0),(0,.068)],m.BRASS,steps=8)
        for y in [.37,1.37]:
            beam((x-.83,y,0),(x+.83,y,0),.053,m.STEEL)


def fountain():
    turn((0,0,0),[(1.17,0),(1.29,.10),(1.3,.20),(1.29,.32),(1.33,.40),
                   (1.23,.44),(1.11,.40),(1.10,.30)],CREAM,steps=36)
    turn((0,.315,0),[(1.15,0),(1.081,.006),(0,.006)],WATER,steps=36)
    turn((0,.30,0),[(.28,0),(.265,.077),(.17,.16),(.105,.42),(.16,.57),
                    (.40,.69),(.43,.73),(.37,.78)],CREAM,steps=28)
    turn((0,1.0,0),[(.418,0),(.386,.014),(0,.017)],WATER,steps=24)
    for k in range(7):
        a=k*tau/7
        pipe([(cos(a)*r,y,sin(a)*r) for r,y in [(.13,1.06),(.33,1.28),(.56,1.31),
                                                 (.78,1.14),(1.013,.38)]],.011,WATER,sides=6)


def pavilion():
    molded(0,0,[(0,4.34,3.78,.32),(.09,4.42,3.87,.33),(.22,4.10,3.54,.26),
                 (.31,3.97,3.45,.22)],CREAM)
    for x in [-1.65,1.65]:
        for z in [-1.35,1.35]:
            column(x,z,.30,2.64,.13)
        beam((x,2.94,-1.96),(x,2.94,1.96),.162,m.STEEL)
        beam((x,.85,-1.35),(x,.85,1.35),.088,m.STEEL)
        for i in range(10):
            z=-1.30+i*.288
            pipe([(x,.31,z),(x,.85,z)],.015,m.STEEL)
    for z in [-1.35,1.35]:
        beam((-1.82,2.94,z),(1.82,2.94,z),.17,m.STEEL)
    raise_roof((0,2.96,0),4.54,3.88,.85)


def raise_roof(at,w,d,rise,tile=True):
    previous=set(bpy.data.objects)
    roof(w,d,rise,tile,"Roof")
    for obj in set(bpy.data.objects)-previous:
        obj.location+=m.point(at)


def tower_segment():
    for k in range(4):
        previous=set(bpy.data.objects)
        masonry_floor(12.6,14.2,3.0,CREAM,k,residence=True)
        for obj in set(bpy.data.objects)-previous:
            obj.location+=m.point((0,3*k,7.1))
    for s in [-1,1]:
        for x in [-5.96,5.96]:
            p((x,6,6.93*s),(.363,12,.475),CREAM,.051,"Shell")


def tower_lobby():
    molded(0,0,[(0,12.6,14.2,.24),(.26,12.66,14.25,.26),
                 (.48,12.44,14.07,.25)],CREAM,"Shell")
    molded(0,0,[(.44,11.84,13.48,.29),(5.36,11.82,13.47,.29)],PANE,"Shell")
    molded(0,0,[(5.26,12.6,14.2,.30),(5.45,12.71,14.29,.30),
                 (5.63,12.7,14.28,.29),(5.80,12.48,14.1,.29)],CREAM,"Shell")
    for side in [-1,1]:
        for i in range(6):
            x=(i-2.5)*1.98
            column(x,6.88*side,.42,4.92,.16)
            column(6.00*side,x,.42,4.92,.15)
    p((0,3.33,7.24),(4.25,.17,1.77),m.STEEL,.077)
    pipe([(-1.94,3.23,7.93),(1.94,3.23,7.93)],.024,m.GLOW)


def tower_crown():
    for y,w,d,h in [(0,12.7,14.2,.29),(.29,11.92,13.44,.21),(.50,9.2,10.7,.70),
                     (1.20,8.82,10.34,.35),(1.55,8.25,9.8,.73),(2.28,8.46,10.02,.17)]:
        molded(0,0,[(y,w-.04,d-.04,.19),(y+.04,w,d,.21),(y+h,w-.08,d-.08,.19)],CREAM,"Shell")
    for side in [-1,1]:
        pipe([(-6.22,.336,6.88*side),(6.22,.336,6.88*side)],.034,m.GLOW,"Shell")


def villa():
    for k,(y,w,d,h) in enumerate([(0,8.3,7.4,3.12),(3.12,7.92,7.11,2.44),(5.56,7.41,6.68,2.35)]):
        previous=set(bpy.data.objects)
        masonry_floor(w,d,h,CREAM,k,residence=True)
        for obj in set(bpy.data.objects)-previous:
            obj.location+=m.point((0,y,d/2))
    molded(0,3.81,[(0,4.33,1.56,.14),(.13,4.36,1.59,.14),
                    (.28,4.18,1.45,.14)],CREAM)
    for x in [-1.89,1.89]:
        column(x,4.21,.28,2.72,.16)
    p((0,3.08,3.81),(4.42,.20,1.67),CREAM,.06)
    raise_roof((0,7.90,0),8.08,7.52,1.41)
    p((2.32,9.02,-.83),(.49,1.20,.57),CREAM,.04)
    p((2.32,9.64,-.83),(.61,.125,.66),SLATE,.027)


def school_arc_band():
    # Unit height. The game scales only the vertical axis to match its spandrel bands.
    radii=(6.017,6.40)
    vertices=[(-r*cos(i*tau/128),y,r*sin(i*tau/128))
              for i in range(33) for r,y in [(radii[0],0),(radii[1],0),
                                             (radii[1],1),(radii[0],1)]]
    faces=[(4*i+j,4*(i+1)+j,4*(i+1)+(j+1)%4,4*i+(j+1)%4)
           for i in range(32) for j in range(4)]
    faces.extend([(3,2,1,0),(128,129,130,131)])
    m.mesh(vertices,faces,CREAM,"Shell",smooth=False)


def school_portico():
    for x in [-2.3,2.3]:
        column(x,0,0,3.48,.18)
    molded(0,.035,[(3.43,5.05,.88,.17),(3.60,5.13,.94,.15),
                    (3.71,5.05,.88,.15)],CREAM)
    pipe([(-2.32,3.457,.355),(2.32,3.457,.355)],.022,m.GLOW)


def river_stone():
    mat = m.material("RiverLimestone", (.55,.57,.56), .78)
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    shader = nodes.get("Principled BSDF")
    folder = m.ROOT / "street/textures/pbr"
    for suffix, target in [("base", "Base Color"), ("normal", "Normal"), ("orm", "Roughness")]:
        node = nodes.new("ShaderNodeTexImage")
        node.image = bpy.data.images.load(str(folder / ("paving_" + suffix + ".png")), check_existing=True)
        if suffix == "normal":
            node.image.colorspace_settings.name = "Non-Color"
            normal = nodes.new("ShaderNodeNormalMap")
            normal.inputs["Strength"].default_value = .62
            links.new(node.outputs["Color"], normal.inputs["Color"])
            links.new(normal.outputs["Normal"], shader.inputs[target])
        elif suffix == "orm":
            node.image.colorspace_settings.name = "Non-Color"
            channels = nodes.new("ShaderNodeSeparateColor")
            links.new(node.outputs["Color"], channels.inputs["Color"])
            links.new(channels.outputs["Green"], shader.inputs[target])
        else:
            links.new(node.outputs["Color"], shader.inputs[target])
            node.image.colorspace_settings.name = "sRGB"
    return mat


RIVER_STONE = river_stone()


def rail_post():
    molded(0,0,[(0,.29,.29,.036),(.06,.29,.29,.036),(.12,.245,.245,.028),
               (.78,.232,.232,.027),(.83,.272,.272,.036),(.895,.285,.285,.037),
               (.935,.231,.231,.029)],RIVER_STONE)
    turn((0,.938,0),[(.086,0),(.101,.025),(.088,.055),(.056,.078),
                    (.017,.103),(0,.115)],RIVER_STONE,steps=24,max_radius=.11)
    for side in [-1,1]:
        for x in [-.058,0,.058]:
            pipe([(x,.20,.115*side),(x,.54,.115*side),(x,.70,.117*side)],
                 .006,CREAM,sides=6)


def rail_panel():
    for y in [.29,.66]:
        p((0,y,0),(2.0,.074,.138),RIVER_STONE,.022)
    for x in [-.96,-.52,0,.52,.96]:
        p((x,.475,0),(.052,.33,.114),RIVER_STONE,.014)
    for center in [-.73,-.26,.26,.73]:
        outline = [(center + .118 * cos(tau*k/24), .474 + .121 * sin(tau*k/24),0)
                   for k in range(25)]
        pipe(outline,.019,RIVER_STONE,sides=9)
        for low, high in [(.320,.362),(.586,.635)]:
            pipe([(center,low,0),(center,high,0)],.019,RIVER_STONE,sides=8)
        for k in range(4):
            a = math.pi*k/2 + math.pi/4
            pipe([(center,.474,0),(center+.057*cos(a-.31),.474+.069*sin(a-.31),.014),
                  (center+.11*cos(a),.474+.114*sin(a),0)],.017,RIVER_STONE,sides=8)


def rail_handrest():
    molded(0,0,[(.691,1.976,.179,.035),(.729,1.994,.214,.042),
               (.817,1.994,.222,.046),(.856,1.976,.184,.041)],RIVER_STONE)


def rail_plinth():
    molded(0,0,[(0,1.994,.242,.033),(.039,1.994,.259,.042),
               (.232,1.994,.232,.043),(.256,1.97,.194,.037)],RIVER_STONE)


def weathered_pbr_sign_material(name, tint, roughness_offset=0.0, metallic=0.0, stem="acrylic"):
    mat = m.material(name, tint, .44, metallic)
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    shader = nodes.get("Principled BSDF")
    folder = m.ROOT / "street/textures/pbr"
    base_src = bpy.data.images.load(str(folder / (stem + "_base.png")), check_existing=True)
    tinted = base_src.copy()
    tinted.name = name + "_BaseColor"
    raw = np.empty(len(base_src.pixels), dtype=np.float32)
    base_src.pixels.foreach_get(raw)
    srgb_tint = np.power(np.array(tint, dtype=np.float32), 1.0 / 2.2)
    raw.reshape(-1, 4)[:, :3] *= srgb_tint
    tinted.pixels.foreach_set(raw)
    if tinted.size[0] > 512 or tinted.size[1] > 512:
        tinted.scale(512, 512)
    tinted.filepath_raw = "//" + tinted.name + ".png"
    tinted.pack()
    base_node = nodes.new("ShaderNodeTexImage")
    base_node.image = tinted
    links.new(base_node.outputs["Color"], shader.inputs["Base Color"])
    norm_node = nodes.new("ShaderNodeTexImage")
    norm_img = bpy.data.images.load(str(folder / (stem + "_normal.png")), check_existing=True).copy()
    norm_img.name = name + "_Normal"
    norm_img.colorspace_settings.name = "Non-Color"
    if norm_img.size[0] > 512 or norm_img.size[1] > 512:
        norm_img.scale(512, 512)
    norm_img.pack()
    norm_node.image = norm_img
    norm_map = nodes.new("ShaderNodeNormalMap")
    norm_map.inputs["Strength"].default_value = .52
    links.new(norm_node.outputs["Color"], norm_map.inputs["Color"])
    links.new(norm_map.outputs["Normal"], shader.inputs["Normal"])
    orm_node = nodes.new("ShaderNodeTexImage")
    orm_img = bpy.data.images.load(str(folder / (stem + "_orm.png")), check_existing=True).copy()
    orm_img.name = name + "_ORM"
    orm_img.colorspace_settings.name = "Non-Color"
    if orm_img.size[0] > 512 or orm_img.size[1] > 512:
        orm_img.scale(512, 512)
    orm_img.pack()
    orm_node.image = orm_img
    sep = nodes.new("ShaderNodeSeparateColor")
    links.new(orm_node.outputs["Color"], sep.inputs["Color"])
    if roughness_offset != 0.0:
        add_r = nodes.new("ShaderNodeMath")
        add_r.operation = "ADD"
        add_r.use_clamp = True
        add_r.inputs[1].default_value = roughness_offset
        links.new(sep.outputs["Green"], add_r.inputs[0])
        links.new(add_r.outputs["Value"], shader.inputs["Roughness"])
    else:
        links.new(sep.outputs["Green"], shader.inputs["Roughness"])
    return mat


def _arc_band(r_in, r_out, y0, y1, phi0, phi1, steps, mat, group="Shell"):
    verts = []
    for i in range(steps + 1):
        phi = phi0 + (phi1 - phi0) * (i / steps)
        c, s = cos(phi), sin(phi)
        verts.extend([(-r_in * c, y0, r_in * s), (-r_out * c, y0, r_out * s),
                      (-r_out * c, y1, r_out * s), (-r_in * c, y1, r_in * s)])
    faces = [(4*i+j, 4*(i+1)+j, 4*(i+1)+(j+1)%4, 4*i+(j+1)%4)
             for i in range(steps) for j in range(4)]
    faces.extend([(3, 2, 1, 0), (4*steps, 4*steps+1, 4*steps+2, 4*steps+3)])
    m.mesh(verts, faces, mat, group, smooth=False)


def _curved_letter(ch, at, size, extrude, bevel_d, offset, font, mat, yaw, group):
    curve = bpy.data.curves.new(f"{group}_{ch}", type="FONT")
    curve.body = ch
    curve.align_x = "CENTER"
    curve.align_y = "CENTER"
    curve.size = size
    curve.offset = offset
    curve.font = font
    curve.extrude = extrude
    curve.bevel_depth = bevel_d
    curve.resolution_u = 4
    curve.bevel_resolution = 1
    obj = bpy.data.objects.new(f"{group}_{ch}", curve)
    obj.matrix_world = (
        m.Matrix.Translation(m.point(at)) @ m.Matrix.Rotation(yaw, 4, "Z") @ m.Matrix.Rotation(math.pi / 2, 4, "X")
    )
    bpy.context.collection.objects.link(obj)
    m.groups[group, mat].append(obj)


def ebike_curved_sign():
    heiti_path = "/System/Library/Fonts/STHeiti Medium.ttc"
    if m.Path(heiti_path).exists():
        sign_font = bpy.data.fonts.load(heiti_path, check_existing=True)
        glyph_size = 0.49
    else:
        sign_font = m.TYPEFACE
        glyph_size = 1.38
    fascia_mat = weathered_pbr_sign_material("EbikeFasciaSlate", (.17, .31, .48), roughness_offset=.08, metallic=.18)
    cap_mat = weathered_pbr_sign_material("GlowEbikeLetters", (.79, .76, .70), roughness_offset=.06, metallic=0.0)
    ret_mat = weathered_pbr_sign_material("EbikeLetterReturn", (.14, .16, .19), roughness_offset=-.04, metallic=.72, stem="brushed")
    seam_mat = m.STEEL
    r_base = 6.40
    # Smooth curved composite fascia + short straight right extension
    _arc_band(r_base, r_base + 0.16, 3.06, 3.94, 0.0, math.pi * 0.5, 32, fascia_mat, "Fascia")
    p((0.085, 3.50, r_base + 0.08), (0.17, 0.88, 0.16), fascia_mat, .008, "Fascia")
    # Brushed aluminum top/bottom drip trim rails
    for y0, y1 in ((3.93, 3.97), (3.03, 3.07)):
        _arc_band(r_base + 0.14, r_base + 0.21, y0, y1, 0.0, math.pi * 0.5, 32, m.INOX, "Trim")
        p((0.085, (y0 + y1) * 0.5, r_base + 0.175), (0.17, y1 - y0, 0.07), m.INOX, .005, "Trim")
    # Subtle aluminum-composite panel expansion seams along the arc
    for k in range(1, 5):
        phi_s = math.pi * 0.5 * (k / 5.0)
        _arc_band(r_base + 0.154, r_base + 0.166, 3.07, 3.93, phi_s - 0.0018, phi_s + 0.0018, 1, seam_mat, "Trim")
    # Extruded 3D beveled channel letters ("捷达电动自行车专卖")
    chars = "捷达电动自行车专卖"
    for i, ch in enumerate(chars):
        phi_c = math.radians(27.0 + (78.0 - 27.0) * (i / (len(chars) - 1)))
        yaw = phi_c - math.pi * 0.5
        r_ret = r_base + 0.166
        r_cap = r_base + 0.186
        _curved_letter(ch, (-r_ret * cos(phi_c), 3.50, r_ret * sin(phi_c)), glyph_size, .022, .004, .006, sign_font, ret_mat, yaw, "Return")
        _curved_letter(ch, (-r_cap * cos(phi_c), 3.50, r_cap * sin(phi_c)), glyph_size, .009, .002, .001, sign_font, cap_mat, yaw, "Letters")


ASSETS={
    "river_rail_post":rail_post, "river_rail_panel":rail_panel,
    "river_rail_handrest":rail_handrest, "river_rail_plinth":rail_plinth,
    "wall_lamp":wall_lamp, "sorting_bin":sorting_bin,
    "wheelie_black":lambda: wheelie_bin(HDPE_GREY), "wheelie_green":lambda: wheelie_bin(HDPE_GREEN),
    "bakery_case":bakery_case, "bakery_wall":lambda: stocked_shelf(True),
    "bookcase_stocked":stocked_shelf, "repair_showcase":showcase, "gym_entry":gym_entry,
    "village_shell":ground_shell, "village_shell_brick":lambda: ground_shell(BRICK),
    "village_shell_stone":lambda: ground_shell(CREAM), "village_metal_lean":metal_lean,
    "village_stool_blue":lambda: village_stool(SKY), "village_stool_red":lambda: village_stool(BRICK), "village_tile_roof":lambda: roof(5,5,.82),
    "village_metal_roof":lambda: roof(5,5,.48,False), "village_produce":produce,
    "village_trike":cargo_trike, "village_powerpole":powerpole,
    "avenue_powerpole":lambda: powerpole(high=True),
    "estate_gate":luxury_gate, "estate_fence":estate_fence, "estate_fountain":fountain, "estate_pavilion":pavilion,
    "estate_tower_band":tower_segment, "estate_tower_base":tower_lobby, "estate_tower_crown":tower_crown,
    "estate_villa":villa, "school_arc_band":school_arc_band, "school_portico":school_portico,
    "ebike_curved_sign":ebike_curved_sign,
}
for kind in ["treadmill","elliptical","gantry","weights"]:
    ASSETS["gym_"+kind]=lambda name=kind: gym_machine(name)
for j in range(3):
    ASSETS["village_floor_"+str(j)]=lambda i=j: masonry_floor(5,5,2.5,[BRICK,RENDER,CREAM][i],i)

if __name__ == "__main__":
    destination = os.environ.get("STREET_MODEL_STAGING")
    if not destination:
        raise SystemExit("Set STREET_MODEL_STAGING to a directory outside the game model tree.")
    m.OUTPUT = Path(destination).expanduser().resolve()
    if m.OUTPUT.is_relative_to(m.ROOT / "street/models"):
        raise SystemExit("Export into staging and preview the imported GLBs before promotion.")
    m.OUTPUT.mkdir(parents=True,exist_ok=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj,do_unlink=True)
    unknown=m.REQUESTED-set(ASSETS)
    if unknown:
        raise ValueError(f"Unknown assets: {sorted(unknown)}")
    for name, build in ASSETS.items():
        m.export(name,build)
