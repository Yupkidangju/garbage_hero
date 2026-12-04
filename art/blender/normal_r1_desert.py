"""Region 1 (Desert) 10 normal monsters: jerboa, scorpion, lizard, dungbeetle, wraith, cactus, dune_vulture, oasis_sage, sandshield, hourglass."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

from normal_common import (
    Geometry, reset, armature, lerp_hex, normalize_weights,
    creature_mat_specs, finish_normal, save_normal, PALETTES,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    hoop, hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box,
    add_wing_pair, add_four_legs, add_claw_pair,
    quad_normal_motion, biped_normal_motion, flyer_normal_motion, spirit_normal_motion, crawler_normal_motion,
)

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[1]


def jerboa():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .38), (0, -.26, .42), 'Root'),
        ('Head', (0, -.32, .48), (0, -.64, .46), 'Body'),
        ('Tail', (0, .40, .38), (0, 1.05, .64), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .26 if back else -.24
            bname = f'{part}.{side}'
            bones.append((bname, (s * .22, y, .34), (s * .24, y, .04), 'Body'))
            legs.append((bname, (s * .22, y, .34), (s * .24, y, .04), s, back))
    rig = armature('DesertJerboa', bones)
    ms = creature_mat_specs('DesertJerboa')
    g = Geometry()

    g.oval((0, .04, .40), (.32, .44, .30), SKIN, 'Body', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    g.oval((0, -.36, .48), (.24, .26, .24), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.88)
    g.oval((0, -.58, .44), (.17, .14, .13), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.75)
    g.oval((0, -.70, .46), (.06, .04, .045), SHAD, 'Head', n=10, steps=5, mat_idx=MAT_C_LEATHER, outline=0.35)
    add_eye_pair(g, 0.15, -.54, .54, 0.056, 0.05, 0.058, GOLD, 'Head', socket_col=SHAD)
    # Giant desert fennec/jerboa ears
    for s in (-1, 1):
        g.sweep_tube([(s * .14, -.34, .64), (s * .28, -.28, .92), (s * .34, -.22, 1.10)],
                     [.095, .072, .016], [SKIN, IVORY, SHAD], 'Head', n=12,
                     cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.82)
    # Long tufted desert springing tail
    g.sweep_tube([(0, .38, .38), (.10, .74, .54), (.16, 1.04, .68), (.18, 1.24, .76)],
                 [.075, .055, .11, .02], [SKIN, SKIN, IVORY, GOLD], 'Tail', n=12,
                 cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.78)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.085, r_mid=0.062, r_foot=0.082, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'DesertJerboa', ms)
    quad_normal_motion(rig)
    save_normal('jerboa', rig)


def scorpion():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .40), (0, -.32, .40), 'Root'),
        ('Head', (0, -.36, .38), (0, -.58, .36), 'Body'),
        ('Arm.L', (.28, -.22, .38), (.58, -.60, .54), 'Body'),
        ('Arm.R', (-.28, -.22, .38), (-.58, -.60, .54), 'Body'),
        ('Tail', (0, .42, .46), (0, .28, 1.18), 'Body'),
        ('StepA', (0, 0, .32), (0, -.20, .06), 'Body'),
        ('StepB', (0, 0, .32), (0, .20, .06), 'Body'),
    ]
    rig = armature('CrystalScorpion', bones)
    ms = creature_mat_specs('CrystalScorpion')
    g = Geometry()

    g.oval((0, .06, .38), (.42, .50, .26), SHAD, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.92)
    g.oval((0, .10, .52), (.38, .44, .22), TRIM, 'Body', n=20, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    g.oval((0, -.40, .38), (.24, .22, .18), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.85)
    add_eye_pair(g, 0.13, -.56, .43, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    add_claw_pair(g, 0.28, -.22, .38, 0.54, -.46, .52, SKIN, TRIM, IVORY)
    # Iconic arching scorpion tail + glowing crystal stinger
    g.sweep_tube([
        (0, .40, .46), (0, .64, .66), (0, .62, .94), (0, .38, 1.14), (0, .08, 1.18), (0, -.12, 1.02),
    ], [.15, .13, .11, .095, .082, .016], [TRIM, SHAD, TRIM, SHAD, GOLD, GOLD], 'Tail',
        n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_crystal_spire(g, (0, .06, 1.14), (0, -.20, .92), 0.065, GOLD, 'Tail', mat_idx=MAT_C_GLASS)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.20 + .14 * grp + .24 * leg
                g.sweep_tube([(s * .24, y, .34), (s * .52, y, .32), (s * .60, y + .06, .04)],
                             [.055, .048, .022], [TRIM, SHAD, IVORY], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)

    finish_normal(g, rig, 'CrystalScorpion', ms)
    crawler_normal_motion(rig, has_arms=True, tail='Tail')
    save_normal('scorpion', rig)


def lizard():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .08, .32), (0, -.26, .34), 'Root'),
        ('Head', (0, -.32, .38), (0, -.64, .36), 'Body'),
        ('Tail', (0, .40, .30), (0, 1.08, .26), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .24 if back else -.20
            bname = f'{part}.{side}'
            bones.append((bname, (s * .24, y, .26), (s * .30, y, .04), 'Body'))
            legs.append((bname, (s * .24, y, .26), (s * .30, y, .04), s, back))
    rig = armature('SandLizard', bones)
    ms = creature_mat_specs('SandLizard')
    g = Geometry()

    g.oval((0, .06, .34), (.30, .48, .24), SKIN, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.9)
    g.oval((0, -.34, .38), (.28, .28, .19), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    g.oval((0, -.42, .28), (.22, .22, .11), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.65)
    # Teal desert cheek frills
    for s in (-1, 1):
        g.oval((s * .26, -.28, .34), (.14, .16, .13), TRIM, 'Head', n=12, steps=6, mat_idx=MAT_C_LEATHER, outline=0.72)
    add_eye_pair(g, 0.18, -.50, .48, 0.06, 0.052, 0.06, GOLD, 'Head', socket_col=SHAD)
    for k in range(5):
        g.oval((0, -.20 + k * .15, .56), (.055, .07, .065), GOLD, 'Body', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.45)
    g.sweep_tube([(0, .38, .32), (.08, .76, .24), (.24, 1.06, .30)], [.16, .085, .016], [TRIM, TRIM, GOLD], 'Tail',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.082, r_mid=0.064, r_foot=0.078, mat_idx=MAT_C_LEATHER)

    finish_normal(g, rig, 'SandLizard', ms)
    quad_normal_motion(rig)
    save_normal('lizard', rig)


def dungbeetle():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .42), (0, -.36, .42), 'Root'),
        ('Head', (0, -.38, .38), (0, -.60, .36), 'Body'),
        ('StepA', (0, 0, .32), (0, -.20, .06), 'Body'),
        ('StepB', (0, 0, .32), (0, .20, .06), 'Body'),
    ]
    rig = armature('DungBeetle', bones)
    ms = creature_mat_specs('DungBeetle')
    g = Geometry()

    g.oval((0, .06, .42), (.44, .52, .28), SHAD, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.92)
    g.oval((0, .10, .56), (.42, .48, .28), TRIM, 'Body', n=22, steps=10, mat_idx=MAT_C_METAL, outline=0.9)
    g.oval((0, -.40, .38), (.24, .22, .19), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.85)
    add_eye_pair(g, 0.14, -.56, .43, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    # Sculpted banded desert boulder rolled in front of the beetle!
    g.oval((0, -.92, .38), (.36, .36, .36), 'af886a', 'Body', n=22, steps=11, mat_idx=MAT_C_MATTE, outline=0.9)
    hoop_x(g, (0, -.92, .38), 0.37, 0.036, 0.04, GOLD, 'Body', n=24, mat_idx=MAT_C_METAL, outline=0.68)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.20 + .14 * grp + .24 * leg
                g.sweep_tube([(s * .24, y, .34), (s * .50, y, .32), (s * .58, y + .06, .04)],
                             [.056, .048, .022], [TRIM, SHAD, IVORY], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)

    finish_normal(g, rig, 'DungBeetle', ms)
    crawler_normal_motion(rig)
    save_normal('dungbeetle', rig)


def wraith():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .46), (0, 0, .98), 'Root'),
        ('Head', (0, 0, 1.00), (0, 0, 1.34), 'Body'),
    ]
    rig = armature('MirageWraith', bones)
    ms = creature_mat_specs('MirageWraith')
    g = Geometry()

    g.sweep_tube([(0, .08, .28), (0, .04, .64), (0, 0, 1.00)], [.18, .28, .32], [IVORY, TRIM, TRIM], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9)
    # 6 trailing spectral desert cloth ribbons
    for k in range(6):
        a = TAU * k / 6.0
        g.sweep_tube([(cos(a) * .22, sin(a) * .18, .56), (cos(a) * .30, sin(a) * .24 + .14, .18)],
                     [.078, .014], [TRIM, IVORY], 'Body', n=10, cap_start=True, cap_end=True,
                     mat_idx=MAT_C_MATTE, outline=0.68)
    # Hooded mirage head + dark mask + glowing aqua eyes
    g.oval((0, 0, 1.08), (.27, .24, .30), SKIN, 'Head', n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.9)
    g.oval((0, -.18, 1.06), (.18, .10, .18), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.4)
    add_eye_pair(g, 0.085, -.25, 1.08, 0.048, 0.042, 0.052, GOLD, 'Head', socket_col='281e28')

    finish_normal(g, rig, 'MirageWraith', ms)
    spirit_normal_motion(rig)
    save_normal('wraith', rig)


def cactus():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .38), (0, 0, 1.10), 'Root'),
        ('Head', (0, 0, 1.05), (0, 0, 1.36), 'Body'),
        ('Arm.L', (.32, 0, .74), (.58, -.10, 1.04), 'Body'),
        ('Arm.R', (-.32, 0, .74), (-.58, -.10, .98), 'Body'),
        ('Leg.L', (.16, 0, .36), (.18, 0, .04), 'Body'),
        ('Leg.R', (-.16, 0, .36), (-.18, 0, .04), 'Body'),
    ]
    rig = armature('CactusMonster', bones)
    ms = creature_mat_specs('CactusMonster')
    g = Geometry()

    cact = '638d74'
    bloom = 'eea892'
    g.oval((0, 0, .76), (.34, .31, .52), cact, 'Body', n=22, steps=12, mat_idx=MAT_C_MATTE, outline=0.95)
    add_eye_pair(g, 0.13, -.26, .88, 0.06, 0.05, 0.062, GOLD, 'Head', socket_col=SHAD)
    # 12 crisp ivory spines
    for n in range(12):
        a = n * 2.4
        z = 0.48 + (n % 5) * 0.13
        bx, by = cos(a) * .30, sin(a) * .27
        g.sweep_tube([(bx, by, z), (bx + cos(a) * .14, by + sin(a) * .14, z + .06)], [.036, .008], [IVORY, IVORY],
                     'Body', n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.55)
    # Cheerful coral cactus flower crown
    g.oval((.06, 0, 1.28), (.15, .14, .09), bloom, 'Head', n=16, steps=8, mat_idx=MAT_C_MATTE, outline=0.72)
    g.oval((.06, 0, 1.34), (.06, .06, .05), IVORY, 'Head', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.35)
    # Classic saguaro bent cactus arms
    for s, ab, h_up in [(-1, 'Arm.R', 0.98), (1, 'Arm.L', 1.08)]:
        g.sweep_tube([(s * .30, 0, .74), (s * .52, -.04, .74), (s * .54, -.08, h_up)],
                     [.12, .11, .10], [cact, cact, lerp_hex(cact, IVORY, 0.18)], ab,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .16, 0, .36), (s * .18, -.02, .05)], [.11, .09], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)

    finish_normal(g, rig, 'CactusMonster', ms)
    biped_normal_motion(rig)
    save_normal('cactus', rig)


def dune_vulture():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .74), (0, -.18, .92), 'Root'),
        ('Head', (0, -.20, 1.18), (0, -.42, 1.32), 'Body'),
        ('Wing.L', (.24, .04, .88), (1.18, .10, 1.06), 'Body'),
        ('Wing.R', (-.24, .04, .88), (-1.18, .10, 1.06), 'Body'),
    ]
    rig = armature('DuneVulture', bones)
    ms = creature_mat_specs('DuneVulture')
    g = Geometry()

    g.oval((0, .06, .76), (.29, .33, .36), SKIN, 'Body', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    # Feather collar + curved bare vulture neck & hooked beak
    hoop_z(g, (0, -.12, 1.02), 0.18, 0.06, 0.05, IVORY, 'Body', n=18, mat_idx=MAT_C_HAIR, outline=0.72)
    g.sweep_tube([(0, -.14, .96), (0, -.22, 1.28)], [.09, .10], [IVORY, SHAD], 'Head',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8)
    g.oval((0, -.24, 1.32), (.18, .20, .18), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_MATTE, outline=0.85)
    add_eye_pair(g, 0.11, -.36, 1.35, 0.055, 0.048, 0.055, GOLD, 'Head', socket_col='261e26')
    g.sweep_tube([(0, -.38, 1.31), (0, -.58, 1.24), (0, -.64, 1.14)], [.072, .042, .012], [GOLD, IVORY, SHAD], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    add_wing_pair(g, 0.24, 0.04, 0.88, 0.98, 0.28, 0.48, SKIN, SHAD, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'DuneVulture', ms)
    flyer_normal_motion(rig)
    save_normal('dune_vulture', rig)


def oasis_sage():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, 1.04), 'Root'),
        ('Head', (0, -.04, 1.06), (0, -.04, 1.40), 'Body'),
        ('Arm.L', (.24, 0, .98), (.42, -.18, .72), 'Body'),
        ('Arm.R', (-.24, 0, .98), (-.42, -.18, .72), 'Body'),
        ('Leg.L', (.14, 0, .38), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.14, 0, .38), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('OasisSage', bones)
    ms = creature_mat_specs('OasisSage')
    g = Geometry()

    palm = '679c74'
    g.sweep_tube([(0, .03, .22), (0, .01, .64), (0, 0, 1.04)], [.35, .28, .20], [TRIM, TRIM, SHAD], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.04, 1.20), (.22, .20, .23), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.095, -.20, 1.22, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # 5-frond oasis palm leaf crown
    for k in range(5):
        a = TAU * k / 5.0
        g.sweep_tube([(0, 0, 1.40), (cos(a) * .26, sin(a) * .20, 1.56), (cos(a) * .46, sin(a) * .34, 1.50)],
                     [.085, .07, .014], [palm, palm, IVORY], 'Head', n=10,
                     cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.72)
    # Golden water gourd at left hip
    g.oval((-.36, -.05, .66), (.17, .17, .22), GOLD, 'Body', n=16, steps=8, mat_idx=MAT_C_METAL, outline=0.75)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .22, 0, .98), (s * .40, -.18, .72)], [.09, .068], [SKIN, IVORY], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8)
    # Glowing oasis orb staff in left hand (+X)
    g.sweep_tube([(.40, -.18, .18), (.40, -.18, 1.52)], [.030, .025], [SHAD, IVORY], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    g.oval((.40, -.18, 1.58), (.14, .14, .16), GOLD, 'Arm.L', n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.55)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .14, 0, .36), (s * .16, -.02, .05)], [.085, .072], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)

    finish_normal(g, rig, 'OasisSage', ms)
    biped_normal_motion(rig)
    save_normal('oasis_sage', rig)


def sandshield():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .94), 'Root'),
        ('Head', (0, -.04, .96), (0, -.04, 1.32), 'Body'),
        ('Arm.L', (.32, 0, .86), (.48, -.20, .62), 'Body'),
        ('Arm.R', (-.32, 0, .86), (-.46, -.28, .66), 'Body'),
        ('Leg.L', (.20, 0, .40), (.20, 0, .04), 'Body'),
        ('Leg.R', (-.20, 0, .40), (-.20, 0, .04), 'Body'),
    ]
    rig = armature('SandShield', bones)
    ms = creature_mat_specs('SandShield')
    g = Geometry()

    g.oval((0, .05, .64), (.36, .30, .42), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.04, 1.04), (.24, .21, .22), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.10, -.22, 1.06, 0.05, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # Desert cloth turban ring (horizontal hoop_z!)
    hoop_z(g, (0, -.02, 1.20), 0.24, 0.065, 0.055, IVORY, 'Head', n=22, mat_idx=MAT_C_MATTE, outline=0.8)
    # Massive round desert sun-shield on right arm (-X)
    g.oval((-.34, -.32, .68), (.46, .12, .48), 'c89864', 'Arm.R', n=22, steps=9, mat_idx=MAT_C_LEATHER, outline=0.92)
    hoop(g, (-.34, -.40, .68), 0.38, 0.052, 0.036, GOLD, 'Arm.R', n=24, mat_idx=MAT_C_METAL, outline=0.75)
    g.oval((-.34, -.44, .68), (.11, .06, .11), GOLD, 'Arm.R', n=14, steps=6, mat_idx=MAT_C_GLASS, outline=0.45)
    # Short scimitar blade in left arm (+X)
    g.sweep_tube([(.32, 0, .86), (.48, -.20, .62)], [.09, .072], [SKIN, IVORY], 'Arm.L',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8)
    g.sweep_tube([(.48, -.22, .62), (.54, -.48, .88), (.50, -.58, 1.04)], [.045, .052, .012], [SHAD, IVORY, GOLD], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .20, 0, .40), (s * .20, -.02, .05)], [.10, .085], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)

    finish_normal(g, rig, 'SandShield', ms)
    biped_normal_motion(rig)
    save_normal('sandshield', rig)


def hourglass():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .38), (0, 0, 1.24), 'Root'),
        ('Head', (0, 0, 1.02), (0, 0, 1.34), 'Body'),
        ('Arm.L', (.32, 0, .86), (.46, -.16, .66), 'Body'),
        ('Arm.R', (-.32, 0, .86), (-.46, -.16, .66), 'Body'),
        ('Leg.L', (.18, 0, .32), (.18, 0, .04), 'Body'),
        ('Leg.R', (-.18, 0, .32), (-.18, 0, .04), 'Body'),
    ]
    rig = armature('SandHourglass', bones)
    ms = creature_mat_specs('SandHourglass')
    g = Geometry()

    # Top & bottom bronze frame caps + twin golden side pillars
    g.sweep_tube([(0, 0, .28), (0, 0, .38)], [.38, .36], [SHAD, SHAD], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
    g.sweep_tube([(0, 0, 1.22), (0, 0, 1.32)], [.36, .38], [SHAD, SHAD], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
    hoop_z(g, (0, 0, .36), 0.37, 0.045, 0.032, GOLD, 'Body', n=24, mat_idx=MAT_C_METAL, outline=0.72)
    hoop_z(g, (0, 0, 1.24), 0.37, 0.045, 0.032, GOLD, 'Body', n=24, mat_idx=MAT_C_METAL, outline=0.72)
    for s in (-1, 1):
        g.sweep_tube([(s * .28, 0, .34), (s * .28, 0, 1.26)], [.044, .044], [GOLD, GOLD], 'Body',
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.78)
    # Glowing upper & lower hourglass glass/sand cones
    g.sweep_tube([(0, 0, .38), (0, 0, .79), (0, 0, 1.22)], [.25, .045, .25], [IVORY, GOLD, SKIN], 'Body',
                 n=20, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.82)
    add_eye_pair(g, 0.095, -.20, 1.08, 0.052, 0.044, 0.054, GOLD, 'Head', socket_col=SHAD)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .18, 0, .30), (s * .18, -.02, .04)], [.082, .072], [TRIM, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.78)

    finish_normal(g, rig, 'SandHourglass', ms)
    biped_normal_motion(rig)
    save_normal('hourglass', rig)


if __name__ == '__main__':
    for fn in (jerboa, scorpion, lizard, dungbeetle, wraith, cactus, dune_vulture, oasis_sage, sandshield, hourglass):
        print(f'=== R1 Desert: {fn.__name__} ===')
        fn()
    print('Done R1 Desert (10)!')
