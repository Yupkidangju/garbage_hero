"""Build the benchmark-quality anime stylized playable repairer.

Run Blender in background with:
  blender -b --factory-startup --python-exit-code 1 --python art/blender/hero.py

Hybrid pipeline:
  1. Continuous sculpted quad body/limbs + anatomical joint loops + 5-fingered gloves
  2. Sculpted anime head with custom smoothed facial normals + 4x supersampled 2K painted eyes/face
  3. Multi-layered smooth curved hair locks + beveled brass goggles + curved cloth apron/scarf
  4. Non-overlapping UV atlas (dedicated high-res face patch) + Cycles 2K AO/Albedo/ORM bake
  5. Multi-material PBR/cel slots + smooth 2-4 bone skinning + refined 18 animation clips
"""
import sys
from math import pi, cos, sin, atan2, sqrt, exp
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import numpy as np
from mathutils import Vector, Euler, Matrix

from model_tools import (
    TAU, Geometry, armature, action, save, reset,
    lerp_hex, smoothstep, normalize_weights, blend_weights,
    stylized_material, surface_material,
    apply_face_normal_smoothing, smart_unwrap_with_reserved_face,
    bake_ao_and_albedo_atlas, clear_paint_rgb_keep_alpha,
)
import hero_arsenal
from anime_face import (
    FACE_UV_BOX, FACE_PRESETS,
    head_surface_point, skull_offset_point, build_anime_head, make_face_painter,
)

# Palette (enriched anime tones anchored to designs.md)
INK = '222537'
NAVY = '2d3e4f'
NAVY_DARK = '1e2a38'
BLUE = '466073'
LEATHER = '784431'
LEATHER_DARK = '4e2c21'
LEATHER_HI = '9b5c43'
SEAM = 'ffd194'
CLOTH = 'd96b38'
CLOTH_HI = 'ff9e57'
CLOTH_SH = '9e452b'
SCARF = '28a89f'
SCARF_SH = '1b7473'
AQUA = '7fe8cb'
HAIR_ROOT = '25273e'
HAIR = '373959'
STRAND = '53537b'
SHINE = '8f8ab5'
SKIN = 'f4cbb0'
SKIN_SH = 'dfa387'
BLUSH = 'e88c7e'
BRASS = 'f0b854'
BRASS_SH = 'b57d2c'
STEEL = 'bccdc8'
STEEL_SH = '738987'
SILVER = 'f2f7df'
GLASS_DARK = '124a52'
GLASS_MID = '248088'
GLASS_HI = '6ad4ce'
SIGN_RED = 'b54838'
SIGN_ARROW = 'ffe4a6'

# Material slot indices on RepairerMesh
MAT_FACE = 0
MAT_SKIN = 1
MAT_HAIR = 2
MAT_FABRIC = 3
MAT_LEATHER = 4
MAT_METAL = 5
MAT_GLASS = 6

# Weapon socket geometry contract (preserved for hero_equipment.gd & hero_arsenal.py)
grip = Vector((-.338, -.049, .765))
blade_dir = Vector((-.58, -.72, .34)).normalized()
blade_w = (Vector((0, 0, 1)) - blade_dir * blade_dir.z).normalized()
blade_n = blade_dir.cross(blade_w).normalized()


def sword(x, w=0.0, n=0.0):
    return grip + blade_dir * x + blade_w * w + blade_n * n


def skeleton():
    """Preserves all 27 legacy bone names + adds 11 auxiliary deform bones for natural motion."""
    bones = [
        ('Root', (0, 0, 0), (0, 0, .17), None),
        ('Pelvis', (0, 0, .72), (0, 0, .89), 'Root'),
        ('Spine', (0, 0, .89), (0, 0, 1.11), 'Pelvis'),
        ('Chest', (0, 0, 1.11), (0, 0, 1.245), 'Spine'),
        ('Neck', (0, .003, 1.245), (0, .002, 1.305), 'Chest'),
        ('Head', (0, .002, 1.305), (0, .006, 1.625), 'Neck'),
        ('Apron', (0, -.105, .845), (.01, -.132, .685), 'Pelvis'),
        ('ApronTip', (.01, -.132, .685), (.02, -.148, .555), 'Apron'),
        ('Scarf', (0, .085, 1.225), (.085, .145, 1.145), 'Chest'),
        ('ScarfMid', (.085, .145, 1.145), (.155, .195, 1.025), 'Scarf'),
        ('ScarfTip', (.155, .195, 1.025), (.215, .232, .910), 'ScarfMid'),
        ('HairBack', (0, .115, 1.445), (0, .142, 1.300), 'Head'),
        ('HairTuft', (.022, .015, 1.645), (.105, .052, 1.750), 'Head'),
    ]
    for side, s in [('L', 1), ('R', -1)]:
        def add(name, a, b, parent):
            bones.append((name + '.' + side, (s * a[0], a[1], a[2]), (s * b[0], b[1], b[2]), parent))

        add('HairSide', (.132, -.025, 1.455), (.142, -.045, 1.320), 'Head')
        add('Collar', (.025, 0, 1.205), (.178, 0, 1.200), 'Chest')
        add('UpperArm', (.178, 0, 1.200), (.292, .014, .997), 'Collar.' + side)
        add('Forearm', (.292, .014, .997), (.334, -.037, .825), 'UpperArm.' + side)
        add('ArmTwist', (.316, -.014, .902), (.334, -.037, .825), 'Forearm.' + side)
        add('Hand', (.334, -.037, .825), (.338, -.055, .735), 'Forearm.' + side)
        add('Fingers', (.338, -.055, .770), (.338, -.072, .720), 'Hand.' + side)
        add('Thigh', (.104, 0, .745), (.115, -.016, .432), 'Pelvis')
        add('Shin', (.115, -.016, .432), (.122, .008, .138), 'Thigh.' + side)
        add('Foot', (.122, .008, .138), (.122, -.120, .048), 'Shin.' + side)
        add('Toe', (.122, -.115, .036), (.122, -.180, .026), 'Foot.' + side)

    nock = grip + Vector((0, .21, 0))
    bones.extend([
        ('WeaponGrip', grip, sword(.10), 'Hand.R'),
        ('BowNock', nock, nock + Vector((0, .1, 0)), 'WeaponGrip'),
        ('SwordBase', sword(.13), sword(.19), 'WeaponGrip'),
        ('SwordTip', sword(1.04), sword(1.08), 'WeaponGrip'),
    ])
    return armature('Repairer', bones)


# ---- Anatomical Skinning Weight Helpers ----

def torso_weight(p):
    """Smooth multi-bone weighting across Pelvis -> Spine -> Chest -> Collar -> Neck."""
    x, y, z = p[0], p[1], p[2]
    w = {}
    t_sp = smoothstep(.78, .94, z)
    t_ch = smoothstep(1.03, 1.18, z)
    t_nk = smoothstep(1.23, 1.30, z)
    w_pelvis = 1.0 - t_sp
    w_spine = t_sp * (1.0 - t_ch)
    w_chest = t_ch * (1.0 - t_nk)
    w_neck = t_nk

    # Blend outer shoulder zone into Collar.L / Collar.R so arms lift shoulders naturally!
    if z > 1.10 and abs(x) > 0.085:
        side = 'L' if x > 0 else 'R'
        t_col = smoothstep(0.085, 0.165, abs(x)) * smoothstep(1.10, 1.19, z) * (1.0 - smoothstep(1.25, 1.31, z))
        col_share = 0.65 * t_col
        w['Collar.' + side] = col_share
        scale = 1.0 - col_share
        w_pelvis *= scale
        w_spine *= scale
        w_chest *= scale
        w_neck *= scale

    w['Pelvis'] = w_pelvis
    w['Spine'] = w_spine
    w['Chest'] = w_chest
    w['Neck'] = w_neck
    return normalize_weights(w)


def leg_weight(side):
    thigh, shin, foot, toe = 'Thigh.' + side, 'Shin.' + side, 'Foot.' + side, 'Toe.' + side

    def fn(p):
        x, y, z = p[0], p[1], p[2]
        # Smooth hip -> thigh -> knee -> shin -> ankle -> foot -> toe
        t_hip = smoothstep(.78, .66, z)
        t_knee = smoothstep(.49, .38, z)
        t_ank = smoothstep(.185, .105, z)
        w_pel = 1.0 - t_hip
        w_th = t_hip * (1.0 - t_knee)
        w_sh = t_hip * t_knee * (1.0 - t_ank)
        w_ft = t_hip * t_knee * t_ank
        w_toe = 0.0
        if z < .095 and y < -.085:
            t_toe = smoothstep(-.085, -.135, y) * (1.0 - smoothstep(.055, .095, z))
            w_toe = w_ft * t_toe
            w_ft *= (1.0 - t_toe)
        return normalize_weights({'Pelvis': w_pel, thigh: w_th, shin: w_sh, foot: w_ft, toe: w_toe})

    return fn


def arm_weight(side, s):
    col = 'Collar.' + side
    ua = 'UpperArm.' + side
    fa = 'Forearm.' + side
    tw = 'ArmTwist.' + side
    hd = 'Hand.' + side

    sh_pos = Vector((s * .178, 0.0, 1.200))
    el_pos = Vector((s * .292, .014, .997))
    wr_pos = Vector((s * .334, -.037, .825))

    def fn(p):
        pv = Vector(p)
        # Parameter along upper arm (0 at shoulder -> 1 at elbow)
        u_seg = el_pos - sh_pos
        u_t = max(0.0, min(1.0, (pv - sh_pos).dot(u_seg) / max(1e-6, u_seg.length_squared)))
        # Parameter along forearm (0 at elbow -> 1 at wrist)
        f_seg = wr_pos - el_pos
        f_t = max(0.0, min(1.0, (pv - el_pos).dot(f_seg) / max(1e-6, f_seg.length_squared)))

        if pv.z > 1.15 and abs(pv.x) < 0.215:
            t_sh = smoothstep(0.140, 0.210, abs(pv.x))
            return normalize_weights({'Chest': (1.0 - t_sh) * 0.45, col: (1.0 - t_sh) * 0.55, ua: t_sh})

        if u_t < 0.78:
            t_col = 1.0 - smoothstep(0.0, 0.28, u_t)
            return normalize_weights({col: 0.45 * t_col, ua: 1.0 - 0.45 * t_col})
        elif f_t < 0.22:
            # Smooth elbow bend zone
            t_el = smoothstep(1.045, .955, pv.z)
            return normalize_weights({ua: 1.0 - t_el, fa: t_el})
        elif f_t < 0.84:
            # Progressive forearm -> ArmTwist distribution
            t_tw = smoothstep(0.25, 0.85, f_t)
            return normalize_weights({fa: 1.0 - 0.65 * t_tw, tw: 0.65 * t_tw})
        else:
            # Smooth wrist blend
            t_wr = smoothstep(0.82, 0.99, f_t)
            return normalize_weights({fa: 0.35 * (1.0 - t_wr), tw: 0.65 * (1.0 - t_wr), hd: t_wr})

    return fn


def apron_weight(p):
    z = p[2]
    if z > .86:
        return torso_weight(p)
    t_ap = smoothstep(.86, .79, z)
    t_tip = smoothstep(.69, .59, z)
    w_pel = 1.0 - t_ap
    w_ap = t_ap * (1.0 - t_tip)
    w_tip = t_ap * t_tip
    return normalize_weights({'Pelvis': w_pel, 'Apron': w_ap, 'ApronTip': w_tip})


def scarf_tail_weight(t_frac):
    """Smooth 3-bone chain weight along the flowing scarf tails."""
    t1 = smoothstep(0.02, 0.28, t_frac)
    t2 = smoothstep(0.32, 0.65, t_frac)
    t3 = smoothstep(0.65, 0.95, t_frac)
    return normalize_weights({
        'Chest': 1.0 - t1,
        'Scarf': t1 * (1.0 - t2),
        'ScarfMid': t1 * t2 * (1.0 - t3),
        'ScarfTip': t1 * t2 * t3,
    })


# ---- 1. Sculpted Continuous Torso, Neck, Legs, Boots, Arms & 5-Fingered Gloves ----

def build_body_and_outfit(g):
    # A. Continuous sculpted torso & tunic + pelvis + smooth neck (NO flat caps exposed)
    # Cross-section shape helper: anatomically contoured rounded torso
    def torso_ring(z, rx, ry, y_off=0.0, chest_bump=0.0, back_pinch=0.0, n=32):
        pts = []
        for i in range(n):
            a = TAU * i / n
            ca, sa = cos(a), sin(a)
            # Slightly squared-athletic shoulders & chest, gentle spine groove at back (sa > 0)
            r_mod = 1.0 + 0.05 * cos(2.0 * a) - back_pinch * max(0.0, sa) ** 4
            y_chest = -chest_bump * max(0.0, -sa) ** 2 * (0.4 + 0.6 * cos(2.0 * a))
            px = rx * ca * r_mod
            py = y_off + ry * sa * r_mod + y_chest
            pts.append((px, py, z))
        return pts

    # Pelvis/trouser upper base (navy) -> waist -> orange mechanic tunic -> rolled collar opening
    pelvis_levels = [
        # (z, rx, ry, y_off, chest_bump, back_pinch, tone)
        (.675, .112, .086, .004, 0.0, 0.04, NAVY_DARK),
        (.725, .148, .106, .003, 0.0, 0.04, NAVY),
        (.785, .154, .112, .002, 0.0, 0.03, NAVY),
        (.835, .142, .105, .001, 0.0, 0.03, BLUE),
    ]
    g.loft(
        [torso_ring(z, rx, ry, yo, cb, bp) for z, rx, ry, yo, cb, bp, _ in pelvis_levels],
        [t for *_, t in pelvis_levels],
        torso_weight, smooth=True, cap_start=True, cap_end=False,
        mat_idx=MAT_FABRIC, outline=1.0, group='trousers', quad_cap=True,
    )

    tunic_levels = [
        (.825, .143, .106, .001, 0.000, 0.02, CLOTH_SH),
        (.885, .129, .098, .000, 0.002, 0.03, CLOTH),
        (.955, .134, .102, .000, 0.006, 0.03, CLOTH),
        (1.035, .152, .112, -.002, 0.012, 0.04, CLOTH),
        (1.115, .172, .118, -.002, 0.014, 0.04, CLOTH_HI),
        (1.185, .182, .114, .002, 0.006, 0.03, CLOTH_HI),
        (1.225, .148, .096, .004, 0.000, 0.02, CLOTH),
        (1.252, .080, .072, .004, 0.000, 0.00, CLOTH_SH),
    ]
    g.loft(
        [torso_ring(z, rx, ry, yo, cb, bp) for z, rx, ry, yo, cb, bp, _ in tunic_levels],
        [t for *_, t in tunic_levels],
        torso_weight, smooth=True, cap_start=True, cap_end=True,
        mat_idx=MAT_FABRIC, outline=1.0, group='tunic', quad_cap=True,
    )

    # Sleek figure neck cleanly tucked under jaw (no giraffe elongation!)
    neck_levels = [
        (0.0, .005, 1.220, .054, .052, SKIN_SH),
        (0.0, .004, 1.258, .048, .047, SKIN_SH),
        (0.0, .003, 1.298, .046, .046, SKIN),
        (0.0, .004, 1.345, .050, .049, SKIN),
    ]
    g.rings(
        [(x, y, z, rx, ry) for x, y, z, rx, ry, _ in neck_levels],
        [t for *_, t in neck_levels],
        lambda p: normalize_weights({
            'Chest': 1.0 - smoothstep(1.230, 1.270, p[2]),
            'Neck': smoothstep(1.230, 1.270, p[2]) * (1.0 - smoothstep(1.295, 1.335, p[2])),
            'Head': smoothstep(1.295, 1.335, p[2]),
        }),
        n=24, cap_start=True, cap_end=True, mat_idx=MAT_SKIN, outline=0.60, group='neck', quad_cap=True,
    )

    # B. Continuous sculpted legs (tucked smoothly into pelvis -> sculpted thigh/knee/calf -> boots)
    for s, side in [(1, 'L'), (-1, 'R')]:
        lw = leg_weight(side)

        def leg_ring(cx, cy, z, rx, ry, calf_back=0.0, knee_front=0.0, n=24):
            pts = []
            for i in range(n):
                a = TAU * i / n
                ca, sa = cos(a), sin(a)
                # Subtle front knee fullness (-Y) and rear calf curve (+Y)
                py = cy + ry * sa + calf_back * max(0.0, sa) ** 2 - knee_front * max(0.0, -sa) ** 2
                px = cx + rx * ca
                pts.append((px, py, z))
            return pts

        # Upper hip tucked cleanly inside pelvis (no flat exposed hip cap!)
        trouser_spec = [
            (s * .078, .002, .775, .084, .088, 0.000, 0.000, NAVY_DARK),
            (s * .096, .002, .715, .089, .088, 0.006, 0.002, NAVY),
            (s * .104, .000, .625, .085, .083, 0.006, 0.003, BLUE),
            (s * .109, -.006, .525, .073, .071, 0.004, 0.005, NAVY),
            (s * .114, -.013, .455, .062, .060, 0.002, 0.008, BLUE),   # upper knee loop
            (s * .115, -.015, .428, .058, .058, 0.000, 0.009, NAVY),   # mid knee loop
            (s * .116, -.010, .395, .057, .057, 0.004, 0.004, NAVY),   # lower knee loop
            (s * .118, .004, .340, .056, .058, 0.010, 0.000, NAVY_DARK),
            (s * .120, .007, .285, .048, .049, 0.005, 0.000, NAVY_DARK),  # tucked inside boot cuff
        ]
        g.loft(
            [leg_ring(cx, cy, z, rx, ry, cb, kf) for cx, cy, z, rx, ry, cb, kf, _ in trouser_spec],
            [t for *_, t in trouser_spec],
            lw, smooth=True, cap_start=True, cap_end=True,
            mat_idx=MAT_FABRIC, outline=1.0, group='trousers', quad_cap=True,
        )

        # C. Sculpted Stylized Work Boots (thick lug sole + welt + rounded toe + laced vamp + cuff)
        def boot_ring(cx, cy, z, rx, ry_front, ry_back, toe_round=0.14, n=26):
            pts = []
            for i in range(n):
                a = TAU * i / n
                ca, sa = cos(a), sin(a)
                ry = ry_front if sa < 0 else ry_back
                # Wider rounded toe box in front (-Y), tapered firm heel in back (+Y)
                width_mod = (1.0 + toe_round * max(0.0, -sa)) * (1.0 - 0.14 * max(0.0, sa))
                px = cx + rx * ca * width_mod
                py = cy + ry * sa
                pts.append((px, py, z))
            return pts

        cx = s * .122
        # Dark rubber lug sole + welt
        sole_spec = [
            (cx, -.044, .000, .064, .118, .096, .14, INK),
            (cx, -.044, .016, .068, .122, .100, .15, INK),
            (cx, -.044, .034, .068, .122, .100, .15, LEATHER_DARK),
            (cx, -.042, .042, .064, .116, .095, .14, SEAM),  # subtle welt stitch rim
        ]
        g.loft(
            [boot_ring(x, y, z, rx, rf, rb, tr) for x, y, z, rx, rf, rb, tr, _ in sole_spec],
            [t for *_, t in sole_spec],
            lw, smooth=True, cap_start=True, cap_end=True,
            mat_idx=MAT_LEATHER, outline=1.0, group='boots', quad_cap=True,
        )

        # Boot upper (toe box -> instep -> ankle -> shin shaft -> folded leather cuff)
        upper_spec = [
            (cx, -.041, .040, .063, .114, .093, .13, LEATHER_DARK),
            (cx, -.038, .072, .062, .110, .086, .11, LEATHER),
            (cx, -.026, .108, .057, .088, .074, .06, LEATHER_HI),
            (cx, -.005, .148, .053, .062, .060, .02, LEATHER),
            (cx, .005, .210, .058, .060, .062, .00, LEATHER),
            (cx, .006, .275, .063, .065, .066, .00, LEATHER_HI),
            (cx, .005, .312, .069, .070, .070, .00, SEAM),      # cream cuff trim band
            (cx, .005, .336, .068, .069, .069, .00, LEATHER),   # rolled top edge
            (cx, .006, .326, .055, .056, .056, .00, LEATHER_DARK),  # inner collar tuck
        ]
        g.loft(
            [boot_ring(x, y, z, rx, rf, rb, tr) for x, y, z, rx, rf, rb, tr, _ in upper_spec],
            [t for *_, t in upper_spec],
            lw, smooth=True, cap_start=True, cap_end=True,
            mat_idx=MAT_LEATHER, outline=1.0, group='boots', quad_cap=True,
        )

        # Boot shin guard strap + front leather laces & brass eyelets
        g.sweep_tube(
            [(cx - .046, -.058, .225), (cx, -.068, .218), (cx + .046, -.058, .225)],
            [.008, .010, .008], LEATHER_DARK, lw, n=10, subdiv=2, mat_idx=MAT_LEATHER, outline=0.6, group='boots',
        )
        for z_l, y_l, hw in [(.096, -.096, .032), (.124, -.074, .030), (.154, -.060, .028)]:
            g.sweep_tube(
                [(cx - hw, y_l + .006, z_l), (cx, y_l - .005, z_l + .004), (cx + hw, y_l + .006, z_l)],
                .0055, SEAM, lw, n=8, subdiv=2, mat_idx=MAT_LEATHER, outline=0.35, group='boots',
            )
            for es in (-1, 1):
                g.oval((cx + es * hw, y_l + .003, z_l), (.007, .005, .007), BRASS, lw,
                       n=10, steps=5, mat_idx=MAT_METAL, outline=0.25, group='boots')

        # Boot reinforced toe cap seam line
        g.sweep_tube(
            [(cx - .056, -.092, .055), (cx, -.136, .064), (cx + .056, -.092, .055)],
            .0045, LEATHER_DARK, lw, n=8, subdiv=2, mat_idx=MAT_LEATHER, outline=0.3, group='boots',
        )

    # Contoured stitched leather knee patch on right trouser (follows exact leg surface!)
    kp_grid = []
    lw_r = leg_weight('R')
    for ir in range(6):
        v = ir / 5.0
        z_k = .402 + v * .082
        row = []
        for ic in range(7):
            u = (ic / 6.0) * 2.0 - 1.0  # -1..1 across front knee
            ang = -pi * 0.5 + u * 0.72
            rx_k = .065 - .006 * abs(v - 0.5)
            ry_k = .068 - .005 * abs(v - 0.5)
            # Rounded patch corners via slight pull-in
            corner = max(0.0, abs(u) * abs(v * 2.0 - 1.0) - 0.55)
            ang *= (1.0 - 0.25 * corner)
            px = -.114 + rx_k * cos(ang)
            py = -.014 + ry_k * sin(ang)
            row.append((px, py, z_k))
        kp_grid.append(row)
    g.cloth_sheet(kp_grid, .008, LEATHER, LEATHER_DARK, lw_r, mat_idx=MAT_LEATHER, outline=0.55, group='boots')

    # D. Continuous sculpted arms: tunic sleeves -> rolled cuffs -> anatomical forearms -> 5-fingered gloves!
    for s, side in [(1, 'L'), (-1, 'R')]:
        aw = arm_weight(side, s)
        hd = 'Hand.' + side
        fg = 'Fingers.' + side

        # Upper sleeve flowing organically from deltoid shoulder into rolled cuff
        sh_ctr = Vector((s * .152, .002, 1.192))
        mid_ua = Vector((s * .238, .008, 1.105))
        cuff_top = Vector((s * .276, .012, 1.038))
        cuff_bot = Vector((s * .292, .013, 1.005))

        g.sweep_tube(
            [sh_ctr, Vector((s * .198, .004, 1.162)), mid_ua, cuff_top],
            [.078, .076, .064, .057],
            [CLOTH_HI, CLOTH, CLOTH, CLOTH_SH],
            aw, n=20, subdiv=3, cap_start=True, cap_end=False,
            mat_idx=MAT_FABRIC, outline=1.0, group='sleeves',
        )

        # Thick rolled sleeve cuff (double lip fold!)
        g.sweep_tube(
            [cuff_top + Vector((0, 0, .006)), (cuff_top + cuff_bot) * 0.5, cuff_bot],
            [.063, .066, .060],
            [CLOTH_HI, CLOTH_HI, CLOTH],
            aw, n=20, subdiv=2, cap_start=True, cap_end=True,
            mat_idx=MAT_FABRIC, outline=0.85, group='sleeves',
        )

        # Sculpted bare elbow & forearm (continuous organic skin, NO floating navy ball!)
        el_p = Vector((s * .292, .012, .997))
        fa_mid = Vector((s * .314, -.008, .925))
        wr_p = Vector((s * .334, -.037, .828))
        g.sweep_tube(
            [cuff_top, el_p, fa_mid, wr_p],
            [.048, .044, .043, .036],
            [SKIN_SH, SKIN, SKIN, SKIN_SH],
            aw, n=18, subdiv=3, cap_start=True, cap_end=True,
            mat_idx=MAT_SKIN, outline=0.85, group='arms',
        )

        # Sculpted leather mechanic gauntlet covering lower forearm -> wrist
        gaunt_top = Vector((s * .314, -.007, .930))
        gaunt_mid = Vector((s * .325, -.022, .878))
        gaunt_wr = Vector((s * .335, -.038, .826))
        g.sweep_tube(
            [gaunt_top, gaunt_mid, gaunt_wr],
            [.055, .051, .046],
            [LEATHER_HI, LEATHER, LEATHER_DARK],
            aw, n=18, subdiv=3, cap_start=True, cap_end=False,
            mat_idx=MAT_LEATHER, outline=0.95, group='gloves',
        )
        # Double gauntlet straps with brass/cream trim
        for frac, tone, midx in [(0.14, BRASS if side == 'R' else SEAM, MAT_METAL if side == 'R' else MAT_LEATHER),
                                 (0.68, SEAM, MAT_LEATHER)]:
            p0 = gaunt_top.lerp(gaunt_wr, frac)
            p1 = gaunt_top.lerp(gaunt_wr, frac + 0.14)
            r_s = 0.058 - 0.008 * frac
            g.sweep_tube([p0, p1], [r_s, r_s - 0.001], tone, aw, n=18, subdiv=1,
                         cap_start=True, cap_end=True, mat_idx=midx, outline=0.55, group='gloves')

        # Sculpted Hand Palm + Articulated 5 Gloved Fingers!
        palm_top = Vector((s * .336, -.040, .826))
        palm_mid = Vector((s * .339, -.048, .786))
        palm_knk = Vector((s * .341, -.054, .754))
        g.sweep_tube(
            [palm_top, palm_mid, palm_knk],
            [.042, .047, .044],
            [LEATHER, LEATHER_HI, LEATHER],
            hd, n=16, subdiv=2, cap_start=True, cap_end=True,
            mat_idx=MAT_LEATHER, outline=0.85, group='gloves', aspect=0.78,
            up_hint=(s, 0, 0),
        )
        # Reinforced leather knuckle guard pad
        g.oval((s * .352, -.056, .764), (.020, .036, .022), LEATHER_DARK, hd,
               n=14, steps=6, mat_idx=MAT_LEATHER, outline=0.45, group='gloves')

        # 4 curled fingers (roots embedded cleanly in palm knuckle ridge, natural glove volume!)
        curl = 1.0 if side == 'R' else 0.52
        finger_specs = [
            # (y_off_palm, z_knk, length, radius)
            (-.026, .764, .062, .0135),  # index
            (-.008, .761, .068, .0140),  # middle
            ( .011, .763, .063, .0130),  # ring
            ( .027, .766, .052, .0115),  # pinky
        ]
        for y_off, z_k, flen, frad in finger_specs:
            p0 = Vector((s * .340, -.050 + y_off, z_k))
            p1 = p0 + Vector((s * .005, -.009 * (1.0 - 0.5 * curl), -flen * 0.44))
            p2 = p1 + Vector((-s * .022 * curl, -.004, -flen * 0.34))
            p3 = p2 + Vector((-s * .028 * curl, .002, flen * 0.14 * curl - flen * 0.14 * (1.0 - curl)))

            def f_weight(pt, z_top=z_k, z_bot=z_k - flen * 0.7):
                tf = smoothstep(z_top, z_bot, pt[2])
                return normalize_weights({hd: 1.0 - tf, fg: tf})

            g.sweep_tube([p0, p1, p2, p3], [frad, frad * .94, frad * .86, frad * .74],
                         [LEATHER, LEATHER_HI, LEATHER, LEATHER_DARK],
                         f_weight, n=10, subdiv=2, cap_start=True, cap_end=True,
                         mat_idx=MAT_LEATHER, outline=0.42, group='gloves')

        # Sculpted opposable thumb embedded cleanly into palm heel
        t0 = Vector((s * .322, -.064, .804))
        t1 = Vector((s * .298, -.084, .776))
        t2 = Vector((s * (.300 if side == 'R' else .310), -.080, .748))
        g.sweep_tube([t0, t1, t2], [.018, .0155, .0125], [LEATHER, LEATHER_HI, LEATHER_DARK],
                     hd, n=10, subdiv=2, cap_start=True, cap_end=True,
                     mat_idx=MAT_LEATHER, outline=0.45, group='gloves')

        # Asymmetric shoulder pauldron (L: sleek broad curved steel/navy guard wrapping entire deltoid; R: tailored stitched sleeve cap)
        if side == 'L':
            pw = lambda p: normalize_weights({'Collar.L': 0.38, 'UpperArm.L': 0.62})
            p_grid = []
            for ir in range(9):
                v = ir / 8.0  # collar top -> mid-deltoid
                elev = 1.18 - v * 1.48
                row = []
                for ic in range(13):
                    u = (ic / 12.0) * 2.0 - 1.0
                    az = u * 1.38
                    cx_p, cy_p, cz_p = .174, .003, 1.168
                    r_xy = .094 + .020 * sin(v * pi)
                    r_z = .080
                    px = cx_p + r_xy * cos(elev) * cos(az)
                    py = cy_p + r_xy * cos(elev) * sin(az) * 1.08
                    pz = cz_p + r_z * sin(elev)
                    row.append((px, py, pz))
                p_grid.append(row)
            g.cloth_sheet(
                p_grid, .015,
                lambda r, c, rv, cu: SEAM if (r == 8 or c in (0, 12)) else (BLUE if rv < 0.45 else NAVY),
                NAVY_DARK, pw, mat_idx=MAT_METAL, outline=0.9, group='pauldron',
            )
            # Raised gleaming brass rivets along pauldron rim
            for az_r, el_r in [(-0.62, -0.05), (0.0, -0.10), (0.62, -0.05)]:
                rx_r = .174 + .104 * cos(el_r) * cos(az_r)
                ry_r = .003 + .110 * cos(el_r) * sin(az_r)
                rz_r = 1.168 + .082 * sin(el_r)
                g.oval((rx_r, ry_r, rz_r), (.0095, .0095, .0095), BRASS, pw,
                       n=10, steps=5, mat_idx=MAT_METAL, outline=0.3, group='pauldron')
        else:
            # Right shoulder: clean flush-fitted tunic seam accent
            pw_r = lambda p: normalize_weights({'Collar.R': 0.40, 'UpperArm.R': 0.60})
            g.sweep_tube([
                (-.162, -.066, 1.182),
                (-.178, -.036, 1.212),
                (-.184,  .004, 1.224),
                (-.178,  .042, 1.210),
                (-.162,  .068, 1.182),
            ], [.007, .008, .009, .008, .007], CLOTH_SH, pw_r, n=10, subdiv=2,
                mat_idx=MAT_FABRIC, outline=0.35, group='sleeves')

    # E. Curved Conforming Canvas Repairer Apron (Bib + Draped Asymmetric Skirt + Pockets + Hex Badge)
    # Upper Bib conforming cleanly to chest curve
    bib_grid = []
    for ir in range(8):
        v = ir / 7.0  # 0 = top chest (z=1.155), 1 = waist (z=0.845)
        z = 1.155 - v * .310
        half_w = .102 + v * .038
        row = []
        for ic in range(9):
            u = (ic / 8.0) * 2.0 - 1.0
            x = u * half_w
            # Follow torso curvature smoothly + subtle cloth crease
            base_ry = .118 - .014 * smoothstep(0.0, 1.0, v) + .008 * sin(v * pi)
            y_curve = -sqrt(max(.15, 1.0 - (x / .195) ** 2)) * base_ry - .014
            fold = .003 * cos(u * pi * 2.0) * sin(v * pi)
            row.append((x, y_curve + fold, z))
        bib_grid.append(row)
    g.cloth_sheet(
        bib_grid, .011,
        lambda r, c, rv, cu: BLUE if rv < 0.35 else NAVY,
        NAVY_DARK, torso_weight, mat_idx=MAT_FABRIC, outline=0.85, group='apron',
    )

    # Lower Apron Skirt (asymmetric repairer hem draping naturally over hips/thighs!)
    skirt_grid = []
    for ir in range(9):
        v = ir / 8.0  # 0 = waist belt (z=0.845), 1 = asymmetric bottom hem
        row = []
        for ic in range(11):
            u = (ic / 10.0) * 2.0 - 1.0  # -1 (R) .. +1 (L)
            # Asymmetric bottom hem: slightly longer toward front-left (+0.28)
            z_bot = .575 + .055 * (u - 0.25) ** 2
            z = .848 * (1.0 - v) + z_bot * v
            half_w = .144 + v * .036
            x = u * half_w
            # Flare cleanly outward over thighs + soft realistic fabric drape folds!
            r_flare = .118 + v * .042
            y_base = -sqrt(max(.22, 1.0 - (x / .225) ** 2)) * r_flare - .014
            drape = .006 * sin(u * pi * 2.5 + 0.4) * (v ** 1.3)
            row.append((x, y_base + drape, z))
        skirt_grid.append(row)
    g.cloth_sheet(
        skirt_grid, .012,
        lambda r, c, rv, cu: SEAM if r == 8 else (NAVY if rv < 0.65 else NAVY_DARK),
        NAVY_DARK, apron_weight, mat_idx=MAT_FABRIC, outline=0.95, group='apron',
    )

    # Contrast stitched apron hem piping
    hem_pts = [Vector(p) + Vector((0, -.007, .005)) for p in skirt_grid[-1]]
    g.sweep_tube(hem_pts, .0045, SEAM, apron_weight, n=8, subdiv=1, mat_idx=MAT_FABRIC, outline=0.35, group='apron')

    # Chest pocket + flap + lower hip pocket on apron (curved to match!)
    def pocket_sheet(u0, u1, z0, z1, y_off, wfn, tone):
        grid = []
        for ir in range(4):
            v = ir / 3.0
            z = z0 * (1.0 - v) + z1 * v
            row = []
            for ic in range(5):
                u = u0 * (1.0 - ic / 4.0) + u1 * (ic / 4.0)
                x = u
                y = -sqrt(max(.25, 1.0 - (x / .20) ** 2)) * .128 + y_off - .004 * sin(v * pi)
                row.append((x, y, z))
            grid.append(row)
        g.cloth_sheet(grid, .007, tone, NAVY_DARK, wfn, mat_idx=MAT_FABRIC, outline=0.45, group='apron')

    pocket_sheet(-.078, .026, 1.045, .958, -.016, torso_weight, BLUE)
    g.sweep_tube([(-.076, -.139, 1.036), (-.026, -.144, 1.034), (.024, -.141, 1.036)],
                 .0035, SEAM, torso_weight, n=8, subdiv=1, mat_idx=MAT_FABRIC, outline=0.25, group='apron')
    pocket_sheet(.032, .112, .805, .722, -.026, apron_weight, BLUE)
    g.sweep_tube([(.035, -.146, .798), (.072, -.149, .796), (.108, -.144, .798)],
                 .0035, SEAM, apron_weight, n=8, subdiv=1, mat_idx=MAT_FABRIC, outline=0.25, group='apron')

    # Beveled hexagonal brass repairer guild badge on upper chest
    bx, by, bz = .062, -.129, 1.095
    hex_pts = [(bx + .023 * cos(TAU * k / 6 + pi / 6), by, bz + .023 * sin(TAU * k / 6 + pi / 6)) for k in range(6)]
    g.beveled_plate(hex_pts, (0, -1, 0), .006, .004, .003, BRASS, torso_weight,
                    edge_rgb=BRASS_SH, mat_idx=MAT_METAL, outline=0.45, group='apron')
    hex_in = [(bx + .011 * cos(TAU * k / 6 + pi / 6), by - .005, bz + .011 * sin(TAU * k / 6 + pi / 6)) for k in range(6)]
    g.beveled_plate(hex_in, (0, -1, 0), .003, .002, .001, SCARF, torso_weight,
                    edge_rgb=NAVY, mat_idx=MAT_GLASS, outline=0.2, group='apron')

    # Leather Suspender Straps over shoulders & crossed on back
    for s in (-1, 1):
        # Front strap -> over shoulder -> crossed diagonally across back!
        strap_pts = [
            (s * .096, -.122, 1.132),
            (s * .115, -.104, 1.188),
            (s * .118, -.035, 1.228),
            (s * .112, .052, 1.212),
            (s * .076, .112, 1.130),
            (s * .005, .122, 1.015),
            (-s * .108, .112, .858),
        ]
        g.sweep_tube(strap_pts, [.013, .013, .013, .013, .013, .013, .014],
                     LEATHER, torso_weight, n=10, subdiv=3, aspect=0.45,
                     mat_idx=MAT_LEATHER, outline=0.5, group='straps', up_hint=(0, -1, 0))
        # Brass suspender clasp rivet
        g.oval((s * .096, -.131, 1.132), (.012, .007, .012), BRASS, torso_weight,
               n=12, steps=6, mat_idx=MAT_METAL, outline=0.35, group='straps')

    # Sculpted Utility Belt worn OVER the apron waist + Beveled Brass Buckle + Side Tool Pouch
    g.rings([
        (0, -.006, .816, .163, .134),
        (0, -.007, .843, .167, .139),
        (0, -.006, .870, .163, .134),
    ], [LEATHER_DARK, LEATHER, LEATHER_HI], torso_weight, n=32, cap_start=True, cap_end=True,
        mat_idx=MAT_LEATHER, outline=0.85, group='belt')
    # Beveled brass buckle frame sitting cleanly proud of belt front!
    bk_pts = [(-.036, -.144, .818), (.036, -.144, .818), (.036, -.144, .868), (-.036, -.144, .868)]
    g.beveled_plate(bk_pts, (0, -1, 0), .009, .005, .004, BRASS, 'Pelvis',
                    edge_rgb=BRASS_SH, mat_idx=MAT_METAL, outline=0.5, group='belt')
    bk_in = [(-.020, -.150, .830), (.020, -.150, .830), (.020, -.150, .856), (-.020, -.150, .856)]
    g.beveled_plate(bk_in, (0, -1, 0), .005, .002, .002, LEATHER_DARK, 'Pelvis',
                    mat_idx=MAT_LEATHER, outline=0.2, group='belt')
    # Brass buckle prong pin
    g.sweep_tube([(-.024, -.155, .843), (.012, -.155, .843)], .004, BRASS, 'Pelvis',
                 n=8, subdiv=1, mat_idx=MAT_METAL, outline=0.2, group='belt')

    # Lower back stitched canvas roll + twin leather cinch straps
    g.sweep_tube([(-.135, .124, .885), (0, .134, .885), (.135, .124, .885)],
                 [.046, .048, .046], [NAVY, BLUE, NAVY], 'Pelvis', n=18, subdiv=2,
                 cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.85, group='belt')
    for x_s in (-0.088, 0.088):
        g.sweep_tube([(x_s - .011, .128, .885), (x_s + .011, .128, .885)],
                     .052, LEATHER, 'Pelvis', n=16, subdiv=1, mat_idx=MAT_LEATHER, outline=0.5, group='belt')
        g.oval((x_s, .178, .885), (.011, .006, .011), BRASS, 'Pelvis', n=10, steps=5,
               mat_idx=MAT_METAL, outline=0.3, group='belt')

    # Left-hip leather tool pouch + recognizable wrench & brass-cap screwdriver
    g.oval((.158, -.004, .792), (.054, .064, .068), LEATHER, 'Pelvis', n=18, steps=10,
           mat_idx=MAT_LEATHER, outline=0.85, group='belt')
    # Folded pouch flap
    g.oval((.176, -.026, .824), (.042, .050, .026), LEATHER_HI, 'Pelvis', n=16, steps=8,
           tilt=(0, 0.25, 0), mat_idx=MAT_LEATHER, outline=0.6, group='belt')
    g.oval((.204, -.044, .806), (.008, .006, .008), BRASS, 'Pelvis', n=10, steps=5,
           mat_idx=MAT_METAL, outline=0.3, group='belt')
    # Wrench + chisel handles sticking out of pouch
    g.sweep_tube([(.138, .022, .815), (.154, .036, .935)], [.009, .010], STEEL, 'Pelvis',
                 n=10, subdiv=1, mat_idx=MAT_METAL, outline=0.45, group='belt')
    g.oval((.158, .040, .954), (.022, .009, .019), STEEL, 'Pelvis', n=12, steps=6,
           mat_idx=MAT_METAL, outline=0.45, group='belt')
    g.sweep_tube([(.172, .016, .815), (.192, .026, .925)], [.008, .012], BRASS, 'Pelvis',
                 n=10, subdiv=1, mat_idx=MAT_METAL, outline=0.45, group='belt')

    # F. Sculpted Rolled Teal Scarf Cowl + Twin Flowing Split Scarf Tails
    cowl_levels = [
        (0, -.002, 1.188, .122, .106, SCARF_SH),
        (0, -.010, 1.216, .134, .114, SCARF),
        (0, -.008, 1.246, .126, .106, AQUA),
        (0, -.002, 1.272, .096, .086, SCARF),
        (0, .002, 1.284, .064, .062, SCARF_SH),
    ]
    g.rings(
        [(x, y, z, rx, ry) for x, y, z, rx, ry, _ in cowl_levels],
        [t for *_, t in cowl_levels],
        lambda p: normalize_weights({'Chest': 0.85, 'Neck': 0.15}),
        n=28, cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.95, group='scarf', quad_cap=True,
    )

    # Draped curved front V-scarf fold
    vf_grid = []
    for ir in range(6):
        v = ir / 5.0
        z = 1.228 - v * .118
        hw = .088 * (1.0 - 0.88 * v)
        row = []
        for ic in range(7):
            u = (ic / 6.0) * 2.0 - 1.0
            x = u * hw + .012 * v
            y = -.118 - .022 * (1.0 - u * u) * (1.0 - 0.25 * v) - .006 * sin(v * pi)
            row.append((x, y, z))
        vf_grid.append(row)
    g.cloth_sheet(
        vf_grid, .011,
        lambda r, c, rv, cu: AQUA if rv < 0.35 else SCARF,
        SCARF_SH, 'Chest', mat_idx=MAT_FABRIC, outline=0.8, group='scarf',
    )

    # Twin smooth billowing scarf tails behind shoulders (weighted across 3-bone chain!)
    for tail_i, (sx, len_m, z_drop, wave_phase) in enumerate([(1.0, 1.0, .33, 0.0), (-0.78, 0.78, .26, 1.2)]):
        t_grid = []
        rows_t = 12
        cols_t = 6
        for ir in range(rows_t):
            v = ir / (rows_t - 1)
            # Graceful billowing S-curve behind back
            cx = .028 + sx * (.045 * v + .165 * (v ** 1.25)) * len_m
            cy = .098 + .135 * v + .018 * sin(v * pi * 1.4 + wave_phase)
            cz = 1.222 - z_drop * (v ** 1.12) + .016 * sin(v * pi)
            hw = (.032 + .026 * sin(v * pi * 0.82)) * (1.0 - 0.85 * (v ** 2.2))
            row = []
            for ic in range(cols_t):
                u = (ic / (cols_t - 1)) * 2.0 - 1.0
                # Slight perpendicular spread & twist
                px = cx + u * hw * 0.82
                py = cy - u * hw * 0.32 * sx + .007 * (1.0 - u * u)
                pz = cz + u * hw * 0.35
                row.append((px, py, pz))
            t_grid.append(row)

        def tail_w(p, _z0=1.222, _zd=z_drop):
            tf = max(0.0, min(1.0, (_z0 - p[2]) / max(0.05, _zd)))
            return scarf_tail_weight(tf)

        g.cloth_sheet(
            t_grid, .009,
            lambda r, c, rv, cu: AQUA if (rv < 0.18 or rv > 0.78) else SCARF,
            SCARF_SH, tail_w, mat_idx=MAT_FABRIC, outline=0.85, group='scarf',
        )


# ---- 2. Sculpted Japanese PVC Scale Figure Anime Head (via anime_face.py) ----

HEAD_CENTER = Vector((0.0, .006, 1.438))


def build_head_and_face(g):
    build_anime_head(
        g, HEAD_CENTER,
        mat_face=MAT_FACE, mat_skin=MAT_SKIN, mat_hair=MAT_HAIR, mat_metal=MAT_METAL,
        preset_name='shonen_hero', brass_hex=BRASS, ink_hex=INK, earrings=False,
    )


paint_hero_face = make_face_painter('shonen_hero')


# ---- 3. Sleek Flat Layered Anime Hair Blades (matching reference silhouette!) & Brass Goggles ----

def build_hair_and_goggles(g):
    def skull_offset(theta, v, thick=0.012):
        return skull_offset_point(theta, v, HEAD_CENTER, thick=thick, preset_name='shonen_hero')

    # A. Clean fluffy anime hair volume hugging cranium smoothly (NO bulky sausage gaps!)
    caps = []
    n_u = 48
    n_v = 14
    for j in range(n_v):
        row = []
        for i in range(n_u):
            theta = -pi + TAU * i / n_u
            ct = cos(theta)
            # Clean brow hairline in front (v=0.32), smooth tapered nape in back (v=0.72)
            v_bot = 0.32 * max(0.0, ct) + 0.72 * max(0.0, -ct) + 0.48 * (1.0 - abs(ct))
            vv = 0.02 + (v_bot - 0.02) * (j / (n_v - 1))
            thick = 0.010 + 0.010 * max(0.0, -ct) + 0.005 * sin(j / (n_v - 1) * pi)
            row.append(skull_offset(theta, vv, thick=thick))
        caps.append(row)

    cap_colors = [lerp_hex(HAIR_ROOT, HAIR, j / (n_v - 1)) for j in range(n_v)]

    def hair_cap_w(p):
        if p[1] > 0.04 and p[2] < 1.38:
            t_hb = smoothstep(1.38, 1.29, p[2])
            return normalize_weights({'Head': 1.0 - 0.45 * t_hb, 'HairBack': 0.45 * t_hb})
        return 'Head'

    g.loft(caps, cap_colors, hair_cap_w, smooth=True, cap_start=True, cap_end=False,
           mat_idx=MAT_HAIR, outline=0.85, group='hair', quad_cap=True)

    # B. Clean Flat Layered Back & Nape Hair Blades (matching reference back & side profile!)
    # Sleek tapered nape blades hugging back of head cleanly (thin flat blade thickness 0.005..0.007!)
    for i in range(9):
        th = pi - 1.35 + 2.70 * i / 8.0  # wrap across back from right-rear to left-rear
        if th > pi:
            th -= TAU
        kick = 0.014 if i % 2 == 0 else 0.006
        p0 = skull_offset(th, 0.28, thick=0.014)
        p1 = skull_offset(th, 0.52, thick=0.018)
        p2 = skull_offset(th, 0.72, thick=0.016 + kick * 0.5)
        p3 = skull_offset(th, 0.80, thick=0.012 + kick)
        p3.z = 1.305 + 0.018 * abs(sin(th)) + (0.010 if i % 2 == 1 else 0.0)
        sb = 'HairBack' if cos(th) < -0.35 else ('HairSide.L' if sin(th) > 0 else 'HairSide.R')
        out_v = Vector((sin(th), -cos(th), 0.10)).normalized()
        g.hair_lock(
            [p0, p1, p2, p3],
            widths=[.032, .042, .030, .002],
            thicknesses=[.005, .007, .005, .0015],
            outward_dirs=[out_v] * 4,
            colors=[HAIR_ROOT, HAIR, STRAND if i % 2 == 0 else HAIR, STRAND],
            bone=lambda p, _sb=sb: normalize_weights({'Head': 1.0 - 0.5 * smoothstep(1.40, 1.30, p[2]),
                                                      _sb: 0.5 * smoothstep(1.40, 1.30, p[2])}),
            subdiv=3, mat_idx=MAT_HAIR, outline=0.75, group='hair',
        )

    # Soft fluffy outer silhouette tufts (only 8 clean flat layered tufts — NOT a spiky pineapple!)
    crown_tufts = [
        # (theta, v_root, v_tip, flare, z_lift, width)
        (-1.42, 0.16, 0.44, 0.036,  0.008, .036),
        (-1.82, 0.14, 0.48, 0.042,  0.015, .038),
        (-2.30, 0.12, 0.46, 0.046,  0.022, .040),
        (-2.85, 0.10, 0.44, 0.042,  0.020, .038),
        ( 2.85, 0.10, 0.44, 0.042,  0.020, .038),
        ( 2.30, 0.12, 0.46, 0.046,  0.022, .040),
        ( 1.82, 0.14, 0.48, 0.042,  0.015, .038),
        ( 1.42, 0.16, 0.44, 0.036,  0.008, .036),
    ]
    for i, (th, vr, vt, fl, zl, tw) in enumerate(crown_tufts):
        p0 = skull_offset(th, vr, thick=0.014)
        p1 = skull_offset(th, 0.5 * (vr + vt), thick=0.020 + fl * 0.4)
        p2 = skull_offset(th, vt, thick=0.018 + fl)
        p2.z += zl
        out_v = Vector((sin(th), -cos(th), 0.35)).normalized()
        sb = 'HairBack' if cos(th) < -0.35 else ('HairSide.L' if sin(th) > 0 else 'HairSide.R')
        g.hair_lock(
            [p0, p1, p2],
            widths=[tw * 0.65, tw, .002],
            thicknesses=[.005, .007, .0015],
            outward_dirs=[out_v] * 3,
            colors=[HAIR_ROOT, HAIR if i % 2 == 0 else STRAND, STRAND],
            bone=lambda p, _sb=sb: normalize_weights({'Head': 0.7, _sb: 0.3}),
            subdiv=3, mat_idx=MAT_HAIR, outline=0.78, group='hair',
        )

    # C. Sweeping Flat Layered Front Bangs (matching reference top-left: clean diagonal flow + open eye windows!)
    # Thin flat overlapping hair sheets sweeping softly right-to-left with clean wisps over brow/bridge
    bang_specs = [
        # (th_root, th_tip, z_tip, width, out_push)
        (-0.88, -1.04, 1.384, .034, 0.013),  # right temple framing blade
        (-0.56, -0.78, 1.440, .036, 0.015),  # right outer brow sweep
        (-0.24, -0.48, 1.458, .034, 0.016),  # right brow arch (leaves right eye wide open!)
        ( 0.02, -0.06, 1.420, .024, 0.018),  # slender center wispy lock between eyes!
        ( 0.22,  0.42, 1.460, .034, 0.016),  # left brow arch (leaves left eye wide open!)
        ( 0.52,  0.76, 1.438, .036, 0.015),  # left outer brow sweep
        ( 0.84,  1.02, 1.388, .034, 0.013),  # left temple framing blade
    ]
    for i, (thr, tht, zt, w_b, op) in enumerate(bang_specs):
        thm = 0.45 * thr + 0.55 * tht
        p0 = skull_offset(thr, 0.14, thick=0.012)
        p1 = skull_offset(thm, 0.26, thick=op)
        p2 = skull_offset(0.35 * thm + 0.65 * tht, 0.36, thick=op + 0.002)
        p2.z = zt + 0.030
        p3 = skull_offset(tht, 0.44, thick=op)
        p3.z = zt
        g.hair_lock(
            [p0, p1, p2, p3],
            widths=[w_b * 0.55, w_b, w_b * 0.52, 0.002],
            thicknesses=[.0045, .0065, .0045, .0012],
            outward_dirs=[(sin(tht), -cos(tht), 0.22)] * 4,
            colors=[HAIR_ROOT, HAIR, STRAND if i % 2 == 1 else HAIR, STRAND],
            bone='Head', subdiv=4, mat_idx=MAT_HAIR, outline=0.48, group='hair',
        )

    # Signature Sleek Flat Cheek-Hugging Side Locks (exact reference top-left & bottom-middle look!)
    for s, side in [(1, 'L'), (-1, 'R')]:
        sb = 'HairSide.' + side
        # Forward-curving sleek flat blade in front of ear hugging jawline smoothly!
        ctrl_sb = [
            skull_offset(s * 1.12, 0.24, thick=0.012),
            skull_offset(s * 1.15, 0.44, thick=0.013),
            skull_offset(s * 1.00, 0.64, thick=0.011),
            skull_offset(s * 0.72, 0.76, thick=0.008),
        ]
        g.hair_lock(
            ctrl_sb,
            widths=[.024, .030, .018, .0018],
            thicknesses=[.0045, .0060, .0042, .0012],
            outward_dirs=[(s * 0.86, -0.50, 0.04)] * 4,
            colors=[HAIR_ROOT, HAIR, STRAND, HAIR],
            bone=lambda p, _sb=sb: normalize_weights({'Head': 0.70, _sb: 0.30}),
            subdiv=4, mat_idx=MAT_HAIR, outline=0.62, group='hair',
        )
        # Soft tapered ear-back side tuft (gentle angle, NOT sticking out like horns!)
        ctrl_fl = [
            skull_offset(s * 1.32, 0.28, thick=0.012),
            skull_offset(s * 1.35, 0.50, thick=0.022),
            skull_offset(s * 1.28, 0.68, thick=0.026),
        ]
        g.hair_lock(
            ctrl_fl,
            widths=[.024, .030, .002],
            thicknesses=[.0045, .0060, .0012],
            outward_dirs=[(s * 0.94, -0.28, 0.12)] * 3,
            colors=[HAIR_ROOT, HAIR, STRAND],
            bone=lambda p, _sb=sb: normalize_weights({'Head': 0.65, _sb: 0.35}),
            subdiv=3, mat_idx=MAT_HAIR, outline=0.68, group='hair',
        )

    # Crisp flat anime crown ahoge tuft (sleek & light!)
    g.hair_lock(
        [(.012, .010, 1.592), (.042, .022, 1.648), (.088, .032, 1.674), (.118, .024, 1.654)],
        widths=[.018, .024, .014, .002],
        thicknesses=[.0045, .0060, .0040, .0012],
        outward_dirs=[(.2, -1.0, .4), (.2, -1.0, .5), (.2, -1.0, .2), (.2, -1.0, -.2)],
        colors=[HAIR_ROOT, HAIR, STRAND, SHINE],
        bone=lambda p: normalize_weights({'Head': 1.0 - 0.75 * smoothstep(1.595, 1.655, p[2]),
                                          'HairTuft': 0.75 * smoothstep(1.595, 1.655, p[2])}),
        subdiv=4, mat_idx=MAT_HAIR, outline=0.68, group='hair',
    )

    # D. Refined Mechanical Brass Repairer Goggles tucked cleanly on upper bangs
    strap_pts = []
    for k in range(25):
        t_frac = k / 24.0
        theta = -0.62 - (TAU - 1.24) * t_frac
        if theta < -pi:
            theta += TAU
        ct = cos(theta)
        v_s = 0.21 + 0.12 * max(0.0, -ct)
        strap_pts.append(skull_offset(theta, v_s, thick=0.011))
    g.sweep_tube(strap_pts, .008, LEATHER, 'Head', n=10, subdiv=1, aspect=0.45,
                 mat_idx=MAT_LEATHER, outline=0.45, group='goggles', up_hint=(0, 0, 1))

    g_bridge_c = skull_offset(0.0, 0.19, thick=0.028)
    g.sweep_tube([g_bridge_c + Vector((-.022, .006, -.003)), g_bridge_c, g_bridge_c + Vector((.022, .006, -.003))],
                 [.007, .009, .007], LEATHER_DARK, 'Head', n=10, subdiv=2,
                 mat_idx=MAT_LEATHER, outline=0.38, group='goggles')
    g.oval(g_bridge_c + Vector((0, -.004, 0)), (.010, .005, .007), BRASS, 'Head', n=10, steps=5,
           mat_idx=MAT_METAL, outline=0.25, group='goggles')

    for s in (-1, 1):
        tilt_ang = s * 0.25
        c_dir = Vector((sin(tilt_ang), -cos(tilt_ang), 0.36)).normalized()
        c_up = Vector((0, 0, 1))
        c_right = c_dir.cross(c_up).normalized()
        c_up = c_right.cross(c_dir).normalized()
        g_ctr = skull_offset(s * 0.46, 0.19, thick=0.020)

        def goggle_ring(depth, rx, rz, n=28):
            return [g_ctr + c_dir * depth + c_right * (rx * cos(TAU * i / n)) + c_up * (rz * sin(TAU * i / n))
                    for i in range(n)]

        housing = [
            (-.012, .041, .036, LEATHER_DARK, MAT_LEATHER),
            (-.005, .044, .039, LEATHER, MAT_LEATHER),
            (-.001, .044, .039, BRASS_SH, MAT_METAL),
            ( .010, .044, .039, BRASS, MAT_METAL),
            ( .015, .040, .035, BRASS, MAT_METAL),
            ( .016, .033, .028, BRASS_SH, MAT_METAL),
            ( .009, .032, .027, INK, MAT_METAL),
        ]
        g.loft([goggle_ring(d, rx, rz) for d, rx, rz, _, _ in housing[:2]],
               [t for _, _, _, t, _ in housing[:2]], 'Head', smooth=True,
               cap_start=True, cap_end=False, mat_idx=MAT_LEATHER, outline=0.65, group='goggles', quad_cap=True)
        g.loft([goggle_ring(d, rx, rz) for d, rx, rz, _, _ in housing[1:]],
               [t for _, _, _, t, _ in housing[1:]], 'Head', smooth=True,
               cap_start=False, cap_end=False, mat_idx=MAT_METAL, outline=0.65, group='goggles')

        for k in range(6):
            a = TAU * k / 6.0 + pi / 6.0
            rp = g_ctr + c_dir * .014 + c_right * (.037 * cos(a)) + c_up * (.032 * sin(a))
            g.oval(rp, (.0034, .0034, .0034), SILVER, 'Head', n=8, steps=4,
                   mat_idx=MAT_METAL, outline=0.0, group='goggles')

        lens_rings = [
            goggle_ring(.010, .032, .027, 24),
            goggle_ring(.015, .024, .020, 24),
            goggle_ring(.018, .012, .010, 24),
        ]
        g.loft(lens_rings, [GLASS_DARK, GLASS_MID, GLASS_HI], 'Head', smooth=True,
               cap_start=False, cap_end=True, mat_idx=MAT_GLASS, outline=0.0, group='goggles', quad_cap=True)


# ---- 4. Upgraded Forged & Beveled Road-Sign Greatsword ----

def build_weapon(g):
    """Upgraded salvaged road-sign greatsword preserving exact grip & SwordBase/SwordTip contract."""
    b = 'WeaponGrip'
    # Ergonomic leather-wrapped handle + angled cross-wrap leather bands
    g.sweep_tube([sword(-.152), sword(-.02), sword(.115)], [.023, .026, .025],
                 [LEATHER_DARK, LEATHER, LEATHER_DARK], b, n=16, subdiv=2,
                 mat_idx=MAT_LEATHER, outline=0.85, group='weapon')
    for t in [-.128, -.094, -.060, -.026, .008, .042, .076]:
        g.sweep_tube([sword(t, -.002, .002), sword(t + .014, .002, -.002)],
                     [.0285, .0285], SEAM, b, n=14, subdiv=1,
                     mat_idx=MAT_LEATHER, outline=0.4, group='weapon')

    # Heavy beveled hexagonal brass pommel
    pom_pts = [sword(-.158, .034 * cos(TAU * k / 6), .034 * sin(TAU * k / 6)) for k in range(6)]
    g.beveled_plate(pom_pts, blade_dir, .018, .008, .007, BRASS, b,
                    edge_rgb=BRASS_SH, mat_idx=MAT_METAL, outline=0.75, group='weapon')

    # Forged beveled brass & iron asymmetric crossguard
    guard_pts = [
        sword(.104, -.136), sword(.144, -.126), sword(.152, -.055),
        sword(.152, .065), sword(.144, .128), sword(.106, .122),
        sword(.098, .045), sword(.098, -.045),
    ]
    g.beveled_plate(guard_pts, blade_n, .030, .008, .008, BRASS, b,
                    edge_rgb=BRASS_SH, mat_idx=MAT_METAL, outline=0.85, group='weapon')
    # Dark iron guard collar clamp
    clamp_pts = [sword(.112, -.085), sword(.148, -.080), sword(.148, .085), sword(.112, .088)]
    g.beveled_plate(clamp_pts, blade_n, .034, .006, .006, INK, b,
                    edge_rgb=STEEL_SH, mat_idx=MAT_METAL, outline=0.5, group='weapon')

    # True Beveled Wedge-Edge Salvaged Steel Greatsword Blade!
    outline = [
        (.135, -.056), (.220, -.098), (.705, -.122), (.748, -.112), (.794, -.136),
        (.905, -.140), (1.045, .038), (.998, .106), (.882, .122), (.846, .098),
        (.778, .104), (.758, .126), (.340, .108), (.292, .082), (.172, .080),
    ]
    # Sharp outer steel bevel core (thinner at cutting edge, thicker spine)
    g.beveled_plate(
        [sword(x, w, 0) for x, w in outline], blade_n,
        half_thick=.024, bevel_inset=.026, bevel_depth=.018,
        rgb=STEEL, bone=b, edge_rgb=SILVER, mat_idx=MAT_METAL, outline=1.0, group='weapon',
    )

    # Riveted weathered crimson road-sign panels + raised beveled cream arrow on both sides!
    sign_poly = [
        (.188, .054), (.230, -.066), (.868, -.104), (.976, .028), (.954, .072),
        (.862, .089), (.824, .072), (.768, .082), (.746, .096), (.342, .082), (.292, .062),
    ]
    # Split directional arrow into 2 clean convex beveled plates (shaft + crisp triangular head!)
    arrow_shaft = [(.408, -.016), (.712, -.026), (.716, .024), (.412, .034)]
    arrow_head = [(.676, -.064), (.846, -.008), (.708, .068)]
    stripe_poly = [(.242, -.048), (.418, -.060), (.412, -.038), (.242, -.028)]

    for sign in (-1, 1):
        # Weathered crimson painted sign panel
        g.beveled_plate(
            [sword(x, w, sign * .025) for x, w in sign_poly], blade_n * sign,
            half_thick=.0055, bevel_inset=.005, bevel_depth=.0035,
            rgb=SIGN_RED, bone=b, edge_rgb=CLOTH_SH, mat_idx=MAT_FABRIC, outline=0.45, group='weapon',
        )
        # Raised cream directional arrow (shaft + crisp arrowhead)
        g.beveled_plate(
            [sword(x, w, sign * .031) for x, w in arrow_shaft], blade_n * sign,
            half_thick=.0030, bevel_inset=.0025, bevel_depth=.0018,
            rgb=SIGN_ARROW, bone=b, edge_rgb=SEAM, mat_idx=MAT_FABRIC, outline=0.25, group='weapon',
        )
        g.beveled_plate(
            [sword(x, w, sign * .031) for x, w in arrow_head], blade_n * sign,
            half_thick=.0032, bevel_inset=.0025, bevel_depth=.0020,
            rgb=SIGN_ARROW, bone=b, edge_rgb=SEAM, mat_idx=MAT_FABRIC, outline=0.25, group='weapon',
        )
        g.beveled_plate(
            [sword(x, w, sign * .031) for x, w in stripe_poly], blade_n * sign,
            half_thick=.0028, bevel_inset=.002, bevel_depth=.0015,
            rgb=SEAM, bone=b, mat_idx=MAT_FABRIC, outline=0.2, group='weapon',
        )
        # Heavy forged brass rivets holding sign onto steel blade
        for x_r, w_r in [(.228, .042), (.250, -.054), (.864, .060), (.876, -.074)]:
            g.oval(sword(x_r, w_r, sign * .032), (.012, .012, .009), BRASS, b,
                   n=10, steps=5, mat_idx=MAT_METAL, outline=0.25, group='weapon')


def build_upgrades(rig, mats):
    """Upgraded beveled Grade1..Grade6 sword growth attachments."""
    for grade in range(1, 7):
        g = Geometry()
        b = 'WeaponGrip'
        if grade == 1:
            for x in [-.12, -.076, -.032, .012, .056]:
                g.sweep_tube([sword(x), sword(x + .022)], .031, SCARF, b, n=16, subdiv=1,
                             mat_idx=MAT_FABRIC, outline=0.5)
        elif grade == 2:
            for x in [.223, .319]:
                g.sweep_tube([sword(x, -.088, .042), sword(x + .048, .094, .042)], .014, BRASS, b,
                             n=12, subdiv=1, mat_idx=MAT_METAL, outline=0.5)
                g.sweep_tube([sword(x, -.088, -.042), sword(x + .048, .094, -.042)], .014, BRASS, b,
                             n=12, subdiv=1, mat_idx=MAT_METAL, outline=0.5)
        elif grade == 3:
            for x in [.42, .54, .66, .78]:
                g.beveled_plate([sword(x, .098, 0), sword(x + .026, .160, 0), sword(x + .098, .108, 0)],
                                blade_n, .013, .005, .005, STEEL, b, edge_rgb=SILVER,
                                mat_idx=MAT_METAL, outline=0.7)
        elif grade == 4:
            for s in (-1, 1):
                g.oval(sword(.195, 0, .048 * s), (.028, .026, .022), GLASS_MID, b,
                       n=14, steps=8, mat_idx=MAT_GLASS, outline=0.5)
        elif grade == 5:
            for s in (-1, 1):
                g.sweep_tube([sword(.34, -.076, s * .048), sword(.73, -.086, s * .048),
                              sword(.88, -.100, s * .048), sword(1.00, .031, s * .048)],
                             [.005, .008, .009, .003], AQUA, b, n=10, subdiv=2,
                             mat_idx=MAT_GLASS, outline=0.3)
        else:
            for x, w in [(.90, .172), (1.02, .132), (1.07, .064)]:
                g.beveled_plate([sword(x - .038, w, 0), sword(x, w + .026, 0), sword(x + .030, w + .004, 0)],
                                blade_n, .008, .003, .003, BRASS, b, edge_rgb=SILVER,
                                mat_idx=MAT_METAL, outline=0.5)
        g.build('Grade' + str(grade), rig, mats, uv_mode='box')


# ---- 5. Rig Controls & Refined Animations (Preserving exact 18 clip names & 60Hz durations!) ----

def controls(rig):
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode='EDIT')
    for side in ['L', 'R']:
        for label, tip in [('Foot', 'Shin'), ('Hand', 'Forearm')]:
            joint = rig.data.edit_bones[tip + '.' + side]
            ctrl = rig.data.edit_bones.new('IK_' + label + '.' + side)
            ctrl.head = joint.tail
            ctrl.tail = joint.tail + Vector((0, -.09, 0))
            ctrl.use_deform = False
    bpy.ops.object.mode_set(mode='OBJECT')
    for side in ['L', 'R']:
        twist = rig.pose.bones['ArmTwist.' + side].constraints.new('COPY_ROTATION')
        twist.name = 'Distribute wrist twist'
        twist.target = rig
        twist.subtarget = 'Hand.' + side
        twist.target_space = 'LOCAL'
        twist.owner_space = 'LOCAL'
        twist.use_x = False
        twist.use_z = False
        twist.influence = .5
        for label, tip in [('Foot', 'Shin'), ('Hand', 'Forearm')]:
            chain = rig.pose.bones[tip + '.' + side].constraints.new('IK')
            chain.name = 'IK blend'
            chain.target = rig
            chain.subtarget = 'IK_' + label + '.' + side
            chain.chain_count = 2
            chain.influence = 0


def animate(rig):
    """Refined hero animations with lower-body stances, collar lift, toe roll & secondary motion."""
    idle = {
        'Pelvis': (0, 0, -5, 0, 0, -.004),
        'Spine': (2, 0, 3),
        'Chest': (0, 0, 2),
        'Neck': (-1, 0, -2),
        'Head': (1, 0, -3),
        'Collar.R': (0, -2, -2),
        'Collar.L': (0, 2, 2),
        'UpperArm.R': (5, -6, 0),
        'Forearm.R': (-12, 0, 0),
        'UpperArm.L': (2, 5, 0),
        'Forearm.L': (-14, 2, 0),
        'Thigh.L': (-5, 0, 2),
        'Shin.L': (8, 0, 0),
        'Foot.L': (-3, 0, 0),
        'Thigh.R': (4, 0, -2),
        'Shin.R': (5, 0, 0),
        'Foot.R': (-9, 0, 0),
        'Scarf': (4, 0, 0),
        'ScarfMid': (4, 2, 0),
        'ScarfTip': (3, 3, 0),
        'Apron': (-2, 0, 0),
        'ApronTip': (-2, 0, 0),
        'HairBack': (2, 0, 0),
        'HairTuft': (2, 0, 0),
    }
    breathe = {
        **idle,
        'Pelvis': (0, 1, -4, 0, 0, -.010),
        'Chest': (-3, 0, 3),
        'Neck': (2, 0, -2),
        'Head': (2, -1, -4),
        'Collar.R': (0, -4, -2),
        'Collar.L': (0, 4, 2),
        'UpperArm.R': (8, -8, 0),
        'Forearm.L': (-18, 2, 0),
        'Scarf': (-6, 3, 1),
        'ScarfMid': (-8, 5, 2),
        'ScarfTip': (-10, 6, 3),
        'HairBack': (-4, 0, 0),
        'HairTuft': (-6, 2, 0),
    }
    idle_mid = {
        **idle,
        'Scarf': (-2, -2, 0),
        'ScarfMid': (-5, -3, 1),
        'ScarfTip': (4, -4, 2),
        'HairTuft': (5, -2, 0),
    }
    action(rig, 'Idle', [(1, idle), (32, idle_mid), (58, breathe), (88, idle_mid), (115, idle)])

    def run(side):
        other = 'L' if side == 'R' else 'R'
        s_dir = 1 if side == 'R' else -1
        return {
            'Pelvis': (3, s_dir * 4, s_dir * -7, 0, 0, -.026),
            'Spine': (11, s_dir * -3, s_dir * 6),
            'Chest': (3, s_dir * -2, s_dir * 5),
            'Neck': (-5, 0, s_dir * -3),
            'Head': (-6, 0, s_dir * -3),
            'Collar.' + side: (0, 0, s_dir * 8),
            'Collar.' + other: (0, 0, s_dir * -8),
            'Thigh.' + side: (-39, 0, 0),
            'Shin.' + side: (17, 0, 0),
            'Foot.' + side: (16, 0, 0),
            'Toe.' + side: (-8, 0, 0),
            'Thigh.' + other: (33, 0, 0),
            'Shin.' + other: (23, 0, 0),
            'Foot.' + other: (-15, 0, 0),
            'Toe.' + other: (24, 0, 0),
            'UpperArm.' + side: (28, 0, 0),
            'UpperArm.' + other: (-25, 0, 0),
            'Forearm.L': (-38, 0, 0),
            'Forearm.R': (-28, 0, 0),
            'Scarf': (-26, s_dir * 4, 0),
            'ScarfMid': (-18, s_dir * 7, 0),
            'ScarfTip': (-12, s_dir * -8, 0),
            'Apron': (-10, 0, 0),
            'ApronTip': (-14, 0, 0),
            'HairBack': (-14, 0, 0),
            'HairSide.L': (-8, 0, 0),
            'HairSide.R': (-8, 0, 0),
            'HairTuft': (-18, s_dir * 5, 0),
        }

    def passing(side):
        s_dir = 1 if side == 'R' else -1
        return {
            'Pelvis': (2, s_dir * -2, 0, 0, 0, .013),
            'Spine': (12, 0, 0),
            'Chest': (2, 0, 0),
            'Neck': (-4, 0, 0),
            'Head': (-5, 0, 0),
            'Thigh.' + side: (-6, 0, 0),
            'Shin.' + side: (62, 0, 0),
            'Foot.' + side: (-24, 0, 0),
            'Toe.' + side: (14, 0, 0),
            'Forearm.L': (-34, 0, 0),
            'Forearm.R': (-30, 0, 0),
            'Scarf': (-32, 0, 0),
            'ScarfMid': (-24, s_dir * -5, 0),
            'ScarfTip': (-16, s_dir * 6, 0),
            'Apron': (-15, 0, 0),
            'ApronTip': (-10, 0, 0),
            'HairBack': (-18, 0, 0),
            'HairTuft': (-12, s_dir * -4, 0),
        }

    action(rig, 'Run', [(1, run('L')), (9, passing('R')), (17, run('R')), (25, passing('L')), (33, run('L'))])

    def strike(chest, upper, fore, hips, extra=None):
        p = {
            **idle,
            'Chest': chest,
            'Collar.R': (0, min(14, max(-12, -upper[0] * 0.12)), chest[2] * 0.25),
            'Collar.L': (0, 4, -chest[2] * 0.15),
            'UpperArm.R': upper,
            'Forearm.R': fore,
            'Pelvis': hips,
            'Neck': (-chest[0] * .25, 0, -chest[2] * .25),
            'Head': (-chest[0] * .35, 0, -chest[2] * .35),
            'UpperArm.L': (-18, 14, 0),
            'Forearm.L': (-52, 0, 0),
            'Scarf': (-22, 0, -chest[2] * .45),
            'ScarfMid': (-16, 0, -chest[2] * .35),
            'ScarfTip': (-12, 0, -chest[2] * .25),
            'Apron': (-10, 0, 0),
            'ApronTip': (-14, 0, -chest[2] * .2),
            'HairBack': (-10, 0, -chest[2] * .2),
            'HairTuft': (-14, 0, -chest[2] * .3),
        }
        if extra:
            p.update(extra)
        return p

    # Dynamic combat stances (lower-body footwork + weight shift!)
    stance_wind = {'Thigh.L': (-14, 0, 4), 'Shin.L': (20, 0, 0), 'Foot.L': (-6, 0, 0),
                   'Thigh.R': (14, 0, -4), 'Shin.R': (12, 0, 0), 'Foot.R': (-16, 0, 0)}
    stance_follow = {'Thigh.L': (-22, 0, 6), 'Shin.L': (28, 0, 0), 'Foot.L': (-6, 0, 0),
                     'Thigh.R': (20, 0, -6), 'Shin.R': (16, 0, 0), 'Foot.R': (-20, 0, 0)}

    low = strike((8, -8, -25), (27, 22, -48), (-11, 0, -10), (0, 0, -14, 0, .01, -.028), stance_wind)
    high = strike((-6, 9, 32), (-67, -18, 32), (-31, -8, 29), (0, 0, 20, 0, -.018, -.032), stance_follow)
    across = strike((12, -5, -33), (-52, 25, -38), (-20, 0, -29), (0, 0, -20, 0, -.015, -.034), stance_follow)
    overhead = strike((-12, 6, -13), (-142, 10, -8), (-39, 0, 12), (0, 0, -12, 0, .012, -.018),
                      {**stance_wind, 'Collar.R': (0, -16, -6)})
    down = strike((29, -7, 13), (-42, 5, 19), (-6, -2, 0), (0, 0, 12, 0, -.025, -.058), {
        'Thigh.L': (-28, 0, 4), 'Shin.L': (40, 0, 0), 'Foot.L': (-12, 0, 0),
        'Thigh.R': (22, 0, -4), 'Shin.R': (20, 0, 0), 'Foot.R': (-24, 0, 0),
        'Scarf': (-36, 0, 0), 'ScarfMid': (-28, 0, 0), 'ScarfTip': (-22, 0, 0),
        'Apron': (-18, 0, 0), 'ApronTip': (-24, 0, 0),
    })

    action(rig, 'Attack1', [(1, idle), (8, low), (12, high), (17, high), (25, idle)])
    action(rig, 'Attack2', [(1, idle), (10, high), (15, across), (20, across), (29, idle)])
    action(rig, 'Attack3', [(1, idle), (12, overhead), (16, overhead), (22, down), (28, down), (43, idle)])
    action(rig, 'Slam', [(1, idle), (15, overhead), (23, overhead), (28, down), (40, down), (54, idle)])

    reach = strike((15, 2, 18), (-84, -9, 9), (-4, -4, 1), (0, 0, 14, 0, -.02, -.026), stance_follow)
    pull = strike((-13, -4, -18), (16, 12, -13), (-82, 0, 0), (0, 0, -14, 0, .02, -.022), stance_wind)
    action(rig, 'Hook', [(1, idle), (13, pull), (16, reach), (18, reach), (24, pull), (36, idle)])

    spin = strike((5, 0, 0), (-22, 53, -12), (-6, 0, 0), (0, 0, 0, 0, 0, -.025), stance_follow)
    turn = [(1, idle), (11, low)]
    for k in range(9):
        turn.append((12 + k * 2, {**spin, 'Root': (0, 0, k * 86), 'Scarf': (-42, 0, -30), 'ScarfMid': (-25, 0, -28), 'ScarfTip': (-15, 0, -25)}))
    turn.extend([(34, {**across, 'Root': (0, 0, 710)}), (47, idle)])
    action(rig, 'Spin', turn)

    crouch = {
        'Pelvis': (0, 0, 0, 0, 0, -.11),
        'Spine': (23, 0, 0),
        'Neck': (-8, 0, 0),
        'Head': (-10, 0, 0),
        'Thigh.L': (-42, 0, 0), 'Thigh.R': (-39, 0, 0),
        'Shin.L': (72, 0, 0), 'Shin.R': (70, 0, 0),
        'Foot.L': (-28, 0, 0), 'Foot.R': (-28, 0, 0),
        'Toe.L': (18, 0, 0), 'Toe.R': (18, 0, 0),
        'UpperArm.L': (26, 0, 0), 'UpperArm.R': (17, 0, 0),
        'Scarf': (-45, 0, 0), 'ScarfMid': (-32, 0, 0), 'ScarfTip': (-24, 0, 0),
        'Apron': (-22, 0, 0), 'ApronTip': (-28, 0, 0),
        'HairBack': (-22, 0, 0), 'HairTuft': (-24, 0, 0),
    }
    glide = {**crouch, 'Thigh.R': (26, 0, 0), 'Shin.R': (24, 0, 0), 'Foot.R': (-18, 0, 0), 'UpperArm.R': (-35, 0, 0)}
    action(rig, 'Dodge', [(1, idle), (5, crouch), (8, glide), (13, glide), (17, crouch), (25, idle)])

    recoil = strike((-16, -7, -12), (20, 21, -7), (-37, 0, 0), (0, 0, 0, 0, .023, -.02), stance_wind)
    action(rig, 'Hit', [(1, idle), (4, recoil), (9, recoil), (18, idle)])

    fall = {
        **recoil,
        'Root': (-81, 0, -13, 0, 0, .16),
        'Neck': (6, 3, 0),
        'Head': (8, 4, 0),
        'UpperArm.L': (-24, -32, 0), 'Forearm.L': (-8, 0, 0),
        'Thigh.L': (-17, 0, 0),
        'Scarf': (12, 0, 10), 'ScarfMid': (18, 0, 12), 'ScarfTip': (22, 0, 15),
    }
    action(rig, 'Death', [(1, idle), (8, recoil), (20, {**crouch, 'Root': (-21, 2, -8)}), (36, fall), (49, fall)])
    hero_arsenal.moves(rig, idle, blade_dir)


# ---- 6. Hybrid Build, UV Unwrap, Cycles 2K Bake & Multi-Material Assembly ----

def main():
    reset()
    rig = skeleton()

    # Placeholder material slots during geometry build & unwrap
    mat_specs = [
        # (name, roughness, metallic, specular, double_sided)
        ('Hero_Face',    0.68, 0.00, 0.28, False),
        ('Hero_Skin',    0.66, 0.00, 0.30, False),
        ('Hero_Hair',    0.42, 0.00, 0.55, False),
        ('Hero_Fabric',  0.84, 0.00, 0.22, False),
        ('Hero_Leather', 0.48, 0.00, 0.45, False),
        ('Hero_Metal',   0.26, 0.85, 0.72, False),
        ('Hero_Glass',   0.10, 0.15, 0.90, False),
    ]
    mat_params = {i: {'roughness': r, 'metallic': m} for i, (_, r, m, _, _) in enumerate(mat_specs)}
    dummy_mats = [bpy.data.materials.new(f'_Init_{name}') for name, *_ in mat_specs]

    # Build RepairerMesh (sculpted body + outfit + anime head + hair + goggles)
    g = Geometry()
    build_body_and_outfit(g)
    build_head_and_face(g)
    build_hair_and_goggles(g)
    hero_obj = g.build('RepairerMesh', rig, dummy_mats, uv_mode='atlas')

    # Clean non-overlapping UV atlas keeping dedicated high-res face UV patch!
    smart_unwrap_with_reserved_face(hero_obj, face_mat_index=MAT_FACE, face_uv_box=FACE_UV_BOX)

    # Bake real 2048x2048 Cycles AO + Vertex Albedo + Material ORM + 4x Supersampled Anime Face!
    albedo_img, orm_img = bake_ao_and_albedo_atlas(
        [hero_obj], size=2048, ao_samples=20,
        face_paint_fn=paint_hero_face, mat_params=mat_params, name_prefix='Hero',
    )

    # Build final multi-material stylized slots sharing Hero_Albedo + Hero_ORM
    hero_mats = []
    for name, rough, metal, spec, ds in mat_specs:
        hero_mats.append(stylized_material(
            name, albedo_img, orm_img=orm_img,
            roughness=rough, metallic=metal, specular=spec,
            use_vertex_color=False, double_sided=ds,
        ))
    # Assign final 7 multi-material stylized slots IN-PLACE (preserves polygon material_index!)
    for i, m in enumerate(hero_mats):
        hero_obj.data.materials[i] = m

    # Reset Paint RGB to white (1,1,1) while keeping Paint.alpha = per-vertex outline thickness!
    clear_paint_rgb_keep_alpha(hero_obj)

    # Pure anime cel normal transfer (92% smooth ellipsoid) -> ONE razor-clean anime shadow edge, ZERO lumpy face shadows!
    apply_face_normal_smoothing(
        hero_obj, center=(0.0, .006, 1.438), radii=(.132, .124, .142),
        z_min=1.300, z_max=1.548, y_max=-.015, blend=0.92,
    )

    # Weapon & Grade materials: crisp vertex-color stylized materials sharing a clean 2K neutral grain
    # (no extra image bloat; uses Hero_Albedo/Hero_ORM or clean white grain via vertex colors!)
    white_grain = bpy.data.images.new('WeaponGrain', width=2048, height=2048, alpha=False)
    wpx = np.ones((2048, 2048, 4), dtype=np.float32)
    patch = np.arange(64)
    weave = (248 + 3 * np.cos(patch[None, :] * pi / 2) + 3 * np.cos(patch[:, None] * pi / 4)) / 255.0
    wpx[:, :, :3] = np.tile(weave, (2048 // 64, 2048 // 64))[:, :, None]
    white_grain.pixels.foreach_set(wpx.ravel())
    white_grain.pack()

    weapon_mats = []
    for name, rough, metal, spec, ds in mat_specs:
        weapon_mats.append(stylized_material(
            'Wpn_' + name.split('_')[1], white_grain, orm_img=None,
            roughness=rough, metallic=metal, specular=spec,
            use_vertex_color=True, double_sided=ds,
        ))

    blade = Geometry()
    build_weapon(blade)
    blade.build('WeaponBase', rig, weapon_mats, uv_mode='box')
    build_upgrades(rig, weapon_mats)

    # Loadout weapons & shield share multi-material weapon_mats (metal/leather/fabric/glass)
    hero_arsenal.equipment(rig, weapon_mats, grip, blade_dir, blade_w, blade_n)

    # Clean up dummy placeholder materials
    for dm in dummy_mats:
        if dm.users == 0:
            bpy.data.materials.remove(dm)

    controls(rig)
    animate(rig)
    save('hero', rig)


if __name__ == '__main__':
    main()
