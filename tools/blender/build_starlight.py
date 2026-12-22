"""Generate Starlight Lane and shared street fixtures with Blender 5.3.

Run from any directory with blender --background --python-exit-code 1 --python
/path/to/tools/blender/build_starlight.py. Optional arguments after -- are asset names.
Dimensions use metres and Godot axes (Y up, storefronts face local +Z).
"""
from collections import defaultdict
from math import cos, isfinite, pi, sin, sqrt, tau
from pathlib import Path
from types import SimpleNamespace
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "street/models/starlight"
REQUESTED = set(sys.argv[sys.argv.index("--") + 1:]) if "--" in sys.argv else set()
groups = defaultdict(list)


def point(p):
    x, y, z = p
    return Vector((x, -z, y))


def texture(kind, normal=False):
    """Tileable, metre-scale surface maps, reproducible without artist caches."""
    n = 256
    y, x = np.mgrid[0:n, 0:n] / n
    rng = np.random.default_rng(70)
    fine = rng.random((n, n))
    wave = np.sin(tau * (7*x + 3*y)) * np.cos(tau * (5*y - 2*x))
    seams = np.zeros((n, n), dtype=bool)
    if kind == "brick":
        row = (y * 12).astype(int)
        u, v = (x*5 + (row % 2)*0.5) % 1, (y*12) % 1
        seams = (np.minimum(u, 1-u) < .025) | (np.minimum(v, 1-v) < .068)
        column = ((x*5 + (row % 2)*0.5).astype(int)) % 5
        brick_variation = rng.uniform(-.07, .07, (12,5))[row, column]
        relief = .54 + .031*wave + .069*fine - .17*seams
        color = np.where(seams, .78, .87 + brick_variation + .074*fine + .027*wave)
    elif kind == "oak":
        relief = .49 + .07*np.sin(tau*(28*x + .19*np.sin(tau*3*y))) + .036*wave + .024*fine
        color = .57 + .43*relief + .11*np.sin(tau*(6*x + .15*np.sin(tau*y)))
    elif kind == "alloy":
        relief = .53 + .065*np.sin(tau*(63*y + .06*np.cos(tau*x))) + .025*fine
        color = .69 + .32*relief
    else:
        chips = (fine > .91).astype(float) if kind == "stone" else 0
        relief = .51 + .034*wave + .049*fine + .058*chips
        color = .77 + .17*relief + .095*chips
    if normal:
        gx = (np.roll(relief, 1, 1) - np.roll(relief, -1, 1)) * .58
        gy = (np.roll(relief, 1, 0) - np.roll(relief, -1, 0)) * .58
        rgb = np.stack((.5+gx, .5+gy, .5+np.sqrt(np.maximum(0, .25-gx*gx-gy*gy))), -1)
    else:
        rgb = np.repeat(color[..., None], 3, axis=-1)
    pixels = np.concatenate((rgb, np.ones((n, n, 1))), -1).astype(np.float32)
    image = bpy.data.images.new(f"{kind}_{'normal' if normal else 'albedo'}", n, n, alpha=False)
    if normal:
        image.colorspace_settings.name = "Non-Color"
    image.pixels.foreach_set(pixels.ravel())
    image.pack()
    return image


maps = {kind: (texture(kind), texture(kind, True)) for kind in ("brick", "oak", "alloy", "stone", "plaster")}


def material(name, color, roughness=.65, metal=0, pattern=None, glow=0, alpha=1):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, alpha)
    mat.use_nodes = True
    mat.use_backface_culling = alpha == 1
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, alpha)
    shader.inputs["Alpha"].default_value = alpha
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metal
    if glow:
        shader.inputs["Emission Color"].default_value = (*color, 1)
        shader.inputs["Emission Strength"].default_value = glow
    if pattern:
        uv = mat.node_tree.nodes.new("ShaderNodeTexImage")
        # glTF exports the base factor separately only when it has no color link.
        # Tint the source pixels so the packed image remains portable.
        original = maps[pattern][0]
        tinted = original.copy()
        tinted.name = name + "_BaseColor"
        raw = np.empty(len(original.pixels), dtype=np.float32)
        original.pixels.foreach_get(raw)
        raw.reshape(-1, 4)[:, :3] *= np.power(color, 1.0 / 2.2)
        tinted.pixels.foreach_set(raw)
        tinted.filepath_raw = "//" + tinted.name + ".png"
        tinted.pack()
        uv.image = tinted
        mat.node_tree.links.new(uv.outputs["Color"], shader.inputs["Base Color"])
        tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
        tex.image = maps[pattern][1]
        norm = mat.node_tree.nodes.new("ShaderNodeNormalMap")
        norm.inputs["Strength"].default_value = .48
        mat.node_tree.links.new(tex.outputs["Color"], norm.inputs["Color"])
        mat.node_tree.links.new(norm.outputs["Normal"], shader.inputs["Normal"])
    return mat


STEEL = material("PowderCoat", (.074,.12,.122), .43, .42)
BRASS = material("BrushedBrass", (.54,.32,.125), .41, .7, "alloy")
INOX = material("BrushedAluminium", (.42,.47,.48), .38, .62, "alloy")
STONE = material("Terrazzo", (.41,.43,.41), .81, 0, "stone")
DARK = material("Basalt", (.16,.20,.20), .83, 0, "stone")
IVORY = material("LimePlaster", (.69,.61,.49), .86, 0, "plaster")
OAK = material("OiledOak", (.46,.255,.115), .57, 0, "oak")
WALNUT = material("SmokedOak", (.23,.112,.062), .64, 0, "oak")
PAPER = material("PrintedCream", (.84,.67,.44))
BLACK = material("BlackEnamel", (.052,.055,.059), .48, .12)
RUBBER = material("Rubber", (.026,.034,.033), .92)
GREEN = material("BottleGreen", (.08,.29,.16), .27, .07)
AMBER = material("BottleAmber", (.33,.12,.027), .27, .08)
CERAMIC = material("GlazedCeramic", (.81,.75,.63), .29)
LEAF = material("WaxyLeaf", (.10,.25,.064), .56)
LEAF_LIGHT = material("LeafTips", (.23,.36,.093), .63)
TERRACOTTA = material("Terracotta", (.54,.23,.14), .78)
CUSHION = material("Velvet", (.40,.090,.074), .8)
CANE = material("WovenCane", (.57,.32,.126), .88)
GLASS = material("DisplayGlass", (.22,.3,.31), .10, 0, alpha=.19)
GLOW = material("GlowWarm", (1,.64,.27), .36, glow=.4)
LETTERING = material("GlowIvory", (.94,.78,.55), .42, glow=.33)
TYPEFACE = bpy.data.fonts.load(str(ROOT / "assets/NotoSansSC.ttf"))
SHOP_TITLES = ("MOON 慢摇吧", "老木烧烤 · 精酿", "邻里优选 24h", "照野咖啡",
               "ECHO 夜店", "星光量贩 KTV", "星际电玩")
MILK = material("OpalDiffuser", (1,.81,.59), .46)
COLORS = [
    material("CeladonTiles", (.16,.30,.233), .54, 0, "brick"),
    material("TerracottaBrick", (.52,.236,.145), .88, 0, "brick"),
    material("CreamBrick", (.70,.63,.44), .75, 0, "brick"),
    material("CoffeePlaster", (.48,.32,.205), .86, 0, "plaster"),
    material("BlueCharcoal", (.12,.179,.224), .74, 0, "brick"),
    material("MauveBrick", (.36,.245,.31), .76, 0, "brick"),
    material("TurquoiseTiles", (.15,.36,.38), .53, 0, "brick"),
]
CLOTH = [material("CanvasMoss", (.22,.32,.22), .9), material("CanvasFlax", (.68,.51,.31), .91)]
CANOPY = material("StandingSeamRoof", (.13,.17,.16), .54, .32, "alloy")
for double_sided in [LEAF, LEAF_LIGHT, CANOPY, *CLOTH]:
    double_sided.use_backface_culling = False
PACKS = [PAPER, TERRACOTTA, GREEN, CERAMIC, COLORS[4], COLORS[6]]


def mesh(vertices, faces, mat, group="Detail", bevel=0, smooth=False):
    data = bpy.data.meshes.new(group)
    data.from_pydata([point(v) for v in vertices], [], faces)
    data.update()
    # Orient closed solids consistently, including profiles with holes formed by rings.
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(data)
    bm.free()
    uv = data.uv_layers.new()
    for poly in data.polygons:
        poly.use_smooth = smooth
        axis = max(range(3), key=lambda i: abs(poly.normal[i]))
        dims = tuple(i for i in range(3) if i != axis)
        for idx in poly.loop_indices:
            v = data.vertices[data.loops[idx].vertex_index].co
            uv.data[idx].uv = (v[dims[0]], v[dims[1]])
    obj = bpy.data.objects.new(group, data)
    bpy.context.collection.objects.link(obj)
    if bevel:
        edge = obj.modifiers.new("Fabricated edge radius", "BEVEL")
        edge.width = bevel
        edge.segments = 2
        edge.affect = "EDGES"
        edge.harden_normals = True
        normals = obj.modifiers.new("Weighted face normals", "WEIGHTED_NORMAL")
        normals.keep_sharp = True
    groups[group, mat].append(obj)
    return obj


def prism(poly, y0, y1, mat, group="Detail", radius=0):
    """Extrude an arbitrary plan section with continuous corners."""
    n = len(poly)
    vertices = [(x,y,z) for y in (y0,y1) for x,z in poly]
    faces = [tuple(range(n-1,-1,-1)), tuple(range(n,2*n))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(vertices, faces, mat, group, radius)


def part(at, size, mat, radius=.022, group="Detail"):
    """Beveled millwork, cast plinths and sheet-metal components."""
    x,y,z = at
    w,h,d = (v/2 for v in size)
    return prism([(x-w,z-d),(x+w,z-d),(x+w,z+d),(x-w,z+d)],
                 y-h,y+h,mat,group,radius)


def round_rect(x, z, w, d, rad, steps=4):
    result = []
    for cx,cz,start in ((x+w/2-rad,z+d/2-rad,0),(x-w/2+rad,z+d/2-rad,pi/2),
                        (x-w/2+rad,z-d/2+rad,pi),(x+w/2-rad,z-d/2+rad,pi*1.5)):
        result.extend((cx+rad*cos(start+i*pi/2/steps),cz+rad*sin(start+i*pi/2/steps))
                      for i in range(steps+1))
    return result


def loft(rings, mat, group="Detail", capped=True, smooth=False):
    n = len(rings[0])
    faces = []
    if capped:
        faces.extend((tuple(range(n-1,-1,-1)), tuple(range((len(rings)-1)*n,len(rings)*n))))
    for j in range(len(rings)-1):
        a = j*n
        faces.extend((a+i,a+(i+1)%n,a+n+(i+1)%n,a+n+i) for i in range(n))
    return mesh([p for ring in rings for p in ring], faces, mat, group, smooth=smooth)


def turn(at, profile, mat, group="Detail", steps=18, *, max_radius=None, height_range=None):
    """Revolve (radius, height) around the local vertical axis, in metres."""
    assert len(profile) >= 2 and steps >= 3
    assert all(isfinite(r) and isfinite(h) and r >= 0 for r, h in profile)
    radius = max(r for r, _ in profile)
    height = max(h for _, h in profile) - min(h for _, h in profile)
    assert radius > 0 and height > 0, profile
    if max_radius is not None:
        assert radius <= max_radius, (radius, max_radius)
    if height_range is not None:
        assert height_range[0] <= height <= height_range[1], (height, height_range)
    x, y, z = at
    vertices, rings, faces = [], [], []
    for radius, height in profile:
        if radius == 0:
            rings.append([len(vertices)] * steps)
            vertices.append((x, y + height, z))
        else:
            rings.append(list(range(len(vertices), len(vertices) + steps)))
            vertices.extend((x + radius * cos(tau * i / steps), y + height,
                             z + radius * sin(tau * i / steps)) for i in range(steps))
    for bottom, top in zip(rings, rings[1:]):
        for i in range(steps):
            j = (i + 1) % steps
            face = tuple(dict.fromkeys((bottom[i], bottom[j], top[j], top[i])))
            if len(face) >= 3:
                faces.append(face)
    if rings[0][0] != rings[0][1]:
        faces.append(tuple(reversed(rings[0])))
    if rings[-1][0] != rings[-1][1]:
        faces.append(tuple(rings[-1]))
    return mesh(vertices, faces, mat, group, smooth=True)


def extrusion(points, radius, mat, group="Detail", sides=8):
    """Round swept section following pipe, chair frame, or cable centerline."""
    rings = []
    for i,p in enumerate(points):
        base = point(p)
        tangent = (point(points[min(i+1,len(points)-1)]) - point(points[max(i-1,0)])).normalized()
        axis = tangent.cross(Vector((0,0,1)))
        if axis.length < .05:
            axis = tangent.cross(Vector((1,0,0)))
        axis.normalize()
        binormal = tangent.cross(axis)
        ring = [base + radius*(cos(tau*j/sides)*axis + sin(tau*j/sides)*binormal) for j in range(sides)]
        rings.append([(v.x,v.z,-v.y) for v in ring])
    return loft(rings, mat, group, smooth=True)


def beam(a,b,size,mat, radius=.012, group="Detail"):
    pa,pb = point(a),point(b)
    length = (pb-pa).length
    obj = part((0,0,0),(size[0],length,size[1]),mat,radius,group)
    obj.matrix_world = Matrix.Translation((pa+pb)*.5) @ (pb-pa).to_track_quat("Z","Y").to_matrix().to_4x4()
    return obj


def type_mesh(value, at, size, mat, yaw=0, face=None):
    curve = bpy.data.curves.new(value, type="FONT")
    curve.body = value
    curve.align_x = "CENTER"
    curve.align_y = "CENTER"
    curve.size = size * (1.6 if face else 1.0)
    curve.space_character = 1.10
    curve.extrude = .022
    curve.bevel_depth = .005
    curve.bevel_resolution = 2
    if face:
        curve.font = face
    obj = bpy.data.objects.new(value, curve)
    obj.matrix_world = Matrix.Translation(point(at)) @ Matrix.Rotation(yaw,4,"Z") @ Matrix.Rotation(pi/2,4,"X")
    bpy.context.collection.objects.link(obj)
    groups["Letters",mat].append(obj)


def plant(at, scale=1.0):
    x,y,z = at
    turn(at,[(r*scale,h*scale) for r,h in
             [(.16,0),(.20,.025),(.235,.35),(.253,.36),(.253,.407),(.201,.407),(.192,.36)]],TERRACOTTA)
    turn((x,y+.37*scale,z),[(.19*scale,0),(.19*scale,.018)],DARK)
    for i in range(10):
        a = i*2.39996
        reach = (.24 + .035*(i%4))*scale
        rise = (.27 + .07*(i%5))*scale
        base = (x,y+.38*scale,z)
        mid = (x+cos(a)*reach*.52,y+.38*scale+rise*.71,z+sin(a)*reach*.52)
        tip = (x+cos(a)*reach,y+.38*scale+rise,z+sin(a)*reach)
        extrusion([base,mid,tip],.009*scale,LEAF,sides=5)
        for edge in (-1,1):
            leaf = [(mid[0],mid[1],mid[2]),(tip[0]-sin(a)*edge*.095*scale,
                    tip[1]+.03*scale,tip[2]+cos(a)*edge*.095*scale),
                    (tip[0]+cos(a)*.13*scale,tip[1]-.065*scale,tip[2]+sin(a)*.13*scale)]
            mesh(leaf,[(0,1,2)],LEAF_LIGHT if i%3 == 0 else LEAF)



def flowerbox():
    rings=[]
    for y,w,d,r in [(0,1.16,.40,.13),(.065,1.23,.47,.14),(.40,1.45,.59,.18),
                    (.46,1.54,.64,.19),(.50,1.55,.65,.19),(.50,1.38,.53,.16),(.39,1.31,.49,.15)]:
        rings.append([(x,y,z) for x,z in round_rect(0,0,w,d,r)])
    loft(rings,TERRACOTTA,capped=False)
    rim=[(x,.483,z) for x,z in round_rect(0,0,1.533,.642,.185)]
    extrusion(rim+[rim[0]],.012,BRASS,sides=6)
    prism(round_rect(0,0,1.36,.516,.155),.405,.426,DARK)
    for i,x in enumerate((-.46,-.025,.43)):
        plant((x,.328,(-1)**i*.056),.51+i*.045)


def ac(at):
    x, y, z = at
    # Crisp folded sheet-metal cabinet (tiny 3mm chamfer, true 90-degree industrial edges)
    part((x, y, z + .165), (.78, .48, .31), IVORY, .003)
    # Stamped overhanging top cover plate with drip lip
    part((x, y + .246, z + .168), (.804, .024, .332), INOX, .002)
    # Bottom sheet-metal base pan
    part((x, y - .244, z + .165), (.79, .016, .318), STEEL, .002)
    # Vertical panel seam groove on front right separating fan bay from compressor service panel
    part((x + .125, y, z + .321), (.005, .474, .004), DARK, 0)
    # Recessed dark circular fan cavity + 3 pitched axial fan blades
    a = (x - .135, y, z + .320)
    cavity_rings = [
        [(a[0] + .184 * cos(tau * i / 28), a[1] + .184 * sin(tau * i / 28), a[2] + .004) for i in range(28)],
        [(a[0] + .176 * cos(tau * i / 28), a[1] + .176 * sin(tau * i / 28), a[2] - .018) for i in range(28)],
        [(a[0] + .170 * cos(tau * i / 28), a[1] + .170 * sin(tau * i / 28), a[2] - .030) for i in range(28)],
    ]
    loft(cavity_rings, DARK, capped=True, smooth=False)
    # Crisp outer fan shroud bezel ring
    shroud = [
        [(a[0] + r * cos(tau * i / 28), a[1] + r * sin(tau * i / 28), a[2] + dz) for i in range(28)]
        for r, dz in [(.182, -.002), (.196, .006), (.196, .012), (.180, .012), (.180, .001)]
    ]
    loft(shroud, STEEL, capped=False, smooth=False)
    # Central fan motor hub + 3 flat pitched impeller blades inside shroud
    hub = [
        [(a[0] + r * cos(tau * i / 12), a[1] + r * sin(tau * i / 12), a[2] + dz) for i in range(12)]
        for r, dz in [(.042, -.026), (.042, -.008), (.028, -.004)]
    ]
    loft(hub, BLACK, capped=True, smooth=False)
    for k in range(3):
        ang = k * tau / 3.0 + 0.35
        ca, sa = cos(ang), sin(ang)
        pa, qa = -sa, ca
        verts = [
            (a[0] + ca * .040 - pa * .022, a[1] + sa * .040 - qa * .022, a[2] - .019),
            (a[0] + ca * .040 + pa * .022, a[1] + sa * .040 + qa * .022, a[2] - .011),
            (a[0] + ca * .162 + pa * .048, a[1] + sa * .162 + qa * .048, a[2] - .007),
            (a[0] + ca * .162 - pa * .042, a[1] + sa * .162 - qa * .042, a[2] - .022),
        ]
        mesh(verts, [(0, 1, 2, 3)], BLACK, bevel=0)
    # Crisp concentric steel wire grille + 4 radial struts
    for r in (.172, .134, .096, .058):
        pts = [(a[0] + r * cos(tau * i / 24), a[1] + r * sin(tau * i / 24), a[2] + .013) for i in range(25)]
        extrusion(pts, .0030, STEEL, sides=6)
    for ang in (0.0, pi * 0.25, pi * 0.5, pi * 0.75):
        dx_g, dy_g = .186 * cos(ang), .186 * sin(ang)
        extrusion([(a[0] - dx_g, a[1] - dy_g, a[2] + .011), (a[0] + dx_g, a[1] + dy_g, a[2] + .011)],
                  .0032, STEEL, sides=5)
    # Crisp right-front compressor nameplate + stamped louver vents
    part((x + .255, y + .150, z + .322), (.145, .042, .004), DARK, .001)
    for i in range(8):
        part((x + .255, y - .165 + i * .034, z + .321), (.175, .009, .010), STEEL, .001)
    # Left-side intake louver panel
    for i in range(7):
        part((x - .392, y - .140 + i * .044, z + .165), (.008, .010, .225), DARK, .001)
    # Right-side plastic valve cover box + twin insulated refrigerant lines + drain hose
    part((x + .418, y - .125, z + .155), (.058, .155, .095), STEEL, .002)
    part((x + .420, y - .125, z + .203), (.050, .140, .006), DARK, .001)
    for off, rad, mat_p in ((.0, .016, IVORY), (.042, .013, IVORY), (-.036, .008, DARK)):
        extrusion([(x + .40, y - .165 + off, z + .14), (x + .51, y - .195 + off, z + .095),
                   (x + .56, y - .30 + off, z + .062), (x + .60, y - .64 + off, z + .052),
                   (x + .64, y - .70 + off, z + .028)], rad, mat_p, sides=8)
    # Crisp 90-degree galvanized angle-iron wall brackets + rubber vibration feet
    for dx in (-.255, .255):
        # Vertical wall flange + rib
        part((x + dx, y - .265, z + .012), (.040, .36, .010), STEEL, .001)
        part((x + dx, y - .265, z + .026), (.010, .34, .028), STEEL, .001)
        # Horizontal support rail
        part((x + dx, y - .262, z + .170), (.040, .012, .325), STEEL, .001)
        part((x + dx, y - .276, z + .170), (.010, .024, .320), STEEL, .001)
        # Diagonal brace strut
        beam((x + dx, y - .425, z + .022), (x + dx, y - .270, z + .285), (.024, .016), STEEL, radius=.001)
        # Rubber anti-vibration foot pads
        for fz in (.065, .265):
            part((x + dx, y - .252, z + fz), (.042, .012, .042), RUBBER, .001)


def window(x, y, z, w, h, glass=GLASS, group="Detail", frame=STEEL):
    # Crisp right-angle aluminum-alloy window assembly (1.5mm chamfer, recessed twin sliding sashes + transom)
    f_w = .044
    f_d = .094
    # Outer perimeter jambs, head & sill frame (clean non-overlapping butt joints)
    for dx in (-w / 2 + f_w / 2, w / 2 - f_w / 2):
        part((x + dx, y, z), (f_w, h - 2 * f_w, f_d), frame, .0015, group)
    for dy in (-h / 2 + f_w / 2, h / 2 - f_w / 2):
        part((x, y + dy, z), (w, f_w, f_d), frame, .0015, group)
    # Crisp protruding lower stone/concrete drip sill
    part((x, y - h / 2 - .022, z + .026), (w + .076, .044, .156), STONE, .002, group)
    # Upper fixed transom bar (at ~74% window height when tall enough)
    inner_w = w - 2 * f_w
    inner_h = h - 2 * f_w
    if h >= 0.95:
        transom_y = y + h * .22
        part((x, transom_y, z), (inner_w, .036, f_d - .010), frame, .0015, group)
        top_y0 = transom_y + .018
        top_y1 = y + h / 2 - f_w
        if glass and top_y1 > top_y0 + .04:
            part((x, (top_y0 + top_y1) * .5, z - .006), (inner_w - .004, top_y1 - top_y0 - .004, .008), glass, 0, group)
        sash_y0 = y - h / 2 + f_w
        sash_y1 = transom_y - .018
    else:
        sash_y0 = y - h / 2 + f_w
        sash_y1 = y + h / 2 - f_w
    # Twin offset sliding sashes on dual aluminum tracks (clean non-overlapping corner joints)
    sash_h = sash_y1 - sash_y0
    sash_cy = (sash_y0 + sash_y1) * .5
    sash_w = inner_w * .5 + .014
    st = .028
    sd = .026
    for side, sz in ((-1, .015), (1, -.013)):
        cx = x + side * (inner_w * .25 - .007)
        for dx in (-sash_w / 2 + st / 2, sash_w / 2 - st / 2):
            part((cx + dx, sash_cy, z + sz), (st, sash_h - 2 * st, sd), frame, .0012, group)
        for dy in (-sash_h / 2 + st / 2, sash_h / 2 - st / 2):
            part((cx, sash_cy + dy, z + sz), (sash_w, st, sd), frame, .0012, group)
        if glass:
            part((cx, sash_cy, z + sz), (sash_w - 2 * st + .004, sash_h - 2 * st + .004, .007), glass, 0, group)
    # Crisp central sash latch / crescent lock handle
    part((x + .006, sash_cy - sash_h * .04, z + .032), (.012, .072, .014), DARK, .001, group)



def side_openings(x, low, high, centers, width, sill, head, wall, group,
                  backing=False, material_glass=GLASS):
    """Masonry bands and piers leave actual apertures in the return elevation."""
    positive = 1 if x > 0 else -1
    front = -.30
    end = -9.87
    for y0,y1 in [(low,sill),(head,high)]:
        part((x,(y0+y1)/2,(end+front)/2),(.32,y1-y0,front-end),wall,.034,group)
    last=end
    for z in sorted(centers):
        edge=z-width/2
        part((x,(sill+head)/2,(last+edge)/2),(.32,head-sill,edge-last),wall,.03,group)
        for world_z in (z-width/2,z,z+width/2):
            part((x+positive*.042,(sill+head)/2,world_z),
                 (.107,head-sill+.025,.053),STEEL,.011,group)
        for height in (sill,head):
            part((x+positive*.050,height,z),(.105,.060,width+.045),STEEL,.01,group)
        part((x+positive*.041,(sill+head)/2,z),
             (.012,head-sill-.050,width-.045),material_glass,0,group)
        part((x+positive*.116,sill-.040,z),(.415,.078,width+.13),STONE,.026,group)
        if backing:
            part((x-positive*.225,(sill+head)/2,z),(.044,head-sill-.10,width+.028),
                 WALNUT if int(z*10)%4 else DARK,.015,group)
        last=z+width/2
    part((x,(sill+head)/2,(last+front)/2),(.32,head-sill,front-last),wall,.03,group)


def blade():
    prof = [(-.075,.28),(.075,.28),(.098,.40),(.098,1.34),
            (.065,1.49),(-.065,1.49),(-.098,1.34),(-.098,.40)]
    prism(prof,-1.03,1.03,STEEL,radius=.036)
    for x in (-.102,.102):
        part((x,0,.92),(.018,1.83,.99),GLOW,.008)
    for y in (-.79,.82):
        beam((0,y,.0),(0,y,.39),(.095,.09),INOX)
    part((0,0,.055),(.24,1.93,.10),INOX,.021)


def gate():
    for x in (-5.65,5.65):
        for y0,y1,w,d,mat in ((0,.10,1.43,1.79,DARK),(.10,.42,1.17,1.52,STONE),
                              (.42,.61,1.24,1.59,BRASS)):
            prism(round_rect(x,0,w,d,.13),y0,y1,mat,radius=.035)
        # Full I-profile columns, paired braces, rivets and bolted shoes.
        for z in (-.40,.40):
            profile = [(-.28,-.19),(.28,-.19),(.28,-.11),(.069,-.11),(.069,.11),
                       (.28,.11),(.28,.19),(-.28,.19),(-.28,.11),(-.069,.11),(-.069,-.11),(-.28,-.11)]
            prism([(x+dx,z+dz) for dx,dz in profile],.53,5.3,STEEL,radius=.013)
            for dy in (1.14,2.27,3.4,4.53):
                for sx in (-1,1):
                    turn((x+sx*.193,dy,z+.17),[(.032,0),(.038,.026)],BRASS,steps=6)
        for j in range(5):
            y = .62 + j*.92
            beam((x,y,-.41),(x,y+.85,.41),(.071,.065),BRASS)
            beam((x,y,.41),(x,y+.85,-.41),(.071,.065),INOX)
        for sign in (-1,1):
            part((x,2.28,sign*.63),(.12,3.1,.030),GLOW,.008)
    # Raised vault with open web truss and individually folded roofing panels.
    rings = []
    stations = 28
    for i in range(stations+1):
        x = -6.35+12.7*i/stations
        h = 5.10 + .89*(1-(x/6.38)**2)
        rings.append([(x,h-.14,-1.52),(x,h+.035,-1.57),(x,h+.19,-.26),
                      (x,h+.19,.26),(x,h+.035,1.57),(x,h-.14,1.52),
                      (x,h-.020,.22),(x,h-.020,-.22)])
    loft(rings,STEEL,"Canopy")
    for z in (-1.48,1.48):
        rim = [(r[0][0],r[0][1]+.093,z) for r in rings]
        extrusion(rim,.056,BRASS,"Canopy")
        extrusion([(x,y-.13,z*.989) for x,y,z in rim],.024,GLOW,"Canopy")
    for i in range(stations):
        x0,x1 = rings[i][0][0],rings[i+1][0][0]
        h0,h1 = rings[i][0][1]+.11,rings[i+1][0][1]+.11
        for z in (-.72,.72):
            beam((x0,h0-.61,z),(x1,h1,z),(.046,.052),BRASS,group="Canopy")
            beam((x0,h0,z),(x1,h1-.61,z),(.043,.049),STEEL,group="Canopy")
    for z in (-1.11,1.11):
        part((0,5.46,z),(5.05,1.33,.15),DARK,.067,"Canopy")
        part((0,4.83,z*1.06),(5.15,.05,.075),BRASS,.018,"Canopy")
        for x in (-2.40,2.4):
            part((x,5.50,z*1.075),(.044,1.05,.04),BRASS,.01,"Canopy")
        yaw = 0 if z > 0 else pi
        type_mesh("星光里",(0,5.59,z*1.087),.96,GLOW,yaw,TYPEFACE)
        type_mesh("STARLIGHT LANE",(0,5.13,z*1.091),.205,BRASS,yaw)
    for x in (-4.45,4.45):
        for z in (-1.04,1.04):
            turn((x,.015,z),[(.19,0),(.19,.024),(.139,.039)],INOX,steps=20)
            turn((x,.049,z),[(.115,0),(.115,.015)],GLOW,steps=20)


def chair(at=(0,0,0), wide=True):
    x,y,z = at
    w = .47 if wide else .39
    for s in (-1,1):
        side = [(x+s*w*.49,y+.027,z+.22),(x+s*w*.43,y+.42,z+.17),
                (x+s*w*.43,y+.46,z-.15),(x+s*w*.49,y+.83,z-.24)]
        extrusion(side,.017,STEEL)
        extrusion([(x+s*w*.47,y+.022,z-.24),(x+s*w*.43,y+.38,z-.15),
                   (x+s*w*.49,y+.66,z-.21)],.016,STEEL)
    for yy,zz in ((.40,.15),(.43,-.16),(.81,-.23),(.60,-.19)):
        extrusion([(x-w*.50,y+yy,z+zz),(x,y+yy+.014,z+zz+.022),(x+w*.50,y+yy,z+zz)],.02,STEEL)
    for i in range(15):
        xx = x+(i-7)*w/17
        extrusion([(xx,y+.441,z+.165),(xx,y+.431,z+.01),(xx,y+.451,z-.158)],.011,CANE,sides=5)
        extrusion([(xx,y+.56,z-.178),(xx,y+.67,z-.185),(xx,y+.815,z-.225)],.011,CANE,sides=5)
    for i in range(10):
        zz = z+.145-i*.030
        extrusion([(x-w*.49,y+.442,zz),(x,y+.448,zz),(x+w*.49,y+.442,zz)],.009,CANE,sides=5)


def stool(at):
    x,y,z = at
    for i in range(3):
        a = tau*i/3
        extrusion([(x+.24*cos(a),y+.016,z+.24*sin(a)),
                   (x+.18*cos(a),y+.25,z+.18*sin(a)),
                   (x+.114*cos(a),y+.71,z+.114*sin(a))],.017,STEEL)
    turn(at,[(.163,.245),(.166,.26),(.188,.26),(.19,.246),(.163,.244)],BRASS)
    turn(at,[(.19,.68),(.206,.72),(.198,.766),(.17,.777)],CUSHION)


def cup(at):
    turn(at,[(.057,0),(.05,.008),(.055,.062),(.079,.12),(.080,.127),
             (.069,.127),(.063,.097),(.047,.032)],CERAMIC,steps=16)
    x,y,z = at
    extrusion([(x+.06,y+.10,z),(x+.101,y+.10,z),(x+.113,y+.077,z),
               (x+.102,y+.061,z),(x+.056,y+.048,z)],.009,CERAMIC,sides=7)


def place_setting(at):
    turn(at,[(.078,0),(.146,.012),(.159,.029),(.153,.037),
             (.115,.024),(.042,.022)],CERAMIC,steps=20)
    x,y,z=at
    cup((x+.211,y,z+.04))


def bottle(at, variant):
    x,y,z = at
    h = [.29,.338,.264,.371][variant%4]
    r = [.038,.039,.050,.046][variant%4]
    mat = GREEN if variant%3 else AMBER
    turn(at,[(r*.8,0),(r,.019),(r,h*.57),(r*.96,h*.64),(r*.78,h*.70),
             (r*.40,h*.77),(r*.37,h*.94),(r*.48,h*.949),(r*.47,h)],mat,steps=14)
    turn((x,y+h*.16,z),[(r*1.015,0),(r*1.015,h*.29)],PACKS[variant%len(PACKS)],steps=14)
    turn((x,y+h*.97,z),[(r*.466,0),(r*.466,.019)],BRASS if variant%2 else BLACK,steps=10)


def pendant(at, index=0):
    x,y,z = at
    extrusion([(x,y+.67,z),(x,y+.15,z)],.012,BLACK)
    turn(at,[(.27,-.017),(.302,.013),(.217,.039),(.095,.166),(.051,.191),
             (.030,.169),(.07,.137),(.19,.026),(.27,-.017)],BRASS if index%2 else STEEL,steps=22)
    turn(at,[(.046,-.116),(.068,-.08),(.056,-.032),(.024,.025)],GLOW)
    coil = [(x+.014*cos(i*.91), y-.09+i*.003, z+.014*sin(i*.91)) for i in range(17)]
    extrusion(coil,.003,MILK,sides=6)


def counter(at, cafe=False):
    x,y,z = at
    profile = [(x+u,z+v) for u,v in [(-1.70,-.44),(1.57,-.44),(1.72,-.13),(1.75,.27),
                                        (1.55,.45),(.63,.50),(-.4,.66),(-1.3,.60),(-1.61,.44),(-1.74,.14)]]
    prism(profile,y+.06,y+.96,OAK,radius=.058)
    prism([(x+(a-x)*1.035,z+(b-z)*1.07) for a,b in profile],y+.965,y+1.067,
          IVORY if cafe else DARK,radius=.036)
    for i in range(23):
        u = -1.43+i*.128
        v = .52+.094*cos(u*1.5)-.023*u
        extrusion([(x+u,y+.113,z+v),(x+u,y+.915,z+v)],.019,WALNUT,sides=6)
    extrusion([(x-1.5,y+.226,z+.608),(x-.4,y+.226,z+.747),(x+.56,y+.226,z+.608),
               (x+1.57,y+.226,z+.538)],.022,BRASS)
    if cafe:
        espresso((x+.39,y+1.072,z+.08))
        for i in range(3):
            cup((x-.9+i*.223,y+1.07,z+.17))
    else:
        for i in range(6):
            bottle((x-.84+i*.31,y+1.07,z-.05),i)


def espresso(at):
    x,y,z = at
    tray = round_rect(x,z+.11,.94,.57,.092)
    prism(tray,y+.012,y+.068,INOX,radius=.012)
    for i in range(11):
        u = x+(i-5)*.072
        extrusion([(u,y+.074,z-.068),(u,y+.074,z+.345)],.006,STEEL,sides=5)
    for s in (-1,1):
        part((x+s*.389,y+.20,z-.034),(.158,.326,.43),TERRACOTTA,.049)
    part((x,y+.322,z-.10),(.90,.244,.41),INOX,.057)
    for s in (-1,1):
        turn((x+s*.19,y+.17,z+.139),[(.068,0),(.091,.021),(.071,.082)],INOX)
        extrusion([(x+s*.19,y+.198,z+.16),(x+s*.22,y+.190,z+.281),
                   (x+s*.25,y+.182,z+.349)],.016,BLACK)
    extrusion([(x+.41,y+.28,z+.11),(x+.494,y+.244,z+.17),(x+.45,y+.108,z+.230)],.013,INOX)
    for i in range(3):
        cup((x-.227+i*.215,y+.446,z-.034))


def shelf(at=(0,0,0), goods=True):
    x,y,z = at
    for sx in (-.94,.94):
        for zz in (-.20,.21):
            part((x+sx,y+1.05,z+zz),(.062,2.10,.064),STEEL,.013)
    for level in range(4):
        h = .24+level*.46
        part((x,y+h,z),(1.94,.055,.52),OAK,.019)
        part((x,y+h+.002,z+.25),(1.91,.030,.041),BRASS,.008)
        if not goods:
            continue
        for i in range(8):
            u = x+(i-3.5)*.218
            if (level+i)%5 == 0:
                turn((u,y+h+.033,z+.077),[(.05,0),(.05,.149),(.046,.16)],PACKS[(i+level)%6],steps=13)
            elif (i+level)%3 == 0:
                part((u,y+h+.143,z+.04),(.123,.218,.155),PACKS[(i+level)%6],.013)
            else:
                bottle((u,y+h+.033,z+.076),i+level)


def fridge(at):
    x,y,z = at
    part((x,y+1.03,z-.25),(1.82,2.05,.18),STONE,.045)
    for dx in (-.89,.89):
        part((x+dx,y+1.03,z),(.13,2.03,.68),IVORY,.037)
    for h in (.13,2.06):
        part((x,y+h,z),(1.76,.19,.65),STEEL,.027)
    for k in range(4):
        h = .34+k*.39
        part((x,y+h,z),(1.68,.037,.57),INOX,.018)
        for i in range(7):
            bottle((x+(i-3)*.225,y+h+.026,z+.055),i+k)
    for dx in (-.43,.43):
        window(x+dx,y+1.105,z+.326,.86,1.71)
        extrusion([(x+dx+.23,y+1.28,z+.354),(x+dx+.23,y+1.25,z+.409),
                   (x+dx+.23,y+.84,z+.409),(x+dx+.23,y+.80,z+.354)],.017,INOX)
    for sx in (-.764,.764):
        extrusion([(x+sx,y+.32,z+.28),(x+sx,y+1.91,z+.28)],.017,GLOW)


def menu(at):
    x,y,z=at
    for a in (-1,1):
        for dx in (-.24,.24):
            extrusion([(x+dx,y+.03,z+a*.236),(x+dx,y+.99,z+a*.025)],.020,OAK)
    part((x,y+.62,z+.116),(.45,.61,.057),BLACK,.018)
    for i,w in enumerate((.26,.29,.20,.25,.19,.21)):
        part((x,y+.812-i*.069,z+.147),(w,.013,.004),PAPER,.001)


def table(at=(0,0,0), patio=False):
    x,y,z=at
    for sx in (-1,1):
        for sz in (-1,1):
            extrusion([(x+sx*.51,y+.021,z+sz*.31),(x+sx*.44,y+.76,z+sz*.24)],.024,STEEL)
    prism(round_rect(x,z,1.33,.78,.17),y+.748,y+.81,OAK,radius=.016)
    for i in range(3):
        extrusion([(x-.53,y+.809,z+(i-1)*.16),(x+.53,y+.809,z+(i-1)*.16)],.003,WALNUT,sides=4)
    place_setting((x-.31,y+.814,z+.032))
    place_setting((x+.17,y+.814,z-.088))
    if patio:
        # Wicker chairs use local +Z as their facing direction. Rotate
        # about each seat centre before combining the terrace meshes.
        for seat, yaw in [((x,y,z+.71),pi), ((x-.93,y,z-.04),pi/2)]:
            start = {key:len(objects) for key, objects in groups.items()}
            chair((0,0,0))
            transform = Matrix.Translation(point(seat)) @ Matrix.Rotation(yaw,4,"Z")
            for key, objects in groups.items():
                for obj in objects[start.get(key,0):]:
                    obj.matrix_world = transform @ obj.matrix_world


def umbrella():
    table(patio=True)
    turn((0,0,0),[(.22,0),(.22,.046),(.125,.096)],DARK)
    extrusion([(0,.03,0),(0,2.78,0)],.027,BRASS)
    panels=8
    for p in range(panels):
        rings=[]
        for step in range(10):
            t=step/9
            ring=[]
            for j in range(9):
                u=j/8
                a=tau*(p+u)/panels
                r=.045+1.124*t
                y=2.71-.31*t**1.72-.044*sin(pi*u)*t**2
                ring.append((r*cos(a),y,r*sin(a)))
            rings.append(ring)
        verts=[v for ring in rings for v in ring]
        faces=[(a,a+1,a+10,a+9) for a in range(80) if a%9 != 8]
        mesh(verts,faces,CLOTH[p%2],smooth=True)
        rim=rings[-1]
        edge=[(x,y-.102-.014*cos(j*pi/2),z) for j,(x,y,z) in enumerate(rim)]
        faces=[(j,j+1,j+10,j+9) for j in range(8)]
        mesh(rim+edge,faces,CLOTH[p%2],smooth=True)
        rib=[(r[0][0],r[0][1]-.027,r[0][2]) for r in rings]
        extrusion(rib,.012,BRASS,sides=6)
        extrusion([(0,2.34,0),rib[-3]],.010,INOX,sides=6)
    turn((0,2.70,0),[(.055,0),(.055,.04),(.023,.078)],BRASS)


def grill():
    for sx in (-1,1):
        for z in (-.25,.25):
            extrusion([(sx*.57,0,z),(sx*.57,.80,z)],.033,STEEL)
    for y in (.27,.89):
        prism(round_rect(0,0,1.49,.67,.085),y-.035,y+.04,INOX,radius=.018)
    outer=round_rect(0,0,1.49,.67,.085)
    inner=round_rect(0,0,1.31,.52,.065)
    loft([[(x,y,z) for x,z in profile] for y,profile in
          ((.87,outer),(1.09,outer),(1.09,inner),(.97,inner))],STEEL,capped=False)
    for i in range(25):
        x=(i-12)*.052
        extrusion([(x,1.057,-.253),(x,1.057,.248)],.009,INOX,sides=6)
    for i in range(5):
        x=(i-2)*.16
        extrusion([(x,1.093,-.202),(x,1.093,.331)],.006,OAK,sides=6)
        for j in range(4):
            turn((x,1.084,(j-1.5)*.061),[(.018,0),(.031,.018),(.025,.046)],
                 TERRACOTTA if (i+j)%4 else LEAF,steps=9)
    for x in (-.77,.77):
        for z in (-.30,.30):
            extrusion([(x,1.05,z),(x,1.96,z)],.022,STEEL)
    hood=[]
    for y,w,d in [(1.90,1.76,.88),(1.985,1.76,.88),(2.135,1.28,.70),(2.34,.47,.41)]:
        hood.append([(x,y,z) for x,z in round_rect(0,0,w,d,min(.083,d*.21))])
    loft(hood,INOX,capped=False)
    extrusion([(0,2.28,0),(0,2.51,0),(.018,2.69,-.035),(.18,2.81,-.072),
               (.41,2.83,-.077),(.61,2.88,-.104),(.69,3.06,-.166),(.69,3.25,-.166)],.169,INOX,sides=16)
    for x in (-.57,-.38,-.21):
        bottle((x,.315,.10),int((x+1)*9))


def bin_asset():
    # Crisp architectural slatted steel street litter bin with flat rectangular ribs & sharp funnel rim
    turn((0, 0, 0), [(.215, 0), (.215, .048), (.198, .052), (.198, .645),
                     (.228, .650), (.228, .690), (.185, .690), (.155, .640),
                     (.155, .615), (.188, .615), (.188, .06)], DARK, steps=24)
    # 18 crisp rectangular brushed-steel vertical slats around perimeter
    for i in range(18):
        a = i * tau / 18.0
        ca, sa = cos(a), sin(a)
        pa, qa = -sa, ca
        r0, r1, hw = .208, .220, .013
        verts = [
            (ca * r0 - pa * hw, .058, sa * r0 - qa * hw),
            (ca * r0 + pa * hw, .058, sa * r0 + qa * hw),
            (ca * r1 + pa * hw, .058, sa * r1 + qa * hw),
            (ca * r1 - pa * hw, .058, sa * r1 - qa * hw),
            (ca * r0 - pa * hw, .642, sa * r0 - qa * hw),
            (ca * r0 + pa * hw, .642, sa * r0 + qa * hw),
            (ca * r1 + pa * hw, .642, sa * r1 + qa * hw),
            (ca * r1 - pa * hw, .642, sa * r1 - qa * hw),
        ]
        faces = [(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]
        mesh(verts, faces, INOX, bevel=.001)
    # Crisp upper and lower flat steel retaining bands
    for y0, y1 in ((.052, .080), (.618, .652)):
        turn((0, 0, 0), [(.220, y0), (.229, y0), (.229, y1), (.220, y1)], STEEL, steps=24)
    # Subtle brass trim band
    turn((0, 0, 0), [(.228, .650), (.233, .652), (.233, .670), (.228, .672)], BRASS, steps=24)


def cooler_fixture():
    fridge((0,0,0))


def storefront_design():
    script_dir = str(Path(__file__).resolve().parent)
    if script_dir not in sys.path:
        sys.path.insert(0, script_dir)
    import starlight_fronts
    return starlight_fronts, SimpleNamespace(**globals())


def storefront(index, floors):
    facade=COLORS[index]
    # Model 10 metres across and 10 metres deep. Z=0 is the doorway threshold.
    base=[(-4.97,-9.89),(4.97,-9.89),(4.97,-.34),(4.58,0),(-4.58,0),(-4.97,-.34)]
    prism(base,-.04,.018,STONE,radius=.016)
    for i in range(7):
        x=-4.5+i*1.5
        extrusion([(x,.021,-9.75),(x,.021,-.13)],.009,DARK,sides=4)
    for x in (-4.84,4.84):
        south_return = x < 0 if index in (0,1,3,4) else x > 0
        if (index in (4,6) and south_return) or index in (1,3):
            side_openings(x,.06,3.55,(-2.00,-4.20),1.76,.57,2.82,facade,"GroundWalls")
        else:
            part((x,1.77,-5),(.32,3.56,9.77),facade,.046,"GroundWalls")
        part((x,.15,-5),(.40,.30,9.76),STONE,.025,"GroundWalls")
    part((0,1.78,-9.86),(9.89,3.56,.28),IVORY,.048,"GroundWalls")
    for side in (-1,1):
        x=side*4.64
        prism([(side*4.34,.030),(side*4.65,.030),(side*4.96,-.28),(side*4.96,-.60),
               (side*4.46,-.53),(side*4.34,-.31)],.08,3.50,facade,"GroundWalls",.038)
        part((x,.18,-.19),(.61,.35,.55),STONE,.049)
        part((side*4.38,3.14,.05),(.43,.14,.35),BRASS,.03)
        xx=side*2.86
        window(xx,1.668,-.173,2.84,2.60,frame=(BRASS,WALNUT,INOX,OAK,BLACK,BRASS,STEEL)[index])
        part((xx,.257,-.17),(2.94,.47,.38),facade,.032)
        part((xx,.498,-.106),(3.0,.083,.565),STONE,.026)
        for k in range(4):
            rail_x=xx+(k-1.5)*.67
            part((rail_x,1.65,-.125),(.026,2.64,.042),INOX,.006)
    # A recessed opening with sliding panels parked at both jambs.
    for side in (-1,1):
        part((side*1.47,1.53,-.25),(.112,3.06,.23),STEEL,.025)
        window(side*1.11,1.46,-.343,.53,2.73,frame=(BRASS,WALNUT,INOX,OAK,BLACK,BRASS,STEEL)[index])
        extrusion([(side*.944,1.28,-.286),(side*.944,1.25,-.21),
                   (side*.944,.931,-.21),(side*.944,.895,-.286)],.019,BRASS)
    part((0,.030,-.25),(2.9,.032,.26),INOX,.009)
    part((0,2.951,-.23),(3.0,.124,.25),INOX,.021)
    part((0,3.093,-.20),(9.5,.29,.54),STEEL,.045,"GroundWalls")
    for h in (3.057,3.105,3.153):
        extrusion([(-4.7,h,.076),(4.7,h,.076)],.009,BRASS)
    design, builder = storefront_design()
    design.fascia(builder,index,facade)
    upper="Upper"
    height=3.88
    roof=height+(floors-1)*2.53
    for floor in range(floors-1):
        y0=height+floor*2.53
        part((0,y0+.34,-.15),(9.92,.68,.27),facade,.038,upper)
        part((0,y0+2.30,-.15),(9.92,.47,.27),facade,.039,upper)
        for x in (-4.72,-2.5,0,2.50,4.72):
            part((x,y0+1.37,-.12),(.51,2.19,.38),facade,.038,upper)
        for x in (-3.64,-1.25,1.25,3.64):
            window(x,y0+1.41,-.22,1.98,1.42,GLASS,upper)
            part((x,y0+.695,-.38),(2.03,.085,.41),STONE,.026,upper)
            part((x,y0+1.42,-.452),(1.87,1.355,.047),
                 (WALNUT,IVORY,DARK,BLACK)[(round(x)+floor+index)%4],.015,upper)
        for x in (-4.84,4.84):
            side_openings(x,y0,y0+2.53,(-8.46,-6.38,-4.30,-2.19),1.48,
                          y0+.68,y0+2.11,facade,upper,backing=True)
        part((0,y0+1.26,-9.87),(9.77,2.52,.28),facade,.044,upper)
    for y in (height,roof):
        prism(round_rect(0,-4.96,10.11,10.14,.23),y-.086,y+.059,STONE,upper,.036)
    for x in (-4.80,4.8):
        part((x,roof+.31,-4.95),(.23,.62,9.92),facade,.031,upper)
    for z in (-9.82,-.06):
        part((0,roof+.29,z),(9.84,.57,.23),facade,.035,upper)
    prism(round_rect(0,-4.96,9.52,9.51,.16),roof+.03,roof+.10,DARK,upper,.025)
    # Backsplash, baseboards and pilasters remain visible past the recessed glazing.
    for x in (-3.70,-1.84,0,1.84,3.70):
        part((x,1.55,-9.66),(.055,2.95,.086),BRASS,.011)
    part((0,.16,-9.66),(9.61,.28,.097),DARK,.021)
    for x in (-4.63,4.63):
        part((x,.153,-5.0),(.091,.26,8.99),WALNUT,.013)
    # Ground-floor fixtures are intentionally arranged around a clear centre aisle.
    before_interior = {key: len(objects) for key, objects in groups.items()}
    for x in (-2.27,2.27):
        for z in (-1.45,-4.05,-6.87):
            pendant((x,2.63,z),index)
    ac((3.89,2.505,-.005))
    plant((-3.98,.022,-.91),1.1)
    plant((4.02,.022,-6.94),1.11)
    menu((3.97,.022,.72))
    if index in (0,3,4):
        counter((-2.79,.022,-3.50),index==3)
        for i in range(3):
            stool((-3.61+i*.674,.022,-2.33))
        shelf((-2.83,.021,-6.31))
        for z in (-2.6,-5.3):
            table((2.89,.021,z))
            chair((2.94,.021,z+.713))
    elif index==2:
        for z in (-2.5,-4.57,-6.8):
            shelf((-2.98,.022,z))
        fridge((3.06,.022,-3.2))
        counter((2.78,.022,-6.29),True)
    elif index==1:
        for x in (-2.81,2.80):
            for z in (-2.4,-4.88,-7.23):
                table((x,.022,z))
                chair((x,.022,z+.713))
        shelf((-3.54,.022,-8.77))
    else:
        counter((-2.70,.022,-3.92))
        for z in (-2.8,-5.3,-7.65):
            table((2.88,.021,z))
            chair((2.91,.021,z+.71))
        if index==6:
            for z in (-6.3,-8.4):
                body=[[(u,h,v+z) for u,v in round_rect(-2.8,0,w,d,.12)]
                      for h,w,d in ((.02,.82,.62),(.64,.85,.67),(1.06,.85,.62),(1.24,.91,.73),(1.78,.89,.58))]
                loft(body,COLORS[6])
                part((-2.8,1.45,z+.305),(.75,.45,.066),BLACK,.031)
                part((-2.8,1.47,z+.346),(.61,.28,.018),GLOW,.008)
                turn((-2.82,1.14,z+.335),[(.018,0),(.019,.079),(.043,.083),(.04,.118)],CUSHION)

    for key in list(groups):
        previous = before_interior.get(key, 0)
        if previous < len(groups[key]):
            groups["Interior", key[1]].extend(groups[key][previous:])
            del groups[key][previous:]
        if not groups[key]:
            del groups[key]


def hotel():
    facade=COLORS[4]
    prism(round_rect(0,-5,9.98,9.96,.34),-.05,.025,STONE,radius=.025)
    for x in (-4.7,4.7):
        part((x,1.79,-4.99),(.52,3.60,9.9),facade,.067)
    part((0,1.79,-9.77),(9.8,3.60,.35),facade,.065)
    for x in (-3.7,-1.86,0,1.86,3.7):
        window(x,1.68,-.16,1.83,2.98)
        pendant((x,2.82,-1.6))
    counter((-2.7,.025,-3.45))
    plant((3.25,.024,-.82),1.23)
    canopy=[[(x,h,z) for x,z in round_rect(0,-.02,w,d,.30)] for h,w,d in
            ((2.93,9.36,2.36),(3.06,9.4,2.42),(3.26,8.8,2.10))]
    loft(canopy,BRASS)
    part((0,3.07,1.22),(8.5,.068,.04),GLOW,.010)
    for floor in range(1,18):
        y=3.55+(floor-1)*2.88
        prism(round_rect(0,-5,9.62,9.72,.34),y,y+.31,STONE,"Upper",.033)
        for x in (-4.63,4.63):
            part((x,y+1.52,-5),(.26,2.48,9.5),facade,.039,"Upper")
            for z in (-8.5,-6.5,-4.5,-2.5):
                part((x+(.145 if x>0 else -.145),y+1.54,z),(.045,1.9,1.56),DARK,.022,"Upper")
        for z in (-9.74,-.27):
            for x in (-4.38,-2.25,0,2.25,4.38):
                part((x,y+1.47,z),(.25,2.77,.23),facade,.019,"Upper")
            for x in (-3.3,-1.13,1.13,3.3):
                window(x,y+1.55,z,1.85,2.1,DARK,"Upper")
    y=3.55+17*2.88
    for h,w,d in [(y,10.16,10.2),(y+.18,9.93,9.98),(y+.29,9.57,9.65)]:
        prism(round_rect(0,-5,w,d,.36),h,h+.14,STONE,"Upper",.046)
    part((0,y+.62,-4.9),(6.68,.75,6.8),facade,.093,"Upper")


def export(name, build):
    if REQUESTED and name not in REQUESTED:
        return
    build()
    bpy.context.view_layer.update()
    depsgraph=bpy.context.evaluated_depsgraph_get()
    merged=[]
    for (group, mat), objects in groups.items():
        bm=bmesh.new()
        for obj in objects:
            effective=obj.evaluated_get(depsgraph)
            data=effective.to_mesh()
            data.transform(effective.matrix_world)
            bm.from_mesh(data)
            effective.to_mesh_clear()
        if not bm.loops.layers.uv:
            uv_layer = bm.loops.layers.uv.new("UVMap")
            for face in bm.faces:
                n = face.normal
                ax = max(range(3), key=lambda i: abs(n[i]))
                d0, d1 = (i for i in range(3) if i != ax)
                for loop in face.loops:
                    co = loop.vert.co
                    loop[uv_layer].uv = (co[d0] * 1.4, co[d1] * 1.4)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        data=bpy.data.meshes.new(f"{group}_{mat.name}")
        bm.to_mesh(data)
        bm.free()
        data.materials.append(mat)
        instance=bpy.data.objects.new(f"{group}_{mat.name}",data)
        bpy.context.collection.objects.link(instance)
        merged.append(instance)
    for objects in groups.values():
        for obj in objects:
            bpy.data.objects.remove(obj,do_unlink=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in merged:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUTPUT/f"{name}.glb"),export_format="GLB",
                              use_selection=True,export_yup=True,export_texcoords=True,
                              export_normals=True,export_tangents=True,
                              export_materials="EXPORT",export_animations=False)
    for obj in merged:
        bpy.data.objects.remove(obj,do_unlink=True)
    for data in list(bpy.data.meshes)+list(bpy.data.curves):
        if not data.users:
            bpy.data.batch_remove((data,))
    groups.clear()
    print(f"Exported {name}",flush=True)


if __name__ == "__main__":
    OUTPUT.mkdir(parents=True,exist_ok=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj,do_unlink=True)
    assets = {"portal": gate, "blade": blade, "hotel": hotel, "terrace": umbrella,
              "grill": grill, "chair": chair, "table": table, "planter": lambda: plant((0,0,0)),
              "flowerbox": flowerbox, "bin": bin_asset, "ac": lambda: ac((0,0,0)), "shelf": shelf, "cooler": cooler_fixture,
              "window": lambda: window(0,0,0,1.2,1.5)}
    design, builder = storefront_design()
    for i, kind in enumerate(("moon","barbecue","convenience","coffee","echo","ktv","arcade")):
        assets[kind]=lambda index=i: storefront(index,4 if index==5 else 2)
        assets["blade_" + kind]=lambda index=i: design.blade(builder,index)
    unknown = REQUESTED - set(assets)
    if unknown:
        raise ValueError(f"Unknown assets: {sorted(unknown)}")
    for name, build in assets.items():
        export(name,build)
