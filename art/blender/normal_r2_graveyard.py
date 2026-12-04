"""Region 2 (Graveyard) 10 normal monsters: candle, crow, graveguard, lamplighter, armor, bonehound, gravearcher, coffin, bellwisp, shroudweaver."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

from normal_common import (
    Geometry, reset, armature, lerp_hex, normalize_weights,
    creature_mat_specs, finish_normal, save_normal, PALETTES,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    hoop, hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box,
    add_wing_pair, add_four_legs, add_bow,
    quad_normal_motion, biped_normal_motion, flyer_normal_motion, spirit_normal_motion,
)

SKIN, SHAD, IVORY, TRIM, GOLD = PALETTES[2]


def candle():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .48), (0, 0, 1.00), 'Root'),
        ('Head', (0, 0, 1.00), (0, 0, 1.46), 'Body'),
    ]
    rig = armature('HauntCandle', bones)
    ms = creature_mat_specs('HauntCandle')
    g = Geometry()

    # Wax body + sculpted wax drips + glowing flame plume
    g.sweep_tube([(0, 0, .42), (0, 0, .72), (0, 0, 1.02)], [.24, .27, .24], [IVORY, IVORY, lerp_hex(IVORY, GOLD, 0.2)], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9)
    hoop_z(g, (0, 0, .42), 0.30, 0.08, 0.032, SHAD, 'Body', n=20, mat_idx=MAT_C_METAL, outline=0.78)
    for dx, dy, h in [(.15, -.16, .24), (-.18, -.12, .18), (.06, .20, .22)]:
        g.sweep_tube([(dx, dy, 1.00), (dx * 1.06, dy * 1.06, 1.00 - h)], [.055, .036], [IVORY, IVORY], 'Body',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.55)
    add_eye_pair(g, 0.10, -.24, .78, 0.052, 0.044, 0.056, GOLD, 'Body', socket_col=SHAD)
    # Floating spectral flame crown
    g.sweep_tube([(0, 0, 1.02), (.02, 0, 1.18), (.05, .02, 1.44)], [.12, .16, .016], [GOLD, 'fff7c6', GOLD], 'Head',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.55)

    finish_normal(g, rig, 'HauntCandle', ms)
    spirit_normal_motion(rig)
    save_normal('candle', rig)


def crow():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .06, .84), (0, -.20, .92), 'Root'),
        ('Head', (0, -.24, .94), (0, -.52, .94), 'Body'),
        ('Wing.L', (.18, .02, .90), (.88, .12, 1.12), 'Body'),
        ('Wing.R', (-.18, .02, .90), (-.88, .12, 1.12), 'Body'),
    ]
    rig = armature('GraveCrow', bones)
    ms = creature_mat_specs('GraveCrow')
    g = Geometry()

    g.oval((0, .04, .88), (.22, .36, .22), SHAD, 'Body', n=18, steps=9, mat_idx=MAT_C_HAIR, outline=0.9)
    g.oval((0, -.28, .95), (.19, .20, .19), SHAD, 'Head', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.88)
    add_eye_pair(g, 0.12, -.42, .98, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col='201f2b')
    g.sweep_tube([(0, -.42, .94), (0, -.70, .88)], [.078, .010], [IVORY, IVORY], 'Head',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    # Fanned tail feathers
    g.beveled_plate([(0, .34, .88), (.20, .68, .92), (0, .74, .92), (-.20, .68, .92)], (0, 0, 1),
                    half_thick=0.022, bevel_inset=0.01, bevel_depth=0.01, rgb=TRIM, bone='Body',
                    mat_idx=MAT_C_HAIR, outline=0.75)
    add_wing_pair(g, 0.18, 0.02, 0.90, 0.72, 0.28, 0.36, SHAD, TRIM, mat_idx=MAT_C_HAIR)

    finish_normal(g, rig, 'GraveCrow', ms)
    flyer_normal_motion(rig)
    save_normal('crow', rig)


def graveguard():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .94), 'Root'),
        ('Head', (0, -.04, .96), (0, -.04, 1.34), 'Body'),
        ('Arm.L', (.32, 0, .86), (.46, -.16, .62), 'Body'),
        ('Arm.R', (-.32, 0, .86), (-.44, -.24, .64), 'Body'),
        ('Leg.L', (.16, 0, .44), (.18, 0, .04), 'Body'),
        ('Leg.R', (-.16, 0, .44), (-.18, 0, .04), 'Body'),
    ]
    rig = armature('GraveGuard', bones)
    ms = creature_mat_specs('GraveGuard')
    g = Geometry()

    g.oval((0, .02, .66), (.32, .26, .38), TRIM, 'Body', n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.92)
    # Domed iron cemetery helmet + glowing visor bar
    g.sweep_tube([(0, -.04, .96), (0, -.04, 1.16), (0, -.04, 1.32)], [.25, .26, .14], [SHAD, SHAD, SKIN], 'Head',
                 n=20, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9)
    add_box(g, (0, -.24, 1.08), (.36, .08, .08), IVORY, 'Head', mat_idx=MAT_C_METAL, bevel=0.015, outline=0.68)
    add_box(g, (0, -.29, 1.08), (.26, .03, .03), GOLD, 'Head', mat_idx=MAT_C_GLASS, bevel=0.005, outline=0.3)
    # Tower shield on right arm (-X) + baton/spear in left arm (+X)
    add_box(g, (-.44, -.30, .72), (.38, .12, .64), SHAD, 'Arm.R', mat_idx=MAT_C_METAL, bevel=0.025, outline=0.9)
    add_box(g, (-.44, -.36, .72), (.24, .05, .44), IVORY, 'Arm.R', mat_idx=MAT_C_METAL, bevel=0.015, outline=0.7)
    g.sweep_tube([(.32, 0, .86), (.46, -.16, .62)], [.09, .072], [SKIN, IVORY], 'Arm.L',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)
    g.sweep_tube([(.46, -.18, .28), (.46, -.18, 1.24)], [.035, .032], [SHAD, GOLD], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .16, 0, .44), (s * .18, -.02, .05)], [.10, .088], [SHAD, SKIN], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.82)

    finish_normal(g, rig, 'GraveGuard', ms)
    biped_normal_motion(rig)
    save_normal('graveguard', rig)


def lamplighter():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .96), 'Root'),
        ('Head', (0, -.02, .98), (0, -.02, 1.38), 'Body'),
        ('Arm.L', (.28, 0, .88), (.44, -.18, .66), 'Body'),
        ('Arm.R', (-.28, 0, .88), (-.44, -.18, .66), 'Body'),
        ('Leg.L', (.15, 0, .38), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.15, 0, .38), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('Lamplighter', bones)
    ms = creature_mat_specs('Lamplighter')
    g = Geometry()

    g.sweep_tube([(0, .03, .20), (0, .01, .58), (0, 0, .96)], [.38, .30, .22], [SHAD, TRIM, TRIM], 'Body',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.92)
    g.oval((0, -.03, 1.06), (.22, .20, .21), SKIN, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.095, -.20, 1.08, 0.05, 0.042, 0.052, GOLD, 'Head', socket_col=SHAD)
    # Wide conical cemetery hat + brass band
    g.sweep_tube([(0, -.02, 1.20), (0, -.02, 1.26), (0, -.02, 1.44)], [.42, .28, .12], [SHAD, SHAD, TRIM], 'Head',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)
    hoop_z(g, (0, -.02, 1.26), 0.27, 0.04, 0.032, GOLD, 'Head', n=20, mat_idx=MAT_C_METAL, outline=0.68)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .26, 0, .88), (s * .42, -.16, .66)], [.088, .068], [TRIM, IVORY], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.8)
    # Street-lantern staff in left hand (+X)
    g.sweep_tube([(.44, -.18, .20), (.44, -.18, 1.48)], [.032, .028], [IVORY, SHAD], 'Arm.L',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.75)
    g.oval((.44, -.18, 1.32), (.13, .13, .17), GOLD, 'Arm.L', n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.52)
    hoop_z(g, (.44, -.18, 1.46), 0.14, 0.04, 0.03, SHAD, 'Arm.L', n=16, mat_idx=MAT_C_METAL, outline=0.68)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .15, 0, .34), (s * .16, -.02, .04)], [.085, .078], [SHAD, SKIN], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)

    finish_normal(g, rig, 'Lamplighter', ms)
    biped_normal_motion(rig)
    save_normal('lamplighter', rig)


def armor():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .48), (0, 0, 1.02), 'Root'),
        ('Head', (0, -.02, 1.04), (0, -.02, 1.42), 'Body'),
        ('Arm.L', (.38, 0, .94), (.52, -.18, .66), 'Body'),
        ('Arm.R', (-.38, 0, .94), (-.52, -.22, .66), 'Body'),
        ('Leg.L', (.18, 0, .46), (.20, 0, .04), 'Body'),
        ('Leg.R', (-.18, 0, .46), (-.20, 0, .04), 'Body'),
    ]
    rig = armature('PhantomArmor', bones)
    ms = creature_mat_specs('PhantomArmor')
    g = Geometry()

    # Heavy plated cuirass + pauldrons + crested greathelm
    g.sweep_tube([(0, 0, .46), (0, 0, .78), (0, 0, 1.02)], [.30, .38, .32], [SHAD, TRIM, SHAD], 'Body',
                 n=20, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.95)
    for s in (-1, 1):
        g.oval((s * .38, 0, .96), (.16, .16, .13), SKIN, 'Body', n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.82)
    g.sweep_tube([(0, -.02, 1.02), (0, -.02, 1.24), (0, -.02, 1.38)], [.24, .24, .18], [SHAD, SKIN, SHAD], 'Head',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.92)
    add_box(g, (0, -.23, 1.18), (.34, .06, .08), IVORY, 'Head', mat_idx=MAT_C_METAL, bevel=0.015, outline=0.65)
    add_box(g, (0, -.27, 1.18), (.24, .03, .03), GOLD, 'Head', mat_idx=MAT_C_GLASS, bevel=0.005, outline=0.3)
    # Plum helmet crest
    g.beveled_plate([(0, -.12, 1.34), (0, .06, 1.56), (0, .24, 1.46), (0, .14, 1.30)], (1, 0, 0),
                    half_thick=0.032, bevel_inset=0.012, bevel_depth=0.012, rgb=TRIM, bone='Head',
                    mat_idx=MAT_C_HAIR, outline=0.78)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .36, 0, .92), (s * .50, -.18, .66)], [.11, .09], [SHAD, IVORY], ab,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)
    # Broad steel greatsword in right hand (-X)
    g.sweep_tube([(-.50, -.20, .54), (-.50, -.22, .74)], [.035, .035], [SHAD, GOLD], 'Arm.R',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65)
    add_box(g, (-.50, -.24, .76), (.22, .05, .05), GOLD, 'Arm.R', mat_idx=MAT_C_METAL, bevel=0.01, outline=0.65)
    g.beveled_plate([(-.50, -.22, .78), (-.50, -.36, 1.44), (-.50, -.42, 1.62), (-.50, -.20, 1.48), (-.50, -.14, .78)],
                    (1, 0, 0), half_thick=0.026, bevel_inset=0.012, bevel_depth=0.012, rgb=IVORY, bone='Arm.R',
                    mat_idx=MAT_C_METAL, outline=0.85)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .18, 0, .46), (s * .20, -.02, .05)], [.12, .11], [SHAD, SKIN], lb,
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)

    finish_normal(g, rig, 'PhantomArmor', ms)
    biped_normal_motion(rig)
    save_normal('armor', rig)


def bonehound():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .10, .54), (0, -.32, .56), 'Root'),
        ('Head', (0, -.38, .66), (0, -.84, .62), 'Body'),
        ('Tail', (0, .58, .54), (0, 1.02, .62), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .38 if back else -.34
            bname = f'{part}.{side}'
            bones.append((bname, (s * .28, y, .46), (s * .30, y, .04), 'Body'))
            legs.append((bname, (s * .28, y, .46), (s * .30, y, .04), s, back))
    rig = armature('BoneHound', bones)
    ms = creature_mat_specs('BoneHound')
    g = Geometry()

    # Lean undead hound body + 5 exposed ivory rib hoops around Y-axis spine!
    g.oval((0, .08, .54), (.26, .54, .26), SHAD, 'Body', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    for k in range(5):
        hoop(g, (0, .32 - k * .14, .54), 0.29, 0.042, 0.030, IVORY, 'Body', n=20, mat_idx=MAT_C_MATTE, outline=0.72)
    # Ivory hound skull + elongated jaw + glowing eyes
    g.oval((0, -.48, .68), (.23, .26, .24), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.9)
    g.sweep_tube([(0, -.58, .64), (0, -.92, .60)], [.14, .085], [IVORY, IVORY], 'Head',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.82)
    add_eye_pair(g, 0.14, -.66, .74, 0.056, 0.048, 0.056, GOLD, 'Head', socket_col=SHAD)
    g.sweep_tube([(0, .54, .56), (.08, .86, .62), (.12, 1.06, .74)], [.07, .045, .016], [IVORY, SHAD, IVORY], 'Tail',
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.72)
    add_four_legs(g, legs, IVORY, SHAD, IVORY, r_top=0.085, r_mid=0.062, r_foot=0.082, mat_idx=MAT_C_MATTE)

    finish_normal(g, rig, 'BoneHound', ms)
    quad_normal_motion(rig)
    save_normal('bonehound', rig)


def gravearcher():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .98), 'Root'),
        ('Head', (0, -.04, 1.00), (0, -.04, 1.32), 'Body'),
        ('Arm.L', (.20, 0, .90), (.38, -.22, .74), 'Body'),
        ('Arm.R', (-.20, 0, .90), (-.40, -.26, .76), 'Body'),
        ('Leg.L', (.14, 0, .44), (.15, 0, .04), 'Body'),
        ('Leg.R', (-.14, 0, .44), (-.15, 0, .04), 'Body'),
    ]
    rig = armature('GraveArcher', bones)
    ms = creature_mat_specs('GraveArcher')
    g = Geometry()

    g.sweep_tube([(0, .04, .44), (0, .02, .74), (0, 0, .98)], [.22, .20, .16], [TRIM, TRIM, SHAD], 'Body',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9)
    # Quiver of graveyard arrows on back
    g.sweep_tube([(.12, .20, .62), (.18, .24, 1.04)], [.08, .09], [SHAD, IVORY], 'Body',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
    g.oval((0, -.04, 1.16), (.21, .19, .21), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.085, -.20, 1.18, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .18, 0, .90), (s * .40, -.24, .74)], [.062, .048], [IVORY, IVORY], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.78)
    add_bow(g, (-.42, -.26, .76), 0.44, 'a39b86', IVORY, 'Arm.R')
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .14, 0, .44), (s * .15, -.02, .04)], [.072, .062], [IVORY, SHAD], lb,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.78)

    finish_normal(g, rig, 'GraveArcher', ms)
    biped_normal_motion(rig)
    save_normal('gravearcher', rig)


def coffin():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, .04, .32), (0, .04, 1.48), 'Root'),
        ('Head', (0, -.14, 1.24), (0, -.26, 1.40), 'Body'),
        ('Arm.L', (.34, -.20, .92), (.54, -.44, .92), 'Body'),
        ('Arm.R', (-.34, -.20, .92), (-.48, -.32, .88), 'Body'),
        ('Leg.L', (.24, 0, .30), (.24, 0, .04), 'Body'),
        ('Leg.R', (-.24, 0, .30), (-.24, 0, .04), 'Body'),
    ]
    rig = armature('WalkingCoffin', bones)
    ms = creature_mat_specs('WalkingCoffin')
    g = Geometry()

    wood = 'a4886e'
    add_box(g, (0, .04, .92), (.70, .44, 1.38), SHAD, 'Body', mat_idx=MAT_C_LEATHER, bevel=0.04, outline=0.95)
    add_box(g, (0, -.18, .92), (.56, .08, 1.20), wood, 'Body', mat_idx=MAT_C_MATTE, bevel=0.02, outline=0.8)
    # Carved ivory cross emblem on coffin lid
    add_box(g, (0, -.24, 1.02), (.34, .05, .08), IVORY, 'Body', mat_idx=MAT_C_METAL, bevel=0.01, outline=0.65)
    add_box(g, (0, -.24, 1.02), (.08, .05, .44), IVORY, 'Body', mat_idx=MAT_C_METAL, bevel=0.01, outline=0.65)
    add_eye_pair(g, 0.14, -.24, 1.32, 0.058, 0.048, 0.058, GOLD, 'Head', socket_col='201d28')
    # Half-hinged slamming coffin lid door on Arm.L
    g.beveled_plate([(.30, -.22, .34), (.62, -.48, .34), (.62, -.48, 1.50), (.30, -.22, 1.50)], (0, -1, 0),
                    half_thick=0.042, bevel_inset=0.018, bevel_depth=0.018, rgb=TRIM, bone='Arm.L',
                    mat_idx=MAT_C_LEATHER, outline=0.88)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .24, 0, .30), (s * .24, -.04, .05)], [.11, .095], [SKIN, IVORY], lb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)

    finish_normal(g, rig, 'WalkingCoffin', ms)
    biped_normal_motion(rig)
    save_normal('coffin', rig)


def bellwisp():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .56), (0, 0, 1.18), 'Root'),
        ('Head', (0, 0, .86), (0, 0, 1.24), 'Body'),
    ]
    rig = armature('BellWisp', bones)
    ms = creature_mat_specs('BellWisp')
    g = Geometry()

    # Golden cemetery bell dome + horizontal ivory rim (hoop_z!) + top loop (hoop!)
    g.sweep_tube([(0, 0, .56), (0, 0, .74), (0, 0, .98), (0, 0, 1.16)], [.40, .34, .26, .14],
                 [GOLD, GOLD, lerp_hex(GOLD, TRIM, 0.25), GOLD], 'Body',
                 n=24, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.92)
    hoop_z(g, (0, 0, .56), 0.41, 0.055, 0.045, IVORY, 'Body', n=24, mat_idx=MAT_C_METAL, outline=0.8)
    hoop(g, (0, 0, 1.25), 0.11, 0.035, 0.028, IVORY, 'Body', n=18, mat_idx=MAT_C_METAL, outline=0.72)
    g.oval((0, 0, .48), (.11, .11, .16), SHAD, 'Body', n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.65)
    add_eye_pair(g, 0.14, -.28, .88, 0.058, 0.048, 0.06, GOLD, 'Head', socket_col=SHAD)
    for s in (-1, 1):
        g.sweep_tube([(s * .20, .06, .56), (s * .36, .16, .18)], [.085, .016], [SKIN, IVORY], 'Body',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.68)

    finish_normal(g, rig, 'BellWisp', ms)
    spirit_normal_motion(rig)
    save_normal('bellwisp', rig)


def shroudweaver():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .15), None),
        ('Body', (0, 0, .44), (0, 0, .98), 'Root'),
        ('Head', (0, -.04, 1.00), (0, -.04, 1.48), 'Body'),
        ('Arm.L', (.22, 0, .88), (.46, -.22, .68), 'Body'),
        ('Arm.R', (-.22, 0, .88), (-.46, -.22, .68), 'Body'),
        ('Leg.L', (.15, 0, .42), (.16, 0, .04), 'Body'),
        ('Leg.R', (-.15, 0, .42), (-.16, 0, .04), 'Body'),
    ]
    rig = armature('ShroudWeaver', bones)
    ms = creature_mat_specs('ShroudWeaver')
    g = Geometry()

    g.sweep_tube([(0, .04, .42), (0, .02, .74), (0, 0, .98)], [.26, .24, .18], [TRIM, TRIM, SHAD], 'Body',
                 n=20, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.92)
    # 4 hanging ivory shroud ribbons behind torso
    for k in range(4):
        x = (k - 1.5) * 0.11
        g.sweep_tube([(x, .16, .74), (x * 1.4, .28, .18)], [.055, .016], [IVORY, IVORY], 'Body',
                     n=8, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.65)
    g.oval((0, -.04, 1.14), (.21, .19, .21), IVORY, 'Head', n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.085, -.20, 1.16, 0.048, 0.042, 0.05, GOLD, 'Head', socket_col=SHAD)
    # Pointed weaver hood
    g.sweep_tube([(0, .02, 1.18), (0, .08, 1.52)], [.28, .022], [SKIN, TRIM], 'Head',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    # Twin pairs of weaver arms + glowing spectral thread needles
    for s, ab in [(-1, 'Arm.R'), (1, 'Arm.L')]:
        g.sweep_tube([(s * .20, 0, .88), (s * .44, -.22, .74)], [.065, .048], [IVORY, IVORY], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.78)
        g.sweep_tube([(s * .20, 0, .70), (s * .52, -.16, .48)], [.055, .035], [SKIN, GOLD], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_GLASS, outline=0.68)
    for s, lb in [(-1, 'Leg.R'), (1, 'Leg.L')]:
        g.sweep_tube([(s * .15, 0, .42), (s * .16, -.02, .04)], [.075, .065], [IVORY, SHAD], lb,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.78)

    finish_normal(g, rig, 'ShroudWeaver', ms)
    biped_normal_motion(rig)
    save_normal('shroudweaver', rig)


if __name__ == '__main__':
    for fn in (candle, crow, graveguard, lamplighter, armor, bonehound, gravearcher, coffin, bellwisp, shroudweaver):
        print(f'=== R2 Graveyard: {fn.__name__} ===')
        fn()
    print('Done R2 Graveyard (10)!')
