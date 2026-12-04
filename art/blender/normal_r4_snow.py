"""Region 4 (Snow) 10 normal monsters: fox, icebat, mitten, bellgoat, frostlamp, snowhare, crystalurchin, snowmender, pineshield, owlfrost."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

from normal_common import (
    Geometry, reset, armature, lerp_hex, normalize_weights,
    creature_mat_specs, finish_normal, save_normal, PALETTES,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    hoop, hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box,
    add_wing_pair, add_four_legs,
    quad_normal_motion, biped_normal_motion, flyer_normal_motion, spirit_normal_motion,
)

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[4]


def fox():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .38), (0, -.28, .42), 'Root'),
        ('Head', (0, -.32, .48), (0, -.68, .44), 'Body'),
        ('Tail', (0, .42, .40), (0, 1.04, .66), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .28 if back else -.24
            bname = f'{part}.{side}'
            bones.append((bname, (s * .22, y, .34), (s * .24, y, .04), 'Body'))
            legs.append((bname, (s * .22, y, .34), (s * .24, y, .04), s, back))
    rig = armature('SnowFox', bones)
    ms = creature_mat_specs('SnowFox')
    g = Geometry()

    g.oval((0, .05, .40), (.32, .48, .28), SKIN, 'Body', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.36, .48), (.24, .28, .24), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.88)
    g.oval((0, -.60, .44), (.16, .16, .12), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.78)
    g.oval((0, -.74, .46), (.055, .042, .042), SHAD, 'Head', n=10, steps=5, mat_idx=MAT_C_LEATHER, outline=0.35)
    add_eye_pair(g, 0.15, -.54, .54, 0.056, 0.048, 0.058, GOLD, 'Head', socket_col=SHAD)
    for s in (-1, 1):
        g.sweep_tube([(s * .14, -.34, .64), (s * .26, -.28, .98)], [.095, .016], [SKIN, IVORY], 'Head',
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.82)
    # Huge fluffy curling snow-fox brush tail
    g.sweep_tube([(0, .40, .40), (.14, .78, .58), (.22, 1.06, .72), (.24, 1.24, .78)],
                 [.095, .17, .15, .022], [SKIN, SKIN, IVORY, IVORY], 'Tail',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.085, r_mid=0.062, r_foot=0.08, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'SnowFox', ms)
    quad_normal_motion(rig)
    save_normal('fox', rig)


def icebat():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .04, .86), (0, -.22, .90), 'Root'),
        ('Head', (0, -.24, .92), (0, -.44, .96), 'Body'),
        ('Wing.L', (.18, .02, .90), (.88, .12, 1.10), 'Body'),
        ('Wing.R', (-.18, .02, .90), (-.88, .12, 1.10), 'Body'),
    ]
    rig = armature('IceBat', bones)
    ms = creature_mat_specs('IceBat')
    g = Geometry()

    g.oval((0, .04, .86), (.21, .32, .22), SKIN, 'Body', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.9)
    g.oval((0, -.26, .92), (.19, .19, .19), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.88)
    add_eye_pair(g, 0.11, -.41, .95, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col='202838')
    for s in (-1, 1):
        g.sweep_tube([(s * .10, -.24, 1.06), (s * .22, -.20, 1.28)], [.055, .012], [IVORY, GOLD], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.72)
    add_wing_pair(g, 0.18, 0.02, 0.90, 0.72, 0.26, 0.36, TRIM, SHAD, mat_idx=MAT_C_LEATHER)
    # Dangling glowing icicle shards under each wing
    for s, wb in [(-1, 'Wing.R'), (1, 'Wing.L')]:
        add_crystal_spire(g, (s * .56, .16, .88), (s * .60, .20, .54), 0.06, GOLD, wb, mat_idx=MAT_C_GLASS)

    finish_normal(g, rig, 'IceBat', ms)
    flyer_normal_motion(rig)
    save_normal('icebat', rig)


def mitten():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .98), 'Root'),
        ('Head', (0, -.04, .98), (0, -.04, 1.32), 'Body'),
        ('Arm.L', (.40, 0, .82), (.62, -.16, .58), 'Body'),
        ('Arm.R', (-.40, 0, .82), (-.62, -.16, .58), 'Body'),
        ('Leg.L', (.20, 0, .42), (.22, 0, .04), 'Body'),
        ('Leg.R', (-.20, 0, .42), (-.22, 0, .04), 'Body'),
    ]
    rig = armature('MittenYeti', bones)
    ms = creature_mat_specs('MittenYeti')
    g = Geometry()

    g.oval((0, .02, .64), (.42, .32, .42), TRIM, 'Body', n=22, steps=10, mat_idx=MAT_C_HAIR, outline=0.95)
    g.oval((0, -.04, 1.04), (.28, .24, .25), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.9)
    add_eye_pair(g, 0.11, -.24, 1.06, 0.056, 0.048, 0.058, GOLD, 'Head', socket_col=SHAD)
    # Fluffy snow-cap crest on head
    for k in range(5):
        a = k * 2.4
        g.oval((cos(a) * .16, sin(a) * .14, 1.22), (.14, .13, .11), IVORY, 'Head',
               n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.68)
    # Huge oversized plush winter mittens!
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .38, 0, .82), (s * .56, -.14, .60)], [.13, .11], [SKIN, SKIN], ab,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)
        g.oval((s * .60, -.18, .54), (.19, .18, .17), IVORY, ab, n=16, steps=8, mat_idx=MAT_C_MATTE, outline=0.88)
        g.oval((s * .46, -.26, .58), (.07, .08, .07), IVORY, ab, n=10, steps=5, mat_idx=MAT_C_MATTE, outline=0.55)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .20, 0, .42), (s * .22, -.02, .05)], [.13, .12], [SHAD, SKIN], lb,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)

    finish_normal(g, rig, 'MittenYeti', ms)
    biped_normal_motion(rig)
    save_normal('mitten', rig)


def bellgoat():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .52), (0, -.30, .54), 'Root'),
        ('Head', (0, -.38, .64), (0, -.72, .62), 'Body'),
        ('Tail', (0, .52, .54), (0, .78, .62), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .32 if back else -.28
            bname = f'{part}.{side}'
            bones.append((bname, (s * .24, y, .46), (s * .26, y, .04), 'Body'))
            legs.append((bname, (s * .24, y, .46), (s * .26, y, .04), s, back))
    rig = armature('BellGoat', bones)
    ms = creature_mat_specs('BellGoat')
    g = Geometry()

    g.oval((0, .06, .54), (.36, .52, .38), SKIN, 'Body', n=22, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.40, .64), (.25, .28, .25), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.88)
    g.oval((0, -.64, .58), (.18, .15, .14), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.78)
    add_eye_pair(g, 0.16, -.58, .70, 0.056, 0.048, 0.058, GOLD, 'Head', socket_col=SHAD)
    # Hanging golden alpine cowbell under chin
    g.sweep_tube([(0, -.58, .44), (0, -.60, .30)], [.06, .11], ['ebc56c', 'ebc56c'], 'Head',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.78)
    # Swept alpine goat horns
    for s in (-1, 1):
        g.sweep_tube([(s * .16, -.42, .80), (s * .44, -.28, 1.06), (s * .52, -.38, 1.24)],
                     [.078, .052, .014], [IVORY, IVORY, GOLD], 'Head', n=12,
                     cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)
    g.oval((0, .62, .58), (.11, .14, .10), IVORY, 'Tail', n=12, steps=6, mat_idx=MAT_C_HAIR, outline=0.68)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.092, r_mid=0.070, r_foot=0.088, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'BellGoat', ms)
    quad_normal_motion(rig)
    save_normal('bellgoat', rig)


def frostlamp():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .46), (0, 0, 1.18), 'Root'),
        ('Head', (0, 0, .82), (0, 0, 1.22), 'Body'),
    ]
    rig = armature('FrostLamp', bones)
    ms = creature_mat_specs('FrostLamp')
    g = Geometry()

    # Hexagonal iron-and-ivory winter lantern frame + glowing frost core
    g.sweep_tube([(0, 0, .42), (0, 0, .54)], [.24, .28], [SHAD, SHAD], 'Body',
                 n=6, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
    g.sweep_tube([(0, 0, 1.02), (0, 0, 1.22)], [.30, .09], [SHAD, IVORY], 'Body',
                 n=6, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
    hoop(g, (0, 0, 1.28), 0.085, 0.028, 0.022, IVORY, 'Body', n=16, mat_idx=MAT_C_METAL, outline=0.68)
    for sx in (-1, 1):
        for sy in (-1, 1):
            g.sweep_tube([(sx * .18, sy * .18, .48), (sx * .18, sy * .18, 1.06)], [.028, .028], [IVORY, IVORY], 'Body',
                         n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65)
    g.oval((0, 0, .78), (.20, .20, .26), GOLD, 'Head', n=18, steps=9, mat_idx=MAT_C_GLASS, outline=0.55)
    add_eye_pair(g, 0.095, -.20, .82, 0.05, 0.042, 0.052, 'ffffff', 'Head', socket_col=SHAD)

    finish_normal(g, rig, 'FrostLamp', ms)
    spirit_normal_motion(rig)
    save_normal('frostlamp', rig)


def snowhare():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .08, .38), (0, -.20, .46), 'Root'),
        ('Head', (0, -.24, .62), (0, -.46, .66), 'Body'),
        ('Tail', (0, .48, .42), (0, .64, .46), 'Body'),
        ('Fore.L', (.22, -.08, .20), (.22, -.28, .06), 'Body'),
        ('Fore.R', (-.22, -.08, .20), (-.22, -.28, .06), 'Body'),
        ('Hind.L', (.22, .14, .20), (.22, .26, .06), 'Body'),
        ('Hind.R', (-.22, .14, .20), (-.22, .26, .06), 'Body'),
    ]
    rig = armature('SnowHare', bones)
    ms = creature_mat_specs('SnowHare')
    g = Geometry()

    g.oval((0, .08, .42), (.28, .40, .32), IVORY, 'Body', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.24, .68), (.22, .22, .23), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.88)
    add_eye_pair(g, 0.12, -.42, .72, 0.052, 0.044, 0.054, GOLD, 'Head', socket_col=SHAD)
    for s in (-1, 1):
        # Tall snow-hare ears
        g.sweep_tube([(s * .11, -.22, .84), (s * .19, -.16, 1.38)], [.082, .018], [IVORY, SKIN], 'Head',
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.82)
        # Carved alpine snow-skis with curled golden tips!
        sb = 'Fore.L' if s > 0 else 'Fore.R'
        add_box(g, (s * .23, -.06, .08), (.16, .78, .09), TRIM, sb, mat_idx=MAT_C_LEATHER, bevel=0.02, outline=0.85)
        g.sweep_tube([(s * .23, -.44, .08), (s * .23, -.58, .20)], [.055, .022], [GOLD, GOLD], sb,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    g.oval((0, .48, .44), (.15, .15, .15), IVORY, 'Tail', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.78)

    finish_normal(g, rig, 'SnowHare', ms)
    quad_normal_motion(rig)
    save_normal('snowhare', rig)


def crystalurchin():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .38), (0, -.26, .40), 'Root'),
        ('Head', (0, -.30, .38), (0, -.58, .36), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .26 if back else -.24
            bname = f'{part}.{side}'
            bones.append((bname, (s * .26, y, .32), (s * .28, y, .04), 'Body'))
            legs.append((bname, (s * .26, y, .32), (s * .28, y, .04), s, back))
    rig = armature('CrystalUrchin', bones)
    ms = creature_mat_specs('CrystalUrchin')
    g = Geometry()

    g.oval((0, .06, .40), (.42, .48, .34), SKIN, 'Body', n=22, steps=11, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.38, .34), (.25, .24, .20), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.85)
    add_eye_pair(g, 0.12, -.55, .38, 0.052, 0.045, 0.052, GOLD, 'Head', socket_col=SHAD)
    # 12 crystal icicle spines + 1 towering central frost spire
    for n in range(12):
        a = n * 2.4
        r = 0.24 + (n % 3) * 0.05
        bx, by, bz = cos(a) * r, .08 + sin(a) * r * 1.15, .52
        add_crystal_spire(g, (bx, by, bz), (bx + cos(a) * .20, by + sin(a) * .22, bz + .34 + (n % 3) * .06),
                          0.075, GOLD, 'Body', mat_idx=MAT_C_GLASS)
    add_crystal_spire(g, (0, .08, .54), (.04, .10, 1.24), 0.16, 'c4f4f7', 'Body', mat_idx=MAT_C_GLASS)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.09, r_mid=0.072, r_foot=0.085, mat_idx=MAT_C_MATTE)

    finish_normal(g, rig, 'CrystalUrchin', ms)
    quad_normal_motion(rig, tail=None)
    save_normal('crystalurchin', rig)


def snowmender():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, 1.04), 'Root'),
        ('Head', (0, -.04, 1.06), (0, -.04, 1.44), 'Body'),
        ('Arm.L', (.24, 0, .98), (.42, -.18, .72), 'Body'),
        ('Arm.R', (-.24, 0, .98), (-.42, -.18, .72), 'Body'),
        ('Leg.L', (.14, 0, .38), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.14, 0, .38), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('SnowMender', bones)
    ms = creature_mat_specs('SnowMender')
    g = Geometry()

    g.sweep_tube([(0, .03, .22), (0, .01, .64), (0, 0, 1.04)], [.35, .28, .20], [TRIM, TRIM, SHAD], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.92)
    # Winter medic chest pouch/bib
    add_box(g, (0, -.24, .78), (.36, .08, .30), 'd7e7d8', 'Body', mat_idx=MAT_C_MATTE, bevel=0.015, outline=0.72)
    g.oval((0, -.04, 1.20), (.22, .20, .23), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.095, -.20, 1.22, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # Cozy rounded winter fur hood
    g.oval((0, .02, 1.38), (.34, .28, .18), SKIN, 'Head', n=20, steps=9, mat_idx=MAT_C_HAIR, outline=0.88)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .22, 0, .98), (s * .40, -.18, .72)], [.09, .068], [SKIN, IVORY], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.8)
    # Frost healing orb staff in left hand (+X)
    g.sweep_tube([(.40, -.18, .20), (.40, -.18, 1.52)], [.030, .025], [SHAD, IVORY], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    g.oval((.40, -.18, 1.58), (.14, .14, .16), GOLD, 'Arm.L', n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.55)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .14, 0, .36), (s * .16, -.02, .05)], [.085, .072], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)

    finish_normal(g, rig, 'SnowMender', ms)
    biped_normal_motion(rig)
    save_normal('snowmender', rig)


def pineshield():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .94), 'Root'),
        ('Head', (0, -.04, .96), (0, -.04, 1.30), 'Body'),
        ('Arm.L', (.32, 0, .86), (.42, -.14, .66), 'Body'),
        ('Arm.R', (-.32, 0, .86), (-.34, -.30, .64), 'Body'),
        ('Leg.L', (.20, 0, .40), (.20, 0, .04), 'Body'),
        ('Leg.R', (-.20, 0, .40), (-.20, 0, .04), 'Body'),
    ]
    rig = armature('PineShield', bones)
    ms = creature_mat_specs('PineShield')
    g = Geometry()

    pine = '5f846b'
    g.oval((0, .05, .64), (.36, .30, .42), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.04, 1.04), (.24, .21, .22), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.10, -.22, 1.06, 0.05, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # 3-tiered frosted pine-tree tower shield on Arm.R (-X)
    for k in range(3):
        z0 = 0.34 + k * 0.28
        r0 = 0.42 - k * 0.08
        g.sweep_tube([(-.30, -.34, z0), (-.30, -.34, z0 + .38)], [r0, 0.04], [pine, lerp_hex(pine, IVORY, 0.35)], 'Arm.R',
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.88)
    # Ice-tipped spear in left hand (+X)
    g.sweep_tube([(.36, -.12, .22), (.36, -.12, 1.44)], [.034, .024], [SHAD, SHAD], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    add_crystal_spire(g, (.36, -.12, 1.24), (.36, -.12, 1.70), 0.12, GOLD, 'Arm.L', mat_idx=MAT_C_GLASS)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .20, 0, .40), (s * .20, -.02, .05)], [.10, .085], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)

    finish_normal(g, rig, 'PineShield', ms)
    biped_normal_motion(rig)
    save_normal('pineshield', rig)


def owlfrost():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .72), (0, 0, 1.06), 'Root'),
        ('Head', (0, -.04, 1.10), (0, -.08, 1.40), 'Body'),
        ('Wing.L', (.26, .04, .92), (.98, .12, 1.06), 'Body'),
        ('Wing.R', (-.26, .04, .92), (-.98, .12, 1.06), 'Body'),
    ]
    rig = armature('FrostOwl', bones)
    ms = creature_mat_specs('FrostOwl')
    g = Geometry()

    g.oval((0, .04, .78), (.30, .30, .38), SKIN, 'Body', n=22, steps=11, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.16, .74), (.22, .16, .28), IVORY, 'Body', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.65)
    g.oval((0, -.04, 1.18), (.31, .24, .26), SHAD, 'Head', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.9)
    for s in (-1, 1):
        g.oval((s * .14, -.22, 1.18), (.15, .07, .17), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.55)
        g.sweep_tube([(s * .18, -.02, 1.34), (s * .32, .04, 1.62)], [.095, .016], [GOLD, IVORY], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.75)
    add_eye_pair(g, 0.14, -.27, 1.19, 0.064, 0.052, 0.064, GOLD, 'Head', socket_col='202838')
    g.sweep_tube([(0, -.26, 1.13), (0, -.44, 1.04)], [.072, .012], [GOLD, IVORY], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.68)
    # 3 trailing frost-crystal icicle tail feathers
    for k in (-1, 0, 1):
        add_crystal_spire(g, (k * .14, .18, .54), (k * .24, .44, .18), 0.065, 'b6e9ef', 'Body', mat_idx=MAT_C_GLASS)
    add_wing_pair(g, 0.24, 0.04, 0.90, 0.78, 0.26, 0.42, IVORY, SKIN, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'FrostOwl', ms)
    flyer_normal_motion(rig)
    save_normal('owlfrost', rig)


if __name__ == '__main__':
    for fn in (fox, icebat, mitten, bellgoat, frostlamp, snowhare, crystalurchin, snowmender, pineshield, owlfrost):
        print(f'=== R4 Snow: {fn.__name__} ===')
        fn()
    print('Done R4 Snow (10)!')
