"""Clean Japanese anime (DanMachi / Shigeki Kimoto reference) 3D head & face generator.

Designed directly against 2D anime character turnarounds (Front, 3/4, 90° Side Profile):
  1. Silky, smooth, bump-free youthful anime face surface (NO deep eye craters or heavy lip lumps!)
  2. Smooth continuous cheek-to-jaw-to-chin curve in Front & 3/4 views (natural lower jaw, soft V chin)
  3. Clean anime Side Profile: gentle forehead -> neat 9mm delicate nose tip -> clean subtle straight slope
     through minimal mouth to soft youthful chin -> crisp diagonal jawline to ear -> slender neck
  4. 92% ellipsoidal face normal transfer + clean zero-AO face region so Godot cel shading produces
     ONE razor-clean anime shadow edge with zero muddy internal face shadows!
  5. Crisp 2K planar SDF painted eyes (tall expressive vertical-oval iris, clean arched upper lash,
     slender eyebrows, tiny anime nose dot, clean mouth) + reusable NPC presets!
"""
from math import pi, cos, sin, exp
import numpy as np
from mathutils import Vector

from model_tools import TAU, smoothstep, normalize_weights

FACE_UV_BOX = (0.02, 0.56, 0.44, 0.98)

FACE_UV_X_MAX = 0.134
FACE_UV_Z_MIN = -0.165
FACE_UV_Z_MAX = 0.145

# Reusable style presets (proportions & eye language inspired by clean anime character sheets)
FACE_PRESETS = {
    'shonen_hero': {
        'rx': 0.132, 'ry_front': 0.124, 'ry_back': 0.148, 'rz_up': 0.156, 'rz_chin': 0.126,
        'jaw_w': 0.74,          # healthy smooth lower-jaw width at mouth/gonion level
        'chin_w': 0.036,        # soft youthful rounded-V shonen chin (ZERO pointed Dorito spike!)
        'chin_y': 0.104,        # clean gentle anime chin plane slightly behind lips (matches ref side profile!)
        'nose_z': -0.042, 'nose_protrude': 0.0095, 'nose_w': 0.0085,
        'mouth_z': -0.078, 'mouth_w': 0.020, 'mouth_smile': 0.0032,
        # Clean tall expressive shonen eyes (matching reference sheet proportion!)
        'eye_x': 0.046, 'eye_z': -0.010, 'eye_hw': 0.0305, 'eye_uh': 0.0225, 'eye_lh': 0.0175,
        'eye_tilt': 0.0012,
        'iris_rx': 0.0168, 'iris_ry': 0.0218, 'iris_z_off': 0.0022,
        'brow_z': 0.024, 'brow_thick': 0.0018, 'brow_slant': -0.0030,
        'blush_strength': 0.14,
        'skin_base': 'f4cbb0', 'skin_shadow': 'dfa387',
        'iris_top': (18, 56, 72), 'iris_mid': (38, 162, 152), 'iris_bot': (146, 246, 218),
        'brow_col': (46, 48, 74), 'lash_col': (26, 28, 46),
    },
    'smith_companion': {
        'rx': 0.135, 'ry_front': 0.126, 'ry_back': 0.150, 'rz_up': 0.156, 'rz_chin': 0.132,
        'jaw_w': 0.78, 'chin_w': 0.036, 'chin_y': 0.106,
        'nose_z': -0.042, 'nose_protrude': 0.0110, 'nose_w': 0.0090,
        'mouth_z': -0.080, 'mouth_w': 0.022, 'mouth_smile': 0.0030,
        'eye_x': 0.046, 'eye_z': -0.009, 'eye_hw': 0.0290, 'eye_uh': 0.0180, 'eye_lh': 0.0145,
        'eye_tilt': 0.0022,
        'iris_rx': 0.0152, 'iris_ry': 0.0188, 'iris_z_off': 0.0020,
        'brow_z': 0.020, 'brow_thick': 0.0024, 'brow_slant': -0.0038,
        'blush_strength': 0.07,
        'skin_base': 'eab996', 'skin_shadow': 'cc8e6c',
        'iris_top': (56, 36, 26), 'iris_mid': (146, 86, 46), 'iris_bot': (224, 168, 96),
        'brow_col': (66, 44, 34), 'lash_col': (30, 24, 28),
    },
    'cheerful_merchant': {
        'rx': 0.132, 'ry_front': 0.122, 'ry_back': 0.146, 'rz_up': 0.154, 'rz_chin': 0.124,
        'jaw_w': 0.72, 'chin_w': 0.032, 'chin_y': 0.100,
        'nose_z': -0.042, 'nose_protrude': 0.0085, 'nose_w': 0.0080,
        'mouth_z': -0.077, 'mouth_w': 0.020, 'mouth_smile': 0.0046,
        'eye_x': 0.046, 'eye_z': -0.012, 'eye_hw': 0.0315, 'eye_uh': 0.0235, 'eye_lh': 0.0185,
        'eye_tilt': 0.0016,
        'iris_rx': 0.0176, 'iris_ry': 0.0225, 'iris_z_off': 0.0018,
        'brow_z': 0.024, 'brow_thick': 0.0016, 'brow_slant': 0.0014,
        'blush_strength': 0.24,
        'skin_base': 'f5ccb2', 'skin_shadow': 'dda084',
        'iris_top': (36, 54, 108), 'iris_mid': (68, 128, 212), 'iris_bot': (158, 216, 252),
        'brow_col': (64, 46, 38), 'lash_col': (26, 26, 40),
    },
    'elder_chief': {
        'rx': 0.136, 'ry_front': 0.128, 'ry_back': 0.152, 'rz_up': 0.156, 'rz_chin': 0.134,
        'jaw_w': 0.80, 'chin_w': 0.038, 'chin_y': 0.108,
        'nose_z': -0.042, 'nose_protrude': 0.0115, 'nose_w': 0.0095,
        'mouth_z': -0.082, 'mouth_w': 0.022, 'mouth_smile': 0.0020,
        'eye_x': 0.046, 'eye_z': -0.007, 'eye_hw': 0.0275, 'eye_uh': 0.0140, 'eye_lh': 0.0115,
        'eye_tilt': -0.0022,
        'iris_rx': 0.0138, 'iris_ry': 0.0165, 'iris_z_off': 0.0015,
        'brow_z': 0.018, 'brow_thick': 0.0028, 'brow_slant': -0.0020,
        'blush_strength': 0.06,
        'skin_base': 'e8bc9a', 'skin_shadow': 'c88e6e',
        'iris_top': (44, 52, 62), 'iris_mid': (88, 104, 118), 'iris_bot': (156, 170, 182),
        'brow_col': (168, 168, 164), 'lash_col': (34, 34, 42),
    },
}


def _interp_curve(t, knots):
    if t <= knots[0][0]:
        return knots[0][1]
    if t >= knots[-1][0]:
        return knots[-1][1]
    for i in range(len(knots) - 1):
        t0, v0 = knots[i]
        t1, v1 = knots[i + 1]
        if t0 <= t <= t1:
            u = (t - t0) / max(1e-8, t1 - t0)
            s = u * u * (3.0 - 2.0 * u)
            return v0 * (1.0 - s) + v1 * s
    return knots[-1][1]


def head_surface_point(theta, v, head_center, preset_name='shonen_hero'):
    """Silky, clean Japanese anime character head matching reference Front / 3/4 / Side Profile.

    - Zero deep eye sockets, zero heavy lip pillows, zero sharp pinched chin knob!
    - Clean gentle cheek-to-jaw-to-chin arc in front view, clean straight anime profile on side!
    """
    p = FACE_PRESETS[preset_name]
    rx = p['rx']
    ry_f = p['ry_front']
    ry_b = p['ry_back']
    rz_u = p['rz_up']
    rz_c = p['rz_chin']
    chin_y = p['chin_y']
    jw = p['jaw_w']

    ct = cos(theta)   # +1 front (-Y), -1 back (+Y)
    st = sin(theta)   # +1 left (+X), -1 right (-X)
    front = max(0.0, ct)
    back = max(0.0, -ct)

    # 1. Vertical profile z(v, theta):
    #    Clean elongated youthful face in front down to soft chin (-rz_c at v=0.82),
    #    straight diagonal mandible line from chin back to below the ear (-0.078 at side v=0.66)!
    z_front = _interp_curve(v, [
        (0.00,  rz_u),
        (0.12,  rz_u * 0.90),
        (0.24,  rz_u * 0.62),
        (0.36,  0.026),            # brow
        (0.48, -0.012),            # eye center
        (0.58, -0.044),            # nose level
        (0.68, -0.078),            # mouth level
        (0.76, -0.106),            # soft lower chin curve
        (0.83, -rz_c),             # compact soft anime chin bottom!
        (0.91, -rz_c * 0.90),      # clean horizontal under-jaw floor
        (1.00, -rz_c * 0.84),      # throat/neck center
    ])
    z_side = _interp_curve(v, [
        (0.00,  rz_u),
        (0.12,  rz_u * 0.90),
        (0.24,  rz_u * 0.62),
        (0.36,  0.026),
        (0.48, -0.012),
        (0.58, -0.048),            # ear base
        (0.68, -0.078),            # gentle mandible angle (below ear)
        (0.76, -0.098),            # gentle ~25° diagonal jawline matching reference side profile!
        (0.83, -rz_c * 0.88),      # jaw underside smoothly aligned to chin!
        (0.91, -rz_c * 0.86),
        (1.00, -rz_c * 0.84),
    ])
    z_back = _interp_curve(v, [
        (0.00,  rz_u),
        (0.12,  rz_u * 0.90),
        (0.24,  rz_u * 0.62),
        (0.36,  0.026),
        (0.48, -0.016),
        (0.58, -0.056),
        (0.68, -0.084),
        (0.76, -0.098),
        (0.83, -rz_c * 0.84),
        (0.91, -rz_c * 0.84),
        (1.00, -rz_c * 0.84),
    ])
    w_f = front ** 1.35
    w_b = back ** 1.35
    w_s = max(0.0, 1.0 - w_f - w_b)
    z_loc = w_f * z_front + w_s * z_side + w_b * z_back

    # 2. Smooth continuous cheek-to-jaw-to-chin width (NO sudden pinch, NO sharp triangle spike!)
    w_front = _interp_curve(v, [
        (0.00, 0.000),
        (0.08, rx * 0.48),
        (0.18, rx * 0.82),
        (0.30, rx * 0.97),
        (0.44, rx * 0.96),         # eye/temple
        (0.56, rx * 0.90),         # smooth soft cheek
        (0.66, rx * jw),           # clean lower-jaw curve at mouth level!
        (0.74, rx * 0.58),         # smooth continuous diagonal jaw taper
        (0.80, p['chin_w'] * 1.25),
        (0.84, p['chin_w'] * 0.92),  # soft rounded-V anime boy chin!
        (0.92, 0.038),
        (1.00, 0.000),
    ])
    w_back = _interp_curve(v, [
        (0.00, 0.000),
        (0.08, rx * 0.48),
        (0.18, rx * 0.84),
        (0.32, rx * 1.00),
        (0.48, rx * 0.98),
        (0.60, rx * 0.88),
        (0.70, rx * (jw - 0.02)),
        (0.78, rx * 0.52),
        (0.84, rx * 0.38),
        (0.92, 0.040),
        (1.00, 0.000),
    ])
    x_rad = w_front * front + w_back * (1.0 - front)
    x_loc = x_rad * st

    # 3. Clean Anime Side Profile Depth y_loc(v, theta) (FRONT IS -Y!):
    #    Matches reference bottom-middle profile:
    #    Forehead (-0.122) -> eye plane (-0.120) -> gentle inward slope from nose (-0.118)
    #    through mouth (-0.112) to soft neat chin (-0.104) -> clean turn under chin to throat!
    y_front_prof = _interp_curve(v, [
        (0.00, 0.000),
        (0.08, ry_f * 0.48),
        (0.18, ry_f * 0.84),
        (0.30, ry_f * 0.98),       # smooth anime forehead
        (0.42, ry_f * 0.99),       # brow
        (0.52, ry_f * 0.96),       # eye plane
        (0.60, ry_f * 0.95),       # below nose
        (0.68, ry_f * 0.91),       # clean gentle mouth slope (ZERO protruding duck lips!)
        (0.76, chin_y * 1.01),     # smooth chin front
        (0.82, chin_y),            # neat soft anime chin tip!
        (0.87, chin_y * 0.70),     # clean under-jaw turn
        (0.93, chin_y * 0.34),     # under-jaw floor to throat
        (1.00, 0.000),
    ])
    y_back_prof = _interp_curve(v, [
        (0.00, 0.000),
        (0.08, ry_b * 0.52),
        (0.18, ry_b * 0.86),
        (0.34, ry_b * 1.02),
        (0.50, ry_b * 0.96),
        (0.64, ry_b * 0.76),
        (0.76, ry_b * 0.48),
        (0.86, ry_b * 0.28),
        (1.00, 0.000),
    ])
    if ct >= 0.0:
        y_base = -y_front_prof * (ct ** 0.76)
    else:
        y_base = y_back_prof * ((-ct) ** 0.88)

    # 4. ULTRA-CLEAN ANIME RELIEF (ONLY a delicate 9.5mm nose wedge & micro mouth hint — ZERO lumps!)
    y_sculpt = 0.0
    if ct > 0.25 and 0.32 < v < 0.80:
        front_mask = smoothstep(0.25, 0.65, ct) * (1.0 - smoothstep(0.76, 0.80, v))
        nz = p['nose_z']
        mz = p['mouth_z']

        # Delicate crisp anime button-triangle nose (9.5mm — readable in profile, invisible/clean in front!)
        nose_x = exp(-((x_loc) / p['nose_w']) ** 2)
        if nz - 0.010 < z_loc < nz + 0.028:
            if z_loc >= nz:
                nt = 1.0 - (z_loc - nz) / 0.028
                nose_z_prof = nt ** 1.25
            else:
                nt = 1.0 - (nz - z_loc) / 0.010
                nose_z_prof = max(0.0, nt ** 0.75)
            nose_wedge = p['nose_protrude'] * nose_x * nose_z_prof
        else:
            nose_wedge = 0.0

        # Barely-there micro mouth indent (1.2mm) & soft lower-lip hint (1.6mm) -> ZERO old-man creases!
        mouth_slit = -0.0012 * exp(-((x_loc) / p['mouth_w']) ** 2) * exp(-((z_loc - mz) / 0.0035) ** 2)
        lower_lip = 0.0016 * exp(-((x_loc) / (p['mouth_w'] * 0.75)) ** 2) * exp(-((z_loc - (mz - 0.008)) / 0.006) ** 2)
        # Ultra-gentle 1.8mm eye plane softening (NO panda craters!)
        eye_soft = -0.0018 * exp(-((z_loc - p['eye_z']) / 0.020) ** 2) * exp(-((abs(x_loc) - p['eye_x']) / 0.032) ** 2)

        y_sculpt = -front_mask * (nose_wedge + mouth_slit + lower_lip + eye_soft)

    return Vector((head_center.x + x_loc, head_center.y + y_base + y_sculpt, head_center.z + z_loc))


def skull_offset_point(theta, v, head_center, thick=0.012, preset_name='shonen_hero'):
    sp = head_surface_point(theta, v, head_center, preset_name)
    out = (sp - head_center).normalized()
    return sp + out * thick


def face_uv_from_local_xz(x_loc, z_loc):
    fx0, fy0, fx1, fy1 = FACE_UV_BOX
    u_local = max(0.02, min(0.98, (x_loc / FACE_UV_X_MAX) * 0.5 + 0.5))
    v_local = max(0.02, min(0.98, (z_loc - FACE_UV_Z_MIN) / (FACE_UV_Z_MAX - FACE_UV_Z_MIN)))
    return (fx0 + u_local * (fx1 - fx0), fy0 + v_local * (fy1 - fy0))


def build_anime_head(g, head_center, mat_face, mat_skin, mat_hair, mat_metal,
                     preset_name='shonen_hero', brass_hex='f0b854', ink_hex='222537',
                     earrings=False):
    """Build pure, clean anime head quad mesh matching 2D anime turnaround clarity (zero heavy 3D lash bars)."""
    p = FACE_PRESETS[preset_name]
    skin_base = p['skin_base']
    skin_sh = p['skin_shadow']

    n_theta = 52
    n_v = 40
    vs = [0.02 + 0.96 * (j / (n_v - 1)) for j in range(n_v)]
    thetas = [-pi + TAU * i / n_theta for i in range(n_theta)]

    grid_idx = []
    grid_pos = []
    for j, v in enumerate(vs):
        row_idx = []
        row_pos = []
        for i, theta in enumerate(thetas):
            pos = head_surface_point(theta, v, head_center, preset_name)
            is_front = abs(theta) < 1.15 and v < 0.85
            # Uniform clean skin on front face; subtle warm shadow only on under-jaw floor (v >= 0.86)
            tone = skin_sh if (v >= 0.86 or (pos.y > head_center.y + 0.04 and v > 0.70)) else skin_base

            # Zero outline on face interior; crisp thin anime line on outer cheek/jaw/chin silhouette!
            if abs(theta) < 0.76 and 0.28 < v < 0.76:
                ol = 0.0
            elif is_front:
                ol = 0.52
            else:
                ol = 0.68

            t_hd = smoothstep(0.96, 0.84, v)
            w = normalize_weights({'Neck': 1.0 - t_hd, 'Head': t_hd})
            row_idx.append(g.vertex(pos, tone, w, ol))
            row_pos.append(pos)
        grid_idx.append(row_idx)
        grid_pos.append(row_pos)

    top_p = head_surface_point(0.0, 0.0, head_center, preset_name)
    bot_p = head_surface_point(0.0, 1.0, head_center, preset_name)
    c_top = g.vertex(top_p, skin_base, 'Head', 0.55)
    c_bot = g.vertex(bot_p, skin_sh, {'Neck': 0.7, 'Head': 0.3}, 0.4)
    for i in range(n_theta):
        ni = (i + 1) % n_theta
        g._add_face((grid_idx[0][ni], grid_idx[0][i], c_top), smooth=True, mat_idx=mat_skin, group='head')
        g._add_face((grid_idx[-1][i], grid_idx[-1][ni], c_bot), smooth=True, mat_idx=mat_skin, group='head')

    for j in range(n_v - 1):
        v_mid = 0.5 * (vs[j] + vs[j + 1])
        for i in range(n_theta):
            ni = (i + 1) % n_theta
            t0, t1 = thetas[i], thetas[ni]
            t_mid = pi if abs(t1 - t0) > pi else 0.5 * (t0 + t1)
            p00, p01 = grid_pos[j][i], grid_pos[j][ni]
            p11, p10 = grid_pos[j + 1][ni], grid_pos[j + 1][i]
            is_face_quad = abs(t_mid) < 1.15 and (0.14 < v_mid < 0.85) and abs(t1 - t0) < pi
            if is_face_quad:
                uvs = [
                    face_uv_from_local_xz(p00.x - head_center.x, p00.z - head_center.z),
                    face_uv_from_local_xz(p10.x - head_center.x, p10.z - head_center.z),
                    face_uv_from_local_xz(p11.x - head_center.x, p11.z - head_center.z),
                    face_uv_from_local_xz(p01.x - head_center.x, p01.z - head_center.z),
                ]
                g._add_face((grid_idx[j][i], grid_idx[j + 1][i], grid_idx[j + 1][ni], grid_idx[j][ni]),
                            smooth=True, mat_idx=mat_face, uvs=uvs, group='face_front')
            else:
                g._add_face((grid_idx[j][i], grid_idx[j + 1][i], grid_idx[j + 1][ni], grid_idx[j][ni]),
                            smooth=True, mat_idx=mat_skin, group='head')

    # Clean sculpted anime ears tucked neatly behind the cheek-framing side locks
    for s in (-1.0, 1.0):
        ear_base = Vector((s * (p['rx'] - 0.005), .010, head_center.z + p['nose_z'] + 0.010))
        g.oval(ear_base + Vector((s * .007, .004, 0)), (.013, .021, .033), skin_base, 'Head',
               n=16, steps=8, tilt=(0, s * 0.22, -s * 0.22), mat_idx=mat_skin, outline=0.58, group='ears')
        g.oval(ear_base + Vector((s * .012, -.005, -.002)), (.006, .011, .019), skin_sh, 'Head',
               n=12, steps=6, tilt=(0, s * 0.22, -s * 0.22), mat_idx=mat_skin, outline=0.0, group='ears')
        if earrings:
            ring_pts = [
                ear_base + Vector((s * (.012 + .0035 * cos(TAU * k / 12)),
                                   -.002 + .008 * cos(TAU * k / 12),
                                   -.032 + .008 * sin(TAU * k / 12)))
                for k in range(13)
            ]
            g.sweep_tube(ring_pts, .0024, brass_hex, 'Head', n=8, subdiv=1, cap_start=False, cap_end=False,
                         mat_idx=mat_metal, outline=0.2, group='ears')


def make_face_painter(preset_name='shonen_hero'):
    """Clean 2D-anime-sheet crisp SDF face painter (zero muddy AO on cheeks/eyes/nose!)."""
    p = FACE_PRESETS[preset_name]

    def paint_face(img_srgb, size):
        fx0, fy0, fx1, fy1 = FACE_UV_BOX
        px0 = int(round(fx0 * size))
        px1 = int(round(fx1 * size))
        py0 = int(round((1.0 - fy1) * size))
        py1 = int(round((1.0 - fy0) * size))
        w_box = px1 - px0
        h_box = py1 - py0

        xs = (np.arange(w_box, dtype=np.float32) + 0.5) / w_box
        ys = 1.0 - (np.arange(h_box, dtype=np.float32) + 0.5) / h_box
        U, V = np.meshgrid(xs, ys)
        X = (U - 0.5) * (2.0 * FACE_UV_X_MAX)
        Z = FACE_UV_Z_MIN + V * (FACE_UV_Z_MAX - FACE_UV_Z_MIN)

        # Start from PURE, CLEAN uniform anime skin tone (eliminates ALL muddy Cycles AO panda shadows!)
        sb = p['skin_base']
        base_rgb = np.array([int(sb[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], dtype=np.float32)
        patch = np.empty((h_box, w_box, 3), dtype=np.float32)
        patch[:] = base_rgb

        def s_step(e0, e1, x):
            t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
            return t * t * (3.0 - 2.0 * t)

        def blend(rgb_u8, alpha):
            col = np.array(rgb_u8, dtype=np.float32) / 255.0
            a = np.clip(alpha, 0.0, 1.0)[:, :, None]
            patch[:] = patch * (1.0 - a) + col * a

        def dist_polyline(pts):
            dmin = np.full(X.shape, 1e9, dtype=np.float32)
            for (x0, z0), (x1, z1) in zip(pts[:-1], pts[1:]):
                dx, dz = x1 - x0, z1 - z0
                l2 = dx * dx + dz * dz + 1e-12
                t = np.clip(((X - x0) * dx + (Z - z0) * dz) / l2, 0.0, 1.0)
                d = np.hypot(X - (x0 + t * dx), Z - (z0 + t * dz))
                dmin = np.minimum(dmin, d)
            return dmin

        # 1. Subtle, clean anime skin warmth ONLY (gentle bang shadow at upper forehead + soft peach cheeks)
        forehead = s_step(0.036, 0.075, Z) * 0.16
        blend((210, 152, 128), forehead)

        ex, ez = p['eye_x'], p['eye_z']
        ehw, euh, elh = p['eye_hw'], p['eye_uh'], p['eye_lh']
        etilt = p['eye_tilt']

        for s in (-1.0, 1.0):
            blush = np.exp(-(((X - s * (ex + 0.012)) / 0.022) ** 2 + ((Z - (ez - 0.028)) / 0.011) ** 2)) * p['blush_strength']
            blend((238, 138, 124), blush)

            # --- Reference-Accurate DanMachi Shonen Eyes ---
            lx = X * s
            et = (lx - ex) / ehw  # -1 inner .. +1 outer
            valid_x = np.clip(1.0 - et * et, 0.0, 1.0)

            # Smooth classic anime upper arch peaking slightly right of inner-center, clean outer slope
            arch = np.power(np.clip(1.0 - ((et + 0.05) / 1.05) ** 2, 0.0, 1.0), 0.58)
            upper_z = ez + euh * arch + etilt * et
            lower_z = ez - elh * np.power(valid_x, 0.80) + 0.0014 * et

            eye_in_x = s_step(-1.02, -0.95, et) * (1.0 - s_step(0.95, 1.02, et))
            eye_mask = (
                eye_in_x
                * s_step(lower_z - 0.0008, lower_z + 0.0006, Z)
                * (1.0 - s_step(upper_z - 0.0006, upper_z + 0.0008, Z))
            )

            # Crisp bright anime sclera + subtle clean upper-lid shadow
            sclera_col = np.empty((*X.shape, 3), dtype=np.float32)
            sclera_col[:] = np.array([252, 248, 245], dtype=np.float32) / 255.0
            lid_sh = s_step(upper_z - 0.0085, upper_z - 0.0020, Z)
            sh_col = np.array([194, 200, 220], dtype=np.float32) / 255.0
            sclera_col = sclera_col * (1.0 - 0.48 * lid_sh[:, :, None]) + sh_col * (0.48 * lid_sh[:, :, None])

            # Tall vertical-oval jewel iris (signature Bell Cranel eye clarity!)
            ix = (lx - (ex - 0.001)) / p['iris_rx']
            iz = (Z - (ez + p['iris_z_off'])) / p['iris_ry']
            ir = np.hypot(ix, iz)
            ia = np.arctan2(iz, ix)
            fibers = 0.5 + 0.5 * np.sin(ia * 24.0 + np.sin(ia * 6.0) * 1.2)

            v_grad = np.clip((iz + 1.0) * 0.5, 0.0, 1.0)
            c_bot = np.array(p['iris_bot'], dtype=np.float32) / 255.0
            c_mid = np.array(p['iris_mid'], dtype=np.float32) / 255.0
            c_top = np.array(p['iris_top'], dtype=np.float32) / 255.0

            low_t = s_step(0.10, 0.54, v_grad)[:, :, None]
            hi_t = s_step(0.46, 0.84, v_grad)[:, :, None]
            iris_col = c_bot * (1.0 - low_t) + c_mid * low_t
            iris_col = iris_col * (1.0 - hi_t) + c_top * hi_t

            # Clean upper-iris darker shadow half
            upper_band = s_step(0.08, 0.30, iz)
            iris_col = iris_col * (1.0 - 0.42 * upper_band[:, :, None]) + (c_top * 0.65) * (0.42 * upper_band[:, :, None])

            # Bright luminous lower crescent + delicate radial shimmer
            cres = np.exp(-((ix / 0.58) ** 2 + ((iz + 0.46) / 0.28) ** 2)) * 0.90
            iris_col = np.clip(iris_col + cres[:, :, None] * (c_bot * 0.62), 0.0, 1.0)
            fiber_m = fibers * (1.0 - s_step(0.42, 0.72, v_grad)) * s_step(0.32, 0.56, ir) * (1.0 - s_step(0.80, 0.92, ir))
            iris_col = np.clip(iris_col + fiber_m[:, :, None] * 0.12, 0.0, 1.0)

            # Crisp dark outer iris ring + clear deep pupil
            limbal = s_step(0.82, 0.93, ir)
            iris_col = iris_col * (1.0 - 0.88 * limbal[:, :, None]) + np.array([0.07, 0.12, 0.18], dtype=np.float32) * (0.88 * limbal[:, :, None])
            pr = np.hypot(ix / 0.38, (iz - 0.02) / 0.42)
            pupil_m = 1.0 - s_step(0.82, 1.02, pr)
            iris_col = iris_col * (1.0 - pupil_m[:, :, None]) + np.array([0.06, 0.10, 0.16], dtype=np.float32) * pupil_m[:, :, None]

            iris_mask = 1.0 - s_step(0.95, 1.03, ir)
            eye_rgb = sclera_col * (1.0 - iris_mask[:, :, None]) + iris_col * iris_mask[:, :, None]

            # Bright crisp anime catchlights (consistent upper-left key!)
            h1 = 1.0 - s_step(0.74, 1.04, np.hypot((X - (s * ex - 0.0062)) / 0.0052, (Z - (ez + 0.0072)) / 0.0050))
            h2 = 1.0 - s_step(0.72, 1.04, np.hypot((X - (s * ex + 0.0060)) / 0.0022, (Z - (ez - 0.0078)) / 0.0022))
            eye_rgb = eye_rgb * (1.0 - h1[:, :, None]) + np.array([1.0, 1.0, 1.0], dtype=np.float32) * h1[:, :, None]
            eye_rgb = eye_rgb * (1.0 - 0.90 * h2[:, :, None]) + np.array([0.94, 1.0, 0.98], dtype=np.float32) * (0.90 * h2[:, :, None])

            patch[:] = patch * (1.0 - eye_mask[:, :, None]) + eye_rgb * eye_mask[:, :, None]

            # Clean, refined anime upper lash line (crisp tapered arc — NOT a thick black bar!)
            lash_t = 0.0028 + 0.0022 * arch + 0.0008 * np.maximum(0.0, et)
            lash_x = s_step(-1.03, -0.94, et) * (1.0 - s_step(1.00, 1.08, et))
            lash_m = (
                lash_x
                * s_step(upper_z - 0.0010, upper_z - 0.0001, Z)
                * (1.0 - s_step(upper_z + lash_t - 0.0006, upper_z + lash_t + 0.0006, Z))
            )
            blend(p['lash_col'], lash_m)

            # Tiny crisp outer corner downward tick
            outer_tick = dist_polyline([
                (s * (ex + ehw * 0.95), ez + 0.0018),
                (s * (ex + ehw * 1.02), ez - 0.0032),
            ])
            blend(p['lash_col'], (1.0 - s_step(0.0007, 0.0015, outer_tick)) * 0.88)

            # Minimal delicate lower lash whisper (almost invisible like Bell Cranel!)
            dl_low = dist_polyline([
                (s * (ex - ehw * 0.25), ez - elh * 0.94),
                (s * (ex + ehw * 0.35), ez - elh * 0.96),
            ])
            blend((92, 72, 72), (1.0 - s_step(0.0004, 0.0010, dl_low)) * 0.45)

            # Fine crisp eyelid crease line
            dl_cr = dist_polyline([
                (s * (ex - ehw * 0.55), ez + euh * 0.92 + 0.0032),
                (s * (ex + ehw * 0.05), ez + euh * 1.06 + 0.0042),
                (s * (ex + ehw * 0.58), ez + euh * 0.88 + 0.0030),
            ])
            blend((158, 102, 84), (1.0 - s_step(0.00035, 0.0009, dl_cr)) * 0.65)

            # Slender, expressive anime shonen eyebrows (matches Bell's clean thin brows!)
            bz = p['brow_z']
            bsl = p['brow_slant']
            dl_br = dist_polyline([
                (s * (ex - ehw * 0.86), bz + bsl),
                (s * (ex - ehw * 0.04), bz + 0.0024),
                (s * (ex + ehw * 0.80), bz - bsl * 0.40),
            ])
            brow_w = p['brow_thick'] * (0.65 + 0.40 * (1.0 - np.clip(np.abs(et), 0.0, 1.0)))
            blend(p['brow_col'], (1.0 - s_step(brow_w - 0.0005, brow_w + 0.0005, dl_br)) * 0.94)

        # 2. Minimal 2D-anime nose accent (TINY clean dot/comma — matches reference front view!)
        nz = p['nose_z']
        d_nose = dist_polyline([(0.0012, nz + 0.0015), (0.0018, nz - 0.0022)])
        blend((164, 102, 82), (1.0 - s_step(0.0005, 0.0014, d_nose)) * 0.72)

        # 3. Clean simple anime smile line (matches reference sheet!)
        mz = p['mouth_z']
        mw = p['mouth_w']
        ms = p['mouth_smile']
        d_mouth = dist_polyline([
            (-mw, mz + ms),
            (-mw * 0.45, mz + ms * 0.1),
            (0.0, mz - 0.0005),
            (mw * 0.45, mz + ms * 0.1),
            (mw, mz + ms * 1.1),
        ])
        blend((134, 72, 62), (1.0 - s_step(0.00055, 0.0013, d_mouth)) * 0.90)

        img_srgb[py0:py1, px0:px1, :] = np.clip(patch, 0.0, 1.0)

    return paint_face
