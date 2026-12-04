"""Five Primary Mini-Bosses (Regions 1-5): worm, bellman, catfish, ram, smith (1K AO/ORM)."""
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


def quad_mini_motion(rig, head_bone='Head', neck_bone='Neck', tail_bone='Tail', extra_idle=None, extra_atk=None):
    """Reusable 7-clip animation set for quadruped mini-bosses."""
    ei = extra_idle or {}
    ea = extra_atk or {}
    idle_mid = {'Body': (0, 0, 0, 0, 0, .03), head_bone: (-4, 0, 7), **ei}
    if neck_bone:
        idle_mid[neck_bone] = (3, 0, -4)
    if tail_bone:
        idle_mid[tail_bone] = (5, 0, 14)
    action(rig, 'Idle', [(1, {}), (42, idle_mid), (84, {})])

    def trot(s):
        p = {
            'Body': (4 * abs(s), -s * 4, s * 4, 0, 0, .05 * abs(s)),
            head_bone: (-3, 0, -s * 5),
            'Fore.L': (-s * 28, 0, 0), 'Fore.R': (s * 28, 0, 0),
            'Hind.L': (s * 26, 0, 0), 'Hind.R': (-s * 26, 0, 0),
        }
        if neck_bone:
            p[neck_bone] = (4, 0, -s * 4)
        if tail_bone:
            p[tail_bone] = (6, 0, -s * 14)
        return p

    action(rig, 'Run', [(1, trot(1)), (10, trot(0)), (19, trot(-1)), (28, trot(0)), (36, trot(1))])
    wind = {'Body': (-14, 0, 0, 0, .08, .06), head_bone: (-18, 0, 0),
            'Fore.L': (-35, 0, 0), 'Fore.R': (-35, 0, 0), 'Hind.L': (16, 0, 0), 'Hind.R': (16, 0, 0)}
    hit = {'Body': (18, 0, 0, 0, -.12, -.05), head_bone: (22, 0, 0),
           'Fore.L': (28, 0, 0), 'Fore.R': (28, 0, 0), 'Hind.L': (-18, 0, 0), 'Hind.R': (-18, 0, 0), **ea}
    if neck_bone:
        wind[neck_bone] = (-14, 0, 0)
        hit[neck_bone] = (18, 0, 0)
    action(rig, 'Windup', [(1, {}), (22, wind), (34, wind)])
    action(rig, 'Attack', [(1, wind), (6, hit), (16, hit), (24, {'Body': (8, 0, 0), head_bone: (8, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (18, {'Body': (6, 0, 0)}), (36, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Body': (-12, 8, 6), head_bone: (-16, 0, 12)}), (15, {})])
    fallen = {'Root': (0, 82, 0, 0, 0, .42), 'Fore.L': (20, 0, 0), 'Hind.L': (-15, 0, 0)}
    action(rig, 'Death', [(1, {}), (12, {'Body': (-15, 0, 0)}), (32, fallen), (48, fallen)])


# ---- 1. Region 1 Desert Mini-Boss: Ringed Sand Worm ----

def worm():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .82, .38), (0, .15, .44), 'Root'),
        ('Mid', (0, .15, .44), (0, -.36, 1.05), 'Body'),
        ('Head', (0, -.36, 1.05), (0, -.82, 1.56), 'Mid'),
    ]
    rig = armature('SandWorm', bones)
    ms = creature_mat_specs('SandWorm')
    g = Geometry()

    sand = 'c88a5a'
    sand_sh = '845249'
    ivory = 'f4d79d'
    teal = '599d9d'
    crystal = '89eae0'
    gold = 'eeb85c'

    def worm_w(p):
        t = smoothstep(-0.85, 0.95, p[1])
        z_hi = smoothstep(0.55, 1.28, p[2])
        return normalize_weights({
            'Body': max(0.0, t * 0.95),
            'Mid': max(0.05, (1.0 - abs(t - 0.5) * 1.8) * (1.0 - z_hi * 0.45)),
            'Head': max(0.0, z_hi * 1.25),
        })

    # Coiled rising sand-worm torso (10 sculpted segments from rear coil up to rearing head)
    pts = [
        (0.00,  1.25, 0.24),
        (0.24,  1.05, 0.28),
        (0.32,  0.65, 0.34),
        (0.14,  0.26, 0.42),
        (-0.08, -0.06, 0.58),
        (-0.12, -0.26, 0.86),
        (-0.04, -0.36, 1.18),
        (0.00, -0.46, 1.46),
        (0.00, -0.64, 1.62),
        (0.00, -0.82, 1.62),
    ]
    rads = [0.16, 0.30, 0.40, 0.46, 0.49, 0.50, 0.48, 0.46, 0.44, 0.38]
    cols = [sand_sh, sand, sand, teal, sand, teal, sand, teal, sand, sand_sh]
    g.sweep_tube(pts, rads, cols, worm_w, n=26, aspect=1.08,
                 cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95)

    # Armored carapace rib rings along the worm body
    for idx in range(2, len(pts) - 1):
        p0 = Vector(pts[idx])
        p_prev = Vector(pts[idx - 1])
        p_next = Vector(pts[min(len(pts) - 1, idx + 1)])
        tan = (p_next - p_prev).normalized()
        ref = Vector((1, 0, 0)) if abs(tan.x) < 0.85 else Vector((0, 0, 1))
        u = tan.cross(ref).normalized()
        w = tan.cross(u).normalized()
        r_ring = rads[idx] * 1.10
        col_r = teal if idx % 2 == 1 else ivory
        m_r = MAT_C_LEATHER if idx % 2 == 1 else MAT_C_MATTE
        # Build watertight beveled collar ring around local tangent
        r_in = rads[idx] * 0.94
        prof = [
            (r_in, -0.05), (r_ring, -0.035), (r_ring * 1.03, 0.0),
            (r_ring, 0.035), (r_in, 0.05),
        ]
        rings_v = []
        for k in range(24):
            a = TAU * k / 24
            radial = u * cos(a) + w * sin(a)
            rv = []
            for rr, dd in prof:
                pt = tuple(p0 + radial * rr + tan * dd)
                rv.append(g.vertex(pt, col_r, worm_w(pt), 0.72))
            rings_v.append(rv)
        for k in range(24):
            lo, hi = rings_v[k], rings_v[(k + 1) % 24]
            for j in range(len(prof)):
                jn = (j + 1) % len(prof)
                g._add_face((lo[j], lo[jn], hi[jn], hi[j]), smooth=True, mat_idx=m_r)

    # Dorsal oasis crystal spines along back crest
    for idx in (4, 5, 6, 7):
        px, py, pz = pts[idx]
        add_crystal_spire(g, (px, py + 0.36, pz + 0.14), (px, py + 0.62, pz + 0.42),
                          0.09, crystal, 'Mid' if idx < 6 else 'Head', mat_idx=MAT_C_GLASS)

    # Circular armored jaw rim + dark recessed gullet + radial golden fangs
    maw_c = Vector((0.0, -0.84, 1.60))
    # Outer ivory-bronze maw collar (watertight ring facing -Y)
    maw_rings = []
    maw_prof = [(0.24, -0.08), (0.44, -0.05), (0.47, 0.02), (0.42, 0.09), (0.24, 0.06)]
    for k in range(28):
        a = TAU * k / 28
        ca, sa = cos(a), sin(a)
        rv = []
        for rr, dd in maw_prof:
            pt = (ca * rr, maw_c.y + dd, maw_c.z + sa * rr)
            rv.append(g.vertex(pt, ivory if rr > 0.36 else sand_sh, 'Head', 0.85))
        maw_rings.append(rv)
    for k in range(28):
        lo, hi = maw_rings[k], maw_rings[(k + 1) % 28]
        for j in range(len(maw_prof)):
            jn = (j + 1) % len(maw_prof)
            g._add_face((lo[j], lo[jn], hi[jn], hi[j]), smooth=True, mat_idx=MAT_C_LEATHER)

    # Dark inner gullet core
    g.oval((0.0, -0.78, 1.60), (0.26, 0.16, 0.26), '3b242c', 'Head', n=20, steps=8, mat_idx=MAT_C_LEATHER, outline=0.2)
    # 10 curved golden radial fangs ringing the maw
    for k in range(10):
        a = TAU * k / 10
        ca, sa = cos(a), sin(a)
        b0 = (ca * 0.36, -0.86, 1.60 + sa * 0.36)
        b1 = (ca * 0.30, -1.04, 1.60 + sa * 0.30)
        b2 = (ca * 0.16, -1.14, 1.60 + sa * 0.16)
        g.sweep_tube([b0, b1, b2], [0.062, 0.040, 0.012], [ivory, gold, 'fff5cc'], 'Head',
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.65)

    # Pair of side sensory crystal eyes flanking the upper brow
    add_eye_pair(g, 0.30, -0.74, 1.92, 0.085, 0.075, 0.085, crystal, 'Head', socket_col=sand_sh)

    # Ground contact sand-ring ridge under base coil
    g.oval((0.12, 0.62, 0.14), (0.64, 0.82, 0.16), sand_sh, 'Body', n=24, steps=10, mat_idx=MAT_C_MATTE, outline=0.75)

    obj = g.build('SandWormMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='SandWorm')

    action(rig, 'Idle', [
        (1, {}),
        (40, {'Mid': (-5, 0, 8), 'Head': (6, 0, -12)}),
        (80, {}),
    ])
    action(rig, 'Run', [
        (1, {'Body': (0, 0, 10), 'Mid': (4, 0, -14), 'Head': (-4, 0, 12)}),
        (18, {'Body': (0, 0, -10), 'Mid': (4, 0, 14), 'Head': (-4, 0, -12)}),
        (36, {'Body': (0, 0, 10), 'Mid': (4, 0, -14), 'Head': (-4, 0, 12)}),
    ])
    wind = {'Body': (-10, 0, 0), 'Mid': (-26, 0, 0), 'Head': (-18, 0, 0)}
    strike = {'Body': (12, 0, 0), 'Mid': (32, 0, 0), 'Head': (24, 0, 0, 0, -.18, -.06)}
    action(rig, 'Windup', [(1, {}), (22, wind), (34, wind)])
    action(rig, 'Attack', [(1, wind), (6, strike), (16, strike), (26, {'Mid': (12, 0, 0)})])
    action(rig, 'Recover', [(1, strike), (18, {'Mid': (8, 0, 0)}), (36, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Mid': (-18, 12, 10), 'Head': (-14, 0, -12)}), (15, {})])
    fallen = {'Mid': (58, 22, 0), 'Head': (28, 15, 0), 'Root': (0, 0, 0, 0, 0, -.12)}
    action(rig, 'Death', [(1, {}), (12, {'Mid': (-18, 0, 0)}), (34, fallen), (48, fallen)])
    save_boss('worm', rig)


# ---- 2. Region 2 Graveyard Mini-Boss: Phantom Bellman ----

def bellman():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, .74), (0, 0, 1.15), 'Root'),
        ('Chest', (0, 0, 1.15), (0, 0, 1.62), 'Body'),
        ('Head', (0, 0, 1.64), (0, 0, 2.02), 'Chest'),
        ('Arm.L', (.44, 0, 1.50), (.56, -.28, .92), 'Chest'),
        ('Arm.R', (-.44, 0, 1.50), (-.56, -.36, .95), 'Chest'),
        ('Leg.L', (.18, 0, .70), (.20, 0, .06), 'Body'),
        ('Leg.R', (-.18, 0, .70), (-.20, 0, .06), 'Body'),
    ]
    rig = armature('PhantomBellman', bones)
    ms = creature_mat_specs('PhantomBellman')
    g = Geometry()

    slate = '716f88'
    dark = '3d4056'
    plum = '84709c'
    bone_c = 'ded4b8'
    brass = 'e5c46b'
    glow = 'f2f79d'

    def cloak_w(p):
        t = smoothstep(0.45, 1.25, p[2])
        return normalize_weights({'Body': 1.0 - t, 'Chest': t})

    # Flowing layered Victorian bell-keeper cloak grounded at z=0.06
    g.sweep_tube([
        (0, 0.04, 0.08), (0, 0.03, 0.48), (0, 0.01, 0.92), (0, 0.0, 1.32), (0, 0.0, 1.62),
    ], [0.58, 0.48, 0.36, 0.44, 0.32], [dark, dark, slate, plum, dark], cloak_w,
        n=26, aspect=1.18, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95)

    # Flared shoulder capelet + brass clasp collar
    g.sweep_tube([
        (0, 0, 1.28), (0, 0, 1.46), (0, 0, 1.64),
    ], [0.56, 0.48, 0.24], [plum, lerp_hex(plum, slate, 0.35), dark], 'Chest',
        n=24, aspect=1.22, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85)
    hoop_z(g, (0, 0, 1.59), 0.28, 0.05, 0.04, brass, 'Chest', n=24, mat_idx=MAT_C_METAL, outline=0.75)

    # Subtle boots peeking under cloak hem
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([(s * .18, .02, .56), (s * .20, -.04, .18), (s * .20, -.12, .05)],
                     [.11, .09, .08], [dark, dark, bone_c], f'Leg.{side}',
                     n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)

    # Pale spectral skull-like head & luminous eerie eyes
    g.oval((0, -.02, 1.80), (.22, .22, .24), bone_c, 'Head', n=22, steps=12, mat_idx=MAT_C_MATTE, outline=0.85)
    add_eye_pair(g, 0.085, -0.19, 1.82, 0.056, 0.05, 0.058, glow, 'Head', socket_col=dark)
    # Tall bell-keeper top hat with brass band
    g.sweep_tube([(0, 0, 1.98), (0, 0, 2.04)], [.38, .36], [dark, dark], 'Head',
                 n=26, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)
    g.sweep_tube([(0, 0, 2.03), (0, 0, 2.12), (0, 0, 2.42)], [.24, .22, .26], [brass, dark, dark], 'Head',
                 n=24, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    hoop_z(g, (0, 0, 2.09), 0.25, 0.04, 0.045, brass, 'Head', n=24, mat_idx=MAT_C_METAL, outline=0.72)

    # Arms + cuffs
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([(s * .42, 0, 1.50), (s * .52, -.14, 1.24), (s * .56, -.34, .96)],
                     [.13, .11, .09], [plum, dark, dark], f'Arm.{side}',
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.82)
        g.oval((s * .56, -.38, .92), (.085, .09, .085), bone_c, f'Arm.{side}',
               n=14, steps=8, mat_idx=MAT_C_LEATHER, outline=0.65)

    # Right hand: Tall brass bell-lantern crook staff
    sx, sy = -0.58, -0.44
    g.sweep_tube([(sx, sy, 0.08), (sx, sy, 1.12), (sx, sy, 2.02), (sx, sy - .14, 2.16), (sx, sy - .28, 2.04)],
                 [.042, .036, .034, .032, .026], [brass, dark, dark, brass, brass], 'Arm.R',
                 n=14, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.8)
    # Hanging brass cemetery bell + glowing spectral clapper lantern
    bx, by, bz = sx, sy - 0.28, 1.66
    g.sweep_tube([(bx, by, bz + 0.34), (bx, by, bz + 0.22), (bx, by, bz + 0.06), (bx, by, bz - 0.06)],
                 [.06, .16, .20, .25], [brass, brass, lerp_hex(brass, dark, 0.2), brass], 'Arm.R',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)
    g.oval((bx, by, bz - 0.14), (.12, .12, .14), glow, 'Arm.R',
           n=16, steps=8, mat_idx=MAT_C_GLASS, outline=0.5)

    # Left hand: Smaller handheld brass chime bell
    g.sweep_tube([(.58, -.42, .94), (.58, -.46, .78), (.58, -.48, .64)],
                 [.04, .11, .14], [brass, brass, brass], 'Arm.L',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.75)

    obj = g.build('PhantomBellmanMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='PhantomBellman')
    biped_boss_motion(rig)
    save_boss('bellman', rig)


# ---- 3. Region 3 Swamp Mini-Boss: Bog Catfish ----

def catfish():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .15, .58), (0, -.38, .62), 'Root'),
        ('Head', (0, -.38, .62), (0, -1.02, .56), 'Body'),
        ('Tail', (0, .42, .56), (0, 1.32, .62), 'Body'),
        ('Fin.L', (.48, -.24, .44), (.94, -.04, .22), 'Body'),
        ('Fin.R', (-.48, -.24, .44), (-.94, -.04, .22), 'Body'),
    ]
    rig = armature('BogCatfish', bones)
    ms = creature_mat_specs('BogCatfish')
    g = Geometry()

    bog = '6e9378'
    deep = '3d5b64'
    belly = 'cfd383'
    plum = '986676'
    amber = 'f1bc72'

    def fish_w(p):
        if p[1] < -0.35:
            t = smoothstep(-0.55, -0.20, p[1])
            return normalize_weights({'Head': 1.0 - t, 'Body': t})
        t = smoothstep(0.25, 0.72, p[1])
        return normalize_weights({'Body': 1.0 - t, 'Tail': t})

    # Heavy sleek armored catfish body + broad shovel snout
    g.sweep_tube([
        (0, -1.04, 0.44), (0, -0.78, 0.56), (0, -0.40, 0.64),
        (0,  0.04, 0.64), (0,  0.48, 0.58), (0,  0.90, 0.54), (0, 1.24, 0.56),
    ], [0.24, 0.46, 0.58, 0.60, 0.48, 0.30, 0.14],
        [bog, bog, bog, deep, deep, bog, deep], fish_w,
        n=26, aspect=1.42, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.95)

    # Pale yellow-green underside belly keel grounded near z=0.06
    g.oval((0, -0.18, 0.30), (0.56, 0.76, 0.24), belly, 'Body', n=22, steps=10, mat_idx=MAT_C_MATTE, outline=0.72)

    # Wide armored jaw lip + dark mouth recess
    g.oval((0, -0.96, 0.36), (0.44, 0.24, 0.12), belly, 'Head', n=20, steps=8, mat_idx=MAT_C_MATTE, outline=0.8)
    g.oval((0, -1.05, 0.40), (0.32, 0.10, 0.07), '352834', 'Head', n=16, steps=6, mat_idx=MAT_C_LEATHER, outline=0.25)

    # Long sweeping catfish barbels / whiskers (2 pairs)
    for s in (-1, 1):
        g.sweep_tube([
            (s * .38, -.92, .42), (s * .76, -1.16, .34), (s * 1.18, -1.14, .22), (s * 1.48, -.88, .16),
        ], [.055, .042, .028, .012], [belly, amber, amber, 'fff0bb'], 'Head',
            n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.65)
        g.sweep_tube([
            (s * .32, -.98, .32), (s * .58, -1.24, .22), (s * .84, -1.26, .14),
        ], [.038, .026, .010], [belly, amber, amber], 'Head',
            n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.55)

    # Glossy amber eyes set high on broad skull
    add_eye_pair(g, 0.32, -0.82, 0.68, 0.088, 0.082, 0.088, amber, 'Head', socket_col=deep)

    # Glowing amber dorsal nodules along spine
    for k, (py, pz, r) in enumerate([(-0.46, 1.06, 0.10), (-0.12, 1.12, 0.12), (0.24, 1.04, 0.10), (0.58, 0.90, 0.08)]):
        g.oval((0, py, pz), (r * 0.9, r * 1.15, r * 0.9), amber, 'Body' if k < 3 else 'Tail',
               n=14, steps=7, mat_idx=MAT_C_GLASS, outline=0.55)

    # Thick sculpted dorsal fin + broad crescent tail fin (strictly watertight beveled plates)
    g.beveled_plate([
        (0.0, -0.34, 0.98), (0.0, -0.02, 1.54), (0.0, 0.42, 1.38), (0.0, 0.48, 0.92),
    ], (1, 0, 0), half_thick=0.045, bevel_inset=0.02, bevel_depth=0.02, rgb=plum, bone='Body',
        mat_idx=MAT_C_MATTE, outline=0.82)
    g.beveled_plate([
        (0.0, 1.14, 0.56), (0.0, 1.72, 1.12), (0.0, 1.52, 0.58), (0.0, 1.72, 0.12),
    ], (1, 0, 0), half_thick=0.042, bevel_inset=0.018, bevel_depth=0.018, rgb=plum, bone='Tail',
        mat_idx=MAT_C_MATTE, outline=0.85)

    # Sturdy crawling pectoral fins touching ground (support mud-walking pose)
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([
            (s * .48, -.26, .42), (s * .76, -.16, .28), (s * 1.00, -.04, .12),
        ], [.14, .13, .08], [deep, plum, belly], f'Fin.{side}',
            n=14, aspect=1.55, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.82)

    obj = g.build('BogCatfishMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='BogCatfish')

    action(rig, 'Idle', [
        (1, {}),
        (40, {'Body': (0, 0, 0, 0, 0, .03), 'Head': (0, 0, 5), 'Tail': (0, 0, -14), 'Fin.L': (0, 8, 0), 'Fin.R': (0, -8, 0)}),
        (80, {}),
    ])
    action(rig, 'Run', [
        (1, {'Body': (0, 0, 10), 'Head': (0, 0, -10), 'Tail': (0, 0, -24), 'Fin.L': (-22, 0, 0), 'Fin.R': (22, 0, 0)}),
        (16, {'Body': (0, 0, -10), 'Head': (0, 0, 10), 'Tail': (0, 0, 24), 'Fin.L': (22, 0, 0), 'Fin.R': (-22, 0, 0)}),
        (32, {'Body': (0, 0, 10), 'Head': (0, 0, -10), 'Tail': (0, 0, -24), 'Fin.L': (-22, 0, 0), 'Fin.R': (22, 0, 0)}),
    ])
    wind = {'Body': (-10, 0, -14), 'Head': (-12, 0, 12), 'Tail': (0, 0, 32)}
    hit = {'Body': (12, 0, 18, 0, -.14, 0), 'Head': (10, 0, -16), 'Tail': (0, 0, -34)}
    action(rig, 'Windup', [(1, {}), (20, wind), (32, wind)])
    action(rig, 'Attack', [(1, wind), (6, hit), (16, hit), (24, {'Body': (4, 0, 6)})])
    action(rig, 'Recover', [(1, hit), (18, {'Body': (4, 0, 0)}), (34, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Body': (-12, 10, 8), 'Tail': (0, 0, 20)}), (15, {})])
    fallen = {'Root': (0, 86, 0, 0, 0, .38), 'Tail': (0, 0, 18)}
    action(rig, 'Death', [(1, {}), (12, {'Body': (-12, 0, 0)}), (32, fallen), (46, fallen)])
    save_boss('catfish', rig)


# ---- 4. Region 4 Snow Mini-Boss: Frost Ram ----

def ram():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, .14, .88), (0, -.36, .92), 'Root'),
        ('Neck', (0, -.44, .98), (0, -.76, 1.32), 'Body'),
        ('Head', (0, -.76, 1.32), (0, -1.16, 1.24), 'Neck'),
        ('Tail', (0, .68, .92), (0, .96, .80), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .46 if back else -.38
            bname = f'{part}.{side}'
            top = (s * .32, y, .78)
            foot = (s * .34, y, .06)
            bones.append((bname, top, foot, 'Body'))
            legs.append((bname, top, foot, s, back))

    rig = armature('FrostRam', bones)
    ms = creature_mat_specs('FrostRam')
    g = Geometry()

    ice_wool = 'edf3f7'
    slate = '8db4c5'
    deep = '475f7b'
    steel = '7a839e'
    frost = 'a3f4f4'
    gold = 'e5c87b'

    # Fluffy heavy alpine fleece body
    g.sweep_tube([
        (0, .70, .86), (0, .34, .94), (0, -.08, .96), (0, -.50, .98),
    ], [.38, .54, .56, .52], [slate, ice_wool, ice_wool, slate], 'Body',
        n=26, aspect=0.96, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.95)
    # Thick chest wool ruff + glacial shoulder plates
    g.oval((0, -.46, 1.02), (.56, .34, .46), ice_wool, 'Body', n=22, steps=10, mat_idx=MAT_C_HAIR, outline=0.88)
    for s in (-1, 1):
        add_crystal_spire(g, (s * .44, -.26, 1.24), (s * .58, -.10, 1.62), 0.085, frost, 'Body', mat_idx=MAT_C_GLASS)
    g.oval((0, .76, .88), (.16, .18, .14), ice_wool, 'Tail', n=14, steps=8, mat_idx=MAT_C_HAIR, outline=0.72)

    # Neck + sculpted ram skull + muzzle
    g.sweep_tube([(0, -.46, 1.04), (0, -.68, 1.24), (0, -.82, 1.36)],
                 [.34, .28, .24], [ice_wool, slate, slate], 'Neck',
                 n=20, cap_start=True, cap_end=True, mat_idx=MAT_C_HAIR, outline=0.85)
    g.sweep_tube([(0, -.76, 1.36), (0, -.98, 1.32), (0, -1.22, 1.20)],
                 [.26, .22, .14], [deep, slate, deep], 'Head',
                 n=20, aspect=0.90, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.88)
    add_eye_pair(g, 0.16, -0.96, 1.38, 0.062, 0.055, 0.064, frost, 'Head', socket_col=deep)

    # Brass frost-bell hanging under chin
    g.sweep_tube([(0, -.72, 1.04), (0, -.74, .88), (0, -.75, .76)],
                 [.04, .10, .13], [gold, gold, gold], 'Neck',
                 n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.75)

    # Massive sweeping curled spiral ram horns (iconic focal point!)
    for s in (-1, 1):
        horn_pts = []
        horn_rads = []
        horn_cols = []
        for k in range(13):
            u = k / 12.0
            ang = u * 1.45 * pi
            hx = s * (0.18 + 0.30 * smoothstep(0.0, 0.45, u) + 0.16 * u)
            hy = -0.86 + 0.34 * sin(ang)
            hz = 1.48 + 0.30 * cos(ang) - 0.16 * u
            horn_pts.append((hx, hy, hz))
            horn_rads.append(0.115 * (1.0 - 0.72 * u) + 0.022)
            horn_cols.append(lerp_hex(gold, frost, smoothstep(0.55, 1.0, u)))
        g.sweep_tube(horn_pts, horn_rads, horn_cols, 'Head', n=14,
                     cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)

    # 4 sturdy frost-hooved legs
    for bname, top, foot, s, back in legs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.oval((x0 * 0.92, y0, z0 + 0.04), (.19, .20, .20), ice_wool,
               normalize_weights({'Body': 0.6, bname: 0.4}), n=16, steps=8, mat_idx=MAT_C_HAIR, outline=0.75)
        g.sweep_tube([(x0, y0, z0), (x0, y0 + (.06 if back else -.03), .44), (x1, y1, .16), (x1, y1, .03)],
                     [.15, .11, .095, .12], [ice_wool, slate, steel, deep], bname,
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.82)

    obj = g.build('FrostRamMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='FrostRam')
    quad_mini_motion(rig)
    save_boss('ram', rig)


# ---- 5. Region 5 Volcano Mini-Boss: Cinder Smith ----

def smith():
    reset()
    bones = [
        ('Root', (0, 0, 0), (0, 0, .25), None),
        ('Body', (0, 0, .74), (0, 0, 1.08), 'Root'),
        ('Chest', (0, 0, 1.08), (0, 0, 1.62), 'Body'),
        ('Head', (0, 0, 1.64), (0, 0, 1.98), 'Chest'),
        ('Arm.L', (.56, 0, 1.48), (.70, -.26, .88), 'Chest'),
        ('Arm.R', (-.56, 0, 1.48), (-.70, -.26, .88), 'Chest'),
        ('Leg.L', (.26, 0, .68), (.28, 0, .06), 'Body'),
        ('Leg.R', (-.26, 0, .68), (-.28, 0, .06), 'Body'),
    ]
    rig = armature('CinderSmith', bones)
    ms = creature_mat_specs('CinderSmith')
    g = Geometry()

    iron = '46404d'
    cinder = '8e6060'
    copper = 'b26348'
    bone_c = 'dec69e'
    ember = 'ffaf5e'

    # Heavy leather-and-iron blacksmith apron over broad barrel torso
    g.sweep_tube([
        (0, 0, 0.56), (0, 0, 0.86), (0, 0, 1.24), (0, 0, 1.60),
    ], [0.46, 0.48, 0.56, 0.44], [iron, copper, cinder, iron],
        lambda p: normalize_weights({'Body': 1.0 - smoothstep(0.85, 1.20, p[2]), 'Chest': smoothstep(0.85, 1.20, p[2])}),
        n=26, aspect=1.24, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95)

    # Glowing furnace chest core + horizontal iron grate bars
    g.oval((0, -.44, 1.28), (.26, .12, .22), ember, 'Chest', n=18, steps=8, mat_idx=MAT_C_GLASS, outline=0.55)
    for gz in (1.18, 1.28, 1.38):
        add_box(g, (0, -.52, gz), (.50, .05, .04), iron, 'Chest', mat_idx=MAT_C_METAL, bevel=0.01, outline=0.65)
    # Armored copper pauldrons + twin back smokestacks
    for s in (-1, 1):
        g.oval((s * .56, 0, 1.54), (.24, .24, .18), copper, 'Chest', n=18, steps=9, mat_idx=MAT_C_METAL, outline=0.85)
        g.sweep_tube([(s * .24, .36, 1.46), (s * .28, .40, 1.98), (s * .28, .40, 2.08)],
                     [.10, .09, .12], [iron, iron, copper], 'Chest',
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.85)
        g.oval((s * .28, .40, 2.10), (.08, .08, .05), ember, 'Chest', n=12, steps=6, mat_idx=MAT_C_GLASS, outline=0.25)

    # Welder-visor iron helm + glowing ember eye slit
    g.sweep_tube([(0, 0, 1.62), (0, 0, 1.82), (0, 0, 2.00)], [.26, .28, .22], [iron, iron, copper], 'Head',
                 n=22, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.9)
    add_eye_pair(g, 0.10, -0.25, 1.80, 0.06, 0.045, 0.042, ember, 'Head', socket_col='2a2229')

    # Heavy plated legs
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([(s * .26, 0, .68), (s * .28, -.03, .36), (s * .28, -.06, .06)],
                     [.19, .16, .18], [iron, cinder, iron], f'Leg.{side}',
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.88)

    # Massive forge arms wielding twin heated smithing hammers
    for s, side in [(-1, 'R'), (1, 'L')]:
        g.sweep_tube([(s * .54, 0, 1.48), (s * .66, -.12, 1.18), (s * .70, -.28, .88)],
                     [.18, .15, .14], [cinder, iron, copper], f'Arm.{side}',
                     n=16, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85)
        # Hammer shaft
        hx, hy, hz = s * .72, -.34, .86
        g.sweep_tube([(hx, hy + .26, hz), (hx, hy - .52, hz)],
                     [.045, .048], [bone_c, copper], f'Arm.{side}',
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.72)
        # Massive iron hammerhead with hot glowing strike faces
        add_box(g, (hx, hy - .56, hz), (.26, .30, .42), iron, f'Arm.{side}', mat_idx=MAT_C_METAL, bevel=0.04, outline=0.9)
        add_box(g, (hx, hy - .56, hz + .22), (.22, .24, .05), ember, f'Arm.{side}', mat_idx=MAT_C_GLASS, bevel=0.01, outline=0.45)
        add_box(g, (hx, hy - .56, hz - .22), (.22, .24, .05), ember, f'Arm.{side}', mat_idx=MAT_C_GLASS, bevel=0.01, outline=0.45)

    obj = g.build('CinderSmithMesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=1024, ao_samples=16, name_prefix='CinderSmith')
    biped_boss_motion(rig)
    save_boss('smith', rig)


if __name__ == '__main__':
    for fn in (worm, bellman, catfish, ram, smith):
        print(f'=== Building mini-boss A: {fn.__name__} ===')
        fn()
    print('Done building 5 primary mini-bosses!')
