"""Four anime-proportioned Wheel Village NPCs matching the protagonist benchmark (1K AO/ORM + Idle)."""
import sys
from pathlib import Path
from math import cos, sin, pi, radians, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector

from model_tools import (
    Geometry, reset, armature, action, stylized_material,
    lerp_hex, smoothstep, normalize_weights,
    apply_face_normal_smoothing, smart_unwrap_with_reserved_face,
    bake_ao_and_albedo_atlas, clear_paint_rgb_keep_alpha,
    HERE, MODEL_DIR,
)
from anime_face import (
    FACE_UV_BOX, FACE_PRESETS,
    build_anime_head, skull_offset_point, make_face_painter,
)

VILLAGE_BLEND_DIR = HERE / 'village'
VILLAGE_GLB_DIR = MODEL_DIR / 'village'
VILLAGE_BLEND_DIR.mkdir(parents=True, exist_ok=True)
VILLAGE_GLB_DIR.mkdir(parents=True, exist_ok=True)

MAT_FACE = 0
MAT_SKIN = 1
MAT_HAIR = 2
MAT_FABRIC = 3
MAT_LEATHER = 4
MAT_METAL = 5
MAT_GLASS = 6

INK = '222536'
BRASS = 'efb85d'
BRASS_SH = 'b58034'
LEATHER = '6d432c'
LEATHER_DARK = '492a1a'
BOOT = '5e3a28'
BOOT_SOLE = '332520'
WOOD = '7c5136'
PANTS_DARK = '3a4552'


def save_village(name, rig):
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.save_as_mainfile(filepath=str(VILLAGE_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(VILLAGE_GLB_DIR / (name + '.glb')),
        export_format='GLB',
        export_animations=True,
        export_animation_mode='ACTIONS',
        export_anim_single_armature=True,
        export_def_bones=True,
        export_all_vertex_colors=True,
        export_vertex_color='ACTIVE',
        export_frame_range=False,
        export_frame_step=1,
        export_cameras=False,
        export_lights=False,
    )


def npc_skeleton(scale_h=1.0):
    def s(z):
        return z * scale_h
    bones = [
        ('Root', (0, 0, 0), (0, 0, s(.14)), None),
        ('Pelvis', (0, .005, s(.82)), (0, .005, s(.96)), 'Root'),
        ('Spine', (0, .005, s(.96)), (0, .005, s(1.12)), 'Pelvis'),
        ('Chest', (0, .005, s(1.12)), (0, .005, s(1.26)), 'Spine'),
        ('Neck', (0, .005, s(1.26)), (0, .005, s(1.33)), 'Chest'),
        ('Head', (0, .006, s(1.33)), (0, .006, s(1.58)), 'Neck'),
    ]
    for sx, side in [(1, 'L'), (-1, 'R')]:
        bones.extend([
            ('UpperArm.' + side, (sx * .178, .008, s(1.22)), (sx * .260, .002, s(.98)), 'Chest'),
            ('Forearm.' + side, (sx * .260, .002, s(.98)), (sx * .290, -.055, s(.76)), 'UpperArm.' + side),
            ('Leg.' + side, (sx * .092, .005, s(.82)), (sx * .096, 0, s(.10)), 'Pelvis'),
        ])
    return armature('VillageNPCRig', bones)


def build_npc_common(g, cfg):
    """Build clean ~4.85-head anime villager body, outfit, face, layered hair & props."""
    sc = cfg['scale']
    coat = cfg['coat']
    coat_sh = cfg['coat_sh']
    trim = cfg['trim']
    shirt = cfg['shirt']
    pants = cfg['pants']
    hair = cfg['hair']
    hair_root = cfg['hair_root']
    hair_hi = cfg['hair_hi']
    preset = cfg['preset']
    skin = FACE_PRESETS[preset]['skin_base']
    skin_sh = FACE_PRESETS[preset]['skin_shadow']
    robe_len = cfg.get('robe_len', 0.62)

    def sz(z):
        return z * sc

    def torso_w(p):
        z = p[2] / sc
        if z < 0.90:
            return 'Pelvis'
        if z < 1.04:
            t = smoothstep(0.90, 1.04, z)
            return normalize_weights({'Pelvis': 1.0 - t, 'Spine': t})
        if z < 1.18:
            t = smoothstep(1.04, 1.18, z)
            return normalize_weights({'Spine': 1.0 - t, 'Chest': t})
        return 'Chest'

    # 1. Grounded Sculpted Boots & Legs (flush at z = 0.000!)
    for sx, side in [(1, 'L'), (-1, 'R')]:
        leg = 'Leg.' + side
        # Boot sole + leather upper + folded cuff
        g.rings([
            (sx * .096, -.026, 0.000, .054, .098),
            (sx * .096, -.026, sz(.030), .057, .102),
            (sx * .096, -.016, sz(.068), .055, .092),
            (sx * .096,  .000, sz(.130), .049, .058),
            (sx * .096,  .004, sz(.265), .057, .062),
            (sx * .096,  .004, sz(.295), .064, .068),
        ], [BOOT_SOLE, BOOT_SOLE, BOOT, BOOT, BOOT, LEATHER], leg, n=22,
           cap_start=True, cap_end=True, mat_idx=MAT_LEATHER, outline=0.9, quad_cap=True)

        # Pants leg up to pelvis
        g.rings([
            (sx * .096, .004, sz(.260), .054, .058),
            (sx * .095, .002, sz(.500), .066, .070),
            (sx * .092, .004, sz(.760), .078, .084),
            (sx * .082, .004, sz(.860), .076, .084),
        ], [pants, pants, pants, pants],
           lambda p, _l=leg: normalize_weights({
               'Pelvis': smoothstep(sz(.70), sz(.86), p[2]),
               _l: 1.0 - smoothstep(sz(.70), sz(.86), p[2]),
           }), n=20, cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.9, quad_cap=True)

    # 2. Flowing Coat / Tunic Body + Flared Hem + Collar + Leather Belt & Brass Buckle
    coat_levels = [
        (0, .006, sz(robe_len),      .215 if robe_len < 0.5 else .195, .175 if robe_len < 0.5 else .150, trim),
        (0, .006, sz(robe_len + .05), .208 if robe_len < 0.5 else .188, .168 if robe_len < 0.5 else .144, coat_sh),
        (0, .006, sz(.78),           .166, .130, coat),
        (0, .005, sz(.88),           .144, .112, coat_sh),
        (0, .004, sz(.98),           .148, .114, coat),
        (0, .004, sz(1.10),          .168, .126, coat),
        (0, .004, sz(1.20),          .178, .122, coat),
        (0, .005, sz(1.26),          .105, .092, trim),
        (0, .005, sz(1.30),          .068, .068, trim),
    ]
    g.rings(
        [(x, y, z, rx, ry) for x, y, z, rx, ry, _ in coat_levels],
        [c for *_, c in coat_levels], torso_w, n=32,
        cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.95, quad_cap=True,
    )

    # Front vertical trim placket / shirt V-opening
    pl_grid = []
    for ir in range(8):
        v = ir / 7.0
        z = sz(1.23) * (1.0 - v) + sz(robe_len + 0.02) * v
        hw = .044 + .014 * v
        row = []
        for ic in range(5):
            u = (ic / 4.0) * 2.0 - 1.0
            row.append((u * hw, -.126 - .030 * v + .008 * u * u, z))
        pl_grid.append(row)
    g.cloth_sheet(pl_grid, 0.010, lambda r, c, rv, cu: shirt if rv < 0.25 else trim,
                  coat_sh, torso_w, mat_idx=MAT_FABRIC, outline=0.55)

    # Sculpted leather waist belt + brass buckle
    g.rings([
        (0, .004, sz(.845), .154, .122),
        (0, .004, sz(.875), .156, .124),
        (0, .004, sz(.912), .156, .124),
        (0, .004, sz(.925), .150, .120),
    ], [LEATHER_DARK, LEATHER, LEATHER, LEATHER_DARK], 'Pelvis', n=30,
       cap_start=True, cap_end=True, mat_idx=MAT_LEATHER, outline=0.75, quad_cap=True)
    g.beveled_plate(
        [(-.036, -.128, sz(.920)), (.036, -.128, sz(.920)),
         (.036, -.128, sz(.845)), (-.036, -.128, sz(.845))],
        (0, -1, 0), half_thick=0.012, bevel_inset=0.007, bevel_depth=0.005,
        rgb=BRASS, edge_rgb='ffe08f', bone='Pelvis', mat_idx=MAT_METAL, outline=0.5,
    )

    # Neck (closed manifold cylinder connecting Chest -> Neck -> Head)
    g.rings([
        (0, .005, sz(1.24), .054, .054),
        (0, .005, sz(1.29), .049, .050),
        (0, .006, sz(1.34), .048, .050),
        (0, .006, sz(1.38), .052, .054),
    ], [skin_sh, skin, skin, skin_sh],
       lambda p: normalize_weights({'Neck': smoothstep(sz(1.25), sz(1.33), p[2]),
                                    'Chest': 1.0 - smoothstep(sz(1.25), sz(1.33), p[2])}),
       n=22, cap_start=True, cap_end=True, mat_idx=MAT_SKIN, outline=0.8, quad_cap=True)

    # 3. Sculpted Sleeves, Cuffs & Hands (smooth Chest <-> UpperArm <-> Forearm blend)
    for sx, side in [(1, 'L'), (-1, 'R')]:
        ua = 'UpperArm.' + side
        fa = 'Forearm.' + side
        # Slightly raised hand if elder holds staff on L side
        holding_staff = (cfg['name'] == 'npc_elder' and sx > 0)
        sh_p = (sx * .162, .008, sz(1.20))
        el_p = (sx * .258, .002, sz(.98))
        wr_p = (sx * .288, -.135 if holding_staff else -.055, sz(.84 if holding_staff else .77))

        def arm_w(p, _ua=ua, _fa=fa, _elz=el_p[2]):
            if p[2] > sz(1.14):
                t = smoothstep(.13, .20, abs(p[0]))
                return normalize_weights({'Chest': 1.0 - t, _ua: t})
            if p[2] > _elz - .05:
                t = smoothstep(_elz + .06, _elz - .05, p[2])
                return normalize_weights({_ua: 1.0 - t, _fa: t})
            return _fa

        g.sweep_tube([sh_p, el_p, wr_p], [.066, .054, .048], [coat, coat, coat_sh],
                     arm_w, n=16, subdiv=3, mat_idx=MAT_FABRIC, outline=0.9)
        # Decorative cuff trim
        g.sweep_tube([Vector(el_p).lerp(Vector(wr_p), 0.85), Vector(wr_p)],
                     [.055, .053], trim, fa, n=16, subdiv=1, mat_idx=MAT_FABRIC, outline=0.65)
        # Sculpted stylized hand & thumb
        hand_c = Vector(wr_p) + Vector((sx * .006, -.018, -.036 * sc))
        g.oval(hand_c, (.034, .040, .046), skin, fa, n=16, steps=8, mat_idx=MAT_SKIN, outline=0.75)
        g.oval(hand_c + Vector((-sx * .022, -.024, .005)), (.014, .022, .016), skin, fa,
               n=10, steps=5, mat_idx=MAT_SKIN, outline=0.45)

    # 4. Clean Anime 4-Zone Head (via anime_face.py!)
    head_c = Vector((0.0, .006, sz(1.438)))
    build_anime_head(
        g, head_c,
        mat_face=MAT_FACE, mat_skin=MAT_SKIN, mat_hair=MAT_HAIR, mat_metal=MAT_METAL,
        preset_name=preset, brass_hex=BRASS, ink_hex=INK, earrings=False,
    )

    # 5. Clean Layered Anime Hair Volume & Bangs
    def skull_off(theta, v, thick=0.012):
        return skull_offset_point(theta, v, head_c, thick=thick, preset_name=preset)

    caps = []
    n_u, n_v = 40, 12
    for j in range(n_v):
        row = []
        for i in range(n_u):
            th = -pi + TAU * i / n_u
            ct = cos(th)
            v_bot = 0.30 * max(0.0, ct) + 0.72 * max(0.0, -ct) + 0.48 * (1.0 - abs(ct))
            vv = 0.02 + (v_bot - 0.02) * (j / (n_v - 1))
            row.append(skull_off(th, vv, thick=0.011 + 0.008 * max(0.0, -ct)))
        caps.append(row)
    g.loft(caps, [lerp_hex(hair_root, hair, j / (n_v - 1)) for j in range(n_v)], 'Head',
           smooth=True, cap_start=True, cap_end=False, mat_idx=MAT_HAIR, outline=0.85, quad_cap=True)

    # Layered front bangs & side locks framing the anime face
    for th, vr, vt, w_m, z_off in [
        (-0.55, 0.24, 0.56, 0.028, -.005), (-0.28, 0.22, 0.52, 0.032, .002),
        ( 0.02, 0.21, 0.50, 0.034,  .004), ( 0.30, 0.22, 0.52, 0.032, .002),
        ( 0.56, 0.24, 0.56, 0.028, -.005),
        (-0.98, 0.26, 0.78, 0.030, -.018), ( 0.98, 0.26, 0.78, 0.030, -.018),
    ]:
        p0 = skull_off(th, vr, 0.014)
        p1 = skull_off(th, 0.5 * (vr + vt), 0.020)
        p2 = skull_off(th, vt, 0.016)
        p2.z += z_off
        out_v = Vector((sin(th), -cos(th), 0.12)).normalized()
        g.hair_lock([p0, p1, p2], [w_m * .8, w_m, .003], [.005, .007, .002],
                    [out_v] * 3, [hair_root, hair, hair_hi], 'Head',
                    subdiv=3, mat_idx=MAT_HAIR, outline=0.7)

    # Back hair blades
    for i in range(7):
        th = pi - 1.25 + 2.50 * i / 6.0
        if th > pi:
            th -= TAU
        p0 = skull_off(th, 0.28, 0.014)
        p1 = skull_off(th, 0.55, 0.019)
        p2 = skull_off(th, 0.78, 0.016)
        p2.z -= 0.015
        out_v = Vector((sin(th), -cos(th), 0.08)).normalized()
        g.hair_lock([p0, p1, p2], [.032, .042, .004], [.006, .008, .002],
                    [out_v] * 3, [hair_root, hair, hair_hi], 'Head',
                    subdiv=2, mat_idx=MAT_HAIR, outline=0.75)

    # 6. Role-Specific Character Props, Hats, Beards & Silhouettes!
    role = cfg['name']
    if role == 'npc_elder':
        # Sculpted Layered Silver-White Elder Beard & Mustache!
        for bx, len_b, wid_b in [(-.045, .13, .026), (0.0, .17, .036), (.045, .13, .026)]:
            g.hair_lock([
                (bx, -.105, head_c.z - .088),
                (bx * 1.05, -.126, head_c.z - .088 - len_b * 0.5),
                (bx * 0.75, -.112, head_c.z - .088 - len_b),
            ], [wid_b * .9, wid_b, .004], [.016, .020, .003],
               [(0, -1, 0)] * 3, [hair_root, hair, hair_hi], 'Head',
               subdiv=3, mat_idx=MAT_HAIR, outline=0.75)
        for sx in (-1, 1):
            g.hair_lock([
                (sx * .006, -.122, head_c.z - .065),
                (sx * .042, -.124, head_c.z - .072),
                (sx * .076, -.108, head_c.z - .086),
            ], [.012, .016, .003], [.008, .010, .002],
               [(0, -1, 0)] * 3, [hair, hair_hi, hair_hi], 'Head',
               subdiv=2, mat_idx=MAT_HAIR, outline=0.45)
        # Village Elder Scholar Cap with gold band
        g.rings([
            (0, .012, head_c.z + .095, .154, .165),
            (0, .014, head_c.z + .125, .168, .178),
            (0, .016, head_c.z + .175, .158, .168),
            (0, .016, head_c.z + .210, .122, .130),
        ], [BRASS, '3c5854', '496a64', '3c5854'], 'Head', n=30,
           cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.9, quad_cap=True)
        # Carved Oak Walking Staff with Gleaming Brass Finial Orb (held in Left Hand!)
        st_x, st_y = .315, -.155
        g.sweep_tube([(st_x, st_y, 0.002), (st_x, st_y, sz(1.18))], [.024, .026],
                     [LEATHER_DARK, WOOD], 'Forearm.L', n=12, subdiv=2, mat_idx=MAT_LEATHER, outline=0.8)
        g.rings([(st_x, st_y, sz(1.15), .036, .036), (st_x, st_y, sz(1.20), .040, .040)],
                BRASS, 'Forearm.L', n=16, cap_start=True, cap_end=True, mat_idx=MAT_METAL, outline=0.6, quad_cap=True)
        g.oval((st_x, st_y, sz(1.26)), (.062, .062, .068), BRASS, 'Forearm.L', n=18, steps=9,
               mat_idx=MAT_METAL, outline=0.75)

    elif role == 'npc_shop':
        # Cheerful Wide-Brimmed Straw Sunhat with warm ribbon + Cream Shopkeeper Apron!
        g.rings([
            (0, .014, head_c.z + .100, .155, .165),
            (0, .014, head_c.z + .095, .285, .295),
            (0, .014, head_c.z + .112, .280, .290),
            (0, .014, head_c.z + .126, .165, .172),
            (0, .014, head_c.z + .150, .154, .162),
            (0, .014, head_c.z + .225, .125, .132),
            (0, .014, head_c.z + .245, .072, .078),
        ], ['b58644', 'd2a25a', 'e3b972', 'a8543a', 'e3b972', 'd2a25a', 'c4924b'], 'Head', n=36,
           cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.95, quad_cap=True)
        # Cream merchant apron over front of tunic
        ap_grid = []
        for ir in range(6):
            v = ir / 5.0
            z = sz(.88) * (1.0 - v) + sz(.54) * v
            hw = .135 + .035 * v
            row = []
            for ic in range(7):
                u = (ic / 6.0) * 2.0 - 1.0
                row.append((u * hw, -.136 - .032 * v + .026 * u * u, z))
            ap_grid.append(row)
        g.cloth_sheet(ap_grid, 0.010, lambda r, c, rv, cu: 'f2e3bc' if rv < 0.85 else trim,
                      'd4c196', 'Pelvis', mat_idx=MAT_FABRIC, outline=0.7)

    elif role == 'npc_traveler':
        # Mysterious Traveling Merchant Feathered Beret + Layered Cape Shawl + Leather Satchel!
        g.rings([
            (0, .014, head_c.z + .098, .152, .162),
            (-.018, .014, head_c.z + .138, .212, .218),
            (-.026, .014, head_c.z + .190, .195, .202),
            (-.022, .014, head_c.z + .225, .112, .118),
        ], [BRASS, '5f4362', '775779', '5f4362'], 'Head', n=32,
           cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.9, quad_cap=True)
        # Sculpted golden plume feather tucked into beret
        g.hair_lock([
            (-.16, -.01, head_c.z + .14), (-.24, .02, head_c.z + .22),
            (-.27, .06, head_c.z + .32),
        ], [.018, .038, .003], [.008, .012, .002], [(0, -1, 0)] * 3,
           [BRASS_SH, BRASS, 'fff0b8'], 'Head', subdiv=3, mat_idx=MAT_HAIR, outline=0.65)
        # Shoulder cloak shawl
        g.rings([
            (0, .006, sz(1.06), .222, .162),
            (0, .005, sz(1.16), .208, .148),
            (0, .005, sz(1.24), .162, .122),
            (0, .005, sz(1.28), .092, .085),
        ], ['59405c', '6f5072', '7c5a80', BRASS], 'Chest', n=32,
           cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.9, quad_cap=True)
        # Leather merchant satchel at hip
        g.oval((.175, .02, sz(.76)), (.062, .088, .082), LEATHER, 'Pelvis', n=18, steps=8,
               mat_idx=MAT_LEATHER, outline=0.75)
        g.oval((.225, -.01, sz(.77)), (.014, .016, .016), BRASS, 'Pelvis', n=10, steps=5,
               mat_idx=MAT_METAL, outline=0.35)

    elif role == 'npc_coach':
        # Sturdy Coachman Peaked Cap with Brass Wheel Emblem + Shoulder Mantle!
        g.rings([
            (0, .012, head_c.z + .095, .154, .165),
            (0, .014, head_c.z + .145, .195, .205),
            (0, .014, head_c.z + .190, .182, .192),
            (0, .014, head_c.z + .212, .118, .125),
        ], [LEATHER_DARK, '4e647c', '637d98', '4e647c'], 'Head', n=32,
           cap_start=True, cap_end=True, mat_idx=MAT_FABRIC, outline=0.9, quad_cap=True)
        # Curved cap visor brim in front
        v_grid = []
        for ir in range(4):
            v = ir / 3.0
            row = []
            for ic in range(7):
                u = (ic / 6.0) * 2.0 - 1.0
                ang = u * 0.95
                r = .148 + .078 * v
                row.append((r * sin(ang), .010 - r * cos(ang), head_c.z + .098 - .016 * v))
            v_grid.append(row)
        g.cloth_sheet(v_grid, 0.012, LEATHER, LEATHER_DARK, 'Head', mat_idx=MAT_LEATHER, outline=0.75)
        g.oval((0, -.172, head_c.z + .132), (.028, .012, .028), BRASS, 'Head', n=14, steps=6,
               mat_idx=MAT_METAL, outline=0.35)

    # Return head_c so main can run apply_face_normal_smoothing
    return head_c


def build_npc(cfg):
    reset()
    rig = npc_skeleton(cfg['scale'])
    mat_specs = [
        ('NPC_Face',    0.68, 0.00, 0.28, False),
        ('NPC_Skin',    0.66, 0.00, 0.30, False),
        ('NPC_Hair',    0.42, 0.00, 0.55, False),
        ('NPC_Fabric',  0.84, 0.00, 0.22, False),
        ('NPC_Leather', 0.48, 0.00, 0.45, False),
        ('NPC_Metal',   0.26, 0.85, 0.72, False),
        ('NPC_Glass',   0.10, 0.15, 0.90, False),
    ]
    mat_params = {i: {'roughness': r, 'metallic': m} for i, (_, r, m, _, _) in enumerate(mat_specs)}
    dummy_mats = [bpy.data.materials.new(f'_Init_{name}') for name, *_ in mat_specs]

    g = Geometry()
    head_c = build_npc_common(g, cfg)
    obj = g.build(cfg['mesh_name'], rig, dummy_mats, uv_mode='atlas')

    smart_unwrap_with_reserved_face(obj, face_mat_index=MAT_FACE, face_uv_box=FACE_UV_BOX)
    albedo_img, orm_img = bake_ao_and_albedo_atlas(
        [obj], size=1024, ao_samples=16,
        face_paint_fn=make_face_painter(cfg['preset']),
        mat_params=mat_params, name_prefix=cfg['mesh_name'],
    )

    final_mats = []
    for name, rough, metal, spec, ds in mat_specs:
        final_mats.append(stylized_material(
            name, albedo_img, orm_img=orm_img,
            roughness=rough, metallic=metal, specular=spec,
            use_vertex_color=False, double_sided=ds,
        ))
    saved_idx = [p.material_index for p in obj.data.polygons]
    for i, m in enumerate(final_mats):
        obj.data.materials[i] = m
    for p, mi in zip(obj.data.polygons, saved_idx):
        p.material_index = mi
    clear_paint_rgb_keep_alpha(obj)

    apply_face_normal_smoothing(
        obj, center=(head_c.x, head_c.y, head_c.z), radii=(.136, .126, .142),
        z_min=head_c.z - .140, z_max=head_c.z + .115, y_max=-.015, blend=0.92,
    )
    for dm in dummy_mats:
        if dm.users == 0:
            bpy.data.materials.remove(dm)

    # Gentle living Idle breathing & subtle head look
    yaw_a = cfg.get('idle_yaw', 6)
    idle_mid = {
        'Spine': (-2.2, 0, 0), 'Chest': (1.6, 0, 0), 'Head': (1.5, 0, yaw_a),
        'UpperArm.L': (2.5, 0, -2), 'UpperArm.R': (2.5, 0, 2),
        'Forearm.L': (-4, 0, 0), 'Forearm.R': (-4, 0, 0),
    }
    idle_alt = {
        'Spine': (-1.0, 0, 0), 'Chest': (0.8, 0, 0), 'Head': (-1.2, 0, -yaw_a * 0.7),
        'UpperArm.L': (1.0, 0, -1), 'UpperArm.R': (1.0, 0, 1),
    }
    action(rig, 'Idle', [(1, {}), (32, idle_mid), (64, idle_alt), (96, {})])
    save_village(cfg['name'], rig)


NPCS = [
    {
        'name': 'npc_elder', 'mesh_name': 'ElderNPC', 'preset': 'elder_chief', 'scale': 1.00,
        'coat': '3a7a74', 'coat_sh': '275955', 'trim': 'e0b25c', 'shirt': 'ede0be',
        'pants': '38464d', 'hair': 'ded5be', 'hair_root': 'b3a994', 'hair_hi': 'f5f0e0',
        'robe_len': 0.36, 'idle_yaw': 7,
    },
    {
        'name': 'npc_shop', 'mesh_name': 'ShopNPC', 'preset': 'cheerful_merchant', 'scale': 0.96,
        'coat': 'cf8454', 'coat_sh': '9d5c36', 'trim': 'f0dfb4', 'shirt': 'f7eed4',
        'pants': '49454c', 'hair': '684834', 'hair_root': '462e20', 'hair_hi': '8f674d',
        'robe_len': 0.56, 'idle_yaw': 9,
    },
    {
        'name': 'npc_traveler', 'mesh_name': 'TravelerNPC', 'preset': 'cheerful_merchant', 'scale': 0.98,
        'coat': '725478', 'coat_sh': '513957', 'trim': 'cfb37e', 'shirt': 'e8dbc0',
        'pants': '3b3747', 'hair': '523845', 'hair_root': '34212b', 'hair_hi': '7a5668',
        'robe_len': 0.42, 'idle_yaw': -8,
    },
    {
        'name': 'npc_coach', 'mesh_name': 'CoachNPC', 'preset': 'smith_companion', 'scale': 1.02,
        'coat': '5c7691', 'coat_sh': '3f546b', 'trim': 'c7a980', 'shirt': 'e7dec8',
        'pants': '394452', 'hair': '695243', 'hair_root': '453429', 'hair_hi': '8f735f',
        'robe_len': 0.62, 'idle_yaw': 6,
    },
    {
        'name': 'npc_innkeeper', 'mesh_name': 'InnkeeperNPC', 'preset': 'cheerful_merchant', 'scale': 0.99,
        'coat': '9c5244', 'coat_sh': '70372d', 'trim': 'f0c878', 'shirt': 'f9edd2',
        'pants': '423c3a', 'hair': '5e3f2d', 'hair_root': '3c271b', 'hair_hi': '8a5e44',
        'robe_len': 0.48, 'idle_yaw': -7,
    },
    {
        'name': 'npc_villager_a', 'mesh_name': 'VillagerANPC', 'preset': 'smith_companion', 'scale': 0.95,
        'coat': '5f8564', 'coat_sh': '416146', 'trim': 'dfd1a8', 'shirt': 'f0e6cc',
        'pants': '474f59', 'hair': '8a6443', 'hair_root': '593d26', 'hair_hi': 'b58a5f',
        'robe_len': 0.54, 'idle_yaw': 8,
    },
    {
        'name': 'npc_villager_b', 'mesh_name': 'VillagerBNPC', 'preset': 'elder_chief', 'scale': 0.94,
        'coat': '687ca1', 'coat_sh': '465675', 'trim': 'e6cf98', 'shirt': 'f2e8d2',
        'pants': '3c404a', 'hair': '4c4257', 'hair_root': '2f2836', 'hair_hi': '756687',
        'robe_len': 0.40, 'idle_yaw': -6,
    },
]


if __name__ == '__main__':
    chosen = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [c['name'] for c in NPCS]
    for cfg in NPCS:
        if cfg['name'] in chosen:
            build_npc(cfg)
