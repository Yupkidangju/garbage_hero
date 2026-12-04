"""Six-biome field landmarks, caches, trees, crystals, cacti, headstones & basalt GLBs (Cycles AO/ORM)."""
import sys
from pathlib import Path
from math import cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector

from model_tools import (
    Geometry, reset, lerp_hex,
    finalize_stylized_mesh, creature_mat_specs,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    HERE, MODEL_DIR,
)
from village_assets import (
    build_static_obj, box, add_wagon_wheel, add_tiled_roof, add_window, add_lantern,
    TIMBER, TIMBER_DARK, WOOD_MID, WOOD_HI, STONE, STONE_HI, STONE_DARK,
    IRON, IRON_HI, BRASS, BRASS_HI, CREAM, GLASS_WARM, GLASS_WINDOW,
)
from forest_bosses import hoop, leaf

FIELD_BLEND_DIR = HERE / 'field'
FIELD_GLB_DIR = MODEL_DIR / 'field'
FIELD_BLEND_DIR.mkdir(parents=True, exist_ok=True)
FIELD_GLB_DIR.mkdir(parents=True, exist_ok=True)


def save_field(name, obj, mat_specs, size=1024, ao_samples=14):
    finalize_stylized_mesh(obj, mat_specs, size=size, ao_samples=ao_samples, name_prefix=name)
    bpy.ops.wm.save_as_mainfile(filepath=str(FIELD_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(FIELD_GLB_DIR / (name + '.glb')),
        export_format='GLB',
        export_animations=False,
        export_all_vertex_colors=True,
        export_vertex_color='ACTIVE',
        export_cameras=False,
        export_lights=False,
    )


# ---- A. Six-Biome Hero Landmarks & Interactive Caches ----

def build_return_shrine():
    """Field entry return shrine with tiered stone plinth, carved obelisk, glowing crystal spire & brass ring."""
    reset()
    name = 'field_return_shrine'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.09), (1.16, 0.92, 0.18), STONE, MAT_C_MATTE, bevel=0.025)
    box(g, (0, 0, 0.24), (0.92, 0.68, 0.16), STONE_HI, MAT_C_MATTE, bevel=0.022)
    # Carved hexagonal teal obelisk pillar
    g.rings([
        (0, 0, 0.30, 0.35, 0.31), (0, 0, 0.55, 0.33, 0.29),
        (0, 0, 1.38, 0.29, 0.26), (0, 0, 1.48, 0.35, 0.31), (0, 0, 1.60, 0.31, 0.28),
    ], ['6a8a86', '789894', '789894', CREAM, STONE_HI], 'Root', n=6,
       cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9, quad_cap=True)
    # Glowing aqua crystal spire crown (MAT_C_GLASS!)
    g.rings([
        (0, 0, 1.58, 0.17, 0.17), (0, 0, 1.72, 0.19, 0.19),
        (0, 0, 1.94, 0.08, 0.08), (0, 0, 2.02, 0.01, 0.01),
    ], ['5ac7b0', '88ebd4', 'c4fff0', 'e6fff8'], 'Root', n=6,
       cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.5, quad_cap=True)
    # Beveled brass/ivory rune ring mounted on front (-Y -> Godot +Z)
    hoop(g, (0, -0.31, 1.02), 0.21, 0.045, 0.022, BRASS, 'Root', n=24, mat_idx=MAT_C_METAL, outline=0.65)
    g.sweep_tube([(0.02, -0.32, 0.84), (0.02, -0.32, 1.04)], [0.026, 0.026], CREAM, 'Root',
                 n=10, subdiv=1, mat_idx=MAT_C_METAL, outline=0.4)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_mill():
    """Forest watermill cottage (3.4x2.87x2.48) with grand 10-paddle beveled waterwheel on front (-Y)."""
    reset()
    name = 'field_mill'
    ms = creature_mat_specs(name)
    g = Geometry()
    w, d, h = 3.40, 2.87, 2.48
    roof_pal = ['876d55', 'ac8a68', 'a18768', 'a98865', '96795c']

    box(g, (0, 0, 0.22), (w + 0.16, d + 0.16, 0.44), STONE, MAT_C_MATTE, bevel=0.03)
    box(g, (0, 0, h * 0.52), (w, d, h - 0.18), 'd5be96', MAT_C_MATTE, bevel=0.025)
    for xx in (-w * 0.48, 0.0, w * 0.48):
        for sy in (-1, 1):
            box(g, (xx, sy * (d * 0.5 + 0.02), h * 0.52), (0.14, 0.14, h), TIMBER, MAT_C_LEATHER, bevel=0.015)
    for zz in (0.44, h * 0.62, h - 0.04):
        box(g, (0, 0, zz), (w + 0.14, d + 0.14, 0.13), WOOD_MID, MAT_C_LEATHER, bevel=0.015)

    ridge = h + 1.15
    for sx in (-1, 1):
        gx = sx * (w * 0.5 - 0.02)
        g.beveled_plate([(gx, -d * 0.5, h - 0.02), (gx, d * 0.5, h - 0.02), (gx, 0, ridge)],
                        (sx, 0, 0), half_thick=0.05, bevel_inset=0.02, bevel_depth=0.014,
                        rgb='d5be96', bone='Root', mat_idx=MAT_C_MATTE, outline=0.7)
    add_tiled_roof(g, (0, 0, h + 0.02), w + 0.62, d + 0.72, 1.18, roof_pal)
    add_window(g, (-w * 0.28, -d * 0.51 - 0.02, h * 0.60), w=0.58, h=0.68)
    # Recessed oak door on right
    box(g, (w * 0.25, -d * 0.51 - 0.04, 0.90), (0.76, 0.14, 1.44), TIMBER, MAT_C_LEATHER, bevel=0.018)
    box(g, (w * 0.25, -d * 0.51 - 0.10, 0.88), (0.60, 0.08, 1.30), '986544', MAT_C_LEATHER, bevel=0.012)
    # Grand 10-paddle beveled waterwheel mounted on front-right!
    wx, wy, wz = 0.45, -d * 0.5 - 0.46, 1.22
    add_wagon_wheel(g, (wx, wy, wz), 1.15, thickness=0.11)
    for k in range(10):
        a = TAU * k / 10.0
        px = wx + cos(a) * 1.08
        pz = wz + sin(a) * 1.08
        box(g, (px, wy - 0.02, pz), (0.34, 0.58, 0.12), 'a28054', MAT_C_LEATHER, bevel=0.014)
    # Axle timber beam connecting waterwheel into mill wall
    g.sweep_tube([(wx, -d * 0.45, wz), (wx, wy - 0.18, wz)], [0.15, 0.14], TIMBER, 'Root',
                 n=14, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.7, up_hint=(1, 0, 0))
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_belfry():
    """Graveyard timber belfry with slate tiled roof and sculpted bronze bell."""
    reset()
    name = 'field_belfry'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Stone pillar bases + heavy timber posts + carved top beam + diagonal knee braces
    for sx in (-0.85, 0.85):
        box(g, (sx, 0, 0.16), (0.44, 0.48, 0.32), STONE, MAT_C_MATTE, bevel=0.025)
        box(g, (sx, 0, 1.48), (0.25, 0.30, 2.52), TIMBER, MAT_C_LEATHER, bevel=0.02)
        g.sweep_tube([(sx, 0, 2.05), (sx * 0.45, 0, 2.66)], [0.08, 0.08], WOOD_MID, 'Root',
                     n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)
    box(g, (0, 0, 2.72), (2.32, 0.54, 0.28), WOOD_MID, MAT_C_LEATHER, bevel=0.022)
    add_tiled_roof(g, (0, 0, 2.88), 2.68, 1.76, 0.72, ['546872', '6a7d82', '768788', '5e727a'])
    # Sculpted Curved Bronze Bell + Iron Yoke + Clapper!
    g.sweep_tube([(0, 0, 2.38), (0, 0, 2.68)], [0.09, 0.075], IRON, 'Root', n=12, subdiv=1, mat_idx=MAT_C_METAL, outline=0.6)
    g.rings([
        (0, 0, 1.68, 0.56, 0.56), (0, 0, 1.77, 0.49, 0.49), (0, 0, 1.98, 0.39, 0.39),
        (0, 0, 2.24, 0.32, 0.32), (0, 0, 2.38, 0.22, 0.22), (0, 0, 2.44, 0.10, 0.10),
    ], ['b4a472', '9b8f64', '93875e', 'a6996a', 'b4a472', BRASS], 'Root', n=28,
       cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9, quad_cap=True)
    g.oval((0, 0, 1.60), (0.11, 0.11, 0.14), TIMBER_DARK, 'Root', n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.55)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_ruin(name, snow=False):
    """Weathered stone ruin archway with beveled courses, capitals & optional snow cap."""
    reset()
    ms = creature_mat_specs(name)
    g = Geometry()
    stone = '93a6a6' if snow else 'be8d68'
    stone_sh = '718486' if snow else '996d4e'
    hi = 'e6ece2' if snow else 'e4b27c'
    for sx in (-1.0, 1.0):
        px = sx * 1.10
        box(g, (px, 0, 0.14), (1.04, 0.94, 0.28), stone_sh, MAT_C_MATTE, bevel=0.03)
        for j in range(5):
            off_x = sin(j * 1.3 + sx) * 0.035
            off_y = cos(j * 1.7 + sx) * 0.025
            box(g, (px + off_x, off_y, 0.46 + j * 0.38), (0.66 - 0.022 * j, 0.62, 0.36),
                stone if j % 2 == 0 else stone_sh, MAT_C_MATTE, bevel=0.028)
        box(g, (px, 0, 2.24), (0.92, 0.86, 0.20), hi, MAT_C_MATTE, bevel=0.025)
    # Slightly weathered lintel stone & capstone
    box(g, (-0.30, 0, 2.48), (2.42, 0.76, 0.34), stone, MAT_C_MATTE, bevel=0.035)
    box(g, (-0.28, 0, 2.68), (2.48, 0.80, 0.13), hi, MAT_C_MATTE, bevel=0.025)
    if snow:
        g.oval((-0.28, 0, 2.77), (1.16, 0.38, 0.12), 'eef4ec', 'Root', n=18, steps=7, mat_idx=MAT_C_MATTE, outline=0.6)
        g.oval((1.10, 0, 2.36), (0.42, 0.38, 0.09), 'eef4ec', 'Root', n=14, steps=6, mat_idx=MAT_C_MATTE, outline=0.5)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_water_gate():
    """Swamp stone sluice gate with iron-strapped timber barrier & geared wagon wheel."""
    reset()
    name = 'field_water_gate'
    ms = creature_mat_specs(name)
    g = Geometry()
    for sx in (-1.0, 1.0):
        box(g, (sx, 0, 1.26), (0.42, 0.52, 2.52), '8c8271', MAT_C_MATTE, bevel=0.03)
        box(g, (sx, 0, 2.52), (0.60, 0.68, 0.18), 'afa892', MAT_C_MATTE, bevel=0.025)
    box(g, (0, 0, 2.26), (2.36, 0.42, 0.28), TIMBER, MAT_C_LEATHER, bevel=0.022)
    for j in range(7):
        box(g, (-0.72 + j * 0.24, 0, 0.74), (0.21, 0.16, 1.46), '6d8476', MAT_C_LEATHER, bevel=0.015)
    for hz in (0.42, 1.02):
        box(g, (0, -0.10, hz), (1.72, 0.12, 0.13), IRON, MAT_C_METAL, bevel=0.014)
    # Beveled wood-and-iron sluice crank wheel on right pier (-Y -> Godot +Z)
    add_wagon_wheel(g, (0.96, -0.36, 1.72), 0.52, thickness=0.065)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_furnace():
    """Volcano stone-and-iron blast furnace with glowing ember hearth & iron grate."""
    reset()
    name = 'field_furnace'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([
        (0, 0, 0.00, 1.24, 1.24), (0, 0, 0.24, 1.20, 1.20), (0, 0, 1.88, 0.92, 0.92),
        (0, 0, 3.08, 0.42, 0.42), (0, 0, 3.82, 0.36, 0.36), (0, 0, 3.96, 0.48, 0.48),
    ], ['6e5953', '826b62', '78625c', '655859', '5c5254', 'a48a70'], 'Root', n=16,
       cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True)
    # Forged iron structural bands wrapping smelter body
    for hz, hr in [(1.84, 0.95), (3.06, 0.45)]:
        g.rings([(0, 0, hz - 0.06, hr, hr), (0, 0, hz + 0.06, hr, hr)],
                IRON, 'Root', n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65, quad_cap=True)
    # Forged iron firebox arch + glowing molten ember core (MAT_C_GLASS!) + 4 iron grate bars (-Y -> Godot +Z)
    box(g, (0, -1.04, 0.68), (1.18, 0.26, 1.20), IRON, MAT_C_METAL, bevel=0.025)
    box(g, (0, -1.16, 0.56), (0.86, 0.06, 0.84), 'ff9a44', MAT_C_GLASS, bevel=0.01, outline=0.2)
    box(g, (0, -1.18, 0.48), (0.62, 0.04, 0.50), 'ffe07a', MAT_C_GLASS, bevel=0.008, outline=0.0)
    for xx in (-0.30, -0.10, 0.10, 0.30):
        box(g, (xx, -1.21, 0.58), (0.06, 0.06, 0.86), IRON_HI, MAT_C_METAL, bevel=0.008, outline=0.35)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024)


def build_beacon_flag():
    """Trailhead & boss arena banner pole with curved billowing cloth flag and brass finial."""
    reset()
    name = 'field_beacon_flag'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([(0, 0, 0.00, 0.10, 0.10), (0, 0, 2.48, 0.058, 0.058)],
            [TIMBER, WOOD_MID], 'Root', n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8, quad_cap=True)
    g.rings([(0, 0, 2.46, 0.075, 0.075), (0, 0, 2.68, 0.008, 0.008)],
            BRASS, 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.6, quad_cap=True)
    g.sweep_tube([(-0.12, 0, 2.34), (0.82, 0, 2.34)], [0.044, 0.036], TIMBER, 'Root',
                 n=10, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)
    # Curved billowing swallowtail cloth banner
    b_grid = []
    for ir in range(8):
        v = ir / 7.0
        zz = 2.32 - 0.90 * v
        yy = -0.05 - 0.09 * sin(pi * v * 1.2) - 0.04 * v
        hw = 0.32 * (1.0 - 0.85 * max(0.0, (v - 0.68) / 0.32))
        row = []
        for ic in range(5):
            u = (ic / 4.0) * 2.0 - 1.0
            row.append((0.40 + u * hw, yy + 0.025 * sin(u * pi), zz))
        b_grid.append(row)
    col_fn = lambda r, c, rv, cu: CREAM if (abs(rv - 0.36) < 0.14 and abs(cu - 0.5) < 0.24) else 'c67856'
    g.cloth_sheet(b_grid, 0.024, col_fn, col_fn, 'Root', mat_idx=MAT_C_MATTE, outline=0.75)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_cache_chest():
    """Two-part hinged field treasure cache (base + hinged lid preserving lid.rotation.x = -1.05!)."""
    # Part 1: Cache Base
    reset()
    name = 'field_cache_base'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.28), (1.12, 0.68, 0.56), '6d8a7b', MAT_C_LEATHER, bevel=0.024)
    for xx in (-0.47, 0.47):
        box(g, (xx, 0, 0.29), (0.11, 0.72, 0.58), BRASS, MAT_C_METAL, bevel=0.014)
    box(g, (0, -0.36, 0.32), (0.20, 0.08, 0.24), IRON, MAT_C_METAL, bevel=0.015)
    g.oval((0, -0.40, 0.34), (0.04, 0.02, 0.05), BRASS_HI, 'Root', n=10, steps=5, mat_idx=MAT_C_METAL, outline=0.25)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)

    # Part 2: Hinged Cache Lid (origin at rear hinge y=0, extends to front y=-0.74 -> Godot +Z=+0.74!)
    reset()
    name = 'field_cache_lid'
    ms = creature_mat_specs(name)
    g = Geometry()
    lid_secs = []
    for sx in (-0.59, -0.54, 0.54, 0.59):
        ring = [(sx, 0.0, 0.0)]
        for i in range(11):
            a = pi * i / 10.0
            ring.append((sx, -0.37 + cos(a) * 0.37, 0.02 + sin(a) * 0.16))
        ring.append((sx, -0.74, 0.0))
        lid_secs.append(ring)
    g.loft(lid_secs, ['8fa48d', 'a4b69b', 'a4b69b', '8fa48d'], 'Root', smooth=True,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
    for xx in (-0.47, 0.47):
        pts = [(xx, -0.37 + cos(pi * i / 10.0) * 0.38, 0.03 + sin(pi * i / 10.0) * 0.175) for i in range(11)]
        g.sweep_tube(pts, 0.045, BRASS, 'Root', n=8, subdiv=1, mat_idx=MAT_C_METAL, outline=0.65)
    g.oval((0, -0.37, 0.19), (0.16, 0.16, 0.035), BRASS_HI, 'Root', n=16, steps=6, mat_idx=MAT_C_METAL, outline=0.45)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_fallen_log():
    """Moss-draped fallen forest trunk with growth-ring ends & broken branch."""
    reset()
    name = 'field_fallen_log'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.sweep_tube([(-1.54, 0, 0.38), (-0.40, 0.04, 0.34), (0.60, -0.03, 0.31), (1.46, 0, 0.28)],
                 [0.42, 0.37, 0.33, 0.28], ['76573b', '8c6b49', '8c6b49', '76573b'], 'Root',
                 n=16, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.9, up_hint=(0, 0, 1))
    # Growth-ring pale cut faces on both ends
    for ex, ez, r in [(-1.55, 0.38, 0.35), (1.47, 0.28, 0.24)]:
        g.oval((ex, 0, ez), (0.04, r, r), 'cfa972', 'Root', n=16, steps=6, mat_idx=MAT_C_MATTE, outline=0.4)
    g.sweep_tube([(0.34, 0, 0.48), (0.18, 0.14, 0.66), (0.02, 0.26, 0.84)],
                 [0.16, 0.12, 0.08], [TIMBER, WOOD_MID, 'cfa972'], 'Root', n=10, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.7)
    for j in range(7):
        g.oval((-1.22 + j * 0.36, 0.02, 0.66 - j * 0.012 + sin(j) * 0.03),
               (0.32, 0.22, 0.11), '7c9456' if j % 2 == 0 else '92a660', 'Root',
               n=14, steps=6, mat_idx=MAT_C_HAIR, outline=0.65)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


# ---- B. Six-Biome MultiMesh Instanced Trees & Natural Props ----

def build_conifer(name, snow=False):
    """Layered organic stylized pine tree (4 wavy bough tiers + optional soft snow caps)."""
    reset()
    ms = creature_mat_specs(name)
    g = Geometry()
    g.sweep_tube([(0, 0, 0.0), (0.02, 0.01, 1.2), (0, 0, 2.5)], [0.28, 0.21, 0.13],
                 [TIMBER_DARK, '7e5e46', '8a684e'], 'Root', n=12, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.85)
    pal = ['548582', '669593', '78a6a0', '8db8b0'] if snow else ['396654', '487658', '58875d', '6b9865']
    for tier in range(4):
        z0 = 0.96 + tier * 0.66
        r_base = 1.46 - tier * 0.26
        h_tier = 1.38 - tier * 0.08
        # Smooth organic wavy 18-segment layered bough skirt
        n_seg = 18
        secs = []
        cols = []
        for s_i, (zf, rf, c_col) in enumerate([
            (-0.10, r_base * 0.86, lerp_hex(pal[tier], TIMBER_DARK, 0.28)),
            ( 0.04, r_base * 1.00, pal[tier]),
            ( 0.45, r_base * 0.66, pal[tier]),
            ( 0.85, r_base * 0.26, pal[min(3, tier + 1)]),
            ( 1.00, 0.04,          pal[min(3, tier + 1)]),
        ]):
            ring = []
            for i in range(n_seg):
                a = TAU * (i + 0.4 * (tier % 2)) / n_seg
                scallop = 1.0 + 0.14 * sin(6 * a + tier * 1.2)
                rr = rf * (scallop if s_i <= 2 else 1.0)
                zz = z0 + h_tier * zf - (0.09 * sin(6 * a + tier * 1.2) if s_i == 1 else 0.0)
                ring.append((cos(a) * rr + 0.05 * tier, sin(a) * rr, zz))
            secs.append(ring)
            cols.append(c_col)
        g.loft(secs, cols, 'Root', smooth=True, cap_start=True, cap_end=True,
               mat_idx=MAT_C_HAIR, outline=0.85, quad_cap=True)
        if snow:
            # Soft sculpted snow mantle hugging upper half of each pine tier
            s_secs = []
            for zf, rf in [(0.42, r_base * 0.72), (0.78, r_base * 0.34), (1.03, 0.05)]:
                ring = []
                for i in range(n_seg):
                    a = TAU * (i + 0.4 * (tier % 2)) / n_seg
                    rr = rf * (1.0 + 0.12 * sin(6 * a + tier * 1.2))
                    ring.append((cos(a) * rr + 0.05 * tier, sin(a) * rr, z0 + h_tier * zf + 0.03))
                s_secs.append(ring)
            g.loft(s_secs, ['dceae6', 'ebf2ea', 'f5f6eb'], 'Root', smooth=True,
                   cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.65, quad_cap=True)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_biome_broadleaf(name, fol_pal):
    """Painterly multi-cluster broadleaf tree matching village_tree_broadleaf with biome-specific palette."""
    reset()
    ms = creature_mat_specs(name)
    g = Geometry()
    g.sweep_tube([(0, 0, 0.0), (.02, .01, 1.15), (.05, -.02, 2.35), (.04, 0, 2.85)],
                 [.34, .24, .18, .12], [TIMBER_DARK, TIMBER, WOOD_MID, WOOD_MID], 'Root',
                 n=12, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.9)
    for i in range(5):
        a = TAU * i / 5.0 + 0.25
        g.sweep_tube([(cos(a) * .16, sin(a) * .16, .42), (cos(a) * .42, sin(a) * .42, .16),
                      (cos(a) * .68, sin(a) * .68, .01)], [.11, .075, .025],
                     [TIMBER, TIMBER_DARK, TIMBER_DARK], 'Root', n=8, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.7)
    for i in range(5):
        a = TAU * i / 5.0 + 0.31
        ca, sa = cos(a), sin(a)
        limb = (ca * 1.05, sa * 0.96, 2.45 + (i % 2) * 0.40)
        g.sweep_tube([(0, 0, 1.48), (ca * 0.55, sa * 0.50, 2.02), limb],
                     [.13, .095, .06], [TIMBER, WOOD_MID, WOOD_MID], 'Root',
                     n=8, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.7)
        c_lo = (limb[0], limb[1], limb[2] + 0.42)
        c_hi = (limb[0] - 0.12, limb[1] - 0.08, limb[2] + 0.86)
        g.oval(c_lo, (1.12, 1.06, 0.84), fol_pal[i % 2], 'Root', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.85)
        g.oval(c_hi, (0.80, 0.74, 0.54), fol_pal[2 + i % 2], 'Root', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.7)
        for k in range(3):
            la = a + (k - 1.0) * 0.85
            sub_c = (c_lo[0] + cos(la) * 0.68, c_lo[1] + sin(la) * 0.65, c_lo[2] + 0.10 + 0.16 * (k % 2))
            g.oval(sub_c, (0.56, 0.54, 0.40), fol_pal[(i + k) % 3 + 1], 'Root', n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.6)
    g.oval((0.02, 0, 3.68), (1.14, 1.08, 0.74), fol_pal[2], 'Root', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.85)
    g.oval((-0.12, -0.08, 4.02), (0.72, 0.68, 0.42), fol_pal[3], 'Root', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.65)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_cactus():
    """Sculpted ribbed desert saguaro cactus with twin curved arms and coral blossom."""
    reset()
    name = 'field_cactus'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Fluted 16-segment saguaro trunk
    secs = []
    cols = []
    for z, r, c in [(0.0, 0.27, '537e64'), (0.35, 0.26, '649577'), (1.15, 0.25, '6f9f7b'),
                    (1.52, 0.23, '7ca87e'), (1.66, 0.14, '89b082'), (1.72, 0.04, '89b082')]:
        ring = [(cos(TAU * i / 16) * r * (1.0 + 0.08 * (1 if i % 2 == 0 else -1)),
                 sin(TAU * i / 16) * r * (1.0 + 0.08 * (1 if i % 2 == 0 else -1)), z) for i in range(16)]
        secs.append(ring)
        cols.append(c)
    g.loft(secs, cols, 'Root', smooth=True, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9, quad_cap=True)
    for j, (sx, z0) in enumerate([(-1, 0.58), (1, 0.88)]):
        g.sweep_tube([(sx * 0.14, 0, z0), (sx * 0.44, 0, z0 + 0.08),
                      (sx * 0.46, 0, z0 + 0.42), (sx * 0.45, 0, z0 + 0.66)],
                     [0.14, 0.13, 0.12, 0.095], ['649577', '6f9f7b', '7ca87e', '89b082'], 'Root',
                     n=12, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.85)
        g.oval((sx * 0.45, 0, z0 + 0.67), (0.095, 0.095, 0.08), '89b082', 'Root', n=12, steps=6, mat_idx=MAT_C_MATTE, outline=0.6)
    # Desert coral flower on crown
    for k in range(5):
        a = TAU * k / 5.0
        g.oval((0.02 + cos(a) * 0.09, sin(a) * 0.09, 1.78), (0.08, 0.06, 0.06), 'e28e7b', 'Root', n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.4)
    g.oval((0.02, 0, 1.82), (0.06, 0.06, 0.05), 'f8d278', 'Root', n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.3)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_crystal(name, colors):
    """Faceted luminous 5-spire crystal cluster emerging from dark stone base (MAT_C_GLASS)."""
    reset()
    ms = creature_mat_specs(name)
    g = Geometry()
    # Grounded stone base
    g.oval((0, 0, 0.12), (0.68, 0.62, 0.20), STONE_DARK, 'Root', n=12, steps=5, mat_idx=MAT_C_MATTE, outline=0.75)
    spires = [
        ( 0.00,  0.00, 0.05, 0.04, 0.28, 1.55, colors[0]),
        ( 0.34,  0.14, 0.24, 0.10, 0.22, 1.15, colors[1]),
        (-0.32,  0.18,-0.22, 0.14, 0.20, 1.02, colors[2]),
        ( 0.12, -0.34, 0.10,-0.22, 0.18, 0.88, colors[1]),
        (-0.26, -0.24,-0.18,-0.16, 0.16, 0.76, colors[0]),
    ]
    for bx, by, tx, ty, r, h, col in spires:
        hi = lerp_hex(col, 'ffffff', 0.38)
        g.loft([
            [(bx + cos(TAU * i / 6) * r * 0.88, by + sin(TAU * i / 6) * r * 0.88, 0.0) for i in range(6)],
            [(bx + tx * 0.7 + cos(TAU * i / 6) * r, by + ty * 0.7 + sin(TAU * i / 6) * r, h * 0.76) for i in range(6)],
            [(bx + tx + cos(TAU * i / 6) * 0.015, by + ty + sin(TAU * i / 6) * 0.015, h) for i in range(6)],
        ], [lerp_hex(col, STONE_DARK, 0.25), col, hi], 'Root', smooth=False,
           cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.7, quad_cap=True)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_headstone():
    """Weathered arched graveyard headstone with beveled stone plinth and carved emblem."""
    reset()
    name = 'field_headstone'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.10), (0.88, 0.54, 0.20), '707b76', MAT_C_MATTE, bevel=0.025)
    box(g, (0, 0, 0.52), (0.66, 0.28, 0.74), '8f9690', MAT_C_MATTE, bevel=0.028)
    g.oval((0, 0, 0.88), (0.33, 0.14, 0.24), '959c95', 'Root', n=18, steps=8, mat_idx=MAT_C_MATTE, outline=0.8)
    hoop(g, (0, -0.15, 0.78), 0.14, 0.032, 0.016, 'c4bfa8', 'Root', n=18, mat_idx=MAT_C_MATTE, outline=0.45)
    for j in range(2):
        box(g, (0, -0.15, 0.44 + j * 0.12), (0.34 - j * 0.08, 0.025, 0.035), '636c68', MAT_C_MATTE, bevel=0.005, outline=0.2)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_basalt():
    """Cluster of 7 beveled hexagonal volcanic basalt columns."""
    reset()
    name = 'field_basalt'
    ms = creature_mat_specs(name)
    g = Geometry()
    cols_def = [
        (0.0, 0.0, 1.88, 0.34, '665657'),
        (0.54, 0.05, 1.42, 0.30, '76615e'),
        (0.24, 0.50, 1.15, 0.29, '84706a'),
        (-0.34, 0.44, 1.56, 0.31, '665657'),
        (-0.56, -0.06, 0.92, 0.28, '76615e'),
        (-0.22, -0.50, 1.28, 0.30, '84706a'),
        (0.36, -0.44, 0.72, 0.27, '665657'),
    ]
    for cx, cy, h, r, c in cols_def:
        g.rings([
            (cx, cy, 0.0, r * 1.04, r * 1.04),
            (cx, cy, h - 0.06, r * 0.96, r * 0.96),
            (cx, cy, h, r * 0.88, r * 0.88),
        ], [lerp_hex(c, '2d2628', 0.25), c, 'a48474'], 'Root', n=6,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_fungus():
    """Cluster of 4 sculpted organic spotted forest mushrooms."""
    reset()
    name = 'field_fungus'
    ms = creature_mat_specs(name)
    g = Geometry()
    mush = [
        ( 0.46,  0.04, 1.08, 'c26b52'),
        (-0.08,  0.52, 0.86, 'cb8a62'),
        (-0.48, -0.06, 1.18, 'c26b52'),
        ( 0.06, -0.46, 0.68, 'cb8a62'),
    ]
    for mx, my, s, cap_c in mush:
        g.sweep_tube([(mx, my, 0.0), (mx + 0.03 * s, my, s * 0.32), (mx, my, s * 0.56)],
                     [0.14 * s, 0.11 * s, 0.10 * s], ['d8b78b', 'e8caa0', 'f0d8b2'], 'Root',
                     n=12, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.8)
        # Smooth sculpted domed cap
        g.rings([
            (mx, my, s * 0.52, 0.14 * s, 0.14 * s),
            (mx, my, s * 0.54, 0.40 * s, 0.40 * s),
            (mx, my, s * 0.62, 0.42 * s, 0.42 * s),
            (mx, my, s * 0.76, 0.28 * s, 0.28 * s),
            (mx, my, s * 0.84, 0.06 * s, 0.06 * s),
        ], ['ebd0a6', 'ebd0a6', cap_c, cap_c, lerp_hex(cap_c, 'f2c07a', 0.3)], 'Root', n=20,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
        for k in range(5):
            a = TAU * k / 5.0
            g.oval((mx + cos(a) * 0.24 * s, my + sin(a) * 0.24 * s, s * 0.73),
                   (0.065 * s, 0.065 * s, 0.03 * s), 'f2dab4', 'Root', n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.2)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


def build_rock():
    """Sculpted beveled cluster of 3 grounded boulders."""
    reset()
    name = 'field_rock'
    ms = creature_mat_specs(name)
    g = Geometry()
    boulders = [
        ( 0.00,  0.00, 0.26, (0.72, 0.58, 0.44), '8e9482'),
        ( 0.56, -0.24, 0.18, (0.48, 0.42, 0.30), '9ea28f'),
        (-0.52,  0.22, 0.16, (0.42, 0.36, 0.26), '7d8373'),
    ]
    for rx, ry, rz, dims, col in boulders:
        g.oval((rx, ry, rz), dims, col, 'Root', n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.8)
    save_field(name, build_static_obj(g, name, ms), ms, size=512)


if __name__ == '__main__':
    build_return_shrine()
    build_mill()
    build_belfry()
    build_ruin('field_ruin_sand', snow=False)
    build_ruin('field_ruin_snow', snow=True)
    build_water_gate()
    build_furnace()
    build_beacon_flag()
    build_cache_chest()
    build_fallen_log()
    build_conifer('field_conifer', snow=False)
    build_conifer('field_conifer_snow', snow=True)
    build_biome_broadleaf('field_broadleaf_forest', ['487a50', '6c9250', '8fac62', 'b2c272'])
    build_biome_broadleaf('field_broadleaf_autumn', ['8c6246', 'ad8154', 'c99f68', 'e2bc7c'])
    build_biome_broadleaf('field_broadleaf_swamp',  ['426e5e', '598570', '7fa377', '9eb688'])
    build_cactus()
    build_crystal('field_crystal_teal',  ['6eb6b2', '96d6c6', '78b8ba'])
    build_crystal('field_crystal_ice',   ['94c4d8', 'b4dce4', '88bad2'])
    build_crystal('field_crystal_ember', ['e6824e', 'f6ad62', 'cc6a4a'])
    build_headstone()
    build_basalt()
    build_fungus()
    build_rock()
