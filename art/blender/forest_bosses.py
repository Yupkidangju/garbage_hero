"""The forest's snare-antler stag and wheelback elder, authored in metres (Benchmark 2K AO/ORM)."""
import sys
from pathlib import Path
from math import sqrt, cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))
from model_tools import *

BARK = '664c40'
BARK_DARK = '47342c'
HEART = '9a6850'
WOOD_HI = 'be895e'
GOLD = 'e9a950'
GOLD_HI = 'ffd882'
BONE = 'e6ce96'
IRON = '495864'
IRON_DARK = '343e48'
RIM = '8d9590'
STEEL_HI = 'dbe3dc'
DARK = '343b40'
LEAF = '478467'
LEAF_DARK = '2f5d4b'
LIGHT = '85b677'
MOSS = '66874e'
FUR = 'a8573e'
FUR_DARK = '763a2a'
TAN = 'cd8154'
CREAM = 'eed2a2'
EYE = 'ffd772'
EYE_HI = 'fff6c8'


def spindle(g, sections, rgb, bone, n=32, mat_idx=MAT_C_MATTE, outline=0.9, group=''):
    """Smooth closed organic horizontal spindle along Y with clean pole caps."""
    rings = [[(cos(i * TAU / n) * rx, y, z + sin(i * TAU / n) * rz) for i in range(n)]
             for y, z, rx, rz in sections]
    return g.loft(rings, rgb, bone, smooth=True, cap_start=True, cap_end=True,
                  mat_idx=mat_idx, outline=outline, group=group, quad_cap=True)


def branch(g, points, radii, shades, bone, sides=12, mat_idx=MAT_C_MATTE,
           outline=0.85, group='', subdiv=2):
    """Continuous smooth spline limb/antler/branch using parallel-transport sweep_tube."""
    if isinstance(shades, list) and len(shades) >= 2:
        col = shades
    elif isinstance(shades, list) and len(shades) == 1:
        col = shades[0]
    else:
        col = shades
    return g.sweep_tube(
        points, radii, col, bone, n=max(8, sides), subdiv=subdiv,
        cap_start=True, cap_end=True, mat_idx=mat_idx, outline=outline, group=group,
    )


def leaf(g, base, direction, width, rgb, bone, mat_idx=MAT_C_HAIR,
         outline=0.65, group='foliage', tip_rgb=None):
    """Sculpted organic arched leaf blade with raised midrib and tapered tip."""
    a = Vector(base)
    v = Vector(direction)
    vlen = max(v.length, 1e-4)
    up = Vector((0, 0, 1))
    out = up - v.normalized() * up.dot(v.normalized())
    if out.length < 0.08:
        out = Vector((0, -1, 0))
    out.normalize()
    p1 = a + v * 0.34 + out * (vlen * 0.09)
    p2 = a + v * 0.70 + out * (vlen * 0.06)
    p3 = a + v - out * (vlen * 0.04)
    dark_base = lerp_hex(rgb, LEAF_DARK, 0.32)
    bright_tip = tip_rgb if tip_rgb else lerp_hex(rgb, LIGHT, 0.35)
    g.hair_lock(
        [a, p1, p2, p3],
        widths=[width * 0.25, width * 1.05, width * 0.78, width * 0.04],
        thicknesses=[width * 0.14, width * 0.22, width * 0.15, width * 0.03],
        outward_dirs=[out] * 4,
        colors=[dark_base, rgb, rgb, bright_tip],
        bone=bone, subdiv=2, mat_idx=mat_idx, outline=outline, group=group,
    )


def hoop(g, center, radius, width, depth, rgb, bone, n=40,
         bevel=None, mat_idx=MAT_C_METAL, outline=0.85, group='wheel'):
    """Watertight chamfered/beveled closed ring around Y axis (zero seam, zero flipped normals)."""
    x, y, z = center
    bv = bevel if bevel is not None else min(width, depth) * 0.28
    r_in = max(0.005, radius - width)
    r_out = radius
    # 8-point chamfered rectangular cross-section (CCW in (r, d))
    profile = [
        (r_in + bv,  -depth),
        (r_out - bv, -depth),
        (r_out,      -depth + bv),
        (r_out,       depth - bv),
        (r_out - bv,  depth),
        (r_in + bv,   depth),
        (r_in,        depth - bv),
        (r_in,       -depth + bv),
    ]
    edge_col = lerp_hex(rgb, STEEL_HI if mat_idx == MAT_C_METAL else WOOD_HI, 0.18)
    m = len(profile)
    rings = []
    for i in range(n):
        a = TAU * i / n
        ca, sa = cos(a), sin(a)
        ring = []
        for k, (rr, dd) in enumerate(profile):
            pt = (x + ca * rr, y + dd, z + sa * rr)
            tone = edge_col if k in (1, 2, 3, 4) else rgb
            wb = bone(pt) if callable(bone) else bone
            ring.append(g.vertex(pt, tone, wb, outline))
        rings.append(ring)
    for i in range(n):
        lo = rings[i]
        hi = rings[(i + 1) % n]
        for k in range(m):
            kn = (k + 1) % m
            g._add_face((lo[k], lo[kn], hi[kn], hi[k]), smooth=True, mat_idx=mat_idx, group=group)


def _limb_blend(p, p_a, p_b, bone_a, bone_b, band=0.14):
    """Smooth 2-bone blend around joint boundary along segment p_a -> p_b."""
    pa, pb = Vector(p_a), Vector(p_b)
    ab = pb - pa
    l2 = max(ab.length_squared, 1e-6)
    t = (Vector(p) - pa).dot(ab) / l2
    w_b = smoothstep(0.5 - band, 0.5 + band, t)
    return normalize_weights({bone_a: 1.0 - w_b, bone_b: w_b})


def stag():
    bones = [
        ('Root', (0, 0, 0), (0, 0, .3), None),
        ('Body', (0, .32, 1.05), (0, -.32, 1.24), 'Root'),
        ('Neck', (0, -.34, 1.25), (0, -.66, 1.63), 'Body'),
        ('Head', (0, -.66, 1.63), (0, -.99, 1.59), 'Neck'),
        ('Tail', (0, .5, 1.23), (0, .72, 1.27), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for back, part in [(False, 'Fore'), (True, 'Hind')]:
            y = .34 if back else -.34
            top = (s * .20, y, 1.17)
            knee = (s * .22, y + (.095 if back else -.025), .67)
            hock = (s * .235, y + (.15 if back else .01), .38)
            foot = (s * .24, y - .035, .13)
            a, b, c = [part + t + '.' + side for t in ['Upper', 'Lower', 'Hoof']]
            bones.extend([(a, top, knee, 'Body'), (b, knee, foot, a),
                          (c, foot, (s * .24, y - .115, .04), b)])
            legs.append((a, b, c, top, knee, hock, foot, s, back))

    rig = armature('SnareStag', bones)
    mat_specs = creature_mat_specs('TrapAntler')
    g = Geometry()

    # 1. Sculpted Stag Torso (smooth anatomical chest keel, withers, tucked waist, muscular haunches)
    def torso_w(p):
        y = p[1]
        if y < -0.34:
            t_n = smoothstep(-0.34, -0.54, y)
            return normalize_weights({'Body': 1.0 - 0.35 * t_n, 'Neck': 0.35 * t_n})
        if y > 0.44:
            t_t = smoothstep(0.44, 0.58, y)
            return normalize_weights({'Body': 1.0 - 0.30 * t_t, 'Tail': 0.30 * t_t})
        return 'Body'

    spindle(g, [
        (-.54, 1.17, .090, .145),
        (-.48, 1.18, .178, .275),
        (-.38, 1.17, .248, .328),
        (-.24, 1.16, .262, .322),
        (-.08, 1.14, .236, .268),
        ( .08, 1.15, .225, .246),
        ( .24, 1.17, .238, .254),
        ( .39, 1.17, .246, .268),
        ( .50, 1.18, .195, .212),
        ( .57, 1.19, .115, .135),
        ( .60, 1.20, .042, .062),
    ], [CREAM, TAN, FUR, FUR, FUR, FUR_DARK, FUR, TAN, TAN, CREAM, CREAM],
       torso_w, n=36, mat_idx=MAT_C_MATTE, outline=0.95, group='body')

    # Creamy underbelly chest stripe
    spindle(g, [
        (-.44, .96, .085, .072),
        (-.24, .92, .145, .088),
        ( .04, .94, .125, .072),
        ( .28, .98, .118, .065),
        ( .44, 1.04, .065, .052),
    ], [CREAM, CREAM, CREAM, TAN, TAN], 'Body', n=24, mat_idx=MAT_C_MATTE, outline=0.5, group='body')

    # 2. Smooth Blended Arched Stag Neck (Body <-> Neck <-> Head)
    neck_levels = [
        (0, -.31, 1.13, .218, .226, CREAM, {'Body': 0.85, 'Neck': 0.15}),
        (0, -.36, 1.25, .210, .212, TAN,   {'Body': 0.55, 'Neck': 0.45}),
        (0, -.42, 1.38, .188, .184, FUR,   {'Body': 0.20, 'Neck': 0.80}),
        (0, -.50, 1.50, .156, .160, FUR,   'Neck'),
        (0, -.58, 1.60, .134, .140, TAN,   {'Neck': 0.72, 'Head': 0.28}),
        (0, -.64, 1.67, .122, .126, TAN,   {'Neck': 0.35, 'Head': 0.65}),
    ]
    g.rings(
        [(x, y, z, rx, ry) for x, y, z, rx, ry, _, _ in neck_levels],
        [c for *_, c, _ in neck_levels],
        [w for *_, w in neck_levels],
        n=32, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.9, group='neck', quad_cap=True,
    )

    # 3. Sculpted Noble Stag Head & Muzzle
    spindle(g, [
        (-1.062, 1.568, .048, .036),
        (-1.020, 1.572, .068, .056),
        (-.940,  1.592, .088, .072),
        (-.845,  1.628, .118, .092),
        (-.740,  1.670, .146, .138),
        (-.640,  1.692, .146, .138),
        (-.565,  1.705, .105, .108),
        (-.535,  1.708, .052, .062),
    ], [DARK, CREAM, TAN, TAN, FUR, FUR, TAN, TAN],
       lambda p: normalize_weights({'Head': 1.0 - 0.35 * smoothstep(-0.62, -0.53, p[1]),
                                    'Neck': 0.35 * smoothstep(-0.62, -0.53, p[1])}),
       n=36, mat_idx=MAT_C_MATTE, outline=0.9, group='head')

    # Sculpted nose pad & nostrils
    g.oval((0, -1.046, 1.596), (.062, .034, .034), DARK, 'Head', n=20, steps=10,
           mat_idx=MAT_C_LEATHER, outline=0.55)
    g.oval((0, -1.072, 1.602), (.028, .010, .010), RIM, 'Head', n=14, steps=6,
           mat_idx=MAT_C_GLASS, outline=0.2)
    for s in (-1, 1):
        g.oval((s * .030, -1.066, 1.588), (.012, .009, .010), IRON_DARK, 'Head', n=10, steps=5,
               mat_idx=MAT_C_MATTE, outline=0.2)

    # 4. Continuous Smooth Multi-Bone Blended Stag Legs + Cloven Hooves + Iron Shackles
    for a, b, c, top, knee, hock, foot, s, back in legs:
        # Muscular shoulder / haunch cap blended Body <-> Upper
        g.oval(top, (.116, .156, .220), FUR,
               lambda p, _a=a, _tz=top[2]: normalize_weights({
                   'Body': 0.55 * smoothstep(_tz - 0.14, _tz + 0.12, p[2]),
                   _a: 1.0 - 0.55 * smoothstep(_tz - 0.14, _tz + 0.12, p[2]),
               }), n=22, steps=10, mat_idx=MAT_C_MATTE, outline=0.85, group='leg')

        # Continuous smooth leg shaft from top -> knee -> hock -> fetlock (NO tube/sphere gaps!)
        mid_up = Vector(top).lerp(Vector(knee), 0.5) + Vector((0, -.01 if not back else .02, 0))
        mid_lo = Vector(knee).lerp(Vector(hock), 0.5)
        fetlock = (foot[0], foot[1] + .004, .175)
        leg_pts = [top, tuple(mid_up), knee, tuple(mid_lo), hock, fetlock, foot]
        leg_r = [.106, .080, .054, .045, .042, .037, .032]
        leg_cols = [FUR, TAN, DARK, TAN if back else CREAM, DARK, DARK, DARK]

        def leg_w(p, _a=a, _b=b, _c=c, _kz=knee[2], _fz=foot[2]):
            z = p[2]
            if z > _kz + 0.08:
                return _a
            elif z >= _kz - 0.08:
                t = smoothstep(_kz + 0.08, _kz - 0.08, z)
                return normalize_weights({_a: 1.0 - t, _b: t})
            elif z > _fz + 0.05:
                return _b
            else:
                t = smoothstep(_fz + 0.05, _fz - 0.02, z)
                return normalize_weights({_b: 1.0 - t, _c: t})

        g.sweep_tube(
            leg_pts, leg_r, leg_cols, leg_w, n=18, subdiv=3,
            cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.85, group='leg',
        )
        # Sculpted bone fetlock cuff & beveled iron ankle ring
        g.sweep_tube(
            [(foot[0], foot[1], .138), (foot[0], foot[1], .174)], [.042, .041],
            BONE, b, n=16, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.55, up_hint=(1, 0, 0),
        )
        # Sculpted cloven hoof planted flush at z=0.0
        g.rings([
            (foot[0], foot[1] - .020, 0.000, .051, .068),
            (foot[0], foot[1] - .019, 0.024, .054, .071),
            (foot[0], foot[1] - .015, 0.062, .051, .068),
            (foot[0], foot[1] - .004, 0.115, .039, .046),
            (foot[0], foot[1],        0.138, .034, .038),
        ], [DARK, IRON_DARK, IRON, DARK, DARK], c, n=18,
           cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
        # Iron horseshoe rim glint
        g.rings([
            (foot[0], foot[1] - .021, 0.004, .054, .071),
            (foot[0], foot[1] - .021, 0.020, .055, .072),
        ], IRON, c, n=18, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.45, quad_cap=True)

    # 5. Sculpted Bushy Stag Tail (blended Body <-> Tail)
    g.hair_lock(
        [(0, .48, 1.24), (0, .59, 1.245), (.014, .69, 1.28), (.025, .76, 1.32)],
        widths=[.052, .072, .048, .004], thicknesses=[.036, .048, .032, .003],
        outward_dirs=[(0, 0, 1)] * 4, colors=[FUR, TAN, CREAM, CREAM],
        bone=lambda p: normalize_weights({'Body': 1.0 - smoothstep(.48, .60, p[1]),
                                          'Tail': smoothstep(.48, .60, p[1])}),
        subdiv=3, mat_idx=MAT_C_HAIR, outline=0.85, group='tail',
    )

    # 6. Bilateral Details: Ears, Bear-Trap Forged Antlers, Glossy Eyes, Fur Ruffs, Leaves
    for s in (-1, 1):
        # Sculpted deer ears (outer fur + pale inner ear)
        g.hair_lock(
            [(s * .085, -.63, 1.75), (s * .19, -.57, 1.795), (s * .345, -.52, 1.875)],
            widths=[.034, .058, .003], thicknesses=[.022, .026, .002],
            outward_dirs=[(0, -1, 0.15)] * 3, colors=[FUR, TAN, FUR_DARK],
            bone='Head', subdiv=3, mat_idx=MAT_C_MATTE, outline=0.8, group='ear',
        )
        g.hair_lock(
            [(s * .095, -.642, 1.75), (s * .195, -.588, 1.795), (s * .31, -.545, 1.855)],
            widths=[.020, .036, .002], thicknesses=[.008, .010, .001],
            outward_dirs=[(0, -1, 0.15)] * 3, colors=[CREAM, CREAM, TAN],
            bone='Head', subdiv=2, mat_idx=MAT_C_MATTE, outline=0.25, group='ear',
        )

        # Signature Bear-Trap Snare Antlers (Wood base -> Brass hinge -> Forged Iron Jaw + Steel Teeth!)
        rail_wood = [(s * .085, -.645, 1.775), (s * .125, -.608, 1.875), (s * .162, -.576, 1.958)]
        g.sweep_tube(rail_wood, [.055, .050, .048], [HEART, HEART, BARK], 'Head',
                     n=14, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.85, group='antler')

        rail_iron = [
            (s * .162, -.576, 1.958),
            (s * .260, -.530, 2.068),
            (s * .490, -.460, 2.119),
            (s * .690, -.410, 2.260),
            (s * .770, -.450, 2.430),
            (s * .750, -.490, 2.540),
        ]
        g.sweep_tube(rail_iron, [.048, .048, .052, .046, .026, .006],
                     [IRON_DARK, IRON, IRON, RIM, STEEL_HI, STEEL_HI], 'Head',
                     n=14, subdiv=3, mat_idx=MAT_C_METAL, outline=0.95, group='antler')

        # Rear natural wood-bone antler tine
        g.sweep_tube([rail_iron[1], (s * .228, -.37, 2.21), (s * .204, -.27, 2.37)],
                     [.038, .022, .004], [HEART, BONE, CREAM], 'Head',
                     n=12, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.8, group='antler')

        # 4 Razor-Sharp Forged Steel Bear-Trap Jaw Teeth (beveled blade-like fangs!)
        for (x, y, z, h) in [(.27, -.53, 2.07, .21), (.408, -.47, 2.11, .18),
                             (.564, -.44, 2.178, .16), (.671, -.413, 2.253, .17)]:
            tooth_pts = [
                (s * x, y, z),
                (s * (x - .018), y - .036, z + h * .55),
                (s * (x - .066), y - .062, z + h),
            ]
            g.hair_lock(
                tooth_pts, widths=[.034, .024, .002], thicknesses=[.024, .016, .002],
                outward_dirs=[(0, -1, 0.2)] * 3, colors=[IRON, RIM, STEEL_HI],
                bone='Head', subdiv=2, mat_idx=MAT_C_METAL, outline=0.85, group='antler',
            )

        # Forged brass trap hinge joints + pivot rivets
        for p in [rail_iron[0], rail_iron[2], rail_iron[3]]:
            g.oval(p, (.058, .056, .054), GOLD, 'Head', n=14, steps=7,
                   mat_idx=MAT_C_METAL, outline=0.65)
            g.oval((p[0], p[1] - .052, p[2]), (.018, .012, .018), GOLD_HI, 'Head', n=10, steps=5,
                   mat_idx=MAT_C_METAL, outline=0.25)

        # Glossy Glowing Amber Eyes + Sculpted Brow Ridge (MAT_C_GLASS for bright cel glint!)
        g.oval((s * .111, -.795, 1.682), (.034, .063, .045), DARK, 'Head', n=18, steps=8,
               mat_idx=MAT_C_LEATHER, outline=0.45)
        g.oval((s * .133, -.816, 1.683), (.020, .038, .027), EYE, 'Head', n=18, steps=8,
               mat_idx=MAT_C_GLASS, outline=0.25)
        g.oval((s * .150, -.823, 1.684), (.007, .012, .018), DARK, 'Head', n=12, steps=6,
               mat_idx=MAT_C_GLASS, outline=0.0)
        g.oval((s * .155, -.831, 1.694), (.007, .008, .007), EYE_HI, 'Head', n=10, steps=5,
               mat_idx=MAT_C_GLASS, outline=0.0)
        # Sculpted pale brow ridge
        g.sweep_tube([(s * .114, -.846, 1.712), (s * .142, -.788, 1.742), (s * .132, -.728, 1.744)],
                     [.011, .020, .007], [CREAM, BONE, TAN], 'Head',
                     n=10, subdiv=2, mat_idx=MAT_C_HAIR, outline=0.45)

        # Dappled fawn flank spots
        for i in range(6):
            yy = -.08 + i * .09
            xx = .222 + .013 * cos(i * 1.7)
            g.oval((s * xx, yy, 1.27 + .04 * sin(i * 1.7)), (.014, .024, .019), CREAM, 'Body',
                   n=12, steps=6, mat_idx=MAT_C_MATTE, outline=0.1)

        # Sculpted Layered Fur Tufts on Neck, Chest Ruff & Flanks (MAT_C_HAIR)
        g.hair_lock(
            [(s * .124, -.697, 1.63), (s * .142, -.63, 1.525), (s * .142, -.60, 1.425)],
            widths=[.026, .048, .003], thicknesses=[.014, .024, .002],
            outward_dirs=[(s * .6, -.8, 0)] * 3, colors=[CREAM, TAN, CREAM],
            bone='Neck', subdiv=3, mat_idx=MAT_C_HAIR, outline=0.65,
        )
        g.hair_lock(
            [(s * .16, -.44, 1.36), (s * .145, -.485, 1.24), (s * .11, -.475, 1.075)],
            widths=[.042, .060, .003], thicknesses=[.018, .028, .002],
            outward_dirs=[(s * .5, -.85, 0)] * 3, colors=[CREAM, CREAM, TAN],
            bone=lambda p: normalize_weights({'Neck': smoothstep(1.12, 1.32, p[2]),
                                              'Body': 1.0 - smoothstep(1.12, 1.32, p[2])}),
            subdiv=3, mat_idx=MAT_C_HAIR, outline=0.7,
        )
        for yy, zz in [(-.24, 1.25), (.32, 1.22)]:
            for j in range(3):
                xx = s * (.234 + .016 * cos(j))
                py = yy + .043 * j
                pz = zz + .077 * cos(j * .9)
                g.hair_lock(
                    [(xx, py, pz), (xx + s * .016, py + .018, pz - .039),
                     (xx + s * .010, py + .026, pz - .082)],
                    widths=[.010, .022, .002], thicknesses=[.008, .012, .002],
                    outward_dirs=[(s, 0, 0)] * 3, colors=[TAN, CREAM, TAN],
                    bone='Body', subdiv=2, mat_idx=MAT_C_HAIR, outline=0.5,
                )

        # Forest leaves sprouting from antler base
        leaf(g, (s * .14, -.56, 1.936), (s * .125, .018, .135), .036, LEAF, 'Head')
        leaf(g, (s * .15, -.56, 1.938), (s * .100, -.045, .052), .032, LIGHT, 'Head')

    # 7. Forged Iron Snare Collar + Beveled Gold Pull-Ring on Neck
    for y, z, r in [(-.412, 1.385, .196), (-.436, 1.425, .188)]:
        g.rings([
            (0, y,        z,        r,        r * .94),
            (0, y - .003, z + .008, r + .008, r * .94 + .008),
            (0, y - .006, z + .020, r + .006, r * .93 + .006),
            (0, y - .008, z + .028, r - .002, r * .92),
        ], [IRON_DARK, IRON, RIM, IRON_DARK], 'Neck', n=32,
           cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.75, quad_cap=True)
    # Beveled brass snare pull-ring hanging at front of collar
    hoop(g, (0, -.608, 1.382), .068, .018, .012, GOLD, 'Neck', n=32, mat_idx=MAT_C_METAL, outline=0.75)

    obj = g.build('StagMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=2048, ao_samples=16, name_prefix='TrapAntler')
    stag_motion(rig)
    save('trap_antler', rig)


def stag_motion(rig):
    action(rig, 'Idle', [(1, {}), (56, {'Neck': (-4, 0, -3), 'Head': (2, 0, 5), 'Tail': (13, 0, 4)}), (111, {})])

    def stride(phase):
        p = {'Body': (phase * 3, 0, 0, 0, 0, -.025), 'Neck': (phase * 4, 0, 0),
             'Head': (-phase * 3, 0, 0), 'Tail': (phase * 12, 0, 0)}
        for s, side in [(-1, 'R'), (1, 'L')]:
            for k, part in [(-1, 'Fore'), (1, 'Hind')]:
                step = phase * k * s
                p[part + 'Upper.' + side] = (step * 27, 0, 0)
                p[part + 'Lower.' + side] = (max(0, -step) * 38, 0, 0)
                p[part + 'Hoof.' + side] = (-step * 8, 0, 0)
        return p

    action(rig, 'Run', [(1, stride(1)), (8, stride(0)), (15, stride(-1)), (22, stride(0)), (29, stride(1))])
    scrape = {'Neck': (32, 0, -6), 'Head': (19, 0, 0), 'ForeUpper.R': (-24, 0, 0),
              'ForeLower.R': (47, 0, 0), 'Tail': (-17, 0, 0)}
    ram = {**stride(1), 'Neck': (39, 0, 0), 'Head': (28, 0, 0)}
    action(rig, 'Windup', [(1, {}), (18, scrape), (30, {**scrape, 'ForeUpper.R': (12, 0, 0)}), (45, scrape)])
    action(rig, 'Attack', [(1, scrape), (8, ram), (18, {**ram, 'ForeUpper.L': (-24, 0, 0)}), (29, ram)])
    action(rig, 'Recover', [(1, ram), (22, {'Neck': (16, 0, -10), 'Head': (8, 0, 7)}), (45, {})])
    action(rig, 'Hit', [(1, {}), (5, {'Neck': (-20, 0, 12), 'Body': (-6, 4, 0)}), (17, {})])
    fallen = {'Root': (3, 78, -8, 0, 0, .24), 'Neck': (22, 6, 0), 'Head': (15, -9, 0), 'ForeUpper.L': (-36, 0, 0)}
    action(rig, 'Death', [(1, {}), (15, {'ForeLower.R': (53, 0, 0), 'ForeUpper.R': (-49, 0, 0), 'Body': (16, 0, 0)}),
                          (36, fallen), (53, fallen)])


def elder():
    bones = [
        ('Root', (0, 0, 0), (0, 0, .37), None),
        ('Pelvis', (0, 0, 1.04), (0, 0, 1.54), 'Root'),
        ('Trunk', (0, 0, 1.54), (0, 0, 2.41), 'Pelvis'),
        ('Crown', (0, 0, 2.41), (0, 0, 3.09), 'Trunk'),
    ]
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.extend([
            ('Wheel.' + side, (s * .75, .052, 2.44), (s * .75, -.10, 2.44), 'Trunk'),
            ('Arm.' + side, (s * .66, 0, 2.38), (s * .99, -.045, 1.85), 'Trunk'),
            ('Claw.' + side, (s * .99, -.045, 1.85), (s * 1.18, -.162, 1.08), 'Arm.' + side),
            ('Leg.' + side, (s * .38, 0, 1.29), (s * .49, -.05, .73), 'Pelvis'),
            ('Foot.' + side, (s * .49, -.05, .73), (s * .53, -.065, .16), 'Leg.' + side),
        ])

    rig = armature('WheelbackElder', bones)
    mat_specs = creature_mat_specs('Wheelback')
    g = Geometry()

    # 1. Sculpted Ancient Treant Trunk (14 smooth rings + continuous Pelvis <-> Trunk <-> Crown weights)
    trunk_levels = [
        (0,  .000, 1.04, .32, .26, BARK_DARK),
        (0,  .004, 1.14, .41, .33, BARK),
        (0,  .010, 1.32, .49, .37, HEART),
        (0,  .004, 1.50, .45, .36, BARK),
        (0,  .000, 1.68, .48, .38, HEART),
        (0,  .002, 1.90, .57, .41, HEART),
        (0,  .008, 2.15, .69, .45, BARK),
        (0,  .014, 2.38, .64, .43, HEART),
        (0,  .018, 2.58, .48, .37, HEART),
        (0,  .016, 2.78, .42, .33, BARK),
        (0,  .012, 2.94, .42, .32, BARK),
        (0,  .006, 3.03, .45, .34, HEART),
    ]

    def trunk_w(p):
        z = p[2]
        if z < 1.65:
            t = smoothstep(1.38, 1.65, z)
            return normalize_weights({'Pelvis': 1.0 - t, 'Trunk': t})
        elif z < 2.62:
            t = smoothstep(2.28, 2.62, z)
            return normalize_weights({'Trunk': 1.0 - t, 'Crown': t})
        return 'Crown'

    g.rings(
        [(x, y, z, rx, ry) for x, y, z, rx, ry, _ in trunk_levels],
        [c for *_, c in trunk_levels],
        trunk_w, n=36, cap_start=True, cap_end=True,
        mat_idx=MAT_C_MATTE, outline=0.95, group='trunk', quad_cap=True,
    )

    # Sawn growth rings on hollow crown top (MAT_C_LEATHER satin cut wood!)
    layers = [(.439, .330, HEART), (.388, .286, BONE), (.352, .257, HEART), (.32, .227, BONE),
              (.28, .206, HEART), (.228, .162, BONE), (.184, .134, HEART), (.130, .10, BONE), (.066, .05, HEART)]
    for i, (rx, ry, m) in enumerate(layers):
        g.rings([(.019, .012, 3.032 + i * .0015, rx, ry), (.019, .012, 3.036 + i * .0015, rx, ry)],
                m, 'Crown', n=32, cap_start=True, cap_end=True,
                mat_idx=MAT_C_LEATHER, outline=0.2, quad_cap=True)

    # Sculpted vertical bark ridges wrapping torso & jagged broken crown spikes (hair_lock -> crisp wood grain!)
    for i in range(23):
        a = TAU * i / 23.0
        xx, yy = cos(a), sin(a)
        out_v = Vector((xx, yy, 0.05)).normalized()
        if yy > -.64 or abs(xx) > .77:
            g.hair_lock(
                [(.41 * xx, .318 * yy, 1.29), (.462 * xx, .365 * yy, 1.59),
                 (.562 * xx, .408 * yy, 1.99), (.625 * xx, .426 * yy, 2.35),
                 (.448 * xx, .342 * yy, 2.67)],
                widths=[.024, .068, .076, .052, .014],
                thicknesses=[.018, .036, .042, .032, .014],
                outward_dirs=[out_v] * 5,
                colors=[BARK_DARK, BARK, HEART if i % 3 == 0 else BARK, BARK, HEART],
                bone=trunk_w, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.75, group='bark',
            )
        if i % 2 == 0:
            high = .14 + .14 * (.5 + .5 * cos(i * 2.7))
            g.hair_lock(
                [(.405 * xx, .312 * yy, 2.83), (.438 * xx, .340 * yy, 3.01),
                 (.465 * xx, .368 * yy, 3.03 + high)],
                widths=[.056, .068, .004], thicknesses=[.026, .032, .004],
                outward_dirs=[out_v] * 3, colors=[BARK, HEART, BONE],
                bone='Crown', subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.85, group='crown',
            )

    # 2. Bilateral Limbs (Continuous Blended Wood Arms & Legs), Shoulder Wagon Wheels, Face, Foliage
    for s, side in [(-1, 'R'), (1, 'L')]:
        arm, claw, leg, foot = 'Arm.' + side, 'Claw.' + side, 'Leg.' + side, 'Foot.' + side

        # Muscular gnarled shoulder knot blended Trunk <-> Arm
        g.oval((s * .68, .015, 2.32), (.30, .32, .32), BARK,
               lambda p, _a=arm, _s=s: normalize_weights({
                   'Trunk': smoothstep(0.72, 0.44, abs(p[0])),
                   _a: 1.0 - smoothstep(0.72, 0.44, abs(p[0])),
               }), n=22, steps=10, mat_idx=MAT_C_MATTE, outline=0.9)

        # Continuous smooth gnarled Arm + Forearm (Arm <-> Claw smooth blend at elbow z=1.84!)
        arm_pts = [
            (s * .67, .000, 2.37),
            (s * .81, -.005, 2.11),
            (s * .985, -.045, 1.84),
            (s * 1.095, -.092, 1.54),
            (s * 1.176, -.155, 1.18),
        ]
        g.sweep_tube(
            arm_pts, [.228, .212, .165, .214, .162], [BARK, HEART, BARK, HEART, BARK],
            lambda p, _a=arm, _c=claw: normalize_weights({
                _a: smoothstep(1.68, 1.98, p[2]),
                _c: 1.0 - smoothstep(1.68, 1.98, p[2]),
            }), n=18, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.95, group='arm',
        )
        # Lush sculpted moss elbow wrap
        g.oval((s * .985, -.039, 1.84), (.205, .212, .185), MOSS,
               normalize_weights({arm: 0.45, claw: 0.55}), n=18, steps=8,
               mat_idx=MAT_C_HAIR, outline=0.7)

        # 4 Sculpted Curved Wooden Claw Fingers + Opposable Thumb
        for j in range(4):
            offset = (j - 1.5) * .096
            g.sweep_tube(
                [(s * (1.165 + offset), -.15, 1.22),
                 (s * (1.207 + offset * 1.27), -.202, 1.06),
                 (s * (1.19 + offset * 1.43), -.268, .882 - .061 * (j % 2))],
                [.066, .048, .009], [BARK, HEART, BONE], claw,
                n=12, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.85,
            )
        g.sweep_tube(
            [(s * 1.034, -.203, 1.38), (s * .946, -.230, 1.265), (s * .912, -.242, 1.155)],
            [.068, .048, .010], [BARK, HEART, BONE], claw,
            n=12, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.85,
        )

        # Smooth rounded hip socket tucked cleanly into pelvis (zero square hip shelf!)
        g.oval((s * .36, .004, 1.24), (.215, .225, .245), BARK,
               lambda p, _l=leg: normalize_weights({
                   'Pelvis': smoothstep(1.12, 1.38, p[2]),
                   _l: 1.0 - smoothstep(1.12, 1.38, p[2]),
               }), n=20, steps=10, mat_idx=MAT_C_MATTE, outline=0.9)
        # Continuous smooth gnarled Leg + Shin (Pelvis <-> Leg <-> Foot smooth blend!)
        leg_pts = [
            (s * .35, .004, 1.28),
            (s * .432, -.029, 1.04),
            (s * .490, -.050, .73),
            (s * .527, -.045, .39),
            (s * .530, -.068, .15),
        ]
        g.sweep_tube(
            leg_pts, [.165, .206, .160, .192, .206], [BARK, HEART, BARK, HEART, BARK],
            lambda p, _l=leg, _f=foot: (
                normalize_weights({'Pelvis': smoothstep(1.12, 1.36, p[2]),
                                   _l: 1.0 - smoothstep(1.12, 1.36, p[2])})
                if p[2] > 1.0 else
                normalize_weights({_l: smoothstep(0.60, 0.86, p[2]),
                                   _f: 1.0 - smoothstep(0.60, 0.86, p[2])})
            ), n=18, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.95, group='leg',
        )
        # Lush sculpted moss knee pad
        g.oval((s * .485, -.054, .729), (.202, .202, .178), MOSS,
               normalize_weights({leg: 0.45, foot: 0.55}), n=18, steps=8,
               mat_idx=MAT_C_HAIR, outline=0.7)

        # Sculpted Grounded Root Toes (planted firmly at z=0.000!)
        for dx in [-.19, -.062, .085, .202]:
            g.hair_lock(
                [(s * (.53 + dx * .27), -.07, .296),
                 (s * (.53 + dx * .67), -.14, .165),
                 (s * (.53 + dx), -.33 - .11 * cos(dx * 8), .006)],
                widths=[.072, .105, .022], thicknesses=[.048, .062, .016],
                outward_dirs=[(0, -.2, 1)] * 3, colors=[BARK, HEART, BONE],
                bone=foot, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.85, tip_taper=False,
            )
        for offset in [-.18, .13]:
            g.hair_lock(
                [(s * (.53 + offset * .3), .03, .237),
                 (s * (.53 + offset * .89), .125, .125),
                 (s * (.53 + offset * 1.2), .279, .006)],
                widths=[.066, .096, .020], thicknesses=[.042, .054, .014],
                outward_dirs=[(0, .2, 1)] * 3, colors=[BARK, HEART, BONE],
                bone=foot, subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.85, tip_taper=False,
            )

        # Signature Twin Beveled Wood-and-Iron Shoulder Wagon Wheels!
        wheel = 'Wheel.' + side
        wx, wy, wz = s * .794, .120, 2.453
        # Forged iron axle & hub collar
        g.sweep_tube([(wx, wy - .210, wz), (wx, wy + .238, wz)], [.146, .172],
                     [IRON_DARK, IRON], wheel, n=20, subdiv=1, mat_idx=MAT_C_METAL, outline=0.8, up_hint=(1, 0, 0))
        # Beveled wooden felloe wheel body
        hoop(g, (wx, wy, wz), .578, .106, .102, HEART, wheel, n=42, mat_idx=MAT_C_LEATHER, outline=0.9)
        # Beveled outer forged iron tire + twin steel cheek bands
        hoop(g, (wx, wy, wz), .600, .036, .114, IRON, wheel, n=42, mat_idx=MAT_C_METAL, outline=0.95)
        hoop(g, (wx, wy - .122, wz), .580, .032, .013, RIM, wheel, n=42, mat_idx=MAT_C_METAL, outline=0.55)
        hoop(g, (wx, wy + .116, wz), .580, .032, .013, RIM, wheel, n=42, mat_idx=MAT_C_METAL, outline=0.55)
        # 9 Turned tapered wooden spokes + 18 brass rim bolts
        for i in range(9):
            a = TAU * i / 9.0 + (.083 if s == 1 else 0.0)
            u, v = cos(a), sin(a)
            g.sweep_tube(
                [(wx + .09 * u, wy, wz + .09 * v),
                 (wx + .30 * u, wy, wz + .30 * v),
                 (wx + .506 * u, wy, wz + .506 * v)],
                [.056, .048, .038], [HEART, WOOD_HI, HEART], wheel,
                n=10, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.7, up_hint=(0, 1, 0),
            )
            for sign in (-1, 1):
                g.oval((wx + .554 * u, wy + sign * .134, wz + .554 * v), (.019, .014, .019),
                       GOLD, wheel, n=10, steps=5, mat_idx=MAT_C_METAL, outline=0.3)
        # Hub ring & gold axle boss cap
        g.sweep_tube([(wx, wy - .175, wz), (wx, wy + .175, wz)], [.126, .126],
                     IRON, wheel, n=20, subdiv=1, mat_idx=MAT_C_METAL, outline=0.6, up_hint=(1, 0, 0))
        g.oval((wx, wy - .195, wz), (.084, .036, .084), GOLD, wheel, n=16, steps=7,
               mat_idx=MAT_C_METAL, outline=0.55)

        # Branching Canopy Horns & Lush Foliage Crown
        branch(g, [(s * .22, .029, 2.93), (s * .36, .05, 3.17), (s * .54, .082, 3.30),
                   (s * .596, .115, 3.46)], [.084, .058, .042, .009], [BARK, HEART, BONE],
               'Crown', sides=12, mat_idx=MAT_C_LEATHER, outline=0.85)
        branch(g, [(s * .36, .05, 3.17), (s * .331, .081, 3.37), (s * .263, .075, 3.48)],
               [.042, .028, .006], [HEART, BONE], 'Crown', sides=10, mat_idx=MAT_C_LEATHER, outline=0.8)
        for j in range(5):
            a = j * 2.399
            leaf(g, (s * (.42 + .032 * j), .06 + .009 * j, 3.21 + .041 * j),
                 (s * (.19 * cos(a)), .14 * sin(a), .132), .066, LEAF if j % 2 else LIGHT, 'Crown')

        # Sculpted Beveled Ancient Face: Brow Plates, Glowing Amber Sap Eyes, Cheek Guard
        def face_plate(points, tone, y=-.408, thick=0.022, m_idx=MAT_C_LEATHER, ol=0.7):
            pts_3d = [(s * xx, y + .13 * xx * xx, zz) for xx, zz in points]
            g.beveled_plate(pts_3d, (0, -1, 0), half_thick=thick, bevel_inset=0.012,
                            bevel_depth=thick * 0.45, rgb=tone, bone='Crown',
                            mat_idx=m_idx, outline=ol)

        # Dark recessed eye socket
        face_plate([(.059, 2.50), (.142, 2.624), (.386, 2.65), (.338, 2.51), (.166, 2.459)],
                   DARK, -.405, thick=0.018, m_idx=MAT_C_MATTE, ol=0.5)
        # Glowing Amber Sap Eye + Bright Catchlight Core (MAT_C_GLASS!)
        face_plate([(.113, 2.516), (.197, 2.582), (.330, 2.605), (.285, 2.535), (.167, 2.498)],
                   GOLD, -.424, thick=0.016, m_idx=MAT_C_GLASS, ol=0.25)
        face_plate([(.181, 2.512), (.213, 2.565), (.233, 2.572), (.222, 2.525)],
                   EYE_HI, -.438, thick=0.010, m_idx=MAT_C_GLASS, ol=0.0)
        # Heavy carved bark brow & highlight ridge
        face_plate([(.028, 2.572), (.116, 2.719), (.325, 2.729), (.473, 2.817),
                    (.370, 2.648), (.178, 2.619), (.075, 2.544)], BARK, -.446, thick=0.026, m_idx=MAT_C_LEATHER, ol=0.85)
        face_plate([(.089, 2.633), (.157, 2.713), (.335, 2.734), (.195, 2.678)],
                   HEART, -.466, thick=0.016, m_idx=MAT_C_LEATHER, ol=0.55)
        # Carved wooden cheek plate
        face_plate([(.159, 2.429), (.365, 2.526), (.455, 2.449), (.334, 2.299), (.207, 2.256)],
                   HEART, -.428, thick=0.022, m_idx=MAT_C_LEATHER, ol=0.75)

        # Arm bark armor plates & mossy shoulder drapes
        for j in range(3):
            xx = s * (.878 + .099 * j)
            yy = -.128 - .033 * j
            g.hair_lock(
                [(xx, yy, 2.063 - .052 * j), (xx + s * .058, yy - .062, 1.96 - .091 * j),
                 (xx + s * .083, yy - .037, 1.76 - .089 * j)],
                widths=[.016, .038, .006], thicknesses=[.012, .024, .005],
                outward_dirs=[(s * .4, -.9, 0)] * 3, colors=[BARK, HEART, BARK],
                bone=arm, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.65,
            )
        for j in range(6):
            xx = s * (.606 + .067 * (j % 3))
            yy = -.064 - .064 * (j // 3)
            zz = 2.56 - .038 * (j % 3)
            leaf(g, (xx, yy, zz), (s * (.12 + .014 * j), -.063, -.10 - .047 * (j % 3)),
                 .060, MOSS if j % 2 else LIGHT, arm)

    # 3. Sculpted Nose Bridge, Maw, Leaf Beard & Glowing Amber Heartwood Chest Core
    g.hair_lock(
        [(0, -.36, 2.75), (0, -.438, 2.60), (0, -.475, 2.437), (0, -.482, 2.368)],
        widths=[.048, .084, .098, .016], thicknesses=[.032, .052, .058, .012],
        outward_dirs=[(0, -1, 0)] * 4, colors=[HEART, HEART, BARK, BONE],
        bone='Crown', subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.8,
    )
    g.beveled_plate(
        [(-.22, -.428, 2.337), (-.089, -.448, 2.362), (0, -.453, 2.334), (.118, -.448, 2.362),
         (.216, -.428, 2.334), (.11, -.441, 2.277), (-.026, -.451, 2.263)],
        (0, -1, 0), half_thick=0.018, bevel_inset=0.010, bevel_depth=0.008,
        rgb=DARK, bone='Crown', mat_idx=MAT_C_MATTE, outline=0.5,
    )
    for i in range(11):
        xx = (i - 5) * .053
        leaf(g, (xx, -.40 + .17 * xx * xx, 2.33 - .045 * (1 - abs(i - 5) / 5)),
             (xx * .318, -.081, -.21 - .14 * cos(xx * 5)), .050, LEAF if i % 3 else MOSS, 'Trunk')

    # Front chest bark plates splitting around luminous amber heartwood knot
    profiles = [(-.47, -.096, 2.14), (-.35, -.265, 2.13), (-.22, -.344, 2.18), (-.095, -.397, 2.08),
                (.055, -.408, 2.12), (.178, -.378, 2.17), (.304, -.306, 2.09), (.435, -.21, 2.16)]
    for j, (xx, yy, zz) in enumerate(profiles):
        g.hair_lock(
            [(xx * 1.12, yy - .031, zz + .10), (xx, yy - .066, zz - .012),
             (xx * .87 + .016, yy - .066, zz - .20), (xx * .79 - .017, yy - .055, zz - .43),
             (xx * .91 + .033, yy - .021, zz - .69)],
            widths=[.020, .078, .062, .044, .005], thicknesses=[.014, .040, .034, .026, .004],
            outward_dirs=[(0, -1, 0)] * 5,
            colors=[BARK, HEART if j % 2 else BARK, HEART, BARK, BARK_DARK],
            bone='Trunk', subdiv=3, mat_idx=MAT_C_LEATHER, outline=0.75,
        )
    for s in (-1, 1):
        branch(g, [(s * .22, -.405, 2.14), (s * .16, -.463, 1.99), (s * .094, -.502, 1.94),
                   (s * .078, -.488, 1.82), (s * .009, -.457, 1.741)],
               [.046, .044, .040, .034, .016], [BARK, HEART, BARK, HEART],
               'Trunk', sides=10, mat_idx=MAT_C_LEATHER, outline=0.7)
    # Recessed dark heartwood cavity + glowing faceted amber crystal core (MAT_C_GLASS!)
    g.oval((0, -.468, 1.923), (.082, .040, .136), DARK, 'Trunk', n=20, steps=9,
           mat_idx=MAT_C_MATTE, outline=0.45)
    g.hair_lock(
        [(0, -.512, 2.025), (-.028, -.528, 1.938), (.006, -.534, 1.876), (.012, -.514, 1.815)],
        widths=[.010, .046, .028, .004], thicknesses=[.010, .032, .020, .004],
        outward_dirs=[(0, -1, 0)] * 4, colors=[EYE_HI, GOLD_HI, GOLD, GOLD],
        bone='Trunk', subdiv=3, mat_idx=MAT_C_GLASS, outline=0.35,
    )

    # Lush Crown Foliage Halo
    for i in range(21):
        a = TAU * i / 21.0
        xx = .48 * cos(a)
        yy = .322 * sin(a)
        if yy < -.16:
            continue
        leaf(g, (xx, yy, 2.91 + .057 * sin(a * 3)),
             (.135 * cos(a), .125 * sin(a), .110 + .05 * cos(i * 1.7)),
             .088, MOSS if i % 2 == 0 else LIGHT, 'Crown')

    # Sculpted Layered Shelf Fungi on Torso (MAT_C_LEATHER)
    for (xx, yy, zz, r) in [(.44, -.28, 1.8, .118), (.48, -.25, 1.734, .089),
                            (-.46, .18, 2.02, .098), (.29, .312, 2.57, .104), (-.39, -.20, 1.48, .074)]:
        g.oval((xx, yy, zz), (r, r * .72, r * .30), BONE, 'Trunk', n=18, steps=7,
               mat_idx=MAT_C_LEATHER, outline=0.65)
        g.oval((xx, yy, zz + .016), (r * .96, r * .70, r * .26), 'ca8a4e', 'Trunk', n=18, steps=7,
               mat_idx=MAT_C_LEATHER, outline=0.65)

    obj = g.build('ElderMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=2048, ao_samples=16, name_prefix='Wheelback')
    elder_motion(rig)
    save('wheelback', rig)


def elder_motion(rig):
    def gesture(tilt, arm, rear=0):
        return {'Trunk': (tilt, 0, 0), 'Crown': (-tilt * .6, 0, 0), 'Arm.L': (arm, -rear, 0),
                'Arm.R': (arm, rear, 0), 'Claw.L': (-max(4, abs(arm) * .35), 0, 0),
                'Claw.R': (-max(4, abs(arm) * .35), 0, 0)}

    action(rig, 'Idle', [(1, {}), (67, {**gesture(-3, 5, 2), 'Wheel.R': (0, 5, 0), 'Crown': (2, 0, 5)}), (133, {})])

    def walk(s):
        return {'Trunk': (4, -s * 4, s * 6), 'Leg.R': (s * 22, 0, 0), 'Leg.L': (-s * 22, 0, 0),
                'Foot.R': (max(0, -s) * 25, 0, 0), 'Foot.L': (max(0, s) * 25, 0, 0),
                'Arm.R': (-s * 19, 0, 0), 'Arm.L': (s * 19, 0, 0), 'Crown': (-3, 0, -s * 4),
                'Wheel.R': (0, s * 14, 0), 'Wheel.L': (0, -s * 14, 0)}

    action(rig, 'Run', [(1, walk(1)), (14, walk(0)), (27, walk(-1)), (40, walk(0)), (53, walk(1))])
    wind = {**gesture(-14, -132, 20), 'Crown': (-10, 0, 10), 'Wheel.L': (0, 83, 0), 'Wheel.R': (0, -80, 0)}
    hit = {**gesture(32, -31, 9), 'Pelvis': (0, 0, 0, 0, -.06, -.095), 'Crown': (-19, 0, 0)}
    action(rig, 'Windup', [(1, {}), (32, wind), (55, {**wind, 'Wheel.L': (0, 113, 0), 'Wheel.R': (0, -113, 0)})])
    action(rig, 'Attack', [(1, wind), (8, hit), (15, {**hit, 'Claw.L': (13, 0, 0), 'Claw.R': (13, 0, 0)}), (34, hit)])
    action(rig, 'Recover', [(1, hit), (30, {**hit, 'Trunk': (22, 0, -8)}), (66, {})])
    action(rig, 'Hit', [(1, {}), (6, gesture(-11, 17, 6)), (18, {})])
    fallen = {'Root': (-78, 0, 8, 0, 0, .5), 'Trunk': (-5, 12, -6), 'Arm.R': (-18, 13, 12), 'Arm.L': (-30, -16, 0),
              'Wheel.R': (0, 134, 0), 'Wheel.L': (0, -76, 0)}
    action(rig, 'Death', [(1, {}), (16, gesture(21, 32, 4)), (33, {'Root': (-28, 0, 8), 'Trunk': (-12, 0, 0)}),
                          (54, fallen), (72, fallen)])


if __name__ == '__main__':
    reset()
    target = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else 'both'
    if target in ['stag', 'both']:
        stag()
    if target in ['elder', 'both']:
        reset()
        elder()
