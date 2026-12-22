"""Blender modeller for split commuter / electric bike rigs and parked variants."""
from math import cos, pi, sin, tau
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Matrix
import build_starlight as m

PAINT = m.material("MobilityEnamel", (.21,.43,.39), .34, .19)
VINYL = m.material("MobilitySaddle", (.073,.062,.05), .74)
TYRE = m.material("MobilityTyre", (.041,.045,.044), .92)
LENS = m.material("MobilityLens", (.73,.83,.83), .19, .18)
TAIL = m.material("MobilityReflector", (.66,.087,.036), .23, .18)
LAMP = m.material("MobilityLamp", (.94,.86,.62), .21, .23)
PANEL = m.material("MobilityInstrument", (.038,.12,.126), .26, .21)
CRANK = (0,.305,.03)
RIDE = {
    "bicycle": (.325,(0,.325,-.55),(0,.80,.37),(0,-.475,.21)),
    "ebike": (.215,(0,.215,-.57),(0,.76,.42),(0,-.545,.18)),
}


def wheel(kind):
    r=RIDE[kind][0]
    w=.023 if kind=="bicycle" else .046
    def ring(profile, mat):
        rings=[[(x,rr*cos(tau*i/40),rr*sin(tau*i/40)) for i in range(40)] for x,rr in profile]
        m.loft(rings,mat,capped=False,smooth=True)
    ring([(-w*.76,r-.036),(-w,r-.024),(-w*.86,r-.012),(-w*.53,r-.003),
          (-w*.13,r),(w*.13,r),(w*.53,r-.003),(w*.86,r-.012),(w,r-.024),
          (w*.76,r-.036),(-w*.76,r-.036)],TYRE)
    ring([(-w*.65,r-.036),(-w*.74,r-.049),(-w*.40,r-.058),(w*.40,r-.058),
          (w*.74,r-.049),(w*.65,r-.036),(-w*.65,r-.036)],m.INOX)
    hub=.033 if kind=="bicycle" else .060
    axle=[[(x,rr*cos(tau*i/16),rr*sin(tau*i/16)) for i in range(16)]
          for x,rr in [(-.078,hub*.67),(-.045,hub),(.045,hub),(.078,hub*.67)]]
    m.loft(axle,m.INOX,smooth=True)
    for i in range(20 if kind=="bicycle" else 6):
        a=tau*i/(20 if kind=="bicycle" else 6)
        b=a+(.19 if i%2 else -.19)
        root=((-.039 if i%2 else .039),hub*cos(b),hub*sin(b))
        bend=(root[0]*.43,r*.53*cos(a-.04),r*.53*sin(a-.04))
        end=(0,(r-.055)*cos(a),(r-.055)*sin(a))
        m.extrusion([root,bend,end],.0032 if kind=="bicycle" else .015,
                    m.INOX if kind=="bicycle" else m.STEEL,sides=6)
    # Reflective sidewalls and annular disc brakes, rotating with the hub.
    for sign in (-1,1):
        x = sign*w
        ring([(x*.97,r-.024),(x*1.024,r-.024),(x*1.024,r-.020),(x*.97,r-.020)],m.INOX)
    if kind=="ebike":
        ring([(-.063,.062),(-.063,.096),(-.059,.096),(-.059,.062),(-.063,.062)],m.INOX)
        for i in range(6):
            a=tau*i/6
            m.extrusion([(-.061,.032*cos(a),.032*sin(a)),(-.061,.075*cos(a+.3),.075*sin(a+.3))],.006,m.STEEL,sides=5)
    # Valve and a single reflector break the radial symmetry in motion.
    m.extrusion([(0,r-.052,0),(0,r-.089,0)],.0055,m.BRASS,sides=7)
    if kind=="bicycle":
        m.part((0,-r*.66,.033),(.013,.082,.021),m.BRASS,.006)


def fender(at, r, width, arc):
    x,y,z=at
    profile=[(-width/2,-.017),(-width/2,-.009),(-width*.32,.005),
             (0,.014),(width*.32,.005),(width/2,-.009),(width/2,-.017),
             (width*.29,-.003),(0,.006),(-width*.29,-.003)]
    rings=[]
    for j in range(25):
        a=arc[0]+(arc[1]-arc[0])*j/24
        taper=.76+.24*sin(pi*j/24)**.55
        rings.append([(x+u*taper,y+(r+v)*cos(a),z+(r+v)*sin(a)) for u,v in profile])
    m.loft(rings,PAINT,smooth=True)
    for side in (-1,1):
        a=arc[0]*.70
        m.extrusion([(side*.044,y+.009,z),(side*width*.43,y+(r-.01)*cos(a),
                     z+(r-.01)*sin(a))],.006,m.INOX,sides=6)


def saddle(y,z,w,length):
    # Narrow nose, two saddled rear wings, and an inset stitched seam.
    profile=[(-.48,-.40),(-.50,-.25),(-.39,-.07),(-.25,.10),(-.18,.39),(-.13,.48),
             (.13,.48),(.18,.39),(.25,.10),(.39,-.07),(.50,-.25),(.48,-.40),
             (.33,-.47),(-.33,-.47)]
    rings=[]
    for h,s in ((-.047,.80),(-.025,1.0),(.006,1.02),(.023,.92)):
        rings.append([(x*w*s, y+h+.013*abs(x)*2+.011*abs(d),z+d*length*s) for x,d in profile])
    m.loft(rings,VINYL,smooth=True)
    seam=[(x*w*.994,y-.012+.013*abs(x)*2+.011*abs(d),z+d*length*.994) for x,d in profile]
    m.extrusion(seam+[seam[0]],.0029,m.RUBBER,sides=6)


def saddle_rails(y,z,w):
    for x in (-w,w):
        m.extrusion([(x*.47,y-.12,z-.02),(x*.69,y-.074,z+.05),(x,y-.043,z-.079)],
                    .010,m.INOX,sides=7)


def _scooter_seat(y_top, z_center, w_front, w_rear, length, thickness=.078, mat=VINYL):
    # Sleek tapered motorcycle/e-bike vinyl seat: narrower at rider thighs, flat ergonomic top, crisp side welt
    y0 = y_top - thickness
    y_mid = y_top - .022
    half_l = length * 0.5
    def _ring(y, sx, sl):
        wf, wr = w_front * sx * 0.5, w_rear * sx * 0.5
        zf, zr = z_center + half_l * sl, z_center - half_l * sl
        zm = z_center + half_l * sl * 0.15
        wm = (wf + wr) * 0.54
        return [
            (-wf * .65, y, zf), (wf * .65, y, zf),
            (wf, y, zf - length * .14 * sl), (wm, y, zm),
            (wr, y, zr + length * .16 * sl), (wr * .74, y, zr),
            (-wr * .74, y, zr), (-wr, y, zr + length * .16 * sl),
            (-wm, y, zm), (-wf, y, zf - length * .14 * sl),
        ]
    rings = [_ring(y0, .86, .92), _ring(y0 + .018, 1.0, 1.0), _ring(y_mid, .99, .99), _ring(y_top, .88, .92)]
    m.loft(rings, mat, smooth=True)
    m.part((0, y0 - .008, z_center), ((w_front + w_rear) * .42, .016, length * .88), m.STEEL, .002)


def chassis(kind, classic=False):
    r, rear, pivot, _ = RIDE[kind]
    if kind == "bicycle":
        for pts, rad in [
            ([(0, .312, .035), (0, .445, .095), (0, .655, .366)], .022),
            ([(0, .312, .035), (0, .534, -.14), (0, .77, -.249)], .021),
            ([(0, .753, -.25), (0, .738, -.085), (0, .781, .267), pivot], .019),
            ([(0, .651, .396), (0, .73, .38), pivot], .028),
        ]:
            m.extrusion(pts, rad, PAINT, sides=12)
        for x in (-.048, .048):
            m.extrusion([(x, r, -.55), (x * .78, .291, -.28), (x * .7, .305, .03)], .014, PAINT)
            m.extrusion([(x, r, -.55), (x * .84, .51, -.425), (x * .52, .75, -.244)], .013, PAINT)
            m.extrusion([(x, r, -.533), (x * 1.54, .657, -.70), (x * 1.8, .709, -.76),
                         (x * 1.8, .729, -.43)], .009, m.STEEL)
        m.extrusion([(0, .72, -.237), (0, .823, -.26), (0, .866, -.26)], .017, m.INOX, sides=12)
        saddle(.884, -.24, .209, .332)
        saddle_rails(.884, -.24, .046)
        fender(rear, r + .021, .076, (-1.34, .88))
        for j in range(5):
            z = -.73 + j * .063
            m.extrusion([(-.078, .723, z), (.078, .723, z)], .007, m.STEEL)
        m.part((0, .692, -.766), (.064, .040, .019), TAIL, .003)
        for x in (.059, .077):
            m.extrusion([(x, .319, -.55), (x, .379, -.26), (x, .386, .029),
                         (x, .23, .03), (x, .271, -.54), (x, .319, -.55)], .005, m.STEEL)
        # Painted chain case, bright piping, step-through frame graphics and lock.
        case = [(-.59,.32),(-.555,.376),(-.29,.399),(.026,.406),(.087,.383),(.109,.331),
                (.094,.294),(.06,.316),(-.29,.349),(-.55,.335)]
        n=len(case)
        m.mesh([(x,y,z) for x in (.070,.083) for z,y in case],
               [tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],
               PAINT,bevel=.004)
        m.extrusion([(.085,.358,-.53),(.085,.385,-.27),(.085,.392,.03)],.0035,m.INOX,sides=5)
        for side in (-1,1):
            for i in range(3):
                z=.194+.032*i
                y=.445+(z-.095)*.775
                m.extrusion([(side*.021,y-.014,z),(side*.021,y+.016,z+.002)],.006,m.BRASS)
        for z in (-.654,-.488):
            m.extrusion([(-.087,.745,z),(0,.765,z-.018),(.087,.745,z)],.008,TYRE)
        m.part((0, .306, .03), (.147, .084, .084), m.INOX, .008)
        return

    # === Sleek, crisp-creased Chinese urban electric scooter (小牛/雅迪风格) ===
    bw = .40 if classic else .340
    # 1. Flat step-through battery box + crisp dark lower belly pan & painted side skirts
    m.part((0, .265, .045), (bw * .84, .072, .56), m.STEEL, .003)
    m.part((0, .355, .045), (bw, .114, .56), PAINT, .005)
    for sx in (-1, 1):
        m.part((sx * (bw * .5 + .004), .318, .045), (.012, .034, .51), TYRE, .002)
    # Flat matte-black rubber footboard deck (top at y = 0.440 -> exact DeckContact alignment!)
    m.part((0, .426, .045), (bw * .88, .024, .53), TYRE, .004)
    for i in range(6):
        z_rib = -.17 + i * .080
        m.part((0, .440, z_rib), (bw * .72, .005, .015), m.STEEL, .001)

    # 2. Integrated under-seat trunk & swept rear side cowling (extends seamlessly to seat bottom — zero gap!)
    rear_w = .42 if classic else .355
    rear_top = .715 if classic else .722
    tail_top = .695 if classic else .635
    rear_sections = [
        (-.82, rear_w * .56, .48, tail_top - .03),
        (-.74, rear_w * .82, .40, tail_top),
        (-.56, rear_w * .98, .31, tail_top + .02),
        (-.44, rear_w * 1.00, .28, rear_top),
        (-.24, bw * .96, .27, rear_top),
        (-.16, bw * .94, .26, .428),
    ]
    rear_shell = []
    for z, w, lo, hi in rear_sections:
        h = hi - lo
        rear_shell.append([(u * w, lo + v * h, z) for u, v in [
            (-.34, 0.0), (.34, 0.0), (.47, .14), (.50, .72), (.43, .92), (.32, 1.0),
            (-.32, 1.0), (-.43, .92), (-.50, .72), (-.47, .14),
        ]])
    m.loft(rear_shell, PAINT, smooth=True)
    # Two-piece side panels, contrast inset, side markers and pillion rests.
    for sign in (-1,1):
        inset = []
        for z, w, lo, hi in rear_sections[:5]:
            y = hi - .108
            inset.append([(sign*w*u, y+v,z) for u,v in ((.44,-.046),(.505,-.046),(.513,.006),(.50,.028),(.44,.026))])
        m.loft(inset,TYRE,smooth=True)
        m.extrusion([(sign*w*.517, hi-.102, z) for z,w,lo,hi in rear_sections[:5]], .006,m.INOX,sides=6)
        m.part((sign*rear_w*.506,.474,-.489),(.012,.026,.094),TAIL,.005)
        m.part((sign*bw*.526,.335,-.288),(.044,.033,.168),m.INOX,.009)
        m.extrusion([(sign*bw*.48,.389,z) for z in (-.20,.11,.288)],.009,m.INOX)
    # Crisp recessed matte-black front panel under rider seat (z = -0.20)
    m.part((0, .565, -.195), (bw * .78, .275, .025), TYRE, .002)
    m.part((0, .355, -.46), (rear_w * .72, .15, .46), TYRE, .003)

    # 3. Sleek raked front leg-shield fairing (swept cleanly back along steering stem!)
    fw = .42 if classic else .330
    # Rake front apron along steering head angle: bottom at z=0.25..0.46, top at z=0.28..0.42
    apron_slices = [
        (.36, fw * .94, .26, .44),
        (.48, fw * .98, .28, .48),
        (.62, fw * .96, .30, .47),
        (.74, fw * .82, .32, .44),
        (.80, fw * .58, .34, .41),
    ]
    front_shell = []
    for y, w, zb, zf in apron_slices:
        d = zf - zb
        front_shell.append([(u * w, y, zb + v * d) for u, v in [
            (-.40, 0.0), (.40, 0.0), (.50, .22), (.48, .78), (.32, 1.0),
            (-.32, 1.0), (-.48, .78), (-.50, .22),
        ]])
    m.loft(front_shell, PAINT, smooth=True)
    for side in (-1,1):
        m.extrusion([(side*w*.466,y,zb+.20*(zf-zb)) for y,w,zb,zf in apron_slices],.010,TYRE)
        m.extrusion([(side*w*.452,y,zb+.859*(zf-zb)) for y,w,zb,zf in apron_slices[1:]],.006,m.INOX)
        m.part((side*fw*.33,.562,.478),(.026,.071,.014),m.BRASS,.006)
    # Flush matte-black inner leg-shield panel raked cleanly inside the rear of the apron (zero poking!)
    inner_slices = [
        (.43, fw * .78, .258, .278),
        (.56, fw * .82, .278, .298),
        (.69, fw * .74, .298, .318),
    ]
    inner_shell = []
    for y, w, zb, zf in inner_slices:
        inner_shell.append([(-w * .5, y, zb), (w * .5, y, zb), (w * .5, y, zf), (-w * .5, y, zf)])
    m.loft(inner_shell, TYRE, smooth=False)
    # Recessed grocery hook & small front pocket on inner panel
    m.part((0, .635, .282), (.024, .038, .024), m.INOX, .002)
    # Front LED headlamp (modern horizontal rectangular bar for commuter / classic round chrome bezel for retro)
    if classic:
        optic(0, .615, .472, .082, .082)
        m.part((0, .495, .482), (.042, .125, .012), m.INOX, .002)
    else:
        m.part((0, .625, .468), (.185, .076, .022), m.STEEL, .003)
        m.part((0, .625, .478), (.158, .048, .012), LAMP, .002)
        for dy in (-.078, -.104):
            m.part((0, .625 + dy, .474), (.145, .010, .012), TYRE, .001)

    # Steering neck column inside front apron
    m.extrusion([(0, .40, .31), (0, .55, .34), (0, .68, .38), pivot], .032, m.INOX, sides=10)

    # 4. Crisp rear swingarm + twin coil shock absorbers
    for side in (-1, 1):
        m.part((side * .108, r + .018, -.42), (.026, .044, .34), m.STEEL, .002)
        a = (side * .106, r + .035, -.555)
        b = (side * .142, .565, -.405)
        m.extrusion([a, b], .015, m.INOX, sides=8)
        pts = []
        for i in range(36):
            t = i / 35.0
            cc = tau * 5.0 * t
            pts.append((a[0] + (b[0] - a[0]) * t + .019 * cos(cc),
                        a[1] + (b[1] - a[1]) * t + .008 * sin(cc),
                        a[2] + (b[2] - a[2]) * t + .019 * sin(cc)))
        m.extrusion(pts, .005, m.STEEL, sides=5)

    # 5. Sleek tapered rider saddle & pillion pad (top at y = 0.806 -> exact SaddleContact 0.809!)
    if classic:
        _scooter_seat(.812, -.465, .245, .345, .64, thickness=.096)
        # Retro chrome rear luggage carrier loop
        m.extrusion([(-.145, .715, -.64), (-.155, .735, -.91), (.155, .735, -.91), (.145, .715, -.64)],
                    .011, m.INOX, sides=8)
        m.extrusion([(-.150, .735, -.84), (.150, .735, -.84)], .009, m.INOX, sides=6)
    else:
        _scooter_seat(.806, -.325, .205, .295, .35, thickness=.082)
        _scooter_seat(.705, -.640, .245, .265, .26, thickness=.068)
        m.extrusion([(-.135, .675, -.52), (-.148, .705, -.845), (.148, .705, -.845), (.135, .675, -.52)],
                    .011, m.STEEL, sides=8)
        m.extrusion([(-.142, .705, -.77), (.142, .705, -.77)], .009, m.STEEL, sides=6)

    # 6. Crisp rear fender, rectangular LED taillight bar & angled electric-bike license plate
    fender(rear, r + .024, .142, (-1.45, 1.15))
    m.part((0, .375, -.805), (.142, .170, .010), TYRE, .002)
    m.part((0, .445, -.816), (.134, .084, .005), m.PAPER, .001)
    m.part((0, .585, -.826), (.168, .046, .020), m.STEEL, .002)
    m.part((0, .585, -.834), (.150, .032, .010), TAIL, .0015)


def basket(at, electric):
    x, y, z = at
    wide = .33 if electric else .306
    depth = .255
    # Crisp square-cornered welded steel wire basket (16mm corner radius, NOT 55mm oval blob!)
    lower = m.round_rect(x, z, wide * .82, depth * .84, .016, 2)
    upper = m.round_rect(x, z + .012, wide, depth, .018, 2)
    r0 = [(a, y, b) for a, b in lower]
    r1 = [(a, y + .210, b) for a, b in upper]
    for ring in (r0, r1):
        m.extrusion(ring + [ring[0]], .007, m.STEEL, sides=6)
    for i in range(len(r0)):
        m.extrusion([r0[i], r1[i]], .0038, m.STEEL, sides=5)
    for i in range(1, 5):
        t = i / 5.0
        ring = [tuple(lo + (hi - lo) * t for lo, hi in zip(a, b)) for a, b in zip(r0, r1)]
        m.extrusion(ring + [ring[0]], .0030, m.STEEL, sides=5)
    for i in range(-4, 5):
        dx = i * wide * .090
        m.extrusion([(x + dx, y, z - depth * .38), (x + dx, y, z + depth * .38)], .0030, m.STEEL, sides=5)
    # Crisp sheet-metal front bracket mounting strap
    m.part((x, y + .095, z - depth * .46), (.075, .14, .010), m.STEEL, .001)


def optic(x, y, z, rx, ry):
    rings = []
    for zz, s in [(z - .036, .84), (z - .014, 1), (z + .014, 1), (z + .024, .96)]:
        rings.append([(x + s * rx * cos(tau * i / 18), y + s * ry * sin(tau * i / 18), zz) for i in range(18)])
    m.loft(rings, m.INOX, smooth=False)
    dome = [[(x + s * rx * cos(tau * i / 18), y + s * ry * sin(tau * i / 18), zz) for i in range(18)]
            for zz, s in [(z + .025, .90), (z + .035, .80), (z + .046, .35), (z + .049, .04)]]
    m.loft(dome, LAMP, smooth=True)


def steering(kind, carry=True, classic=False):
    r, _, _, f = RIDE[kind]
    electric = kind == "ebike"
    for sx in (-1, 1):
        w = .085 if electric else .058
        # Upper fork stanchion + lower black telescopic fork leg
        m.extrusion([(sx * w * .63, -.015, .033), (sx * w * .68, -.114, .063),
                     (sx * w, -.295, .108)], .017 if electric else .014, m.INOX, sides=8)
        m.extrusion([(sx * w, -.295, .108), (sx * w, f[1], f[2])],
                    .022 if electric else .014, m.STEEL if electric else m.INOX, sides=8)
    m.extrusion([(0, -.045, .022), (0, .123, -.027), (0, .246, -.054)], .024, m.INOX, sides=10)
    span = .267 if electric else .257
    for side in (-1, 1):
        path = [(0, .235, -.052), (side * .109, .253, -.077),
                (side * .178, .283, -.118), (side * span, .285, -.178),
                (side * (span + .033), .285, -.190)]
        m.extrusion(path, .014, m.INOX, sides=10)
        # Ribbed matte grip at exact GripContact coordinates (±0.262, 0.285, -0.172)
        m.extrusion([path[-2], path[-1], (side * (span - .063), .285, -.139)], .020, TYRE, sides=10)
        if electric:
            # Crisp handlebar switchgear cube next to grip
            m.part((side * .178, .283, -.118), (.042, .046, .048), TYRE, .002)
        m.extrusion([(side * .163, .279, -.111), (side * .205, .262, -.095),
                     (side * .285, .255, -.137)], .008, m.STEEL, sides=6)
        m.extrusion([(side * .172, .27, -.105), (side * .16, .151, .003), (side * .083, -.008, .049),
                     (side * .051, -.206, .071)], .004, TYRE, sides=5)
    fender(f, r + .024, .148 if electric else .072, (-1.0, 1.19))
    if not electric:
        optic(0, .133, .076, .052, .041)
        m.extrusion([(.14,.261,-.089),(.14,.305,-.089)],.009,m.STEEL)
        m.loft([[(.14+rad*cos(a*tau/12),h,-.089+rad*sin(a*tau/12)) for a in range(12)]
                for h,rad in ((.295,.028),(.308,.027),(.32,.016),(.321,.004))],m.BRASS,smooth=True)
    if electric:
        # Crisp angular handlebar cowl + rectangular LCD digital speedometer + sharp mirror pods
        m.part((0, .252, -.068), (.210, .052, .118), TYRE, .003)
        m.part((0, .282, -.068), (.142, .008, .072), PANEL, .001)
        m.part((0, .272, -.008), (.190, .044, .018), PAINT, .003)
        for x in (-.076, .076):
            z = -.105
            m.extrusion([(x, .240, z), (x * 2.25, .395, z - .008), (x * 3.40, .428, z - .014)], .007, m.STEEL, sides=6)
            # Crisp sharp-edged rectangular rearview mirror housing + mirror face (2mm bevel, NOT marshmallow!)
            m.part((x * 3.55, .432, z - .018), (.120, .076, .028), TYRE, .012)
            m.part((x * 3.55, .432, z - .033), (.099, .055, .004), LENS, .001)
    if carry:
        # Keep the basket clear of the steering stem. Tie it to the fork crown.
        basket((0, -.061, .245), electric)
        for side in (-1,1):
            m.extrusion([(side*.056,-.121,.074),(side*.107,-.073,.149),(side*.107,-.069,.326)],.007,m.STEEL)
        m.part((0,.023,.386),(.156,.070,.008),PAINT,.004)
        m.part((0,.023,.392),(.099,.026,.004),LENS,.002)


def crank():
    for x,s in [(-.145,1),(.145,-1)]:
        m.extrusion([(x*.43,0,0),(x*.62,s*.025,0),(x*.935,s*.145,0),(x,s*.16,0)],
                    .013,m.INOX,sides=8)
    ring = [[(x,r*cos(i*tau/24),r*sin(i*tau/24)) for i in range(24)]
            for x,r in [(.059,.070),(.059,.084),(.072,.084),(.072,.070),(.059,.070)]]
    m.loft(ring,m.STEEL,smooth=True,capped=False)


def pedal():
    for x in (-.037,.037):
        m.extrusion([(x,0,-.044),(x,.011,-.031),(x,.011,.037),(x,0,.044)],.007,TYRE,sides=6)
    m.prism(m.round_rect(0,0,.079,.091,.017),-.012,.007,m.STEEL,radius=.006)
    for z in (-.046,.046):
        m.part((0,0,z),(.051,.015,.007),m.BRASS,.003)


def located(build, offset):
    existing={key:len(items) for key,items in m.groups.items()}
    build()
    for key,items in m.groups.items():
        for obj in items[existing.get(key,0):]:
            obj.matrix_world=Matrix.Translation(m.point(offset)) @ obj.matrix_world


def parked(kind, carry=True, classic=False):
    _,rear,head,front=RIDE[kind]
    chassis(kind,classic)
    located(lambda: steering(kind,carry,classic),head)
    located(lambda: wheel(kind),rear)
    located(lambda: wheel(kind),tuple(a+b for a,b in zip(head,front)))
    if kind=="bicycle":
        located(crank,CRANK)
        for s in (-1,1):
            located(pedal,(s*.145,CRANK[1]-s*.16,CRANK[2]))
    m.extrusion([(-.102,.27,-.17),(-.154,.021,-.26),(-.213,.015,-.275)],
                .009,m.STEEL,sides=6)


if __name__ == "__main__":
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    requested = set(sys.argv[sys.argv.index("--") + 1:]) if "--" in sys.argv else set()
    exports = {}
    for kind in RIDE:
        exports[kind + "_chassis"] = lambda k=kind: chassis(k)
        exports[kind + "_steering"] = lambda k=kind: steering(k)
        exports[kind + "_wheel"] = lambda k=kind: wheel(k)
        exports[kind + "_parked"] = lambda k=kind: parked(k)
    exports["bicycle_parked_no_basket"] = lambda: parked("bicycle", False)
    exports["classic_scooter_parked"] = lambda: parked("ebike", False, True)
    exports["bicycle_crank"] = crank
    exports["bicycle_pedal"] = pedal
    for name, fn in exports.items():
        if not requested or name in requested:
            m.export(name, fn)
