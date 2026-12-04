"""Shared geometry, palette, rigging, and 7-clip motion utilities for all 55 normal field monsters."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau as TAU
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpy
from mathutils import Vector

from model_tools import (
    Geometry, reset, armature, action,
    lerp_hex, smoothstep, normalize_weights,
    finalize_stylized_mesh, creature_mat_specs, placeholder_mats,
    MAT_C_MATTE, MAT_C_HAIR, MAT_C_LEATHER, MAT_C_METAL, MAT_C_GLASS,
    HERE, MODEL_DIR,
)
from forest_bosses import spindle, branch, hoop
from region_bosses import hoop_x, hoop_z, add_eye_pair, add_crystal_spire, add_box

NORMAL_BLEND_DIR = HERE / 'normal'
NORMAL_GLB_DIR = MODEL_DIR / 'normal'
NORMAL_BLEND_DIR.mkdir(parents=True, exist_ok=True)
NORMAL_GLB_DIR.mkdir(parents=True, exist_ok=True)

# Exact region palettes matching game/scripts/monster_model.gd PALETTES
# (skin, shadow, ivory, trim, gold)
PALETTES = [
    ('b77246', '6d4537', 'e6b688', '557750', 'eec76b'),  # 0 Forest
    ('c38759', '774d50', 'f4d599', '5c9d9d', '8de8de'),  # 1 Desert
    ('737188', '414459', 'd7cdb2', '84719b', 'eef39b'),  # 2 Graveyard
    ('6d9177', '3c5962', 'd0d383', '986575', 'f0ba70'),  # 3 Swamp
    ('8cb3c4', '465e7a', 'f3ead7', '7a839e', 'a3f4f4'),  # 4 Snow
    ('8c5e5e', '443e4b', 'dcc49d', 'ad6046', 'ffad60'),  # 5 Volcano
]


def save_normal(name, rig):
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.save_as_mainfile(filepath=str(NORMAL_BLEND_DIR / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(NORMAL_GLB_DIR / (name + '.glb')),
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


def finish_normal(g, rig, mesh_name, ms, size=512, ao_samples=16):
    obj = g.build(mesh_name + 'Mesh', rig, placeholder_mats(ms), uv_mode='atlas')
    finalize_stylized_mesh(obj, ms, size=size, ao_samples=ao_samples, name_prefix=mesh_name)
    return obj


def add_wing_pair(g, root_x, y, z, span, height, sweep_y, rgb, trim_rgb,
                  bone_l='Wing.L', bone_r='Wing.R', thick=0.022, mat_idx=MAT_C_MATTE):
    """Watertight thick beveled wings for birds, bats, insects, sprites (zero cull_front inversion)."""
    for s, wb in [(-1, bone_r), (1, bone_l)]:
        p0 = (s * root_x, y, z)
        p1 = (s * (root_x + span * 0.55), y - sweep_y * 0.45, z + height)
        p2 = (s * (root_x + span), y + sweep_y * 0.20, z + height * 0.45)
        p3 = (s * (root_x + span * 0.65), y + sweep_y * 0.85, z - height * 0.25)
        p4 = (s * root_x, y + sweep_y * 0.55, z - height * 0.15)
        g.sweep_tube([p0, p1, p2], [thick * 1.4, thick * 1.0, thick * 0.55], [trim_rgb, trim_rgb, rgb],
                     wb, n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)
        g.beveled_plate([p0, p1, p2, p3, p4], (0, 0, 1), half_thick=thick,
                        bevel_inset=thick * 0.45, bevel_depth=thick * 0.4,
                        rgb=rgb, bone=wb, mat_idx=mat_idx, outline=0.78)


def add_four_legs(g, leg_specs, skin, shadow, ivory, r_top=0.095, r_mid=0.075, r_foot=0.088, mat_idx=MAT_C_MATTE):
    for bname, top, foot, s, back in leg_specs:
        x0, y0, z0 = top
        x1, y1, z1 = foot
        g.sweep_tube([(x0, y0, z0), (x0, y0 + (.03 if back else -.02), z0 * 0.48), (x1, y1, .08), (x1, y1 - .03, .03)],
                     [r_top, r_mid, r_mid * 0.9, r_foot], [skin, shadow, shadow, ivory], bname,
                     n=12, cap_start=True, cap_end=True, mat_idx=mat_idx, outline=0.8)


def add_claw_pair(g, x0, y0, z0, x1, y1, z1, arm_col, claw_col, tip_col, bone_l='Arm.L', bone_r='Arm.R'):
    for s, ab in [(-1, bone_r), (1, bone_l)]:
        p0 = (s * x0, y0, z0)
        p1 = (s * x1, y1, z1)
        g.sweep_tube([p0, ((p0[0] + p1[0]) * 0.5, (p0[1] + p1[1]) * 0.5, (p0[2] + p1[2]) * 0.5 + 0.04), p1],
                     [0.068, 0.062, 0.085], [arm_col, arm_col, claw_col], ab,
                     n=12, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.82)
        g.oval(p1, (0.11, 0.14, 0.095), claw_col, ab, n=14, steps=7, mat_idx=MAT_C_LEATHER, outline=0.85)
        # Outer and inner pincer blades
        g.sweep_tube([p1, (p1[0] + s * 0.08, p1[1] - 0.18, p1[2] + 0.02), (p1[0] - s * 0.01, p1[1] - 0.28, p1[2] + 0.01)],
                     [0.068, 0.042, 0.012], [claw_col, tip_col, tip_col], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.72)
        g.sweep_tube([p1, (p1[0] - s * 0.07, p1[1] - 0.15, p1[2] - 0.02), (p1[0] - s * 0.03, p1[1] - 0.24, p1[2] - 0.01)],
                     [0.052, 0.032, 0.010], [claw_col, tip_col, tip_col], ab,
                     n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_METAL, outline=0.68)


def add_bow(g, hand_pt, radius, bow_col, string_col, bone):
    hx, hy, hz = hand_pt
    pts = [
        (hx, hy + 0.08, hz - radius),
        (hx, hy - 0.12, hz - radius * 0.55),
        (hx, hy - 0.19, hz),
        (hx, hy - 0.12, hz + radius * 0.55),
        (hx, hy + 0.08, hz + radius),
    ]
    g.sweep_tube(pts, [0.018, 0.030, 0.036, 0.030, 0.018], bow_col, bone,
                 n=10, cap_start=True, cap_end=True, mat_idx=MAT_C_LEATHER, outline=0.75)
    g.sweep_tube([(hx, hy + 0.07, hz - radius * 0.95), (hx, hy + 0.07, hz + radius * 0.95)],
                 [0.010, 0.010], string_col, bone, n=8, cap_start=True, cap_end=True,
                 mat_idx=MAT_C_MATTE, outline=0.35)


# ---- 7-Clip Motion Presets (Idle, Run, Windup, Attack, Recover, Hit, Death) ----

def quad_normal_motion(rig, head='Head', tail='Tail', extra_idle=None, extra_atk=None):
    ei = extra_idle or {}
    ea = extra_atk or {}
    idle_m = {'Body': (0, 0, 0, 0, 0, .02), head: (-4, 0, 8), **ei}
    if tail:
        idle_m[tail] = (6, 0, 14)
    action(rig, 'Idle', [(1, {}), (36, idle_m), (72, {})])

    def step(s):
        p = {
            'Body': (4 * abs(s), -s * 4, s * 4, 0, 0, .04 * abs(s)),
            head: (-3, 0, -s * 5),
            'Fore.L': (-s * 30, 0, 0), 'Fore.R': (s * 30, 0, 0),
            'Hind.L': (s * 28, 0, 0), 'Hind.R': (-s * 28, 0, 0),
        }
        if tail:
            p[tail] = (5, 0, -s * 16)
        return p

    action(rig, 'Run', [(1, step(1)), (8, step(0)), (16, step(-1)), (24, step(0)), (32, step(1))])
    wind = {'Body': (-14, 0, 0, 0, .06, .04), head: (-18, 0, 0),
            'Fore.L': (-34, 0, 0), 'Fore.R': (-34, 0, 0)}
    hit = {'Body': (18, 0, 0, 0, -.12, -.04), head: (20, 0, 0),
           'Fore.L': (28, 0, 0), 'Fore.R': (28, 0, 0), **ea}
    action(rig, 'Windup', [(1, {}), (18, wind), (28, wind)])
    action(rig, 'Attack', [(1, wind), (5, hit), (14, hit), (22, {'Body': (6, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (16, {'Body': (5, 0, 0)}), (30, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-14, 8, 6), head: (-16, 0, 12)}), (14, {})])
    fallen = {'Root': (0, 84, 0, 0, 0, .24)}
    action(rig, 'Death', [(1, {}), (10, {'Body': (-14, 0, 0)}), (28, fallen), (40, fallen)])


def biped_normal_motion(rig, extra_idle=None, extra_atk=None):
    ei = extra_idle or {}
    ea = extra_atk or {}
    action(rig, 'Idle', [
        (1, {}),
        (38, {'Body': (0, 0, 0, 0, 0, .02), 'Head': (2, 0, 6), 'Arm.L': (6, -5, 0), 'Arm.R': (6, 5, 0), **ei}),
        (76, {}),
    ])

    def walk(s):
        return {
            'Body': (4, -s * 4, s * 5, 0, 0, .03 * abs(s)),
            'Head': (-2, 0, -s * 4),
            'Leg.L': (-s * 28, 0, 0), 'Leg.R': (s * 28, 0, 0),
            'Arm.L': (s * 26, 0, 0), 'Arm.R': (-s * 26, 0, 0),
        }

    action(rig, 'Run', [(1, walk(1)), (8, walk(0)), (16, walk(-1)), (24, walk(0)), (32, walk(1))])
    wind = {'Body': (-14, 0, -8), 'Head': (-8, 0, 8), 'Arm.L': (-95, -14, 0), 'Arm.R': (-110, 14, 0)}
    hit = {'Body': (20, 0, 10, 0, -.08, -.04), 'Head': (-10, 0, 0),
           'Arm.L': (-18, -8, 0), 'Arm.R': (-24, 8, 0), **ea}
    action(rig, 'Windup', [(1, {}), (18, wind), (28, wind)])
    action(rig, 'Attack', [(1, wind), (5, hit), (14, hit), (22, {'Body': (8, 0, 4)})])
    action(rig, 'Recover', [(1, hit), (16, {'Body': (6, 0, -4)}), (30, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-16, 8, 8), 'Arm.L': (-22, -14, 0), 'Arm.R': (-22, 14, 0)}), (14, {})])
    fallen = {'Root': (-82, 0, 8, 0, 0, .24)}
    action(rig, 'Death', [(1, {}), (10, {'Body': (14, 0, 0)}), (28, fallen), (40, fallen)])


def flyer_normal_motion(rig, head='Head', has_legs=False):
    action(rig, 'Idle', [
        (1, {'Body': (0, 0, 0, 0, 0, .00), 'Wing.L': (0, -24, 0), 'Wing.R': (0, 24, 0)}),
        (14, {'Body': (3, 0, 0, 0, 0, .08), 'Wing.L': (0, 26, 0), 'Wing.R': (0, -26, 0), head: (-3, 0, 5)}),
        (28, {'Body': (0, 0, 0, 0, 0, .00), 'Wing.L': (0, -24, 0), 'Wing.R': (0, 24, 0)}),
    ])
    action(rig, 'Run', [
        (1, {'Body': (14, 0, 0, 0, 0, .00), 'Wing.L': (0, -34, 0), 'Wing.R': (0, 34, 0)}),
        (10, {'Body': (18, 0, 0, 0, 0, .10), 'Wing.L': (0, 34, 0), 'Wing.R': (0, -34, 0)}),
        (20, {'Body': (14, 0, 0, 0, 0, .00), 'Wing.L': (0, -34, 0), 'Wing.R': (0, 34, 0)}),
    ])
    wind = {'Body': (-22, 0, 0, 0, .10, .14), 'Wing.L': (0, -45, 0), 'Wing.R': (0, 45, 0), head: (-12, 0, 0)}
    hit = {'Body': (30, 0, 0, 0, -.18, -.08), 'Wing.L': (0, 38, 0), 'Wing.R': (0, -38, 0), head: (12, 0, 0)}
    action(rig, 'Windup', [(1, {}), (16, wind), (26, wind)])
    action(rig, 'Attack', [(1, wind), (5, hit), (14, hit), (22, {'Body': (10, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (16, {'Body': (6, 0, 0)}), (28, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-22, 12, 10), 'Wing.L': (0, -35, 0), 'Wing.R': (0, 35, 0)}), (14, {})])
    fallen = {'Root': (18, 86, 0, 0, 0, -.45), 'Wing.L': (0, 20, 0), 'Wing.R': (0, -20, 0)}
    action(rig, 'Death', [(1, {}), (10, {'Body': (-20, 0, 0)}), (26, fallen), (38, fallen)])


def spirit_normal_motion(rig, head='Head', extra_bones=None):
    eb = extra_bones or []
    idle_m = {'Body': (0, 0, 0, 0, 0, .09), head: (-4, 0, 10)}
    for b in eb:
        idle_m[b] = (8, 0, 12)
    action(rig, 'Idle', [(1, {}), (34, idle_m), (68, {})])
    action(rig, 'Run', [
        (1, {'Body': (16, 0, 6, 0, 0, .04)}),
        (16, {'Body': (16, 0, -6, 0, 0, .12)}),
        (32, {'Body': (16, 0, 6, 0, 0, .04)}),
    ])
    wind = {'Body': (-18, 0, 0, 0, .08, .12), head: (-14, 0, 0)}
    hit = {'Body': (26, 0, 0, 0, -.16, -.04), head: (14, 0, 0)}
    action(rig, 'Windup', [(1, {}), (18, wind), (28, wind)])
    action(rig, 'Attack', [(1, wind), (5, hit), (14, hit), (22, {'Body': (8, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (16, {'Body': (6, 0, 0)}), (28, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-18, 12, 14)}), (14, {})])
    fallen = {'Root': (-75, 0, 20, 0, 0, -.32)}
    action(rig, 'Death', [(1, {}), (10, {'Body': (-15, 0, 0)}), (26, fallen), (38, fallen)])


def crawler_normal_motion(rig, has_arms=False, tail=None, head='Head'):
    idle_m = {'Body': (0, 0, 0, 0, 0, .02), head: (-3, 0, 7)}
    if has_arms:
        idle_m['Arm.L'] = (-8, -6, 0)
        idle_m['Arm.R'] = (-8, 6, 0)
    if tail:
        idle_m[tail] = (10, 0, 12)
    action(rig, 'Idle', [(1, {}), (36, idle_m), (72, {})])

    def scurry(s):
        p = {
            'Body': (3, -s * 5, s * 6, 0, 0, .03 * abs(s)),
            head: (0, 0, -s * 6),
            'StepA': (s * 24, 0, 0), 'StepB': (-s * 24, 0, 0),
        }
        if has_arms:
            p['Arm.L'] = (s * 16, 0, 0)
            p['Arm.R'] = (-s * 16, 0, 0)
        if tail:
            p[tail] = (8, 0, -s * 14)
        return p

    action(rig, 'Run', [(1, scurry(1)), (8, scurry(0)), (16, scurry(-1)), (24, scurry(0)), (32, scurry(1))])
    wind = {'Body': (-12, 0, 0, 0, .06, .04), head: (-14, 0, 0)}
    hit = {'Body': (16, 0, 0, 0, -.12, -.03), head: (18, 0, 0)}
    if has_arms:
        wind['Arm.L'] = (-55, -18, 0)
        wind['Arm.R'] = (-55, 18, 0)
        hit['Arm.L'] = (22, 16, 0)
        hit['Arm.R'] = (22, -16, 0)
    if tail:
        wind[tail] = (-28, 0, 0)
        hit[tail] = (46, 0, 0)
    action(rig, 'Windup', [(1, {}), (18, wind), (28, wind)])
    action(rig, 'Attack', [(1, wind), (5, hit), (14, hit), (22, {'Body': (6, 0, 0)})])
    action(rig, 'Recover', [(1, hit), (16, {'Body': (4, 0, 0)}), (28, {})])
    action(rig, 'Hit', [(1, {}), (4, {'Body': (-14, 10, 8)}), (14, {})])
    fallen = {'Root': (0, 172, 0, 0, 0, .42)}
    action(rig, 'Death', [(1, {}), (10, {'Body': (-14, 0, 0)}), (28, fallen), (40, fallen)])
