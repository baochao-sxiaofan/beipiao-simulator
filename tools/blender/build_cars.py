"""Generate the reference microvan, four sedan bodies and their wheels for the street scene.

Coordinates use metres and Godot axes. Cars face +X and the wheel axle is local +Y.
Run from Blender in background mode. Optional arguments after -- select assets by name.
"""
from math import cos, pi, sin, tau, exp
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
import build_starlight as m

# Godot uses the MobilityEnamel material name to assign each vehicle’s paint color.
PAINT = m.material("MobilityEnamel", (.42, .47, .52), .25, .32)
TRIM = m.material("CarTrimPlastic", (.052, .055, .060), .68, .05)
BUMPER_GREY = m.material("CarBumperGrey", (.17, .175, .185), .62, .06)
GLOSS_BLACK = m.material("CarGlossBlack", (.020, .022, .026), .12, .25)
GLASS = m.material("CarWindowGlass", (.028, .044, .059), .16, .20)
LAMP_LENS = m.material("CarLampLens", (.31, .36, .41), .18, .32)
GRILLE_MESH = m.material("CarGrilleMesh", (.085, .088, .091), .43, .35)
TYRE = m.material("CarTyreRubber", (.018, .020, .023), .88, .0)
ALLOY = m.material("CarAlloyRim", (.80, .82, .85), .24, .52)
RIM_DARK = m.material("CarRimDark", (.12, .125, .135), .36, .45)
STEEL_RIM = m.material("CarSteelRim", (.64, .66, .68), .34, .48)
CHROME = m.material("CarChrome", (.88, .91, .94), .20, .55)
HEADLAMP = m.material("CarHeadlamp", (.95, .96, .98), .08, .22)
DRL_WHITE = m.material("CarDRL", (.98, .99, 1.0), .05, .10, glow=.38)
TAILLAMP = m.material("CarTaillamp", (.68, .035, .024), .14, .16, glow=.14)
WULING_RED = m.material("CarEmblemRed", (.74, .035, .028), .20, .25)
AMBER = m.material("CarAmberLamp", (.84, .40, .04), .18, .14)
PLATE_BLUE = m.material("CarLicenseBlue", (.060, .20, .56), .34, .08)
PLATE_GREEN = m.material("CarLicenseGreen", (.18, .68, .40), .32, .08)
PLATE_WHITE = m.material("CarLicenseText", (.90, .91, .90), .38, .04)
BRAKE_DISC = m.material("CarBrakeDisc", (.42, .44, .46), .36, .88)


# ==============================================================================
# Core Spline + Boolean + BVH Conformal Projection Helpers
# ==============================================================================
def _catmull_rom_sample(stations, sub_steps=3):
    """Interpolate the loft stations without reversing a coordinate at a profile extremum."""
    n = len(stations)
    if n < 2 or sub_steps <= 1:
        return list(stations)
    out = []
    for i in range(n - 1):
        p0 = stations[max(0, i - 1)]
        p1 = stations[i]
        p2 = stations[i + 1]
        p3 = stations[min(n - 1, i + 2)]
        steps = sub_steps if i < n - 2 else sub_steps + 1
        for s in range(steps):
            t = s / float(sub_steps)
            t2 = t * t
            t3 = t2 * t
            row = []
            for a, b, c, d in zip(p0, p1, p2, p3):
                # Monotonicity-safe Catmull-Rom (gentle tension=0.42 prevents overshoot on sharp transitions)
                m1 = 0.42 * (c - a)
                m2 = 0.42 * (d - b)
                # Prevent overshoot beyond segment extremes on steep edges
                if (c - b) * m1 < 0:
                    m1 = 0.0
                if (c - b) * m2 < 0:
                    m2 = 0.0
                v = (2 * t3 - 3 * t2 + 1) * b + (t3 - 2 * t2 + t) * m1 + (-2 * t3 + 3 * t2) * c + (t3 - t2) * m2
                row.append(v)
            out.append(tuple(row))
    return out


def _lathe_y(profile, mat, steps=32, smooth=True, group="Detail"):
    """Revolve (y_axle, radius) around Godot local +Y axis (wheel axle = +Y)."""
    rings = [
        [(r * cos(tau * i / steps), y, r * sin(tau * i / steps)) for i in range(steps)]
        for y, r in profile
    ]
    m.loft(rings, mat, group=group, capped=False, smooth=smooth)


def _loft_obj(rings, mat, group="Detail", split_deg=42.0, cap_ends=True):
    """Create a solid closed loft mesh object with consistent outward normals + crisp EdgeSplit."""
    before = len(m.groups[group, mat])
    m.loft(rings, mat, group=group, capped=cap_ends, smooth=True)
    obj = m.groups[group, mat][before]
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    if split_deg is not None and split_deg < 179.0:
        es = obj.modifiers.new("AutoSharp", type="EDGE_SPLIT")
        es.use_edge_angle = True
        es.split_angle = split_deg * pi / 180.0
    return obj


def _make_wheel_cutter(wx, wy, r, depth=2.6):
    """Single watertight manifold arch-prism cutter along Godot Z (Blender Y) to cleanly carve wheel wells."""
    bm = bmesh.new()
    segs = 32
    y_low = wy - r - 0.22
    # 2D arch contour in Godot (x, y) at z = -depth/2: semicircle over top + flat bottom well below sill
    pts_2d = [(wx + r * cos(pi * k / segs), wy + r * sin(pi * k / segs)) for k in range(segs + 1)]
    pts_2d.append((wx - r, y_low))
    pts_2d.append((wx + r, y_low))
    v_front = [bm.verts.new(Vector(m.point((px, py, -depth * 0.5)))) for px, py in pts_2d]
    v_back = [bm.verts.new(Vector(m.point((px, py, depth * 0.5)))) for px, py in pts_2d]
    bm.faces.new(v_front)
    bm.faces.new(list(reversed(v_back)))
    n = len(pts_2d)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([v_front[i], v_front[j], v_back[j], v_back[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("_wheel_cut")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("_wheel_cut", me)
    bpy.context.collection.objects.link(obj)
    return obj


def _boolean_cut(target_obj, cutters, liner=None):
    """Apply Boolean DIFFERENCE cutters cleanly onto target_obj and restore EdgeSplit."""
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = target_obj
    target_obj.select_set(True)
    had_split = None
    for mod in list(target_obj.modifiers):
        if mod.type == "EDGE_SPLIT":
            had_split = mod.split_angle
            target_obj.modifiers.remove(mod)
    for cutter in cutters:
        if liner is not None:
            cutter.data.materials.append(liner)
        mod = target_obj.modifiers.new("Cut", type="BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        if liner is not None:
            mod.material_mode = "TRANSFER"
        mod.object = cutter
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
    if liner is not None:
        # Export the actual cut surfaces as a separate dark mesh, sharing the fender edge.
        material_slot = target_obj.data.materials.find(liner.name)
        assert material_slot > 0
        shell = bmesh.new()
        shell.from_mesh(target_obj.data)
        lining = shell.copy()
        bmesh.ops.delete(lining, geom=[f for f in lining.faces if f.material_index != material_slot], context="FACES")
        bmesh.ops.delete(shell, geom=[f for f in shell.faces if f.material_index == material_slot], context="FACES")
        for face in lining.faces:
            face.material_index = 0
        data = bpy.data.meshes.new("WheelWellLining")
        lining.to_mesh(data)
        lining.free()
        data.materials.append(liner)
        obj = bpy.data.objects.new("WheelWellLining", data)
        bpy.context.collection.objects.link(obj)
        m.groups["Detail", liner].append(obj)
        shell.to_mesh(target_obj.data)
        shell.free()
        target_obj.data.materials.pop(index=material_slot)
    if had_split is not None:
        es = target_obj.modifiers.new("AutoSharp", type="EDGE_SPLIT")
        es.use_edge_angle = True
        es.split_angle = had_split


def _make_bvh(obj):
    """Build a BVHTree in Blender coordinates from a body mesh object (ignoring EdgeSplit)."""
    bpy.context.view_layer.update()
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.transform(obj.matrix_world)
    bvh = BVHTree.FromBMesh(bm)
    bm.free()
    return bvh


def _b2g(v):
    """Convert Blender world Vector (x, -z_godot, y_godot) back to Godot (x, y, z) tuple."""
    return (v.x, v.z, -v.y)


def _project_pt(bvh, godot_pt, offset=0.0, ray_dir=None):
    """Snap a Godot 3D point onto the BVH body surface and push outward by `offset` along surface normal."""
    bp = Vector(m.point(godot_pt))
    if ray_dir is not None:
        bd = Vector(m.point(ray_dir)).normalized()
        # Start ray slightly outside along -ray_dir
        origin = bp - bd * 0.45
        hit, nrm, _, _ = bvh.ray_cast(origin, bd, 1.2)
        if hit is not None:
            if nrm.dot(bd) > 0:
                nrm = -nrm
            return _b2g(hit + nrm.normalized() * offset), _b2g(nrm.normalized())
    hit, nrm, _, _ = bvh.find_nearest(bp)
    if hit is None:
        return godot_pt, (0.0, 1.0, 0.0)
    return _b2g(hit + nrm.normalized() * offset), _b2g(nrm.normalized())


def _conformal_panel(bvh, grid_godot, out_offset, thickness, mat, ray_dir=None, corner_round=0.0):
    """Project a gridded trim panel onto the shell and give its perimeter thickness."""
    rows = len(grid_godot)
    cols = len(grid_godot[0])
    # Optionally pull the 4 corner vertices slightly toward center for clean rounded-rectangle windows/lamps
    g_pts = [[Vector(p) for p in row] for row in grid_godot]
    if corner_round > 0.0 and rows >= 3 and cols >= 3:
        for r, c in ((0, 0), (0, cols - 1), (rows - 1, 0), (rows - 1, cols - 1)):
            # Blend corner inward along both edges for smooth radiused corners
            nr = 1 if r == 0 else rows - 2
            nc = 1 if c == 0 else cols - 2
            avg = (g_pts[nr][c] + g_pts[r][nc]) * 0.5
            g_pts[r][c] = g_pts[r][c].lerp(avg, corner_round)

    front_pts = []
    back_pts = []
    for r in range(rows):
        frow, brow = [], []
        for c in range(cols):
            fp, fn = _project_pt(bvh, tuple(g_pts[r][c]), out_offset, ray_dir)
            bp = (fp[0] - fn[0] * thickness, fp[1] - fn[1] * thickness, fp[2] - fn[2] * thickness)
            frow.append(fp)
            brow.append(bp)
        front_pts.append(frow)
        back_pts.append(brow)

    verts = [front_pts[r][c] for r in range(rows) for c in range(cols)]
    off = rows * cols
    verts += [back_pts[r][c] for r in range(rows) for c in range(cols)]

    def fi(r, c): return r * cols + c
    def bi(r, c): return off + r * cols + c

    faces = []
    for r in range(rows - 1):
        for c in range(cols - 1):
            faces.append((fi(r, c), fi(r, c + 1), fi(r + 1, c + 1), fi(r + 1, c)))
            faces.append((bi(r, c), bi(r + 1, c), bi(r + 1, c + 1), bi(r, c + 1)))
    for c in range(cols - 1):
        faces.append((fi(0, c), bi(0, c), bi(0, c + 1), fi(0, c + 1)))
        faces.append((fi(rows - 1, c), fi(rows - 1, c + 1), bi(rows - 1, c + 1), bi(rows - 1, c)))
    for r in range(rows - 1):
        faces.append((fi(r, 0), fi(r + 1, 0), bi(r + 1, 0), bi(r, 0)))
        faces.append((fi(r, cols - 1), bi(r, cols - 1), bi(r + 1, cols - 1), fi(r + 1, cols - 1)))

    before = len(m.groups["Detail", mat])
    m.mesh(verts, faces, mat)
    obj = m.groups["Detail", mat][before]
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    for p in obj.data.polygons:
        p.use_smooth = True
    es = obj.modifiers.new("SharpRim", type="EDGE_SPLIT")
    es.use_edge_angle = True
    es.split_angle = 45.0 * pi / 180.0
    return obj


def _conformal_strip(bvh, pts_godot, out_offset, width, thickness, mat, ray_dir=None):
    """Project a 3D polyline onto `bvh` and extrude a crisp flush curved molding/DRL/slat/seam along it."""
    proj = []
    nrms = []
    for p in pts_godot:
        fp, fn = _project_pt(bvh, p, out_offset, ray_dir)
        proj.append(Vector(fp))
        nrms.append(Vector(fn).normalized())
    rings = []
    n = len(proj)
    for i in range(n):
        if i == 0:
            t = (proj[1] - proj[0]).normalized()
        elif i == n - 1:
            t = (proj[-1] - proj[-2]).normalized()
        else:
            t = (proj[i + 1] - proj[i - 1]).normalized()
        nrm = nrms[i]
        lat = t.cross(nrm)
        if lat.length < 1e-5:
            lat = Vector((0, 1, 0))
        else:
            lat.normalize()
        hw = width * 0.5
        p = proj[i]
        # Outer face at p, inner face sunk by thickness along -nrm so it embeds cleanly into body!
        rings.append([
            tuple(p - lat * hw - nrm * thickness),
            tuple(p + lat * hw - nrm * thickness),
            tuple(p + lat * hw),
            tuple(p - lat * hw),
        ])
    _loft_obj(rings, mat, split_deg=48.0, cap_ends=True)


def _box(at, size, mat, rad=.004):
    m.part(at, size, mat, rad)


def _linspace(a, b, n):
    if n <= 1:
        return [a]
    return [a + (b - a) * i / float(n - 1) for i in range(n)]


def _license_plate(at, facing, green=False, style="van"):
    x, y, z = at
    width = .446 if green else .431
    letters = TRIM if green else PLATE_WHITE
    _box(at, (.017, .122, width), PLATE_GREEN if green else PLATE_BLUE, .004)
    # One extruded inscription in a local typeface, scaled to the backing.
    registration = {"sport": "兴A·D52716", "compact": "兴A·2318K", "executive": "兴A·76219",
                    "van": "兴A·K8752", "hybrid": "兴A·F38729"}[style]
    m.type_mesh(registration, (x+facing*.010, y, z), .1, letters, facing*pi/2, m.TYPEFACE)
    obj = m.groups["Letters",letters][-1]
    obj.data.resolution_u = 2
    obj.data.bevel_depth = 0
    obj.data.extrude = .0012
    obj.data.space_character = 1.14
    bpy.context.view_layer.update()
    bb = [Vector(v) for v in obj.bound_box]
    size = Vector(tuple(max(v[k] for v in bb)-min(v[k] for v in bb) for k in range(3)))
    center = (bb[0]+bb[6])*.5
    obj.matrix_world = obj.matrix_world @ Matrix.Diagonal(((width-.048)/size.x,.073/size.y,1,1)) @ Matrix.Translation(-center)
    for side in (-1,1):
        _box((x+facing*.009,y+side*.054,z),(.002,.003,width-.014),letters,.0005)
        _box((x+facing*.009,y,z+side*(width*.5-.008)),(.002,.109,.003),letters,.0005)
        for sy in (-1,1):
            _box((x+facing*.011,y+sy*.046,z+side*.134),(.006,.009,.010),CHROME,.001)


def _sedan_grille(bvh, style):
    front = (-1, 0, 0)
    if style == "executive":
        profile = ((.324, .405), (.378, .499), (.530, .526), (.635, .493), (.672, .385))
    elif style == "hybrid":
        profile = ((.292, .525), (.326, .597), (.392, .636), (.590, .500), (.625, .446))
    else:
        profile = ((.341, .348), (.375, .456), (.506, .533), (.613, .449), (.635, .379))

    def width(y):
        for (y0, z0), (y1, z1) in zip(profile, profile[1:]):
            if y <= y1:
                return z0 + (z1 - z0) * (y - y0) / (y1 - y0)
        return profile[-1][1]

    lo, hi = profile[0][0], profile[-1][0]
    sample_y = sorted({*(_linspace(lo, hi, 16)), *(y for y, _ in profile)})
    rows = [[(2.30, y, z) for z in _linspace(-width(y), width(y), 23)] for y in sample_y]
    _conformal_panel(bvh, rows, .008, .017, GLOSS_BLACK, ray_dir=front, corner_round=.38)
    if style == "hybrid":
        # Black diamond mesh with the bright strip concentrated along its upper edge.
        vertices, faces = [], []
        for row, y in enumerate(_linspace(lo + .028, hi - .023, 10)):
            for column in range(-12, 13):
                z = (column + .5 * (row % 2)) * .057
                if abs(z) + .027 > min(width(y - .014), width(y + .014)):
                    continue
                k = len(vertices)
                outer = [(y, z - .027), (y + .013, z), (y, z + .027), (y - .013, z)]
                inner = [(y + (dy - y) * .62, z + (dz - z) * .70) for dy, dz in outer]
                for dy, dz in outer + inner:
                    p, _ = _project_pt(bvh, (2.30, dy, dz), .014, ray_dir=front)
                    vertices.append(p)
                faces.extend((k + j, k + (j + 1) % 4, k + 4 + (j + 1) % 4, k + 4 + j) for j in range(4))
        m.mesh(vertices, faces, GRILLE_MESH)
        _conformal_strip(bvh, [(2.30, hi + .006, z) for z in _linspace(-.459, .459, 23)],
                         .015, .024, .015, CHROME, ray_dir=front)
        return

    edges = [(2.30, y, width(y)) for y in sample_y]
    outline = [(2.30, hi, z) for z in _linspace(-width(hi), width(hi), 15)]
    outline += edges[-2::-1]
    outline += [(2.30, lo, z) for z in _linspace(width(lo), -width(lo), 15)[1:]]
    outline += [(x, y, -z) for x, y, z in edges[1:]]
    _conformal_strip(bvh, outline, .015, .027 if style == "executive" else .022, .024, CHROME, ray_dir=front)
    for y in _linspace(lo + .054, hi - .044, 4 if style == "executive" else 6):
        inset = width(y) - .026
        _conformal_strip(bvh, [(2.30, y, z) for z in _linspace(-inset, inset, 17)],
                         .013, .019 if style == "executive" else .012, .017,
                         CHROME if style == "executive" else GRILLE_MESH, ray_dir=front)
    if style == "executive":
        _conformal_strip(bvh, [(2.30, y, 0) for y in _linspace(lo + .016, hi - .020, 10)],
                         .019, .016, .021, CHROME, ray_dir=front)
        emblem, _ = _project_pt(bvh, (1.97, 1.0, 0), .007, ray_dir=(0, -1, 0))
        stanchion = (emblem[0], emblem[1] + .060, 0.0)
        m.beam(emblem, stanchion, (.007, .007), CHROME, radius=.002)
        crown = [(emblem[0], stanchion[1] + .024 * sin(a), .024 * cos(a))
                 for a in (tau * k / 18 for k in range(19))]
        m.extrusion(crown, .0037, CHROME, sides=6)
        return

    badge, _ = _project_pt(bvh, (2.30, .543, 0), .018, ray_dir=front)
    ring = [(badge[0], badge[1] + .031 * sin(a), .031 * cos(a)) for a in (tau * k / 18 for k in range(19))]
    m.extrusion(ring, .004, CHROME, sides=6)
    for z in (-.015, 0, .015):
        m.beam((badge[0], badge[1] - .010, z + .006), (badge[0], badge[1] + .011, z - .006),
               (.008, .005), CHROME, radius=.001)


# ==============================================================================
# 1. MODERN 19-INCH DUAL-TONE MULTI-SPOKE ALLOY WHEEL (Photos 2, 3, 4, 5)
# ==============================================================================
def _alloy_wheel(spoke_offsets, spoke_width, rim_radius):
    tire_width = .104
    tire_profile = [
        (-.085, rim_radius), (-.101, .261), (-tire_width, .285), (-.095, .303),
        (-.076, .314), (-.043, .315), (.043, .315), (.076, .314),
        (.095, .303), (tire_width, .285), (.101, .261), (.085, rim_radius), (-.085, rim_radius),
    ]
    _lathe_y(tire_profile, TYRE, steps=48)
    _lathe_y([(-.082, rim_radius - .015), (-.082, rim_radius + .003),
              (.082, rim_radius + .003), (.082, rim_radius - .015),
              (-.082, rim_radius - .015)], RIM_DARK, steps=48)
    for side in (-1.0, 1.0):
        # Bead and raised sidewall rib. The inner barrel is darker than the
        # machined face, leaving the brake disc visible between the spokes.
        _lathe_y([(side*y,r) for y,r in ((.100,.257),(.105,.260),(.104,.264),(.099,.266))],TYRE,steps=48)
        _lathe_y([(side*y,r) for y,r in ((.067,.162),(.069,.163),(.070,.173),(.064,.175))],RIM_DARK,steps=40)
        lip = [(side * y, rim_radius + r) for y, r in
               ((.074, -.013), (.094, -.012), (.098, -.003), (.088, .005), (.074, .003), (.074, -.013))]
        _lathe_y(lip, ALLOY, steps=48)
    _lathe_y([(-.031, .047), (-.031, .165), (.031, .165), (.031, .047), (-.031, .047)],
             BRAKE_DISC, steps=32)
    _lathe_y([(-.085, .001), (-.085, .048), (-.068, .065), (.068, .065),
              (.085, .048), (.085, .001), (-.085, .001)], RIM_DARK, steps=24)
    _lathe_y([(-.089, .001), (-.089, .028), (.089, .028), (.089, .001), (-.089, .001)],
             ALLOY, steps=20)
    for side in (-1.0, 1.0):
        _lathe_y([(side*y,r) for y,r in ((.089,.022),(.093,.021),(.093,.001))],GLOSS_BLACK,steps=20)
        for i in range(18):
            a = i*tau/18
            r = .142
            m.loft([[(r*cos(a)+.005*cos(tau*k/6),side*y,r*sin(a)+.005*sin(tau*k/6))
                     for k in range(6)] for y in (.029,.033)],RIM_DARK)
        for index in range(5):
            base = index * tau / 5.0
            for offset in spoke_offsets:
                spoke = []
                for radius, axial, angle, width in (
                    (.042, .077, base + offset * .32, spoke_width * 1.08),
                    (.090, .095, base + offset * .38 + .055, spoke_width * .90),
                    (.155, .102, base + offset * .64 + .067, spoke_width * .70),
                    (rim_radius - .006, .092, base + offset, spoke_width * .62),
                ):
                    spoke.append([
                        (radius * cos(angle) - sin(angle) * w, side * y,
                         radius * sin(angle) + cos(angle) * w)
                        for w, y in ((-width / 2, axial - .018), (width / 2, axial - .018),
                                     (width / 2, axial), (-width / 2, axial))
                    ])
                _loft_obj(spoke, ALLOY, split_deg=37)
                # Gunmetal recess running nearly to the lip of each spoke.
                if rim_radius > .23:
                    groove = []
                    for ring in spoke:
                        a,b = Vector(ring[2]),Vector(ring[3])
                        p,q = a.lerp(b,.58),a.lerp(b,.93)
                        groove.append([tuple(v+Vector((0,side*d,0)))
                                       for v,d in ((p,-.002),(q,-.002),(q,.0016),(p,.0016))])
                    _loft_obj(groove, RIM_DARK, split_deg=36)
            angle = base + pi / 5.0
            x, z = .039 * cos(angle), .039 * sin(angle)
            lug = [[(x + .006 * cos(a), side * y, z + .006 * sin(a))
                    for a in (tau * k / 6 for k in range(6))] for y in (.078, .093)]
            m.loft(lug, CHROME)


def car_wheel():
    _alloy_wheel((-.15, .15), .027, .226)


def sport_wheel():
    _alloy_wheel((-.123,.178), .036, .237)


# ==============================================================================
# 2. WULING SUNSHINE 13-INCH STAMPED-STEEL PERFORATED WHEEL (Photo 1!)
# ==============================================================================
def van_wheel():
    """Authentic Wuling Sunshine 13-inch stamped-steel wheel with 12 circular vent holes (r=0.278m)."""
    r = .278
    hw = .088
    tire_prof = [
        (-hw * .82, .160), (-hw * .98, .192), (-hw, .235), (-hw * .90, .269),
        (-hw * .68, r), (hw * .68, r), (hw * .90, .269), (hw, .235),
        (hw * .98, .192), (hw * .82, .160), (-hw * .82, .160),
    ]
    _lathe_y(tire_prof, TYRE, steps=32, smooth=True)
    # Clean separate outer barrel + solid dished steel disc (zero self-crossing lathe profile!)
    barrel_prof = [
        (-hw * .84, .148), (-hw * .86, .166), (-hw * .74, .170),
        (hw * .74, .170), (hw * .86, .166), (hw * .84, .148),
        (hw * .54, .142), (-hw * .54, .142), (-hw * .84, .148),
    ]
    _lathe_y(barrel_prof, STEEL_RIM, steps=32, smooth=True)
    for ys in (-1.0, 1.0):
        # Punch a solid pressed-steel dish so the openings have an actual wall and shadow.
        disc_rings = [
            [(radius * cos(tau * i / 48), ys * hw * axial, radius * sin(tau * i / 48))
             for i in range(48)]
            for axial, radius in ((.40, .151), (.57, .151), (.53, .082), (.73, .054), (.73, .004))
        ]
        dish = _loft_obj(disc_rings, STEEL_RIM)
        cutters = []
        for k in range(12):
            theta = k * tau / 12
            center_x, center_z = .115 * cos(theta), .115 * sin(theta)
            hole_rings = [
                [(center_x + .0115 * cos(a), ys * hw * axial, center_z + .0115 * sin(a))
                 for a in (tau * i / 12 for i in range(12))]
                for axial in (.30, .82)
            ]
            cutter = _loft_obj(hole_rings, STEEL_RIM, split_deg=None)
            m.groups["Detail", STEEL_RIM].remove(cutter)
            cutters.append(cutter)
        _boolean_cut(dish, cutters)
        for k in range(4):
            ang = k * tau / 4.0 + pi * 0.25
            cx, cz = cos(ang) * .042, sin(ang) * .042
            lug_rings = [
                [(cx + .0075 * cos(a), ys * hw * yk, cz + .0075 * sin(a))
                 for a in [tau * i / 6.0 for i in range(6)]]
                for yk in (.64, .78)
            ]
            if ys < 0:
                lug_rings = list(reversed(lug_rings))
            m.loft(lug_rings, CHROME, capped=True, smooth=False)
        cap_rings = [
            [(.024 * cos(a), ys * hw * yk, .024 * sin(a)) for a in [tau * i / 12.0 for i in range(12)]]
            for yk in (.66, .84)
        ]
        if ys < 0:
            cap_rings = list(reversed(cap_rings))
        m.loft(cap_rings, ALLOY, capped=True, smooth=True)


# ==============================================================================
# 3. WULING SUNSHINE MICROVAN (Photo 1: 五菱之光!)
# ==============================================================================
def van_body():
    """Build the high-roof microvan from reference 1."""
    def _van_ring(x, y_bot, y_sill, y_belt, y_roof, hw_bot, hw_belt, hw_roof, crown=.032):
        # Smooth 20-point automotive van cross-section with crisp side crease & gently arched roof!
        yb_lo = y_sill + (y_belt - y_sill) * .43
        yb_hi = y_sill + (y_belt - y_sill) * .84
        rise = y_roof - y_belt
        ym_w = y_belt + rise * .49
        shoulder = min(.077, rise * .24)
        hw_mw = (hw_belt + hw_roof) * .502
        return [
            (x, y_bot, -hw_bot * .86),
            (x, y_bot,  hw_bot * .86),
            (x, y_sill, hw_bot * .99),
            (x, yb_lo,  hw_belt * 1.01),
            (x, yb_hi,  hw_belt * 1.005),
            (x, y_belt, hw_belt * .99),
            (x, ym_w,   hw_mw),
            (x, y_roof - shoulder, hw_roof * .99),
            (x, y_roof - shoulder * .26, hw_roof * .90),
            (x, y_roof + crown * .72, hw_roof * .52),
            (x, y_roof + crown, 0.0),
            (x, y_roof + crown * .72, -hw_roof * .52),
            (x, y_roof - shoulder * .26, -hw_roof * .90),
            (x, y_roof - shoulder, -hw_roof * .99),
            (x, ym_w,  -hw_mw),
            (x, y_belt, -hw_belt * .99),
            (x, yb_hi,  -hw_belt * 1.005),
            (x, yb_lo,  -hw_belt * 1.01),
            (x, y_sill, -hw_bot * .99),
        ]

    # Long, flat cargo roof with a raked windscreen and a short bonnet.
    raw_stations = [
        # (x, y_bot, y_sill, y_belt, y_roof, hw_bot, hw_belt, hw_roof, crown)
        (-1.92, .30, .42, .94, 1.72, .62, .66, .56, .016),
        (-1.86, .25, .36, .95, 1.78, .73, .755, .63, .024),
        (-1.68, .24, .34, .96, 1.80, .75, .77, .645, .030),
        (-0.80, .24, .34, .96, 1.80, .75, .77, .645, .032),
        ( 0.40, .24, .34, .96, 1.80, .75, .77, .646, .026),
        ( 1.02, .24, .34, .97, 1.795, .75, .77, .643, .025),
        ( 1.14, .24, .34, .97, 1.748, .75, .77, .651, .024),
        ( 1.33, .24, .34, .98, 1.434, .75, .77, .681, .023),
        ( 1.54, .25, .35, .97, 1.083, .745, .765, .720, .023),
        ( 1.76, .26, .37, .80, .868, .73, .75, .709, .019),
        ( 1.89, .28, .40, .65, .75, .68, .719, .667, .011),
        ( 1.94, .32, .42, .57, .684, .58, .623, .580, .008),
    ]
    dense = _catmull_rom_sample(raw_stations, sub_steps=3)
    hull_obj = _loft_obj([_van_ring(*s) for s in dense], PAINT, split_deg=44.0)

    # Boolean-carve crisp circular wheel wells + open bottom sill cleanly!
    _boolean_cut(hull_obj, [
        _make_wheel_cutter(-1.18, .282, .328, depth=2.2),
        _make_wheel_cutter( 1.24, .282, .328, depth=2.2),
    ], liner=TRIM)

    # Project the glazing and trim onto the shaped metal panels.
    bvh = _make_bvh(hull_obj)

    # 2. SIGNATURE DARK-GREY MATTE WRAP-AROUND FRONT BUMPER (Photo 1's #1 visual cue!)
    def _bumper_ring(x, y0, y1, hw_lo, hw_hi):
        return [
            (x, y0, -hw_lo * .88), (x, y0, hw_lo * .88),
            (x, y0 + (y1 - y0) * .45, hw_hi),
            (x, y1 - .02, hw_hi * .99),
            (x, y1, hw_hi * .92), (x, y1 + .008, 0.0), (x, y1, -hw_hi * .92),
            (x, y1 - .02, -hw_hi * .99),
            (x, y0 + (y1 - y0) * .45, -hw_hi),
        ]
    fb_dense = _catmull_rom_sample([
        (1.53, .25, .57, .774, .782),
        (1.70, .25, .58, .767, .778),
        (1.86, .25, .59, .734, .750),
        (1.94, .26, .58, .660, .675),
        (1.98, .28, .56, .540, .560),
    ], sub_steps=3)
    fb_obj = _loft_obj([_bumper_ring(*s) for s in fb_dense], BUMPER_GREY, split_deg=48.0)
    _boolean_cut(fb_obj, [_make_wheel_cutter(1.24, .282, .330, depth=2.2)])
    fb_bvh = _make_bvh(fb_obj)

    # Wide lower front bumper intake grille (2 horizontal slats) + left/right fog pockets + blue plate
    lower_g = [[(1.99, yv, zv) for zv in _linspace(-.39, .39, 9)] for yv in _linspace(.41, .505, 4)]
    _conformal_panel(fb_bvh, lower_g, .008, .022, TRIM, ray_dir=(-1, 0, 0), corner_round=.25)
    for yv in (.438, .476):
        _conformal_strip(fb_bvh, [(1.99, yv, zv) for zv in _linspace(-.37, .37, 9)], .012, .014, .016, BUMPER_GREY, ray_dir=(-1, 0, 0))
    for side in (-1.0, 1.0):
        fog_z = _linspace(side * .44, side * .62, 5)
        if side < 0:
            fog_z = list(reversed(fog_z))
        fog_g = [[(1.96, yv, zv) for zv in fog_z] for yv in _linspace(.41, .50, 4)]
        _conformal_panel(fb_bvh, fog_g, .008, .022, TRIM, ray_dir=(-1, 0, 0), corner_round=.35)
    # License plate centered on lower bumper (Photo 1!)
    _license_plate((1.993, .344, 0.0), 1.0)

    # 3. UPPER BLACK GRILLE SLOT + ICONIC RED WULING WING EMBLEM + BIG CURVED CRYSTAL HEADLIGHTS (Photo 1!)
    ug_g = [[(1.96, yv, zv) for zv in _linspace(-.34, .34, 9)] for yv in _linspace(.585, .660, 4)]
    _conformal_panel(bvh, ug_g, .010, .024, TRIM, ray_dir=(-1, 0, 0), corner_round=.20)
    for yv in (.608, .638):
        _conformal_strip(bvh, [(1.96, yv, zv) for zv in _linspace(-.32, .32, 9)], .014, .010, .014, GLOSS_BLACK, ray_dir=(-1, 0, 0))

    # Iconic RED Wuling 5-diamond wing emblem projected right onto front hood nose!
    ep, _ = _project_pt(bvh, (1.92, .735, 0.0), .012, ray_dir=(-1, 0, 0))
    _box(ep, (.018, .034, .036), WULING_RED, .002)
    for side in (-1.0, 1.0):
        _conformal_strip(bvh, [(1.92, .725, side * .018), (1.92, .752, side * .055), (1.92, .775, side * .092)],
                         .012, .016, .016, WULING_RED, ray_dir=(-1, 0, 0))

    # Large curved crystal headlamps wrapping cleanly around BOTH front corners (Photo 1!)
    for side in (-1.0, 1.0):
        # Sample along an angled arc wrapping from front face (z=±0.35) around corner to side (x=1.66, z=±0.74)!
        hl_rows = []
        for yv in _linspace(.595, .790, 5):
            row = []
            for t in _linspace(0.0, 1.0, 7):
                ang = t * (pi * 0.44)  # 0 = front facing, 80° = side corner wrap
                px = 1.62 + cos(ang) * .42
                pz = side * (.35 + sin(ang) * .46)
                row.append((px, yv, pz))
            hl_rows.append(row if side > 0 else list(reversed(row)))
        # Crisp dark bezel outline + chrome reflector + bright crystal lens + amber corner!
        _conformal_panel(bvh, hl_rows, .010, .026, TRIM, ray_dir=(-0.78, 0.0, -side * 0.62), corner_round=.45)
        hl_inner = []
        for yv in _linspace(.608, .778, 5):
            row = []
            for t in _linspace(0.04, 0.95, 7):
                ang = t * (pi * 0.44)
                row.append((1.62 + cos(ang) * .42, yv, side * (.35 + sin(ang) * .46)))
            hl_inner.append(row if side > 0 else list(reversed(row)))
        ray = (-.78, 0.0, -side * .62)
        _conformal_panel(bvh, hl_inner, .014, .018, LAMP_LENS, ray_dir=ray, corner_round=.45)
        for center_t, lower_y, upper_y in ((.27, .635, .752), (.56, .635, .751)):
            reflectors = [
                [(1.62 + cos(t * pi * .44) * .42, y, side * (.35 + sin(t * pi * .44) * .46))
                 for t in _linspace(center_t - .11, center_t + .11, 5)]
                for y in _linspace(lower_y, upper_y, 5)
            ]
            _conformal_panel(bvh, reflectors, .020, .014, HEADLAMP, ray_dir=ray, corner_round=.65)
        for y in (.646, .698, .744):
            _conformal_strip(bvh, [(1.62 + cos(t * pi * .44) * .42, y,
                                   side * (.35 + sin(t * pi * .44) * .46))
                                  for t in _linspace(.14, .67, 9)],
                             .022, .008, .010, CHROME, ray_dir=ray)
        # Outer amber corner indicator inside headlamp
        amb_rows = [[(1.62 + cos(t * pi * 0.44) * .42, yv, side * (.35 + sin(t * pi * 0.44) * .46))
                     for t in (_linspace(0.74, 0.94, 4) if side > 0 else list(reversed(_linspace(0.74, 0.94, 4))))]
                    for yv in _linspace(.625, .745, 4)]
        _conformal_panel(bvh, amb_rows, .019, .016, AMBER, ray_dir=(-0.72, 0.0, -side * 0.70), corner_round=.35)
        # Hood shut-line creases rising cleanly from headlamp inner corners to windshield cowl
        _conformal_strip(bvh, [(1.88, .76, side * .45), (1.76, .87, side * .52), (1.60, .99, side * .59)],
                         .005, .007, .012, TRIM, ray_dir=(-0.7, -0.7, 0.0))

    # 4. REAR DARK-GREY BUMPER + FLUSH REAR LIFTGATE WINDOW + VERTICAL TAIL LIGHTS
    rb_dense = _catmull_rom_sample([
        (-1.53, .25, .46, .773, .777),
        (-1.69, .25, .49, .768, .778),
        (-1.84, .25, .52, .759, .768),
        (-1.92, .26, .53, .702, .722),
        (-1.96, .28, .51, .590, .610),
    ], sub_steps=3)
    rb_obj = _loft_obj([_bumper_ring(*s) for s in rb_dense], BUMPER_GREY, split_deg=48.0)
    _boolean_cut(rb_obj, [_make_wheel_cutter(-1.18, .282, .330, depth=2.2)])

    # Flush conformal rear liftgate window + black rubber gasket!
    rw_trim = [[(-1.96, yv, zv) for zv in _linspace(-.56, .56, 9)] for yv in _linspace(1.06, 1.66, 6)]
    _conformal_panel(bvh, rw_trim, .008, .024, TRIM, ray_dir=(1, 0, 0), corner_round=.32)
    rw_glass = [[(-1.96, yv, zv) for zv in _linspace(-.525, .525, 9)] for yv in _linspace(1.095, 1.625, 6)]
    _conformal_panel(bvh, rw_glass, .013, .020, GLASS, ray_dir=(1, 0, 0), corner_round=.32)
    # Tall vertical rear corner tail lamps projected onto rear corners
    for side in (-1.0, 1.0):
        z_arr = _linspace(side * .56, side * .71, 4)
        if side < 0:
            z_arr = list(reversed(z_arr))
        tl_g = [[(-1.96, yv, zv) for zv in z_arr] for yv in _linspace(.59, .99, 6)]
        _conformal_panel(bvh, tl_g, .014, .028, TAILLAMP, ray_dir=(0.88, 0.0, -side * 0.45), corner_round=.22)
        amb_g = [[(-1.96, yv, zv) for zv in z_arr] for yv in _linspace(.69, .78, 3)]
        _conformal_panel(bvh, amb_g, .018, .018, AMBER, ray_dir=(0.88, 0.0, -side * 0.45), corner_round=.15)
        rev_g = [[(-1.96, yv, zv) for zv in z_arr] for yv in _linspace(.60, .68, 3)]
        _conformal_panel(bvh, rev_g, .018, .018, HEADLAMP, ray_dir=(0.88, 0.0, -side * 0.45), corner_round=.15)
    # Rear blue license plate + liftgate handle
    rp, _ = _project_pt(bvh, (-1.96, .74, 0.0), .012, ray_dir=(1, 0, 0))
    _license_plate(rp, -1.0)
    hp, _ = _project_pt(bvh, (-1.96, .89, 0.0), .012, ray_dir=(1, 0, 0))
    _box(hp, (.024, .034, .16), TRIM, .004)

    # 5. FLUSH CONFORMAL FRONT WINDSHIELD + WIPERS + ROOF WHIP ANTENNA (Photo 1!)
    for z_width, base, height, offset, material in (
        (.664, 1.074, .655, .006, TRIM), (.637, 1.095, .610, .009, GLASS),
    ):
        windscreen = [[(1.62, base + height * t + .015 * u * u, u * z_width * (1.0 - .12 * t))
                       for u in _linspace(-1.0, 1.0, 17)]
                      for t in _linspace(0.0, 1.0, 13)]
        _conformal_panel(bvh, windscreen, offset, .014, material, ray_dir=(-1, 0, 0), corner_round=.5)
    for sz in (-.25, .21):
        _conformal_strip(bvh, [(1.60, 1.045, sz - .22), (1.60, 1.06, sz), (1.60, 1.055, sz + .22)],
                         .018, .014, .014, TRIM, ray_dir=(-0.82, -0.57, 0.0))
    # Signature front-center roof whip antenna (Photo 1!)
    ap, _ = _project_pt(bvh, (1.18, 1.85, 0.0), .004, ray_dir=(0, -1, 0))
    _box(ap, (.042, .020, .032), TRIM, .004)
    m.beam(ap, (ap[0] - .16, ap[1] + .21, 0.0), (.008, .008), TRIM, radius=.001)

    # 6. THREE RAZOR-CLEAN ROUNDED-CORNER SIDE WINDOWS + MIRRORS + SLIDING DOOR RAIL (Photo 1!)
    for side in (-1.0, 1.0):
        rd = (0.0, 0.0, -side)
        # Window 1: Front cab door window (angled forward edge following A-pillar!)
        for pad, off, mat in ((0.0, .008, TRIM), (.028, .013, GLASS)):
            rows = []
            for ty in _linspace(0.0, 1.0, 6):
                yv = (1.03 + pad) + ty * (.64 - 2 * pad)
                x_back = .67 + pad
                x_front = (1.42 - pad) - ty * .34  # Matches A-pillar slope!
                xs = _linspace(x_back, x_front, 7)
                if side < 0:
                    xs = list(reversed(xs))
                rows.append([(xv, yv, side * .85) for xv in xs])
            _conformal_panel(bvh, rows, off, .022, mat, ray_dir=rd, corner_round=.32)

        # Window 2 (Middle sliding door) & Window 3 (Rear cargo quarter) — crisp rounded rectangles!
        for wx0, wx1 in ((-.34, .52), (-1.62, -.48)):
            for pad, off, mat in ((0.0, .008, TRIM), (.028, .013, GLASS)):
                xs = _linspace(wx0 + pad, wx1 - pad, 7)
                if side < 0:
                    xs = list(reversed(xs))
                rows = [[(xv, yv, side * .85) for xv in xs] for yv in _linspace(1.03 + pad, 1.67 - pad, 6)]
                _conformal_panel(bvh, rows, off, .022, mat, ray_dir=rd, corner_round=.35)
            # Center sliding-window vertical divider bar on middle window (Photo 1!)
            if wx1 > 0.0:
                _conformal_strip(bvh, [(.09, yv, side * .85) for yv in _linspace(1.04, 1.66, 6)],
                                 .016, .022, .016, TRIM, ray_dir=rd)

        # Boxy matte-black corner-mounted wing mirrors (Photo 1!)
        mp, _ = _project_pt(bvh, (1.30, 1.07, side * .85), .006, ray_dir=rd)
        _box(mp, (.125, .105, .036), TRIM, .006)
        m.beam(mp, (mp[0] - .01, mp[1] + .03, side * .855), (.026, .024), TRIM, radius=.002)
        _box((mp[0] - .01, mp[1] + .063, side * .902), (.087, .146, .152), TRIM, .018)
        _box((mp[0] - .054, mp[1] + .063, side * .902), (.009, .112, .124), LAMP_LENS, .005)

        _conformal_strip(bvh, [(x, 1.705, side * .83) for x in _linspace(-1.73, .99, 18)],
                         .004, .012, .013, PAINT, ray_dir=rd)

        # Flush conformal door seams, horizontal front handle, vertical sliding-door handle, & rear sliding rail!
        _conformal_strip(bvh, [(.60, yv, side * .85) for yv in _linspace(.30, .98, 7)], .004, .007, .010, TRIM, ray_dir=rd)
        _conformal_strip(bvh, [(-.41, yv, side * .85) for yv in _linspace(.30, .98, 7)], .004, .007, .010, TRIM, ray_dir=rd)
        # Signature recessed horizontal sliding-door track rail along rear quarter (Photo 1!)
        _conformal_strip(bvh, [(xv, .78, side * .85) for xv in _linspace(-1.76, -.43, 10)], .007, .022, .014, TRIM, ray_dir=rd)
        # Front horizontal door handle + vertical sliding-door pull handle right behind B-pillar!
        fh, _ = _project_pt(bvh, (.69, .92, side * .85), .012, ray_dir=rd)
        _box(fh, (.105, .025, .022), TRIM, .004)
        sh, _ = _project_pt(bvh, (.45, .89, side * .85), .014, ray_dir=rd)
        _box(sh, (.026, .122, .026), TRIM, .005)
        # Clean lower dark rocker sill rail strictly between wheel arches
        _box((.03, .255, side * .756), (1.72, .042, .022), TRIM, .003)

    # Two low rain-gutter rails, cross bars and pressed cargo door swages.
    for side in (-1, 1):
        z = .535 * side
        for x in (-1.46, -.46, .58):
            foot, _ = _project_pt(bvh, (x, 1.94, z), .0, (0,-1,0))
            _box((x, (foot[1]+1.947)*.5, z), (.135, 1.947-foot[1], .063), TRIM, .009)
        m.extrusion([(-1.58,1.94,z),(-1.46,1.966,z),(.58,1.966,z),(.71,1.94,z)],.018,STEEL_RIM)
        for y in (.47,.505):
            _conformal_strip(bvh, [(x, y, side*.84) for x in _linspace(-.82,1.03,17)],
                             .006,.018,.012,PAINT,ray_dir=(0,0,-side))
    for x in (-1.46,.58):
        _box((x,1.975,0),(.055,.024,1.27),TRIM,.009)
    _box((0.0, .240, 0.0), (3.30, .040, 1.22), TRIM, .004)
    m.beam((-1.55, .21, -.36), (-1.92, .20, -.36), (.034, .034), STEEL_RIM, radius=.003)


# ==============================================================================
# 4. SEDANS: COMPACT (REFERENCE 2), EXECUTIVE (3), SPORT EV (4), HYBRID (5)
# ==============================================================================
def _build_sedan(style):
    sport = style == "sport"
    executive = style == "executive"
    hybrid = style == "hybrid"

    def _sedan_ring(x, y_bot, y_sill, y_mid, y_belt, y_roof, hw_bot, hw_mid, hw_belt, hw_roof, crown=.030, fender_lift=0.0):
        # Keep corresponding shoulder and roof points aligned as the glasshouse closes
        # into the bonnet and trunk. Blending keeps the reflections continuous.
        rise = y_roof - y_belt
        cabin_mix = min(1.0, max(0.0, (rise - .025) / .17))
        cabin_mix = cabin_mix * cabin_mix * (3.0 - 2.0 * cabin_mix)
        shoulder = y_belt + fender_lift
        center = y_roof + crown
        deck = [
            (shoulder, hw_belt * .94),
            (shoulder + .002, hw_belt * .85),
            (shoulder + (center - shoulder) * .40, hw_belt * .72),
            (shoulder + (center - shoulder) * .62, hw_belt * .57),
            (shoulder + (center - shoulder) * .80, hw_belt * .42),
            (center - .010, hw_belt * .22),
        ]
        cabin = [
            (shoulder, hw_belt * .94),
            (max(shoulder + .004, y_belt + .038), hw_belt * .90),
            (y_belt + rise * .42, hw_belt * .55 + hw_roof * .45),
            (y_roof - min(.070, rise * .23), hw_roof * 1.025),
            (y_roof - .007, hw_roof * .86),
            (y_roof + crown * .75, hw_roof * .49),
        ]
        # Separate rocker, lower scallop, convex belt and fender shoulders. The
        # waist pulls in between axles and flows out into the wheel arch lips.
        flare = sum(exp(-((x-axle)/.40)**2) for axle in (-1.36,1.40))
        waist = exp(-((x+.18)/.89)**4)
        depth = y_belt - y_sill
        half = [
            (y_sill-.035, hw_mid*.948),
            (y_sill, hw_mid*.967),
            (y_sill+.012, hw_mid*.968),
            (y_sill+.060, hw_mid*.966 - waist*.014),
            (y_sill+depth*.46, hw_mid*.988 - waist*.019 + flare*.012),
            (y_sill+depth*.70, hw_mid*.990 - waist*.009 + flare*.014),
            (y_sill+depth*.79, hw_mid*.996 + flare*.012),
            (y_sill+depth*.815, hw_mid*1.001 + flare*.012),
            (y_sill+depth*.85, hw_mid*.999 + flare*.010),
            (y_sill+depth*.932, hw_belt*1.009),
            *((dy + (cy - dy) * cabin_mix, dz + (cz - dz) * cabin_mix)
              for (dy, dz), (cy, cz) in zip(deck, cabin)),
        ]
        return [(x, y_bot, -hw_bot), (x, y_bot, hw_bot),
                *((x, y, z) for y, z in half), (x, center, 0.0),
                *((x, y, -z) for y, z in reversed(half))]

    if not sport:
        # The compact sedan establishes the shared axle and street clearance dimensions.
        raw = [
            # (x, y_bot, y_sill, y_mid, y_belt, y_roof, hw_bot, hw_mid, hw_belt, hw_roof, crown, fender_lift)
            (-2.23, .27, .37, .58, .82, .83, .54, .64, .58, .50, .014, .000),  # Rear tail tip
            (-2.14, .22, .32, .61, .90, .91, .72, .84, .79, .68, .022, .008),  # Rear ducktail deck
            (-1.86, .20, .30, .62, .93, .95, .78, .89, .86, .74, .024, .016),  # Rear deck / fastback glass base!
            (-1.52, .19, .29, .62, .93, 1.15, .79, .90, .87, .64, .028, .018), # Fastback rear slope!
            (-1.12, .19, .29, .62, .92, 1.35, .79, .91, .88, .59, .030, .016), # C-pillar shoulder
            (-0.68, .19, .28, .61, .91, 1.405, .78, .89, .86, .58, .032, .004),# Rear roof peak
            ( 0.08, .19, .28, .60, .89, 1.400, .78, .89, .86, .58, .032, .004),# Front roof peak
            ( 0.36, .19, .28, .59, .88, 1.345, .78, .89, .86, .59, .028, .006),# Windshield header!
            ( 0.68, .19, .29, .59, .88, 1.11, .78, .90, .87, .66, .022, .010), # Mid windshield rake
            ( 0.96, .19, .29, .59, .87, .89,  .78, .90, .87, .74, .026, .014), # Windshield cowl base!
            ( 1.40, .20, .30, .58, .82, .84,  .78, .91, .87, .76, .034, .022), # Over front wheel arch
            ( 1.88, .21, .31, .56, .73, .75,  .73, .86, .81, .70, .028, .010), # Sleek sloping hood
            ( 2.10, .23, .32, .51, .685, .696, .68, .772, .725, .62, .017, .010),
            ( 2.23, .255, .335, .488, .638, .651, .55, .650, .604, .51, .009, .000),
        ]
    else:
        # Photo 4 (Xiaomi SU7): Sleek low-slung EV fastback coupe-sedan (L=4.48m, W=1.82m, H=1.39m)
        raw = [
            (-2.24, .25, .35, .56, .81, .82, .54, .65, .58, .50, .014, .000),
            (-2.12, .20, .30, .59, .89, .90, .74, .86, .81, .70, .022, .012),
            (-1.90, .18, .28, .60, .92, .93, .80, .91, .87, .74, .024, .022),  # Sweeping fastback tail
            (-1.50, .18, .28, .60, .92, 1.13, .81, .92, .88, .63, .028, .026), # Fastback glass slope
            (-1.02, .18, .27, .59, .90, 1.325, .80, .91, .88, .58, .030, .018),# Sleek coupe C-pillar
            (-0.48, .18, .27, .58, .88, 1.365, .78, .89, .86, .57, .032, .006),# Low coupe roof crown
            ( 0.14, .18, .27, .57, .87, 1.345, .78, .89, .86, .57, .030, .008),# Front roof
            ( 0.44, .18, .27, .57, .86, 1.265, .79, .90, .86, .59, .026, .012),# Sleek raked windshield header
            ( 0.78, .18, .28, .57, .85, 1.04, .79, .90, .87, .66, .020, .018), # Steep fastback windshield
            ( 1.06, .18, .28, .57, .84, .85,  .79, .90, .87, .74, .016, .024), # Low EV cowl
            ( 1.40, .19, .29, .56, .75, .76,  .80, .92, .88, .76, .010, .046), # SIGNATURE SU7 raised front fenders!
            ( 1.90, .20, .29, .51, .63, .64,  .74, .86, .80, .68, .012, .024), # Ultra-low diving EV hood!
            ( 2.15, .21, .30, .44, .53, .54,  .64, .74, .66, .56, .010, .006), # Aerodynamic nose
            ( 2.24, .22, .31, .38, .46, .47,  .48, .56, .48, .42, .008, .000), # Razor-low front nose lip
        ]

    if executive:
        raw[2:9] = [
            (-1.86, .20, .30, .618, .940, .970, .79, .895, .866, .72, .024, .011),
            (-1.52, .19, .29, .621, .937, 1.144, .79, .899, .868, .65, .026, .013),
            (-1.12, .19, .29, .620, .932, 1.349, .79, .903, .866, .592, .030, .012),
            (-.68, .19, .28, .610, .918, 1.428, .79, .898, .861, .584, .032, .006),
            (.08, .19, .28, .602, .896, 1.415, .79, .900, .864, .590, .031, .007),
            (.36, .19, .28, .598, .884, 1.366, .79, .904, .870, .611, .026, .009),
            (.68, .19, .29, .598, .880, 1.128, .79, .907, .875, .677, .023, .009),
        ]
        raw[-3:] = [
            (1.88, .21, .31, .567, .762, .783, .75, .868, .836, .72, .026, .012),
            (2.12, .229, .322, .535, .716, .729, .68, .789, .748, .65, .017, .005),
            (2.23, .250, .329, .506, .681, .693, .56, .674, .633, .56, .010, .000),
        ]
    elif hybrid:
        raw[2:6] = [
            (-1.88, .199, .294, .605, .922, .955, .79, .892, .866, .73, .024, .016),
            (-1.52, .19, .29, .609, .928, 1.180, .79, .900, .874, .65, .028, .019),
            (-1.08, .19, .28, .612, .932, 1.372, .79, .901, .877, .60, .029, .012),
            (-.66, .19, .28, .61, .920, 1.421, .79, .893, .869, .592, .031, .006),
        ]
        raw[-3:] = [
            (1.88, .21, .30, .564, .751, .767, .744, .858, .818, .698, .024, .014),
            (2.11, .225, .312, .537, .703, .718, .698, .795, .745, .650, .017, .004),
            (2.23, .244, .321, .519, .670, .683, .607, .708, .654, .560, .009, .000),
        ]

    # Each roof has its own silhouette. Keep the cutoff planes and axle
    # spacing identical so parked and live cars share the same road footprint.
    lift = {"compact": .058, "executive": .031, "hybrid": .096, "sport": .0}[style]
    for i, station in enumerate(raw):
        row = list(station)
        x = row[0]
        cabin = max(0,min(1, (row[5]-row[4]-.03)/.30))
        row[5] += cabin*lift
        row[9] += cabin*(.035 if hybrid else .018)
        if executive and x < -1.28:
            row[5] -= .108 * exp(-((x+1.52)/.23)**2)
        if hybrid and x < -.75:
            row[5] += .136 * exp(-((x+1.48)/.34)**2)
        if x > 1.65:
            # A continuous lower lip prevents the splitter breaking through.
            row[1], row[2] = (.157,.237) if sport else (.175,.258)
            row[6] += .031
            row[7] += .018
            row[8] += .025
            row[4] += .078 if sport else .041
            row[5] += .078 if sport else .041
        if x < -1.65:
            row[1], row[2] = .166,.252
        raw[i] = row
    dense = _catmull_rom_sample(raw, sub_steps=5)
    hull_obj = _loft_obj([_sedan_ring(*s) for s in dense], PAINT, split_deg=44.0)

    # Boolean-carve crisp circular wheel wells at rear x=-1.36 & front x=1.40 (r_wheel=0.315 -> cut r=0.366)
    _boolean_cut(hull_obj, [
        _make_wheel_cutter(-1.36, .318, .368, depth=2.5),
        _make_wheel_cutter( 1.40, .318, .368, depth=2.5),
    ], liner=TRIM)

    # Project trim onto the sedan shell after cutting the wheel arches.
    bvh = _make_bvh(hull_obj)

    # ==========================================================================
    # Windscreen, side windows and backlight
    # ==========================================================================
    # Front windshield
    ws_x0, ws_x1 = (.978, .275) if not sport else (1.072, .31)
    rear_x0, rear_x1 = (-.91, -1.70) if executive else (-1.08, -1.87) if hybrid else (-.995, -1.79)
    roof_ray = (0, -1, 0)
    for start, end, start_width, end_width in (
        (ws_x0, ws_x1, .662, .520),
        (rear_x0, rear_x1, .509, .613),
    ):
        rows = [
            [(start + (end - start) * t - .024 * u * u, 1.52, u * (start_width + (end_width - start_width) * t))
             for u in _linspace(-1.0, 1.0, 19)]
            for t in _linspace(0.0, 1.0, 16)
        ]
        _conformal_panel(bvh, rows, .011, .021, GLASS, ray_dir=roof_ray, corner_round=.55)
        for edge in (0,-1):
            _conformal_strip(bvh,[row[edge] for row in rows[1:-1]],.014,.013,.010,TRIM,roof_ray)
    for z0, z1 in ((-.53, -.055), (-.08, .45)):
        _conformal_strip(bvh, [(ws_x0 - .026 - z * .02, 1.50, z) for z in _linspace(z0, z1, 7)],
                         .020, .016, .014, TRIM, ray_dir=roof_ray)

    if not sport:
        ap, _ = _project_pt(bvh, (-.79, 1.68, 0.0), .002, ray_dir=roof_ray)
        fin = [[(ap[0] + dx, ap[1] + dy, z) for dy, z in ((-.009, -half), (-.009, half), (height, 0))]
               for dx, half, height in ((-.065, .012, .009), (-.038, .017, .046),
                                        (.005, .015, .036), (.077, .008, .002))]
        _loft_obj(fin, PAINT, split_deg=55)
    else:
        # Photo 4 SU7: Panoramic dark glass roof connecting front windshield to rear fastback glass!
        pano_rows = [[(xv, 1.48, zv) for zv in _linspace(-.519, .519, 17)]
                     for xv in _linspace(-1.034, ws_x1 - .022, 18)]
        _conformal_panel(bvh, pano_rows, .009, .015, GLASS, ray_dir=roof_ray, corner_round=.18)
        # Signature sleek black pebble LiDAR pod centered at top of windshield (Photo 4!)
        lp, _ = _project_pt(bvh, (.38, 1.40, 0.0), .006, ray_dir=(0, -1, 0))
        lidar_rings = [
            [(lp[0] + dx, lp[1] - .008, -w), (lp[0] + dx, lp[1] - .008, w),
             (lp[0] + dx, lp[1] + h, w * .62), (lp[0] + dx, lp[1] + h + .006, 0.0), (lp[0] + dx, lp[1] + h, -w * .62)]
            for dx, h, w in ((-.13, .016, .055), (-.03, .048, .082), (.07, .042, .078), (.15, .012, .048))
        ]
        _loft_obj(lidar_rings, GLOSS_BLACK, split_deg=55.0)

    # Side greenhouse windows (ONE sleek sweeping arch per side, cleanly split by flush gloss-black B-pillar!)
    dlo_mat = CHROME if not sport else GLOSS_BLACK
    for side in (-1.0, 1.0):
        rd = (0.0, 0.0, -side)
        win_x0 = -1.49 if hybrid else -1.21 if executive else -1.30
        win_x1 = .855 if sport else .792
        def _win_y_bot(x):
            return (.894 if sport else .923) - .018*x + (.034 if sport else .016)*max(0,-x-.75)
        def _win_y_top(x):
            peak = (1.294 if sport else 1.344) + lift + (.014 if executive else 0)
            start = -.64 if hybrid else -.53
            if x < start:
                t = (start-x)/(start-win_x0)
                return peak - .014 - (peak-_win_y_bot(win_x0)-.045)*t**1.50
            if x > .14:
                t = (x-.14)/(win_x1-.14)
                return peak-.012 - (peak-_win_y_bot(win_x1)-.052)*t**1.40
            return peak - .012*((2*x-start-.14)/(.14-start))**2

        # Build sweeping flush dark-tinted side window glass conforming 100% to cabin tumblehome!
        xs_w = _linspace(win_x0 + .012, win_x1 - .012, 29)
        if side < 0:
            xs_w = list(reversed(xs_w))
        win_grid = []
        for ty in _linspace(0.0, 1.0, 8):
            row = []
            for xv in xs_w:
                yb = _win_y_bot(xv)
                yt = _win_y_top(xv)
                yv = yb + (yt - yb) * ty
                row.append((xv, yv, side * .95))
            win_grid.append(row)
        _conformal_panel(bvh, win_grid, .014, .026, GLASS, ray_dir=rd, corner_round=.22)

        # Continuous curved DLO window trim surround (Chrome on exec sedan Photos 2/3/5, Gloss-Black on EV Photo 4!)
        top_edge = [(xv, _win_y_top(xv), side * .95) for xv in _linspace(win_x0 + .018, win_x1 - .018, 27)]
        bot_edge = [(xv, _win_y_bot(xv), side * .95) for xv in _linspace(win_x0 + .015, win_x1 - .015, 27)]
        _conformal_strip(bvh, top_edge, .019, .018, .018, dlo_mat, ray_dir=rd)
        _conformal_strip(bvh, bot_edge, .019, .018, .018, dlo_mat, ray_dir=rd)
        # Flush gloss-black B-pillar + rear quarter glass divider sitting cleanly over side glass!
        _conformal_strip(bvh, [(-.22, yv, side * .95) for yv in _linspace(_win_y_bot(-.22), _win_y_top(-.22), 8)],
                         .018, .082, .018, GLOSS_BLACK, ray_dir=rd)
        _conformal_strip(bvh, [(-.96, yv, side * .95) for yv in _linspace(_win_y_bot(-.96), _win_y_top(-.96), 7)],
                         .018, .026, .016, GLOSS_BLACK, ray_dir=rd)

        # Conformal crisp door shut lines (ZERO curved C-arcs!)
        rd_side = (0.0, 0.0, -side)
        for x0, x1, y1 in ((.67, .76, _win_y_bot(.76)), (-.19, -.22, _win_y_bot(-.22)), (-.96, -1.13, _win_y_bot(-1.13))):
            _conformal_strip(bvh, [(x0 + (x1 - x0) * t * t, .292 + (y1 - .292) * t, side * .96)
                                   for t in _linspace(0.0, 1.0, 32)],
                             .006, .008, .011, TRIM, ray_dir=rd_side)
        _conformal_strip(bvh, [(x, .301, side * .96) for x in _linspace(-.96, .68, 16)],
                         .0035, .008, .010, TRIM, ray_dir=rd_side)
        if executive or hybrid:
            _conformal_strip(bvh, [(x, .840 - .029 * sin(pi * t), side * .96)
                                   for t, x in zip(_linspace(0, 1, 15), _linspace(-1.60, .93, 15))],
                             .004, .008, .009, PAINT, ray_dir=rd_side)
        # Round over the wheel openings and carry a fine shadow line through
        # the fender, all projected onto the actual boolean-cut sheet metal.
        for axle in (-1.36,1.40):
            for r, off, width, mat in ((.379,.009,.020,TRIM if hybrid else PAINT),(.399,.004,.008,PAINT)):
                arc = [(axle+r*cos(a), .318+r*sin(a), side*.96)
                       for a in _linspace(-.12,pi+.12,39)]
                _conformal_strip(bvh, arc, off,width,.014,mat,rd_side)
        # The fixed caliper sits between the revolving disc and rim.
        for axle in (-1.36,1.40):
            track = .805 if sport else .795
            x = axle + (.125 if axle < 0 else -.125)
            _box((x,.334,side*(track+.048)),(.073,.14,.030),WULING_RED if sport else RIM_DARK,.013)
            _box((x,.334,side*(track+.065)),(.018,.085,.005),CHROME,.002)
        # Bonnet shut line above the lamp and a second raised crease catching sky.
        for d,mat in ((.0,TRIM),(-.075,PAINT)):
            line = [(1.005+t*.97, 1.1, side*(.672+d-.155*t+.018*sin(t*pi)))
                    for t in _linspace(0,1,21)]
            _conformal_strip(bvh,line,.004,.006 if mat==TRIM else .016,.010,mat,(0,-1,0))
        # Lower aerodynamic gloss-black side skirt + chrome lower door strip (Photo 3!)
        _conformal_strip(bvh, [(x, .276, side * .96) for x in _linspace(-.941, .946, 21)],
                         .011, .042, .020, GLOSS_BLACK, ray_dir=rd_side)
        if not sport:
            _conformal_strip(bvh, [(xv, .285, side * .96) for xv in _linspace(-.90, .92, 10)],
                             .009, .018, .014, CHROME, ray_dir=rd_side)
        # Door handles (chrome-topped on exec sedan, flush dark aero on EV!)
        for hx in (.14, -.68):
            hp, _ = _project_pt(bvh, (hx, .785 if not sport else .765, side * .96), .010, ray_dir=rd_side)
            if not sport:
                _box(hp, (.148, .024, .026), PAINT, .004)
                _box((hp[0], hp[1] + .010, hp[2] + side * .010), (.134, .008, .010), CHROME, .001)
            else:
                _box(hp, (.142, .024, .010), GLOSS_BLACK, .003)
        if sport:
            # Front fender aero vent garnish behind front wheel (Photo 4!)
            vp, _ = _project_pt(bvh, (.86, .74, side * .96), .008, ray_dir=rd_side)
            _box(vp, (.18, .040, .014), GLOSS_BLACK, .004)

        # Aerodynamic sculpted door-mounted wing mirrors!
        mx = .68 if not sport else .74
        my = .88 if not sport else .855
        mp, _ = _project_pt(bvh, (mx, my, side * .96), .004, ray_dir=rd_side)
        m.beam(mp, (mp[0] + .02, mp[1] + .055, side * .955), (.026, .020), GLOSS_BLACK, radius=.003)
        mir_rings = [
            [(mp[0] + dx, mp[1] + .064 + ry * cos(a), side * (1.00 + dz + rz * sin(a)))
             for a in (tau * k / 12 for k in range(12))]
            for dx, ry, rz, dz in ((-.064, .030, .062, .0), (-.035, .044, .076, .010),
                                    (.008, .044, .076, .012), (.056, .034, .060, .006),
                                    (.074, .020, .035, .001))
        ]
        _loft_obj(mir_rings, GLOSS_BLACK if sport else PAINT, split_deg=55.0)
        _box((mp[0] - .067, mp[1] + .064, side * 1.00), (.008, .053, .110), LAMP_LENS, .006)
        m.extrusion([(mp[0]+dx,mp[1]+.059,side*dz) for dx,dz in
                     ((-.028,1.085),(.010,1.088),(.053,1.065),(.068,1.036))],
                     .004,DRL_WHITE,sides=6)

    # ==========================================================================
    # Front and rear fascias
    # ==========================================================================
    if not sport:
        _sedan_grille(bvh, style)
    else:
        intake = [[(2.25, .227+.154*t,z) for z in _linspace(-.56+.16*t,.56-.16*t,19)]
                  for t in _linspace(0,1,6)]
        _conformal_panel(bvh,intake,.013,.020,GLOSS_BLACK,(-1,0,0),.30)
        for h in (.258,.290,.322):
            _conformal_strip(bvh,[(2.26,h,z) for z in _linspace(-.46,.46,21)],
                             .023,.014,.014,RIM_DARK,(-1,0,0))
    if not executive:
        # A small two-piece inlaid crest at the front of the bonnet.
        for side in (-1,1):
            _conformal_strip(bvh,[(2.028-.065*t,1.05,side*(.006+.050*t)) for t in _linspace(0,1,6)],
                             .012,.016,.011,CHROME,roof_ray)

    for side in (-1,1):
        ray=(-.81,-.08,-side*.57)
        def lamp(u,v):
            start=.51 if hybrid else .45 if not sport else .367
            mid=(.604 if executive else .590 if not sport else .505) + .105*u
            height=(.047 if not sport else .009)+sin(pi*u)*(.077 if not sport else .142)
            return (2.21-.405*u,mid+height*(v-.5),side*(start+(.854-start)*u))
        lens_grid=[[lamp(u,v) for u in _linspace(.0,1,15)] for v in _linspace(0,1,6)]
        _conformal_panel(bvh,lens_grid,.014,.024,GLOSS_BLACK,ray,.20)
        # Smoked lens, aluminium reflector buckets and hooked running lights.
        for j in range(3):
            u0=.142+j*.201
            for v,mat,off,w in ((.50,LAMP_LENS,.022,.053),(.56,HEADLAMP,.027,.023)):
                _conformal_strip(bvh,[lamp(u,v) for u in _linspace(u0,u0+.142,5)],off,w,.016,mat,ray)
        points = [lamp(.078,.66),lamp(.079,.26)] + [lamp(u,.18+.17*u*u) for u in _linspace(.105,.925,18)]
        _conformal_strip(bvh,points,.028,.015,.018,DRL_WHITE,ray)
        _conformal_strip(bvh,[lamp(u,.52) for u in (.819,.87,.922)],.024,.013,.012,AMBER,ray)
        ray=(-.76,0,-side*.65)
        def vent(u,v):
            return (2.162-.203*u,.295+v*(.110+.052*u)+u*.009,
                    side*((.618 if hybrid else .538)+.048*v+u*(.146 if hybrid else .218)-.029*u*v))
        _conformal_panel(bvh,[[vent(t,v) for t in _linspace(0,1,10)] for v in _linspace(0,1,6)],
                         .012,.022,GLOSS_BLACK,ray,.41)
        for v in (.21,.48,.74):
            _conformal_strip(bvh,[vent(t,v) for t in _linspace(.11,.89,8)],.021,.012,.014,
                             CHROME if executive else RIM_DARK,ray)
        # Wrap tail lamps across the boot seam. The reverse light sits inside.
        ray=(.88,0,-side*.48)
        def rear(u,v):
            z0=.024 if sport or hybrid else .295
            return (-2.245+.31*u*u,.736+.073*u+(.117-.042*u)*(v-.5),side*(z0+(.842-z0)*u))
        _conformal_panel(bvh,[[rear(t,v) for t in _linspace(0,1,16)] for v in _linspace(0,1,6)],
                         .013,.021,GLOSS_BLACK,ray,.28)
        for v in (.26,.76):
            tail=[rear(t,v) for t in _linspace(.015,.98,21)]
            _conformal_strip(bvh,tail,.022,.021,.016,TAILLAMP,ray)
        _conformal_strip(bvh,[rear(t,.49) for t in _linspace(.07,.36,6)],.023,.014,.012,LAMP_LENS,ray)
        _conformal_strip(bvh,[(-2.24+.16*t,.356,side*(.53+.235*t)) for t in _linspace(0,1,12)],
                         .014,.029,.017,TAILLAMP,ray)
        if not hybrid and not sport:
            x,y,z=_project_pt(bvh,(-2.26,.256,side*.482),.028,(1,0,0))[0]
            _box((x,y,z),(.070,.057,.152),CHROME,.011)
            _box((x-.03,y,z),(.022,.038,.132),TRIM,.005)
    for facing,y in ((1,.366),(-1,.525)):
        ray=(-facing,0,0)
        point=_project_pt(bvh,(2.31*facing,y,0),.039,ray)[0]
        _box((point[0]-facing*.018,y,0),(.041,.144,.461),TRIM,.009)
        _license_plate(point,facing,green=hybrid or sport,style=style)
        _conformal_strip(bvh,[(2.26*facing,.224+.037*t*t,t*.71) for t in _linspace(-1,1,29)],
                         .012,.049 if facing>0 else .085,.026,GLOSS_BLACK,ray)
    _conformal_strip(bvh,[(-2.26,.633,z) for z in _linspace(-.38,.38,17)],
                     .012,.015,.019,CHROME if not sport else GLOSS_BLACK,(1,0,0))
    # A neatly recessed boot lid, and one continuous seam above the rear bumper.
    _conformal_strip(bvh,[(-2.28,.435+.027*z*z,z) for z in _linspace(-.688,.688,27)],
                     .006,.007,.011,TRIM,(1,0,0))

    # Underbody tray
    _box((0.0, .195, 0.0), (4.00, .038, 1.48), TRIM, .004)


if __name__ == "__main__":
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for name, fn in [
        ("car_wheel", car_wheel),
        ("sport_wheel", sport_wheel),
        ("van_wheel", van_wheel),
        ("van_body", van_body),
        ("sedan_body", lambda: _build_sedan("compact")),
        ("sedan_executive", lambda: _build_sedan("executive")),
        ("sedan_sport", lambda: _build_sedan("sport")),
        ("sedan_hybrid", lambda: _build_sedan("hybrid")),
    ]:
        m.export(name, fn)
