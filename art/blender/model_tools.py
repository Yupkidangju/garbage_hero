"""Geometry, hybrid sculpting/smoothing, UV/bake, and rigging helpers for Garbage Hero models.

Preserves backward compatibility for all existing character scripts while adding
high-craft anime-stylized modeling, smooth multi-bone skinning, clean UV packing,
Cycles AO/Albedo baking, and multi-material export helpers.
"""
from pathlib import Path
from math import pi, cos, sin, radians, exp

import bpy
import bmesh
import numpy as np
from mathutils import Vector, Euler, Matrix

HERE = Path(__file__).resolve().parent
MODEL_DIR = HERE.parents[1] / "game/assets/models"
TAU = pi * 2


def linear(channel):
    c = channel / 255.0
    return c / 12.92 if c < 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def color(rgb, alpha=1.0):
    if isinstance(rgb, (tuple, list)):
        if len(rgb) == 4:
            return tuple(float(v) for v in rgb)
        return tuple(float(v) for v in rgb) + (float(alpha),)
    return tuple(linear(int(rgb[i:i + 2], 16)) for i in (0, 2, 4)) + (float(alpha),)


def srgb_tuple(rgb):
    if isinstance(rgb, (tuple, list)):
        return tuple(float(v) for v in rgb[:3])
    return tuple(int(rgb[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def lerp_hex(hex_a, hex_b, t):
    t = max(0.0, min(1.0, float(t)))
    a = srgb_tuple(hex_a)
    b = srgb_tuple(hex_b)
    c = tuple(int(round((a[i] * (1.0 - t) + b[i] * t) * 255.0)) for i in range(3))
    return f"{c[0]:02x}{c[1]:02x}{c[2]:02x}"


def smoothstep(edge0, edge1, x):
    if abs(edge1 - edge0) < 1e-8:
        return 0.0 if x < edge0 else 1.0
    t = max(0.0, min(1.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def normalize_weights(weight_dict, max_influences=4):
    """Clamp to top-N influences and normalize strictly to sum 1.0."""
    if isinstance(weight_dict, str):
        return {weight_dict: 1.0}
    items = [(k, float(v)) for k, v in weight_dict.items() if float(v) > 1e-6]
    if not items:
        return {'Root': 1.0}
    items.sort(key=lambda kv: kv[1], reverse=True)
    items = items[:max_influences]
    total = sum(v for _, v in items)
    if total <= 1e-8:
        return {items[0][0]: 1.0}
    return {k: v / total for k, v in items}


def blend_weights(wa, wb, t):
    """Smoothly blend two bone weight dicts (or bone name strings)."""
    t = max(0.0, min(1.0, float(t)))
    da = {wa: 1.0} if isinstance(wa, str) else dict(wa)
    db = {wb: 1.0} if isinstance(wb, str) else dict(wb)
    out = {}
    for k, v in da.items():
        out[k] = out.get(k, 0.0) + v * (1.0 - t)
    for k, v in db.items():
        out[k] = out.get(k, 0.0) + v * t
    return normalize_weights(out)


def catmull_rom(points, subdiv=4, closed=False):
    """Subdivide a polyline using centripetal-like Catmull-Rom interpolation."""
    pts = [Vector(p) for p in points]
    n = len(pts)
    if n < 2 or subdiv <= 1:
        return pts
    out = []
    segs = n if closed else n - 1
    for i in range(segs):
        p0 = pts[(i - 1) % n] if closed else pts[max(0, i - 1)]
        p1 = pts[i % n]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if closed else pts[min(n - 1, i + 2)]
        steps = subdiv if (closed or i < segs - 1) else subdiv + 1
        for s in range(steps):
            t = s / subdiv
            t2 = t * t
            t3 = t2 * t
            val = 0.5 * (
                (2.0 * p1)
                + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
            )
            out.append(val)
    return out


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 60
    bpy.context.scene.unit_settings.system = 'METRIC'
    bpy.context.preferences.filepaths.save_version = 0


def surface_material(size=2048):
    # Legacy single-material builder kept intact for backward compatibility with monsters.
    mat = bpy.data.materials.new('Painted enamel and canvas')
    mat.use_nodes = True
    mat.use_backface_culling = False
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    shader = nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value = .75
    shader.inputs['Specular IOR Level'].default_value = .25
    paint = nodes.new('ShaderNodeVertexColor')
    paint.layer_name = 'Paint'
    paint.location = (-420, 100)
    grain = nodes.new('ShaderNodeTexImage')
    grain.location = (-420, -110)
    patch = np.arange(64)
    weave = 246 + 3 * np.cos(patch[None, :] * pi / 2) + 3 * np.cos(patch[:, None] * pi / 4)
    pixels = np.ones((size, size, 4), dtype=np.float32)
    pixels[:, :, :3] = np.tile(weave, (size // 64, size // 64))[:, :, None] / 255
    tex = bpy.data.images.new('Cloth and enamel grain', width=size, height=size, alpha=False)
    tex.pixels.foreach_set(pixels.ravel())
    tex.pack()
    grain.image = tex
    mix = nodes.new('ShaderNodeMixRGB')
    mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = 1
    links.new(grain.outputs['Color'], mix.inputs[1])
    links.new(paint.outputs['Color'], mix.inputs[2])
    links.new(mix.outputs[0], shader.inputs['Base Color'])
    return mat


def stylized_material(name, albedo_img, orm_img=None, roughness=0.72, metallic=0.0,
                      specular=0.4, use_vertex_color=False, double_sided=False):
    """Create a glTF-ready stylized PBR/anime material slot for Cycles and Godot."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.use_backface_culling = not double_sided
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    shader = nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value = roughness
    shader.inputs['Metallic'].default_value = metallic
    if 'Specular IOR Level' in shader.inputs:
        shader.inputs['Specular IOR Level'].default_value = specular

    tex_node = nodes.new('ShaderNodeTexImage')
    tex_node.image = albedo_img
    tex_node.location = (-520, 220)

    if use_vertex_color:
        vcol = nodes.new('ShaderNodeVertexColor')
        vcol.layer_name = 'Paint'
        vcol.location = (-520, 420)
        mix = nodes.new('ShaderNodeMix')
        mix.data_type = 'RGBA'
        mix.blend_type = 'MULTIPLY'
        mix.inputs['Factor'].default_value = 1.0
        mix.location = (-240, 260)
        links.new(tex_node.outputs['Color'], mix.inputs['A'])
        links.new(vcol.outputs['Color'], mix.inputs['B'])
        links.new(mix.outputs['Result'], shader.inputs['Base Color'])
    else:
        links.new(tex_node.outputs['Color'], shader.inputs['Base Color'])

    if orm_img is not None:
        orm_node = nodes.new('ShaderNodeTexImage')
        orm_node.image = orm_img
        orm_node.location = (-520, -120)
        sep = nodes.new('ShaderNodeSeparateColor')
        sep.location = (-240, -120)
        links.new(orm_node.outputs['Color'], sep.inputs['Color'])
        links.new(sep.outputs['Green'], shader.inputs['Roughness'])
        links.new(sep.outputs['Blue'], shader.inputs['Metallic'])

    return mat


class Geometry:
    """Mesh accumulator supporting both legacy primitives and high-craft anime geometry."""

    def __init__(self):
        self.verts, self.faces, self.weights, self.paint = [], [], [], []
        self.smooth_faces = set()
        self.face_mats = []
        self.face_uvs = {}       # optional explicit per-face UV tuple [(u,v), ...]
        self.face_groups = []    # optional semantic group tag per face (e.g. 'face_front')

    def _add_face(self, verts_idx, smooth=False, mat_idx=0, uvs=None, group=''):
        idx = len(self.faces)
        self.faces.append(tuple(verts_idx))
        self.face_mats.append(mat_idx)
        self.face_groups.append(group)
        if smooth:
            self.smooth_faces.add(idx)
        if uvs is not None:
            self.face_uvs[idx] = uvs
        return idx

    def vertex(self, pos, rgb, bone, outline=1.0):
        self.verts.append(tuple(float(c) for c in pos))
        self.weights.append(normalize_weights(bone))
        self.paint.append(color(rgb, alpha=outline))
        return len(self.verts) - 1

    def loft(self, sections, rgb, bone, smooth=False, cap_start=True, cap_end=True,
             mat_idx=0, outline=1.0, group='', quad_cap=False):
        rings = []
        n_sec = len(sections)
        for k, points in enumerate(sections):
            tone = rgb[k] if isinstance(rgb, list) else rgb
            w = bone[k] if isinstance(bone, list) else bone
            ol = outline[k] if isinstance(outline, list) else outline
            if callable(w):
                rings.append([self.vertex(p, tone, w(p), ol) for p in points])
            else:
                rings.append([self.vertex(p, tone, w, ol) for p in points])

        if cap_start and len(rings[0]) >= 3:
            if quad_cap:
                self._cap_ring(rings[0], sections[0], rgb[0] if isinstance(rgb, list) else rgb,
                               bone[0] if isinstance(bone, list) else bone,
                               reverse=True, smooth=smooth, mat_idx=mat_idx,
                               outline=outline[0] if isinstance(outline, list) else outline, group=group)
            else:
                self._add_face(tuple(reversed(rings[0])), smooth=False, mat_idx=mat_idx, group=group)

        for lo, hi in zip(rings, rings[1:]):
            m = len(lo)
            for i in range(m):
                j = (i + 1) % m
                self._add_face((lo[i], lo[j], hi[j], hi[i]), smooth=smooth, mat_idx=mat_idx, group=group)

        if cap_end and len(rings[-1]) >= 3:
            if quad_cap:
                self._cap_ring(rings[-1], sections[-1], rgb[-1] if isinstance(rgb, list) else rgb,
                               bone[-1] if isinstance(bone, list) else bone,
                               reverse=False, smooth=smooth, mat_idx=mat_idx,
                               outline=outline[-1] if isinstance(outline, list) else outline, group=group)
            else:
                self._add_face(tuple(rings[-1]), smooth=False, mat_idx=mat_idx, group=group)
        return rings

    def _cap_ring(self, ring_idx, ring_pts, tone, w, reverse=False, smooth=True,
                  mat_idx=0, outline=1.0, group=''):
        center = sum((Vector(p) for p in ring_pts), Vector((0, 0, 0))) / len(ring_pts)
        cw = w(center) if callable(w) else w
        c = self.vertex(center, tone, cw, outline)
        m = len(ring_idx)
        for i in range(m):
            j = (i + 1) % m
            tri = (ring_idx[j], ring_idx[i], c) if reverse else (ring_idx[i], ring_idx[j], c)
            self._add_face(tri, smooth=smooth, mat_idx=mat_idx, group=group)

    def rings(self, levels, rgb, bone, n=20, cap_start=True, cap_end=True,
              mat_idx=0, outline=1.0, group='', quad_cap=False):
        """level tuples are center x, y, z and two section radii."""
        sections = [[(x + rx * cos(TAU * i / n), y + ry * sin(TAU * i / n), z)
                     for i in range(n)] for x, y, z, rx, ry in levels]
        return self.loft(sections, rgb, bone, smooth=True, cap_start=cap_start,
                         cap_end=cap_end, mat_idx=mat_idx, outline=outline,
                         group=group, quad_cap=quad_cap)

    def oval(self, pos, dims, rgb, bone, n=16, steps=9, tilt=None, mat_idx=0, outline=1.0, group=''):
        axis = Euler(tilt).to_matrix() if tilt else None
        rings = []
        for j in range(steps + 1):
            lat = pi * ((j + .035) / (steps + .07) - .5)
            ring = []
            for i in range(n):
                a = TAU * i / n
                v = Vector((dims[0] * cos(lat) * cos(a), dims[1] * cos(lat) * sin(a), dims[2] * sin(lat)))
                ring.append(Vector(pos) + (axis @ v if axis else v))
            rings.append(ring)
        return self.loft(rings, rgb, bone, smooth=True, cap_start=True, cap_end=True,
                         mat_idx=mat_idx, outline=outline, group=group, quad_cap=True)

    def tube(self, a, b, r1, r2, rgb, bone, n=10, smooth=False, cap_start=True, cap_end=True,
             mat_idx=0, outline=1.0, group=''):
        a, b = Vector(a), Vector(b)
        ray = (b - a).normalized()
        basis = ray.cross(Vector((0, 0, 1)) if abs(ray.z) < .95 else Vector((0, 1, 0))).normalized()
        cross = ray.cross(basis)
        self.loft([[p + r * (basis * cos(TAU * i / n) + cross * sin(TAU * i / n))
                    for i in range(n)] for p, r in [(a, r1), (b, r2)]],
                  rgb, bone, smooth=smooth, cap_start=cap_start, cap_end=cap_end,
                  mat_idx=mat_idx, outline=outline, group=group, quad_cap=smooth)

    def line(self, points, radii, rgb, bone, n=8, smooth=False, mat_idx=0, outline=1.0, group=''):
        for a, b, r1, r2 in zip(points, points[1:], radii, radii[1:]):
            self.tube(a, b, r1, r2, rgb, bone, n, smooth=smooth, mat_idx=mat_idx, outline=outline, group=group)

    def panel(self, pts, depth, rgb, bone, mat_idx=0, outline=1.0, group=''):
        self.loft([pts, [Vector(p) + Vector(depth) for p in pts]],
                  rgb, bone, smooth=False, mat_idx=mat_idx, outline=outline, group=group)

    def ribbon(self, points, spreads, widths, rgb, bone, ridge=(0, -.015, 0),
               smooth=False, mat_idx=0, outline=1.0, group=''):
        """Lance-shaped solid with a raised central facet for hair, leaves and cloth."""
        rings = []
        for p, spread, w in zip(points, spreads, widths):
            p, v, rid = Vector(p), Vector(spread).normalized() * w, Vector(ridge)
            rings.append([p - v, p + rid, p + v, p - rid * .3])
        self.loft(rings, rgb, bone, smooth=smooth, mat_idx=mat_idx, outline=outline, group=group)

    # ---- High-Craft Stylized Modeling Primitives ----

    def sweep_tube(self, ctrl_points, radii, rgb, bone, n=14, subdiv=3,
                   cap_start=True, cap_end=True, mat_idx=0, outline=1.0, group='',
                   aspect=1.0, up_hint=None):
        """Smooth parallel-transport spline tube with continuous quads and clean pole caps."""
        pts = catmull_rom(ctrl_points, subdiv=subdiv)
        m = len(pts)
        # Interpolate radii and colors along parameter t in [0, 1]
        if isinstance(radii, (int, float)):
            r_list = [float(radii)] * m
        else:
            r_ctrl = [float(r) for r in radii]
            r_list = []
            for k in range(m):
                u = k / max(1, m - 1) * (len(r_ctrl) - 1)
                i0 = min(len(r_ctrl) - 2, int(u))
                f = u - i0
                r_list.append(r_ctrl[i0] * (1 - f) + r_ctrl[i0 + 1] * f)

        if isinstance(rgb, list):
            c_list = []
            for k in range(m):
                u = k / max(1, m - 1) * (len(rgb) - 1)
                i0 = min(len(rgb) - 2, int(u))
                c_list.append(lerp_hex(rgb[i0], rgb[i0 + 1], u - i0))
        else:
            c_list = rgb

        # Parallel transport frame to avoid twisting
        tangents = []
        for k in range(m):
            if k == 0:
                t = (pts[1] - pts[0]).normalized()
            elif k == m - 1:
                t = (pts[-1] - pts[-2]).normalized()
            else:
                t = (pts[k + 1] - pts[k - 1]).normalized()
            tangents.append(t)

        ref = Vector(up_hint) if up_hint is not None else (
            Vector((0, 0, 1)) if abs(tangents[0].z) < 0.9 else Vector((0, 1, 0))
        )
        nrm = (ref - tangents[0] * ref.dot(tangents[0])).normalized()
        binrm = tangents[0].cross(nrm).normalized()

        sections = []
        for k in range(m):
            if k > 0:
                q = tangents[k - 1].rotation_difference(tangents[k])
                nrm = (q @ nrm).normalized()
                nrm = (nrm - tangents[k] * nrm.dot(tangents[k])).normalized()
                binrm = tangents[k].cross(nrm).normalized()
            r = r_list[k]
            ring = [pts[k] + (nrm * (r * cos(TAU * i / n)) + binrm * (r * aspect * sin(TAU * i / n)))
                    for i in range(n)]
            sections.append(ring)

        return self.loft(sections, c_list, bone, smooth=True, cap_start=cap_start,
                         cap_end=cap_end, mat_idx=mat_idx, outline=outline,
                         group=group, quad_cap=True)

    def hair_lock(self, ctrl_points, widths, thicknesses, outward_dirs, colors, bone,
                  subdiv=4, mat_idx=0, outline=0.85, group='hair', tip_taper=True):
        """Sculpted smooth anime hair lock with crescent-lens cross-section and sharp converged tip."""
        pts = catmull_rom(ctrl_points, subdiv=subdiv)
        m = len(pts)
        n_ctrl = len(ctrl_points)

        def sample_scalar(arr, idx):
            u = idx / max(1, m - 1) * (len(arr) - 1)
            i0 = min(len(arr) - 2, int(u))
            f = u - i0
            return arr[i0] * (1.0 - f) + arr[i0 + 1] * f

        def sample_vec(arr, idx):
            u = idx / max(1, m - 1) * (len(arr) - 1)
            i0 = min(len(arr) - 2, int(u))
            f = u - i0
            return (Vector(arr[i0]) * (1.0 - f) + Vector(arr[i0 + 1]) * f).normalized()

        # 6-point smooth anime hair profile: left, upper-left, ridge, upper-right, right, inner-hollow
        profile_base = [
            (-1.0,  0.00),
            (-0.55, 0.72),
            ( 0.00, 1.00),
            ( 0.55, 0.72),
            ( 1.00, 0.00),
            ( 0.00, -0.32),
        ]

        rings = []
        end_idx = m - 1 if tip_taper else m
        for k in range(end_idx):
            p = pts[k]
            if k == 0:
                tang = (pts[1] - pts[0]).normalized()
            else:
                tang = (pts[min(m - 1, k + 1)] - pts[k - 1]).normalized()
            out = sample_vec(outward_dirs, k)
            out = (out - tang * out.dot(tang))
            if out.length < 1e-5:
                out = Vector((0, -1, 0))
            out.normalize()
            side = tang.cross(out).normalized()
            w = sample_scalar(widths, k)
            th = sample_scalar(thicknesses, k)
            u_c = k / max(1, m - 1) * (len(colors) - 1)
            ic = min(len(colors) - 2, int(u_c))
            tone = lerp_hex(colors[ic], colors[ic + 1], u_c - ic) if len(colors) > 1 else colors[0]
            ol = outline * (1.0 - 0.35 * (k / max(1, m - 1)))
            ring = []
            for sx, sy in profile_base:
                vp = p + side * (sx * w) + out * (sy * th)
                wb = bone(vp) if callable(bone) else bone
                ring.append(self.vertex(vp, tone, wb, ol))
            rings.append(ring)

        # Cap root cleanly
        if rings:
            root_p = pts[0]
            root_tone = colors[0]
            root_w = bone(root_p) if callable(bone) else bone
            c_root = self.vertex(root_p, root_tone, root_w, outline * 0.6)
            for i in range(6):
                j = (i + 1) % 6
                self._add_face((rings[0][j], rings[0][i], c_root), smooth=True, mat_idx=mat_idx, group=group)

        # Connect quads along lock
        for lo, hi in zip(rings, rings[1:]):
            for i in range(6):
                j = (i + 1) % 6
                self._add_face((lo[i], lo[j], hi[j], hi[i]), smooth=True, mat_idx=mat_idx, group=group)

        # Converge smoothly to sharp anime tip
        if tip_taper and rings:
            tip_p = pts[-1]
            tip_tone = colors[-1]
            tip_w = bone(tip_p) if callable(bone) else bone
            c_tip = self.vertex(tip_p, tip_tone, tip_w, outline * 0.4)
            last = rings[-1]
            for i in range(6):
                j = (i + 1) % 6
                self._add_face((last[i], last[j], c_tip), smooth=True, mat_idx=mat_idx, group=group)

    def cloth_sheet(self, grid_pts, thickness, front_rgb, back_rgb, bone,
                    mat_idx=0, edge_rgb=None, outline=1.0, group='cloth', smooth=True):
        """Build a curved, solidified 3D cloth sheet from an (rows x cols) grid of points.

        Computes smooth surface normals for each vertex and extrudes inward/outward with
        a clean thickened border rim (no flat rigid panels!).
        """
        rows = len(grid_pts)
        cols = len(grid_pts[0])
        pts = [[Vector(p) for p in row] for row in grid_pts]

        # Estimate vertex normals from grid neighbors
        normals = [[Vector((0, -1, 0)) for _ in range(cols)] for _ in range(rows)]
        for r in range(rows):
            for c in range(cols):
                du = pts[r][min(cols - 1, c + 1)] - pts[r][max(0, c - 1)]
                dv = pts[min(rows - 1, r + 1)][c] - pts[max(0, r - 1)][c]
                n = du.cross(dv)
                if n.length > 1e-7:
                    normals[r][c] = n.normalized()

        front_idx = [[0] * cols for _ in range(rows)]
        back_idx = [[0] * cols for _ in range(rows)]

        for r in range(rows):
            rv = r / max(1, rows - 1)
            f_tone = front_rgb(r, 0, rv, 0.0) if callable(front_rgb) else front_rgb
            b_tone = back_rgb(r, 0, rv, 0.0) if callable(back_rgb) else back_rgb
            for c in range(cols):
                cu = c / max(1, cols - 1)
                if callable(front_rgb):
                    f_tone = front_rgb(r, c, rv, cu)
                if callable(back_rgb):
                    b_tone = back_rgb(r, c, rv, cu)
                p = pts[r][c]
                n = normals[r][c]
                pf = p + n * (thickness * 0.5)
                pb = p - n * (thickness * 0.5)
                wf = bone(pf) if callable(bone) else bone
                wb = bone(pb) if callable(bone) else bone
                ol = outline(r, c, rv, cu) if callable(outline) else outline
                front_idx[r][c] = self.vertex(pf, f_tone, wf, ol)
                back_idx[r][c] = self.vertex(pb, b_tone, wb, ol * 0.85)

        # Front & back faces
        for r in range(rows - 1):
            for c in range(cols - 1):
                self._add_face((front_idx[r][c], front_idx[r][c + 1],
                                front_idx[r + 1][c + 1], front_idx[r + 1][c]),
                               smooth=smooth, mat_idx=mat_idx, group=group)
                self._add_face((back_idx[r][c], back_idx[r + 1][c],
                                back_idx[r + 1][c + 1], back_idx[r][c + 1]),
                               smooth=smooth, mat_idx=mat_idx, group=group)

        # Stitched rim around all 4 edges
        for c in range(cols - 1):
            # Top edge (r = 0)
            self._add_face((front_idx[0][c], back_idx[0][c], back_idx[0][c + 1], front_idx[0][c + 1]),
                           smooth=False, mat_idx=mat_idx, group=group)
            # Bottom edge (r = rows - 1)
            self._add_face((front_idx[-1][c + 1], back_idx[-1][c + 1], back_idx[-1][c], front_idx[-1][c]),
                           smooth=False, mat_idx=mat_idx, group=group)
        for r in range(rows - 1):
            # Left edge (c = 0)
            self._add_face((front_idx[r + 1][0], back_idx[r + 1][0], back_idx[r][0], front_idx[r][0]),
                           smooth=False, mat_idx=mat_idx, group=group)
            # Right edge (c = cols - 1)
            self._add_face((front_idx[r][-1], back_idx[r][-1], back_idx[r + 1][-1], front_idx[r + 1][-1]),
                           smooth=False, mat_idx=mat_idx, group=group)

    def beveled_plate(self, outline_pts, normal_vec, half_thick, bevel_inset, bevel_depth,
                      rgb, bone, edge_rgb=None, mat_idx=0, outline=1.0, group='hard'):
        """Build a chamfered/beveled hard-surface plate from a 2D-like closed polygon loop."""
        pts = [Vector(p) for p in outline_pts]
        n = Vector(normal_vec).normalized()
        center = sum(pts, Vector((0, 0, 0))) / len(pts)
        e_tone = edge_rgb if edge_rgb is not None else rgb

        def inset_loop(scale_in, offset_n):
            out = []
            for p in pts:
                d = p - center
                d_plane = d - n * d.dot(n)
                l = d_plane.length
                shrink = max(0.05, (l - scale_in) / max(l, 1e-6))
                out.append(center + d_plane * shrink + n * (d.dot(n) + offset_n))
            return out

        outer_mid_pos = inset_loop(0.0, half_thick - bevel_depth)
        outer_top = inset_loop(bevel_inset, half_thick)
        outer_mid_neg = inset_loop(0.0, -(half_thick - bevel_depth))
        outer_bot = inset_loop(bevel_inset, -half_thick)

        sections = [outer_bot, outer_mid_neg, outer_mid_pos, outer_top]
        colors = [rgb, e_tone, e_tone, rgb]
        self.loft(sections, colors, bone, smooth=False, cap_start=True, cap_end=True,
                  mat_idx=mat_idx, outline=outline, group=group, quad_cap=True)

    def build(self, name, rig, mat, uv_mode='box'):
        """Build a Blender Mesh Object attached to rig.

        `mat` may be a single Material (legacy) or a list of Materials (multi-material high-craft).
        """
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.verts, [], self.faces)
        for i in self.smooth_faces:
            if i < len(mesh.polygons):
                mesh.polygons[i].use_smooth = True
        for i, m_idx in enumerate(self.face_mats):
            if i < len(mesh.polygons):
                mesh.polygons[i].material_index = m_idx
        mesh.update()

        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()

        layer = mesh.color_attributes.new(name='Paint', type='FLOAT_COLOR', domain='POINT')
        layer.data.foreach_set('color', np.asarray(self.paint, dtype=np.float32).ravel())

        uv = mesh.uv_layers.new(name='GrainUV')
        if uv_mode == 'box':
            for poly in mesh.polygons:
                nx, ny, nz = map(abs, poly.normal)
                for index in poly.loop_indices:
                    x, y, z = mesh.vertices[mesh.loops[index].vertex_index].co
                    uv.data[index].uv = (x, y) if nz > max(nx, ny) else (y, z) if nx > ny else (x, z)
        else:
            # Initialize valid UVs; explicit face UVs preserved, remaining packed via unwrap_atlas
            for poly in mesh.polygons:
                if poly.index in self.face_uvs:
                    fuv = self.face_uvs[poly.index]
                    for k, index in enumerate(poly.loop_indices):
                        uv.data[index].uv = fuv[k % len(fuv)]
                else:
                    nx, ny, nz = map(abs, poly.normal)
                    for index in poly.loop_indices:
                        x, y, z = mesh.vertices[mesh.loops[index].vertex_index].co
                        uv.data[index].uv = (x, y) if nz > max(nx, ny) else (y, z) if nx > ny else (x, z)

        obj = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(obj)
        if isinstance(mat, (list, tuple)):
            for m in mat:
                obj.data.materials.append(m)
        else:
            obj.data.materials.append(mat)

        groups = {}
        for i, weights in enumerate(self.weights):
            for bone, amount in weights.items():
                if bone not in groups:
                    groups[bone] = obj.vertex_groups.new(name=bone)
                groups[bone].add([i], amount, 'REPLACE')

        obj.parent = rig
        mod = obj.modifiers.new('Deform', 'ARMATURE')
        mod.object = rig
        return obj


def apply_face_normal_smoothing(obj, center, radii, z_min, z_max, y_max, blend=0.72):
    """Blend sculpted face normals toward a smooth ellipsoid normal for clean anime cel shading."""
    mesh = obj.data
    cx, cy, cz = center
    rx, ry, rz = radii
    # Compute smooth vertex normals first via mesh.vertices[i].normal
    mesh.update()
    v_normals = []
    for v in mesh.vertices:
        co = v.co
        n_real = v.normal.copy()
        if z_min <= co.z <= z_max and co.y <= y_max and abs(co.x - cx) <= rx * 1.15:
            # Smooth falloff inside face zone
            n_ellip = Vector(((co.x - cx) / (rx * rx),
                              (co.y - cy) / (ry * ry),
                              (co.z - cz) / (rz * rz)))
            if n_ellip.length > 1e-6:
                n_ellip.normalize()
                # Fade out near top/bottom/sides
                fz = smoothstep(z_min, z_min + 0.03, co.z) * (1.0 - smoothstep(z_max - 0.03, z_max, co.z))
                fy = 1.0 - smoothstep(y_max - 0.04, y_max, co.y)
                t = blend * fz * fy
                n_out = n_real.lerp(n_ellip, t)
                if n_out.length > 1e-6:
                    n_out.normalize()
                v_normals.append(tuple(n_out))
                continue
        v_normals.append(tuple(n_real))
    mesh.normals_split_custom_set_from_vertices(v_normals)


def smart_unwrap_with_reserved_face(obj, face_mat_index=0, face_uv_box=(0.02, 0.56, 0.44, 0.98),
                                    angle_limit=radians(58.0), island_margin=0.008):
    """Unwrap non-face polygons cleanly into [0,1]^2 excluding the reserved high-res face UV box.

    Face polygons (material_index == face_mat_index) keep their analytical front-projected UVs
    inside `face_uv_box` for ultra-crisp 2K painted eyes/brows/blush, while all other geometry
    packs non-overlapping into the remaining atlas area (right half + bottom-left quadrant).
    """
    mesh = obj.data
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)

    # First run smart_project on ALL non-face polygons
    bpy.ops.object.mode_set(mode='EDIT')
    bm = bmesh.from_edit_mesh(mesh)
    bm.faces.ensure_lookup_table()
    uv_layer = bm.loops.layers.uv.active

    # Save exact UVs for face polygons
    saved_face_uvs = {}
    for f in bm.faces:
        if f.material_index == face_mat_index:
            saved_face_uvs[f.index] = [tuple(l[uv_layer].uv) for l in f.loops]
            f.select = False
        else:
            f.select = True

    bmesh.update_edit_mesh(mesh)
    bpy.ops.uv.smart_project(angle_limit=angle_limit, island_margin=island_margin,
                             area_weight=0.0, correct_aspect=True, scale_to_bounds=True)

    bm = bmesh.from_edit_mesh(mesh)
    bm.faces.ensure_lookup_table()
    uv_layer = bm.loops.layers.uv.active
    fx0, fy0, fx1, fy1 = face_uv_box

    # Split non-face polygons cleanly into two sub-regions outside face_uv_box:
    # Region A (right strip): u in [fx1 + 0.02, 0.99], v in [0.01, 0.99]
    # Region B (bottom-left): u in [0.01, fx1], v in [0.01, fy0 - 0.02]
    # Actually simplest & guaranteed ZERO overlap: map all non-face UVs linearly into
    # right strip if we want single pass, OR better: pack hair/weapon/body across right+bottom!
    # Let's map non-face UVs into two non-overlapping buckets by material_index so texel density stays high!
    # Wait: smart_project already packed all selected faces into [0,1]x[0,1] without overlap.
    # If we simply scale the whole [0,1]x[0,1] smart_project into [fx1+0.015, 0.99] x [0.01, 0.99],
    # OR split into 2 passes (Pass 1: outfit/body -> right strip; Pass 2: hair/skin/metal -> bottom-left),
    # BOTH regions have zero overlap and great texel density!
    # Let's do a clean 2-pass smart_project!
    bpy.ops.object.mode_set(mode='OBJECT')

    # Pass 1: Body/Fabric/Leather (mat_idx in {3, 4}) -> Right strip [0.46, 0.99] x [0.01, 0.99]
    # Pass 2: Skin/Hair/Metal/Glass (mat_idx not in {face_mat_index, 3, 4}) -> Bottom-left [0.01, 0.44] x [0.01, 0.54]
    def project_region(predicate, u0, v0, u1, v1):
        bpy.ops.object.mode_set(mode='EDIT')
        bm_r = bmesh.from_edit_mesh(mesh)
        bm_r.faces.ensure_lookup_table()
        uv_l = bm_r.loops.layers.uv.active
        count = 0
        for f in bm_r.faces:
            sel = predicate(f)
            f.select = sel
            if sel:
                count += 1
        bmesh.update_edit_mesh(mesh)
        if count > 0:
            bpy.ops.uv.smart_project(angle_limit=angle_limit, island_margin=island_margin,
                                     area_weight=0.0, correct_aspect=True, scale_to_bounds=True)
            bm_r = bmesh.from_edit_mesh(mesh)
            bm_r.faces.ensure_lookup_table()
            uv_l = bm_r.loops.layers.uv.active
            for f in bm_r.faces:
                if f.select:
                    for l in f.loops:
                        u, v = l[uv_l].uv
                        l[uv_l].uv = (u0 + u * (u1 - u0), v0 + v * (v1 - v0))
            bmesh.update_edit_mesh(mesh)
        bpy.ops.object.mode_set(mode='OBJECT')

    project_region(lambda f: f.material_index in (3, 4), fx1 + 0.015, 0.01, 0.99, 0.99)
    project_region(lambda f: f.material_index not in (face_mat_index, 3, 4), 0.01, 0.01, fx1, fy0 - 0.015)

    # Restore exact face UVs
    bpy.ops.object.mode_set(mode='EDIT')
    bm = bmesh.from_edit_mesh(mesh)
    bm.faces.ensure_lookup_table()
    uv_layer = bm.loops.layers.uv.active
    for f in bm.faces:
        if f.index in saved_face_uvs:
            uvs = saved_face_uvs[f.index]
            for k, l in enumerate(f.loops):
                l[uv_layer].uv = uvs[k]
    bmesh.update_edit_mesh(mesh)
    bpy.ops.object.mode_set(mode='OBJECT')
    obj.select_set(False)


def smart_unwrap_all(obj, angle_limit=radians(58.0), island_margin=0.008):
    """Unwrap all polygons of `obj` cleanly with zero overlap into [0.01, 0.99]^2."""
    mesh = obj.data
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(
        angle_limit=angle_limit,
        island_margin=island_margin,
        area_weight=0.0,
        correct_aspect=True,
        scale_to_bounds=True,
    )
    bm = bmesh.from_edit_mesh(mesh)
    uv_layer = bm.loops.layers.uv.active
    for f in bm.faces:
        for l in f.loops:
            u, v = l[uv_layer].uv
            l[uv_layer].uv = (0.01 + u * 0.98, 0.01 + v * 0.98)
    bmesh.update_edit_mesh(mesh)
    bpy.ops.object.mode_set(mode='OBJECT')
    obj.select_set(False)


def finalize_stylized_mesh(obj, mat_specs, size=1024, ao_samples=16, name_prefix='Creature',
                           angle_limit=radians(58.0), island_margin=0.008):
    """Unwrap, Cycles-bake Albedo + AO + ORM atlas, assign stylized multi-materials in-place.

    `mat_specs` is a list of `(name, roughness, metallic, specular, double_sided)` tuples.
    Returns `(albedo_img, orm_img, final_mats)`.
    """
    dummy_mats = [m for m in obj.data.materials if m is not None]
    mat_params = {i: {'roughness': r, 'metallic': m} for i, (_, r, m, _, _) in enumerate(mat_specs)}
    smart_unwrap_all(obj, angle_limit=angle_limit, island_margin=island_margin)
    albedo_img, orm_img = bake_ao_and_albedo_atlas(
        [obj], size=size, ao_samples=ao_samples,
        face_paint_fn=None, mat_params=mat_params, name_prefix=name_prefix,
    )
    final_mats = []
    for name, rough, metal, spec, ds in mat_specs:
        final_mats.append(stylized_material(
            name, albedo_img, orm_img=orm_img,
            roughness=rough, metallic=metal, specular=spec,
            use_vertex_color=False, double_sided=ds,
        ))
    saved_indices = [p.material_index for p in obj.data.polygons]
    while len(obj.data.materials) < len(final_mats):
        obj.data.materials.append(None)
    for i, m in enumerate(final_mats):
        obj.data.materials[i] = m
    for p, mi in zip(obj.data.polygons, saved_indices):
        p.material_index = mi
    clear_paint_rgb_keep_alpha(obj)
    for dm in dummy_mats:
        if dm.users == 0:
            bpy.data.materials.remove(dm)
    return albedo_img, orm_img, final_mats


MAT_C_MATTE = 0
MAT_C_HAIR = 1
MAT_C_LEATHER = 2
MAT_C_METAL = 3
MAT_C_GLASS = 4


def creature_mat_specs(prefix):
    """Standard 5-slot stylized material spec list for monsters (maps cleanly in character_ink.gd)."""
    return [
        (f'{prefix}_Fabric',  0.82, 0.00, 0.24, False),  # 0: fur / bark / moss / matte body
        (f'{prefix}_Hair',    0.46, 0.00, 0.50, False),  # 1: mane / foliage / fur tufts
        (f'{prefix}_Leather', 0.44, 0.00, 0.46, False),  # 2: chitin / wood / horn / hoof / cap
        (f'{prefix}_Metal',   0.25, 0.85, 0.74, False),  # 3: iron / brass / gold / stinger
        (f'{prefix}_Glass',   0.10, 0.12, 0.92, False),  # 4: glossy eyes / wings / amber core
    ]


def placeholder_mats(mat_specs):
    return [bpy.data.materials.new(f'_Init_{name}') for name, *_ in mat_specs]


def bake_ao_and_albedo_atlas(objs, size=2048, ao_samples=24, face_paint_fn=None,
                             mat_params=None, name_prefix='Hero'):
    """Bake real Cycles Ambient Occlusion + Vertex Paint Albedo + Material ORM into 2048² PNGs.

    Returns (albedo_img, orm_img) packed inside the .blend file.
    """
    scene = bpy.context.scene
    prev_engine = scene.render.engine
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = ao_samples
    scene.cycles.use_denoising = False

    # Create temporary linear float baking images for exact Cycles color math
    ao_img = bpy.data.images.new(f'{name_prefix}_AO_Bake', width=size, height=size, alpha=False, float_buffer=True)
    albedo_bake = bpy.data.images.new(f'{name_prefix}_Albedo_Bake', width=size, height=size, alpha=False, float_buffer=True)
    mat_id_bake = bpy.data.images.new(f'{name_prefix}_MatID_Bake', width=size, height=size, alpha=False, float_buffer=True)
    ao_img.colorspace_settings.name = 'Non-Color'
    mat_id_bake.colorspace_settings.name = 'Non-Color'

    # Setup temporary emit/AO baking materials for each object
    saved_mats = {}
    temp_mats = []

    def make_bake_mat(m_idx, target_img, mode='albedo'):
        m = bpy.data.materials.new(f'_Bake_{mode}_{m_idx}')
        m.use_nodes = True
        nodes, links = m.node_tree.nodes, m.node_tree.links
        nodes.clear()
        out = nodes.new('ShaderNodeOutputMaterial')
        emit = nodes.new('ShaderNodeEmission')
        img_node = nodes.new('ShaderNodeTexImage')
        img_node.image = target_img
        nodes.active = img_node
        if mode == 'albedo':
            vcol = nodes.new('ShaderNodeVertexColor')
            vcol.layer_name = 'Paint'
            links.new(vcol.outputs['Color'], emit.inputs['Color'])
        elif mode == 'mat_id':
            # Encode roughness (G) and metallic (B) from mat_params[m_idx]
            p = (mat_params or {}).get(m_idx, {'roughness': 0.72, 'metallic': 0.0})
            emit.inputs['Color'].default_value = (1.0, float(p['roughness']), float(p['metallic']), 1.0)
        links.new(emit.outputs['Emission'], out.inputs['Surface'])
        temp_mats.append(m)
        return m

    for obj in objs:
        saved_mats[obj.name] = (
            list(obj.data.materials),
            [p.material_index for p in obj.data.polygons],
        )

    # Helper to run bake across objs WITHOUT losing per-polygon material_index!
    def run_bake(bake_type, target_img, mode):
        bpy.ops.object.select_all(action='DESELECT')
        for obj in objs:
            orig_mats, orig_indices = saved_mats[obj.name]
            n_slots = max(1, len(orig_mats))
            while len(obj.data.materials) < n_slots:
                obj.data.materials.append(None)
            for mi in range(n_slots):
                obj.data.materials[mi] = make_bake_mat(mi, target_img, mode=mode)
            for p, mi in zip(obj.data.polygons, orig_indices):
                p.material_index = mi
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        scene.render.bake.use_clear = True
        scene.render.bake.margin = 10
        scene.render.bake.margin_type = 'EXTEND'
        if bake_type == 'AO':
            scene.cycles.samples = ao_samples
            bpy.ops.object.bake(type='AO')
        else:
            scene.cycles.samples = 1
            bpy.ops.object.bake(type='EMIT')

    run_bake('EMIT', albedo_bake, 'albedo')
    run_bake('EMIT', mat_id_bake, 'mat_id')
    run_bake('AO', ao_img, 'albedo')

    # Restore original materials & per-polygon material indices cleanly
    for obj in objs:
        orig_mats, orig_indices = saved_mats[obj.name]
        for mi, m in enumerate(orig_mats):
            obj.data.materials[mi] = m
        for p, mi in zip(obj.data.polygons, orig_indices):
            p.material_index = mi
    for m in temp_mats:
        bpy.data.materials.remove(m)
    scene.render.engine = prev_engine

    # Composite in numpy (sRGB-aware) + optional high-res 2D face painting via Pillow!
    alb_px = np.empty(size * size * 4, dtype=np.float32)
    albedo_bake.pixels.foreach_get(alb_px)
    alb_px = alb_px.reshape((size, size, 4))

    ao_px = np.empty(size * size * 4, dtype=np.float32)
    ao_img.pixels.foreach_get(ao_px)
    ao_val = np.clip(ao_px.reshape((size, size, 4))[:, :, 0], 0.0, 1.0)

    mid_px = np.empty(size * size * 4, dtype=np.float32)
    mat_id_bake.pixels.foreach_get(mid_px)
    mid_px = mid_px.reshape((size, size, 4))

    # Add subtle painterly canvas/brush micro-variation (very gentle, preserves cel cleanliness)
    yy, xx = np.mgrid[0:size, 0:size]
    grain = 1.0 + 0.012 * np.sin(xx * (pi / 6.0)) * np.cos(yy * (pi / 10.0))

    # Gentle warm-cool AO cavity shading baked subtly into Albedo (28% strength)
    # Full AO also stored in ORM.R so Godot shader can use it cleanly for cel shadow bias!
    ao_soft = np.clip(0.55 + 0.45 * (ao_val ** 0.85), 0.55, 1.0)
    # Slightly warmer/richer darks in AO crevices (prevents muddy gray!)
    alb_rgb = alb_px[:, :, :3].copy()
    ao_tint = np.stack([
        0.72 + 0.28 * ao_soft,
        0.65 + 0.35 * ao_soft,
        0.70 + 0.30 * ao_soft,
    ], axis=-1)
    alb_rgb = np.clip(alb_rgb * ao_tint * grain[:, :, None], 0.0, 1.0)

    # Convert linear baked albedo -> sRGB [0..255] for crisp Pillow overlay if face_paint_fn given
    def lin_to_srgb(arr):
        return np.where(arr <= 0.0031308, arr * 12.92, 1.055 * np.power(np.clip(arr, 1e-7, 1.0), 1.0 / 2.4) - 0.055)

    def srgb_to_lin(arr):
        return np.where(arr <= 0.04045, arr / 12.92, np.power(np.clip((arr + 0.055) / 1.055, 0.0, 1.0), 2.4))

    if face_paint_fn is not None:
        # Pass top-down sRGB float32 [0..1] array (H, W, 3) to pure-NumPy painter (zero PIL dependency!)
        srgb_top = np.clip(lin_to_srgb(alb_rgb), 0.0, 1.0)[::-1, :, :].copy()
        face_paint_fn(srgb_top, size)
        alb_rgb = srgb_to_lin(np.clip(srgb_top[::-1, :, :], 0.0, 1.0))

    # Final packed Albedo image (Blender expects linear float or sRGB depending on colorspace;
    # Blender Image.pixels stores sRGB values when colorspace is sRGB! Let's store sRGB!)
    final_alb = np.ones((size, size, 4), dtype=np.float32)
    final_alb[:, :, :3] = np.clip(lin_to_srgb(alb_rgb), 0.0, 1.0)

    albedo_out = bpy.data.images.new(f'{name_prefix}_Albedo', width=size, height=size, alpha=False)
    albedo_out.colorspace_settings.name = 'sRGB'
    albedo_out.pixels.foreach_set(final_alb.ravel())
    albedo_out.pack()

    # Final packed ORM image (Non-Color: R=AO, G=Roughness, B=Metallic)
    final_orm = np.ones((size, size, 4), dtype=np.float32)
    final_orm[:, :, 0] = ao_val
    final_orm[:, :, 1] = np.clip(mid_px[:, :, 1], 0.08, 0.96)
    final_orm[:, :, 2] = np.clip(mid_px[:, :, 2], 0.0, 1.0)

    orm_out = bpy.data.images.new(f'{name_prefix}_ORM', width=size, height=size, alpha=False)
    orm_out.colorspace_settings.name = 'Non-Color'
    orm_out.pixels.foreach_set(final_orm.ravel())
    orm_out.pack()

    # Clean up temporary images
    for img in (ao_img, albedo_bake, mat_id_bake):
        bpy.data.images.remove(img)

    return albedo_out, orm_out


def clear_paint_rgb_keep_alpha(obj):
    """Set vertex color RGB to white (1,1,1) while preserving alpha (outline weight)."""
    layer = obj.data.color_attributes.get('Paint')
    if layer is None:
        return
    n = len(layer.data)
    buf = np.empty(n * 4, dtype=np.float32)
    layer.data.foreach_get('color', buf)
    buf = buf.reshape((n, 4))
    buf[:, :3] = 1.0
    layer.data.foreach_set('color', buf.ravel())
    obj.data.update()


def armature(name, bones):
    data = bpy.data.armatures.new(name)
    rig = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for bname, head, tail, parent in bones:
        b = data.edit_bones.new(bname)
        b.head, b.tail = head, tail
        if parent:
            b.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    for b in rig.pose.bones:
        b.rotation_mode = 'QUATERNION'
    rig.rotation_euler[2] = pi  # authors look along -Y; Godot actors look along -Z
    return rig


def action(rig, name, keyed_poses):
    bpy.context.scene.frame_set(1)
    if rig.animation_data is None:
        rig.animation_data_create()
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    tracked = set().union(*(pose.keys() for _, pose in keyed_poses))
    previous = {}
    for frame, pose in keyed_poses:
        for key in tracked:
            if key not in rig.pose.bones:
                continue
            b = rig.pose.bones[key]
            values = pose.get(key, (0, 0, 0))
            rest = b.bone.matrix_local.to_quaternion()
            rotation = Euler([radians(x) for x in values[:3]], 'XYZ').to_quaternion()
            q = rest.inverted() @ rotation @ rest
            if key in previous:
                q.make_compatible(previous[key])
            previous[key] = q.copy()
            b.rotation_quaternion = q
            b.keyframe_insert(data_path='rotation_quaternion', frame=frame, group=key)
            if any(len(p.get(key, ())) > 3 for _, p in keyed_poses):
                b.location = rest.inverted() @ Vector(values[3:] if len(values) > 3 else (0, 0, 0))
                b.keyframe_insert(data_path='location', frame=frame, group=key)
    rig.animation_data.action = None
    for b in rig.pose.bones:
        b.location = (0, 0, 0)
        b.rotation_quaternion = (1, 0, 0, 0)
    return act


def save(name, rig):
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE / (name + '.blend')), compress=True)
    bpy.ops.export_scene.gltf(
        filepath=str(MODEL_DIR / (name + '.glb')),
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
