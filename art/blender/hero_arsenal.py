"""Salvaged headlamp, leaf spring, spike, mace and shield builds for the repairer's rig."""
from math import cos, sin, pi, degrees, tau as TAU
from mathutils import Euler, Matrix, Quaternion, Vector
from model_tools import Geometry, action, lerp_hex

# Material slot indices matching hero.py's weapon_mats (7 slots)
MAT_FABRIC = 3
MAT_LEATHER = 4
MAT_METAL = 5
MAT_GLASS = 6


def equipment(rig, material, grip, along, width, normal):
    iron = '506070'
    iron_dark = '394554'
    chrome = 'e2e7d8'
    steel_hi = 'eef2e8'
    brass = 'efb75c'
    brass_sh = 'b88336'
    hide = '805236'
    hide_dark = '5a3622'
    wood = '724c34'
    teal = '2d9689'
    teal_sh = '1f6c64'
    aqua = '6bd2c2'
    core_lo = '3298ad'
    core_hi = 'a6ffe4'

    multi = isinstance(material, (list, tuple)) and len(material) >= 7
    def m_slot(idx):
        return idx if multi else 0

    bone = 'WeaponGrip'

    def at(length, w=0.0, n=0.0):
        return grip + length * along + w * width + n * normal

    def shaft(g, a, b, r1, r2, color, m_idx=MAT_METAL, n=14, ol=0.75):
        g.sweep_tube(
            [at(a), at(0.5 * (a + b)), at(b)], [r1, 0.5 * (r1 + r2), r2],
            color, bone, n=n, subdiv=1, mat_idx=m_slot(m_idx), outline=ol, up_hint=normal,
        )

    def bind(g, start, end, r_base=0.045):
        # Smooth leather grip core + raised spiral strap rings + brass end ferrules
        shaft(g, start, end, r_base, r_base, hide, m_idx=MAT_LEATHER, n=14, ol=0.65)
        shaft(g, start - 0.015, start + 0.012, r_base + 0.008, r_base + 0.007, brass, m_idx=MAT_METAL, n=14, ol=0.55)
        shaft(g, end - 0.012, end + 0.015, r_base + 0.007, r_base + 0.009, brass, m_idx=MAT_METAL, n=14, ol=0.55)
        for i in range(5):
            p = start + (i + 0.5) * (end - start) / 5.0
            shaft(g, p - 0.010, p + 0.010, r_base + 0.0045, r_base + 0.0045,
                  brass_sh if i % 2 == 0 else hide_dark, m_idx=MAT_LEATHER, n=12, ol=0.35)

    def store(g, name):
        obj = g.build('Loadout' + name, rig, material, uv_mode='box')
        obj.hide_render = True
        obj.hide_set(True)

    # ---- 1. LoadoutMace: Forged Flanged Salvage Nut-Mace ----
    g = Geometry()
    # Pommel cap & forged iron shaft
    shaft(g, -0.22, -0.15, 0.022, 0.056, brass, m_idx=MAT_METAL, n=14, ol=0.7)
    shaft(g, -0.16, 0.72, 0.038, 0.042, [iron_dark, iron, iron], m_idx=MAT_METAL, n=14, ol=0.75)
    bind(g, -0.13, 0.17, r_base=0.047)
    # Stepped brass neck collar
    shaft(g, 0.50, 0.58, 0.056, 0.118, [brass_sh, brass], m_idx=MAT_METAL, n=16, ol=0.8)
    # Sculpted hexagonal-feel forged mace core + beveled crown spike
    mace_secs = [
        (0.56, 0.115, iron_dark),
        (0.62, 0.148, iron),
        (0.79, 0.188, iron),
        (0.84, 0.182, chrome),
        (0.92, 0.105, chrome),
        (0.98, 0.048, steel_hi),
        (1.06, 0.006, steel_hi),
    ]
    g.loft(
        [[at(l) + (width * cos(TAU * i / 12) + normal * sin(TAU * i / 12)) * r for i in range(12)]
         for l, r, _ in mace_secs],
        [c for _, _, c in mace_secs], bone, smooth=False, cap_start=True, cap_end=True,
        mat_idx=m_slot(MAT_METAL), outline=0.9, quad_cap=True,
    )
    # 6 beveled forged flanges around mace head + brass studs
    for i in range(6):
        ang = i * pi / 3.0
        radial = width * cos(ang) + normal * sin(ang)
        tang = along.cross(radial).normalized()
        pts = [
            at(0.55) + radial * 0.095,
            at(0.66) + radial * 0.245,
            at(0.83) + radial * 0.242,
            at(0.94) + radial * 0.098,
        ]
        face_col = brass if i % 2 == 0 else chrome
        edge_col = steel_hi if i % 2 else brass_sh
        g.beveled_plate(
            pts, tang, half_thick=0.024, bevel_inset=0.015, bevel_depth=0.011,
            rgb=face_col, edge_rgb=edge_col, bone=bone,
            mat_idx=m_slot(MAT_METAL), outline=0.85,
        )
        # Rivet accent on flange belly
        g.oval(at(0.74) + radial * 0.185, (0.015, 0.015, 0.015),
               steel_hi if i % 2 == 0 else brass, bone, n=8, steps=4,
               mat_idx=m_slot(MAT_METAL), outline=0.25)
    store(g, 'Mace')

    # ---- 2. LoadoutSpear: Salvaged Wrench-Hook Halberd Spear ----
    g = Geometry()
    # Iron butt-spike + smooth ash-wood shaft + grip wrap
    shaft(g, -0.58, -0.49, 0.006, 0.048, [chrome, iron], m_idx=MAT_METAL, n=12, ol=0.7)
    shaft(g, -0.50, 1.05, 0.036, 0.038, [hide_dark, wood, wood], m_idx=MAT_LEATHER, n=14, ol=0.75)
    bind(g, -0.11, 0.17, r_base=0.044)
    # Stepped brass spearhead socket + decorative ring
    shaft(g, 0.94, 1.02, 0.048, 0.062, [brass_sh, brass], m_idx=MAT_METAL, n=14, ol=0.75)
    shaft(g, 1.02, 1.11, 0.062, 0.052, [brass, chrome], m_idx=MAT_METAL, n=14, ol=0.75)
    # Forged diamond-section beveled leaf spearhead
    blade_levels = [
        (1.04, 0.042, 0.032, iron_dark),
        (1.12, 0.085, 0.046, iron),
        (1.22, 0.138, 0.054, chrome),
        (1.36, 0.088, 0.034, chrome),
        (1.54, 0.004, 0.004, steel_hi),
    ]
    g.loft(
        [[at(l, -w, 0), at(l, 0, n_r), at(l, w, 0), at(l, 0, -n_r)]
         for l, w, n_r, _ in blade_levels],
        [c for _, _, _, c in blade_levels], bone, smooth=False, cap_start=True, cap_end=True,
        mat_idx=m_slot(MAT_METAL), outline=0.9, quad_cap=True,
    )
    # Curved forged brass side-hook barb
    hook_pts = [at(0.99, -0.025), at(1.01, -0.105), at(0.94, -0.162), at(0.84, -0.178)]
    g.hair_lock(
        hook_pts, widths=[0.042, 0.038, 0.028, 0.003], thicknesses=[0.022, 0.020, 0.015, 0.002],
        outward_dirs=[normal] * 4, colors=[brass_sh, brass, brass, steel_hi],
        bone=bone, subdiv=3, mat_idx=m_slot(MAT_METAL), outline=0.75,
    )
    # Small teal workshop pennant cloth below brass collar
    pen_grid = []
    for ir in range(5):
        v = ir / 4.0
        row = []
        for ic in range(4):
            u = (ic / 3.0) - 0.5
            p = at(0.92 - v * 0.22, 0.035 + v * 0.095 + u * 0.045 * (1.0 - 0.65 * v),
                   0.018 * sin(v * pi) + u * 0.012)
            row.append(p)
        pen_grid.append(row)
    g.cloth_sheet(
        pen_grid, 0.010, lambda r, c, rv, cu: aqua if rv > 0.65 else teal,
        teal_sh, bone, mat_idx=m_slot(MAT_FABRIC), outline=0.6,
    )
    store(g, 'Spear')

    # ---- 3. LoadoutStaff: Headlamp / Lantern Arc Staff ----
    g = Geometry()
    shaft(g, -0.49, -0.40, 0.024, 0.058, [brass_sh, brass], m_idx=MAT_METAL, n=14, ol=0.7)
    shaft(g, -0.43, 0.85, 0.040, 0.042, [hide_dark, wood, wood], m_idx=MAT_LEATHER, n=14, ol=0.75)
    bind(g, -0.10, 0.20, r_base=0.046)
    # Stepped forged iron lantern base cup
    cup_levels = [
        (0.75, 0.058, iron_dark),
        (0.81, 0.088, iron),
        (0.88, 0.125, iron),
        (0.91, 0.112, brass),
    ]
    g.loft(
        [[at(l) + (width * cos(TAU * i / 14) + normal * sin(TAU * i / 14)) * r for i in range(14)]
         for l, r, _ in cup_levels],
        [c for _, _, c in cup_levels], bone, smooth=True, cap_start=True, cap_end=True,
        mat_idx=m_slot(MAT_METAL), outline=0.8, quad_cap=True,
    )
    # 3 graceful curved brass lantern cage prongs
    for i in range(3):
        ang = i * TAU / 3.0
        radial = width * cos(ang) + normal * sin(ang)
        prong_pts = [
            at(0.83) + radial * 0.075,
            at(0.96) + radial * 0.178,
            at(1.11) + radial * 0.155,
            at(1.20) + radial * 0.055,
        ]
        g.sweep_tube(
            prong_pts, [0.036, 0.030, 0.024, 0.015], [brass_sh, brass, brass, steel_hi],
            bone, n=10, subdiv=3, mat_idx=m_slot(MAT_METAL), outline=0.75, up_hint=along,
        )
        g.oval(at(1.20) + radial * 0.055, (0.022, 0.022, 0.022), steel_hi, bone, n=10, steps=5,
               mat_idx=m_slot(MAT_METAL), outline=0.4)
    # Brass equator ring around crystal lantern
    ring_pts = [at(1.04) + (width * cos(TAU * i / 18) + normal * sin(TAU * i / 18)) * 0.158
                for i in range(19)]
    g.sweep_tube(ring_pts, 0.014, brass, bone, n=8, subdiv=1, cap_start=True, cap_end=True,
                 mat_idx=m_slot(MAT_METAL), outline=0.45, up_hint=along)
    # Luminous faceted crystal-bulb core (MAT_GLASS -> crisp specular/rim!)
    crystal_levels = [
        (0.89, 0.008, core_lo),
        (0.95, 0.078, core_lo),
        (1.04, 0.118, aqua),
        (1.12, 0.075, core_hi),
        (1.19, 0.006, core_hi),
    ]
    g.loft(
        [[at(l) + (width * cos(TAU * i / 12) + normal * sin(TAU * i / 12)) * r for i in range(12)]
         for l, r, _ in crystal_levels],
        [c for _, _, c in crystal_levels], bone, smooth=False, cap_start=True, cap_end=True,
        mat_idx=m_slot(MAT_GLASS), outline=0.45, quad_cap=True,
    )
    store(g, 'Staff')

    # ---- 4. LoadoutBow: Salvaged Laminated Leaf-Spring Recurve Bow ----
    g = Geometry()
    nock = grip + Vector((0.0, 0.21, 0.0))
    # Sculpted leather grip riser + brass collars
    g.sweep_tube(
        [grip + Vector((0, 0, -0.105)), grip, grip + Vector((0, 0, 0.105))],
        [0.048, 0.044, 0.048], [hide_dark, hide, hide_dark], bone,
        n=14, subdiv=2, mat_idx=m_slot(MAT_LEATHER), outline=0.75, up_hint=(1, 0, 0),
    )
    for sign in (-1, 1):
        g.sweep_tube(
            [grip + Vector((0, 0, sign * 0.095)), grip + Vector((0, 0, sign * 0.125))],
            [0.052, 0.050], brass, bone, n=14, subdiv=1,
            mat_idx=m_slot(MAT_METAL), outline=0.55, up_hint=(1, 0, 0),
        )
        points = [grip + Vector((sign * x, y, sign * z)) for x, y, z in [
            (0.0, 0.0, 0.06), (0.025, -0.045, 0.17), (0.065, 0.010, 0.37),
            (0.110, 0.200, 0.63), (0.115, 0.210, 0.70),
        ]]
        # Smooth recurve leaf-spring limb (using hair_lock for sleek laminated curved profile!)
        g.hair_lock(
            points,
            widths=[0.042, 0.078, 0.064, 0.040, 0.020],
            thicknesses=[0.030, 0.034, 0.028, 0.022, 0.015],
            outward_dirs=[(0, -1, 0)] * 5,
            colors=[hide, brass, teal, iron, brass],
            bone=bone, subdiv=4, mat_idx=m_slot(MAT_METAL), outline=0.85, tip_taper=False,
        )
        # Brass tip nock cap
        end = points[-1]
        g.oval(end, (0.024, 0.022, 0.028), brass, bone, n=10, steps=5,
               mat_idx=m_slot(MAT_METAL), outline=0.5)
        # Clean taut bowstring strictly bound to [WeaponGrip, BowNock]
        across = Vector((0.0085, 0.0, 0.0))
        depth = Vector((0.0, 0.0085, 0.0))
        ring_a = [end + across * cos(TAU * i / 8) + depth * sin(TAU * i / 8) for i in range(8)]
        ring_b = [nock + across * cos(TAU * i / 8) + depth * sin(TAU * i / 8) for i in range(8)]
        g.loft([ring_a, ring_b], chrome, [bone, 'BowNock'], smooth=True,
               cap_start=True, cap_end=True, mat_idx=m_slot(MAT_FABRIC), outline=0.35, quad_cap=True)
    # Brass nocking bead bound strictly to BowNock
    g.oval(nock, (0.016, 0.016, 0.022), brass, 'BowNock', n=10, steps=5,
           mat_idx=m_slot(MAT_METAL), outline=0.3)
    store(g, 'Bow')

    # ---- 5. LoadoutShield: Curved Salvaged Heater Shield ----
    g = Geometry()
    center = Vector((0.39, -0.07, 0.86))
    shield_bone = 'Hand.L'

    def spt(w, h, extra_d=0.0):
        # Gentle ergonomic shield curvature curving back toward arm along Y and Z
        curve_d = -0.048 * (w / 0.24) ** 2 - 0.018 * (h / 0.32) ** 2 + extra_d
        return center + Vector((curve_d, w, h))

    # Curved 3D domed heater shield body (cloth_sheet -> smooth organic shell, zero flat cardboard!)
    sh_grid = []
    rows_s, cols_s = 11, 11
    for ir in range(rows_s):
        v = ir / (rows_s - 1)  # 0=top(+0.29), 1=bottom(-0.32)
        h = 0.285 * (1.0 - v) - 0.315 * v
        # Heater shield half-width envelope
        if v < 0.20:
            hw = 0.145 + (0.230 - 0.145) * (v / 0.20)
        elif v < 0.62:
            hw = 0.230 - (0.230 - 0.198) * ((v - 0.20) / 0.42)
        else:
            t_b = (v - 0.62) / 0.38
            hw = max(0.010, 0.198 * (1.0 - t_b ** 1.15))
        row = []
        for ic in range(cols_s):
            u = (ic / (cols_s - 1)) * 2.0 - 1.0
            row.append(spt(u * hw, h, extra_d=0.012))
        sh_grid.append(row)

    def shield_face_col(r, c, rv, cu):
        # Border trim brass tint near edge, vibrant teal center with light aqua chevron highlight
        u = abs(cu * 2.0 - 1.0)
        if u > 0.82 or rv < 0.10 or rv > 0.88:
            return brass_sh
        if abs(u - (0.48 * (1.0 - rv))) < 0.12 and 0.18 < rv < 0.72:
            return aqua
        return lerp_hex(teal, teal_sh, rv * 0.55)

    g.cloth_sheet(
        sh_grid, 0.026, shield_face_col, iron_dark, shield_bone,
        mat_idx=m_slot(MAT_FABRIC), outline=0.85,
    )

    # Raised beveled brass outer rim frame tracing exact curved heater contour
    rim_2d = [(-0.23, 0.17), (-0.15, 0.29), (0.15, 0.29), (0.23, 0.17),
              (0.20, -0.08), (0.0, -0.32), (-0.20, -0.08)]
    rim_3d = [spt(w, h, extra_d=0.018) for w, h in rim_2d]
    # Subdivide closed perimeter smoothly so rim hugs curved heater edges
    rim_loop = []
    for i in range(len(rim_3d)):
        a = rim_3d[i]
        b = rim_3d[(i + 1) % len(rim_3d)]
        rim_loop.append(a)
        rim_loop.append(a.lerp(b, 0.5))
    rim_loop.append(rim_loop[0])
    g.sweep_tube(
        rim_loop, 0.021, brass, shield_bone, n=10, subdiv=1,
        cap_start=True, cap_end=True, mat_idx=m_slot(MAT_METAL), outline=0.9, up_hint=(1, 0, 0),
    )

    # Stepped forged iron & domed brass central shield boss
    boss_c = spt(0.0, 0.015, extra_d=0.024)
    g.oval(boss_c, (0.032, 0.106, 0.106), iron, shield_bone, n=16, steps=6,
           mat_idx=m_slot(MAT_METAL), outline=0.7)
    g.oval(boss_c + Vector((0.022, 0, 0)), (0.048, 0.082, 0.082), brass, shield_bone, n=16, steps=7,
           mat_idx=m_slot(MAT_METAL), outline=0.75)
    g.oval(boss_c + Vector((0.056, 0, 0)), (0.016, 0.026, 0.026), steel_hi, shield_bone, n=12, steps=5,
           mat_idx=m_slot(MAT_METAL), outline=0.35)

    # 7 polished steel rivets around curved rim + inner leather forearm strap
    for w, h in rim_2d:
        g.oval(spt(w * 0.90, h * 0.90, extra_d=0.030), (0.014, 0.017, 0.017),
               steel_hi, shield_bone, n=10, steps=5, mat_idx=m_slot(MAT_METAL), outline=0.3)
    g.sweep_tube(
        [spt(-0.10, -0.02, -0.012), spt(0.0, -0.02, -0.052), spt(0.10, -0.02, -0.012)],
        [0.016, 0.018, 0.016], hide, shield_bone, n=10, subdiv=2,
        mat_idx=m_slot(MAT_LEATHER), outline=0.45, up_hint=(0, 0, 1),
    )
    store(g, 'Shield')


def aimed_pose(rig, trunk, grips):
    """Bake wrist and hand orientations for both hands into the same FK clips as the hero."""
    pose = dict(trunk)

    def relative(bone):
        head = rig.data.bones[bone].head_local
        angles = tuple(v * pi / 180 for v in pose.get(bone, (0, 0, 0))[:3])
        pos = Vector(pose.get(bone, ())[3:] or (0, 0, 0))
        return Matrix.Translation(head + pos) @ Euler(angles).to_matrix().to_4x4() @ Matrix.Translation(-head)

    torso = Matrix.Identity(4)
    for bone in ['Root', 'Pelvis', 'Spine', 'Chest']:
        torso = torso @ relative(bone)
    for side, (palm, orient) in grips.items():
        names = [key + '.' + side for key in ('UpperArm', 'Forearm', 'Hand')]
        arm, fore, hand = [rig.data.bones[key].head_local for key in names]
        parent = torso @ relative('Collar.' + side)
        shoulder = parent @ arm
        rest_palm = Vector((.338 if side == 'L' else -.338, -.049, .765))
        wrist = Vector(palm) - orient @ (rest_palm - hand)
        aim = (wrist - shoulder).normalized()
        a, b = (fore - arm).length, (hand - fore).length
        dist = max(abs(a - b) + .0001, min((wrist - shoulder).length, a + b - .0001))
        elbow_out = Vector((.8 if side == 'L' else -.8, .5, -1.0))
        pole = (elbow_out - aim * elbow_out.dot(aim)).normalized()
        length = (a * a + dist * dist - b * b) / (2 * dist)
        elbow = shoulder + aim * length + pole * max(0, a * a - length * length) ** .5
        q0 = (fore - arm).rotation_difference(elbow - shoulder)
        q1 = (q0 @ (hand - fore)).rotation_difference(shoulder + aim * dist - elbow) @ q0
        for name, rotation in zip(names, [parent.to_quaternion().inverted() @ q0, q0.inverted() @ q1, q1.inverted() @ orient]):
            pose[name] = tuple(degrees(v) for v in rotation.to_euler())
    return pose


def moves(rig, idle, shaft_axis):
    straight = Quaternion()
    up = Vector((0, 0, 1))
    forward = Vector((0, -1, 0))

    def hands(body, right, angle, left, left_angle=straight):
        return aimed_pose(rig, body, {'R': (right, angle), 'L': (left, left_angle)})

    draw = hands({'Chest': (2, 0, -12)}, (-.17, -.43, 1.14), straight, (-.17, -.02, 1.14))
    draw['BowNock'] = (0, 0, 0, 0, .2, 0)
    loose = hands({'Chest': (-5, 0, -9)}, (-.17, -.44, 1.14), straight, (-.13, .02, 1.16))
    loose['BowNock'] = (0, 0, 0, 0, -.018, 0)
    action(rig, 'BowDraw', [(1, idle), (9, draw), (12, draw), (14, loose), (19, loose), (27, idle)])
    aim = shaft_axis.rotation_difference(forward)
    retract = hands({'Chest': (-6, 0, -17)}, (-.22, -.05, .99), aim, (-.11, -.24, 1.01))
    thrust = hands({'Chest': (10, 0, 12)}, (-.13, -.36, 1.03), aim, (-.12, -.48, 1.03))
    action(rig, 'SpearThrust', [(1, idle), (9, retract), (12, thrust), (15, thrust), (22, retract), (31, idle)])
    vertical = shaft_axis.rotation_difference(up)
    gather = hands({'Chest': (-8, 0, -8)}, (-.18, -.20, 1.14), vertical, (-.18, -.20, .99))
    release = hands({'Chest': (7, 0, 12)}, (-.12, -.34, 1.03), aim, (-.12, -.46, 1.03))
    action(rig, 'StaffCast', [(1, idle), (10, gather), (14, gather), (18, release), (25, release), (36, idle)])
    raised = {'Chest': (-16, 0, -19), 'UpperArm.R': (-147, 4, -12), 'Forearm.R': (-59, 0, 8),
              'UpperArm.L': (-39, 0, 18), 'Forearm.L': (-60, 0, 0), 'Thigh.L': (-15, 0, 0)}
    crush = {'Chest': (34, 0, 22), 'UpperArm.R': (-28, 3, 18), 'Forearm.R': (-9, 0, 0),
             'UpperArm.L': (11, 0, -23), 'Pelvis': (0, 0, 11, 0, -.018, -.048), 'Thigh.L': (-34, 0, 0), 'Shin.L': (44, 0, 0)}
    action(rig, 'MaceCrush', [(1, idle), (13, raised), (18, raised), (22, crush), (28, crush), (43, idle)])
    gather_shards = {'Chest': (-8, 0, -38), 'UpperArm.R': (-53, 7, -33), 'Forearm.R': (-85, 0, -5),
                     'UpperArm.L': (-49, 0, 31), 'Forearm.L': (-57, 0, 0)}
    fan = {'Chest': (12, 0, 33), 'UpperArm.R': (-86, -20, 37), 'Forearm.R': (-9, 0, 8),
           'UpperArm.L': (-66, 8, -32), 'Forearm.L': (-17, 0, -12), 'Scarf': (-33, 0, -22)}
    action(rig, 'Volley', [(1, idle), (10, gather_shards), (13, fan), (18, fan), (31, idle)])
    coil = {'Chest': (23, 0, 0), 'Pelvis': (0, 0, 0, 0, 0, -.07), 'UpperArm.R': (-38, 19, -28),
            'UpperArm.L': (-38, -19, 28), 'Forearm.R': (-81, 0, 0), 'Forearm.L': (-81, 0, 0),
            'Thigh.L': (-25, 0, 0), 'Thigh.R': (-25, 0, 0), 'Shin.L': (34, 0, 0), 'Shin.R': (34, 0, 0)}
    burst = {'Chest': (-14, 0, 0), 'UpperArm.L': (-67, -29, -63), 'UpperArm.R': (-67, 29, 63),
             'Forearm.L': (-14, 0, 0), 'Forearm.R': (-14, 0, 0), 'Scarf': (-39, 0, -16)}
    action(rig, 'Nova', [(1, idle), (15, coil), (19, coil), (22, burst), (31, burst), (47, idle)])
    start = {**coil, 'Chest': (34, -5, -12), 'Thigh.R': (-43, 0, 0), 'Shin.R': (55, 0, 0)}
    drive = {**thrust, 'Chest': (19, 0, 10), 'Thigh.L': (-34, 0, 0), 'Shin.L': (40, 0, 0),
             'Thigh.R': (37, 0, 0), 'Scarf': (-60, 0, 0), 'Apron': (-20, 0, 0)}
    action(rig, 'Rush', [(1, idle), (7, start), (11, drive), (18, drive), (23, crush), (35, idle)])
