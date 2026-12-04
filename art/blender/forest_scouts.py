"""The acorn mouse and pine wasp, two first-encounter forest animals (Benchmark 1K AO/ORM)."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))
from model_tools import *
from forest_bosses import leaf, branch

SOOT = '373b41'
FUR = 'a87859'
DARK = '79513f'
PALE = 'f2d3a5'
PINK = 'd88b80'
PINK_HI = 'ebb0a6'
CAP = '926137'
ROOT = '6a4d35'
GOLD = 'e8b45e'
LEAF = '538a62'
LEAF_HI = '86b974'
HILITE = 'f7ffcf'
WASP = '354957'
WASP_DARK = '23313c'
BAND = 'e3aa44'
HONEY = 'f7d885'
WING = 'b0dfc4'
WING_REAR = '89c4b1'
VEIN = '577e76'
EMERALD = '4ea69e'


def mouse():
    bones = [
        ('Root', (0, 0, 0), (0, 0, .1), None),
        ('Body', (0, .085, .18), (0, -.07, .409), 'Root'),
        ('Head', (0, -.061, .403), (0, -.18, .611), 'Body'),
        ('Tail', (0, .179, .208), (.102, .384, .229), 'Body'),
        ('TailTip', (.102, .384, .229), (.046, .518, .397), 'Tail'),
    ]
    for s, side in [(1, 'L'), (-1, 'R')]:
        bones.extend([
            ('Ear.' + side, (s * .118, -.064, .556), (s * .203, -.059, .68), 'Head'),
            ('Paw.' + side, (s * .108, -.055, .34), (s * .148, -.165, .195), 'Body'),
            ('Foot.' + side, (s * .133, .071, .203), (s * .159, -.022, .032), 'Root'),
        ])

    rig = armature('AcornScout', bones)
    mat_specs = creature_mat_specs('AcornMouse')
    g = Geometry()

    # 1. Sculpted Organic Torso & Cream Belly (smooth Body <-> Head / Tail blend)
    def body_w(p):
        if p[2] > 0.36:
            t = smoothstep(0.36, 0.45, p[2])
            return normalize_weights({'Body': 1.0 - 0.38 * t, 'Head': 0.38 * t})
        if p[1] > 0.16 and p[2] < 0.28:
            t = smoothstep(0.16, 0.25, p[1])
            return normalize_weights({'Body': 1.0 - 0.35 * t, 'Tail': 0.35 * t})
        return 'Body'

    g.oval((0, .058, .259), (.188, .200, .222), FUR, body_w, n=28, steps=14,
           mat_idx=MAT_C_MATTE, outline=0.95)
    g.oval((0, -.073, .275), (.148, .098, .182), PALE, body_w, n=24, steps=12,
           mat_idx=MAT_C_MATTE, outline=0.55)
    # Soft fluffy chest tuft
    g.hair_lock(
        [(0, -.152, .365), (0, -.174, .325), (0, -.168, .278)],
        widths=[.036, .048, .006], thicknesses=[.012, .016, .003],
        outward_dirs=[(0, -1, 0)] * 3, colors=[PALE, PALE, HILITE],
        bone='Body', subdiv=2, mat_idx=MAT_C_HAIR, outline=0.45,
    )

    # 2. Bilateral Haunches, Grounded Feet, Smooth Curved Arms/Paws, Layered Ears
    for s, side in [(1, 'L'), (-1, 'R')]:
        leg = 'Foot.' + side
        arm = 'Paw.' + side
        ear = 'Ear.' + side

        # Muscular haunch blended Body <-> Foot
        g.oval((s * .137, .084, .148), (.098, .118, .135), DARK,
               lambda p, _l=leg: normalize_weights({
                   'Body': 0.40 * smoothstep(0.12, 0.24, p[2]),
                   _l: 1.0 - 0.40 * smoothstep(0.12, 0.24, p[2]),
               }), n=22, steps=10, mat_idx=MAT_C_MATTE, outline=0.85)

        # Grounded hind foot planted flush at z = 0.000
        g.rings([
            (s * .145,  .005, 0.000, .063, .099),
            (s * .145, -.003, 0.018, .070, .120),
            (s * .143,  .006, 0.046, .066, .112),
            (s * .139,  .042, 0.068, .046, .060),
        ], [DARK, PINK, FUR, DARK], leg, n=22, cap_start=True, cap_end=True,
           mat_idx=MAT_C_MATTE, outline=0.85, quad_cap=True)
        for j in (-1, 0, 1):
            g.sweep_tube(
                [(s * .145 + j * .024, -.078, .031), (s * .146 + j * .027, -.108, .022)],
                [.008, .003], [PINK, PALE], leg, n=8, subdiv=1,
                mat_idx=MAT_C_LEATHER, outline=0.35, up_hint=(0, 0, 1),
            )

        # Smooth curved fore-arm & pink paw blended Body <-> Paw
        g.sweep_tube(
            [(s * .122, -.045, .348), (s * .136, -.088, .295), (s * .145, -.140, .236)],
            [.052, .038, .026], [FUR, FUR, DARK],
            lambda p, _a=arm: normalize_weights({
                'Body': 0.45 * smoothstep(0.30, 0.36, p[2]),
                _a: 1.0 - 0.45 * smoothstep(0.30, 0.36, p[2]),
            }), n=14, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.8,
        )
        g.oval((s * .143, -.144, .232), (.033, .046, .029), PINK, arm, n=14, steps=7,
               mat_idx=MAT_C_MATTE, outline=0.65)
        for j in (-1, 0, 1):
            g.sweep_tube(
                [(s * .143 + .013 * j, -.162, .235), (s * .144 + .013 * j, -.186, .225)],
                [.007, .003], [PINK, PALE], arm, n=8, subdiv=1,
                mat_idx=MAT_C_LEATHER, outline=0.3, up_hint=(0, 0, 1),
            )

        # Big expressive round mouse ears (Head <-> Ear blend at base!)
        def ear_w(p, _e=ear, _s=s):
            t = smoothstep(0.095, 0.145, abs(p[0]))
            return normalize_weights({'Head': 1.0 - t, _e: t})

        g.oval((s * .174, -.050, .608), (.088, .045, .102), DARK, ear_w, n=26, steps=12,
               tilt=(0, s * .28, 0), mat_idx=MAT_C_MATTE, outline=0.9)
        g.oval((s * .176, -.077, .613), (.068, .032, .080), PALE, ear_w, n=24, steps=10,
               tilt=(0, s * .28, 0), mat_idx=MAT_C_MATTE, outline=0.3)
        g.oval((s * .182, -.096, .616), (.053, .019, .064), PINK, ear_w, n=22, steps=10,
               tilt=(0, s * .28, 0), mat_idx=MAT_C_MATTE, outline=0.2)

    # 3. Sculpted Cute Round Head, Puffy Cheeks, Glossy Catchlight Eyes, Nose, Whiskers & Teeth
    g.oval((0, -.098, .464), (.182, .174, .150), FUR,
           lambda p: normalize_weights({'Head': 1.0 - 0.30 * smoothstep(0.41, 0.34, p[2]),
                                        'Body': 0.30 * smoothstep(0.41, 0.34, p[2])}),
           n=34, steps=16, mat_idx=MAT_C_MATTE, outline=0.95)

    for s in (-1, 1):
        # Soft cream cheek puffs
        g.oval((s * .057, -.215, .427), (.082, .079, .060), PALE, 'Head', n=24, steps=10,
               mat_idx=MAT_C_MATTE, outline=0.65)
        # Eye socket + glossy dark bead iris (MAT_C_GLASS!) + crisp twin catchlights
        g.oval((s * .098, -.207, .504), (.046, .044, .054), DARK, 'Head', n=22, steps=10,
               mat_idx=MAT_C_MATTE, outline=0.45)
        g.oval((s * .108, -.230, .507), (.035, .032, .045), SOOT, 'Head', n=22, steps=10,
               mat_idx=MAT_C_GLASS, outline=0.25)
        g.oval((s * .106, -.252, .514), (.019, .014, .023), '4c3f38', 'Head', n=14, steps=7,
               mat_idx=MAT_C_GLASS, outline=0.0)
        g.oval((s * .104, -.265, .532), (.012, .006, .012), 'fff7d6', 'Head', n=12, steps=6,
               mat_idx=MAT_C_GLASS, outline=0.0)
        g.oval((s * .119, -.256, .505), (.006, .006, .006), HILITE, 'Head', n=10, steps=5,
               mat_idx=MAT_C_GLASS, outline=0.0)
        # Rosy blush dot
        g.oval((s * .131, -.203, .457), (.027, .016, .012), PINK_HI, 'Head', n=14, steps=6,
               mat_idx=MAT_C_MATTE, outline=0.0)
        # Smooth tapered whiskers
        for i in range(3):
            p = [(s * .112, -.254, .449 + i * .010), (s * .178, -.252, .441 + i * .020),
                 (s * (.232 + i * .01), -.240, .425 + i * .032)]
            g.sweep_tube(p, [.0038, .0026, .0010], PALE, 'Head', n=8, subdiv=2,
                         mat_idx=MAT_C_HAIR, outline=0.25)
        # Beveled rodent front incisor teeth
        g.beveled_plate(
            [(s * .002, -.272, .412), (s * .017, -.270, .413),
             (s * .016, -.270, .395), (s * .004, -.272, .396)],
            (0, -1, 0), half_thick=0.005, bevel_inset=0.002, bevel_depth=0.002,
            rgb=HILITE, bone='Head', mat_idx=MAT_C_LEATHER, outline=0.3,
        )

    # Glossy pink-dark button nose
    g.oval((0, -.276, .457), (.027, .025, .020), DARK, 'Head', n=20, steps=9,
           mat_idx=MAT_C_LEATHER, outline=0.5)
    g.oval((0, -.286, .463), (.018, .015, .011), PINK_HI, 'Head', n=16, steps=7,
           mat_idx=MAT_C_GLASS, outline=0.15)

    # 4. Sculpted Layered Acorn Cap Helmet (MAT_C_LEATHER satin nut shell + sculpted scales + stem + leaf!)
    g.rings([
        (0, -.071, .554, .160, .148),
        (0, -.067, .576, .178, .152),
        (.007, -.058, .616, .155, .134),
        (.015, -.049, .648, .104, .084),
        (.023, -.041, .666, .034, .040),
    ], [ROOT, CAP, CAP, GOLD, CAP], 'Head', n=36, cap_start=True, cap_end=True,
       mat_idx=MAT_C_LEATHER, outline=0.9, quad_cap=True)

    # Smooth sculpted overlapping acorn cap scales (hair_lock instead of flat jagged ribbon!)
    for j in range(3):
        count = 17 - 3 * j
        for i in range(count):
            a = TAU * (i + .48 * (j % 2)) / count
            ca, sa = cos(a), sin(a)
            rx = .175 - .030 * j
            ry = .152 - .023 * j
            z = .565 + j * .032
            x = .005 * j + rx * ca
            y = -.068 + .006 * j + ry * sa
            out_v = Vector((ca, sa, 0.25)).normalized()
            g.hair_lock(
                [(x * .97, y + .007, z + .028),
                 (x + .006 * ca, y + .006 * sa, z + .010),
                 (x + .009 * ca, y + .009 * sa, z - .009)],
                widths=[.014, .028 - .003 * j, .006],
                thicknesses=[.006, .010, .004],
                outward_dirs=[out_v] * 3,
                colors=[GOLD if (i + j) % 5 == 0 else CAP, CAP, ROOT],
                bone='Head', subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.45,
            )

    # Acorn stem & lush forest leaf
    branch(g, [(.02, -.04, .647), (.039, -.031, .700), (.067, -.018, .725)],
           [.024, .016, .010], [ROOT, CAP], 'Head', sides=10, mat_idx=MAT_C_LEATHER, outline=0.75)
    leaf(g, (.041, -.03, .69), (.096, .040, .035), .036, LEAF, 'Head', tip_rgb=LEAF_HI)

    # 5. Continuous Smooth Curling Mouse Tail (Body <-> Tail <-> TailTip smooth multi-bone blend!)
    tail_pts = [
        (0, .178, .202), (.039, .285, .178), (.102, .384, .229),
        (.122, .460, .304), (.093, .510, .386), (.044, .513, .397), (.029, .490, .382),
    ]
    tail_r = [.026, .019, .015, .013, .011, .008, .0035]

    def tail_w(p):
        y = p[1]
        if y < 0.26:
            t = smoothstep(0.18, 0.26, y)
            return normalize_weights({'Body': 1.0 - t, 'Tail': t})
        elif y < 0.42:
            t = smoothstep(0.32, 0.42, y)
            return normalize_weights({'Tail': 1.0 - t, 'TailTip': t})
        return 'TailTip'

    g.sweep_tube(tail_pts, tail_r, [PINK, PINK, PINK_HI, PINK_HI, PINK], tail_w,
                 n=12, subdiv=3, mat_idx=MAT_C_MATTE, outline=0.75)

    obj = g.build('AcornMouseMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='AcornMouse')

    def move(s):
        return {
            'Body': (s * 8, 0, 0, 0, 0, .014 * abs(s)), 'Head': (-s * 5, 0, 0),
            'Foot.L': (s * 29, 0, 0), 'Foot.R': (-s * 29, 0, 0),
            'Paw.L': (-s * 36, 0, 0), 'Paw.R': (s * 36, 0, 0),
            'Tail': (-s * 15, 0, s * 7), 'TailTip': (s * 13, 0, s * 9),
            'Ear.L': (s * 5, 0, 0), 'Ear.R': (-s * 5, 0, 0),
        }

    action(rig, 'Idle', [(1, {}), (28, {'Body': (-3, 0, 0), 'Head': (-5, 0, 7), 'Ear.L': (-18, 0, -8),
                                        'TailTip': (15, 0, 8)}),
                         (40, {'Head': (3, 0, 9), 'Ear.L': (7, 0, 3)}), (70, {})])
    action(rig, 'Run', [(1, move(1)), (6, move(0)), (11, move(-1)), (16, move(0)), (21, move(1))])
    ready = {'Body': (-15, 0, 0, 0, 0, -.026), 'Head': (-14, 0, 0), 'Ear.L': (-25, 0, 0), 'Ear.R': (-25, 0, 0),
             'Paw.L': (-27, 0, 0), 'Paw.R': (-27, 0, 0), 'Tail': (28, 0, 0)}
    bite = {'Body': (41, 0, 0, 0, -.07, .071), 'Head': (-17, 0, 0), 'Paw.L': (-57, 0, 0), 'Paw.R': (-57, 0, 0),
            'Foot.L': (33, 0, 0), 'Foot.R': (33, 0, 0), 'Tail': (-36, 0, 0)}
    action(rig, 'Windup', [(1, {}), (12, ready), (20, ready)])
    action(rig, 'Attack', [(1, ready), (7, bite), (12, bite), (19, {'Body': (17, 0, 0), 'Head': (-7, 0, 0)})])
    action(rig, 'Recover', [(1, {'Body': (17, 0, 0), 'Head': (-7, 0, 0)}), (17, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-24, 0, 10), 'Head': (-11, 0, 0), 'Ear.L': (31, 0, 0)}), (14, {})])
    fallen = {'Root': (6, 81, -9, 0, 0, .12), 'Head': (7, 0, 23), 'Paw.L': (-27, 0, 0), 'TailTip': (7, 0, 24)}
    action(rig, 'Death', [(1, {}), (6, ready), (19, fallen), (31, fallen)])
    save('acorn_mouse', rig)


def wasp():
    bones = [
        ('Root', (0, 0, 0), (0, 0, .10), None),
        ('Thorax', (0, .02, .65), (0, -.10, .78), 'Root'),
        ('Mask', (0, -.105, .74), (0, -.277, .73), 'Thorax'),
        ('Abdomen', (0, .1, .68), (0, .37, .68), 'Thorax'),
        ('Sting', (0, .33, .69), (0, .58, .71), 'Abdomen'),
    ]
    for s, side in [(1, 'L'), (-1, 'R')]:
        bones.append(('Wing.' + side, (s * .08, -.01, .771), (s * .46, .11, .86), 'Thorax'))
        bones.append(('Legs.' + side, (s * .085, -.01, .64), (s * .15, .05, .45), 'Thorax'))

    rig = armature('PineNeedleWasp', bones)
    mat_specs = creature_mat_specs('PineWasp')
    g = Geometry()

    # 1. Sculpted Chitin Thorax & Golden Collar (MAT_C_LEATHER for glossy insect shell!)
    g.oval((0, -.005, .705), (.128, .155, .144), WASP, 'Thorax', n=28, steps=14,
           mat_idx=MAT_C_LEATHER, outline=0.95)
    g.oval((0, -.001, .784), (.116, .137, .076), BAND, 'Thorax', n=26, steps=11,
           mat_idx=MAT_C_LEATHER, outline=0.75)

    # 2. Smooth Segmented Striped Abdomen (Thorax <-> Abdomen <-> Sting smooth multi-bone blend!)
    sections = [
        (.075, .696, .068, .058), (.115, .686, .088, .084), (.150, .677, .110, .108),
        (.192, .670, .138, .126), (.248, .667, .149, .134), (.307, .672, .138, .126),
        (.356, .678, .122, .117), (.400, .686, .104, .095), (.455, .693, .066, .060),
        (.488, .700, .032, .036),
    ]
    ab_colors = [WASP, WASP_DARK, BAND, BAND, WASP, WASP, BAND, BAND, WASP, WASP_DARK]

    def ab_w(p):
        y = p[1]
        if y < 0.13:
            t = smoothstep(0.07, 0.13, y)
            return normalize_weights({'Thorax': 1.0 - t, 'Abdomen': t})
        if y > 0.41:
            t = smoothstep(0.41, 0.49, y)
            return normalize_weights({'Abdomen': 1.0 - t, 'Sting': t})
        return 'Abdomen'

    g.loft(
        [[(cos(TAU * i / 32) * x, y, z + sin(TAU * i / 32) * h) for i in range(32)]
         for y, z, x, h in sections],
        ab_colors, ab_w, smooth=True, cap_start=True, cap_end=True,
        mat_idx=MAT_C_LEATHER, outline=0.95, quad_cap=True,
    )

    # 3. Polished Metallic Golden-Ivory Stinger (MAT_C_METAL!)
    g.sweep_tube(
        [(0, .460, .697), (0, .522, .702), (0, .642, .714)],
        [.037, .028, .002], [BAND, HONEY, 'eef7d8'], 'Sting',
        n=14, subdiv=3, mat_idx=MAT_C_METAL, outline=0.85,
    )

    # 4. Sculpted Wasp Head Mask (Thorax <-> Mask blend at neck)
    g.oval((0, -.159, .736), (.150, .120, .112), BAND,
           lambda p: normalize_weights({'Thorax': 0.35 * smoothstep(-0.14, -0.08, p[1]),
                                        'Mask': 1.0 - 0.35 * smoothstep(-0.14, -0.08, p[1])}),
           n=30, steps=14, mat_idx=MAT_C_LEATHER, outline=0.9)
    g.oval((0, -.213, .702), (.092, .082, .064), WASP, 'Mask', n=24, steps=10,
           mat_idx=MAT_C_LEATHER, outline=0.75)

    # 5. Bilateral Compound Emerald Eyes (MAT_C_GLASS!), Antennae, Mandibles, Curved Legs, Curved Cel Wings, Pine Needles
    for s, side in [(1, 'L'), (-1, 'R')]:
        wing = 'Wing.' + side
        legs = 'Legs.' + side

        # Glossy Compound Emerald Eye with crisp specular catchlights (MAT_C_GLASS!)
        g.oval((s * .089, -.218, .755), (.070, .062, .078), WASP_DARK, 'Mask', n=24, steps=11,
               mat_idx=MAT_C_LEATHER, outline=0.55)
        g.oval((s * .100, -.236, .759), (.060, .050, .065), EMERALD, 'Mask', n=22, steps=10,
               mat_idx=MAT_C_GLASS, outline=0.25)
        for j, (dx, dy, dz) in enumerate([(.0, -.047, .012), (.021, -.036, .030), (.032, -.027, -.009),
                                          (.018, -.040, -.023), (-.013, -.040, .029)]):
            g.oval((s * (.10 + dx), -.236 + dy, .756 + dz), (.009, .005, .009),
                   'addcb2' if j % 2 else HILITE, 'Mask', n=10, steps=5,
                   mat_idx=MAT_C_GLASS, outline=0.0)

        # Sharp sculpted golden brow ridge
        g.sweep_tube([(s * .026, -.242, .813), (s * .084, -.236, .824), (s * .142, -.198, .815)],
                     [.010, .016, .005], [HONEY, BAND, HONEY], 'Mask',
                     n=10, subdiv=2, mat_idx=MAT_C_METAL, outline=0.45)

        # Curved antennae with golden bulb tips
        branch(g, [(s * .042, -.198, .823), (s * .070, -.222, .891), (s * .113, -.272, .921)],
               [.010, .009, .0045], [WASP, BAND], 'Mask', sides=10, mat_idx=MAT_C_LEATHER, outline=0.6)
        g.oval((s * .114, -.273, .923), (.014, .015, .015), HONEY, 'Mask', n=12, steps=6,
               mat_idx=MAT_C_METAL, outline=0.45)

        # Sharp curved wasp mandibles
        branch(g, [(s * .051, -.244, .699), (s * .063, -.290, .676), (s * .042, -.318, .686)],
               [.022, .013, .003], [SOOT, HONEY], 'Mask', sides=10, mat_idx=MAT_C_METAL, outline=0.65)

        # 3 Articulated curved wasp legs per side (Thorax <-> Legs blend at hip!)
        for j in range(3):
            yy = -.072 + j * .076
            zz = .638
            branch(g, [
                (s * .082, yy, zz),
                (s * (.123 + j * .008), yy + .041, zz - .059),
                (s * (.144 + j * .014), yy - .010, zz - .115),
                (s * (.162 + j * .019), yy - .033, zz - .133),
            ], [.013, .0095, .0065, .0025], [WASP, BAND, SOOT],
               lambda p, _lg=legs: normalize_weights({
                   'Thorax': 0.45 * smoothstep(0.58, 0.64, p[2]),
                   _lg: 1.0 - 0.45 * smoothstep(0.58, 0.64, p[2]),
               }), sides=10, mat_idx=MAT_C_LEATHER, outline=0.65)

        # Sleek Curved Aerofoil Cel Wings (cloth_sheet + smooth raised veins, MAT_C_GLASS!)
        for rear in (False, True):
            base = Vector((s * .087, .053 if rear else -.039, .785))
            end = Vector((s * (.479 if rear else .582), .294 if rear else .089, .863 if rear else .943))
            v = end - base
            spread = Vector((s * .02, .93, .24)).normalized()
            up_w = v.normalized().cross(spread).normalized() * (1 if s > 0 else -1)
            if up_w.z < 0:
                up_w = -up_w

            # Build curved cambered wing grid (7 spanwise x 5 chordwise) with strictly non-zero tip/root widths
            # (prevents degenerate zero-area edge faces from flipping normals during recalc_face_normals!)
            w_grid = []
            for ir in range(7):
                t = ir / 6.0
                env = sin(pi * (0.08 + 0.84 * t))
                lead = 0.012 + 0.082 * (env ** 0.78)
                trail = 0.010 + 0.062 * (env ** 0.90)
                camber = 0.014 * env
                row = []
                for ic in range(5):
                    u = ic / 4.0  # 0=leading edge, 1=trailing edge
                    chord_off = -lead * (1.0 - u) + trail * u
                    arch = camber * sin(pi * u)
                    row.append(base + v * t + spread * chord_off + up_w * arch)
                w_grid.append(row)

            w_col = WING_REAR if rear else WING
            w_ordered = [list(reversed(r)) for r in w_grid] if s < 0 else w_grid
            g.cloth_sheet(
                w_ordered, 0.012,
                lambda r, c, rv, cu, _wc=w_col: VEIN if (c == 0 or c == 4 or r == 6) else lerp_hex(HILITE, _wc, 0.55 + 0.35 * rv),
                lerp_hex(w_col, VEIN, 0.25), wing, mat_idx=MAT_C_GLASS, outline=0.25,
            )
            # Smooth raised primary & branching wing veins
            center = base + v * .57
            g.sweep_tube(
                [base + up_w * .007, center + up_w * .014, end + up_w * .005],
                [.012, .007, .0015], [WASP, VEIN, VEIN], wing,
                n=8, subdiv=2, mat_idx=MAT_C_LEATHER, outline=0.45,
            )
            for t_v in (.38, .62, .78):
                a_v = base + v * t_v + up_w * .012
                g.sweep_tube([a_v, a_v + v * .12 - spread * .048], [.0045, .0018],
                             VEIN, wing, n=6, subdiv=1, mat_idx=MAT_C_LEATHER, outline=0.25)

        # Sculpted Pine Needle Sprigs along Abdomen (MAT_C_HAIR!)
        for j in range(3):
            b_pt = (s * (.061 + .012 * j), .11 + .07 * j, .756 + .011 * j)
            leaf(g, b_pt, (s * (.046 + .005 * j), .175, .085), .019,
                 '6e935b' if j % 2 else LEAF, 'Abdomen', tip_rgb=LEAF_HI)

    obj = g.build('PineWaspMesh', rig, placeholder_mats(mat_specs), uv_mode='atlas')
    finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='PineWasp')

    def flap(angle, pitch=0, offset=0):
        return {'Wing.L': (0, -angle, 0), 'Wing.R': (0, angle, 0), 'Thorax': (pitch, 0, 0, 0, 0, offset),
                'Legs.L': (-pitch, 0, 0), 'Legs.R': (-pitch, 0, 0), 'Abdomen': (-pitch * .5, 0, 0)}

    action(rig, 'Idle', [(1, flap(24)), (5, flap(-20, 2, .012)), (9, flap(24, 3, .019)),
                         (13, flap(-20, 1, .012)), (17, flap(24))])
    action(rig, 'Run', [(1, flap(35, 16)), (4, flap(-31, 18, .009)), (7, flap(35, 16)),
                        (10, flap(-31, 15, .011)), (13, flap(35, 16))])
    wind = {**flap(30, -23, .092), 'Sting': (17, 0, 0), 'Mask': (14, 0, 0)}
    shoot = {**flap(-26, 30, -.02), 'Mask': (-19, 0, 0), 'Abdomen': (-29, 0, 0), 'Sting': (-37, 0, 0)}
    action(rig, 'Windup', [(1, flap(0)), (9, wind), (14, {**wind, 'Wing.L': (0, 19, 0), 'Wing.R': (0, -19, 0)}), (22, wind)])
    action(rig, 'Attack', [(1, wind), (5, shoot), (11, shoot), (19, flap(12, 7))])
    action(rig, 'Recover', [(1, flap(12, 7)), (6, flap(-15, 4)), (12, flap(13)), (19, flap(0))])
    action(rig, 'Hit', [(1, flap(0)), (3, {**flap(0, -12, .05), 'Thorax': (-12, 27, 6)}), (13, flap(0))])
    fallen = {'Root': (56, 61, -8, 0, 0, -.18), 'Wing.L': (12, 49, 0), 'Wing.R': (18, -44, 0), 'Abdomen': (-42, 0, 0)}
    action(rig, 'Death', [(1, flap(0)), (8, flap(-46, -20)), (22, fallen), (36, fallen)])
    save('pine_wasp', rig)


if __name__ == '__main__':
    reset()
    mouse()
    reset()
    wasp()
