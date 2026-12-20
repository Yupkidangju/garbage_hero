"""Phase 3 Wheel Village expansion assets: inn, hall, fountain, bridge, well, signboard & 12 interior props."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU

sys.path.insert(0, str(Path(__file__).resolve().parent))

from model_tools import (
    Geometry, reset, creature_mat_specs,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
)
from village_assets import (
    build_static_obj, save_static, box, add_lantern, add_window, add_tiled_roof, add_wagon_wheel,
    TIMBER, TIMBER_DARK, WOOD_MID, WOOD_HI, STONE, STONE_HI, STONE_DARK,
    IRON, IRON_HI, BRASS, BRASS_HI, CREAM, CREAM_SH,
    TEAL_CANVAS, TEAL_DARK, TEAL_HI, GLASS_WARM, GLASS_WINDOW, SHUTTER,
    LEAVES_DARK, LEAVES_MID, LEAVES_HI, LEAVES_SUN,
)

RED_ROOF = ['9e5446', 'be7057', 'cc805e', 'ba6955', 'c57659', 'd18a67']
TEAL_ROOF = ['376767', '4c827a', '528b81', '447c77', '5d9084', '60958b']
AMBER_ROOF = ['9a5c34', 'b87442', 'c9874e', 'aa673b', 'c27e48']


def build_inn():
    """Two-story half-timbered Wheel Village Inn (w=7.4, d=5.4, h=5.0, front=-Y)."""
    reset()
    name = 'village_inn'
    ms = creature_mat_specs(name)
    g = Geometry()
    w, d, h1, h2 = 7.4, 5.4, 2.7, 2.3
    box(g, (0, 0, 0.28), (w + 0.36, d + 0.36, 0.56), STONE, MAT_C_MATTE, bevel=0.05)
    box(g, (0, 0, 0.56 + h1 * 0.5), (w, d, h1), CREAM_SH, MAT_C_MATTE, bevel=0.04)
    # Slightly cantilevered warm upper floor
    uw, ud = w + 0.42, d + 0.34
    box(g, (0, 0, 0.56 + h1 + h2 * 0.5), (uw, ud, h2), CREAM, MAT_C_MATTE, bevel=0.04)
    # Corner & bay timber posts
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(g, (sx * w * 0.5, sy * d * 0.5, 0.56 + h1 * 0.5), (0.28, 0.28, h1 + 0.1), TIMBER, MAT_C_LEATHER, bevel=0.02)
            box(g, (sx * uw * 0.5, sy * ud * 0.5, 0.56 + h1 + h2 * 0.5), (0.26, 0.26, h2 + 0.1), TIMBER, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, -d * 0.5 - 0.08, 0.56 + h1), (uw + 0.16, 0.26, 0.22), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, ud * 0.5 + 0.08, 0.56 + h1), (uw + 0.16, 0.26, 0.22), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    for mx in (-1.65, 1.65):
        box(g, (mx, -uw * 0.0 + (-ud * 0.5 - 0.02), 0.56 + h1 + h2 * 0.5), (0.20, 0.18, h2), TIMBER, MAT_C_LEATHER, bevel=0.015)
    # Stone chimney on right side
    box(g, (w * 0.5 - 0.55, 1.15, 3.85), (1.15, 1.15, 7.7), STONE_DARK, MAT_C_MATTE, bevel=0.04)
    box(g, (w * 0.5 - 0.55, 1.15, 7.78), (1.38, 1.38, 0.30), STONE_HI, MAT_C_MATTE, bevel=0.03)
    # Front arched doorway (-Y) + porch awning + stone step
    box(g, (0, -d * 0.5 - 0.42, 0.16), (2.2, 0.85, 0.32), STONE_HI, MAT_C_MATTE, bevel=0.03)
    box(g, (0, -d * 0.5 - 0.04, 1.48), (1.62, 0.22, 2.26), TIMBER_DARK, MAT_C_LEATHER, bevel=0.03)
    box(g, (0, -d * 0.5 - 0.10, 1.42), (1.28, 0.14, 2.02), WOOD_MID, MAT_C_LEATHER, bevel=0.02)
    g.oval((0.40, -d * 0.5 - 0.19, 1.36), (0.06, 0.05, 0.06), BRASS_HI, 'Root', n=10, steps=5, mat_idx=MAT_C_METAL, outline=0.2)
    # Hanging porch awning & iron sign bracket
    box(g, (0, -d * 0.5 - 0.52, 2.74), (2.4, 1.05, 0.14), AMBER_ROOF[1], MAT_C_MATTE, bevel=0.02)
    for sx in (-1.05, 1.05):
        g.sweep_tube([(sx, -d * 0.5 - 0.88, 2.68), (sx, -d * 0.5 - 0.04, 2.05)], [0.06, 0.06], TIMBER, 'Root', n=8, mat_idx=MAT_C_LEATHER)
    g.sweep_tube([(1.32, -d * 0.5 - 0.12, 2.38), (1.32, -d * 0.5 - 1.18, 2.38)], [0.04, 0.04], IRON, 'Root', n=8, mat_idx=MAT_C_METAL)
    box(g, (1.32, -d * 0.5 - 0.82, 1.98), (0.09, 0.62, 0.44), BRASS, MAT_C_METAL, bevel=0.015)
    add_lantern(g, (-1.18, -d * 0.5 - 0.45, 2.18), sc=0.85)
    # Ground & upper windows
    for wx in (-2.42, 2.42):
        add_window(g, (wx, -d * 0.5 - 0.02, 1.82), w=0.82, h=0.92)
    for wx in (-2.55, 0.0, 2.55):
        add_window(g, (wx, -ud * 0.5 - 0.02, 4.35), w=0.78, h=0.88)
    # Tiled warm amber gable roof + dormer peak
    add_tiled_roof(g, (0, 0, 0.56 + h1 + h2), uw + 0.90, ud + 0.95, 2.15, AMBER_ROOF)
    add_lantern(g, (1.18, -d * 0.5 - 0.45, 2.18), sc=0.85)
    save_static(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=14)


def build_hall():
    """Grand Wheel Village Elder Hall (w=8.0, d=5.8, h=4.8, teal roof, clock crest, front=-Y)."""
    reset()
    name = 'village_hall'
    ms = creature_mat_specs(name)
    g = Geometry()
    w, d, h = 8.0, 5.8, 4.6
    box(g, (0, 0, 0.34), (w + 0.44, d + 0.44, 0.68), STONE_DARK, MAT_C_MATTE, bevel=0.05)
    box(g, (0, 0, 0.68 + h * 0.5), (w, d, h), CREAM, MAT_C_MATTE, bevel=0.04)
    # Stone front steps & porch columns
    box(g, (0, -d * 0.5 - 0.58, 0.17), (3.4, 1.25, 0.34), STONE_HI, MAT_C_MATTE, bevel=0.03)
    box(g, (0, -d * 0.5 - 0.32, 0.48), (2.9, 0.72, 0.30), STONE, MAT_C_MATTE, bevel=0.03)
    for sx in (-1.38, 1.38):
        box(g, (sx, -d * 0.5 - 0.68, 2.15), (0.34, 0.34, 3.0), STONE_HI, MAT_C_MATTE, bevel=0.03)
        box(g, (sx, -d * 0.5 - 0.68, 3.72), (0.46, 0.46, 0.24), BRASS, MAT_C_METAL, bevel=0.02)
    box(g, (0, -d * 0.5 - 0.62, 3.92), (3.5, 1.35, 0.28), TEAL_DARK, MAT_C_MATTE, bevel=0.03)
    # Pilasters around walls
    for px in (-w * 0.5, -2.1, 2.1, w * 0.5):
        box(g, (px, -d * 0.5 - 0.04, 0.68 + h * 0.5), (0.32, 0.24, h + 0.05), TIMBER, MAT_C_LEATHER, bevel=0.02)
    # Double arched entrance doors
    box(g, (0, -d * 0.5 - 0.05, 1.92), (2.05, 0.22, 2.50), TIMBER_DARK, MAT_C_LEATHER, bevel=0.03)
    for sx in (-0.42, 0.42):
        box(g, (sx, -d * 0.5 - 0.12, 1.85), (0.76, 0.12, 2.26), WOOD_MID, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, -d * 0.5 - 0.17, 1.82), (0.08, 0.08, 2.26), IRON, MAT_C_METAL, bevel=0.01)
    # Brass clock/wheel emblem above portico
    add_wagon_wheel(g, (0, -d * 0.5 - 0.20, 4.46), 0.68, thickness=0.08)
    # Tall sunlit windows
    for wx in (-2.95, 2.95):
        add_window(g, (wx, -d * 0.5 - 0.02, 2.18), w=0.86, h=1.18)
        add_window(g, (wx, d * 0.5 + 0.02, 2.18), w=0.86, h=1.18)
    # Teal tiled main roof + central bell cupola
    add_tiled_roof(g, (0, 0, 0.68 + h), w + 1.0, d + 1.0, 2.35, TEAL_ROOF)
    box(g, (0, 0, 0.68 + h + 2.35), (1.35, 1.35, 1.25), CREAM_SH, MAT_C_MATTE, bevel=0.03)
    g.rings([(0, 0, 0.68 + h + 2.98, 1.02, 1.02), (0, 0, 0.68 + h + 3.85, 0.08, 0.08)],
            [TEAL_ROOF[1], BRASS_HI], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.75, quad_cap=True)
    save_static(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=14)


def build_fountain():
    """Octagonal Wheel Village central stone fountain (outer radius ~1.8m, height ~2.3m)."""
    reset()
    name = 'village_fountain'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([(0, 0, 0.0, 1.92, 1.92), (0, 0, 0.22, 1.88, 1.88), (0, 0, 0.66, 1.80, 1.80)],
            [STONE_DARK, STONE, STONE_HI], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85, quad_cap=True)
    # Water basin top disk
    g.rings([(0, 0, 0.50, 1.56, 1.56), (0, 0, 0.58, 1.56, 1.56)],
            ['5ba8a8', '8ad1cb'], 'Root', n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.3, quad_cap=True)
    # Rim blocks around octagon
    for i in range(8):
        a = TAU * i / 8.0 + pi / 8.0
        ca, sa = cos(a), sin(a)
        box(g, (ca * 1.66, sa * 1.66, 0.68), (0.36, 0.36, 0.22), STONE_HI, MAT_C_MATTE, bevel=0.025)
    # Central pedestal & tiered upper bowl
    g.rings([(0, 0, 0.50, 0.56, 0.56), (0, 0, 1.35, 0.34, 0.34), (0, 0, 1.52, 0.88, 0.88), (0, 0, 1.66, 0.92, 0.92)],
            [STONE_DARK, STONE, STONE_HI, STONE_HI], 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8, quad_cap=True)
    g.rings([(0, 0, 1.62, 0.72, 0.72), (0, 0, 1.69, 0.72, 0.72)],
            ['7cc8c4', 'b6ebe6'], 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.25, quad_cap=True)
    g.rings([(0, 0, 1.66, 0.24, 0.24), (0, 0, 2.28, 0.14, 0.14), (0, 0, 2.48, 0.05, 0.05)],
            [BRASS, BRASS_HI, BRASS_HI], 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65, quad_cap=True)
    add_wagon_wheel(g, (0, 0, 2.15), 0.34, thickness=0.045)
    save_static(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=12)


def build_bridge():
    """Arched timber-and-stone brook bridge spanning X (6.4m long x 3.8m wide)."""
    reset()
    name = 'village_bridge'
    ms = creature_mat_specs(name)
    g = Geometry()
    length, width = 6.4, 3.8
    # Curved deck planks along X
    n_planks = 18
    for i in range(n_planks):
        t = (i + 0.5) / n_planks
        x = (t - 0.5) * length
        arch_z = 0.42 * (1.0 - ((t - 0.5) * 2.0) ** 2) + 0.08
        tone = WOOD_MID if i % 2 == 0 else WOOD_HI
        box(g, (x, 0, arch_z), (length / n_planks - 0.03, width, 0.18), tone, MAT_C_LEATHER, bevel=0.02)
    # Stone abutments at both banks
    for sx in (-1, 1):
        box(g, (sx * (length * 0.5 - 0.35), 0, 0.05), (0.95, width + 0.36, 0.46), STONE, MAT_C_MATTE, bevel=0.04)
    # Side railings + 4 corner lantern posts
    for sy in (-1, 1):
        ry = sy * (width * 0.5 - 0.14)
        pts = [((i / 6.0 - 0.5) * length, ry, 0.42 * (1.0 - ((i / 6.0 - 0.5) * 2.0) ** 2) + 1.02) for i in range(7)]
        g.sweep_tube(pts, 0.065, TIMBER, 'Root', n=8, mat_idx=MAT_C_LEATHER, outline=0.7)
        for sx in (-1, 1):
            px = sx * (length * 0.5 - 0.18)
            box(g, (px, ry, 0.72), (0.24, 0.24, 1.44), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
            box(g, (px, ry, 1.46), (0.30, 0.30, 0.12), BRASS, MAT_C_METAL, bevel=0.015)
        for mx in (-1.1, 1.1):
            az = 0.42 * (1.0 - (mx / (length * 0.5)) ** 2)
            box(g, (mx, ry, az + 0.55), (0.14, 0.14, 0.92), TIMBER, MAT_C_LEATHER, bevel=0.015)
    add_lantern(g, (-length * 0.5 + 0.18, -width * 0.5 + 0.14, 1.54), sc=0.72)
    add_lantern(g, (length * 0.5 - 0.18, width * 0.5 - 0.14, 1.54), sc=0.72)
    save_static(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=12)


def build_well():
    """Stone residential well with pitched red-tile canopy."""
    reset()
    name = 'village_well'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([(0, 0, 0.0, 0.96, 0.96), (0, 0, 0.88, 0.90, 0.90)],
            [STONE_DARK, STONE_HI], 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85, quad_cap=True)
    g.rings([(0, 0, 0.70, 0.68, 0.68), (0, 0, 0.82, 0.68, 0.68)],
            ['3c6d75', '65a5a8'], 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.2, quad_cap=True)
    for sx in (-0.78, 0.78):
        box(g, (sx, 0, 1.48), (0.16, 0.16, 1.45), TIMBER, MAT_C_LEATHER, bevel=0.015)
    g.sweep_tube([(-0.92, 0, 1.48), (0.98, 0, 1.48)], [0.06, 0.06], WOOD_MID, 'Root', n=8, mat_idx=MAT_C_LEATHER)
    add_tiled_roof(g, (0, 0, 2.08), 2.15, 1.65, 0.68, RED_ROOF)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=12)


def build_signboard():
    """Village square wooden noticeboard with parchment posters."""
    reset()
    name = 'village_signboard'
    ms = creature_mat_specs(name)
    g = Geometry()
    for sx in (-0.82, 0.82):
        box(g, (sx, 0, 0.95), (0.18, 0.18, 1.90), TIMBER_DARK, MAT_C_LEATHER, bevel=0.015)
    box(g, (0, 0, 1.28), (1.72, 0.16, 1.05), WOOD_MID, MAT_C_LEATHER, bevel=0.02)
    for px, pz, pw, ph in [(-0.42, 1.34, 0.44, 0.56), (0.12, 1.26, 0.40, 0.48), (0.52, 1.38, 0.30, 0.42)]:
        box(g, (px, -0.09, pz), (pw, 0.03, ph), CREAM, MAT_C_MATTE, bevel=0.005, outline=0.25)
    add_tiled_roof(g, (0, 0, 1.88), 2.15, 0.68, 0.34, TEAL_ROOF)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=12)


def build_int_counter():
    reset()
    name = 'int_counter'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.48), (2.56, 0.72, 0.96), WOOD_MID, MAT_C_LEATHER, bevel=0.025)
    box(g, (0, 0, 1.00), (2.70, 0.84, 0.10), WOOD_HI, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, -0.37, 0.48), (2.28, 0.04, 0.70), TIMBER_DARK, MAT_C_LEATHER, bevel=0.01)
    # Ledger & brass inkwell
    box(g, (-0.65, -0.05, 1.08), (0.36, 0.28, 0.06), CREAM, MAT_C_MATTE, bevel=0.008)
    g.rings([(0.65, -0.02, 1.05, 0.09, 0.09), (0.65, -0.02, 1.22, 0.08, 0.08)], BRASS, 'Root', n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, quad_cap=True)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_bed():
    reset()
    name = 'int_bed'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.22), (1.22, 2.08, 0.36), TIMBER, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, 0.96, 0.56), (1.28, 0.14, 0.96), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, -0.96, 0.38), (1.28, 0.14, 0.60), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, 0, 0.45), (1.10, 1.84, 0.20), CREAM, MAT_C_MATTE, bevel=0.03)
    box(g, (0, -0.18, 0.50), (1.12, 1.38, 0.18), TEAL_CANVAS, MAT_C_MATTE, bevel=0.03)
    box(g, (0, 0.66, 0.58), (0.76, 0.42, 0.18), CREAM_SH, MAT_C_MATTE, bevel=0.04)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_table():
    reset()
    name = 'int_table'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.74), (1.64, 1.02, 0.10), WOOD_HI, MAT_C_LEATHER, bevel=0.02)
    for sx in (-0.64, 0.64):
        for sy in (-0.36, 0.36):
            box(g, (sx, sy, 0.36), (0.12, 0.12, 0.72), TIMBER, MAT_C_LEATHER, bevel=0.015)
    box(g, (0, 0, 0.85), (0.18, 0.18, 0.14), BRASS, MAT_C_METAL, bevel=0.02)
    g.oval((0, 0, 0.98), (0.05, 0.05, 0.08), GLASS_WARM, 'Root', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.2)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_chair():
    reset()
    name = 'int_chair'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.44), (0.48, 0.48, 0.07), WOOD_MID, MAT_C_LEATHER, bevel=0.015)
    for sx in (-0.19, 0.19):
        for sy in (-0.19, 0.19):
            lh = 0.92 if sy > 0 else 0.44
            box(g, (sx, sy, lh * 0.5), (0.07, 0.07, lh), TIMBER, MAT_C_LEATHER, bevel=0.01)
    box(g, (0, 0.19, 0.80), (0.44, 0.07, 0.24), WOOD_HI, MAT_C_LEATHER, bevel=0.012)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_bookshelf():
    reset()
    name = 'int_bookshelf'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0.05, 1.02), (1.46, 0.42, 2.04), TIMBER, MAT_C_LEATHER, bevel=0.025)
    box(g, (0, 0.05, 2.08), (1.58, 0.50, 0.12), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    book_cols = ['9e5446', '4c827a', 'c89660', '536782', '8f674d']
    for row in range(4):
        sz = 0.38 + row * 0.44
        box(g, (0, -0.14, sz - 0.16), (1.30, 0.10, 0.06), WOOD_HI, MAT_C_LEATHER, bevel=0.008)
        for bi in range(6):
            bx = -0.50 + bi * 0.20
            box(g, (bx, -0.12, sz), (0.14, 0.22, 0.26 + (bi % 2) * 0.05), book_cols[(row + bi) % 5], MAT_C_MATTE, bevel=0.008, outline=0.25)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_fireplace():
    reset()
    name = 'int_fireplace'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 1.08), (1.92, 0.86, 2.16), STONE, MAT_C_MATTE, bevel=0.04)
    box(g, (0, -0.04, 1.18), (2.06, 0.96, 0.18), TIMBER_DARK, MAT_C_LEATHER, bevel=0.025)
    box(g, (0, -0.34, 0.52), (1.06, 0.34, 0.82), '2b2422', MAT_C_MATTE, bevel=0.02)
    # Glowing hearth embers & logs
    for ox, col in [(-0.18, 'ff9148'), (0.0, 'ffd96e'), (0.20, 'e86b3a')]:
        g.oval((ox, -0.36, 0.30), (0.18, 0.14, 0.22), col, 'Root', n=10, steps=6, mat_idx=MAT_C_GLASS, outline=0.1)
    box(g, (0, 0.04, 2.65), (1.10, 0.68, 1.10), STONE_DARK, MAT_C_MATTE, bevel=0.03)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_weapon_rack():
    reset()
    name = 'int_weapon_rack'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.09), (1.42, 0.50, 0.18), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    for sx in (-0.58, 0.58):
        box(g, (sx, 0, 0.88), (0.12, 0.14, 1.56), TIMBER, MAT_C_LEATHER, bevel=0.015)
    box(g, (0, 0, 1.18), (1.30, 0.12, 0.12), WOOD_MID, MAT_C_LEATHER, bevel=0.015)
    for ox in (-0.32, 0.0, 0.32):
        box(g, (ox, -0.05, 0.96), (0.09, 0.04, 1.16), IRON_HI, MAT_C_METAL, bevel=0.008)
        box(g, (ox, -0.05, 0.48), (0.26, 0.06, 0.07), BRASS, MAT_C_METAL, bevel=0.008)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_workbench():
    reset()
    name = 'int_workbench'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.84), (1.82, 0.78, 0.12), WOOD_HI, MAT_C_LEATHER, bevel=0.02)
    for sx in (-0.76, 0.76):
        box(g, (sx, 0, 0.42), (0.16, 0.64, 0.84), TIMBER, MAT_C_LEATHER, bevel=0.02)
    box(g, (0, 0, 0.30), (1.44, 0.54, 0.08), WOOD_MID, MAT_C_LEATHER, bevel=0.015)
    # Mini anvil & brass gear
    box(g, (-0.42, -0.02, 1.02), (0.42, 0.24, 0.24), IRON, MAT_C_METAL, bevel=0.02)
    g.rings([(0.44, 0, 0.91, 0.20, 0.20), (0.44, 0, 0.96, 0.20, 0.20)], BRASS, 'Root', n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, quad_cap=True)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_rug():
    reset()
    name = 'int_rug'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.025), (2.82, 1.98, 0.05), '8d4942', MAT_C_MATTE, bevel=0.012, outline=0.25)
    box(g, (0, 0, 0.032), (2.42, 1.58, 0.045), BRASS, MAT_C_MATTE, bevel=0.01, outline=0.2)
    box(g, (0, 0, 0.038), (2.14, 1.30, 0.042), TEAL_DARK, MAT_C_MATTE, bevel=0.01, outline=0.2)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_keg_rack():
    reset()
    name = 'int_keg_rack'
    ms = creature_mat_specs(name)
    g = Geometry()
    for sx in (-0.54, 0.54):
        box(g, (sx, 0, 0.36), (0.14, 0.68, 0.72), TIMBER_DARK, MAT_C_LEATHER, bevel=0.015)
    for kx in (-0.34, 0.34):
        g.sweep_tube([(kx, -0.34, 0.76), (kx, 0.34, 0.76)], [0.28, 0.28], WOOD_MID, 'Root', n=14, mat_idx=MAT_C_LEATHER, outline=0.65)
        box(g, (kx, -0.36, 0.72), (0.09, 0.08, 0.14), BRASS, MAT_C_METAL, bevel=0.01)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_wardrobe():
    reset()
    name = 'int_wardrobe'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.94), (1.16, 0.58, 1.88), WOOD_MID, MAT_C_LEATHER, bevel=0.025)
    box(g, (0, 0, 1.92), (1.28, 0.66, 0.14), TIMBER_DARK, MAT_C_LEATHER, bevel=0.02)
    for sx in (-0.26, 0.26):
        box(g, (sx, -0.30, 0.94), (0.48, 0.04, 1.56), TIMBER, MAT_C_LEATHER, bevel=0.01)
        g.oval((sx * 0.28, -0.34, 0.96), (0.035, 0.035, 0.035), BRASS_HI, 'Root', n=8, steps=4, mat_idx=MAT_C_METAL, outline=0.15)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


def build_int_potted_plant():
    reset()
    name = 'int_potted_plant'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([(0, 0, 0.0, 0.22, 0.22), (0, 0, 0.42, 0.30, 0.30), (0, 0, 0.48, 0.32, 0.32)],
            ['9e5f44', 'be8256', 'be8256'], 'Root', n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.7, quad_cap=True)
    g.oval((0, 0, 0.72), (0.34, 0.34, 0.28), LEAVES_MID, 'Root', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.6)
    g.oval((0.12, -0.08, 0.90), (0.24, 0.22, 0.22), LEAVES_HI, 'Root', n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.5)
    g.oval((-0.14, 0.06, 0.86), (0.22, 0.22, 0.20), LEAVES_DARK, 'Root', n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.5)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=10)


BUILDERS = [
    build_inn,
    build_hall,
    build_fountain,
    build_bridge,
    build_well,
    build_signboard,
    build_int_counter,
    build_int_bed,
    build_int_table,
    build_int_chair,
    build_int_bookshelf,
    build_int_fireplace,
    build_int_weapon_rack,
    build_int_workbench,
    build_int_rug,
    build_int_keg_rack,
    build_int_wardrobe,
    build_int_potted_plant,
]

if __name__ == '__main__':
    for fn in BUILDERS:
        fn()
    print(f"Generated {len(BUILDERS)} Phase 3 village & interior GLBs.")
