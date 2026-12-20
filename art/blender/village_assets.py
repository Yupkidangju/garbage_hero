"""Wheel Village architecture, guild carriage, pack donkey, market stalls, trees & hero props (Cycles AO/ORM)."""
import sys
from pathlib import Path
from math import cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector, Euler

from model_tools import (
    Geometry, reset, armature, action,
    lerp_hex, smoothstep, normalize_weights,
    finalize_stylized_mesh, creature_mat_specs, placeholder_mats,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    HERE, MODEL_DIR,
)
from forest_bosses import hoop, leaf, branch, spindle

VILLAGE_BLEND_DIR = HERE / 'village'
VILLAGE_GLB_DIR = MODEL_DIR / 'village'
VILLAGE_BLEND_DIR.mkdir(parents=True, exist_ok=True)
VILLAGE_GLB_DIR.mkdir(parents=True, exist_ok=True)

# Harmonized Village Palette (matching village.gd & props.gd warm sunlit palette)
TIMBER = '6d4537'
TIMBER_DARK = '4d2f24'
WOOD_MID = '9a6443'
WOOD_HI = 'c89660'
STONE = '9e9884'
STONE_HI = 'c8bc9e'
STONE_DARK = '726d5f'
IRON = '394a54'
IRON_HI = '60727c'
BRASS = 'efb55a'
BRASS_HI = 'ffe08e'
CREAM = 'f8e4b6'
CREAM_SH = 'd6be8c'
TEAL_CANVAS = '46958d'
TEAL_DARK = '2b6b66'
TEAL_HI = '69b7ad'
GLASS_WARM = 'ffe18e'
GLASS_WINDOW = '9ec7c4'
GLASS_WINDOW_HI = 'd4eae0'
SHUTTER = '5b857a'
LEAVES_DARK = '4e6e3e'
LEAVES_MID = '6d8e4a'
LEAVES_HI = '98b259'
LEAVES_SUN = 'b8ca68'


def build_static_obj(g, name, mat_specs):
    """Build a static (unrigged) Blender mesh object with front=-Y, up=+Z (-> Godot front=+Z, up=+Y)."""
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(g.verts, [], g.faces)
    for i in g.smooth_faces:
        if i < len(mesh.polygons):
            mesh.polygons[i].use_smooth = True
    for i, m_idx in enumerate(g.face_mats):
        if i < len(mesh.polygons):
            mesh.polygons[i].material_index = m_idx
    mesh.update()

    import bmesh
    import numpy as np
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    layer = mesh.color_attributes.new(name='Paint', type='FLOAT_COLOR', domain='POINT')
    layer.data.foreach_set('color', np.asarray(g.paint, dtype=np.float32).ravel())
    mesh.uv_layers.new(name='GrainUV')

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    for m in placeholder_mats(mat_specs):
        obj.data.materials.append(m)
    return obj


def save_static(name, obj, mat_specs, size=1024, ao_samples=16):
    finalize_stylized_mesh(obj, mat_specs, size=size, ao_samples=ao_samples, name_prefix=name)
    bpy.ops.wm.save_as_mainfile(filepath=str(VILLAGE_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(VILLAGE_GLB_DIR / (name + '.glb')),
        export_format='GLB',
        export_animations=False,
        export_all_vertex_colors=True,
        export_vertex_color='ACTIVE',
        export_cameras=False,
        export_lights=False,
    )


def box(g, center, size, rgb, mat_idx=MAT_C_MATTE, bevel=0.015, bone='Root', outline=0.8):
    """Beveled crisp architectural timber/stone block centered at `center`."""
    cx, cy, cz = center
    sx, sy, sz = size
    hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
    bv = min(bevel, hx * 0.35, hy * 0.35, hz * 0.35)
    pts = [
        (cx - hx, cy - hy, cz),
        (cx + hx, cy - hy, cz),
        (cx + hx, cy + hy, cz),
        (cx - hx, cy + hy, cz),
    ]
    g.beveled_plate(pts, (0, 0, 1), half_thick=hz, bevel_inset=bv, bevel_depth=bv,
                    rgb=rgb, bone=bone, mat_idx=mat_idx, outline=outline)


def add_wagon_wheel(g, center, radius, thickness=0.075, axis='Y', bone='Root', detail='high'):
    """High-craft beveled wood-and-iron spoked wheel (axis='Y' faces front/back -Y/+Y; 'X' faces left/right)."""
    cx, cy, cz = center
    if detail == 'field':
        hoop_n, hub_n, cap_n, cap_steps, spoke_n = 16, 10, 8, 3, 6
    else:
        hoop_n, hub_n, cap_n, cap_steps, spoke_n = 32, 16, 14, 6, 10
    # Build wheel around Y axis by default (hoop is natively around Y!), matching carriage side wheels!
    hoop(g, (cx, cy, cz), radius * 0.96, radius * 0.14, thickness * 0.85, WOOD_MID, bone,
         n=hoop_n, mat_idx=MAT_C_LEATHER, outline=0.85)
    hoop(g, (cx, cy, cz), radius, radius * 0.06, thickness * 0.95, IRON, bone,
         n=hoop_n, mat_idx=MAT_C_METAL, outline=0.9)
    # Hub barrel + brass end caps
    g.sweep_tube([(cx, cy - thickness * 1.25, cz), (cx, cy + thickness * 1.25, cz)],
                 [radius * 0.21, radius * 0.21], IRON, bone, n=hub_n, subdiv=1,
                 mat_idx=MAT_C_METAL, outline=0.65, up_hint=(1, 0, 0))
    for sgn in (-1, 1):
        g.oval((cx, cy + sgn * thickness * 1.32, cz), (radius * 0.15, thickness * 0.45, radius * 0.15),
               BRASS, bone, n=cap_n, steps=cap_steps, mat_idx=MAT_C_METAL, outline=0.45)
    # 8 turned tapered spokes
    for i in range(8):
        a = TAU * i / 8.0
        u, v = cos(a), sin(a)
        g.sweep_tube(
            [(cx + u * radius * 0.14, cy, cz + v * radius * 0.14),
             (cx + u * radius * 0.86, cy, cz + v * radius * 0.86)],
            [radius * 0.085, radius * 0.058], [WOOD_MID, WOOD_HI], bone,
            n=spoke_n, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.55, up_hint=(0, 1, 0),
        )


def add_lantern(g, pos, sc=1.0, bone='Root'):
    """Hexagonal forged iron lantern with warm glowing amber glass core."""
    x, y, z = pos
    g.rings([
        (x, y, z,            .14 * sc, .14 * sc),
        (x, y, z + .09 * sc, .10 * sc, .10 * sc),
    ], IRON, bone, n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.7, quad_cap=True)
    # Glowing amber glass chamber
    g.rings([
        (x, y, z + .09 * sc, .095 * sc, .095 * sc),
        (x, y, z + .38 * sc, .145 * sc, .145 * sc),
    ], [GLASS_WARM, 'fff3bd'], bone, n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.35, quad_cap=True)
    # Conical iron cap + hanging ring
    g.rings([
        (x, y, z + .37 * sc, .20 * sc, .20 * sc),
        (x, y, z + .45 * sc, .14 * sc, .14 * sc),
        (x, y, z + .54 * sc, .035 * sc, .035 * sc),
    ], [IRON, IRON_HI, BRASS], bone, n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.75, quad_cap=True)
    for i in range(4):
        a = TAU * i / 4.0 + 0.35
        g.sweep_tube([
            (x + cos(a) * .105 * sc, y + sin(a) * .105 * sc, z + .08 * sc),
            (x + cos(a) * .155 * sc, y + sin(a) * .155 * sc, z + .39 * sc),
        ], [.013 * sc, .013 * sc], IRON, bone, n=6, subdiv=1, mat_idx=MAT_C_METAL, outline=0.3)


def add_window(g, center, w=0.68, h=0.82, bone='Root'):
    """Recessed sunlit window with mullions, shutters & blooming flower planter box (front faces -Y)."""
    x, y, z = center
    # Outer wood frame
    box(g, (x, y, z), (w + .18, .12, h + .18), TIMBER, MAT_C_LEATHER, bevel=0.015, bone=bone)
    # Warm glowing paned glass recessed inside frame
    box(g, (x, y - .04, z), (w - .02, .05, h - .02), GLASS_WINDOW, MAT_C_GLASS, bevel=0.005, bone=bone, outline=0.2)
    box(g, (x - w * .20, y - .065, z + h * .16), (w * .34, .025, h * .38), GLASS_WINDOW_HI, MAT_C_GLASS, bevel=0.004, bone=bone, outline=0.0)
    box(g, (x + w * .20, y - .065, z + h * .16), (w * .34, .025, h * .38), GLASS_WARM, MAT_C_GLASS, bevel=0.004, bone=bone, outline=0.0)
    # Cross mullions
    box(g, (x, y - .08, z), (.06, .06, h + .04), WOOD_MID, MAT_C_LEATHER, bevel=0.008, bone=bone, outline=0.35)
    box(g, (x, y - .08, z), (w + .04, .06, .06), WOOD_MID, MAT_C_LEATHER, bevel=0.008, bone=bone, outline=0.35)
    # Window sill
    box(g, (x, y - .11, z - h * .55), (w + .28, .24, .11), WOOD_HI, MAT_C_LEATHER, bevel=0.015, bone=bone)
    # Left & right louvered shutters
    for sx in (-1, 1):
        box(g, (x + sx * (w * .5 + .16), y - .04, z), (.20, .06, h * .94), SHUTTER, MAT_C_MATTE, bevel=0.012, bone=bone)
        for j in range(3):
            box(g, (x + sx * (w * .5 + .16), y - .075, z + h * (-.28 + j * .28)),
                (.15, .025, .042), '88ab95', MAT_C_MATTE, bevel=0.005, bone=bone, outline=0.2)
    # Terracotta planter box with lush foliage & pastel flowers
    pz = z - h * .55 - .12
    box(g, (x, y - .18, pz), (w + .16, .24, .18), '9e5f44', MAT_C_MATTE, bevel=0.015, bone=bone)
    box(g, (x, y - .18, pz + .08), (w + .20, .27, .055), 'be8256', MAT_C_MATTE, bevel=0.010, bone=bone)
    f_cols = ['f5c678', 'e89b7e', 'f8dea6', 'ee9e96']
    for j in range(5):
        fx = x + (j - 2) * (w * 0.21)
        g.oval((fx, y - .19, pz + .14), (.095, .090, .078), LEAVES_MID, bone, n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.35)
        g.oval((fx + .01, y - .21, pz + .21), (.048, .045, .040), f_cols[j % 4], bone, n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.2)


def add_tiled_roof(g, origin, w, d, rise, tile_palette, bone='Root'):
    """Curved overlapping layered roof tiles with heavy ridge beam & decorative bargeboards."""
    ox, oy, oz = origin
    rows = 5
    cols = max(6, int(round(w / 0.52)))
    step_y = (d * 0.5) / rows
    step_x = w / cols

    # Sloped dark under-roof deck (prevents any light leaks between tiles!)
    for sgn in (-1, 1):
        r_grid = []
        for ir in range(4):
            t = ir / 3.0
            yy = oy + sgn * (d * 0.52) * t
            zz = oz + rise * (1.0 - t) - 0.04
            row = [(ox - w * 0.51 + w * 1.02 * (ic / 3.0), yy, zz) for ic in range(4)]
            r_grid.append(row if sgn < 0 else list(reversed(row)))
        g.cloth_sheet(r_grid, 0.08, TIMBER_DARK, TIMBER_DARK, bone, mat_idx=MAT_C_LEATHER, outline=0.6)

    # Layered overlapping ceramic roof tiles (beveled shingles!)
    for sgn in (-1, 1):
        for r in range(rows):
            t0 = r / rows
            t1 = (r + 1.12) / rows
            y0 = oy + sgn * (d * 0.5) * t0
            y1 = oy + sgn * (d * 0.5) * t1
            z0 = oz + rise * (1.0 - t0) + 0.04 + (rows - r) * 0.012
            z1 = oz + rise * (1.0 - t1) + 0.01 + (rows - r) * 0.012
            n_norm = Vector((0, sgn * rise, d * 0.5)).normalized()
            stagger = 0.5 * step_x if r % 2 == 1 else 0.0
            n_cols = cols + (1 if stagger > 0 else 0)
            for c in range(n_cols):
                x0 = max(ox - w * 0.5, ox - w * 0.5 + c * step_x - stagger)
                x1 = min(ox + w * 0.5, ox - w * 0.5 + (c + 1) * step_x - stagger - 0.014)
                if x1 - x0 < 0.08:
                    continue
                tone = tile_palette[(r * 3 + c * 5) % len(tile_palette)]
                pts = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z1), (x0, y1, z1)]
                if sgn < 0:
                    pts.reverse()
                g.beveled_plate(pts, n_norm, half_thick=0.036, bevel_inset=0.018, bevel_depth=0.014,
                                rgb=tone, bone=bone, mat_idx=MAT_C_MATTE, outline=0.6)
        # Heavy fascia trim board along eaves
        box(g, (ox, oy + sgn * d * 0.52, oz - 0.05), (w + 0.16, 0.15, 0.16), TIMBER, MAT_C_LEATHER, bevel=0.02, bone=bone)

    # Rounded ceramic ridge cap beam & decorative gable fascia rafters
    g.sweep_tube([(ox - w * 0.54, oy, oz + rise + 0.11), (ox + w * 0.54, oy, oz + rise + 0.11)],
                 [0.13, 0.13], tile_palette[1], bone, n=12, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.85, up_hint=(0, 0, 1))
    for sx in (-1, 1):
        peak = (ox + sx * w * 0.50, oy, oz + rise + 0.05)
        for sy in (-1, 1):
            g.sweep_tube([peak, (ox + sx * w * 0.50, oy + sy * d * 0.53, oz - 0.02)],
                         [0.095, 0.088], WOOD_MID, bone, n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.75)


def build_house(name, wall_col, roof_palette, kind=0):
    """Build normalized half-timbered village cottage (w=4.0, d=3.4, h=3.0, front=-Y)."""
    reset()
    mat_specs = creature_mat_specs(name)
    g = Geometry()
    w, d, h = 4.0, 3.4, 3.0

    # 1. Beveled stone plinth foundation & main cream plaster body
    box(g, (0, 0, 0.25), (w + 0.18, d + 0.18, 0.50), STONE, MAT_C_MATTE, bevel=0.04)
    # Stone corner blocks along plinth
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(g, (sx * (w * 0.5 + 0.06), sy * (d * 0.5 + 0.06), 0.26), (0.38, 0.38, 0.52), STONE_HI, MAT_C_MATTE, bevel=0.03)
    box(g, (0, 0, h * 0.53), (w, d, h - 0.22), wall_col, MAT_C_MATTE, bevel=0.03)

    # 2. Sculpted Half-Timber Frame Posts, Horizontal Beams & Diagonal Braces
    for xx in (-w * 0.49, 0.0, w * 0.49):
        for sy in (-1, 1):
            box(g, (xx, sy * (d * 0.5 + 0.02), h * 0.52), (0.16, 0.16, h), TIMBER, MAT_C_LEATHER, bevel=0.018)
    for zz in (0.50, h * 0.62, h - 0.04):
        box(g, (0, 0, zz), (w + 0.16, d + 0.16, 0.15), WOOD_MID, MAT_C_LEATHER, bevel=0.016)
    # Diagonal timber braces on side walls
    for sx in (-1, 1):
        for sy in (-1, 1):
            g.sweep_tube([
                (sx * (w * 0.5 + 0.02), sy * (d * 0.45), 0.56),
                (sx * (w * 0.5 + 0.02), sy * (d * 0.08), h * 0.60),
            ], [0.065, 0.065], TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)

    # 3. Gable end triangular plaster walls + roof timber trusses + layered tiled roof
    ridge = h + 1.38
    for sx in (-1, 1):
        gx = sx * (w * 0.5 - 0.02)
        g.beveled_plate([
            (gx, -d * 0.5, h - 0.02), (gx, d * 0.5, h - 0.02), (gx, 0, ridge),
        ], (sx, 0, 0), half_thick=0.06, bevel_inset=0.02, bevel_depth=0.015,
            rgb=wall_col, bone='Root', mat_idx=MAT_C_MATTE, outline=0.7)
        for sy in (-1, 1):
            g.sweep_tube([(sx * (w * 0.5 + 0.03), sy * d * 0.5, h), (sx * (w * 0.5 + 0.03), 0, ridge)],
                         [0.085, 0.085], TIMBER, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.7)
    add_tiled_roof(g, (0, 0, h + 0.03), w + 0.72, d + 0.84, 1.40, roof_palette)

    # 4. Recessed Arched Front Oak Door, Stone Steps & Brass Hardware (front = -Y)
    doorx = w * 0.14
    box(g, (doorx, -d * 0.51 - 0.02, 1.05), (0.94, 0.16, 1.68), TIMBER, MAT_C_LEATHER, bevel=0.02)
    box(g, (doorx, -d * 0.51 - 0.09, 1.02), (0.74, 0.10, 1.50), '9c6847', MAT_C_LEATHER, bevel=0.015)
    box(g, (doorx, -d * 0.51 - 0.14, 1.48), (0.42, 0.04, 0.36), GLASS_WINDOW, MAT_C_GLASS, bevel=0.008, outline=0.25)
    # Iron strap hinges & gleaming brass doorknob
    for hz in (0.62, 1.38):
        box(g, (doorx - 0.24, -d * 0.51 - 0.15, hz), (0.24, 0.03, 0.06), IRON, MAT_C_METAL, bevel=0.006, outline=0.3)
    g.oval((doorx + 0.25, -d * 0.51 - 0.17, 0.90), (0.055, 0.055, 0.055), BRASS, 'Root',
           n=12, steps=6, mat_idx=MAT_C_METAL, outline=0.4)
    # Beveled stone front stoop & step
    box(g, (doorx, -d * 0.54 - 0.20, 0.14), (1.20, 0.72, 0.28), STONE_HI, MAT_C_MATTE, bevel=0.03)
    box(g, (doorx, -d * 0.54 - 0.62, 0.055), (1.38, 0.38, 0.11), STONE, MAT_C_MATTE, bevel=0.02)

    # 5. Front & Side Windows with Planter Boxes
    for wx in (-w * 0.30, w * 0.35):
        add_window(g, (wx, -d * 0.51 - 0.03, h * 0.62), w=0.64, h=0.80)

    # 6. Sculpted Brick Chimney with Stepped Stone Cap
    ch_x, ch_y, ch_z = -w * 0.28, d * 0.22, h + 0.85
    box(g, (ch_x, ch_y, ch_z), (0.58, 0.58, 1.98), 'a67f64', MAT_C_MATTE, bevel=0.025)
    box(g, (ch_x, ch_y, ch_z + 0.96), (0.76, 0.76, 0.22), STONE_DARK, MAT_C_MATTE, bevel=0.03)
    for j in range(4):
        box(g, (ch_x + (j % 2) * 0.16 - 0.07, ch_y - 0.30, ch_z + 0.44 + j * 0.14),
            (0.22, 0.035, 0.075), 'd2a482', MAT_C_MATTE, bevel=0.008, outline=0.25)

    # 7. Variant Features: Center Bell-Dormer + Front Awning (kind==1) OR Mounted Wagon Wheel (kind==2)
    if kind == 1:
        box(g, (0.36, 0.0, h + 1.48), (1.38, 1.24, 1.24), 'eed09c', MAT_C_MATTE, bevel=0.025)
        add_window(g, (0.36, -0.64, h + 1.58), w=0.58, h=0.52)
        add_tiled_roof(g, (0.36, 0.0, h + 2.02), 1.88, 1.72, 0.66, roof_palette)
        # Front entrance canopy with curved wood brackets & festive gold bunting
        for sx in (-0.58, 0.58):
            g.sweep_tube([(doorx + sx * 0.90, -d * 0.50, 1.82), (doorx + sx, -d * 0.50 - 0.68, 2.04)],
                         [0.048, 0.056], WOOD_MID, 'Root', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)
        box(g, (doorx, -d * 0.50 - 0.32, 2.12), (1.66, 0.88, 0.15), roof_palette[1], MAT_C_MATTE, bevel=0.02)
        for k in range(5):
            px = doorx - 0.62 + k * 0.31
            g.beveled_plate([(px, -d * 0.50 - 0.74, 2.03), (px + 0.28, -d * 0.50 - 0.74, 2.03),
                             (px + 0.14, -d * 0.50 - 0.74, 1.84)], (0, -1, 0),
                            half_thick=0.015, bevel_inset=0.005, bevel_depth=0.005,
                            rgb=BRASS, bone='Root', mat_idx=MAT_C_MATTE, outline=0.4)
    elif kind == 2:
        add_wagon_wheel(g, (-w * 0.28, -d * 0.55 - 0.10, 1.04), 0.70, thickness=0.07)

    obj = build_static_obj(g, name, mat_specs)
    save_static(name, obj, mat_specs, size=1024, ao_samples=14)


def build_carriage():
    """Hero Centerpiece: Wheel Guild Covered Wagon (front badge on -Y -> Godot +Z, shafts toward +X)."""
    reset()
    name = 'village_carriage'
    mat_specs = creature_mat_specs(name)
    g = Geometry()

    # 1. Heavy Oak Wagon Bed, Beveled Plank Rails & Forged Iron Corner Brackets
    box(g, (0, 0, 0.96), (3.06, 1.54, 0.36), '825537', MAT_C_LEATHER, bevel=0.025)
    box(g, (0, 0, 1.25), (2.98, 1.48, 0.58), 'b07a47', MAT_C_LEATHER, bevel=0.025)
    for sy in (-1, 1):
        for hz in (1.03, 1.26, 1.50):
            box(g, (0, sy * 0.79, hz), (3.10, 0.11, 0.08), WOOD_HI, MAT_C_LEATHER, bevel=0.015)
        for xx in (-1.31, -0.68, 0.62, 1.31):
            box(g, (xx, sy * 0.80, 1.27), (0.11, 0.13, 0.56), IRON, MAT_C_METAL, bevel=0.014)
        # 4 High-Craft Beveled Wood-and-Iron Spoked Wheels!
        for xx in (-1.03, 0.98):
            add_wagon_wheel(g, (xx, sy * 0.95, 0.60), 0.60, thickness=0.072)

    # 2. Ribbed Curved Teal Canvas Canopy (Cloth tension sag between arched hoops!)
    can_grid = []
    n_arc = 19
    n_len = 15
    pal = ['408f88', '53a297', '4b9c91', '458d88', '4e9d92', '56a599', '3c8783']
    for ix in range(n_len):
        u = ix / (n_len - 1)
        xx = -1.60 + 3.20 * u
        # Gentle cloth sag between the 4 structural ribs at u = 0, 0.22, 0.78, 1.0
        rib_dist = min(abs(u - 0.0), abs(u - 0.21), abs(u - 0.79), abs(u - 1.0))
        sag = 0.032 * sin(min(1.0, rib_dist / 0.14) * pi * 0.5)
        row = []
        for ia in range(n_arc):
            ang = pi * ia / (n_arc - 1)
            yy = -cos(ang) * (0.95 - sag * 0.5)
            zz = 1.66 + sin(ang) * (1.06 - sag)
            row.append((xx, yy, zz))
        can_grid.append(row)

    g.cloth_sheet(
        can_grid, 0.045,
        lambda r, c, rv, cu: pal[int(rv * 6.99) % len(pal)],
        TEAL_DARK, 'Root', mat_idx=MAT_C_MATTE, outline=0.9,
    )

    # 4 Arched cream structural hoop ribs over canvas + recessed dark arched ends
    for xx in (-1.58, -0.95, 0.88, 1.58):
        pts = [(xx, -cos(pi * i / 16.0) * 0.98, 1.66 + sin(pi * i / 16.0) * 1.09) for i in range(17)]
        g.sweep_tube(pts, 0.042, CREAM, 'Root', n=10, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.7)
    for sx in (-1, 1):
        # Dark recessed interior archway cap inside carriage ends
        arch_pts = [(sx * 1.55, -cos(pi * i / 12.0) * 0.88, 1.66 + sin(pi * i / 12.0) * 0.98) for i in range(13)]
        g.beveled_plate(arch_pts, (sx, 0, 0), half_thick=0.04, bevel_inset=0.02, bevel_depth=0.015,
                        rgb='345856', bone='Root', mat_idx=MAT_C_MATTE, outline=0.5)

    # Bottom valance cream beam + festive alternating bunting triangles
    for sy in (-1, 1):
        box(g, (0, sy * 0.96, 1.65), (3.24, 0.09, 0.11), CREAM, MAT_C_MATTE, bevel=0.014)
        for j in range(10):
            bx = -1.56 + j * 0.312
            g.beveled_plate([
                (bx, sy * 0.96, 1.60), (bx + 0.29, sy * 0.96, 1.60), (bx + 0.145, sy * 0.96, 1.43),
            ], (0, sy, 0), half_thick=0.016, bevel_inset=0.006, bevel_depth=0.006,
                rgb=CREAM if j % 2 == 0 else 'c68c40', bone='Root', mat_idx=MAT_C_MATTE, outline=0.45)

    # Twin curved oak pulling shafts & driver's seat bench (+X front)
    for sy in (-0.52, 0.52):
        g.sweep_tube([(1.36, sy, 0.84), (2.50, sy, 0.74), (3.62, sy, 0.66)],
                     [0.092, 0.078, 0.064], WOOD_MID, 'Root', n=12, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.75)
    box(g, (1.72, 0, 1.00), (0.48, 1.24, 0.18), TIMBER, MAT_C_LEATHER, bevel=0.02)

    # Hanging Brass Guild Lantern + Sculpted Wheel Guild Crest Medallion (front -Y -> Godot +Z!)
    add_lantern(g, (1.38, -0.92, 1.25), sc=0.78)
    bx, by, bz = -0.08, -0.99, 1.82
    g.sweep_tube([(bx, by + 0.04, bz), (bx, by - 0.04, bz)], [0.31, 0.31], '245e61', 'Root',
                 n=24, subdiv=1, mat_idx=MAT_C_MATTE, outline=0.6, up_hint=(1, 0, 0))
    hoop(g, (bx, by - 0.045, bz), 0.28, 0.038, 0.024, BRASS, 'Root', n=28, mat_idx=MAT_C_METAL, outline=0.7)
    for j in range(8):
        a = TAU * j / 8.0
        g.sweep_tube([(bx, by - 0.05, bz), (bx + cos(a) * 0.22, by - 0.05, bz + sin(a) * 0.22)],
                     [0.018, 0.024], CREAM, 'Root', n=8, subdiv=1, mat_idx=MAT_C_METAL, outline=0.25)

    obj = build_static_obj(g, name, mat_specs)
    save_static(name, obj, mat_specs, size=1024, ao_samples=16)


def build_donkey():
    """Sculpted smooth pack donkey harnessed in front of carriage (+X facing, Idle head/ear/tail bob!)."""
    reset()
    name = 'village_donkey'
    bones = [
        ('Root', (0, 0, 0), (0, 0, .2), None),
        ('Body', (0, 0, .92), (.45, 0, .95), 'Root'),
        ('Neck', (.42, 0, 1.04), (.74, 0, 1.48), 'Body'),
        ('Head', (.74, 0, 1.48), (1.06, 0, 1.42), 'Neck'),
        ('Tail', (-.52, 0, 1.02), (-.78, 0, .52), 'Body'),
    ]
    for s, side in [(1, 'L'), (-1, 'R')]:
        bones.append(('Ear.' + side, (.72, s * .10, 1.66), (.64, s * .20, 2.02), 'Head'))

    rig = armature('PackDonkey', bones)
    rig.rotation_euler[2] = 0.0  # Keep +X facing +X in Godot to match carriage shafts!
    mat_specs = creature_mat_specs(name)
    g = Geometry()

    hide = 'b2916f'
    hide_sh = '8a6c4e'
    muzzle = 'e5cfb2'
    mane = '563e30'
    blanket = '456d75'

    # 1. Smooth Sculpted Donkey Barrel Torso along X (Body <-> Neck / Tail smooth blend)
    tor_secs = [
        (-.62, .96, .12, .15), (-.52, .98, .25, .28), (-.30, .98, .31, .35),
        ( .00, .96, .32, .36), ( .30, .99, .30, .34), ( .52, 1.02, .22, .26), ( .62, 1.04, .10, .12),
    ]
    g.loft(
        [[(x, cos(TAU * i / 28) * ry, z + sin(TAU * i / 28) * rz) for i in range(28)]
         for x, z, ry, rz in tor_secs],
        [hide_sh, hide, hide, hide, hide, hide, hide_sh],
        lambda p: (
            normalize_weights({'Body': 1.0 - 0.35 * smoothstep(.36, .58, p[0]),
                               'Neck': 0.35 * smoothstep(.36, .58, p[0])})
            if p[0] > 0.35 else 'Body'
        ), smooth=True, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True,
    )

    # 2. Smooth Arched Donkey Neck & Cute Sculpted Head + Cream Muzzle
    g.sweep_tube(
        [(.38, 0, 1.04), (.54, 0, 1.28), (.72, 0, 1.50)],
        [.23, .185, .155], [hide, hide, hide],
        lambda p: normalize_weights({'Body': 1.0 - smoothstep(.38, .56, p[0]),
                                     'Neck': smoothstep(.38, .56, p[0])}),
        n=22, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.9,
    )
    # Sculpted Head + Soft Cream Muzzle
    head_secs = [
        (.62, 1.54, .14, .16), (.74, 1.56, .19, .21), (.88, 1.51, .16, .17),
        (1.02, 1.46, .14, .14), (1.14, 1.44, .11, .10), (1.20, 1.44, .05, .05),
    ]
    g.loft(
        [[(x, cos(TAU * i / 26) * ry, z + sin(TAU * i / 26) * rz) for i in range(26)]
         for x, z, ry, rz in head_secs],
        [hide, hide, hide, muzzle, muzzle, muzzle],
        lambda p: normalize_weights({'Neck': 1.0 - smoothstep(.64, .78, p[0]),
                                     'Head': smoothstep(.64, .78, p[0])}),
        smooth=True, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9, quad_cap=True,
    )
    # Fluffy dark donkey mane crest along neck
    for i in range(5):
        t = i / 4.0
        px = .42 + t * .28
        pz = 1.26 + t * .42
        g.hair_lock([(px, 0, pz), (px - .06, 0, pz + .08), (px - .12, 0, pz + .12)],
                    [.036, .042, .004], [.024, .028, .003], [(-1, 0, 1)] * 3,
                    [mane, mane, hide_sh], 'Neck', subdiv=2, mat_idx=MAT_C_HAIR, outline=0.65)

    # 3. Expressive Glossy Eyes, Cute Long Donkey Ears, 4 Legs + Hooves
    for sy, side in [(1, 'L'), (-1, 'R')]:
        ear = 'Ear.' + side
        g.hair_lock([(.72, sy * .10, 1.66), (.67, sy * .15, 1.88), (.61, sy * .21, 2.08)],
                    [.058, .068, .006], [.032, .036, .004], [(1, 0, 0)] * 3,
                    [hide, hide, hide_sh], ear, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.85)
        g.hair_lock([(.74, sy * .10, 1.68), (.70, sy * .14, 1.86), (.66, sy * .19, 2.00)],
                    [.032, .038, .004], [.012, .014, .002], [(1, 0, 0)] * 3,
                    [muzzle, muzzle, hide], ear, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.2)
        # Glossy eyes
        g.oval((.84, sy * .165, 1.59), (.042, .028, .048), IRON, 'Head', n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.25)
        g.oval((.86, sy * .185, 1.61), (.014, .010, .016), 'fff6d2', 'Head', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.0)
        # 4 Continuous tapered donkey legs + dark hooves flush at z = 0.000
        for lx in (-.45, .44):
            g.sweep_tube([(lx, sy * .21, .86), (lx + .04, sy * .21, .46), (lx + .07, sy * .21, .11)],
                         [.105, .072, .058], [hide, hide, hide_sh], 'Body', n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85)
            g.rings([
                (lx + .08, sy * .21, 0.000, .088, .076),
                (lx + .08, sy * .21, 0.055, .084, .072),
                (lx + .07, sy * .21, 0.115, .062, .056),
            ], [IRON, IRON, hide_sh], 'Body', n=16, cap_start=True, cap_end=True,
               mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)

    # 4. Woven Teal Saddle Blanket, Leather Girth & Harness Straps + Brass Buckles
    bl_grid = []
    for ix in range(7):
        xx = -.30 + 0.60 * (ix / 6.0)
        row = []
        for ia in range(11):
            ang = -1.25 + 2.50 * (ia / 10.0)
            row.append((xx, sin(ang) * 0.35, 0.96 + cos(ang) * 0.38))
        bl_grid.append(row)
    g.cloth_sheet(bl_grid, 0.025, lambda r, c, rv, cu: BRASS if (c == 0 or c == 10) else blanket,
                  TEAL_DARK, 'Body', mat_idx=MAT_C_MATTE, outline=0.75)
    # Leather girth straps
    for xx in (-.20, .20):
        pts = [(xx, sin(TAU * i / 20) * 0.34, 0.96 + cos(TAU * i / 20) * 0.38) for i in range(21)]
        g.sweep_tube(pts, 0.024, TIMBER, 'Body', n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.55)

    # 5. Swishing Tufted Donkey Tail
    g.sweep_tube([(-.52, 0, 1.02), (-.67, 0, .78), (-.78, 0, .50)], [.055, .042, .032],
                 [hide_sh, mane, mane], 'Tail', n=10, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.75)
    g.oval((-.80, 0, .44), (.072, .065, .115), mane, 'Tail', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.75)

    obj = g.build('PackDonkeyMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='PackDonkey')

    action(rig, 'Idle', [
        (1, {}),
        (28, {'Neck': (0, 5, 0), 'Head': (0, 6, 4), 'Ear.L': (8, 0, 0), 'Tail': (0, 0, 12)}),
        (56, {'Neck': (0, -3, 0), 'Head': (0, -4, -3), 'Ear.R': (-10, 0, 0), 'Tail': (0, 0, -10)}),
        (84, {}),
    ])
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.save_as_mainfile(filepath=str(VILLAGE_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(VILLAGE_GLB_DIR / (name + '.glb')),
        export_format='GLB',
        export_animations=True,
        export_animation_mode='ACTIONS',
        export_anim_single_armature=True,
        export_def_bones=True,
        export_all_vertex_colors=True,
        export_vertex_color='ACTIVE',
        export_cameras=False,
        export_lights=False,
    )


def build_stall(name, travel=False):
    """Market stall with curved sagging striped cloth awning, timber counter & rich wares (front=-Y -> Godot +Z)."""
    reset()
    mat_specs = creature_mat_specs(name)
    g = Geometry()
    fabric = '7b658c' if travel else 'df8b4c'
    cream = 'dcc088' if travel else 'f5dca2'

    # 4 Turned Timber Corner Posts & Cross-Braces
    for sx in (-1.27, 1.27):
        for sy, h_p in [(0.62, 2.46), (-0.63, 2.00)]:
            g.rings([
                (sx, sy, 0.00, .078, .078), (sx, sy, 0.14, .068, .068),
                (sx, sy, h_p - .06, .058, .058), (sx, sy, h_p + .04, .074, .074),
            ], [TIMBER_DARK, WOOD_MID, WOOD_MID, TIMBER], 'Root', n=12,
               cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8, quad_cap=True)
        # Side brace rail
        g.sweep_tube([(sx, 0.62, 2.38), (sx, -0.63, 1.94)], [.048, .048], TIMBER, 'Root',
                     n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.6)

    # Sturdy Timber Counter Body & Overhanging Beveled Tabletop
    box(g, (0, -0.12, 0.56), (2.38, 0.80, 0.86), 'ab784d', MAT_C_LEATHER, bevel=0.02)
    box(g, (0, -0.12, 1.00), (2.64, 0.98, 0.13), 'd6ad78', MAT_C_LEATHER, bevel=0.02)
    # Front decorative cloth apron banner + triangular bunting
    box(g, (0, -0.54, 0.70), (2.32, 0.045, 0.32), fabric, MAT_C_MATTE, bevel=0.008)
    for i in range(6):
        bx = -0.92 + i * 0.36
        g.beveled_plate([(bx, -0.57, 0.81), (bx + 0.20, -0.57, 0.81), (bx + 0.10, -0.57, 0.64)],
                        (0, -1, 0), half_thick=0.012, bevel_inset=0.004, bevel_depth=0.004,
                        rgb=cream, bone='Root', mat_idx=MAT_C_MATTE, outline=0.35)

    # Curved Sagging Striped Cloth Awning Canopy (stripes on BOTH top and underside!)
    aw_grid = []
    n_x, n_y = 17, 9
    for iy in range(n_y):
        v = iy / (n_y - 1)
        yy = 0.74 - 1.66 * v
        zz = 2.52 - 0.52 * (v ** 1.15) - 0.06 * sin(pi * v)
        row = []
        for ix in range(n_x):
            u = ix / (n_x - 1)
            xx = -1.48 + 2.96 * u
            ripple = 0.014 * sin(u * 8 * pi) * sin(pi * v)
            row.append((xx, yy, zz + ripple))
        aw_grid.append(row)
    stripe_fn = lambda r, c, rv, cu: cream if (int(cu * 7.99) % 2 == 0) else fabric
    g.cloth_sheet(
        aw_grid, 0.032, stripe_fn, stripe_fn, 'Root', mat_idx=MAT_C_MATTE, outline=0.85,
    )
    # Front hanging scalloped valance fringe
    for j in range(8):
        x0 = -1.46 + j * 0.365
        col = cream if j % 2 == 0 else fabric
        box(g, (x0 + 0.182, -0.91, 1.94), (0.36, 0.03, 0.14), col, MAT_C_MATTE, bevel=0.006, outline=0.5)
        g.beveled_plate([(x0, -0.92, 1.88), (x0 + 0.36, -0.92, 1.88), (x0 + 0.18, -0.92, 1.76)],
                        (0, -1, 0), half_thick=0.014, bevel_inset=0.005, bevel_depth=0.005,
                        rgb=col, bone='Root', mat_idx=MAT_C_MATTE, outline=0.45)

    # Wares on Counter!
    if not travel:
        fruit_cols = ['d87240', '8fae56', 'e8bc54']
        for j in range(3):
            cx = -0.86 + j * 0.54
            box(g, (cx, -0.20, 1.12), (0.48, 0.42, 0.12), WOOD_MID, MAT_C_LEATHER, bevel=0.012)
            for k in range(5):
                fx = cx + (k % 3 - 1) * 0.115
                fy = -0.15 - (k // 3) * 0.09
                fz = 1.24 + (k // 3) * 0.075
                g.oval((fx, fy, fz), (.082, .082, .086), fruit_cols[j], 'Root', n=12, steps=6, mat_idx=MAT_C_LEATHER, outline=0.45)
        add_lantern(g, (1.24, -0.68, 1.25), sc=0.76)
    else:
        # Glowing alchemy bottles & brass relic urns for Traveling Merchant!
        pot_cols = ['65d4c8', 'f4c464', 'b68ce0', 'ef866c']
        for j in range(4):
            px = -0.82 + j * 0.44
            g.rings([
                (px, -0.26, 1.06, .088, .088), (px, -0.26, 1.18, .112, .112),
                (px, -0.26, 1.32, .082, .082), (px, -0.26, 1.38, .048, .048),
            ], pot_cols[j], 'Root', n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.5, quad_cap=True)
            g.rings([(px, -0.26, 1.37, .058, .058), (px, -0.26, 1.44, .045, .045)],
                    BRASS, 'Root', n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.4, quad_cap=True)

    obj = build_static_obj(g, name, mat_specs)
    save_static(name, obj, mat_specs, size=1024, ao_samples=16)


def build_chest():
    """Sculpted arched oak storage chest with forged iron straps & ornate brass lockplate."""
    reset()
    name = 'village_chest'
    mat_specs = creature_mat_specs(name)
    g = Geometry()

    # Oak chest base
    box(g, (0, 0, 0.34), (1.22, 0.78, 0.64), '9e6e48', MAT_C_LEATHER, bevel=0.025)
    # Smooth arched barrel lid (12 smooth segments!)
    lid_secs = []
    for sx in (-0.62, -0.56, 0.56, 0.62):
        ring = [(sx, -0.40, 0.64)]
        for i in range(13):
            a = pi * i / 12.0
            ring.append((sx, -cos(a) * 0.40, 0.64 + sin(a) * 0.30))
        ring.append((sx, 0.40, 0.64))
        lid_secs.append(ring)
    g.loft(lid_secs, [WOOD_MID, 'be905a', 'be905a', WOOD_MID], 'Root', smooth=True,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
    # Forged iron vertical & arched banding straps + rivets
    for xx in (-0.44, 0.44):
        pts = [(xx, -0.41, 0.04), (xx, -0.41, 0.64)] + [
            (xx, -cos(pi * i / 10.0) * 0.415, 0.64 + sin(pi * i / 10.0) * 0.315) for i in range(11)
        ] + [(xx, 0.41, 0.64), (xx, 0.41, 0.04)]
        g.sweep_tube(pts, 0.045, IRON, 'Root', n=8, subdiv=1, mat_idx=MAT_C_METAL, outline=0.7)
    box(g, (0, 0, 0.64), (1.27, 0.84, 0.08), IRON, MAT_C_METAL, bevel=0.015)
    # Ornate beveled brass lock escutcheon on front (-Y -> Godot +Z)
    box(g, (0, -0.43, 0.54), (0.22, 0.08, 0.28), BRASS, MAT_C_METAL, bevel=0.018)
    g.oval((0, -0.47, 0.56), (0.045, 0.025, 0.055), BRASS_HI, 'Root', n=12, steps=6, mat_idx=MAT_C_METAL, outline=0.25)

    obj = build_static_obj(g, name, mat_specs)
    save_static(name, obj, mat_specs, size=512, ao_samples=16)


def build_broadleaf_tree():
    """Lush painterly multi-layered village broadleaf tree (gnarled roots + rich foliage clouds & leaves)."""
    reset()
    name = 'village_tree_broadleaf'
    mat_specs = creature_mat_specs(name)
    g = Geometry()

    # 1. Sculpted Gnarled Trunk & Surface Roots hugging z = 0.000
    g.sweep_tube([(0, 0, 0.00), (.02, .01, 1.15), (.05, -.02, 2.35), (.04, .00, 2.85)],
                 [.34, .24, .18, .12], [TIMBER_DARK, TIMBER, WOOD_MID, WOOD_MID], 'Root',
                 n=14, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.9)
    for i in range(5):
        a = TAU * i / 5.0 + 0.25
        g.sweep_tube([(cos(a) * .16, sin(a) * .16, .42), (cos(a) * .42, sin(a) * .42, .16),
                      (cos(a) * .68, sin(a) * .68, .01)], [.11, .075, .025],
                     [TIMBER, TIMBER_DARK, TIMBER_DARK], 'Root', n=10, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.75)

    # 2. Five Spreading Organic Boughs + Layered Painterly Foliage Clouds & Leaf Accents!
    fol_pal = [LEAVES_DARK, LEAVES_MID, LEAVES_HI, LEAVES_SUN]
    for i in range(5):
        a = TAU * i / 5.0 + 0.31
        ca, sa = cos(a), sin(a)
        limb = (ca * 1.05, sa * 0.96, 2.45 + (i % 2) * 0.40)
        g.sweep_tube([(0, 0, 1.48), (ca * 0.55, sa * 0.50, 2.02), limb],
                     [.13, .095, .06], [TIMBER, WOOD_MID, WOOD_MID], 'Root',
                     n=10, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.75)
        # Main rounded foliage puff + soft overlapping painterly sub-clusters (no spiky triangles!)
        c_lo = (limb[0], limb[1], limb[2] + 0.42)
        c_hi = (limb[0] - 0.12, limb[1] - 0.08, limb[2] + 0.86)
        g.oval(c_lo, (1.12, 1.06, 0.84), fol_pal[i % 2], 'Root', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.85)
        g.oval(c_hi, (0.80, 0.74, 0.54), fol_pal[2 + i % 2], 'Root', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.7)
        for k in range(3):
            la = a + (k - 1.0) * 0.85
            sub_c = (c_lo[0] + cos(la) * 0.68, c_lo[1] + sin(la) * 0.65, c_lo[2] + 0.10 + 0.16 * (k % 2))
            g.oval(sub_c, (0.56, 0.54, 0.40), fol_pal[(i + k) % 3 + 1], 'Root', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.6)
    # Lush sunlit crown puff at top
    g.oval((0.02, 0.0, 3.68), (1.14, 1.08, 0.74), LEAVES_HI, 'Root', n=22, steps=10, mat_idx=MAT_C_HAIR, outline=0.85)
    g.oval((-0.12, -0.08, 4.02), (0.72, 0.68, 0.42), LEAVES_SUN, 'Root', n=18, steps=8, mat_idx=MAT_C_HAIR, outline=0.65)

    obj = build_static_obj(g, name, mat_specs)
    save_static(name, obj, mat_specs, size=1024, ao_samples=14)


def build_small_props():
    """Build streetlamp post, coopered barrel, braced wood crate & village bench."""
    # 1. Streetlamp Post
    reset()
    name = 'village_lantern_post'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([(0, 0, 0.00, .14, .14), (0, 0, .16, .11, .11), (0, 0, 1.98, .072, .072), (0, 0, 2.08, .092, .092)],
            [STONE_DARK, WOOD_MID, WOOD_MID, IRON], 'Root', n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
    # Curved forged iron scroll arm
    g.sweep_tube([(0, 0, 1.84), (-.18, 0, 2.04), (-.42, 0, 2.12), (-.42, 0, 1.90)],
                 [.036, .032, .028, .022], IRON, 'Root', n=10, subdiv=3, mat_idx=MAT_C_METAL, outline=0.7)
    add_lantern(g, (-.42, 0, 1.38), sc=0.92)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=16)

    # 2. Coopered Oak Barrel
    reset()
    name = 'village_barrel'
    ms = creature_mat_specs(name)
    g = Geometry()
    g.rings([
        (0, 0, 0.00, .27, .27), (0, 0, .16, .32, .32), (0, 0, .42, .355, .355),
        (0, 0, .68, .32, .32), (0, 0, .82, .275, .275),
    ], [TIMBER, 'a67245', 'b68250', 'a67245', WOOD_HI], 'Root', n=24,
       cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
    for hz, hr in [(.18, .332), (.66, .332)]:
        g.rings([(0, 0, hz - .032, hr, hr), (0, 0, hz + .032, hr, hr)],
                IRON, 'Root', n=24, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.6, quad_cap=True)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=16)

    # 3. Braced Wooden Crate (normalized 1.0m unit size)
    reset()
    name = 'village_crate'
    ms = creature_mat_specs(name)
    g = Geometry()
    box(g, (0, 0, 0.48), (0.96, 0.86, 0.94), 'ad784e', MAT_C_LEATHER, bevel=0.025)
    for sy in (-0.43, 0.43):
        for hz in (0.12, 0.84):
            box(g, (0, sy, hz), (1.02, 0.06, 0.14), 'd5a36c', MAT_C_LEATHER, bevel=0.012)
        for hx in (-0.42, 0.42):
            box(g, (hx, sy, 0.48), (0.14, 0.065, 0.90), WOOD_MID, MAT_C_LEATHER, bevel=0.012)
    g.sweep_tube([(-.36, -.44, .18), (.36, -.44, .78)], [.055, .055], 'e2ad72', 'Root',
                 n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.55)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=16)

    # 4. Carved Village Bench
    reset()
    name = 'village_bench'
    ms = creature_mat_specs(name)
    g = Geometry()
    for sx in (-0.56, 0.56):
        box(g, (sx, 0, 0.22), (0.13, 0.40, 0.44), TIMBER, MAT_C_LEATHER, bevel=0.015)
        box(g, (sx, 0.20, 0.64), (0.10, 0.11, 0.54), TIMBER, MAT_C_LEATHER, bevel=0.015)
    for sy in (-0.11, 0.10):
        box(g, (0, sy, 0.46), (1.50, 0.18, 0.11), 'bf905a', MAT_C_LEATHER, bevel=0.016)
    box(g, (0, 0.21, 0.77), (1.50, 0.11, 0.20), 'd2a168', MAT_C_LEATHER, bevel=0.016)
    save_static(name, build_static_obj(g, name, ms), ms, size=512, ao_samples=16)


if __name__ == '__main__':
    RED_ROOF = ['9e5446', 'be7057', 'cc805e', 'ba6955', 'c57659', 'd18a67']
    TEAL_ROOF = ['376767', '4c827a', '528b81', '447c77', '5d9084', '60958b']
    BLUE_ROOF = ['536782', '637a91', '778ca0', '6f829c', '5e788f']

    build_house('village_house_red',        'e6c691', RED_ROOF,  kind=0)
    build_house('village_house_teal',       'efddb4', TEAL_ROOF, kind=1)
    build_house('village_house_teal_plain', 'dbba91', TEAL_ROOF, kind=0)
    build_house('village_house_blue',       'e7d0a3', BLUE_ROOF, kind=0)
    build_house('village_house_wheel',      'e6c691', RED_ROOF,  kind=2)
    build_carriage()
    build_donkey()
    build_stall('village_stall_shop',     travel=False)
    build_stall('village_stall_traveler', travel=True)
    build_chest()
    build_broadleaf_tree()
    build_small_props()
