"""Region 3 (Swamp) 10 normal monsters: spearman, toad, leech, moth, sluicecrab, mudling, reedarcher, mossheron, bogclam, dragonfly."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

from normal_common import (
    Geometry, reset, armature, lerp_hex, normalize_weights,
    creature_mat_specs, finish_normal, save_normal, PALETTES,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    hoop, hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box,
    add_wing_pair, add_four_legs, add_claw_pair, add_bow,
    quad_normal_motion, biped_normal_motion, flyer_normal_motion, crawler_normal_motion,
)

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[3]


def spearman():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .96), 'Root'),
        ('Head', (0, -.04, .98), (0, -.04, 1.32), 'Body'),
        ('Arm.L', (.30, 0, .86), (.46, -.18, .64), 'Body'),
        ('Arm.R', (-.30, 0, .86), (-.46, -.22, .66), 'Body'),
        ('Leg.L', (.16, 0, .44), (.18, 0, .04), 'Body'),
        ('Leg.R', (-.16, 0, .44), (-.18, 0, .04), 'Body'),
    ]
    rig = armature('BogSpearman', bones)
    ms = creature_mat_specs('BogSpearman')
    g = Geometry()

    g.oval((0, .02, .66), (.30, .25, .38), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.92)
    g.sweep_tube([(0, -.04, .96), (0, -.04, 1.16), (0, -.04, 1.30)], [.25, .25, .14], [SHAD, SHAD, SKIN], 'Head',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9)
    add_box(g, (0, -.24, 1.08), (.34, .07, .07), IVORY, 'Head', mat_idx=MAT_C_METAL, bevel=0.012, outline=0.65)
    add_box(g, (0, -.28, 1.08), (.24, .03, .03), GOLD, 'Head', mat_idx=MAT_C_GLASS, bevel=0.005, outline=0.3)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .28, 0, .86), (s * .44, -.18, .64)], [.088, .068], [SKIN, IVORY], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)
    # Long swamp pike held forward-up on Arm.R (-X)
    g.sweep_tube([(-.46, .34, .46), (-.46, -.52, .94), (-.46, -.96, 1.18)], [.032, .030, .028], [SHAD, SHAD, GOLD], 'Arm.R',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)
    g.sweep_tube([(-.46, -.94, 1.17), (-.46, -1.28, 1.36)], [.085, .008], [GOLD, IVORY], 'Arm.R',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.8)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .16, 0, .44), (s * .18, -.02, .05)], [.098, .085], [SHAD, SKIN], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)

    finish_normal(g, rig, 'BogSpearman', ms)
    biped_normal_motion(rig)
    save_normal('spearman', rig)


def toad():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .34), (0, -.26, .38), 'Root'),
        ('Head', (0, -.28, .40), (0, -.58, .38), 'Body'),
        ('Tail', (0, .46, .28), (0, .66, .24), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .26 if back else -.22
            bname = f'{part}.{side}'
            bones.append((bname, (s * .34, y, .26), (s * .38, y, .04), 'Body'))
            legs.append((bname, (s * .34, y, .26), (s * .38, y, .04), s, back))
    rig = armature('PoisonToad', bones)
    ms = creature_mat_specs('PoisonToad')
    g = Geometry()

    g.oval((0, .06, .34), (.44, .48, .28), SKIN, 'Body', n=22, steps=10, mat_idx=MAT_C_LEATHER, outline=0.92)
    g.oval((0, -.28, .38), (.40, .32, .22), SKIN, 'Head', n=20, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    # Inflated golden poison vocal sac under chin
    g.oval((0, -.48, .32), (.26, .18, .16), GOLD, 'Head', n=18, steps=9, mat_idx=MAT_C_GLASS, outline=0.72)
    add_eye_pair(g, 0.26, -.44, .54, 0.075, 0.068, 0.078, GOLD, 'Head', socket_col=SHAD)
    for k in range(5):
        g.oval((sin(k * 2.4) * .18, -.16 + k * .14, .58), (.065, .072, .065), GOLD, 'Body',
               n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.45)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.105, r_mid=0.082, r_foot=0.095, mat_idx=MAT_C_LEATHER)

    finish_normal(g, rig, 'PoisonToad', ms)
    quad_normal_motion(rig, tail=None)
    save_normal('toad', rig)


def leech():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .42, .20), (0, .02, .26), 'Root'),
        ('Head', (0, -.04, .34), (0, -.44, .74), 'Body'),
        ('StepA', (0, .20, .12), (0, .40, .04), 'Body'),
        ('StepB', (0, -.10, .12), (0, -.26, .04), 'Body'),
    ]
    rig = armature('BogLeech', bones)
    ms = creature_mat_specs('BogLeech')
    g = Geometry()

    pts = [
        (0.08, .54, .16), (0.14, .32, .22), (0.04, .10, .30),
        (-0.08, -.08, .44), (-0.10, -.22, .60), (-0.06, -.38, .72),
    ]
    rads = [.16, .22, .24, .24, .23, .21]
    cols = [SHAD, SKIN, TRIM, SKIN, TRIM, SKIN]
    g.sweep_tube(pts, rads, cols,
                 lambda p: normalize_weights({'Body': 1.0 if p[2] < 0.34 else 0.25, 'Head': 0.0 if p[2] < 0.34 else 0.75}),
                 n=20, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.92)
    # Circular ivory sucker ring facing -Y + radial golden teeth
    hoop(g, (-.06, -.40, .72), 0.23, 0.068, 0.048, IVORY, 'Head', n=22, mat_idx=MAT_C_LEATHER, outline=0.82)
    g.oval((-.06, -.36, .72), (.14, .08, .14), '34222c', 'Head', n=14, steps=6, mat_idx=MAT_C_LEATHER, outline=0.2)
    for k in range(8):
        a = TAU * k / 8.0
        g.sweep_tube([(-.06 + cos(a) * .19, -.42, .72 + sin(a) * .19), (-.06 + cos(a) * .09, -.50, .72 + sin(a) * .09)],
                     [.028, .007], [IVORY, GOLD], 'Head', n=8, cap_start=True, cap_end=True,
                     mat_idx=MAT_C_METAL, outline=0.5)

    finish_normal(g, rig, 'BogLeech', ms)
    crawler_normal_motion(rig)
    save_normal('leech', rig)


def moth():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .04, .82), (0, -.22, .86), 'Root'),
        ('Head', (0, -.24, .88), (0, -.44, .92), 'Body'),
        ('Wing.L', (.16, .02, .88), (.86, .08, 1.08), 'Body'),
        ('Wing.R', (-.16, .02, .88), (-.86, .08, 1.08), 'Body'),
    ]
    rig = armature('MirrorMoth', bones)
    ms = creature_mat_specs('MirrorMoth')
    g = Geometry()

    g.oval((0, .04, .84), (.21, .34, .21), SKIN, 'Body', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.9)
    g.oval((0, -.28, .90), (.18, .18, .18), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.88)
    add_eye_pair(g, 0.11, -.42, .93, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col='241d29')
    for s in (-1, 1):
        g.sweep_tube([(s * .10, -.28, 1.02), (s * .24, -.28, 1.24)], [.042, .012], [IVORY, GOLD], 'Head',
                     n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.6)
    add_wing_pair(g, 0.16, 0.02, 0.88, 0.72, 0.28, 0.40, 'd7e6c4', TRIM, mat_idx=MAT_C_MATTE)
    # Rose-pink mirror eyespots on moth wings
    for s, wb in [(-1, 'Wing.R'), (1, 'Wing.L')]:
        g.oval((s * .52, .06, 1.02), (.13, .13, .04), 'eaa2aa', wb, n=14, steps=6, mat_idx=MAT_C_GLASS, outline=0.55)

    finish_normal(g, rig, 'MirrorMoth', ms)
    flyer_normal_motion(rig)
    save_normal('moth', rig)


def sluicecrab():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .42), (0, -.32, .42), 'Root'),
        ('Head', (0, -.36, .40), (0, -.56, .40), 'Body'),
        ('Arm.L', (.32, -.18, .40), (.62, -.48, .54), 'Body'),
        ('Arm.R', (-.32, -.18, .40), (-.62, -.48, .54), 'Body'),
        ('StepA', (0, 0, .32), (0, -.20, .06), 'Body'),
        ('StepB', (0, 0, .32), (0, .20, .06), 'Body'),
    ]
    rig = armature('SluiceCrab', bones)
    ms = creature_mat_specs('SluiceCrab')
    g = Geometry()

    g.oval((0, .06, .40), (.48, .46, .26), SHAD, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.92)
    g.oval((0, .08, .54), (.44, .42, .24), TRIM, 'Body', n=20, steps=9, mat_idx=MAT_C_METAL, outline=0.9)
    g.oval((0, -.36, .40), (.24, .20, .18), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.85)
    add_eye_pair(g, 0.14, -.52, .48, 0.058, 0.05, 0.06, GOLD, 'Head', socket_col=SHAD)
    add_claw_pair(g, 0.30, -.18, .40, 0.56, -.44, .54, SKIN, TRIM, IVORY)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.18 + .14 * grp + .24 * leg
                g.sweep_tube([(s * .26, y, .34), (s * .54, y, .32), (s * .62, y + .06, .04)],
                             [.058, .050, .022], [TRIM, SHAD, IVORY], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)

    finish_normal(g, rig, 'SluiceCrab', ms)
    crawler_normal_motion(rig, has_arms=True)
    save_normal('sluicecrab', rig)


def mudling():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .42), (0, 0, .92), 'Root'),
        ('Head', (0, -.04, .92), (0, -.04, 1.24), 'Body'),
        ('Arm.L', (.36, 0, .78), (.54, -.16, .52), 'Body'),
        ('Arm.R', (-.36, 0, .78), (-.54, -.16, .52), 'Body'),
        ('Leg.L', (.18, 0, .40), (.20, 0, .04), 'Body'),
        ('Leg.R', (-.18, 0, .40), (-.20, 0, .04), 'Body'),
    ]
    rig = armature('Mudling', bones)
    ms = creature_mat_specs('Mudling')
    g = Geometry()

    g.oval((0, .02, .60), (.38, .30, .38), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.95)
    g.oval((0, -.04, .98), (.28, .24, .24), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.9)
    add_eye_pair(g, 0.11, -.24, 1.00, 0.058, 0.048, 0.06, GOLD, 'Head', socket_col=SHAD)
    # Bubbly mud-blob crown
    for k in range(5):
        a = k * 2.4
        g.oval((cos(a) * .16, sin(a) * .14, 1.14 + (k % 2) * .08), (.13, .13, .11), SKIN, 'Head',
               n=12, steps=6, mat_idx=MAT_C_LEATHER, outline=0.68)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .34, 0, .76), (s * .52, -.16, .54)], [.12, .11], [SKIN, SHAD], ab,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)
        g.oval((s * .54, -.18, .50), (.15, .14, .14), IVORY, ab, n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.8)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .18, 0, .40), (s * .20, -.02, .05)], [.12, .11], [SHAD, SKIN], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)

    finish_normal(g, rig, 'Mudling', ms)
    biped_normal_motion(rig)
    save_normal('mudling', rig)


def reedarcher():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .54), (0, 0, 1.20), 'Root'),
        ('Head', (0, -.04, 1.22), (0, -.04, 1.56), 'Body'),
        ('Arm.L', (.20, 0, 1.10), (.40, -.22, .94), 'Body'),
        ('Arm.R', (-.20, 0, 1.10), (-.40, -.26, .96), 'Body'),
        ('Leg.L', (.15, 0, .54), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.15, 0, .54), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('ReedArcher', bones)
    ms = creature_mat_specs('ReedArcher')
    g = Geometry()

    g.sweep_tube([(0, .04, .52), (0, .02, .88), (0, 0, 1.20)], [.22, .19, .15], [TRIM, TRIM, SHAD], 'Body',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9)
    g.oval((0, -.04, 1.38), (.21, .19, .21), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.09, -.20, 1.40, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # Golden reed-bird beak mask + 3 tall marsh reed plumes
    g.sweep_tube([(0, -.18, 1.32), (0, -.54, 1.28)], [.08, .012], [GOLD, IVORY], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    for k in range(3):
        g.sweep_tube([(.10, .02, 1.52), (.20 + k * .09, .08, 1.88)], [.042, .009], [SKIN, TRIM], 'Head',
                     n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.65)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .18, 0, 1.10), (s * .40, -.24, .94)], [.062, .048], [IVORY, IVORY], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.78)
    add_bow(g, (-.42, -.26, .96), 0.44, TRIM, IVORY, 'Arm.R')
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .15, 0, .54), (s * .16, -.02, .04)], [.072, .062], [IVORY, SHAD], lb,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.78)

    finish_normal(g, rig, 'ReedArcher', ms)
    biped_normal_motion(rig)
    save_normal('reedarcher', rig)


def mossheron():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .10, .86), (0, -.12, 1.04), 'Root'),
        ('Head', (0, -.18, 1.48), (0, -.56, 1.54), 'Body'),
        ('Wing.L', (.24, .08, .92), (.74, .22, 1.02), 'Body'),
        ('Wing.R', (-.24, .08, .92), (-.74, .22, 1.02), 'Body'),
    ]
    rig = armature('MossHeron', bones)
    ms = creature_mat_specs('MossHeron')
    g = Geometry()

    g.oval((0, .10, .88), (.29, .38, .30), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_HAIR, outline=0.92)
    # Graceful tall heron neck + slender head + sharp ivory fishing beak + mossy crest plumes
    g.sweep_tube([(0, -.12, 1.00), (0, -.18, 1.32), (0, -.24, 1.56)], [.12, .095, .10], [SKIN, SKIN, SKIN], 'Head',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)
    g.oval((0, -.26, 1.58), (.17, .22, .17), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.88)
    g.sweep_tube([(0, -.40, 1.55), (0, -.84, 1.48)], [.085, .010], [IVORY, GOLD], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)
    add_eye_pair(g, 0.11, -.42, 1.63, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    for k in range(5):
        g.sweep_tube([(0, -.18, 1.68), ((k - 2) * .12, .10, 1.94)], [.048, .009], ['8fae6e', IVORY], 'Head',
                     n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.62)
    add_wing_pair(g, 0.24, 0.08, 0.92, 0.52, 0.18, 0.34, SKIN, SHAD, mat_idx=MAT_C_HAIR)
    # Tall wading heron stilt legs
    for s in (-1, 1):
        g.sweep_tube([(s * .16, .08, .66), (s * .16, .04, .05)], [.065, .048], [SHAD, IVORY], 'Body',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)
        g.oval((s * .16, -.04, .05), (.09, .14, .045), IVORY, 'Body', n=12, steps=6, mat_idx=MAT_C_LEATHER, outline=0.65)

    finish_normal(g, rig, 'MossHeron', ms)
    flyer_normal_motion(rig)
    save_normal('mossheron', rig)


def bogclam():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .08, .22), (0, -.32, .24), 'Root'),
        ('Head', (0, .28, .38), (0, -.26, .74), 'Body'),
        ('StepA', (0, 0, .12), (0, -.20, .04), 'Body'),
        ('StepB', (0, 0, .12), (0, .20, .04), 'Body'),
    ]
    rig = armature('BogClam', bones)
    ms = creature_mat_specs('BogClam')
    g = Geometry()

    # Lower broad shell grounded on mud
    g.oval((0, .04, .19), (.64, .58, .18), SKIN, 'Body', n=24, steps=10, mat_idx=MAT_C_LEATHER, outline=0.95)
    g.oval((0, .10, .34), (.54, .50, .12), IVORY, 'Body', n=22, steps=8, mat_idx=MAT_C_MATTE, outline=0.65)
    # Glowing pearl-flesh core + expressive eyes inside jaws
    g.oval((0, -.18, .42), (.28, .26, .16), GOLD, 'Body', n=18, steps=9, mat_idx=MAT_C_GLASS, outline=0.72)
    add_eye_pair(g, 0.13, -.40, .48, 0.058, 0.05, 0.06, 'fff5cc', 'Body', socket_col=SHAD)
    # Hinged ribbed upper clam lid on Head bone (ribs raised proud of shell surface)
    g.oval((0, .24, .68), (.58, .22, .36), TRIM, 'Head', n=24, steps=10, mat_idx=MAT_C_LEATHER, outline=0.95)
    for k in range(7):
        a = (k - 3) * 0.30
        g.sweep_tube([(0, .22, .40), (sin(a) * .56, .04, .68 + cos(a) * .34)], [.042, .024], [IVORY, IVORY], 'Head',
                     n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.6)

    finish_normal(g, rig, 'BogClam', ms)
    crawler_normal_motion(rig)
    save_normal('bogclam', rig)


def dragonfly():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, -.26, .80), (0, .78, .76), 'Root'),
        ('Head', (0, -.32, .84), (0, -.52, .86), 'Body'),
        ('Wing.L', (.10, -.04, .86), (.94, -.04, .94), 'Body'),
        ('Wing.R', (-.10, -.04, .86), (-.94, -.04, .94), 'Body'),
    ]
    rig = armature('BogDragonfly', bones)
    ms = creature_mat_specs('BogDragonfly')
    g = Geometry()

    # Long sleek segmented dragonfly abdomen
    g.sweep_tube([(0, -.28, .82), (0, .12, .80), (0, .54, .78), (0, .92, .76)],
                 [.15, .10, .065, .032], [GOLD, TRIM, SHAD, IVORY], 'Body',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9)
    # Oversized glossy compound-eyed head
    g.oval((0, -.36, .85), (.22, .18, .18), GOLD, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.16, -.46, .89, 0.075, 0.068, 0.075, 'a3f4e8', 'Head', socket_col=SHAD)
    # 2 pairs (fore + hind) of translucent veined dragonfly wings
    add_wing_pair(g, 0.10, -0.16, 0.86, 0.86, 0.14, 0.28, 'c3dfce', IVORY, thick=0.020, mat_idx=MAT_C_GLASS)
    add_wing_pair(g, 0.10,  0.18, 0.84, 0.74, 0.12, 0.26, 'c3dfce', IVORY, thick=0.020, mat_idx=MAT_C_GLASS)

    finish_normal(g, rig, 'BogDragonfly', ms)
    flyer_normal_motion(rig)
    save_normal('dragonfly', rig)


if __name__ == '__main__':
    for fn in (spearman, toad, leech, moth, sluicecrab, mudling, reedarcher, mossheron, bogclam, dragonfly):
        print(f'=== R3 Swamp: {fn.__name__} ===')
        fn()
    print('Done R3 Swamp (10)!')
