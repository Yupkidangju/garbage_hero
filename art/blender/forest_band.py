"""Moss boar, shield-husk beetle and the forest's mushroom drummer (Benchmark 1K AO/ORM)."""
import sys
from pathlib import Path
from math import sqrt, cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))
from model_tools import *
from forest_bosses import leaf, branch, spindle

BLACK = '343d43'
FUR = '73503f'
FUR_DARK = '50362b'
OCHRE = 'b7824e'
CREAM = 'f1d9ac'
GOLD = 'e5ad59'
GOLD_HI = 'ffd885'
GREEN = '588557'
LIME = '93b564'
MOSS = '63854b'
PINE = '345f51'
COPPER = 'b66c43'
BRICK = 'be6244'
AMBER = 'f0a559'
SKIN = 'eace9f'
EYE = '332e36'
ROOT_BROWN = '75503c'
HILITE = 'fff5cc'


def make_legged(name, center, head, hips, z):
    bones = [
        ('Root', (0, 0, 0), (0, 0, .1), None),
        ('Body', center, (0, -.1, z + .09), 'Root'),
        ('Head', head, (0, head[1] - .13, head[2] + .04), 'Body'),
    ]
    joints = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        for i, h in enumerate(hips):
            x, y, hz = h
            a = 'Leg' + str(i) + '.' + side
            base = (s * x, y, hz)
            end = (s * (x + .026), y - .027, .06)
            bones.append((a, base, end, 'Body'))
            joints.append((s, i, a, base, end))
    return bones, joints


def motions(rig, steps, windup, hit, ready=None):
    ready = ready or {}
    breathe = {**ready, 'Body': (-3, 0, 0, 0, 0, .009), 'Head': (3, 0, 4)}
    action(rig, 'Idle', [(1, ready), (40, breathe), (79, ready)])

    def stride(s):
        p = {**ready, 'Body': (5 * s, 0, 0, 0, 0, .022 * abs(s)), 'Head': (-s * 6, 0, 0)}
        for sign, i, b, _, _ in steps:
            p[b] = (s * sign * (-1 if i % 2 else 1) * 28, 0, 0)
        return p

    action(rig, 'Run', [(1, stride(1)), (7, stride(0)), (13, stride(-1)), (19, stride(0)), (25, stride(1))])
    action(rig, 'Windup', [(1, ready), (15, windup), (27, windup)])
    action(rig, 'Attack', [(1, windup), (6, hit), (14, hit), (23, {**hit, 'Body': (9, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (15, {**ready, 'Head': (7, 0, -5)}), (30, ready)])
    action(rig, 'Hit', [(1, ready), (4, {**ready, 'Body': (-15, -9, 8), 'Head': (-12, 0, 10)}), (15, ready)])
    fall = {**ready, 'Root': (5, 79, -8, 0, 0, .18), 'Head': (3, 0, 18)}
    action(rig, 'Death', [(1, ready), (10, {**ready, 'Body': (-18, 10, 0)}), (29, fall), (39, fall)])


def boar():
    bones, legs = make_legged('Boar', (0, .11, .31), (0, -.26, .465),
                              [(.161, -.201, .37), (.154, .226, .38)], .48)
    bones.append(('Tail', (0, .36, .46), (0, .52, .51), 'Body'))
    rig = armature('MossBoar', bones)
    mat_specs = creature_mat_specs('MossBoar')
    g = Geometry()

    # 1. Sculpted Barrel Torso & Fierce Boar Head (smooth Body <-> Head / Tail blend)
    def torso_w(p):
        if p[1] < -0.22:
            t = smoothstep(-0.22, -0.36, p[1])
            return normalize_weights({'Body': 1.0 - 0.45 * t, 'Head': 0.45 * t})
        if p[1] > 0.30:
            t = smoothstep(0.30, 0.40, p[1])
            return normalize_weights({'Body': 1.0 - 0.35 * t, 'Tail': 0.35 * t})
        return 'Body'

    spindle(g, [
        (-.365, .414, .105, .130), (-.290, .432, .198, .212), (-.185, .448, .236, .238),
        (-.070, .457, .248, .244), ( .074, .458, .252, .234), ( .195, .444, .232, .214),
        ( .285, .432, .196, .184), ( .345, .425, .155, .148), ( .392, .424, .062, .080),
    ], [FUR_DARK, FUR, OCHRE, FUR, FUR, FUR, OCHRE, FUR, FUR_DARK],
       torso_w, n=32, mat_idx=MAT_C_MATTE, outline=0.95)

    spindle(g, [
        (-.644, .341, .102, .074), (-.588, .354, .124, .100), (-.515, .382, .142, .122),
        (-.440, .430, .165, .158), (-.360, .472, .184, .178), (-.290, .488, .185, .160),
        (-.236, .500, .118, .108),
    ], [OCHRE, FUR, OCHRE, FUR, FUR, FUR_DARK, FUR],
       lambda p: normalize_weights({'Head': 1.0 - 0.40 * smoothstep(-0.34, -0.23, p[1]),
                                    'Body': 0.40 * smoothstep(-0.34, -0.23, p[1])}),
       n=30, mat_idx=MAT_C_MATTE, outline=0.95)

    # Rounded leather snout disk
    g.oval((0, -.632, .359), (.116, .042, .068), 'b07a68', 'Head', n=26, steps=10,
           mat_idx=MAT_C_LEATHER, outline=0.65)

    # 2. Continuous Smooth Blended Boar Legs + Cloven Hooves (planted at z=0.000!)
    for s, _, leg, top, foot in legs:
        joint = (top[0] * 1.05, top[1] + .005, .21)
        g.oval(top, (.084, .090, .132), FUR,
               lambda p, _l=leg, _tz=top[2]: normalize_weights({
                   'Body': 0.48 * smoothstep(_tz - 0.08, _tz + 0.08, p[2]),
                   _l: 1.0 - 0.48 * smoothstep(_tz - 0.08, _tz + 0.08, p[2]),
               }), n=22, steps=10, mat_idx=MAT_C_MATTE, outline=0.85)
        g.sweep_tube(
            [top, joint, foot], [.078, .054, .038], [FUR, OCHRE, FUR_DARK],
            lambda p, _l=leg, _tz=top[2]: normalize_weights({
                'Body': 0.35 * smoothstep(_tz - 0.06, _tz + 0.04, p[2]),
                _l: 1.0 - 0.35 * smoothstep(_tz - 0.06, _tz + 0.04, p[2]),
            }), n=16, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.85,
        )
        g.rings([
            (foot[0], foot[1] - .020, 0.000, .053, .064),
            (foot[0], foot[1] - .017, 0.032, .056, .066),
            (foot[0], foot[1],        0.084, .037, .045),
        ], [BLACK, BLACK, FUR], leg, n=18, cap_start=True, cap_end=True,
           mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)
        g.sweep_tube([(foot[0], foot[1] - .074, .030), (foot[0], foot[1] - .080, .004)],
                     [.006, .003], CREAM, leg, n=8, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.2)

    # 3. Bilateral Nostrils, Glossy Fierce Golden Eyes, Curved Ivory Tusks, Ears, Brows & Flank Fur
    for s in (-1, 1):
        g.oval((s * .047, -.668, .360), (.019, .008, .024), BLACK, 'Head', n=14, steps=6,
               mat_idx=MAT_C_MATTE, outline=0.25)
        # Glossy Fierce Golden Eye (MAT_C_GLASS!)
        g.oval((s * .137, -.466, .470), (.042, .060, .037), BLACK, 'Head', n=20, steps=9,
               mat_idx=MAT_C_LEATHER, outline=0.45)
        g.oval((s * .159, -.495, .472), (.025, .030, .022), GOLD, 'Head', n=18, steps=8,
               mat_idx=MAT_C_GLASS, outline=0.25)
        g.oval((s * .176, -.510, .473), (.009, .012, .017), EYE, 'Head', n=12, steps=6,
               mat_idx=MAT_C_GLASS, outline=0.0)
        g.oval((s * .179, -.516, .482), (.006, .006, .006), HILITE, 'Head', n=10, steps=5,
               mat_idx=MAT_C_GLASS, outline=0.0)

        # Sweeping Curved Ivory Tusks (MAT_C_LEATHER satin bone + sharp ivory tips!)
        branch(g, [
            (s * .110, -.512, .313), (s * .170, -.549, .315), (s * .217, -.572, .375),
            (s * .217, -.592, .455), (s * .197, -.605, .486),
        ], [.032, .031, .023, .012, .0025], [OCHRE, CREAM, CREAM, HILITE],
               'Head', sides=12, mat_idx=MAT_C_LEATHER, outline=0.85, subdiv=3)

        # Sculpted Pointed Boar Ears & Angry Brow Ridge
        g.hair_lock(
            [(s * .103, -.342, .556), (s * .178, -.307, .600), (s * .225, -.268, .695)],
            widths=[.046, .058, .004], thicknesses=[.024, .028, .003],
            outward_dirs=[(0, -1, 0.2)] * 3, colors=[FUR, OCHRE, FUR_DARK],
            bone='Head', subdiv=3, mat_idx=MAT_C_MATTE, outline=0.85,
        )
        g.sweep_tube([(s * .095, -.514, .518), (s * .150, -.449, .552), (s * .175, -.389, .548)],
                     [.022, .040, .016], [FUR_DARK, FUR, OCHRE], 'Head',
                     n=12, subdiv=2, mat_idx=MAT_C_HAIR, outline=0.6)

        # Swept Flank Fur Locks (MAT_C_HAIR!)
        for j in range(5):
            yy = -.29 + .099 * j
            a = j * .95
            g.hair_lock(
                [(s * .195, yy, .545 + .023 * cos(a)), (s * .228, yy + .034, .512),
                 (s * .250, yy + .064, .428)],
                widths=[.020, .042, .004], thicknesses=[.012, .018, .003],
                outward_dirs=[(s, 0, 0)] * 3, colors=[OCHRE, FUR, FUR_DARK],
                bone='Body', subdiv=2, mat_idx=MAT_C_HAIR, outline=0.65,
            )

    # 4. Sculpted Curved Boar Tail + Tuft
    branch(g, [(0, .352, .46), (.023, .424, .469), (.036, .472, .512), (.027, .491, .574)],
           [.020, .016, .013, .009], [FUR, OCHRE, FUR],
           lambda p: normalize_weights({'Body': 1.0 - smoothstep(.35, .43, p[1]),
                                        'Tail': smoothstep(.35, .43, p[1])}),
           sides=10, mat_idx=MAT_C_MATTE, outline=0.75)
    g.oval((.025, .490, .574), (.026, .023, .038), FUR_DARK, 'Tail', n=14, steps=7,
           mat_idx=MAT_C_HAIR, outline=0.65)

    # 5. Lush Layered Moss Mane, Crest Blades, Leaves & Cute Back Mushrooms
    for j in range(10):
        yy = -.268 + j * .064
        zz = .635 + .028 * cos(j * .47)
        g.oval((0, yy, zz), (.122 + .029 * sin(j * .7), .075, .058), MOSS, 'Body',
               n=18, steps=9, mat_idx=MAT_C_MATTE, outline=0.75)
        g.hair_lock(
            [(0, yy, zz + .008), (.014, yy + .031, zz + .068), (.033, yy + .082, zz + .118)],
            widths=[.032, .044, .004], thicknesses=[.014, .020, .003],
            outward_dirs=[(0, -0.4, 0.9)] * 3, colors=[PINE, GREEN, LIME],
            bone='Body', subdiv=2, mat_idx=MAT_C_HAIR, outline=0.65,
        )
        for s in (-1, 1):
            leaf(g, (s * .063, yy, zz + .016),
                 (s * (.092 + .023 * cos(j)), .040, .052 + .027 * sin(j * .9)),
                 .038, LIME if j % 3 == 0 else GREEN, 'Body', tip_rgb=LIME)

    for i in range(3):
        xx = .075 + .018 * i
        yy = -.138 + .056 * i
        zz = .685
        g.sweep_tube([(xx, yy, zz - .022), (xx, yy, zz + .026)], [.009, .0075],
                     CREAM, 'Body', n=10, subdiv=1, mat_idx=MAT_C_MATTE, outline=0.4)
        g.oval((xx, yy, zz + .025), (.022, .020, .013), COPPER, 'Body', n=14, steps=6,
               mat_idx=MAT_C_LEATHER, outline=0.5)

    obj = g.build('MossBoarMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='MossBoar')

    wind = {'Body': (13, 0, 0, 0, 0, -.025), 'Head': (33, 0, -4), 'Leg0.R': (-24, 0, 0), 'Tail': (29, 0, 0)}
    hit = {'Body': (8, 0, 0, 0, -.048, .032), 'Head': (-20, 0, 0), 'Leg0.R': (-28, 0, 0),
           'Leg0.L': (-28, 0, 0), 'Leg1.R': (25, 0, 0), 'Leg1.L': (25, 0, 0), 'Tail': (-21, 0, 0)}
    motions(rig, legs, wind, hit)
    save('moss_boar', rig)


def beetle():
    bones, legs = make_legged('Husk', (0, .06, .26), (0, -.197, .23),
                              [(.150, -.135, .26), (.182, .032, .24), (.153, .19, .25)], .35)
    for s, side in [(-1, 'R'), (1, 'L')]:
        bones.append(('Shield.' + side, (s * .020, -.141, .334), (s * .155, .207, .442), 'Body'))

    rig = armature('HuskShield', bones)
    mat_specs = creature_mat_specs('HuskShield')
    g = Geometry()

    # 1. Sculpted Armored Chitin Underbody & Head (MAT_C_LEATHER)
    g.oval((0, .033, .252), (.216, .295, .152), BLACK, 'Body', n=28, steps=12,
           mat_idx=MAT_C_LEATHER, outline=0.9)
    g.oval((0, -.221, .234), (.146, .130, .088), PINE,
           lambda p: normalize_weights({'Body': 0.35 * smoothstep(-0.18, -0.11, p[1]),
                                        'Head': 1.0 - 0.35 * smoothstep(-0.18, -0.11, p[1])}),
           n=24, steps=10, mat_idx=MAT_C_LEATHER, outline=0.85)

    # 2. 6 Articulated Chitin Legs (smooth sweep_tube + golden knee caps + beveled claws at z=0.0!)
    for s, i, leg, base, foot in legs:
        yy = base[1]
        zz = base[2]
        knee = (s * (.285 + .018 * (i == 1)), yy + .048 * (i - 1), zz + .035)
        ankle = (s * (.306 + .016 * (i == 1)), yy - .027, zz * .39)
        toe = (s * (.349 + .024 * (i == 1)), yy - .096, .009)
        branch(g, [base, knee, ankle, toe], [.034, .026, .016, .004], [OCHRE, BLACK, COPPER],
               lambda p, _l=leg, _bx=abs(base[0]): normalize_weights({
                   'Body': 0.40 * smoothstep(_bx + 0.06, _bx, abs(p[0])),
                   _l: 1.0 - 0.40 * smoothstep(_bx + 0.06, _bx, abs(p[0])),
               }), sides=12, mat_idx=MAT_C_LEATHER, outline=0.8, subdiv=2)
        g.oval(knee, (.032, .031, .030), GOLD, leg, n=14, steps=7, mat_idx=MAT_C_METAL, outline=0.5)
        g.beveled_plate(
            [toe, (toe[0] - s * .025, toe[1] + .048, .002), (toe[0] + s * .014, toe[1] + .028, .002)],
            (0, 0, 1), half_thick=0.005, bevel_inset=0.003, bevel_depth=0.002,
            rgb=BLACK, bone=leg, mat_idx=MAT_C_LEATHER, outline=0.55,
        )

    # 3. Bilateral Curved Wood-Chitin Carapace Shields (Smooth continuous cloth_sheet replacing 224 flat panels!)
    wood_cols = ['b69c5c', 'b19759', 'ae8b52', '9e764a', '99734c', 'ac8952', '806645', '627758', '556c4f']
    for s, side in [(-1, 'R'), (1, 'L')]:
        shield = 'Shield.' + side
        rows = []
        for j in range(15):
            t = j / 14.0
            yy = -.257 + .630 * t
            w = .012 + .240 * (sin(pi * t) ** .72)
            h = .048 + .166 * (sin(pi * t) ** .71)
            row = []
            for i in range(9):
                u = i / 8.0
                row.append((s * (.009 + w * u), yy, .317 + h * sqrt(max(0.0, 1.0 - u * u)) - .050 * u))
            rows.append(row)

        # Ensure consistent outward normal orientation for left vs right grid
        grid_ordered = [list(reversed(r)) for r in rows] if s < 0 else rows

        def shell_col(r, c, rv, cu, _s=s):
            idx = (8 - c) if _s < 0 else c
            base_c = wood_cols[min(len(wood_cols) - 1, idx)]
            return lerp_hex(base_c, GOLD, 0.14 * sin(pi * rv))

        g.cloth_sheet(
            grid_ordered, 0.015, shell_col, BLACK, shield,
            mat_idx=MAT_C_LEATHER, outline=0.9,
        )

        # Raised beveled metal & wood trim ribs + pale inlays + brass rivets
        for i in (0, 3, 7):
            pts = [Vector(row[i]) + Vector((0, 0, .010)) for row in rows[1:-1]]
            g.sweep_tube(
                pts, [.005 if i == 3 else .008] * len(pts),
                PINE if i == 7 else GOLD, shield, n=8, subdiv=1,
                mat_idx=MAT_C_LEATHER if i == 7 else MAT_C_METAL, outline=0.45,
            )
        for j in (3, 6, 9, 12):
            a = Vector(rows[j][4]) + Vector((0, 0, .012))
            b = Vector(rows[min(14, j + 2)][6]) + Vector((0, 0, .012))
            g.sweep_tube([a, b], [.007, .003], CREAM, shield, n=8, subdiv=1,
                         mat_idx=MAT_C_LEATHER, outline=0.3)
            g.oval(Vector(rows[j][7]) + Vector((0, 0, .012)), (.014, .014, .010), GOLD, shield,
                   n=10, steps=5, mat_idx=MAT_C_METAL, outline=0.3)

        # Glossy Beetle Eyes (MAT_C_GLASS!), Curved Bronze Mandibles, Antennae & Moss Sprigs
        g.oval((s * .094, -.299, .249), (.044, .042, .027), BLACK, 'Head', n=18, steps=8,
               mat_idx=MAT_C_LEATHER, outline=0.45)
        g.oval((s * .101, -.326, .250), (.031, .018, .015), GOLD_HI, 'Head', n=16, steps=8,
               mat_idx=MAT_C_GLASS, outline=0.2)
        branch(g, [
            (s * .104, -.314, .197), (s * .152, -.376, .203),
            (s * .163, -.404, .239), (s * .126, -.435, .252),
        ], [.028, .022, .017, .0025], [COPPER, OCHRE, CREAM],
               'Head', sides=10, mat_idx=MAT_C_METAL, outline=0.75, subdiv=3)
        branch(g, [
            (s * .072, -.286, .285), (s * .097, -.326, .325), (s * .164, -.352, .350),
        ], [.010, .007, .0025], [BLACK, OCHRE], 'Head', sides=8, mat_idx=MAT_C_LEATHER, outline=0.55)
        for j in range(3):
            yy = -.15 + j * .131
            leaf(g, (s * .14, yy, .445), (s * .045, .096, .030), .020, MOSS, shield, tip_rgb=LIME)

    # 4. Layered Beveled Pentagonal Face Shield (beveled_plate + metallic gold trim & central boss!)
    outline = [
        (-.047, -.300, .554), (.133, -.266, .504), (.197, -.284, .418), (.183, -.308, .305),
        (0, -.348, .208), (-.183, -.308, .305), (-.197, -.284, .418), (-.133, -.266, .504),
    ]
    center = Vector((0, -.326, .393))
    g.beveled_plate(
        [Vector(v) + Vector((0, .018, 0)) for v in outline], (0, -1, 0),
        half_thick=0.022, bevel_inset=0.012, bevel_depth=0.010,
        rgb=PINE, bone='Head', mat_idx=MAT_C_LEATHER, outline=0.95,
    )
    g.beveled_plate(
        [center + (Vector(v) - center) * .90 + Vector((0, -.002, 0)) for v in outline], (0, -1, 0),
        half_thick=0.014, bevel_inset=0.008, bevel_depth=0.007,
        rgb=GOLD, edge_rgb=GOLD_HI, bone='Head', mat_idx=MAT_C_METAL, outline=0.75,
    )
    g.beveled_plate(
        [center + (Vector(v) - center) * .80 + Vector((0, -.012, 0)) for v in outline], (0, -1, 0),
        half_thick=0.012, bevel_inset=0.007, bevel_depth=0.005,
        rgb=GREEN, bone='Head', mat_idx=MAT_C_LEATHER, outline=0.55,
    )
    for s in (-1, 1):
        g.beveled_plate(
            [(s * .052, -.344, .458), (s * .139, -.324, .433),
             (s * .126, -.334, .405), (s * .049, -.351, .438)],
            (0, -1, 0), half_thick=0.007, bevel_inset=0.003, bevel_depth=0.003,
            rgb=CREAM, bone='Head', mat_idx=MAT_C_LEATHER, outline=0.35,
        )
    # Domed metallic shield boss
    g.oval((0, -.354, .395), (.048, .022, .053), COPPER, 'Head', n=18, steps=8,
           mat_idx=MAT_C_METAL, outline=0.65)
    g.oval((0, -.371, .398), (.032, .014, .034), GOLD_HI, 'Head', n=16, steps=7,
           mat_idx=MAT_C_METAL, outline=0.35)

    obj = g.build('ShieldBeetleMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='HuskShield')

    wind = {'Head': (-16, 0, 0), 'Shield.L': (0, -22, 0), 'Shield.R': (0, 22, 0), 'Body': (-9, 0, 0)}
    hit = {'Head': (21, 0, 0), 'Shield.L': (0, -8, 0), 'Shield.R': (0, 8, 0), 'Body': (18, 0, 0, 0, -.043, .016)}
    motions(rig, legs, wind, hit)
    save('husk_shield', rig)


def drummer():
    bones = [
        ('Root', (0, 0, 0), (0, 0, .11), None),
        ('Body', (0, .015, .20), (0, 0, .47), 'Root'),
        ('Head', (0, 0, .47), (0, 0, .67), 'Body'),
        ('Drum', (0, -.092, .319), (0, -.231, .33), 'Body'),
    ]
    legs = []
    for s, side in [(-1, 'R'), (1, 'L')]:
        foot = 'Leg0.' + side
        base = (s * .083, .016, .20)
        tip = (s * .102, -.031, .045)
        legs.append((s, 0, foot, base, tip))
        bones.extend([
            (foot, base, tip, 'Body'),
            ('Mallet.' + side, (s * .116, -.003, .394), (s * .194, -.105, .282), 'Body'),
        ])

    rig = armature('SporeDrummer', bones)
    mat_specs = creature_mat_specs('DrumShroom')
    g = Geometry()

    # 1. Smooth Organic Mushroom Stalk Torso (Body <-> Head blend at neck!)
    g.rings([
        (0, .016, .132, .092, .080),
        (0, .018, .178, .127, .099),
        (0, .014, .266, .145, .103),
        (0, .008, .358, .138, .099),
        (0, .005, .448, .116, .101),
        (0, .004, .500, .125, .103),
    ], [OCHRE, SKIN, SKIN, SKIN, CREAM, CREAM],
       lambda p: normalize_weights({'Body': 1.0 - smoothstep(0.43, 0.50, p[2]),
                                    'Head': smoothstep(0.43, 0.50, p[2])}),
       n=32, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.95, quad_cap=True)

    # 2. Bilateral Smooth Legs/Boots & Arms/Drumsticks (Body <-> Leg / Mallet smooth blends!)
    for s, side in [(-1, 'R'), (1, 'L')]:
        foot = 'Leg0.' + side
        mallet = 'Mallet.' + side
        g.sweep_tube(
            [(s * .078, .016, .195), (s * .092, .009, .130), (s * .102, .002, .070)],
            [.048, .041, .036], [SKIN, SKIN, CREAM],
            lambda p, _f=foot: normalize_weights({
                'Body': 0.45 * smoothstep(0.14, 0.20, p[2]),
                _f: 1.0 - 0.45 * smoothstep(0.14, 0.20, p[2]),
            }), n=16, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.85,
        )
        # Grounded boots flush at z = 0.000
        g.rings([
            (s * .102, -.035, 0.000, .053, .075),
            (s * .102, -.036, 0.028, .058, .082),
            (s * .102, -.020, 0.060, .050, .066),
            (s * .102,  .002, 0.075, .036, .040),
        ], [ROOT_BROWN, COPPER, OCHRE, CREAM], foot, n=22, cap_start=True, cap_end=True,
           mat_idx=MAT_C_LEATHER, outline=0.85, quad_cap=True)

        # Smooth curved arm + hand blended Body <-> Mallet
        g.sweep_tube(
            [(s * .126, .005, .392), (s * .168, -.038, .342), (s * .202, -.084, .294)],
            [.040, .032, .026], [SKIN, SKIN, CREAM],
            lambda p, _m=mallet: normalize_weights({
                'Body': 0.40 * smoothstep(0.155, 0.115, abs(p[0])),
                _m: 1.0 - 0.40 * smoothstep(0.155, 0.115, abs(p[0])),
            }), n=14, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.8,
        )
        g.oval((s * .202, -.086, .295), (.037, .042, .034), CREAM, mallet, n=16, steps=8,
               mat_idx=MAT_C_MATTE, outline=0.7)

        # Sculpted wooden drumstick & glowing amber-gold resonant mallet head!
        a = (s * .220, -.041, .266)
        b = (s * .170, -.246, .402)
        g.sweep_tube([a, b], [.0095, .0115], [ROOT_BROWN, OCHRE], mallet, n=12, subdiv=1,
                     mat_idx=MAT_C_LEATHER, outline=0.6)
        g.oval(b, (.034, .036, .034), AMBER, mallet, n=18, steps=9,
               mat_idx=MAT_C_METAL, outline=0.7)
        g.oval((b[0], b[1] - .006, b[2] + .012), (.026, .027, .021), GOLD_HI, mallet, n=14, steps=7,
               mat_idx=MAT_C_GLASS, outline=0.25)

    # 3. Sculpted Undulating Spotted Mushroom Cap (High-res smooth wavy brim + radial gills + cream spots)
    cap_start = len(g.verts)
    rings, colors = [], []
    cap_profile = [
        (.075, .476, CREAM), (.170, .478, SKIN), (.255, .495, CREAM),
        (.278, .510, CREAM), (.274, .534, AMBER), (.246, .576, BRICK),
        (.204, .634, BRICK), (.142, .690, 'd9784a'), (.078, .728, AMBER), (.018, .740, AMBER),
    ]
    for r, z, tone in cap_profile:
        row = []
        for i in range(48):
            a = TAU * i / 48.0
            wave = (.004 + .009 * r / .278) * sin(3 * a + .3) + .005 * cos(5 * a)
            row.append((r * cos(a) - .018 * (z - .48), .015 + r * .91 * sin(a), z + wave))
        rings.append(row)
        colors.append(tone)
    g.loft(rings, colors, 'Head', smooth=True, cap_start=True, cap_end=True,
           mat_idx=MAT_C_LEATHER, outline=0.95, quad_cap=True)

    # Smooth radial mushroom underside gills
    for i in range(24):
        a = TAU * i / 24.0
        g.sweep_tube([
            (.096 * cos(a), .015 + .087 * sin(a), .472),
            (.177 * cos(a), .015 + .163 * sin(a), .476),
            (.255 * cos(a), .015 + .231 * sin(a), .493 + .01 * sin(3 * a + .3)),
        ], [.004, .008, .003], OCHRE, 'Head', n=8, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.25)

    # Smooth domed cream spots across cap
    for j, (_, n_s, z, r, spot) in enumerate([
        (0, 13, .548, .262, .019), (1, 10, .606, .222, .026),
        (2,  7, .659, .176, .021), (3,  4, .703, .113, .025),
    ]):
        for i in range(n_s):
            a = TAU * (i + .42 * (j % 2)) / n_s
            if cos(a * 1.3 + j) > .95:
                continue
            p = (r * cos(a), .015 + r * .91 * sin(a), z + .009 * sin(3 * a + .3))
            g.oval(p, (spot * 1.2, spot, spot * .72), CREAM, 'Head', n=14, steps=7,
                   mat_idx=MAT_C_MATTE, outline=0.2)

    pivot = Vector((0, .01, .49))
    tilt = Euler((radians(-13), 0, radians(-4))).to_matrix()
    for i in range(cap_start, len(g.verts)):
        g.verts[i] = tuple(pivot + tilt @ (Vector(g.verts[i]) - pivot))

    # 4. Cute Expressive Face (Glossy Catchlight Eyes, Rosy Blush, Brows & Smile!)
    for s in (-1, 1):
        g.oval((s * .057, -.094, .427), (.018, .010, .028), EYE, 'Body', n=18, steps=9,
               mat_idx=MAT_C_GLASS, outline=0.25)
        g.oval((s * .056, -.104, .439), (.006, .004, .008), HILITE, 'Body', n=10, steps=5,
               mat_idx=MAT_C_GLASS, outline=0.0)
        g.oval((s * .088, -.082, .406), (.024, .009, .012), 'd2947d', 'Body', n=14, steps=6,
               mat_idx=MAT_C_MATTE, outline=0.0)
        g.sweep_tube([(s * .038, -.093, .451), (s * .069, -.089, .463)], [.0045, .005],
                     ROOT_BROWN, 'Body', n=8, subdiv=1, mat_idx=MAT_C_MATTE, outline=0.15)
    g.sweep_tube([(-.017, -.103, .398), (0, -.109, .391), (.016, -.105, .397)],
                 [.0025, .0045, .0025], ROOT_BROWN, 'Body', n=8, subdiv=2, mat_idx=MAT_C_MATTE, outline=0.15)

    # 5. Sculpted Waist Support Drum (Wood barrel + Metallic Gold Hoops + Zig-Zag Tension Ropes + Leaf Straps!)
    drum = 'Drum'
    g.rings([
        (0, -.146, .177, .158, .111),
        (0, -.155, .194, .165, .118),
        (0, -.161, .244, .170, .122),
        (0, -.168, .308, .165, .119),
        (0, -.171, .326, .166, .121),
    ], [ROOT_BROWN, COPPER, COPPER, ROOT_BROWN, CREAM], drum, n=32,
       cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.9, quad_cap=True)
    # Beveled metallic gold top & bottom hollow drum hoops (never cap across the parchment head!)
    for z_h, y_h in [(.322, -.171), (.186, -.152)]:
        r_in_x, r_in_y = .156, .112
        r_out_x, r_out_y = .175, .127
        z0, z1 = z_h - .002, z_h + .018
        bv = .003
        # Watertight hollow beveled elliptical hoop around Z axis
        prof = [
            (r_in_x + bv,  r_in_y + bv,  z0),
            (r_out_x - bv, r_out_y - bv, z0),
            (r_out_x,      r_out_y,      z0 + bv),
            (r_out_x,      r_out_y,      z1 - bv),
            (r_out_x - bv, r_out_y - bv, z1),
            (r_in_x + bv,  r_in_y + bv,  z1),
            (r_in_x,       r_in_y,       z1 - bv),
            (r_in_x,       r_in_y,       z0 + bv),
        ]
        n_seg = 36
        h_rings = []
        for i in range(n_seg):
            a = TAU * i / n_seg
            ca, sa = cos(a), sin(a)
            ring = []
            for k, (rx, ry, zz) in enumerate(prof):
                pt = (rx * ca, y_h + ry * sa, zz)
                tone = GOLD_HI if k in (2, 3, 4) else GOLD
                ring.append(g.vertex(pt, tone, drum, 0.7))
            h_rings.append(ring)
        for i in range(n_seg):
            lo, hi = h_rings[i], h_rings[(i + 1) % n_seg]
            for k in range(8):
                kn = (k + 1) % 8
                g._add_face((lo[k], lo[kn], hi[kn], hi[k]), smooth=True, mat_idx=MAT_C_METAL, group='drum')
    # Taut parchment drumhead cleanly seated inside the hollow top hoop (zero Z-overlap!)
    g.rings([(0, -.171, .326, .158, .114), (0, -.171, .335, .158, .114)],
            CREAM, drum, n=36, cap_start=True, cap_end=True, mat_idx=MAT_C_MATTE, outline=0.35, quad_cap=True)
    g.oval((0, -.171, .338), (.044, .033, .005), GOLD, drum, n=18, steps=6,
           mat_idx=MAT_C_METAL, outline=0.2)
    # Crisp zig-zag golden tension ropes around drum body
    for i in range(12):
        a = TAU * i / 12.0
        b = a + TAU / 24.0
        c = a + TAU / 12.0
        g.sweep_tube([
            (.168 * cos(a), -.170 + .122 * sin(a), .318),
            (.166 * cos(b), -.153 + .122 * sin(b), .196),
            (.168 * cos(c), -.170 + .122 * sin(c), .318),
        ], [.0045, .0045, .0045], GOLD, drum, n=8, subdiv=1, mat_idx=MAT_C_METAL, outline=0.3)

    # Green woven leaf shoulder straps holding the drum
    for s in (-1, 1):
        g.hair_lock(
            [(s * .097, .064, .42), (s * .102, -.064, .395), (s * .115, -.119, .306)],
            widths=[.014, .016, .015], thicknesses=[.008, .009, .008],
            outward_dirs=[(s * .7, -.6, .3)] * 3, colors=[PINE, GREEN, LIME],
            bone='Body', subdiv=3, mat_idx=MAT_C_HAIR, outline=0.55, tip_taper=False,
        )

    obj = g.build('SporeDrummerMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='DrumShroom')

    idle = {'Mallet.L': (-23, 0, 0), 'Mallet.R': (-8, 0, 0)}
    wind = {**idle, 'Body': (-8, 0, 0), 'Head': (-9, 0, 0), 'Mallet.L': (-87, 0, -12), 'Mallet.R': (-108, 0, 9)}
    impact = {'Body': (16, 0, 0, 0, 0, -.015), 'Head': (-13, 0, 0), 'Mallet.L': (27, 0, -4),
              'Mallet.R': (19, 0, 6), 'Drum': (9, 0, 0)}
    motions(rig, legs, wind, impact, idle)
    old = bpy.data.actions.get('Attack')
    bpy.data.actions.remove(old)
    left = {**impact, 'Mallet.L': (-61, 0, -3), 'Mallet.R': (25, 0, 0)}
    right = {**impact, 'Mallet.L': (25, 0, 0), 'Mallet.R': (-59, 0, 4)}
    action(rig, 'Attack', [(1, wind), (7, left), (14, right), (21, left), (28, impact), (35, idle)])
    save('drum_shroom', rig)


if __name__ == '__main__':
    chosen = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['boar', 'beetle', 'drummer']
    for name in chosen:
        reset()
        {'boar': boar, 'beetle': beetle, 'drummer': drummer}[name]()
