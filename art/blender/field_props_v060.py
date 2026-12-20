"""v0.6.0 Phase 1 — 31 themed field prop GLBs (common 12 + biome-specific 18 + waypoint 1).
Matches the stylized cel-shaded quad manifold + Cycles AO/ORM pipeline of field_assets.py.
Blender coordinate contract: front = -Y, up = +Z, ground pivot = Z=0 (-> Godot front=+Z, up=+Y).
"""
import sys
from pathlib import Path
from math import cos, sin, pi, radians, tau as TAU

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector, Matrix

from model_tools import (
    Geometry, reset, lerp_hex,
    finalize_stylized_mesh, creature_mat_specs,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    HERE, MODEL_DIR,
)
from village_assets import (
    build_static_obj, box, add_wagon_wheel, add_tiled_roof, add_window, add_lantern,
    TIMBER, TIMBER_DARK, WOOD_MID, WOOD_HI, STONE, STONE_HI, STONE_DARK,
    IRON, IRON_HI, BRASS, BRASS_HI, CREAM, CREAM_SH,
    TEAL_CANVAS, TEAL_DARK, TEAL_HI, GLASS_WARM, GLASS_WINDOW,
)
from forest_bosses import hoop, leaf, branch

FIELD_BLEND_DIR = HERE / 'field'
FIELD_GLB_DIR = MODEL_DIR / 'field'
FIELD_BLEND_DIR.mkdir(parents=True, exist_ok=True)
FIELD_GLB_DIR.mkdir(parents=True, exist_ok=True)


def save_field(name, obj, mat_specs, size=512, ao_samples=8):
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


def _rotate_submesh(g, start_v, pivot, euler_xyz):
    rot = Matrix.Identity(4)
    if euler_xyz[0]:
        rot = rot @ Matrix.Rotation(euler_xyz[0], 4, 'X')
    if euler_xyz[1]:
        rot = rot @ Matrix.Rotation(euler_xyz[1], 4, 'Y')
    if euler_xyz[2]:
        rot = rot @ Matrix.Rotation(euler_xyz[2], 4, 'Z')
    pv = Vector(pivot)
    for i in range(start_v, len(g.verts)):
        p = Vector(g.verts[i]) - pv
        g.verts[i] = tuple(rot @ p + pv)


def _tilted_box(g, center, size, rgb, euler=(0.0, 0.0, 0.0), mat_idx=MAT_C_MATTE, bevel=0.015, outline=0.8):
    sv = len(g.verts)
    box(g, center, size, rgb, mat_idx=mat_idx, bevel=bevel, outline=outline)
    if any(abs(a) > 1e-5 for a in euler):
        _rotate_submesh(g, sv, center, euler)


def _tilted_wheel(g, center, radius, thickness=0.08, euler=(0.0, 0.0, 0.0)):
    sv = len(g.verts)
    add_wagon_wheel(g, center, radius, thickness=thickness, detail='field')
    if any(abs(a) > 1e-5 for a in euler):
        _rotate_submesh(g, sv, center, euler)


def _crystal_spire(g, base, height, radius, rgb, tip_rgb, n=6, lean=(0.0, 0.0)):
    bx, by, bz = base
    lx, ly = lean
    g.rings([
        (bx, by, bz, radius, radius * 0.88),
        (bx + lx * 0.35, by + ly * 0.35, bz + height * 0.35, radius * 0.92, radius * 0.82),
        (bx + lx * 0.78, by + ly * 0.78, bz + height * 0.78, radius * 0.56, radius * 0.48),
        (bx + lx, by + ly, bz + height, 0.015, 0.015),
    ], [rgb, rgb, lerp_hex(rgb, tip_rgb, 0.55), tip_rgb], 'Root', n=n,
       cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.5, quad_cap=True)


def _stone_slab(g, pos, dims, rgb, euler=(0.0, 0.0, 0.0)):
    _tilted_box(g, pos, dims, rgb, euler=euler, mat_idx=MAT_C_MATTE, bevel=0.025, outline=0.75)


def _log_piece(g, a, b, r0, r1, col_bark, col_cut=None, n=10):
    g.sweep_tube([a, b], [r0, r1], col_bark, 'Root', n=n, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.8)
    if col_cut:
        d = (Vector(b) - Vector(a)).normalized()
        c_end = tuple(Vector(b) + d * 0.01)
        g.sweep_tube([b, c_end], [r1 * 0.82, r1 * 0.78], col_cut, 'Root', n=n, subdiv=1, mat_idx=MAT_C_MATTE, outline=0.35)


# ---- A. Common 12 Props ----

def build_wrecked_wagon():
    reset()
    name = 'prop_wrecked_wagon'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    # Bed frame & planks
    box(g, (0, 0, 0.56), (3.10, 1.56, 0.14), TIMBER, MAT_C_LEATHER, bevel=0.02)
    for k in range(5):
        py = -0.62 + k * 0.31
        box(g, (0, py, 0.65), (3.04, 0.25, 0.05), WOOD_MID if k % 2 == 0 else WOOD_HI, MAT_C_LEATHER, bevel=0.01)
    # Broken side rails
    for sy in (-0.74, 0.74):
        for px in (-1.28, -0.42, 0.48, 1.28):
            h = 0.62 if not (sy < 0 and px > 0.2) else 0.32
            box(g, (px, sy, 0.66 + h * 0.5), (0.09, 0.09, h), TIMBER_DARK, MAT_C_LEATHER, bevel=0.01)
        box(g, (-0.30 if sy < 0 else 0.0, sy, 1.02), (2.2 if sy < 0 else 3.05, 0.08, 0.10), WOOD_MID, MAT_C_LEATHER, bevel=0.01)
        if sy > 0:
            box(g, (0.0, sy, 1.28), (2.95, 0.07, 0.09), WOOD_HI, MAT_C_LEATHER, bevel=0.01)
    # Broken canopy hoops
    for hx, tilt_ang in ((-1.10, 0.0), (-0.25, 0.08), (0.65, -0.22)):
        pts = [(hx + sin(a) * tilt_ang, cos(a) * 0.74, 1.15 + sin(a) * 0.62) for a in [pi * i / 8 for i in range(9)]]
        g.sweep_tube(pts, [0.045] * len(pts), TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)
    # Tattered canvas remnant over back half
    _tilted_box(g, (-0.68, 0.05, 1.66), (1.15, 1.18, 0.08), 'b9a788', euler=(0.14, 0.06, -0.05), mat_idx=MAT_C_MATTE, bevel=0.015)
    # Front tongue broken downward
    _log_piece(g, (1.50, -0.35, 0.52), (2.35, -0.32, 0.12), 0.055, 0.04, TIMBER)
    _log_piece(g, (1.50, 0.35, 0.52), (2.10, 0.38, 0.24), 0.055, 0.045, TIMBER)
    # Two intact wheels, one cracked axle
    _tilted_wheel(g, (-0.98, 0.88, 0.56), 0.55, 0.08)
    _tilted_wheel(g, (-0.98, -0.88, 0.56), 0.55, 0.08)
    _tilted_wheel(g, (0.98, 0.88, 0.44), 0.44, 0.07)
    # Tilt whole wagon body onto the missing front-right wheel side
    _rotate_submesh(g, sv, (0.0, 0.0, 0.0), (radians(11.0), radians(-7.0), radians(4.0)))
    # Detached wheel lying flat on the ground beside the wreck
    _tilted_wheel(g, (1.18, -1.25, 0.07), 0.44, 0.07, euler=(radians(86.0), 0.0, radians(22.0)))
    # Spilled crate nearby
    _tilted_box(g, (-0.12, -1.22, 0.26), (0.56, 0.48, 0.48), WOOD_MID, euler=(0.05, 0.08, 0.42), mat_idx=MAT_C_LEATHER, bevel=0.016)
    # Ground ensure: raise slightly so tilted lowest part rests near z=0
    min_z = min(v[2] for v in g.verts)
    if min_z < -0.02:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_broken_cart():
    reset()
    name = 'prop_broken_cart'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    box(g, (0, 0, 0.42), (1.42, 1.02, 0.10), WOOD_MID, MAT_C_LEATHER, bevel=0.016)
    for sy in (-0.48, 0.48):
        box(g, (0, sy, 0.62), (1.44, 0.08, 0.34), TIMBER, MAT_C_LEATHER, bevel=0.012)
    box(g, (-0.68, 0, 0.62), (0.08, 1.04, 0.34), WOOD_HI, MAT_C_LEATHER, bevel=0.012)
    # Handles forward
    for sy in (-0.38, 0.38):
        _log_piece(g, (0.68, sy, 0.44), (1.35, sy, 0.18), 0.045, 0.036, TIMBER)
    _tilted_wheel(g, (-0.10, 0.58, 0.38), 0.38, 0.06)
    _tilted_box(g, (-0.28, -0.05, 0.68), (0.48, 0.42, 0.36), 'b58d5c', euler=(0.06, -0.10, 0.25), mat_idx=MAT_C_LEATHER, bevel=0.014)
    _tilted_box(g, (0.18, 0.16, 0.64), (0.36, 0.34, 0.32), '9f744c', euler=(-0.12, 0.08, -0.32), mat_idx=MAT_C_LEATHER, bevel=0.014)
    _rotate_submesh(g, sv, (0.0, 0.0, 0.0), (radians(-16.0), radians(8.0), 0.0))
    _tilted_wheel(g, (0.28, -0.78, 0.06), 0.36, 0.06, euler=(radians(85.0), 0.0, 0.3))
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_ruined_house_wall():
    reset()
    name = 'prop_ruined_house_wall'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Stone foundation L-shape
    box(g, (-0.15, 1.15, 0.24), (3.45, 0.58, 0.48), STONE_DARK, MAT_C_MATTE, bevel=0.028)
    box(g, (-1.62, -0.18, 0.24), (0.58, 2.75, 0.48), STONE_DARK, MAT_C_MATTE, bevel=0.028)
    # Jagged back plaster/stone wall (steep drop to right)
    wall_cols = [
        (-1.45, 1.15, 1.38, 0.68, 2.38, STONE),
        (-0.80, 1.15, 1.24, 0.68, 2.05, CREAM_SH),
        (-0.15, 1.15, 0.90, 0.66, 1.32, CREAM_SH),
        (0.55, 1.15, 0.68, 0.78, 0.90, STONE),
        (1.22, 1.15, 0.48, 0.62, 0.50, STONE_HI),
    ]
    for wx, wy, cz, sw, sh, col in wall_cols:
        box(g, (wx, wy, cz), (sw, 0.42, sh), col, MAT_C_MATTE, bevel=0.025)
    # Side wall with broken window opening
    box(g, (-1.62, 0.58, 1.28), (0.42, 0.88, 1.98), CREAM_SH, MAT_C_MATTE, bevel=0.022)
    box(g, (-1.62, -0.68, 0.85), (0.42, 0.95, 1.12), STONE, MAT_C_MATTE, bevel=0.022)
    box(g, (-1.62, -0.08, 0.66), (0.44, 0.58, 0.48), STONE_HI, MAT_C_MATTE, bevel=0.02)
    # Timber corner & exposed beam framing
    box(g, (-1.62, 1.15, 1.48), (0.22, 0.22, 2.65), TIMBER, MAT_C_LEATHER, bevel=0.015)
    _tilted_box(g, (-0.52, 0.45, 1.85), (2.15, 0.14, 0.15), TIMBER_DARK, euler=(0.08, 0.22, -0.18), mat_idx=MAT_C_LEATHER, bevel=0.014)
    _tilted_box(g, (-1.05, 0.12, 0.92), (0.14, 1.85, 0.14), TIMBER, euler=(0.45, 0.0, 0.12), mat_idx=MAT_C_LEATHER, bevel=0.012)
    # Fallen rubble blocks at front
    for rx, ry, rz, dims, col, eul in (
        (0.95, 0.48, 0.18, (0.58, 0.46, 0.36), STONE, (0.1, -0.15, 0.5)),
        (0.28, 0.18, 0.14, (0.46, 0.38, 0.28), STONE_HI, (0.05, 0.18, -0.4)),
        (-0.88, -0.58, 0.15, (0.52, 0.42, 0.30), STONE_DARK, (-0.12, 0.08, 0.7)),
        (1.45, 0.86, 0.11, (0.38, 0.34, 0.22), STONE, (0.2, 0.1, 1.1)),
    ):
        _stone_slab(g, (rx, ry, rz), dims, col, eul)
    # Broken window frame on intact front face (-Y)
    box(g, (-0.85, 0.93, 1.38), (0.64, 0.09, 0.76), TIMBER_DARK, MAT_C_LEATHER, bevel=0.01)
    box(g, (-0.85, 0.91, 1.38), (0.48, 0.05, 0.60), '39484d', MAT_C_MATTE, bevel=0.008)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_ruined_roof_frame():
    reset()
    name = 'prop_ruined_roof_frame'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Two remaining low stone piers
    box(g, (-1.18, -0.35, 0.42), (0.48, 0.48, 0.84), STONE, MAT_C_MATTE, bevel=0.025)
    box(g, (-1.18, 0.75, 0.68), (0.48, 0.48, 1.36), STONE_DARK, MAT_C_MATTE, bevel=0.025)
    # Collapsed pitched roof section resting diagonally onto ground
    sv = len(g.verts)
    add_tiled_roof(g, (0, 0, 0.10), 3.0, 2.35, 0.95, ['9a5547', 'b56c54', '8b4d42', 'c07e5d'])
    # Rafters underneath
    for rx in (-1.1, -0.35, 0.4, 1.1):
        _tilted_box(g, (rx, -0.52, 0.56), (0.10, 1.35, 0.10), TIMBER, euler=(-0.68, 0, 0), mat_idx=MAT_C_LEATHER, bevel=0.01)
        _tilted_box(g, (rx, 0.52, 0.56), (0.10, 1.35, 0.10), TIMBER, euler=(0.68, 0, 0), mat_idx=MAT_C_LEATHER, bevel=0.01)
    _rotate_submesh(g, sv, (0.0, 0.0, 0.0), (radians(14.0), radians(23.0), radians(-8.0)))
    for i in range(sv, len(g.verts)):
        v = g.verts[i]
        g.verts[i] = (v[0] + 0.10, v[1] + 0.10, v[2] + 0.55)
    # Loose tiles & beams around base
    for tx, ty, col, ang in ((0.95, -0.95, 'a55d4c', 0.4), (0.55, -1.15, '8f5143', -0.6), (1.35, -0.62, 'c07e5d', 1.1)):
        _tilted_box(g, (tx, ty, 0.05), (0.36, 0.28, 0.06), col, euler=(0.06, -0.08, ang), mat_idx=MAT_C_MATTE, bevel=0.01)
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_boulder_tall():
    reset()
    name = 'prop_boulder_tall'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([
        (0.0, 0.0, 0.0, 1.05, 0.90),
        (0.06, -0.04, 0.72, 0.98, 0.84),
        (-0.08, 0.05, 1.65, 0.82, 0.70),
        (-0.14, 0.08, 2.38, 0.56, 0.46),
        (-0.18, 0.10, 2.75, 0.24, 0.20),
    ], ['7a8070', '8d9281', '9da08e', 'b0b09b', 'bdbca7'], 'Root', n=9,
       cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85, quad_cap=True)
    # Shoulder rock flanking base
    g.oval((0.76, -0.32, 0.46), (0.58, 0.50, 0.54), '858a78', 'Root', n=9, steps=5, mat_idx=MAT_C_MATTE, outline=0.75)
    g.oval((-0.68, 0.36, 0.30), (0.48, 0.44, 0.36), '757a6b', 'Root', n=9, steps=5, mat_idx=MAT_C_MATTE, outline=0.7)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_boulder_moss():
    reset()
    name = 'prop_boulder_moss'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.oval((0.0, 0.0, 0.36), (0.86, 0.68, 0.48), '848a7a', 'Root', n=11, steps=5, mat_idx=MAT_C_MATTE, outline=0.8)
    g.oval((0.04, -0.04, 0.66), (0.64, 0.50, 0.20), '698b55', 'Root', n=10, steps=4, mat_idx=MAT_C_HAIR, outline=0.45)
    g.oval((0.68, 0.28, 0.24), (0.48, 0.42, 0.30), '8f9484', 'Root', n=9, steps=5, mat_idx=MAT_C_MATTE, outline=0.75)
    g.oval((0.68, 0.28, 0.44), (0.34, 0.28, 0.12), '7ba05c', 'Root', n=8, steps=4, mat_idx=MAT_C_HAIR, outline=0.4)
    g.oval((-0.60, -0.34, 0.20), (0.42, 0.36, 0.24), '747a6a', 'Root', n=9, steps=4, mat_idx=MAT_C_MATTE, outline=0.7)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_dead_tree():
    reset()
    name = 'prop_dead_tree'
    ms = creature_mat_specs(name)
    g = Geometry()
    bark_d = '5a473a'
    bark_m = '725b49'
    bark_h = '8b705a'
    # Twisted main trunk
    branch(g, [(0, 0, 0), (0.08, -0.05, 0.9), (-0.06, 0.08, 1.85), (0.12, 0.04, 2.75), (0.28, -0.06, 3.45)],
           [0.40, 0.28, 0.22, 0.14, 0.05], [bark_d, bark_m, bark_m, bark_h, bark_h], 'Root', sides=10, mat_idx=MAT_C_LEATHER, outline=0.85)
    # Roots gripping ground
    for k in range(5):
        a = TAU * k / 5.0 + 0.2
        branch(g, [(cos(a) * 0.22, sin(a) * 0.22, 0.48), (cos(a) * 0.56, sin(a) * 0.52, 0.16), (cos(a) * 0.84, sin(a) * 0.78, 0.0)],
               [0.14, 0.09, 0.03], [bark_d, bark_d, bark_m], 'Root', sides=7, mat_idx=MAT_C_LEATHER, outline=0.65)
    # Gnarled bare limbs
    limbs = [
        ([(0.02, 0.02, 1.65), (0.58, -0.28, 2.25), (0.98, -0.44, 2.78)], [0.14, 0.085, 0.025]),
        ([(-0.04, 0.06, 1.98), (-0.64, 0.22, 2.45), (-1.04, 0.48, 2.95)], [0.13, 0.075, 0.022]),
        ([(0.06, 0.05, 2.38), (-0.28, -0.58, 2.86), (-0.42, -0.88, 3.22)], [0.10, 0.06, 0.02]),
        ([(0.16, 0.02, 2.65), (0.54, 0.48, 3.12), (0.72, 0.72, 3.40)], [0.09, 0.05, 0.018]),
    ]
    for pts, rads in limbs:
        branch(g, pts, rads, [bark_m, bark_h, bark_h], 'Root', sides=7, mat_idx=MAT_C_LEATHER, outline=0.65)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_tree_stump():
    reset()
    name = 'prop_tree_stump'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([
        (0, 0, 0.0, 0.68, 0.62),
        (0, 0, 0.24, 0.50, 0.47),
        (0, 0, 0.62, 0.44, 0.42),
    ], ['5c4333', '76563f', '856248'], 'Root', n=14, cap_start=True, cap_end=False, mat_idx=MAT_C_LEATHER, outline=0.8)
    # Pale sawn wood ring top
    g.rings([
        (0, 0, 0.62, 0.43, 0.41),
        (0, 0, 0.65, 0.40, 0.38),
        (0, 0, 0.655, 0.14, 0.13),
    ], ['c79e69', 'dfb880', 'ba8b55'], 'Root', n=14, cap_start=False, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.45, quad_cap=True)
    # Buttress roots
    for k in range(5):
        a = TAU * k / 5.0 + 0.15
        branch(g, [(cos(a) * 0.32, sin(a) * 0.30, 0.32), (cos(a) * 0.68, sin(a) * 0.62, 0.02)],
               [0.14, 0.05], ['6b4d37', '5c4333'], 'Root', sides=6, mat_idx=MAT_C_LEATHER, outline=0.6)
    # Small moss patch + embedded rusted axe head & handle
    g.oval((-0.26, 0.28, 0.34), (0.22, 0.16, 0.10), '6f9552', 'Root', n=8, steps=4, mat_idx=MAT_C_HAIR, outline=0.35)
    _tilted_box(g, (0.14, -0.06, 0.78), (0.06, 0.26, 0.22), IRON, euler=(0.15, -0.35, 0.45), mat_idx=MAT_C_METAL, bevel=0.01)
    _log_piece(g, (0.18, -0.10, 0.84), (0.48, -0.32, 1.24), 0.032, 0.036, WOOD_HI)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_camp_tent():
    reset()
    name = 'prop_camp_tent'
    ms = creature_mat_specs(name)
    g = Geometry()
    # A-frame ridge tent canvas with rolled flaps & wooden poles
    for sx in (-1, 1):
        _tilted_box(g, (sx * 0.56, 0.0, 0.76), (1.36, 2.08, 0.09),
                    'd5b887' if sx < 0 else 'c6a674', euler=(0.0, sx * radians(47.0), 0.0), mat_idx=MAT_C_MATTE, bevel=0.018)
    # Back triangle wall
    g.beveled_plate([(-0.96, 1.0, 0.04), (0.96, 1.0, 0.04), (0.0, 1.0, 1.44)],
                    (0, 1, 0), half_thick=0.04, bevel_inset=0.02, bevel_depth=0.01,
                    rgb='b69666', bone='Root', mat_idx=MAT_C_MATTE, outline=0.6)
    # Accent teal stripe banner across top ridge
    box(g, (0.0, 0.0, 1.38), (0.18, 2.16, 0.14), TEAL_CANVAS, MAT_C_MATTE, bevel=0.015)
    # Wooden support poles front & back + ridge pole
    for py in (-1.06, 1.06):
        g.sweep_tube([(0, py, 0.0), (0, py, 1.56)], [0.055, 0.045], TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)
    g.sweep_tube([(0, -1.16, 1.44), (0, 1.16, 1.44)], [0.045, 0.045], WOOD_MID, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.5)
    # Front rolled entrance flaps
    for sx in (-1, 1):
        _tilted_box(g, (sx * 0.56, -0.98, 0.60), (0.58, 0.10, 1.10), TEAL_DARK, euler=(0.0, sx * radians(26.0), sx * 0.18), mat_idx=MAT_C_MATTE, bevel=0.012)
    # Sleeping mat peeking inside
    box(g, (0.0, -0.15, 0.07), (0.92, 1.45, 0.12), '886250', MAT_C_MATTE, bevel=0.02)
    # Corner tent pegs
    for sx in (-1, 1):
        for sy in (-0.98, 0.98):
            g.sweep_tube([(sx * 1.18, sy, 0.0), (sx * 1.24, sy, 0.24)], [0.03, 0.025], TIMBER_DARK, 'Root', n=6, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.4)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_campfire():
    reset()
    name = 'prop_campfire'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Ring of 9 grounded stones
    for k in range(9):
        a = TAU * k / 9.0
        g.oval((cos(a) * 0.48, sin(a) * 0.46, 0.10), (0.17, 0.15, 0.11),
               STONE if k % 2 == 0 else STONE_DARK, 'Root', n=7, steps=4, mat_idx=MAT_C_MATTE, outline=0.55)
    # Dark ash mound
    g.oval((0, 0, 0.05), (0.38, 0.36, 0.08), '4a423f', 'Root', n=10, steps=3, mat_idx=MAT_C_MATTE, outline=0.25)
    # Crossed charred logs
    for ang in (0.2, 1.25, 2.35):
        a = (cos(ang) * 0.36, sin(ang) * 0.36, 0.08)
        b = (-cos(ang) * 0.10, -sin(ang) * 0.10, 0.26)
        _log_piece(g, a, b, 0.075, 0.06, '533b2e', 'c47c48', n=8)
    # Glowing ember heart (glass shader for bright warm pop)
    _crystal_spire(g, (0.0, 0.0, 0.12), 0.38, 0.16, 'e86b3a', 'ffe07a', n=6)
    _crystal_spire(g, (0.10, -0.06, 0.12), 0.26, 0.10, 'f28b3e', 'fff0a8', n=5, lean=(0.05, -0.03))
    _crystal_spire(g, (-0.09, 0.07, 0.12), 0.22, 0.09, 'd85a32', 'ffd46b', n=5, lean=(-0.04, 0.03))
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_wooden_signpost():
    reset()
    name = 'prop_wooden_signpost'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.12), (0.44, 0.42, 0.24), STONE, MAT_C_MATTE, bevel=0.025)
    g.sweep_tube([(0, 0, 0.16), (0.03, 0, 2.12)], [0.10, 0.082], TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.75)
    box(g, (0.03, 0, 2.16), (0.22, 0.22, 0.14), WOOD_HI, MAT_C_LEATHER, bevel=0.02)
    # Upper pointed sign board pointing right (+X)
    _tilted_box(g, (0.36, -0.04, 1.72), (0.92, 0.08, 0.28), WOOD_MID, euler=(0, -0.05, 0.08), mat_idx=MAT_C_LEATHER, bevel=0.015)
    # Lower pointed sign board pointing left (-X)
    _tilted_box(g, (-0.32, 0.05, 1.32), (0.82, 0.08, 0.25), 'b58d5c', euler=(0, 0.06, -0.18), mat_idx=MAT_C_LEATHER, bevel=0.015)
    # Small brass nail dots / lantern hook
    box(g, (0.02, -0.09, 1.72), (0.08, 0.04, 0.08), BRASS, MAT_C_METAL, bevel=0.01)
    box(g, (0.02, 0.10, 1.32), (0.08, 0.04, 0.08), BRASS, MAT_C_METAL, bevel=0.01)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_barricade():
    reset()
    name = 'prop_barricade'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Two horizontal rail beams
    box(g, (0, 0.0, 0.42), (2.25, 0.14, 0.14), TIMBER, MAT_C_LEATHER, bevel=0.015)
    box(g, (0, -0.02, 0.88), (2.20, 0.14, 0.14), WOOD_MID, MAT_C_LEATHER, bevel=0.015)
    # Sharpened diagonal stakes
    for k in range(6):
        px = -0.95 + k * 0.38
        lean_x = 0.08 * (1 if k % 2 == 0 else -1)
        _log_piece(g, (px, 0.24, 0.0), (px + lean_x, -0.34, 1.24 + 0.08 * (k % 3)), 0.09, 0.022, TIMBER_DARK if k % 2 else WOOD_MID)
    # Cross iron bands
    for px in (-0.82, 0.0, 0.82):
        box(g, (px, 0.0, 0.65), (0.08, 0.34, 0.08), IRON, MAT_C_METAL, bevel=0.01)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


# ---- B. Biome-Specific 18 Props (3 per region 0..5) ----

def build_forest_log_wagon():
    reset()
    name = 'prop_forest_log_wagon'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Flatbed logging wagon
    box(g, (0, 0, 0.56), (3.15, 1.50, 0.16), TIMBER, MAT_C_LEATHER, bevel=0.02)
    for px in (-1.2, 1.2):
        for sy in (-0.70, 0.70):
            box(g, (px, sy, 1.05), (0.10, 0.10, 0.90), TIMBER_DARK, MAT_C_LEATHER, bevel=0.012)
    for sy in (-0.84, 0.84):
        add_wagon_wheel(g, (-0.98, sy, 0.52), 0.52, 0.08, detail='field')
        add_wagon_wheel(g, (0.98, sy, 0.52), 0.52, 0.08, detail='field')
    # Stacked timber logs (some rolling off front-right)
    for oy, oz in ((-0.36, 0.86), (0.0, 0.88), (0.36, 0.86), (-0.18, 1.22), (0.20, 1.22), (0.0, 1.52)):
        _log_piece(g, (-1.65, oy, oz), (1.65, oy, oz), 0.21, 0.19, '6f5039', 'd7ad75', n=10)
    # Spilled log lying diagonally on ground
    _log_piece(g, (0.45, -1.28, 0.20), (1.92, -0.78, 0.19), 0.20, 0.18, '624632', 'cfa36a', n=10)
    _log_piece(g, (-1.20, -1.16, 0.18), (0.10, -1.04, 0.18), 0.18, 0.17, '7a593f', 'dfb67e', n=10)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_forest_stone_wall():
    reset()
    name = 'prop_forest_stone_wall'
    ms = creature_mat_specs(name)
    g = Geometry()
    blocks = [
        (-1.15, 0.0, 0.30, (0.95, 0.56, 0.60), '868a78'),
        (-0.22, 0.02, 0.28, (0.90, 0.54, 0.56), '979a86'),
        (0.68, -0.02, 0.24, (0.86, 0.52, 0.48), '7a7e6e'),
        (-1.05, 0.0, 0.80, (0.88, 0.48, 0.44), '919480'),
        (-0.20, 0.0, 0.72, (0.68, 0.46, 0.36), '7e8373'),
        (-1.22, 0.0, 1.22, (0.56, 0.44, 0.42), '8d917e'),
    ]
    for bx, by, bz, dims, col in blocks:
        box(g, (bx, by, bz), dims, col, MAT_C_MATTE, bevel=0.03)
    # Moss caps
    g.oval((-1.18, 0.0, 1.46), (0.34, 0.26, 0.12), '698d4e', 'Root', n=8, steps=4, mat_idx=MAT_C_HAIR, outline=0.35)
    g.oval((-0.18, 0.0, 0.94), (0.36, 0.25, 0.11), '7aa058', 'Root', n=8, steps=4, mat_idx=MAT_C_HAIR, outline=0.35)
    g.oval((1.28, -0.18, 0.18), (0.38, 0.30, 0.22), '858977', 'Root', n=8, steps=4, mat_idx=MAT_C_MATTE, outline=0.65)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_forest_giant_shroom():
    reset()
    name = 'prop_forest_giant_shroom'
    ms = creature_mat_specs(name)
    g = Geometry()
    shrooms = [
        (0.0, 0.0, 1.55, 0.92, 'be5f4b'),
        (0.76, -0.38, 1.05, 0.62, 'c88255'),
        (-0.62, 0.32, 0.85, 0.50, 'a9564b'),
    ]
    for mx, my, h, cap_r, cap_col in shrooms:
        g.rings([
            (mx, my, 0.0, cap_r * 0.28, cap_r * 0.26),
            (mx + 0.05, my - 0.03, h * 0.45, cap_r * 0.20, cap_r * 0.18),
            (mx + 0.02, my, h * 0.82, cap_r * 0.24, cap_r * 0.22),
        ], ['e3c598', 'ebd0a6', 'dec092'], 'Root', n=14, cap_start=True, cap_end=False, mat_idx=MAT_C_MATTE, outline=0.7)
        g.rings([
            (mx + 0.02, my, h * 0.78, cap_r * 0.30, cap_r * 0.28),
            (mx + 0.02, my, h * 0.82, cap_r * 0.95, cap_r * 0.92),
            (mx + 0.02, my, h * 0.96, cap_r * 1.0, cap_r * 0.96),
            (mx + 0.02, my, h * 1.15, cap_r * 0.66, cap_r * 0.64),
            (mx + 0.02, my, h * 1.28, cap_r * 0.16, cap_r * 0.15),
        ], ['edd2a6', 'edd2a6', cap_col, cap_col, lerp_hex(cap_col, 'f2c280', 0.28)], 'Root', n=18,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8, quad_cap=True)
        for k in range(5):
            a = TAU * k / 5.0
            g.oval((mx + 0.02 + cos(a) * cap_r * 0.54, my + sin(a) * cap_r * 0.54, h * 1.08),
                   (cap_r * 0.14, cap_r * 0.13, cap_r * 0.06), 'f6e2be', 'Root', n=8, steps=4, mat_idx=MAT_C_MATTE, outline=0.2)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_desert_caravan_wreck():
    reset()
    name = 'prop_desert_caravan_wreck'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    box(g, (0, 0, 0.58), (3.30, 1.62, 0.16), '9a704c', MAT_C_LEATHER, bevel=0.02)
    for sy in (-0.76, 0.76):
        box(g, (0, sy, 0.96), (3.24, 0.10, 0.62), 'b0865c', MAT_C_LEATHER, bevel=0.015)
    # Curved brass-trimmed ribs of caravan canopy
    for hx in (-1.2, -0.4, 0.4, 1.2):
        pts = [(hx, cos(a) * 0.80, 1.22 + sin(a) * 0.84) for a in [pi * i / 8 for i in range(9)]]
        g.sweep_tube(pts, [0.05] * len(pts), BRASS if hx == 0.4 else TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_METAL if hx == 0.4 else MAT_C_LEATHER, outline=0.6)
    # Sun-bleached red/gold tarp remnant
    _tilted_box(g, (-0.35, 0.18, 1.98), (1.75, 1.20, 0.08), 'c46f50', euler=(0.18, 0.05, 0.06), mat_idx=MAT_C_MATTE, bevel=0.015)
    add_wagon_wheel(g, (-1.02, 0.90, 0.56), 0.56, 0.08, detail='field')
    add_wagon_wheel(g, (-1.02, -0.90, 0.56), 0.56, 0.08, detail='field')
    add_wagon_wheel(g, (1.02, 0.90, 0.48), 0.48, 0.07, detail='field')
    _rotate_submesh(g, sv, (0, 0, 0), (radians(10.0), radians(-5.0), 0.0))
    # Sand drift mound hugging wheel base
    g.oval((0.75, -0.65, 0.12), (1.35, 0.85, 0.30), 'dbb47c', 'Root', n=12, steps=4, mat_idx=MAT_C_MATTE, outline=0.25)
    g.oval((-1.15, 0.72, 0.10), (0.90, 0.65, 0.24), 'd0a66e', 'Root', n=10, steps=4, mat_idx=MAT_C_MATTE, outline=0.25)
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_desert_obelisk():
    reset()
    name = 'prop_desert_obelisk'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.20), (1.42, 1.42, 0.40), 'b88e64', MAT_C_MATTE, bevel=0.03)
    box(g, (0, 0, 0.54), (1.08, 1.08, 0.32), 'cfab7b', MAT_C_MATTE, bevel=0.025)
    # Standing broken shaft
    g.rings([
        (0, 0, 0.68, 0.42, 0.42),
        (0, 0, 1.85, 0.34, 0.34),
        (0.06, -0.04, 2.38, 0.30, 0.30),
    ], ['cfa573', 'e0bc88', 'd8b17e'], 'Root', n=4, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8, quad_cap=True)
    # Glowing aqua rune strip
    box(g, (0.0, -0.34, 1.50), (0.12, 0.06, 0.92), '69cfc4', MAT_C_GLASS, bevel=0.008)
    # Fallen broken pyramidion tip on sand beside base
    sv = len(g.verts)
    g.rings([
        (0, 0, 0.0, 0.30, 0.30),
        (0, 0, 0.65, 0.24, 0.24),
        (0, 0, 1.05, 0.02, 0.02),
    ], ['cfa573', 'e0bc88', 'f0d29c'], 'Root', n=4, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.75, quad_cap=True)
    _rotate_submesh(g, sv, (0, 0, 0), (radians(84.0), radians(12.0), radians(32.0)))
    for i in range(sv, len(g.verts)):
        v = g.verts[i]
        g.verts[i] = (v[0] + 0.95, v[1] - 0.55, v[2] + 0.24)
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_desert_pots():
    reset()
    name = 'prop_desert_pots'
    ms = creature_mat_specs(name)
    g = Geometry()
    pots = [
        (0.0, 0.0, 0.85, 0.36, 'c47952', BRASS),
        (0.56, -0.26, 0.58, 0.27, 'd09662', '9a6042'),
        (-0.50, 0.28, 0.66, 0.29, 'a96c4d', TEAL_CANVAS),
    ]
    for px, py, h, r, body_c, band_c in pots:
        g.rings([
            (px, py, 0.0, r * 0.56, r * 0.56),
            (px, py, h * 0.38, r, r),
            (px, py, h * 0.72, r * 0.76, r * 0.76),
            (px, py, h * 0.86, r * 0.44, r * 0.44),
            (px, py, h, r * 0.58, r * 0.58),
        ], [body_c, body_c, band_c, body_c, band_c], 'Root', n=14,
           cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.7, quad_cap=True)
    # Sand drift around base
    g.oval((0.05, 0.0, 0.04), (1.02, 0.78, 0.12), 'dfb980', 'Root', n=12, steps=3, mat_idx=MAT_C_MATTE, outline=0.2)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_grave_hearse_wreck():
    reset()
    name = 'prop_grave_hearse_wreck'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    box(g, (0, 0, 0.62), (3.20, 1.56, 0.18), '444450', MAT_C_LEATHER, bevel=0.02)
    box(g, (-0.30, 0, 1.38), (2.25, 1.48, 1.38), '4f5160', MAT_C_LEATHER, bevel=0.025)
    # Iron window bars along sides
    for sy in (-0.76, 0.76):
        for bx in (-0.95, -0.55, -0.15, 0.25):
            g.sweep_tube([(bx, sy, 1.05), (bx, sy, 1.85)], [0.028, 0.028], IRON, 'Root', n=6, subdiv=1, mat_idx=MAT_C_METAL, outline=0.45)
    # Ornate curved slate roof + brass corner finials
    box(g, (-0.30, 0, 2.16), (2.42, 1.66, 0.18), '363c48', MAT_C_MATTE, bevel=0.03)
    for sx in (-1.38, 0.78):
        for sy in (-0.74, 0.74):
            _crystal_spire(g, (sx, sy, 2.22), 0.34, 0.08, BRASS, BRASS_HI, n=5)
    # Dim pale lantern on front corner
    add_lantern(g, (0.95, -0.68, 1.72), sc=0.95)
    # Front driver bench
    box(g, (1.18, 0, 0.96), (0.62, 1.38, 0.26), '3d3740', MAT_C_LEATHER, bevel=0.02)
    add_wagon_wheel(g, (-1.02, 0.88, 0.56), 0.56, 0.08, detail='field')
    add_wagon_wheel(g, (-1.02, -0.88, 0.56), 0.56, 0.08, detail='field')
    add_wagon_wheel(g, (0.98, 0.88, 0.48), 0.48, 0.07, detail='field')
    _rotate_submesh(g, sv, (0, 0, 0), (radians(-9.0), radians(6.0), 0.0))
    _tilted_wheel(g, (1.12, -1.22, 0.07), 0.46, 0.07, euler=(radians(85.0), 0.0, -0.4))
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_grave_chapel_ruin():
    reset()
    name = 'prop_grave_chapel_ruin'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Two gothic stone piers
    for sx in (-1.35, 1.35):
        box(g, (sx, 0.0, 0.24), (0.76, 0.78, 0.48), '6c7372', MAT_C_MATTE, bevel=0.025)
        box(g, (sx, 0.0, 1.48), (0.58, 0.62, 2.15), '848a86', MAT_C_MATTE, bevel=0.022)
    # Broken pointed arch stones
    arch_pts = [
        (-1.18, 0.0, 2.55, 0.35), (-0.82, 0.0, 3.12, 0.30), (-0.36, 0.0, 3.55, -0.25),
        (1.18, 0.0, 2.55, -0.35), (0.86, 0.0, 3.06, -0.30),
    ]
    for ax, ay, az, tilt in arch_pts:
        _tilted_box(g, (ax, ay, az), (0.62, 0.56, 0.46), '989e96', euler=(0, tilt, 0), mat_idx=MAT_C_MATTE, bevel=0.022)
    # Rusted iron gate fragments in archway
    for px in (-0.86, -0.60, 0.62, 0.88):
        g.sweep_tube([(px, 0.0, 0.0), (px, 0.0, 1.85)], [0.032, 0.028], IRON, 'Root', n=6, subdiv=1, mat_idx=MAT_C_METAL, outline=0.45)
    box(g, (-0.73, 0.0, 1.15), (0.58, 0.06, 0.06), IRON, MAT_C_METAL, bevel=0.008)
    box(g, (0.75, 0.0, 1.15), (0.58, 0.06, 0.06), IRON, MAT_C_METAL, bevel=0.008)
    # Fallen keystone
    _stone_slab(g, (0.28, -0.52, 0.19), (0.68, 0.52, 0.38), '7a817e', (0.08, 0.12, 0.55))
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_grave_crypt():
    reset()
    name = 'prop_grave_crypt'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.12), (1.76, 2.48, 0.24), '6a706f', MAT_C_MATTE, bevel=0.025)
    box(g, (0, 0, 0.52), (1.28, 2.02, 0.60), '868d88', MAT_C_MATTE, bevel=0.025)
    # Slightly ajar heavy stone lid
    _tilted_box(g, (0.14, -0.06, 0.90), (1.40, 2.14, 0.22), 'a1a69e', euler=(0.0, 0.04, 0.13), mat_idx=MAT_C_MATTE, bevel=0.025)
    # Carved bronze cross motif on top of lid
    _tilted_box(g, (0.14, 0.0, 1.03), (0.16, 1.12, 0.06), BRASS, euler=(0, 0, 0.13), mat_idx=MAT_C_METAL, bevel=0.01)
    _tilted_box(g, (0.14, -0.22, 1.03), (0.66, 0.16, 0.06), BRASS, euler=(0, 0, 0.13), mat_idx=MAT_C_METAL, bevel=0.01)
    # Candle glow on corner
    _crystal_spire(g, (-0.54, -0.92, 0.82), 0.24, 0.06, 'f2e3c2', 'ffd978', n=6)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_swamp_sunken_boat():
    reset()
    name = 'prop_swamp_sunken_boat'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    # Hull ribs built from tapered cross-section rings along Y axis
    hull = [
        (0, -1.75, 0.42, 0.08, 0.10),
        (0, -1.25, 0.24, 0.56, 0.24),
        (0, -0.35, 0.18, 0.78, 0.28),
        (0, 0.55, 0.18, 0.74, 0.28),
        (0, 1.35, 0.26, 0.48, 0.22),
        (0, 1.75, 0.44, 0.08, 0.10),
    ]
    for i in range(len(hull) - 1):
        a, b = hull[i], hull[i + 1]
        for sx in (-1, 1):
            p0 = (sx * a[3], a[1], a[2] + a[4])
            p1 = (sx * b[3], b[1], b[2] + b[4])
            _log_piece(g, p0, p1, 0.065, 0.06, '5d4f3d')
        mid_y = (a[1] + b[1]) * 0.5
        mid_w = (a[3] + b[3])
        mid_z = (a[2] + b[2]) * 0.5 - 0.04
        box(g, (0, mid_y, mid_z), (mid_w * 0.92, abs(b[1] - a[1]) + 0.04, 0.09), '77654d', MAT_C_LEATHER, bevel=0.012)
        for sx in (-1, 1):
            _tilted_box(g, (sx * (mid_w * 0.46), mid_y, mid_z + 0.20), (0.09, abs(b[1] - a[1]) + 0.04, 0.36),
                        '6a5a44' if i % 2 == 0 else '5b4d3a', euler=(0, -sx * 0.22, 0), mat_idx=MAT_C_LEATHER, bevel=0.01)
    # Cross benches & broken oar
    box(g, (0, -0.35, 0.38), (1.36, 0.28, 0.07), '8c7455', MAT_C_LEATHER, bevel=0.01)
    box(g, (0, 0.55, 0.38), (1.28, 0.28, 0.07), '8c7455', MAT_C_LEATHER, bevel=0.01)
    _log_piece(g, (-0.55, -0.85, 0.42), (0.98, 0.65, 0.52), 0.036, 0.03, WOOD_HI)
    _tilted_box(g, (1.06, 0.72, 0.52), (0.42, 0.16, 0.04), WOOD_MID, euler=(0.08, 0.1, 0.75), mat_idx=MAT_C_LEATHER, bevel=0.008)
    _rotate_submesh(g, sv, (0, 0, 0), (radians(9.0), radians(16.0), radians(12.0)))
    # Keep bottom anchored cleanly at ground/waterline
    for i in range(sv, len(g.verts)):
        v = g.verts[i]
        g.verts[i] = (v[0], v[1], max(-0.04, v[2] - 0.12))
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_swamp_jetty():
    reset()
    name = 'prop_swamp_jetty'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Weathered pilings
    for px, py, h in ((-0.88, -1.0, 1.05), (0.88, -1.0, 0.92), (-0.88, 0.1, 0.78), (0.88, 0.1, 1.18), (-0.88, 1.15, 0.95), (0.88, 1.15, 0.68)):
        g.sweep_tube([(px, py, 0.0), (px + 0.03, py - 0.02, h)], [0.11, 0.095], '5e503d', 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.7)
    # Uneven missing planks
    planks = [(-0.98, 0.0), (-0.64, 0.04), (-0.30, -0.05), (0.38, 0.08), (0.72, -0.03), (1.06, 0.02)]
    for py, rot in planks:
        _tilted_box(g, (0.0, py, 0.42), (1.98, 0.27, 0.08), '846f54' if rot >= 0 else '75634a', euler=(0.02, rot, rot * 0.4), mat_idx=MAT_C_LEATHER, bevel=0.012)
    # Coiled rope + small lantern at end post
    hoop(g, (-0.88, -1.0, 0.88), 0.14, 0.035, 0.028, 'c9a66b', 'Root', n=14, mat_idx=MAT_C_MATTE, outline=0.35)
    add_lantern(g, (0.88, 0.1, 1.16), sc=0.82)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_swamp_mangrove():
    reset()
    name = 'prop_swamp_mangrove'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Arching prop roots lifting the crooked trunk
    for k in range(6):
        a = TAU * k / 6.0 + 0.2
        branch(g, [(0, 0, 1.15), (cos(a) * 0.62, sin(a) * 0.58, 0.68), (cos(a) * 1.12, sin(a) * 1.02, 0.0)],
               [0.18, 0.12, 0.07], ['5c4e3e', '4f483b', '45443a'], 'Root', sides=8, mat_idx=MAT_C_LEATHER, outline=0.7)
    branch(g, [(0, 0, 0.95), (0.12, -0.06, 1.95), (-0.10, 0.08, 2.85)],
           [0.34, 0.26, 0.18], ['5e503f', '695843', '705e49'], 'Root', sides=10, mat_idx=MAT_C_LEATHER, outline=0.8)
    # Layered misty green canopy clusters
    canopy = [
        (0.0, 0.0, 3.35, (1.35, 1.25, 0.66), '4b7965'),
        (0.88, -0.45, 2.95, (0.98, 0.90, 0.54), '5f8e75'),
        (-0.82, 0.42, 3.05, (0.94, 0.88, 0.52), '436e5b'),
        (0.18, 0.65, 3.18, (0.86, 0.78, 0.48), '7ea57b'),
    ]
    for cx, cy, cz, dims, col in canopy:
        g.oval((cx, cy, cz), dims, col, 'Root', n=11, steps=5, mat_idx=MAT_C_HAIR, outline=0.6)
    # Hanging moss vines
    for vx, vy, vz in ((-0.75, -0.25, 2.75), (0.65, 0.40, 2.65), (0.15, -0.68, 2.85)):
        branch(g, [(vx, vy, vz), (vx + 0.06, vy, vz - 0.85)], [0.045, 0.02], ['77986e', '8eac7c'], 'Root', sides=6, mat_idx=MAT_C_HAIR, outline=0.3)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_snow_sled_wreck():
    reset()
    name = 'prop_snow_sled_wreck'
    ms = creature_mat_specs(name)
    g = Geometry()
    sv = len(g.verts)
    # Curved wooden runners
    for sy in (-0.48, 0.48):
        pts = [(-1.25, sy, 0.08), (-0.40, sy, 0.08), (0.55, sy, 0.08), (1.05, sy, 0.24), (1.28, sy, 0.56)]
        g.sweep_tube(pts, [0.055, 0.055, 0.055, 0.05, 0.04], TIMBER_DARK, 'Root', n=7, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.65)
        for sx in (-0.95, -0.15, 0.60):
            box(g, (sx, sy, 0.25), (0.08, 0.08, 0.28), TIMBER, MAT_C_LEATHER, bevel=0.01)
    # Slatted sled bed
    for k in range(5):
        box(g, (-0.25 + k * 0.30, 0.0, 0.40), (0.24, 1.08, 0.07), WOOD_MID if k % 2 == 0 else WOOD_HI, MAT_C_LEATHER, bevel=0.01)
    # Tied cargo crate & rolled fur blanket
    _tilted_box(g, (-0.42, 0.04, 0.68), (0.64, 0.62, 0.46), '9a6f4b', euler=(0.06, -0.05, 0.14), mat_idx=MAT_C_LEATHER, bevel=0.015)
    g.sweep_tube([(0.32, -0.36, 0.56), (0.32, 0.38, 0.58)], [0.18, 0.18], '6d8898', 'Root', n=10, subdiv=1, mat_idx=MAT_C_MATTE, outline=0.5)
    _rotate_submesh(g, sv, (0, 0, 0), (radians(12.0), radians(-8.0), 0.15))
    # Heavy snowbank covering corner
    g.oval((0.68, -0.45, 0.16), (0.98, 0.72, 0.34), 'e4eeee', 'Root', n=12, steps=4, mat_idx=MAT_C_MATTE, outline=0.3)
    g.oval((-0.82, 0.42, 0.14), (0.72, 0.56, 0.26), 'd4e4e8', 'Root', n=10, steps=4, mat_idx=MAT_C_MATTE, outline=0.3)
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_snow_cabin_ruin():
    reset()
    name = 'prop_snow_cabin_ruin'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Stacked notched log cabin corner walls
    for row in range(6):
        z = 0.16 + row * 0.28
        if row < 5:
            _log_piece(g, (-1.65, 1.05, z), (1.35 - row * 0.22, 1.05, z), 0.15, 0.14, '6b523e' if row % 2 else '7c6049', 'cfa672', n=9)
        if row < 4 or row == 4:
            _log_piece(g, (-1.40, -1.20 + row * 0.18, z), (-1.40, 1.28, z), 0.15, 0.14, '624b39' if row % 2 else '745944', 'cfa672', n=9)
    # Stone chimney remnant on left back
    box(g, (-1.15, 1.05, 1.32), (0.68, 0.64, 2.64), '859296', MAT_C_MATTE, bevel=0.028)
    box(g, (-1.15, 1.05, 2.66), (0.82, 0.78, 0.20), 'e5efef', MAT_C_MATTE, bevel=0.03)
    # Snow caps on top logs
    g.oval((-0.60, 1.05, 1.54), (1.15, 0.28, 0.16), 'e8f0f0', 'Root', n=10, steps=4, mat_idx=MAT_C_MATTE, outline=0.35)
    g.oval((-1.40, 0.35, 1.52), (0.28, 1.02, 0.16), 'dce8ec', 'Root', n=10, steps=4, mat_idx=MAT_C_MATTE, outline=0.35)
    # Snow drift inside ruin
    g.oval((-0.35, 0.15, 0.14), (1.35, 0.95, 0.30), 'e0ecef', 'Root', n=12, steps=4, mat_idx=MAT_C_MATTE, outline=0.25)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_snow_ice_arch():
    reset()
    name = 'prop_snow_ice_arch'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Two sweeping frost rock & glacier ice legs arching overhead
    for sx in (-1, 1):
        branch(g, [(sx * 1.48, 0.0, 0.0), (sx * 1.24, 0.0, 1.15), (sx * 0.72, 0.0, 2.15), (sx * 0.10, 0.0, 2.52)],
               [0.54, 0.44, 0.36, 0.28], ['769fb0', '88b8cc', 'a4d2e0', 'c4e6ee'], 'Root', sides=8, mat_idx=MAT_C_GLASS, outline=0.65)
        _crystal_spire(g, (sx * 1.32, -0.34, 0.0), 1.35, 0.34, '8ec4d8', 'daf4f8', n=6, lean=(sx * 0.16, -0.10))
    # Hanging icicles beneath arch crown
    for ix, h in ((-0.46, 0.62), (0.0, 0.84), (0.44, 0.56)):
        g.rings([
            (ix, 0.0, 2.40, 0.12, 0.11),
            (ix, 0.0, 2.40 - h, 0.015, 0.015),
        ], ['b4e0ec', 'e8f8fc'], 'Root', n=6, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.35, quad_cap=True)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_volcano_minecart():
    reset()
    name = 'prop_volcano_minecart'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Short iron rail segment beneath (lifted warm stone-steel contrast against volcanic ash)
    for ry in (-0.44, 0.44):
        box(g, (0, ry, 0.10), (2.65, 0.08, 0.09), 'a49a92', MAT_C_METAL, bevel=0.01)
    for sx in (-1.0, -0.35, 0.30, 0.95):
        box(g, (sx, 0, 0.04), (0.14, 1.24, 0.08), '8e847e', MAT_C_LEATHER, bevel=0.01)
    # Derailed copper-steel minecart body tipped onto side with brass rim accents
    sv = len(g.verts)
    box(g, (0, 0, 0.44), (1.38, 0.98, 0.62), '7d7674', MAT_C_METAL, bevel=0.025)
    box(g, (0, 0, 0.78), (1.50, 1.10, 0.10), 'd8a85a', MAT_C_METAL, bevel=0.018)
    for rx in (-0.66, 0.0, 0.66):
        for ry in (-0.50, 0.50):
            box(g, (rx, ry, 0.64), (0.10, 0.06, 0.10), 'd8a85a', MAT_C_METAL, bevel=0.008)
    # Glowing ember ore mound inside tipped minecart body
    _crystal_spire(g, (-0.18, -0.10, 0.74), 0.34, 0.18, 'e8964c', 'ffe17a', n=5, lean=(0.12, -0.08))
    _crystal_spire(g, (0.26, 0.08, 0.74), 0.28, 0.15, 'e86b3a', 'ffd96e', n=5, lean=(-0.08, 0.10))
    for sx in (-0.48, 0.48):
        for sy in (-0.54, 0.54):
            add_wagon_wheel(g, (sx, sy, 0.22), 0.22, 0.06, detail='field')
    _rotate_submesh(g, sv, (0, 0, 0), (radians(52.0), radians(8.0), radians(-14.0)))
    for i in range(sv, len(g.verts)):
        v = g.verts[i]
        g.verts[i] = (v[0] + 0.12, v[1] - 0.18, v[2] + 0.28)
    # Spilled dark basalt ore + glowing ember chunks
    for rx, ry, r, hot in ((0.42, -0.92, 0.20, False), (0.04, -1.08, 0.16, True), (-0.36, -0.88, 0.22, False), (0.72, -0.70, 0.14, True)):
        if hot:
            _crystal_spire(g, (rx, ry, 0.0), r * 1.45, r * 0.9, 'e8964c', 'ffe17a', n=5)
        else:
            g.oval((rx, ry, r * 0.55), (r * 1.2, r, r * 0.78), '6c605e', 'Root', n=8, steps=4, mat_idx=MAT_C_MATTE, outline=0.6)
    min_z = min(v[2] for v in g.verts)
    if min_z < 0.0:
        g.verts = [(v[0], v[1], v[2] - min_z) for v in g.verts]
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


def build_volcano_forge_ruin():
    reset()
    name = 'prop_volcano_forge_ruin'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Heavy basalt hearth base
    box(g, (0, 0, 0.45), (2.25, 1.80, 0.90), '594a48', MAT_C_MATTE, bevel=0.03)
    # Glowing coal bed recess
    box(g, (0, -0.68, 0.92), (1.12, 0.56, 0.18), 'e86b3a', MAT_C_GLASS, bevel=0.015)
    # Broken tapering stone chimney wall on back
    g.rings([
        (0, 0.36, 0.88, 0.92, 0.66),
        (0, 0.38, 1.85, 0.72, 0.52),
        (-0.10, 0.40, 2.75, 0.56, 0.42),
    ], ['6a5854', '584947', '4c403f'], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8, quad_cap=True)
    # Cracked iron furnace grate bars
    for bx in (-0.36, -0.12, 0.12, 0.36):
        g.sweep_tube([(bx, -0.92, 0.90), (bx, -0.84, 1.62)], [0.038, 0.034], IRON, 'Root', n=6, subdiv=1, mat_idx=MAT_C_METAL, outline=0.45)
    box(g, (0, -0.88, 1.65), (1.08, 0.12, 0.12), IRON_HI, MAT_C_METAL, bevel=0.012)
    # Rubble & toppled anvil beside hearth
    _stone_slab(g, (1.42, -0.25, 0.20), (0.64, 0.52, 0.40), '4f4240', (0.12, -0.1, 0.4))
    _tilted_box(g, (-1.38, -0.35, 0.30), (0.72, 0.36, 0.42), IRON, euler=(0.25, 0.18, -0.5), mat_idx=MAT_C_METAL, bevel=0.02)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


def build_volcano_lava_rock():
    reset()
    name = 'prop_volcano_lava_rock'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Dark jagged basalt boulders split by glowing magma fissures
    g.oval((-0.26, 0.10, 0.52), (0.76, 0.66, 0.62), '4e4142', 'Root', n=9, steps=5, mat_idx=MAT_C_MATTE, outline=0.8)
    g.oval((0.56, -0.14, 0.40), (0.58, 0.52, 0.50), '5d4d4c', 'Root', n=9, steps=5, mat_idx=MAT_C_MATTE, outline=0.75)
    # Glowing lava fissure core emerging between rocks
    _crystal_spire(g, (0.18, 0.0, 0.05), 0.72, 0.30, 'e0582c', 'ffd664', n=6, lean=(0.06, -0.04))
    _crystal_spire(g, (-0.12, -0.36, 0.05), 0.48, 0.22, 'eb6c34', 'ffea8c', n=5)
    _crystal_spire(g, (0.28, 0.34, 0.04), 0.42, 0.18, 'd64e2a', 'ffca5c', n=5)
    save_field(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=8)


# ---- C. Waypoint Obelisk (1 Prop) ----

def build_waypoint():
    reset()
    name = 'field_waypoint'
    ms = creature_mat_specs(name)
    g = Geometry()
    # Octagonal stepped stone platform
    g.rings([
        (0, 0, 0.0, 0.88, 0.88),
        (0, 0, 0.16, 0.82, 0.82),
    ], [STONE_DARK, STONE], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.75, quad_cap=True)
    g.rings([
        (0, 0, 0.16, 0.56, 0.56),
        (0, 0, 0.34, 0.50, 0.50),
    ], [STONE, STONE_HI], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.7, quad_cap=True)
    # Carved teal stone pillar
    g.rings([
        (0, 0, 0.34, 0.34, 0.34),
        (0, 0, 1.38, 0.26, 0.26),
        (0, 0, 1.50, 0.36, 0.36),
        (0, 0, 1.62, 0.28, 0.28),
    ], ['5b7a78', '6d908d', CREAM, STONE_HI], 'Root', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8, quad_cap=True)
    # Twin brass orbital hoops framing crystal
    hoop(g, (0, 0, 1.98), 0.36, 0.045, 0.032, BRASS, 'Root', n=24, mat_idx=MAT_C_METAL, outline=0.6)
    _tilted_box(g, (0, 0, 1.98), (0.14, 0.14, 0.14), BRASS_HI, euler=(0.78, 0.78, 0.0), mat_idx=MAT_C_METAL, bevel=0.01)
    # Glowing waypoint cyan crystal spire
    _crystal_spire(g, (0, 0, 1.62), 0.86, 0.20, '4fcab4', 'd2fff4', n=6)
    save_field(name, build_static_obj(g, name, ms), ms, size=1024, ao_samples=10)


BUILDERS = [
    ('prop_wrecked_wagon', build_wrecked_wagon),
    ('prop_broken_cart', build_broken_cart),
    ('prop_ruined_house_wall', build_ruined_house_wall),
    ('prop_ruined_roof_frame', build_ruined_roof_frame),
    ('prop_boulder_tall', build_boulder_tall),
    ('prop_boulder_moss', build_boulder_moss),
    ('prop_dead_tree', build_dead_tree),
    ('prop_tree_stump', build_tree_stump),
    ('prop_camp_tent', build_camp_tent),
    ('prop_campfire', build_campfire),
    ('prop_wooden_signpost', build_wooden_signpost),
    ('prop_barricade', build_barricade),
    ('prop_forest_log_wagon', build_forest_log_wagon),
    ('prop_forest_stone_wall', build_forest_stone_wall),
    ('prop_forest_giant_shroom', build_forest_giant_shroom),
    ('prop_desert_caravan_wreck', build_desert_caravan_wreck),
    ('prop_desert_obelisk', build_desert_obelisk),
    ('prop_desert_pots', build_desert_pots),
    ('prop_grave_hearse_wreck', build_grave_hearse_wreck),
    ('prop_grave_chapel_ruin', build_grave_chapel_ruin),
    ('prop_grave_crypt', build_grave_crypt),
    ('prop_swamp_sunken_boat', build_swamp_sunken_boat),
    ('prop_swamp_jetty', build_swamp_jetty),
    ('prop_swamp_mangrove', build_swamp_mangrove),
    ('prop_snow_sled_wreck', build_snow_sled_wreck),
    ('prop_snow_cabin_ruin', build_snow_cabin_ruin),
    ('prop_snow_ice_arch', build_snow_ice_arch),
    ('prop_volcano_minecart', build_volcano_minecart),
    ('prop_volcano_forge_ruin', build_volcano_forge_ruin),
    ('prop_volcano_lava_rock', build_volcano_lava_rock),
    ('field_waypoint', build_waypoint),
]


if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    targets = set(args)
    built = 0
    for name, fn in BUILDERS:
        if targets and name not in targets:
            continue
        print(f'[v060] Building {name}...', flush=True)
        fn()
        built += 1
    print(f'[v060] Done. Built {built} prop GLBs.', flush=True)
