"""Five remaining Field Bosses (Regions 1-5): camel, coachman, gatekeeper, seamstress, furnace (2K AO/ORM)."""
import sys
from pathlib import Path
from math import cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector

from model_tools import (
    Geometry, reset, armature, action,
    lerp_hex, smoothstep, normalize_weights,
    finalize_stylized_mesh, creature_mat_specs, placeholder_mats,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    HERE, MODEL_DIR,
)
from forest_bosses import spindle, branch, hoop

BOSS_BLEND_DIR = HERE / 'bosses'
BOSS_GLB_DIR = MODEL_DIR / 'bosses'
BOSS_BLEND_DIR.mkdir(parents=True, exist_ok=True)
BOSS_GLB_DIR.mkdir(parents=True, exist_ok=True)


def save_boss(name, rig):
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.save_as_mainfile(filepath=str(BOSS_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(BOSS_GLB_DIR / (name + '.glb')),
        export_format='GLB',
        export_animations=True,
        export_animation_mode='ACTIONS',
        export_anim_single_armature=True,
        export_def_bones=True,
        export_all_vertex_colors=True,
        export_vertex_color='ACTIVE',
        export_frame_range=False,
        export_frame_step=1,
        export_cameras=False,
        export_lights=False,
    )


def hoop_x(g, center, radius, width, depth, rgb, bone, n=32, mat_idx=MAT_C_METAL, outline=0.85):
    """Watertight chamfered closed ring around X axis (for side-facing wheels & arm rings)."""
    x, y, z = center
    bv = min(width, depth) * 0.28
    r_in = max(0.005, radius - width)
    r_out = radius
    prof = [
        (r_in + bv, -depth), (r_out - bv, -depth), (r_out, -depth + bv), (r_out, depth - bv),
        (r_out - bv, depth), (r_in + bv, depth), (r_in, depth - bv), (r_in, -depth + bv),
    ]
    hi_col = lerp_hex(rgb, 'ffffff', 0.16)
    rings = []
    for i in range(n):
        a = TAU * i / n
        ca, sa = cos(a), sin(a)
        ring = []
        for k, (rr, dd) in enumerate(prof):
            pt = (x + dd, y + ca * rr, z + sa * rr)
            wb = bone(pt) if callable(bone) else bone
            ring.append(g.vertex(pt, hi_col if k in (1, 2, 3, 4) else rgb, wb, outline))
        rings.append(ring)
    for i in range(n):
        lo, hi = rings[i], rings[(i + 1) % n]
        for k in range(8):
            kn = (k + 1) % 8
            g._add_face((lo[k], lo[kn], hi[kn], hi[k]), smooth=True, mat_idx=mat_idx)


def hoop_z(g, center, radius, width, depth, rgb, bone, n=32, mat_idx=MAT_C_METAL, outline=0.85, aspect_y=1.0):
    """Watertight chamfered closed horizontal ring around Z axis (hat bands, shell rims, ribcages, collars)."""
    x, y, z = center
    bv = min(width, depth) * 0.28
    r_in = max(0.005, radius - width)
    r_out = radius
    prof = [
        (r_in + bv, -depth), (r_out - bv, -depth), (r_out, -depth + bv), (r_out, depth - bv),
        (r_out - bv, depth), (r_in + bv, depth), (r_in, depth - bv), (r_in, -depth + bv),
    ]
    hi_col = lerp_hex(rgb, 'ffffff', 0.16)
    rings = []
    for i in range(n):
        a = TAU * i / n
        ca, sa = cos(a), sin(a)
        ring = []
        for k, (rr, dd) in enumerate(prof):
            pt = (x + ca * rr, y + sa * rr * aspect_y, z + dd)
            wb = bone(pt) if callable(bone) else bone
            ring.append(g.vertex(pt, hi_col if k in (1, 2, 3, 4) else rgb, wb, outline))
        rings.append(ring)
    for i in range(n):
        lo, hi = rings[i], rings[(i + 1) % n]
        for k in range(8):
            kn = (k + 1) % 8
            g._add_face((lo[k], lo[kn], hi[kn], hi[k]), smooth=True, mat_idx=mat_idx)


def add_eye_pair(g, x, y, z, rx, ry, rz, iris_col, bone, socket_col='2a2632', hi_col='fff8d6'):
    """Expressive glossy cel eyes with socket, glowing iris (MAT_C_GLASS) & catchlight."""
    for s in (-1, 1):
        g.oval((s * x, y, z), (rx, ry, rz), socket_col, bone, n=18, steps=8, mat_idx=MAT_C_LEATHER, outline=0.4)
        g.oval((s * x * 1.02, y - ry * 0.55, z + rz * 0.08), (rx * 0.66, ry * 0.55, rz * 0.68),
               iris_col, bone, n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.2)
        g.oval((s * x * 1.04 - rx * 0.12, y - ry * 0.85, z + rz * 0.30), (rx * 0.24, ry * 0.24, rz * 0.26),
               hi_col, bone, n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.0)


def add_crystal_spire(g, base, tip, r_base, col, bone, mat_idx=MAT_C_GLASS):
    """Sharp faceted hexagonal glowing crystal spire."""
    a, b = Vector(base), Vector(tip)
    v = b - a
    axis = v.normalized()
    ref = Vector((0, 0, 1)) if abs(axis.z) < 0.9 else Vector((1, 0, 0))
    u = axis.cross(ref).normalized()
    w = axis.cross(u).normalized()
    mid = a + v * 0.72
    hi = lerp_hex(col, 'ffffff', 0.42)
    lo = lerp_hex(col, '2a4854', 0.25)
    g.loft([
        [a + (u * cos(TAU * i / 6) + w * sin(TAU * i / 6)) * (r_base * 0.85) for i in range(6)],
        [mid + (u * cos(TAU * i / 6) + w * sin(TAU * i / 6)) * r_base for i in range(6)],
        [b + (u * cos(TAU * i / 6) + w * sin(TAU * i / 6)) * 0.015 for i in range(6)],
    ], [lo, col, hi], bone, smooth=False, cap_start=True, cap_end=True,
       mat_idx=mat_idx, outline=0.75, quad_cap=True)


def add_box(g, center, size, rgb, bone, mat_idx=MAT_C_MATTE, bevel=0.02, outline=0.85):
    cx, cy, cz = center
    sx, sy, sz = size
    hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
    bv = min(bevel, hx * 0.35, hy * 0.35, hz * 0.35)
    g.beveled_plate(
        [(cx - hx, cy - hy, cz), (cx + hx, cy - hy, cz), (cx + hx, cy + hy, cz), (cx - hx, cy + hy, cz)],
        (0, 0, 1), half_thick=hz, bevel_inset=bv, bevel_depth=bv, rgb=rgb, bone=bone,
        mat_idx=mat_idx, outline=outline,
    )


def biped_boss_motion(rig, wheel_bones=None):
    """Heavy boss 7-clip animation set for bipedal bosses (coachman, gatekeeper, seamstress, furnace)."""
    wb = wheel_bones or []

    def spin_w(deg):
        return {b: (deg * (1 if i % 2 == 0 else -1), 0, 0) for i, b in enumerate(wb)}

    action(rig, 'Idle', [
        (1, {}),
        (45, {'Chest': (-3, 0, 0), 'Head': (2, 0, 5), 'Arm.L': (5, -4, 0), 'Arm.R': (5, 4, 0), **spin_w(8)}),
        (90, {}),
    ])

    def walk(s):
        return {
            'Body': (4, -s * 4, s * 5, 0, 0, .03 * abs(s)),
            'Chest': (-3, 0, -s * 4), 'Head': (2, 0, -s * 3),
            'Leg.L': (-s * 24, 0, 0), 'Leg.R': (s * 24, 0, 0),
            'Arm.L': (s * 22, 0, 0), 'Arm.R': (-s * 22, 0, 0),
            **spin_w(s * 20),
        }

    action(rig, 'Run', [(1, walk(1)), (12, walk(0)), (23, walk(-1)), (34, walk(0)), (45, walk(1))])
    wind = {'Body': (-12, 0, 0), 'Chest': (-14, 0, -10), 'Head': (-8, 0, 8),
            'Arm.L': (-115, -18, 0), 'Arm.R': (-125, 18, 0), **spin_w(60)}
    hit = {'Body': (22, 0, 0, 0, -.06, -.08), 'Chest': (24, 0, 12), 'Head': (-14, 0, 0),
           'Arm.L': (-22, -8, 0), 'Arm.R': (-28, 8, 0), **spin_w(130)}
    action(rig, 'Windup', [(1, {}), (24, wind), (40, {**wind, **spin_w(95)})])
    action(rig, 'Attack', [(1, wind), (7, hit), (18, hit), (28, {**hit, 'Chest': (12, 0, 4)})])
    action(rig, 'Recover', [(1, hit), (22, {'Chest': (10, 0, -5)}), (44, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Chest': (-16, 8, 8), 'Arm.L': (-20, -15, 0), 'Arm.R': (-20, 15, 0)}), (16, {})])
    fallen = {'Root': (-78, 0, 10, 0, 0, .42), 'Chest': (-8, 10, 0), 'Arm.L': (-30, -25, 0), 'Arm.R': (-20, 20, 0), **spin_w(150)}
    action(rig, 'Death', [(1, {}), (14, {'Chest': (18, 0, 0)}), (36, fallen), (52, fallen)])


# ---- 1. Region 1 Desert Boss: Crystal-Backed Camel King ----

def camel():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .25, 1.15), (0, -.30, 1.20), 'Root'),
        ('Neck', (0, -.48, 1.25), (0, -.92, 1.72), 'Body'),
        ('Head', (0, -.92, 1.72), (0, -1.42, 1.66), 'Neck'),
        ('Tail', (0, .86, 1.18), (0, 1.38, 1.00), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .56 if back else -.46
            bname = f'{part}.{side}'
            top = (s * .44, y, 1.05)
            foot = (s * .46, y, .08)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('CrystalCamel', bones)
    ms = creature_mat_specs('CrystalCamel')
    g = Geometry()

    hide = 'c68959'
    hide_sh = '8b5b43'
    cream = 'f5d89e'
    teal = '599e9e'
    crystal = '86e8df'
    gold = 'eeb85c'

    # Muscular Camel Torso & Humped Ridge (Body <-> Neck / Tail blend)
    spindle(g, [
        (-.80, 1.16, .22, .26), (-.62, 1.18, .48, .50), (-.32, 1.22, .66, .66),
        ( .05, 1.30, .72, .74), ( .40, 1.26, .66, .66), ( .70, 1.20, .48, .50), ( .90, 1.18, .20, .24),
    ], [cream, hide, hide, hide, hide_sh, hide, cream],
       lambda p: normalize_weights({'Body': 1.0 - 0.35 * smoothstep(-.55, -.80, p[1]),
                                    'Neck': 0.35 * smoothstep(-.55, -.80, p[1])}),
       n=34, mat_idx=MAT_C_MATTE, outline=0.95)

    # Ornate Teal Desert Saddle Blanket with Gold Trim!
    bl_grid = []
    for iy in range(9):
        yy = -.48 + 1.04 * (iy / 8.0)
        row = []
        for ia in range(13):
            ang = -1.35 + 2.70 * (ia / 12.0)
            row.append((sin(ang) * .76, yy, 1.26 + cos(ang) * .76))
        bl_grid.append(row)
    g.cloth_sheet(bl_grid, 0.045,
                  lambda r, c, rv, cu: gold if (c == 0 or c == 12 or r == 0 or r == 8) else teal,
                  '3b6c6d', 'Body', mat_idx=MAT_C_MATTE, outline=0.85)

    # 3 Massive Glowing Mirage Crystal Spires erupting from the Desert Hump (MAT_C_GLASS!)
    add_crystal_spire(g, (0.00, .14, 1.82), (0.00, .28, 3.08), .30, crystal, 'Body')
    add_crystal_spire(g, (-.42, .22, 1.72), (-.66, .42, 2.68), .24, '66c9c5', 'Body')
    add_crystal_spire(g, ( .42, .22, 1.72), ( .66, .42, 2.68), .24, '66c9c5', 'Body')

    # Arched Camel Neck & Noble Sculpted Head + Cream Muzzle + Sweeping Golden Horns!
    g.sweep_tube([(0, -.52, 1.22), (0, -.74, 1.48), (0, -.95, 1.74)], [.36, .28, .24],
                 [hide, hide, cream],
                 lambda p: normalize_weights({'Body': 1.0 - smoothstep(-.52, -.76, p[1]),
                                              'Neck': smoothstep(-.52, -.76, p[1])}),
                 n=24, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.95)
    spindle(g, [
        (-1.60, 1.58, .16, .14), (-1.42, 1.62, .28, .22), (-1.18, 1.72, .38, .34),
        ( -.92, 1.78, .40, .38), ( -.74, 1.76, .24, .26),
    ], [hide_sh, cream, hide, hide, hide_sh], 'Head', n=28, mat_idx=MAT_C_MATTE, outline=0.95)
    add_eye_pair(g, .29, -1.22, 1.82, .085, .075, .095, 'ffe078', 'Head')
    # Sweeping Golden-Ivory Curved Horns & Ears
    for s in (-1, 1):
        branch(g, [(s * .26, -.96, 2.02), (s * .58, -.88, 2.38), (s * .82, -.92, 2.86)],
               [.12, .085, .015], [cream, gold, 'fff5c8'], 'Head', sides=12, mat_idx=MAT_C_METAL, outline=0.85, subdiv=3)
        g.hair_lock([(s * .28, -.86, 1.98), (s * .48, -.76, 2.16), (s * .58, -.68, 2.32)],
                    [.08, .12, .01], [.04, .05, .01], [(0, -1, 0)] * 3, [hide, cream, hide_sh], 'Head',
                    subdiv=2, mat_idx=MAT_C_MATTE, outline=0.75)

    # 4 Continuous Sturdy Camel Legs + Cushioned Desert Hooves flush at z = 0.000
    for bname, top, foot, s, back in legs:
        mid = (top[0] * 1.03, top[1] + (.08 if back else -.04), .56)
        g.sweep_tube([top, mid, (foot[0], foot[1], .18)], [.22, .16, .13], [hide, hide_sh, hide_sh],
                     lambda p, _b=bname: normalize_weights({'Body': 0.45 * smoothstep(.86, 1.12, p[2]),
                                                            _b: 1.0 - 0.45 * smoothstep(.86, 1.12, p[2])}),
                     n=18, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.9)
        g.rings([(foot[0], foot[1] - .05, 0.0, .20, .24), (foot[0], foot[1] - .04, .12, .21, .25),
                 (foot[0], foot[1], .24, .14, .16)], [cream, cream, hide_sh], bname,
                n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)

    # Tufted Desert Tail
    branch(g, [(0, .86, 1.18), (.16, 1.24, 1.04), (.32, 1.48, 1.12)], [.11, .07, .02],
           [hide_sh, cream], 'Tail', sides=10, mat_idx=MAT_C_HAIR, outline=0.75)

    obj = g.build('CrystalCamelMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=2048, ao_samples=14, name_prefix='CrystalCamel')

    # 7 Quadruped Boss Animations
    action(rig, 'Idle', [(1, {}), (45, {'Neck': (-5, 0, 5), 'Head': (4, 0, -4), 'Tail': (12, 0, 10)}), (90, {})])
    def stride(p):
        return {'Body': (p * 4, 0, 0, 0, 0, .03 * abs(p)), 'Neck': (-p * 5, 0, 0), 'Tail': (p * 14, 0, 0),
                'Fore.L': (p * 26, 0, 0), 'Fore.R': (-p * 26, 0, 0),
                'Hind.L': (-p * 26, 0, 0), 'Hind.R': (p * 26, 0, 0)}
    action(rig, 'Run', [(1, stride(1)), (10, stride(0)), (19, stride(-1)), (28, stride(0)), (37, stride(1))])
    wind = {'Body': (-14, 0, 0, 0, 0, -.06), 'Neck': (28, 0, 0), 'Head': (20, 0, 0), 'Fore.R': (-28, 0, 0)}
    atk = {'Body': (16, 0, 0, 0, -.12, .05), 'Neck': (-22, 0, 0), 'Head': (-18, 0, 0),
           'Fore.L': (-32, 0, 0), 'Fore.R': (-32, 0, 0), 'Hind.L': (24, 0, 0), 'Hind.R': (24, 0, 0)}
    action(rig, 'Windup', [(1, {}), (20, wind), (34, wind)])
    action(rig, 'Attack', [(1, wind), (7, atk), (16, atk), (26, {'Body': (6, 0, 0)})])
    action(rig, 'Recover', [(1, atk), (20, {'Neck': (10, 0, -6)}), (40, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Neck': (-18, 0, 12), 'Body': (-8, 5, 0)}), (16, {})])
    fall = {'Root': (4, 78, -8, 0, 0, .38), 'Neck': (18, 0, 0), 'Fore.L': (-35, 0, 0)}
    action(rig, 'Death', [(1, {}), (14, wind), (36, fall), (50, fall)])
    save_boss('camel', rig)


# ---- 2. Region 2 Graveyard Boss: Phantom Hearse Coachman ----

def coachman():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, 1.05), (0, 0, 1.65), 'Root'),
        ('Chest', (0, 0, 1.65), (0, 0, 2.25), 'Body'),
        ('Head', (0, -.04, 2.25), (0, -.04, 2.95), 'Chest'),
    ]
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.extend([
            ('Arm.' + side, (s * .52, 0, 2.02), (s * .84, -.26, 1.38), 'Chest'),
            ('Leg.' + side, (s * .28, 0, .96), (s * .34, 0, .12), 'Body'),
            ('Wheel.' + side, (s * .84, .18, 1.32), (s * .84, -.10, 1.32), 'Body'),
        ])

    rig = armature('PhantomCoachman', bones)
    ms = creature_mat_specs('PhantomCoachman')
    g = Geometry()

    slate = '6c6a84'
    dark = '3d4054'
    coat = '7f6d98'
    ivory = 'ddd3b6'
    gold = 'eff498'
    iron = '434859'

    # Flowing Gothic Long Coat & Vest (Body <-> Chest blend)
    g.rings([
        (0, .06, .48, .72, .62), (0, .05, .95, .60, .50), (0, .03, 1.45, .52, .44),
        (0, .02, 1.88, .56, .44), (0, .01, 2.18, .44, .36), (0, .00, 2.30, .24, .22),
    ], [dark, coat, coat, slate, coat, dark],
       lambda p: normalize_weights({'Body': 1.0 - smoothstep(1.45, 1.85, p[2]),
                                    'Chest': smoothstep(1.45, 1.85, p[2])}),
       n=32, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True)

    # Phantom Face & Tall Gothic Top Hat!
    g.oval((0, -.08, 2.42), (.42, .38, .42), slate, 'Head', n=26, steps=12, mat_idx=MAT_C_MATTE, outline=0.9)
    add_eye_pair(g, .19, -.36, 2.46, .085, .075, .095, gold, 'Head', socket_col='20222e')
    # Wide-brimmed Victorian Top Hat with gold band
    g.rings([
        (0, -.04, 2.74, .46, .46), (0, -.04, 2.72, .86, .84), (0, -.04, 2.80, .84, .82),
        (0, -.04, 2.86, .46, .46), (0, -.04, 2.96, .45, .45), (0, -.04, 3.44, .49, .49), (0, -.04, 3.48, .44, .44),
    ], [dark, dark, dark, gold, coat, coat, dark], 'Head', n=32,
       cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95, quad_cap=True)

    # Haunted Hearse Canopy Frame mounted behind Coachman's Back!
    add_box(g, (0, .54, .92), (1.42, 1.02, .56), '4b4358', 'Body', MAT_C_LEATHER, bevel=0.04)
    add_box(g, (0, .62, 2.38), (1.38, .88, .26), coat, 'Chest', MAT_C_LEATHER, bevel=0.03)
    for s in (-1, 1):
        g.sweep_tube([(s * .58, .66, 1.15), (s * .58, .72, 2.35)], [.07, .06], ivory, 'Chest',
                     n=10, subdiv=1, mat_idx=MAT_C_METAL, outline=0.7)
        # Glowing Golden Hearse Lanterns hanging beside chest! (MAT_C_GLASS!)
        g.oval((s * .66, -.54, 1.56), (.16, .16, .22), gold, 'Chest', n=14, steps=7, mat_idx=MAT_C_GLASS, outline=0.45)
        g.rings([(s * .66, -.54, 1.76, .20, .20), (s * .66, -.54, 1.86, .08, .08)],
                iron, 'Chest', n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.6, quad_cap=True)

    # Bilateral Boots, Coat Arms, Giant Side Wagon Wheels (Wheel.L/R!)
    for s, side in [(-1, 'R'), (1, 'L')]:
        leg, arm, wh = 'Leg.' + side, 'Arm.' + side, 'Wheel.' + side
        g.sweep_tube([(s * .28, .04, .92), (s * .34, -.02, .22)], [.20, .15], dark, leg,
                     n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85)
        g.rings([(s * .34, -.08, 0.0, .22, .30), (s * .34, -.06, .14, .22, .28), (s * .34, 0, .26, .16, .18)],
                [dark, slate, dark], leg, n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.9, quad_cap=True)
        g.sweep_tube([(s * .48, 0, 2.02), (s * .76, -.14, 1.66), (s * .84, -.26, 1.36)],
                     [.18, .15, .14], [coat, slate, ivory], arm, n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85)
        g.oval((s * .84, -.28, 1.32), (.17, .19, .18), ivory, arm, n=14, steps=7, mat_idx=MAT_C_LEATHER, outline=0.75)

        # Twin Beveled Spoked Hearse Wheels!
        wx, wy, wz = s * .84, .18, 1.32
        hoop_x(g, (wx, wy, wz), .76, .11, .08, iron, wh, n=32, mat_idx=MAT_C_METAL, outline=0.9)
        hoop_x(g, (wx, wy, wz), .66, .08, .06, ivory, wh, n=32, mat_idx=MAT_C_LEATHER, outline=0.7)
        for i in range(8):
            a = TAU * i / 8.0
            g.sweep_tube([(wx, wy, wz), (wx, wy + cos(a) * .64, wz + sin(a) * .64)],
                         [.05, .04], slate, wh, n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.5)
        g.oval((wx + s * .08, wy, wz), (.08, .14, .14), gold, wh, n=14, steps=6, mat_idx=MAT_C_METAL, outline=0.5)

    obj = g.build('PhantomCoachmanMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=2048, ao_samples=14, name_prefix='PhantomCoachman')
    biped_boss_motion(rig, ['Wheel.L', 'Wheel.R'])
    save_boss('coachman', rig)


# ---- 3. Region 3 Swamp Boss: Sluice-Gate Warden ----

def gatekeeper():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, 1.00), (0, 0, 1.65), 'Root'),
        ('Chest', (0, 0, 1.65), (0, 0, 2.25), 'Body'),
        ('Head', (0, -.06, 2.25), (0, -.06, 2.82), 'Chest'),
    ]
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.extend([
            ('Arm.' + side, (s * .68, 0, 2.00), (s * 1.04, -.26, 1.24), 'Chest'),
            ('Leg.' + side, (s * .34, 0, .96), (s * .40, 0, .14), 'Body'),
        ])

    rig = armature('SluiceGatekeeper', bones)
    ms = creature_mat_specs('SluiceGatekeeper')
    g = Geometry()

    moss = '6b8f74'
    dark = '395760'
    stone = '527a76'
    ivory = 'd0d486'
    gold = 'f0b86c'
    iron = '3a4c56'

    # Massive Armored Sluice-Golem Torso + Glowing Chest Grate!
    g.rings([
        (0, .06, .88, .66, .52), (0, .04, 1.38, .78, .58), (0, .02, 1.92, .82, .60), (0, .02, 2.22, .62, .48),
    ], [dark, moss, moss, dark],
       lambda p: normalize_weights({'Body': 1.0 - smoothstep(1.45, 1.85, p[2]),
                                    'Chest': smoothstep(1.45, 1.85, p[2])}),
       n=28, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True)
    # Recessed Iron Chest Sluice Grate with Glowing Amber Slats!
    add_box(g, (0, -.52, 1.48), (.86, .20, .76), dark, 'Chest', MAT_C_METAL, bevel=0.03)
    for k in range(4):
        add_box(g, ((k - 1.5) * .19, -.64, 1.48), (.09, .08, .58), gold, 'Chest', MAT_C_GLASS, bevel=0.012, outline=0.3)

    # Armored Kettle-Helm Head with Glowing Visor Slit!
    g.oval((0, -.08, 2.38), (.44, .40, .42), moss, 'Head', n=24, steps=10, mat_idx=MAT_C_MATTE, outline=0.9)
    g.rings([(0, -.08, 2.40, .54, .52), (0, -.08, 2.66, .48, .46), (0, -.08, 2.86, .28, .28)],
            [dark, iron, dark], 'Head', n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.95, quad_cap=True)
    add_box(g, (0, -.46, 2.40), (.78, .18, .18), ivory, 'Head', MAT_C_METAL, bevel=0.02)
    add_box(g, (0, -.56, 2.40), (.56, .06, .06), gold, 'Head', MAT_C_GLASS, bevel=0.008, outline=0.2)

    # Massive Back-Mounted Timber & Iron Sluice Gate Frame + Brass Hoist Rings!
    for s in (-1, 1):
        add_box(g, (s * .72, .42, 1.88), (.30, .40, 1.98), stone, 'Chest', MAT_C_MATTE, bevel=0.03)
        hoop(g, (s * .70, .18, 2.68), .22, .065, .04, gold, 'Chest', n=24, mat_idx=MAT_C_METAL, outline=0.75)
    for bar in range(4):
        add_box(g, (0, .46, 1.15 + bar * .36), (1.42, .34, .18), ivory, 'Chest', MAT_C_LEATHER, bevel=0.02)

    # Heavy Golem Legs & Arms + Reinforced Tower Shield on Left Arm!
    for s, side in [(-1, 'R'), (1, 'L')]:
        leg, arm = 'Leg.' + side, 'Arm.' + side
        g.sweep_tube([(s * .34, .04, .95), (s * .42, -.02, .24)], [.24, .18], dark, leg,
                     n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.9)
        g.rings([(s * .42, -.08, 0.0, .26, .34), (s * .42, -.06, .16, .25, .32), (s * .42, 0, .28, .19, .21)],
                [dark, moss, dark], leg, n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.9, quad_cap=True)
        g.sweep_tube([(s * .68, 0, 2.00), (s * .96, -.12, 1.62), (s * 1.04, -.26, 1.24)],
                     [.22, .18, .16], [moss, dark, moss], arm, n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.9)
        g.oval((s * 1.04, -.28, 1.20), (.24, .24, .22), ivory, arm, n=16, steps=8, mat_idx=MAT_C_METAL, outline=0.8)
        if s > 0:
            # Giant Armored Sluice Tower Shield on Left Arm!
            add_box(g, (s * 1.16, -.44, 1.38), (.76, .26, 1.34), dark, arm, MAT_C_METAL, bevel=0.035)
            add_box(g, (s * 1.16, -.59, 1.38), (.54, .08, .98), ivory, arm, MAT_C_LEATHER, bevel=0.02)
            g.oval((s * 1.16, -.66, 1.38), (.16, .08, .18), gold, arm, n=16, steps=7, mat_idx=MAT_C_METAL, outline=0.5)

    obj = g.build('SluiceGatekeeperMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=2048, ao_samples=14, name_prefix='SluiceGatekeeper')
    biped_boss_motion(rig)
    save_boss('gatekeeper', rig)


# ---- 4. Region 4 Snow Boss: Frost-Spool Seamstress ----

def seamstress():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, 1.05), (0, 0, 1.65), 'Root'),
        ('Chest', (0, 0, 1.65), (0, 0, 2.25), 'Body'),
        ('Head', (0, -.04, 2.25), (0, -.04, 2.95), 'Chest'),
    ]
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.extend([
            ('Arm.' + side, (s * .48, 0, 2.02), (s * .80, -.24, 1.36), 'Chest'),
            ('Leg.' + side, (s * .26, 0, .92), (s * .32, 0, .12), 'Body'),
        ])

    rig = armature('FrostSeamstress', bones)
    ms = creature_mat_specs('FrostSeamstress')
    g = Geometry()

    ice = '8db4c6'
    slate = '465e7a'
    ivory = 'f3ead7'
    cloak = '78829d'
    aqua = 'a2f4f4'
    gold = 'f0cf7b'

    # Flowing Winter Cloak Skirt & Tailored Bodice
    g.rings([
        (0, .06, .46, .78, .66), (0, .05, .96, .62, .52), (0, .03, 1.48, .48, .40),
        (0, .02, 1.92, .52, .40), (0, .01, 2.18, .38, .32), (0, .00, 2.28, .22, .20),
    ], [slate, cloak, cloak, ice, cloak, ivory],
       lambda p: normalize_weights({'Body': 1.0 - smoothstep(1.45, 1.85, p[2]),
                                    'Chest': smoothstep(1.45, 1.85, p[2])}),
       n=32, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True)

    # Glowing Frost-Gold Zigzag Stitches across front bodice!
    for k in range(5):
        a = Vector((-.30 + k * .14, -.48, 1.12 + k * .08))
        b = a + Vector((.13, 0, .10))
        g.sweep_tube([a, b], [.026, .026], aqua, 'Chest', n=8, subdiv=1, mat_idx=MAT_C_GLASS, outline=0.35)

    # Frost Face + Wide Snow-Rimmed Bonnet Hat!
    g.oval((0, -.06, 2.40), (.42, .38, .42), ice, 'Head', n=26, steps=12, mat_idx=MAT_C_MATTE, outline=0.9)
    add_eye_pair(g, .19, -.34, 2.44, .085, .075, .095, aqua, 'Head', socket_col='263448')
    g.rings([
        (0, -.02, 2.70, .48, .48), (0, -.02, 2.68, .92, .88), (0, -.02, 2.78, .88, .84),
        (0, -.02, 2.94, .46, .46), (0, -.02, 3.16, .22, .22),
    ], [ivory, slate, slate, cloak, ivory], 'Head', n=32,
       cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95, quad_cap=True)

    # Twin Giant Golden Thread Spools mounted on Back Shoulders + Giant Silver Needle!
    for s in (-1, 1):
        a = (s * .58, .36, 1.38)
        b = (s * .76, .38, 2.02)
        g.sweep_tube([a, b], [.26, .26], aqua, 'Chest', n=20, subdiv=2, mat_idx=MAT_C_GLASS, outline=0.75)
        g.oval(a, (.34, .32, .11), ivory, 'Chest', n=20, steps=7, mat_idx=MAT_C_LEATHER, outline=0.75)
        g.oval(b, (.34, .32, .11), ivory, 'Chest', n=20, steps=7, mat_idx=MAT_C_LEATHER, outline=0.75)
    # Giant Silver Needle slung diagonally across back
    g.sweep_tube([(.40, .28, 1.32), (.88, .52, 3.18)], [.055, .008], ivory, 'Chest',
                 n=12, subdiv=2, mat_idx=MAT_C_METAL, outline=0.8)
    hoop(g, (-.52, .42, 2.44), .17, .042, .025, aqua, 'Chest', n=20, mat_idx=MAT_C_GLASS, outline=0.6)

    # Boots, Arms & Giant Sewing-Needle Lance in Right Hand!
    for s, side in [(-1, 'R'), (1, 'L')]:
        leg, arm = 'Leg.' + side, 'Arm.' + side
        g.sweep_tube([(s * .26, .04, .90), (s * .32, -.02, .22)], [.18, .14], slate, leg,
                     n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85)
        g.rings([(s * .32, -.08, 0.0, .22, .30), (s * .32, -.06, .14, .22, .28), (s * .32, 0, .25, .15, .17)],
                [slate, ice, slate], leg, n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
        g.sweep_tube([(s * .46, 0, 2.00), (s * .72, -.12, 1.66), (s * .80, -.24, 1.36)],
                     [.16, .14, .12], [ice, cloak, ivory], arm, n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85)
        g.oval((s * .80, -.26, 1.32), (.16, .18, .17), ivory, arm, n=14, steps=7, mat_idx=MAT_C_LEATHER, outline=0.7)
        if s < 0:
            # Giant Gleaming Silver Needle Spear held in Right Hand!
            g.sweep_tube([(s * .80, -.26, .82), (s * .80, -.26, 2.35), (s * .80, -.26, 3.22)],
                         [.065, .072, .008], [slate, ivory, 'ffffff'], arm, n=14, subdiv=2, mat_idx=MAT_C_METAL, outline=0.85)
            hoop(g, (s * .80, -.26, 1.05), .12, .035, .02, gold, arm, n=18, mat_idx=MAT_C_METAL, outline=0.5)

    obj = g.build('FrostSeamstressMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=2048, ao_samples=14, name_prefix='FrostSeamstress')
    biped_boss_motion(rig)
    save_boss('seamstress', rig)


# ---- 5. Region 5 Volcano Boss: Bellows-Furnace Titan ----

def furnace():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, 1.00), (0, 0, 1.68), 'Root'),
        ('Chest', (0, 0, 1.68), (0, 0, 2.32), 'Body'),
        ('Head', (0, -.06, 2.32), (0, -.06, 2.86), 'Chest'),
    ]
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.extend([
            ('Arm.' + side, (s * .72, 0, 2.06), (s * 1.10, -.26, 1.24), 'Chest'),
            ('Leg.' + side, (s * .36, 0, .96), (s * .42, 0, .14), 'Body'),
        ])
    bones.append(('Wheel.L', (1.02, -.02, 1.72), (1.02, -.25, 1.72), 'Arm.L'))

    rig = armature('BellowsFurnace', bones)
    ms = creature_mat_specs('BellowsFurnace')
    g = Geometry()

    iron = '443e4c'
    rust = '8d5d5d'
    copper = 'b06147'
    ivory = 'dec59e'
    ember = 'ffab5a'
    ember_hi = 'ffe898'

    # Colossal Iron-Riveted Furnace Torso!
    g.rings([
        (0, .06, .88, .72, .56), (0, .04, 1.42, .86, .64), (0, .02, 1.98, .88, .66), (0, .02, 2.28, .64, .50),
    ], [iron, copper, rust, iron],
       lambda p: normalize_weights({'Body': 1.0 - smoothstep(1.45, 1.85, p[2]),
                                    'Chest': smoothstep(1.45, 1.85, p[2])}),
       n=30, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.95, quad_cap=True)

    # Glowing Circular Iron-Ringed Molten Furnace Core on Chest!
    add_box(g, (0, -.56, 1.56), (.88, .28, .72), iron, 'Chest', MAT_C_METAL, bevel=0.03)
    hoop(g, (0, -.72, 1.56), .46, .09, .06, ivory, 'Chest', n=28, mat_idx=MAT_C_METAL, outline=0.8)
    for k in range(3):
        add_box(g, ((k - 1) * .21, -.71, 1.56), (.11, .08, .44), ember_hi if k == 1 else ember,
                'Chest', MAT_C_GLASS, bevel=0.015, outline=0.25)

    # Accordion Leather Bellows on Both Flanks + Twin Tall Smokestacks!
    for s in (-1, 1):
        for n_b in range(4):
            g.oval((s * .76, .18, 1.06 + n_b * .18), (.40, .48, .11), ivory if n_b % 2 else iron,
                   'Chest', n=18, steps=7, mat_idx=MAT_C_LEATHER if n_b % 2 else MAT_C_METAL, outline=0.7)
        add_box(g, (s * .64, .32, 2.12), (.44, .50, .24), copper, 'Chest', MAT_C_METAL, bevel=0.03)
        # Tall iron smokestack chimneys behind shoulders
        g.sweep_tube([(s * .44, .28, 1.82), (s * .56, .34, 2.86)], [.24, .20], [iron, iron],
                     'Chest', n=16, subdiv=2, mat_idx=MAT_C_METAL, outline=0.9)
        g.rings([(s * .56, .34, 2.84, .25, .25), (s * .56, .34, 2.94, .22, .22)],
                copper, 'Chest', n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65, quad_cap=True)

    # Armored Iron Head with Glowing Magma Eyes!
    g.oval((0, -.08, 2.44), (.48, .42, .46), rust, 'Head', n=24, steps=10, mat_idx=MAT_C_METAL, outline=0.95)
    add_eye_pair(g, .21, -.42, 2.48, .095, .08, .105, ember_hi, 'Head', socket_col='26202c')

    # Heavy Forged Legs, Arms & Massive Iron Flywheel Shield on Left Arm!
    for s, side in [(-1, 'R'), (1, 'L')]:
        leg, arm = 'Leg.' + side, 'Arm.' + side
        g.sweep_tube([(s * .36, .04, .95), (s * .44, -.02, .24)], [.25, .19], iron, leg,
                     n=14, subdiv=2, mat_idx=MAT_C_METAL, outline=0.9)
        g.rings([(s * .44, -.08, 0.0, .27, .35), (s * .44, -.06, .16, .26, .33), (s * .44, 0, .28, .20, .22)],
                [iron, rust, iron], leg, n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9, quad_cap=True)
        g.sweep_tube([(s * .72, 0, 2.04), (s * 1.00, -.12, 1.64), (s * 1.10, -.26, 1.24)],
                     [.23, .19, .17], [rust, iron, rust], arm, n=14, subdiv=2, mat_idx=MAT_C_METAL, outline=0.9)
        g.oval((s * 1.10, -.28, 1.20), (.26, .26, .24), ivory, arm, n=16, steps=8, mat_idx=MAT_C_METAL, outline=0.8)
    # Massive Iron Flywheel on Left Arm (Wheel.L!)
    wx, wy, wz = 1.02, -.02, 1.72
    hoop_x(g, (wx, wy, wz), .84, .14, .10, ivory, 'Wheel.L', n=32, mat_idx=MAT_C_METAL, outline=0.95)
    hoop_x(g, (wx, wy, wz), .72, .08, .07, iron, 'Wheel.L', n=32, mat_idx=MAT_C_METAL, outline=0.75)
    for i in range(8):
        a = TAU * i / 8.0
        g.sweep_tube([(wx, wy, wz), (wx, wy + cos(a) * .70, wz + sin(a) * .70)],
                     [.06, .05], rust, 'Wheel.L', n=8, subdiv=1, mat_idx=MAT_C_METAL, outline=0.55)
    g.oval((wx + .10, wy, wz), (.10, .18, .18), ember, 'Wheel.L', n=14, steps=6, mat_idx=MAT_C_GLASS, outline=0.5)

    obj = g.build('BellowsFurnaceMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=2048, ao_samples=14, name_prefix='BellowsFurnace')
    biped_boss_motion(rig, ['Wheel.L'])
    save_boss('furnace', rig)


if __name__ == '__main__':
    for fn in (camel, coachman, gatekeeper, seamstress, furnace):
        fn()
