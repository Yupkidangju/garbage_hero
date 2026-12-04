"""Region 5 (Volcano) 10 normal monsters: salamander, bellowsbat, turtle, spark, forgecrab, slaggolem, slaglobster, ashpriest, cinderscorpion, obsidianspire."""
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

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[5]


def salamander():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .08, .32), (0, -.26, .34), 'Root'),
        ('Head', (0, -.32, .38), (0, -.64, .36), 'Body'),
        ('Tail', (0, .40, .30), (0, 1.08, .28), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .24 if back else -.20
            bname = f'{part}.{side}'
            bones.append((bname, (s * .24, y, .26), (s * .30, y, .04), 'Body'))
            legs.append((bname, (s * .24, y, .26), (s * .30, y, .04), s, back))
    rig = armature('VolcanoSalamander', bones)
    ms = creature_mat_specs('VolcanoSalamander')
    g = Geometry()

    g.oval((0, .06, .34), (.30, .48, .24), SKIN, 'Body', n=20, steps=10, mat_idx=MAT_C_LEATHER, outline=0.9)
    g.oval((0, -.34, .38), (.28, .28, .20), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    g.oval((0, -.42, .28), (.22, .22, .11), IVORY, 'Head', n=14, steps=7, mat_idx=MAT_C_MATTE, outline=0.65)
    add_eye_pair(g, 0.18, -.50, .48, 0.06, 0.052, 0.06, GOLD, 'Head', socket_col=SHAD)
    # Glowing flame gill-frills fanning behind cheeks
    for s in (-1, 1):
        g.sweep_tube([(s * .18, -.26, .44), (s * .48, -.30, .64)], [.095, .016], [GOLD, 'ff8844'], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.68)
        g.sweep_tube([(s * .20, -.22, .38), (s * .44, -.16, .48)], [.072, .014], [TRIM, GOLD], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.6)
    for k in range(5):
        g.oval((0, -.20 + k * .15, .56), (.055, .07, .065), GOLD, 'Body', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.45)
    g.sweep_tube([(0, .38, .32), (.08, .76, .24), (.24, 1.06, .34)], [.16, .085, .018], [TRIM, GOLD, 'ffea96'], 'Tail',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.8)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.082, r_mid=0.064, r_foot=0.078, mat_idx=MAT_C_LEATHER)

    finish_normal(g, rig, 'VolcanoSalamander', ms)
    quad_normal_motion(rig)
    save_normal('salamander', rig)


def bellowsbat():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .04, .86), (0, -.22, .90), 'Root'),
        ('Head', (0, -.24, .92), (0, -.44, .96), 'Body'),
        ('Wing.L', (.18, .02, .90), (.88, .12, 1.10), 'Body'),
        ('Wing.R', (-.18, .02, .90), (-.88, .12, 1.10), 'Body'),
    ]
    rig = armature('BellowsBat', bones)
    ms = creature_mat_specs('BellowsBat')
    g = Geometry()

    g.oval((0, .04, .86), (.22, .32, .22), SKIN, 'Body', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.9)
    g.oval((0, -.26, .92), (.19, .19, .19), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.11, -.41, .95, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col='261e26')
    for s in (-1, 1):
        g.sweep_tube([(s * .10, -.24, 1.06), (s * .22, -.20, 1.28)], [.055, .012], [IVORY, GOLD], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    add_wing_pair(g, 0.18, 0.02, 0.90, 0.72, 0.26, 0.36, TRIM, SHAD, mat_idx=MAT_C_LEATHER)
    # Copper air-bellows pods on wing shoulders
    for s, wb in [(-1, 'Wing.R'), (1, 'Wing.L')]:
        g.oval((s * .42, .08, 1.00), (.16, .18, .10), 'd17b52', wb, n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.75)

    finish_normal(g, rig, 'BellowsBat', ms)
    flyer_normal_motion(rig)
    save_normal('bellowsbat', rig)


def turtle():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .40), (0, -.32, .40), 'Root'),
        ('Head', (0, -.38, .38), (0, -.64, .38), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .32 if back else -.26
            bname = f'{part}.{side}'
            bones.append((bname, (s * .38, y, .32), (s * .42, y, .04), 'Body'))
            legs.append((bname, (s * .38, y, .32), (s * .42, y, .04), s, back))
    rig = armature('VolcanoTurtle', bones)
    ms = creature_mat_specs('VolcanoTurtle')
    g = Geometry()

    g.oval((0, .06, .40), (.50, .56, .28), SHAD, 'Body', n=22, steps=10, mat_idx=MAT_C_METAL, outline=0.95)
    g.oval((0, .08, .56), (.46, .52, .26), TRIM, 'Body', n=22, steps=10, mat_idx=MAT_C_LEATHER, outline=0.92)
    hoop_z(g, (0, .06, .42), 0.535, 0.065, 0.048, IVORY, 'Body', n=26, mat_idx=MAT_C_METAL, outline=0.82, aspect_y=1.10)
    # 5 glowing volcanic spikes erupting from carapace
    for n in range(5):
        x = sin(n * 2.2) * .22
        y = -.24 + n * .14
        add_crystal_spire(g, (x, y, .68), (x * 1.25, y, 1.02), 0.085, GOLD, 'Body', mat_idx=MAT_C_GLASS)
    g.oval((0, -.44, .38), (.24, .24, .20), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.14, -.60, .44, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    add_four_legs(g, legs, SKIN, SHAD, IVORY, r_top=0.115, r_mid=0.095, r_foot=0.105, mat_idx=MAT_C_LEATHER)

    finish_normal(g, rig, 'VolcanoTurtle', ms)
    quad_normal_motion(rig, tail=None)
    save_normal('turtle', rig)


def spark():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .54), (0, 0, 1.06), 'Root'),
        ('Head', (0, 0, .96), (0, 0, 1.44), 'Body'),
    ]
    rig = armature('VolcanoSpark', bones)
    ms = creature_mat_specs('VolcanoSpark')
    g = Geometry()

    g.oval((0, 0, .74), (.26, .25, .32), GOLD, 'Body', n=20, steps=10, mat_idx=MAT_C_GLASS, outline=0.78)
    g.sweep_tube([(0, 0, .94), (.04, .02, 1.44)], [.17, .016], [GOLD, 'fff4be'], 'Head',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.65)
    # 4 radiating flame forks
    for k in range(4):
        a = TAU * k / 4.0 + pi * 0.25
        g.sweep_tube([(cos(a) * .16, sin(a) * .16, .76), (cos(a) * .46, sin(a) * .46, 1.04)],
                     [.095, .014], [TRIM, GOLD], 'Body', n=10, cap_start=True, cap_end=True,
                     mat_idx=MAT_C_GLASS, outline=0.65)
    add_eye_pair(g, 0.10, -.23, .78, 0.052, 0.044, 0.056, 'fff8d6', 'Body', socket_col=SHAD)

    finish_normal(g, rig, 'VolcanoSpark', ms)
    spirit_normal_motion(rig)
    save_normal('spark', rig)


def forgecrab():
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
    rig = armature('ForgeCrab', bones)
    ms = creature_mat_specs('ForgeCrab')
    g = Geometry()

    g.oval((0, .06, .40), (.48, .46, .26), SHAD, 'Body', n=20, steps=10, mat_idx=MAT_C_METAL, outline=0.92)
    g.oval((0, .08, .54), (.44, .42, .24), TRIM, 'Body', n=20, steps=9, mat_idx=MAT_C_METAL, outline=0.9)
    # Glowing magma kiln vent on top of shell
    g.oval((0, .08, .76), (.16, .16, .06), GOLD, 'Body', n=14, steps=6, mat_idx=MAT_C_GLASS, outline=0.45)
    g.oval((0, -.36, .40), (.24, .20, .18), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.85)
    add_eye_pair(g, 0.14, -.52, .48, 0.058, 0.05, 0.06, GOLD, 'Head', socket_col=SHAD)
    add_claw_pair(g, 0.30, -.18, .40, 0.58, -.46, .54, SHAD, TRIM, GOLD)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.18 + .14 * grp + .24 * leg
                g.sweep_tube([(s * .26, y, .34), (s * .54, y, .32), (s * .62, y + .06, .04)],
                             [.058, .050, .022], [TRIM, SHAD, GOLD], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)

    finish_normal(g, rig, 'ForgeCrab', ms)
    crawler_normal_motion(rig, has_arms=True)
    save_normal('forgecrab', rig)


def slaggolem():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .46), (0, 0, 1.04), 'Root'),
        ('Head', (0, -.04, 1.04), (0, -.04, 1.38), 'Body'),
        ('Arm.L', (.44, 0, .86), (.64, -.16, .56), 'Body'),
        ('Arm.R', (-.44, 0, .86), (-.64, -.16, .56), 'Body'),
        ('Leg.L', (.22, 0, .44), (.24, 0, .04), 'Body'),
        ('Leg.R', (-.22, 0, .44), (-.24, 0, .04), 'Body'),
    ]
    rig = armature('SlagGolem', bones)
    ms = creature_mat_specs('SlagGolem')
    g = Geometry()

    g.oval((0, .02, .68), (.44, .34, .44), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_METAL, outline=0.95)
    # Glowing chest firebox + vertical iron grate bars + twin back smokestacks
    add_box(g, (0, -.30, .72), (.40, .14, .30), SHAD, 'Body', mat_idx=MAT_C_METAL, bevel=0.02, outline=0.8)
    for k in (-1, 0, 1):
        add_box(g, (k * .10, -.38, .72), (.045, .04, .20), GOLD, 'Body', mat_idx=MAT_C_GLASS, bevel=0.008, outline=0.4)
    for s in (-1, 1):
        g.sweep_tube([(s * .22, .16, .84), (s * .28, .20, 1.36)], [.10, .09], [SHAD, SHAD], 'Body',
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.82)
        g.oval((s * .28, .20, 1.38), (.07, .07, .04), GOLD, 'Body', n=10, steps=5, mat_idx=MAT_C_GLASS, outline=0.25)
    g.oval((0, -.04, 1.08), (.26, .22, .24), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_METAL, outline=0.9)
    add_eye_pair(g, 0.11, -.24, 1.10, 0.056, 0.048, 0.052, GOLD, 'Head', socket_col=SHAD)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .42, 0, .86), (s * .60, -.14, .58)], [.14, .12], [SHAD, TRIM], ab,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
        g.oval((s * .62, -.16, .54), (.17, .16, .16), IVORY, ab, n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.85)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .22, 0, .44), (s * .24, -.02, .05)], [.14, .13], [SHAD, SKIN], lb,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)

    finish_normal(g, rig, 'SlagGolem', ms)
    biped_normal_motion(rig)
    save_normal('slaggolem', rig)


def slaglobster():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .42), (0, -.32, .42), 'Root'),
        ('Head', (0, -.38, .40), (0, -.60, .40), 'Body'),
        ('Arm.L', (.30, -.20, .40), (.64, -.54, .48), 'Body'),
        ('Arm.R', (-.30, -.20, .40), (-.64, -.54, .48), 'Body'),
        ('Tail', (0, .50, .42), (0, 1.14, .28), 'Body'),
        ('StepA', (0, 0, .32), (0, -.20, .06), 'Body'),
        ('StepB', (0, 0, .32), (0, .20, .06), 'Body'),
    ]
    rig = armature('SlagLobster', bones)
    ms = creature_mat_specs('SlagLobster')
    g = Geometry()

    g.oval((0, .08, .42), (.34, .58, .32), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_METAL, outline=0.92)
    g.oval((0, -.42, .40), (.24, .24, .20), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.14, -.58, .46, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    add_claw_pair(g, 0.28, -.20, .40, 0.60, -.50, .48, SKIN, TRIM, GOLD)
    # Segmented curved armored lobster tail + tail fan
    g.sweep_tube([(0, .48, .42), (.04, .78, .36), (.08, 1.06, .28)], [.18, .12, .07], [SHAD, TRIM, SHAD], 'Tail',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)
    g.beveled_plate([(.08, 1.02, .28), (.30, 1.24, .24), (.08, 1.32, .24), (-.14, 1.24, .24)], (0, 0, 1),
                    half_thick=0.025, bevel_inset=0.01, bevel_depth=0.01, rgb=GOLD, bone='Tail',
                    mat_idx=MAT_C_GLASS, outline=0.75)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.18 + .16 * grp + .26 * leg
                g.sweep_tube([(s * .24, y, .34), (s * .48, y, .30), (s * .54, y + .06, .04)],
                             [.056, .048, .022], [TRIM, SHAD, IVORY], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)

    finish_normal(g, rig, 'SlagLobster', ms)
    crawler_normal_motion(rig, has_arms=True, tail='Tail')
    save_normal('slaglobster', rig)


def ashpriest():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, 1.04), 'Root'),
        ('Head', (0, -.04, 1.06), (0, -.04, 1.66), 'Body'),
        ('Arm.L', (.24, 0, .98), (.42, -.18, .72), 'Body'),
        ('Arm.R', (-.24, 0, .98), (-.42, -.18, .72), 'Body'),
        ('Leg.L', (.14, 0, .38), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.14, 0, .38), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('AshPriest', bones)
    ms = creature_mat_specs('AshPriest')
    g = Geometry()

    g.sweep_tube([(0, .03, .22), (0, .01, .64), (0, 0, 1.04)], [.35, .28, .20], [TRIM, TRIM, SHAD], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.04, 1.20), (.22, .20, .23), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.095, -.20, 1.22, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # Conical ash mitre hat + glowing sun-halo ring behind head (hoop around Y!)
    g.sweep_tube([(0, 0, 1.30), (0, .05, 1.84)], [.26, .018], [SHAD, TRIM], 'Head',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    hoop(g, (0, .06, 1.24), 0.30, 0.042, 0.028, GOLD, 'Head', n=24, mat_idx=MAT_C_GLASS, outline=0.62)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .22, 0, .98), (s * .40, -.18, .72)], [.09, .068], [SKIN, IVORY], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8)
    # Sun-ring brazier staff in left hand (+X)
    g.sweep_tube([(.40, -.18, .20), (.40, -.18, 1.44)], [.030, .025], [SHAD, IVORY], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    hoop(g, (.40, -.18, 1.56), 0.17, 0.042, 0.028, GOLD, 'Arm.L', n=20, mat_idx=MAT_C_GLASS, outline=0.6)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .14, 0, .36), (s * .16, -.02, .05)], [.085, .072], [SHAD, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)

    finish_normal(g, rig, 'AshPriest', ms)
    biped_normal_motion(rig)
    save_normal('ashpriest', rig)


def cinderscorpion():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .40), (0, -.32, .40), 'Root'),
        ('Head', (0, -.38, .38), (0, -.60, .38), 'Body'),
        ('Arm.L', (.30, -.20, .38), (.60, -.54, .50), 'Body'),
        ('Arm.R', (-.30, -.20, .38), (-.60, -.54, .50), 'Body'),
        ('Tail', (0, .44, .44), (0, .28, 1.24), 'Body'),
        ('StepA', (0, 0, .32), (0, -.20, .06), 'Body'),
        ('StepB', (0, 0, .32), (0, .20, .06), 'Body'),
    ]
    rig = armature('CinderScorpion', bones)
    ms = creature_mat_specs('CinderScorpion')
    g = Geometry()

    g.oval((0, .08, .40), (.36, .54, .30), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_METAL, outline=0.92)
    g.oval((0, -.40, .38), (.24, .22, .19), SKIN, 'Head', n=16, steps=8, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.14, -.56, .44, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    add_claw_pair(g, 0.28, -.20, .38, 0.58, -.48, .50, SKIN, TRIM, GOLD)
    # Towering curved ember scorpion tail
    g.sweep_tube([
        (0, .44, .44), (0, .70, .72), (0, .64, 1.04), (0, .38, 1.24), (0, .06, 1.24), (0, -.16, 1.04),
    ], [.14, .12, .10, .088, .076, .016], [SHAD, TRIM, SHAD, TRIM, GOLD, 'fff4bc'], 'Tail',
        n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)
    add_crystal_spire(g, (0, .06, 1.22), (0, -.22, .96), 0.068, GOLD, 'Tail', mat_idx=MAT_C_GLASS)
    for grp, sb in [(0, 'StepA'), (1, 'StepB')]:
        for s in (-1, 1):
            for leg in range(2):
                y = -.20 + .14 * grp + .24 * leg
                g.sweep_tube([(s * .24, y, .34), (s * .52, y, .32), (s * .60, y + .06, .04)],
                             [.055, .048, .022], [TRIM, SHAD, GOLD], sb, n=10,
                             cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)

    finish_normal(g, rig, 'CinderScorpion', ms)
    crawler_normal_motion(rig, has_arms=True, tail='Tail')
    save_normal('cinderscorpion', rig)


def obsidianspire():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .20), (0, 0, 1.56), 'Root'),
        ('Head', (0, -.14, .82), (0, -.30, .96), 'Body'),
    ]
    rig = armature('ObsidianSpire', bones)
    ms = creature_mat_specs('ObsidianSpire')
    g = Geometry()

    # Central towering obsidian magma obelisk + 5 flanking basalt spires (open front window for visor/eyes!)
    add_crystal_spire(g, (0, 0, .06), (.04, 0, 1.68), 0.30, TRIM, 'Body', mat_idx=MAT_C_METAL)
    for k in range(5):
        a = TAU * k / 5.0 + pi * 0.5 - pi / 5.0  # leave clear gap facing -Y front visor
        bx, by = cos(a) * .33, sin(a) * .33
        if by < -0.22:
            h = 0.54
        else:
            h = 0.82 + (k % 3) * 0.22
        add_crystal_spire(g, (bx, by, .04), (bx * 1.35, by * 1.35, h), 0.18, SHAD, 'Body', mat_idx=MAT_C_METAL)
    # Glowing magma visor & piercing eyes mounted cleanly on front face
    add_box(g, (0, -.29, .88), (.32, .08, .11), GOLD, 'Head', mat_idx=MAT_C_GLASS, bevel=0.015, outline=0.6)
    add_eye_pair(g, 0.09, -.34, .90, 0.046, 0.038, 0.050, 'fff6c2', 'Head', socket_col='241c24')

    finish_normal(g, rig, 'ObsidianSpire', ms)
    spirit_normal_motion(rig)
    save_normal('obsidianspire', rig)


if __name__ == '__main__':
    for fn in (salamander, bellowsbat, turtle, spark, forgecrab, slaggolem, slaglobster, ashpriest, cinderscorpion, obsidianspire):
        print(f'=== R5 Volcano: {fn.__name__} ===')
        fn()
    print('Done R5 Volcano (10)!')
