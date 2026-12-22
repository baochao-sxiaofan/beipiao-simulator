"""Create repeatable base, normal and packed AO/roughness/metal PNG maps.

Noise is sampled on a four-dimensional torus, with independent hashed gradient
tables per octave. Angular coordinates close the tile without an edge blend.
"""
from itertools import product
from pathlib import Path

import bpy
import numpy as np

OUTPUT = Path(__file__).resolve().parents[2] / "street/textures/pbr"
SIZE = 768
rng = np.random.default_rng(517)
v, u = np.mgrid[:SIZE, :SIZE].astype(np.float32) / SIZE
torus = np.array([np.cos(2*np.pi*u), np.sin(2*np.pi*u),
                  np.cos(2*np.pi*v), np.sin(2*np.pi*v)], dtype=np.float32)


def perlin(radius, seed, stretch=(1, 1)):
    """A 4-D quintic interpolation of unit-sphere gradients."""
    generator = np.random.default_rng(seed)
    coords = torus * np.array([radius*stretch[0]]*2+[radius*stretch[1]]*2,
                              dtype=np.float32)[:, None, None]
    coords += generator.uniform(-39, 39, (4,1,1)).astype(np.float32)
    lattice = np.floor(coords).astype(np.int32)
    f = coords - lattice
    blend = f*f*f*(10 + f*(6*f-15))
    gradient = generator.normal(size=(4096,4)).astype(np.float32)
    gradient /= np.linalg.norm(gradient, axis=1, keepdims=True)
    result = np.zeros((SIZE,SIZE), dtype=np.float32)
    for corner in product((0,1), repeat=4):
        x, y, z, w = (lattice[i]+corner[i] for i in range(4))
        cell = (x*73856093 ^ y*19349663 ^ z*83492791 ^ w*1640531513) & 4095
        projection = sum(gradient[cell,i]*(f[i]-corner[i]) for i in range(4))
        weight = np.prod([blend[i] if corner[i] else 1-blend[i] for i in range(4)], axis=0)
        result += projection * weight
    return result * 2.25


def fbm(base, seed, weights, stretch=(1,1)):
    return sum(perlin(base*2**i, seed+19*i, stretch)*w for i,w in enumerate(weights))


def fragments(cells, seed):
    """Voronoi nearest & second-nearest toroidal distances + per-cell tone for angular mineral aggregate."""
    random = np.random.default_rng(seed)
    offsets = random.uniform(.06, .94, (cells, cells, 2)).astype(np.float32)
    tones = random.random((cells, cells), dtype=np.float32)
    x, y = u * cells, v * cells
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    d1 = np.full_like(u, 100.0)
    d2 = np.full_like(u, 100.0)
    tone = np.zeros_like(u)
    for dx, dy in product(range(-1, 2), repeat=2):
        a, b = (ix + dx) % cells, (iy + dy) % cells
        delta = offsets[b, a]
        dist2 = (x - ix - dx - delta[..., 0]) ** 2 + (y - iy - dy - delta[..., 1]) ** 2
        closer = dist2 < d1
        d2 = np.where(closer, d1, np.minimum(d2, dist2))
        tone = np.where(closer, tones[b, a], tone)
        d1 = np.where(closer, dist2, d1)
    edge = np.sqrt(d2) - np.sqrt(d1)
    return np.sqrt(d1), edge, tone


def save(name, rgb, linear=False):
    image = bpy.data.images.new(name, SIZE, SIZE, alpha=False)
    if linear:
        image.colorspace_settings.name = "Non-Color"
    rgba = np.concatenate((np.clip(rgb,0,1),np.ones((SIZE,SIZE,1))),-1)
    image.pixels.foreach_set(rgba.astype(np.float32).ravel())
    image.file_format = "PNG"
    image.filepath_raw = str(OUTPUT/(name+".png"))
    image.save()
    bpy.data.images.remove(image)


def build(name, color, relief, roughness, metal=0.0, ao=1.0, normal_strength=1.15):
    nx = (np.roll(relief,1,1) - np.roll(relief,-1,1)) * normal_strength
    ny = (np.roll(relief,1,0) - np.roll(relief,-1,0)) * normal_strength
    normal = np.stack((nx,ny,np.ones_like(nx)),-1)
    normal /= np.linalg.norm(normal,axis=-1,keepdims=True)
    save(name+"_base", np.repeat(color[...,None],3,axis=-1))
    save(name+"_normal", .5 + normal*.5, True)
    save(name+"_orm", np.stack(np.broadcast_arrays(ao,roughness,metal,relief)[:3],-1), True)


def smooth(a,b,x):
    t = np.clip((x-a)/(b-a),0,1)
    return t*t*(3-2*t)


OUTPUT.mkdir(parents=True,exist_ok=True)
large = fbm(1.25, 100, (.66,.24,.10))
grain = fbm(14, 140, (.50,.30,.20))
micro_sand = rng.normal(0.0, 1.0, (SIZE, SIZE)).astype(np.float32)
micro_sand = (micro_sand + np.roll(micro_sand, 1, 0) + np.roll(micro_sand, 1, 1)) / 3.0
stone_chips = fbm(5.2, 307, (.58,.27,.15))
asphalt_wear = fbm(2.6, 374, (.62,.25,.13))

# 1. Realistic compressed concrete / granite sidewalk paver surface (angular quartz grit + broom tooth + pores)
_, edge_p1, tone_p1 = fragments(64, 337)
_, edge_p2, tone_p2 = fragments(138, 349)
broom = fbm(10.0, 359, (.68, .32), (1.0, 7.5))
pits = np.clip(-fbm(22.0, 367, (.65, .35)) - 0.24, 0.0, 0.5) * 2.0
grit_p = smooth(0.02, 0.16, edge_p1) * (tone_p1 - 0.5) * 0.11 + smooth(0.02, 0.18, edge_p2) * (tone_p2 - 0.5) * 0.10
paving_base = np.clip(
    0.84 + large * 0.065 + stone_chips * 0.055 + grit_p + broom * 0.028 + micro_sand * 0.022 - pits * 0.14,
    0.48, 0.98
)
paving_relief = (
    large * 0.022 + stone_chips * 0.036 + smooth(0.01, 0.14, edge_p1) * (0.4 + tone_p1 * 0.6) * 0.055
    + smooth(0.01, 0.15, edge_p2) * 0.042 + broom * 0.024 + micro_sand * 0.018 - pits * 0.11
)
paving_rough = np.clip(0.78 + large * 0.075 - broom * 0.04 + pits * 0.14 + (0.5 - tone_p1) * 0.08, 0.58, 0.96)
paving_ao = np.clip(0.97 - (1.0 - smooth(0.0, 0.10, edge_p1)) * 0.06 - pits * 0.24, 0.68, 1.0)
build("paving", paving_base, paving_relief, paving_rough, ao=paving_ao, normal_strength=1.45)

# 2. Realistic weathered road asphalt (angular multi-scale crushed basalt/quartz aggregate + bitumen binder + hairline cracks)
_, edge_a1, tone_a1 = fragments(86, 381)
_, edge_a2, tone_a2 = fragments(172, 397)
stone_a1 = smooth(0.02, 0.13, edge_a1)
stone_a2 = smooth(0.02, 0.15, edge_a2)
# Crisp angular stone chips: mix of dark basalt and bright quartz flecks embedded in dark matte bitumen
chip_color = stone_a1 * (0.56 + tone_a1 * 0.44) * 0.58 + stone_a2 * (0.52 + tone_a2 * 0.48) * 0.42
bitumen_gap = (1.0 - stone_a1) * 0.62 + (1.0 - stone_a2) * 0.38
# Subtle weathered thermal hairline crack network
crack_field = np.abs(fbm(2.4, 409, (.64, .24, .12)))
crack = (1.0 - smooth(0.004, 0.020, crack_field)) * smooth(0.15, 0.55, asphalt_wear + 0.5)
asphalt_base = np.clip(
    0.58 + chip_color * 0.30 + asphalt_wear * 0.095 + grain * 0.045 + micro_sand * 0.028 - bitumen_gap * 0.12 - crack * 0.26,
    0.26, 0.94
)
asphalt_relief = (
    stone_a1 * (0.35 + tone_a1 * 0.65) * 0.115
    + stone_a2 * (0.35 + tone_a2 * 0.65) * 0.078
    + grain * 0.032 + micro_sand * 0.022 - crack * 0.16
)
asphalt_rough = np.clip(
    0.88 - stone_a1 * tone_a1 * 0.19 + bitumen_gap * 0.09 + asphalt_wear * 0.08 + crack * 0.08,
    0.56, 0.97
)
asphalt_ao = np.clip(0.96 - bitumen_gap * 0.16 - crack * 0.35, 0.52, 1.0)
build("asphalt", asphalt_base, asphalt_relief, asphalt_rough, ao=asphalt_ao, normal_strength=1.75)

# 3. Realistic running-bond kilned masonry brick wall (16 courses x 8 bricks, crisp recessed mortar, clay texture & weathering)
n_rows, n_cols = 16, 8
row_f = v * n_rows
rows = np.floor(row_f).astype(int) % n_rows
col_f = u * n_cols + (rows % 2) * 0.5
cols = np.floor(col_f).astype(int) % n_cols
a = col_f % 1.0
b = row_f % 1.0
# Slight organic brick edge chipping along mortar boundaries
chip_warp = grain * 0.018 + stone_chips * 0.012
edge_x = np.minimum(a, 1.0 - a) * 2.45
edge_y = np.minimum(b, 1.0 - b)
edge_m = np.minimum(edge_x, edge_y) + chip_warp
# Sharp mortar recess + subtle brick shoulder chamfer
mortar = 1.0 - smooth(0.032, 0.068, edge_m)
brick_bevel = smooth(0.055, 0.135, edge_m)
# Per-brick kiln firing variation & subtle height offset
brick_tone = rng.uniform(-0.14, 0.11, (n_rows, n_cols)).astype(np.float32)[rows, cols]
brick_height = rng.uniform(-0.028, 0.028, (n_rows, n_cols)).astype(np.float32)[rows, cols]
brick_clay = fbm(16.0, 421, (.56, .28, .16), (2.4, 0.9))
rain_stain = fbm(2.8, 433, (.64, .24, .12), (4.5, 0.42))
mortar_grit = 0.64 + micro_sand * 0.05 + grain * 0.05
brick_face = (
    0.84 + brick_tone + large * 0.065 + brick_clay * 0.068 + micro_sand * 0.022
    - np.clip(rain_stain, 0.0, 1.0) * 0.11
)
masonry_base = np.clip(brick_face * (1.0 - mortar) + mortar_grit * mortar, 0.34, 0.98)
masonry_relief = (
    (0.16 + brick_height + brick_clay * 0.045 + micro_sand * 0.015) * brick_bevel * (1.0 - mortar)
    + (0.015 + micro_sand * 0.012) * mortar
)
masonry_rough = np.clip(0.80 + brick_clay * 0.08 + mortar * 0.16 + (0.1 - brick_tone) * 0.10, 0.66, 0.98)
masonry_ao = np.clip(0.98 - mortar * 0.44 - (1.0 - brick_bevel) * 0.14 - np.clip(rain_stain, 0.0, 1.0) * 0.08, 0.42, 1.0)
build("masonry", masonry_base, masonry_relief, masonry_rough, ao=masonry_ao, normal_strength=2.05)

fiber = fbm(3, 441, (.67,.25,.08), (7.0,.57))
growth = perlin(2.0, 451, (5.0,.79))
build("wood", .86+growth*.095+fiber*.079+large*.062, fiber*.06+growth*.047,
      .59+growth*.087+fiber*.058)
brush = fbm(5.5, 461, (.75,.25), (.2,9.0))
build("brushed", .88+brush*.073+large*.045, brush*.022+large*.015,
      .34+brush*.12,.82)
rain_streak = fbm(3.2, 511, (.64,.26,.10), (4.8,.38))
soot_dust = fbm(7.5, 521, (.58,.28,.14))
scratch = fbm(16.0, 531, (.70,.30), (.45,3.8))
acrylic_base = .83 + large*.045 + soot_dust*.072 - np.clip(rain_streak, -.5, .5)*.085 - np.clip(scratch, 0, 1)*.038
acrylic_relief = large*.014 + soot_dust*.028 + grain*.022 - rain_streak*.020 + scratch*.018
acrylic_rough = np.clip(.42 + soot_dust*.15 + np.abs(rain_streak)*.14 + grain*.05, .28, .74)
acrylic_ao = np.clip(.97 - np.clip(rain_streak, 0, 1)*.13 - np.clip(-soot_dust, 0, 1)*.09, .76, 1.0)
build("acrylic", acrylic_base, acrylic_relief, acrylic_rough, 0.0, ao=acrylic_ao)
