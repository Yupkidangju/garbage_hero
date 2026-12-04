"""Region 0 (Forest) remaining 5 normal monsters: cone_urchin, branch_mantis, nectar_sprite, logsnail, lantern_owl."""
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
    quad_normal_motion, biped_normal_motion, flyer_normal_motion, crawler_normal_motion,
)

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[0]


def cone_urchin():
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
    rig = armature('ConeUrchin', bones)
    ms = creature_mat_specs('ConeUrchin')
    g = Geometry()

    g.oval((0, .06, .40), (.42, .48, .34), SKIN, 'Body', n=22, steps=11, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.38, .34), (.25, .24, .20), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.85)
    add_eye_pair(g, 0.12, -.55, .38, 0.05, 0.045, 0.052, GOLD, 'Head', socket_col=SHAD)
    g.oval((0, -.62, .32), (.055, .045, .042), SHAD, 'Head', n=10, steps=5, mat_idx=MAT_C_LEATHER, outline=0.35)
    # 13 sculpted pinecone quills across back
    cone_col = '8e613e'
    for n in range(13):
        a = n * 2.4
        r = 0.24 + (n % 3) * 0.06
        bx, by, bz = cos(a) * r, .08 + sin(a) * r * 1.15, .52 + (0.14 - abs(r - 0.24) * 0.4)
        tx, ty, tz = bx + cos(a) * 0.18, by + sin(a) * 0.20, bz + 0.28 + (n % 3) * 0.06
        g.sweep_tube([(bx, by, bz), (tx, ty, tz)], [0.095, 0.015], [SHAD, lerp_hex(cone_col, GOLD, 0.22)], 'Body',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.09, r_mid=0.072, r_foot=0.085, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'ConeUrchin', ms)
    quad_normal_motion(rig, tail=None)
    save_normal('cone_urchin', rig)


def branch_mantis():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .20, .48), (0, -.04, 1.05), 'Root'),
        ('Head', (0, -.08, 1.15), (0, -.26, 1.38), 'Body'),
        ('Arm.L', (.18, -.06, 1.04), (.46, -.44, 1.08), 'Body'),
        ('Arm.R', (-.18, -.06, 1.04), (-.46, -.44, 1.08), 'Body'),
        ('Leg.L', (.22, .16, .48), (.30, .18, .04), 'Body'),
        ('Leg.R', (-.22, .16, .48), (-.30, .18, .04), 'Body'),
    ]
    rig = armature('BranchMantis', bones)
    ms = creature_mat_specs('BranchMantis')
    g = Geometry()

    # Leafy mantis abdomen & slender upright thorax
    g.sweep_tube([(0, .46, .34), (0, .24, .54), (0, .06, .84), (0, -.04, 1.12)],
                 [.16, .22, .15, .11], [SHAD, TRIM, TRIM, SKIN], 'Body',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.9)
    # Triangular mantis head + antennae + large amber eyes
    g.oval((0, -.12, 1.30), (.24, .17, .17), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.18, -.22, 1.33, 0.068, 0.06, 0.068, GOLD, 'Head', socket_col=SHAD)
    for s in (-1, 1):
        g.sweep_tube([(s * .12, -.12, 1.42), (s * .28, -.16, 1.66), (s * .38, -.08, 1.78)],
                     [.022, .014, .007], [TRIM, IVORY, GOLD], 'Head', n=8, cap_start=True, cap_end=True,
                     mat_idx=MAT_C_MATTE, outline=0.5)
    # Folded scythe raptorial blades
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        p0 = (s * .16, -.04, 1.04)
        p1 = (s * .48, -.20, .92)
        p2 = (s * .56, -.44, 1.30)
        p3 = (s * .26, -.62, 1.02)
        g.sweep_tube([p0, p1, p2], [.068, .056, .045], [SKIN, TRIM, TRIM], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)
        g.beveled_plate([p2, (s * .48, -.58, 1.34), p3, (s * .42, -.42, 1.12)], (1, 0, 0),
                        half_thick=0.022, bevel_inset=0.01, bevel_depth=0.01,
                        rgb=IVORY, bone=ab, mat_idx=MAT_C_METAL, outline=0.78)
    # 4 slender walking legs (grouped onto Leg.L / Leg.R)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        for dy in (-0.14, 0.24):
            g.sweep_tube([(s * .16, .18 + dy, .50), (s * .38, .18 + dy, .38), (s * .32, .16 + dy, .04)],
                         [.055, .042, .028], [TRIM, SHAD, IVORY], lb, n=10, cap_start=True, cap_end=True,
                         mat_idx=MAT_C_LEATHER, outline=0.72)

    finish_normal(g, rig, 'BranchMantis', ms)
    biped_normal_motion(rig)
    save_normal('branch_mantis', rig)


def nectar_sprite():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .74), (0, 0, 1.06), 'Root'),
        ('Head', (0, 0, 1.06), (0, 0, 1.32), 'Body'),
        ('Wing.L', (.14, .06, .88), (.74, .18, .98), 'Body'),
        ('Wing.R', (-.14, .06, .88), (-.74, .18, .98), 'Body'),
    ]
    rig = armature('NectarSprite', bones)
    ms = creature_mat_specs('NectarSprite')
    g = Geometry()

    petal = 'efa2a8'
    # Luminous honey-drop body + leafy stem tail
    g.sweep_tube([(0, .06, .34), (0, .02, .62), (0, 0, .86), (0, 0, 1.06)],
                 [.02, .10, .18, .14], [TRIM, TRIM, GOLD, GOLD], 'Body',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.82)
    # Cute flower-crowned head (6 plump sculpted petals around face)
    g.oval((0, -.04, 1.12), (.18, .16, .18), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.8)
    add_eye_pair(g, 0.075, -.18, 1.14, 0.042, 0.036, 0.046, GOLD, 'Head', socket_col=SHAD)
    for k in range(6):
        a = TAU * k / 6.0
        g.oval((cos(a) * .25, .04, 1.14 + sin(a) * .23), (.15, .06, .15), petal, 'Head',
               n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.72)
    add_wing_pair(g, 0.14, 0.06, 0.88, 0.62, 0.22, 0.34, 'f4e3a2', TRIM, mat_idx=MAT_C_GLASS)

    finish_normal(g, rig, 'NectarSprite', ms)
    flyer_normal_motion(rig)
    save_normal('nectar_sprite', rig)


def logsnail():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .10, .28), (0, -.36, .30), 'Root'),
        ('Head', (0, -.42, .34), (0, -.68, .54), 'Body'),
        ('StepA', (0, -.12, .14), (0, -.32, .06), 'Body'),
        ('StepB', (0, .22, .14), (0, .42, .06), 'Body'),
    ]
    rig = armature('LogSnail', bones)
    ms = creature_mat_specs('LogSnail')
    g = Geometry()

    bark = '8f6443'
    # Soft gliding snail foot grounded at z=0.04
    g.sweep_tube([(0, .74, .14), (0, .28, .18), (0, -.20, .18), (0, -.58, .22)],
                 [.16, .32, .34, .22], [SKIN, SKIN, IVORY, SKIN], 'Body',
                 n=20, aspect=1.22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    # Large timber-log coiled shell on back + concentric annual rings on left/right sides (hoop_x!)
    g.oval((0, .20, .62), (.42, .48, .44), bark, 'Body', n=24, steps=12, mat_idx=MAT_C_LEATHER, outline=0.95)
    for r in (0.36, 0.26, 0.16):
        hoop_x(g, (0.0, .20, .62), r, 0.036, 0.43, IVORY, 'Body', n=24, mat_idx=MAT_C_MATTE, outline=0.65)
    # Mossy cap tuft on top of log shell
    g.oval((0, .18, 1.04), (.28, .30, .12), TRIM, 'Body', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.72)
    # Head + tall glossy golden eyestalks
    g.oval((0, -.52, .36), (.23, .22, .20), TRIM, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.85)
    for s in (-1, 1):
        g.sweep_tube([(s * .13, -.56, .46), (s * .22, -.66, .78)], [.042, .028], [SKIN, IVORY], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.72)
        g.oval((s * .22, -.68, .80), (.068, .065, .068), GOLD, 'Head', n=14, steps=7, mat_idx=MAT_C_GLASS, outline=0.55)

    finish_normal(g, rig, 'LogSnail', ms)
    crawler_normal_motion(rig)
    save_normal('logsnail', rig)


def lantern_owl():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .72), (0, 0, 1.06), 'Root'),
        ('Head', (0, -.04, 1.10), (0, -.08, 1.40), 'Body'),
        ('Wing.L', (.26, .04, .92), (.98, .12, 1.06), 'Body'),
        ('Wing.R', (-.26, .04, .92), (-.98, .12, 1.06), 'Body'),
    ]
    rig = armature('LanternOwl', bones)
    ms = creature_mat_specs('LanternOwl')
    g = Geometry()

    # Plump feathered owl body + breast plumage
    g.oval((0, .04, .78), (.30, .30, .38), SKIN, 'Body', n=22, steps=11, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.16, .74), (.22, .16, .28), IVORY, 'Body', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.65)
    # Owl head + cream facial discs + ear tufts + golden beak
    g.oval((0, -.04, 1.18), (.31, .24, .26), SHAD, 'Head', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.9)
    for s in (-1, 1):
        g.oval((s * .14, -.22, 1.18), (.15, .07, .17), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.55)
        g.sweep_tube([(s * .18, -.02, 1.34), (s * .32, .04, 1.60)], [.095, .016], [SHAD, SKIN], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.75)
    add_eye_pair(g, 0.14, -.27, 1.19, 0.064, 0.052, 0.064, GOLD, 'Head', socket_col='2a232b')
    g.sweep_tube([(0, -.26, 1.13), (0, -.44, 1.04)], [.072, .012], [GOLD, IVORY], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.68)
    # Glowing hanging lantern carried in talons
    hoop(g, (0, -.24, .44), 0.085, 0.024, 0.022, IVORY, 'Body', n=16, mat_idx=MAT_C_METAL, outline=0.6)
    g.oval((0, -.24, .28), (.14, .14, .17), GOLD, 'Body', n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.55)
    hoop_z(g, (0, -.24, .40), 0.13, 0.03, 0.025, SHAD, 'Body', n=16, mat_idx=MAT_C_METAL, outline=0.65)
    hoop_z(g, (0, -.24, .16), 0.12, 0.03, 0.025, SHAD, 'Body', n=16, mat_idx=MAT_C_METAL, outline=0.65)
    add_wing_pair(g, 0.24, 0.04, 0.90, 0.78, 0.26, 0.42, SKIN, SHAD, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'LanternOwl', ms)
    flyer_normal_motion(rig)
    save_normal('lantern_owl', rig)


if __name__ == '__main__':
    for fn in (cone_urchin, branch_mantis, nectar_sprite, logsnail, lantern_owl):
        print(f'=== R0 Forest: {fn.__name__} ===')
        fn()
    print('Done R0 Forest (5)!')
