"""Six Secondary Mini-Bosses (Regions 0-5): badger_captain, sand_tortoise, bone_conductor, mire_hydra, frost_mammoth, basalt_drake (1K AO/ORM)."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

from mathutils import Vector

from model_tools import (
    Geometry, reset, armature, action,
    lerp_hex, smoothstep, normalize_weights,
    finalize_stylized_mesh, creature_mat_specs, placeholder_mats,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
)
from forest_bosses import spindle, branch, hoop
from region_bosses import (
    save_boss, hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box, biped_boss_motion,
)
from region_minis_a import quad_mini_motion


# ---- 1. Region 0 Forest Mini-Boss: Timber Badger Captain ----

def badger_captain():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .14, .72), (0, -.40, .76), 'Root'),
        ('Neck', (0, -.48, .80), (0, -.74, .92), 'Body'),
        ('Head', (0, -.74, .92), (0, -1.16, .88), 'Neck'),
        ('Tail', (0, .72, .72), (0, 1.04, .64), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .48 if back else -.38
            bname = f'{part}.{side}'
            top = (s * .38, y, .64)
            foot = (s * .40, y, .06)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('BadgerCaptain', bones)
    ms = creature_mat_specs('BadgerCaptain')
    g = Geometry()

    fur = 'b67247'
    dark = '5f3c31'
    cream = 'e9be90'
    moss = '557850'
    gold = 'edc669'

    # Thick low-slung striped forest badger torso
    g.sweep_tube([
        (0, .74, .70), (0, .32, .78), (0, -.12, .80), (0, -.54, .78),
    ], [.40, .54, .56, .48], [dark, fur, fur, dark], 'Body',
        n=26, aspect=1.24, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.95)

    # Carved timber & moss back-shield saddle plate strapped across back
    add_box(g, (0, .06, 1.24), (.82, .94, .18), moss, 'Body', mat_idx=MAT_C_MATTE, bevel=0.04, outline=0.88)
    add_box(g, (0, .06, 1.33), (.56, .66, .08), gold, 'Body', mat_idx=MAT_C_METAL, bevel=0.02, outline=0.72)

    # Tall captain timber war-banner & club lashed to right flank
    g.sweep_tube([(-.54, .10, .86), (-.62, .06, 1.56), (-.66, .02, 2.26)],
                 [.055, .048, .040], [dark, cream, gold], 'Body',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)
    add_box(g, (-.64, .34, 1.94), (.07, .52, .44), moss, 'Body', mat_idx=MAT_C_MATTE, bevel=0.015, outline=0.82)
    add_box(g, (-.64, .34, 1.94), (.09, .22, .20), gold, 'Body', mat_idx=MAT_C_METAL, bevel=0.01, outline=0.65)

    # Striped badger head with iconic cream dorsal stripe + dark eye masks + round ears
    g.sweep_tube([(0, -.56, .82), (0, -.86, .92), (0, -1.22, .84)],
                 [.34, .30, .14], [dark, cream, dark], 'Head',
                 n=20, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.88)
    # Dark facial mask patches & round ears
    for s in (-1, 1):
        g.oval((s * .20, -.92, .94), (.12, .20, .10), dark, 'Head', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.55)
        g.oval((s * .24, -.72, 1.14), (.10, .06, .11), dark, 'Head', n=14, steps=7, mat_idx=MAT_C_HAIR, outline=0.75)
        g.oval((s * .24, -.75, 1.14), (.06, .04, .06), cream, 'Head', n=12, steps=6, mat_idx=MAT_C_MATTE, outline=0.3)
    add_eye_pair(g, 0.16, -1.04, 0.95, 0.058, 0.052, 0.060, gold, 'Head', socket_col=dark)
    g.oval((0, -1.26, .84), (.08, .06, .06), '2d2224', 'Head', n=12, steps=6, mat_idx=MAT_C_LEATHER, outline=0.4)
    g.oval((0, .86, .70), (.18, .22, .16), cream, 'Tail', n=14, steps=8, mat_idx=MAT_C_HAIR, outline=0.75)

    # Heavy clawed badger legs
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x0, y0, .34), (x1, y1 - .06, .12), (x1, y1 - .08, .03)],
                     [.18, .15, .14, .16], [fur, dark, dark, cream], bname,
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)
        for c in (-1, 0, 1):
            g.sweep_tube([(x1 + c * .05, y1 - .14, .08), (x1 + c * .06, y1 - .28, .04)],
                         [.028, .009], [cream, gold], bname, n=8, cap_start=True, cap_end=True,
                         mat_idx=MAT_C_LEATHER, outline=0.45)

    obj = g.build('BadgerCaptainMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='BadgerCaptain')
    quad_mini_motion(rig)
    save_boss('badger_captain', rig)


# ---- 2. Region 1 Desert Mini-Boss: Oasis Sand Tortoise ----

def sand_tortoise():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .06, .66), (0, -.32, .68), 'Root'),
        ('Neck', (0, -.58, .58), (0, -.88, .66), 'Body'),
        ('Head', (0, -.88, .66), (0, -1.24, .68), 'Neck'),
        ('Tail', (0, .82, .48), (0, 1.14, .42), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .54 if back else -.46
            bname = f'{part}.{side}'
            top = (s * .52, y, .54)
            foot = (s * .56, y, .05)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('SandTortoise', bones)
    ms = creature_mat_specs('SandTortoise')
    g = Geometry()

    sand = 'c58859'
    terracotta = '7a4f50'
    ivory = 'f5d79c'
    teal = '599e9e'
    crystal = '89eae0'

    # Massive domed teal oasis shell + ivory flared rim collar
    g.sweep_tube([
        (0, 0, 0.36), (0, 0, 0.56), (0, 0, 0.88), (0, 0, 1.18), (0, 0, 1.36),
    ], [0.76, 0.88, 0.82, 0.60, 0.24], [ivory, teal, teal, lerp_hex(teal, terracotta, 0.28), teal], 'Body',
        n=28, aspect=0.86, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95)
    # Beveled ivory shell skirt rim ring (horizontal around shell waist, matching elliptical shell!)
    hoop_z(g, (0, 0, 0.50), 0.81, 0.11, 0.075, ivory, 'Body', n=28, mat_idx=MAT_C_MATTE, outline=0.88, aspect_y=1.15)

    # 3 towering mirage crystal spires erupting from the tortoise carapace
    add_crystal_spire(g, (0.0,  0.04, 1.24), (0.0,  0.10, 2.04), 0.17, crystal, 'Body', mat_idx=MAT_C_GLASS)
    add_crystal_spire(g, (0.36, -0.18, 1.06), (0.56, -0.26, 1.72), 0.13, crystal, 'Body', mat_idx=MAT_C_GLASS)
    add_crystal_spire(g, (-0.36, -0.18, 1.06), (-0.56, -0.26, 1.72), 0.13, crystal, 'Body', mat_idx=MAT_C_GLASS)

    # Armored reptile neck & beaked tortoise head
    g.sweep_tube([(0, -.58, .56), (0, -.88, .64)], [.24, .20], [sand, sand], 'Neck',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)
    g.sweep_tube([(0, -.86, .66), (0, -1.10, .70), (0, -1.30, .62)],
                 [.24, .22, .14], [sand, ivory, terracotta], 'Head',
                 n=18, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)
    add_eye_pair(g, 0.15, -1.08, 0.74, 0.06, 0.052, 0.06, crystal, 'Head', socket_col=terracotta)
    g.sweep_tube([(0, .76, .48), (0, 1.12, .40)], [.16, .05], [sand, terracotta], 'Tail',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)

    # 4 heavy pillar legs with ivory claws
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x1, y1, .28), (x1, y1, .04)],
                     [.22, .20, .22], [sand, terracotta, ivory], bname,
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)

    obj = g.build('SandTortoiseMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='SandTortoise')
    quad_mini_motion(rig)
    save_boss('sand_tortoise', rig)


# ---- 3. Region 2 Graveyard Mini-Boss: Bone Conductor ----

def bone_conductor():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, .78), (0, 0, 1.18), 'Root'),
        ('Chest', (0, 0, 1.18), (0, 0, 1.66), 'Body'),
        ('Head', (0, 0, 1.68), (0, 0, 2.06), 'Chest'),
        ('Arm.L', (.44, 0, 1.56), (.56, -.28, 1.00), 'Chest'),
        ('Arm.R', (-.44, 0, 1.56), (-.58, -.40, 1.16), 'Chest'),
        ('Leg.L', (.18, 0, .74), (.20, 0, .06), 'Body'),
        ('Leg.R', (-.18, 0, .74), (-.20, 0, .06), 'Body'),
    ]
    rig = armature('BoneConductor', bones)
    ms = creature_mat_specs('BoneConductor')
    g = Geometry()

    slate = '727088'
    dark = '3d4056'
    plum = '84709c'
    bone_c = 'ded4b8'
    gold = 'eff39c'

    # Tailcoat torso + flaring back coattails
    g.sweep_tube([(0, 0, .76), (0, 0, 1.14), (0, 0, 1.56), (0, 0, 1.66)],
                 [.24, .30, .40, .24], [dark, plum, plum, dark],
                 lambda p: normalize_weights({'Body': 1.0 - smoothstep(1.0, 1.32, p[2]), 'Chest': smoothstep(1.0, 1.32, p[2])}),
                 n=22, aspect=1.28, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9)
    # Sculpted curved tailcoat back-skirt panel
    for s in (-1, 1):
        g.beveled_plate([
            (s * .04, .20, .86), (s * .28, .18, .86), (s * .32, .34, .16), (s * .06, .34, .18),
        ], (0, 1, 0), half_thick=0.04, bevel_inset=0.015, bevel_depth=0.015, rgb=plum, bone='Body',
            mat_idx=MAT_C_MATTE, outline=0.82)

    # Exposed ivory ribcage hoops horizontally encircling chest front
    for rz, rr in [(1.24, .42), (1.36, .45), (1.48, .47)]:
        hoop_z(g, (0, -.02, rz), rr, 0.048, 0.032, bone_c, 'Chest', n=24, mat_idx=MAT_C_MATTE, outline=0.72, aspect_y=0.78)

    # Skeletal legs & conductor dress boots
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([(s * .18, 0, .74), (s * .20, 0, .38), (s * .20, -.04, .06)],
                     [.095, .075, .10], [bone_c, dark, dark], f'Leg.{side}',
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.8)

    # Conductor skull + glowing pale-gold eyes + tall gilded maestro top hat
    g.oval((0, -.02, 1.84), (.21, .21, .23), bone_c, 'Head', n=22, steps=12, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.08, -0.18, 1.86, 0.056, 0.048, 0.058, gold, 'Head', socket_col=dark)
    g.sweep_tube([(0, 0, 2.02), (0, 0, 2.08)], [.36, .34], [dark, dark], 'Head',
                 n=24, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)
    g.sweep_tube([(0, 0, 2.07), (0, 0, 2.50)], [.22, .26], [dark, plum], 'Head',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    hoop_z(g, (0, 0, 2.13), 0.25, 0.04, 0.04, gold, 'Head', n=24, mat_idx=MAT_C_METAL, outline=0.75)

    # Arms + gleaming golden conductor baton in right hand
    for s, side in [(-1, 'R'), (1, 'L')]:
        hy = -.40 if s < 0 else -.26
        hz = 1.16 if s < 0 else 1.00
        g.sweep_tube([(s * .42, 0, 1.54), (s * .52, hy * 0.5, 1.32), (s * .58, hy, hz)],
                     [.11, .09, .08], [plum, dark, bone_c], f'Arm.{side}',
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.82)
    # Conductor baton with glowing tip orb
    g.sweep_tube([(-.58, -.40, 1.16), (-.62, -.92, 1.56), (-.64, -1.24, 1.82)],
                 [.042, .024, .014], [dark, gold, gold], 'Arm.R',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
    g.oval((-.64, -1.26, 1.84), (.075, .075, .075), gold, 'Arm.R', n=14, steps=7, mat_idx=MAT_C_GLASS, outline=0.4)

    obj = g.build('BoneConductorMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='BoneConductor')
    biped_boss_motion(rig)
    save_boss('bone_conductor', rig)


# ---- 4. Region 3 Swamp Mini-Boss: Three-Headed Mire Hydra ----

def mire_hydra():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .18, .72), (0, -.36, .76), 'Root'),
        ('HeadC', (0, -.44, .88), (0, -.92, 1.86), 'Body'),
        ('HeadL', (.28, -.42, .84), (.66, -.84, 1.68), 'Body'),
        ('HeadR', (-.28, -.42, .84), (-.66, -.84, 1.68), 'Body'),
        ('Tail', (0, .68, .66), (0, 1.48, .50), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .46 if back else -.36
            bname = f'{part}.{side}'
            top = (s * .42, y, .64)
            foot = (s * .46, y, .05)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('MireHydra', bones)
    ms = creature_mat_specs('MireHydra')
    g = Geometry()

    bog = '6d9177'
    deep = '3d5b64'
    belly = 'cfd383'
    plum = '986575'
    amber = 'f2bb71'

    # Heavy scaled swamp hydra torso + sweeping tail
    g.sweep_tube([(0, .72, .64), (0, .26, .76), (0, -.18, .80), (0, -.52, .80)],
                 [.38, .54, .56, .48], [deep, bog, bog, deep], 'Body',
                 n=24, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95)
    g.oval((0, -.04, .48), (.46, .58, .22), belly, 'Body', n=18, steps=8, mat_idx=MAT_C_MATTE, outline=0.65)
    g.sweep_tube([(0, .66, .64), (0, 1.12, .56), (0, 1.58, .44), (0, 1.92, .56)],
                 [.30, .20, .12, .05], [deep, bog, plum, amber], 'Tail',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)

    # Three independently rigged sinuous hydra necks & horned reptile heads!
    heads = [
        ('HeadC',  0.00, 1.96, -1.04, 1.00),
        ('HeadL',  0.76, 1.66, -0.88, 0.90),
        ('HeadR', -0.76, 1.60, -0.96, 0.90),
    ]
    for hbone, hx, hz, hy, sc in heads:
        bx = hx * 0.42
        g.sweep_tube([
            (bx, -.40, .82), (hx * 0.72, -.54, hz * 0.68), (hx * 0.94, -.72, hz * 0.94), (hx, hy + .26, hz),
        ], [.22 * sc, .18 * sc, .15 * sc, .16 * sc], [deep, bog, bog, deep], hbone,
            n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)
        # Reptile snout + fin crest
        g.sweep_tube([(hx, hy + .24, hz), (hx, hy, hz - .04), (hx, hy - .26 * sc, hz - .08)],
                     [.20 * sc, .18 * sc, .11 * sc], [deep, bog, plum], hbone,
                     n=16, aspect=1.22, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)
        # Dorsal swamp fin crest behind each head
        g.beveled_plate([
            (hx, hy + .26, hz + .08), (hx, hy + .44, hz + .26 * sc), (hx, hy + .50, hz - .08), (hx, hy + .22, hz - .06),
        ], (1, 0, 0), half_thick=0.025, bevel_inset=0.01, bevel_depth=0.01, rgb=plum, bone=hbone,
            mat_idx=MAT_C_MATTE, outline=0.72)
        # Glowing amber eyes on each head
        for es in (-1, 1):
            g.oval((hx + es * .11 * sc, hy - .06, hz + .08 * sc), (.052 * sc, .048 * sc, .052 * sc),
                   amber, hbone, n=12, steps=6, mat_idx=MAT_C_GLASS, outline=0.35)

    # 4 heavy swamp legs
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x1, y1, .32), (x1, y1, .04)],
                     [.19, .16, .18], [deep, bog, belly], bname,
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)

    obj = g.build('MireHydraMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='MireHydra')
    quad_mini_motion(
        rig, head_bone='HeadC', neck_bone=None, tail_bone='Tail',
        extra_idle={'HeadL': (5, 0, 14), 'HeadR': (-5, 0, -14)},
        extra_atk={'HeadL': (24, 0, -12), 'HeadR': (24, 0, 12)},
    )
    save_boss('mire_hydra', rig)


# ---- 5. Region 4 Snow Mini-Boss: Glacier Frost Mammoth ----

def frost_mammoth():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .18, 1.02), (0, -.42, 1.12), 'Root'),
        ('Head', (0, -.58, 1.24), (0, -1.06, 1.24), 'Body'),
        ('Trunk', (0, -1.04, 1.16), (0, -1.36, .42), 'Head'),
        ('Tail', (0, .84, .96), (0, 1.16, .74), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .52 if back else -.44
            bname = f'{part}.{side}'
            top = (s * .44, y, .88)
            foot = (s * .46, y, .05)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('FrostMammoth', bones)
    ms = creature_mat_specs('FrostMammoth')
    g = Geometry()

    coat = '8db4c5'
    deep = '465e7a'
    ivory = 'f4ebd8'
    steel = '7a839e'
    frost = 'a3f4f4'

    # Massive humped shaggy glacier mammoth body
    g.sweep_tube([
        (0, .82, .92), (0, .38, 1.06), (0, -.12, 1.18), (0, -.58, 1.26),
    ], [.48, .66, .72, .68], [deep, coat, coat, deep], 'Body',
        n=26, aspect=0.96, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.95)
    # Shoulder ice crest + shaggy fringe skirt
    add_crystal_spire(g, (0, -.26, 1.78), (0, -.12, 2.26), 0.14, frost, 'Body', mat_idx=MAT_C_GLASS)
    g.sweep_tube([(0, .80, .96), (0, 1.08, .76), (0, 1.18, .62)],
                 [.10, .06, .09], [deep, deep, ivory], 'Tail',
                 n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.72)

    # High domed mammoth head + wide furry ears
    g.oval((0, -.78, 1.38), (.46, .42, .48), coat, 'Head', n=22, steps=12, mat_idx=MAT_C_HAIR, outline=0.92)
    for s in (-1, 1):
        g.oval((s * .50, -.70, 1.38), (.10, .24, .32), deep, 'Head', n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.8)
    add_eye_pair(g, 0.28, -1.04, 1.44, 0.068, 0.058, 0.068, frost, 'Head', socket_col=deep)

    # Articulated curling trunk
    g.sweep_tube([
        (0, -1.06, 1.22), (0, -1.26, .96), (0, -1.34, .64), (0, -1.28, .40), (0, -1.42, .38),
    ], [.20, .16, .13, .10, .08], [coat, coat, deep, deep, steel], 'Trunk',
        n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)

    # Massive upward-sweeping curved ivory-ice tusks
    for s in (-1, 1):
        g.sweep_tube([
            (s * .24, -1.04, 1.12), (s * .44, -1.42, .98), (s * .52, -1.78, 1.16), (s * .42, -1.96, 1.52),
        ], [.105, .090, .068, .020], [ivory, ivory, lerp_hex(ivory, frost, 0.4), frost], 'Head',
            n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)

    # 4 heavy pillar legs
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x1, y1, .44), (x1, y1, .04)],
                     [.26, .22, .24], [coat, deep, ivory], bname,
                     n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.9)

    obj = g.build('FrostMammothMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='FrostMammoth')
    quad_mini_motion(
        rig, head_bone='Head', neck_bone=None, tail_bone='Tail',
        extra_idle={'Trunk': (-10, 0, 8)},
        extra_atk={'Trunk': (-45, 0, 0)},
    )
    save_boss('frost_mammoth', rig)


# ---- 6. Region 5 Volcano Mini-Boss: Basalt Drake ----

def basalt_drake():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .14, .78), (0, -.38, .86), 'Root'),
        ('Neck', (0, -.46, .92), (0, -.84, 1.38), 'Body'),
        ('Head', (0, -.84, 1.38), (0, -1.32, 1.36), 'Neck'),
        ('Tail', (0, .64, .72), (0, 1.66, .54), 'Body'),
        ('Wing.L', (.40, -.12, 1.06), (1.38, .22, 1.56), 'Body'),
        ('Wing.R', (-.40, -.12, 1.06), (-1.38, .22, 1.56), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .46 if back else -.38
            bname = f'{part}.{side}'
            top = (s * .38, y, .70)
            foot = (s * .42, y, .05)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('BasaltDrake', bones)
    ms = creature_mat_specs('BasaltDrake')
    g = Geometry()

    basalt = '46404d'
    cinder = '8d5f5f'
    magma = 'ffad60'
    copper = 'ae6047'
    horn_c = 'dec59d'

    # Angular armored volcanic drake torso + glowing belly scales
    g.sweep_tube([(0, .68, .72), (0, .22, .84), (0, -.22, .88), (0, -.52, .90)],
                 [.34, .48, .50, .42], [basalt, cinder, cinder, basalt], 'Body',
                 n=22, aspect=1.10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95)
    g.oval((0, -.08, .56), (.38, .54, .22), copper, 'Body', n=18, steps=8, mat_idx=MAT_C_MATTE, outline=0.65)

    # 5 glowing magma dorsal spine plates running neck -> tail
    for px, py, pz, r, h, bn in [
        (0, -.64, 1.24, 0.08, 0.30, 'Neck'),
        (0, -.32, 1.26, 0.11, 0.42, 'Body'),
        (0,  .06, 1.26, 0.12, 0.46, 'Body'),
        (0,  .44, 1.14, 0.10, 0.38, 'Body'),
        (0,  .96, .88,  0.09, 0.34, 'Tail'),
    ]:
        add_crystal_spire(g, (px, py, pz), (px, py + 0.14, pz + h), r, magma, bn, mat_idx=MAT_C_GLASS)

    # Sweeping spiked ember tail
    g.sweep_tube([(0, .62, .72), (0, 1.14, .64), (0, 1.66, .52), (0, 2.02, .68)],
                 [.28, .19, .12, .05], [basalt, cinder, basalt, magma], 'Tail',
                 n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)

    # Neck + horned basalt drake head + glowing magma eyes
    g.sweep_tube([(0, -.46, .92), (0, -.70, 1.18), (0, -.88, 1.38)],
                 [.28, .24, .22], [cinder, basalt, basalt], 'Neck',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)
    g.sweep_tube([(0, -.84, 1.38), (0, -1.14, 1.38), (0, -1.40, 1.30)],
                 [.24, .20, .12], [basalt, cinder, basalt], 'Head',
                 n=18, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.9)
    add_eye_pair(g, 0.14, -1.10, 1.44, 0.06, 0.052, 0.056, magma, 'Head', socket_col='261e26')
    for s in (-1, 1):
        g.sweep_tube([(s * .14, -.90, 1.50), (s * .28, -.68, 1.74), (s * .34, -.46, 1.94)],
                     [.068, .048, .016], [basalt, horn_c, magma], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)

    # Sculpted angular watertight bat/drake wings (bone arm + beveled volcanic wing membrane!)
    for s, side in [(-1, 'R'), (1, 'L')]:
        wb = f'Wing.{side}'
        p0 = (s * .38, -.12, 1.06)
        p1 = (s * .96,  .06, 1.66)
        p2 = (s * 1.48, .32, 1.32)
        p3 = (s * 1.06, .34, .82)
        p4 = (s * .44,  .26, .90)
        # Leading wing spar bone
        g.sweep_tube([p0, p1, p2], [.085, .068, .036], [basalt, copper, magma], wb,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)
        # Thick watertight wing membrane (beveled_plate guarantees proper outward normals, zero cull_front bugs!)
        g.beveled_plate([p0, p1, p2, p3, p4], (0, -1, 0), half_thick=0.032, bevel_inset=0.015, bevel_depth=0.012,
                        rgb=copper, bone=wb, mat_idx=MAT_C_MATTE, outline=0.82)

    # 4 clawed obsidian legs
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x1, y1, .34), (x1, y1, .04)],
                     [.19, .15, .17], [basalt, cinder, horn_c], bname,
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.88)

    obj = g.build('BasaltDrakeMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='BasaltDrake')
    quad_mini_motion(
        rig, head_bone='Head', neck_bone='Neck', tail_bone='Tail',
        extra_idle={'Wing.L': (0, -10, 0), 'Wing.R': (0, 10, 0)},
        extra_atk={'Wing.L': (-18, -32, 0), 'Wing.R': (-18, 32, 0)},
    )
    save_boss('basalt_drake', rig)


if __name__ == '__main__':
    for fn in (badger_captain, sand_tortoise, bone_conductor, mire_hydra, frost_mammoth, basalt_drake):
        print(f'=== Building mini-boss B: {fn.__name__} ===')
        fn()
    print('Done building 6 secondary mini-bosses!')
