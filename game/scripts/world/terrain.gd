extends RefCounted

const Painter = preload("res://scripts/world/scenery_mesh.gd")
const GROUND = preload("res://scripts/world/landscape.gdshader")
const WATER = preload("res://scripts/world/water.gdshader")
const CollisionSurface = preload("res://scripts/world/collision_surface.gd")
const HEIGHT = preload("res://scripts/world/height.gd")
const Layout = preload("res://scripts/world/field_layout.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const PALETTES = [
	["84995f", "a7b77a", "c2c98b", "d1b58b", "e0c79a", "b09c71"],
	["7d995a", "9daf6a", "c4be81", "b8a37b", "cfb789", "a5996e"],
	["d2aa72", "e6c38a", "f8dba1", "d9a577", "e5b789", "c7966e"],
	["69766d", "879181", "a0a892", "a59685", "b2a393", "817c72"],
	["68917b", "8da384", "b0b89a", "a59f79", "b7ae85", "7d8d72"],
	["c3d8dc", "e9ede1", "fbf6dd", "adbfbe", "c7d4cd", "a9bbc1"],
	["6e615c", "8b7668", "b18b70", "a07b65", "b38c70", "796b62"]]
var g: Painter
var colors: Array
var region: int
var tracks: Image
var _track_buf := PackedByteArray()
var road_texture: ImageTexture
var bounds: Rect2
var texture_bounds := Rect2(-24, -24, 48, 48)
var layout: Layout


func _init(painter: Painter, area: int) -> void:
	g = painter
	region = area
	colors = PALETTES[region + 1]
	if region >= 0:
		layout = Layout.new(region)
		_track_buf.resize(1024 * 1024)
		texture_bounds = Rect2(-264, -232, 528, 464)
	else:
		_track_buf.resize(1024 * 1024)
		texture_bounds = VillageLayout.TEXTURE_BOUNDS


func ribbon(points: PackedVector2Array, width: float, color: String, y: float, edge_variation := 0.06) -> void:
	var left := PackedVector3Array()
	var right := PackedVector3Array()
	for i in points.size() - 1:
		var b := points[i]
		var c := points[i + 1]
		var seg := c - b
		if seg.length_squared() < 1e-6:
			continue
		var dir := seg.normalized()
		var normal := dir.orthogonal()
		var steps := maxi(1, ceili(seg.length() / 1.25))
		for j in steps + int(i == points.size() - 2):
			var t := float(j) / float(steps)
			var s := b.lerp(c, t)
			var variance := 1.0 + edge_variation * sin(s.x * 2.7 + s.y)
			var l := s - normal * width * 0.5 * variance
			var r := s + normal * width * 0.5 * (2.0 - variance)
			left.append(Vector3(l.x, HEIGHT.altitude(l, region) + y, l.y))
			right.append(Vector3(r.x, HEIGHT.altitude(r, region) + y, r.y))
	for i in left.size() - 1:
		g.quad(left[i], right[i], right[i + 1], left[i + 1], Vector3.UP, g.clr(color))


func path(points: PackedVector2Array, width: float) -> void:
	var step_dist := 0.65 if region >= 0 else 0.30
	for i in points.size() - 1:
		var a := points[maxi(0, i - 1)]
		var b := points[i]
		var c := points[i + 1]
		var d := points[mini(points.size() - 1, i + 2)]
		var steps := maxi(2, ceili(b.distance_to(c) / step_dist))
		for j in steps + int(i == points.size() - 2):
			var point := b.cubic_interpolate(c, a, d, float(j) / steps)
			stamp(point, Vector2.ONE * width * 0.5)


func stamp(at: Vector2, half_size: Vector2) -> void:
	const W := 1024
	const H := 1024
	var density := Vector2(float(W), float(H)) / texture_bounds.size
	var center := (at - texture_bounds.position) * density
	var extent := half_size * density
	var lo := Vector2i((center - extent).floor()).clamp(Vector2i.ZERO, Vector2i(W - 1, H - 1))
	var hi := Vector2i((center + extent).ceil()).clamp(Vector2i.ZERO, Vector2i(W - 1, H - 1))
	var inv_ex := 1.0 / extent.x
	var inv_ey := 1.0 / extent.y
	for row in range(lo.y, hi.y + 1):
		var dy := (float(row) - center.y) * inv_ey
		var dy2 := dy * dy
		var row_off := row * W
		for col in range(lo.x, hi.x + 1):
			var dx := (float(col) - center.x) * inv_ex
			var dist := dx * dx + dy2
			if dist >= 1.0:
				continue
			var amount := clampf((1.0 - sqrt(dist)) * 0.98 / 0.18, 0.0, 1.0)
			var byte_val := clampi(int(round(amount * 255.0)), 0, 255)
			var idx := row_off + col
			if byte_val > _track_buf[idx]:
				_track_buf[idx] = byte_val


func generate() -> void:
	var material := ShaderMaterial.new()
	material.shader = GROUND
	material.set_shader_parameter("shade", Color(colors[0]))
	material.set_shader_parameter("light_ink", Color(colors[1]))
	material.set_shader_parameter("grass_tip", Color(colors[2]))
	material.set_shader_parameter("dust", Color(colors[3]))
	material.set_shader_parameter("dust_tip", Color(colors[4]))
	material.set_shader_parameter("biome", region)
	material.set_shader_parameter("track_extent", texture_bounds.size)
	g.at(Vector3.ZERO)
	if region == -1:
		var plane := PlaneMesh.new()
		plane.size = Vector2(180, 160)
		plane.material = material
		var land := MeshInstance3D.new()
		land.mesh = plane
		land.name = "Terrain"
		g.node.add_child(land)
		g.solid(Vector3(0, -0.30, 0), Vector3(180, 0.6, 160))
	else:
		# 중앙 보행 영역(512x448) 아래 중복 오버드로우를 피하기 위해 외곽 테두리 4띠만 배치한다.
		var skirt := Node3D.new()
		skirt.name = "Terrain"
		g.node.add_child(skirt)
		var strips := [
			[Vector2(660, 72), Vector3(0, -0.08, -260)],
			[Vector2(660, 72), Vector3(0, -0.08, 260)],
			[Vector2(74, 448), Vector3(-293, -0.08, 0)],
			[Vector2(74, 448), Vector3(293, -0.08, 0)],
		]
		var skirt_idx := 0
		for entry in strips:
			var sp := PlaneMesh.new()
			sp.size = entry[0]
			sp.center_offset = entry[1]
			sp.material = material
			var sm := MeshInstance3D.new()
			sm.name = "TerrainSkirt%d" % skirt_idx
			sm.mesh = sp
			sm.position = Vector3.ZERO
			sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			skirt.add_child(sm)
			skirt_idx += 1
		field_surface(material)
	bounds = VillageLayout.BOUNDS if region < 0 else Layout.BOUNDS
	var xlimit := bounds.size.x * 0.5
	var zlimit := bounds.size.y * 0.5
	var wall_y := 1.6 if region < 0 else 4.5
	var wall_height := 3.3 if region < 0 else 10.0
	g.frame = Transform3D.IDENTITY
	for side: float in [-1.0, 1.0]:
		g.solid(Vector3(side * (xlimit + 0.35), wall_y, 0), Vector3(0.7, wall_height, zlimit * 2 + 1.4)).set_meta("boundary_wall", true)
		g.solid(Vector3(0, wall_y, side * (zlimit + 0.35)), Vector3(xlimit * 2, wall_height, 0.7)).set_meta("boundary_wall", true)
	distant_ridges()
	g.at(Vector3.ZERO)
	if region == -1:
		village_ground()
	else:
		field_ground()
		waterways()
	tracks = Image.create_from_data(1024, 1024, false, Image.FORMAT_L8, _track_buf)
	tracks.generate_mipmaps()
	road_texture = ImageTexture.create_from_image(tracks)
	material.set_shader_parameter("tracks", road_texture)


func field_surface(material: ShaderMaterial) -> void:
	# 메시와 물리 지형은 동일한 2.0m 격자 표본을 사용한다. 시각 메시는 16셀(32m) 청크로 분할한다.
	const STEP := HEIGHT.CELL_SIZE
	const GX := HEIGHT.GRID_HALF_X
	const GZ := HEIGHT.GRID_HALF_Z
	const COUNT := HEIGHT.WIDTH
	const CHUNK := 16
	var heights := HEIGHT.samples(region).heights
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	points.resize(COUNT * HEIGHT.DEPTH)
	normals.resize(COUNT * HEIGHT.DEPTH)
	indices.resize((COUNT - 1) * (HEIGHT.DEPTH - 1) * 6)
	var idx_cursor := 0
	for row in HEIGHT.DEPTH:
		var wz := float((row - GZ) * STEP)
		var row_off := row * COUNT
		var ru := maxi(0, row - 1)
		var rd := mini(HEIGHT.DEPTH - 1, row + 1)
		var dz_span := float(rd - ru) * STEP
		var ru_off := ru * COUNT
		var rd_off := rd * COUNT
		for col in COUNT:
			var wx := float((col - GX) * STEP)
			var gi := row_off + col
			var h := heights[gi]
			points[gi] = Vector3(wx, h, wz)
			var cl := maxi(0, col - 1)
			var cr := mini(COUNT - 1, col + 1)
			var dx_span := float(cr - cl) * STEP
			var dx := heights[row_off + cr] - heights[row_off + cl]
			var dz := heights[rd_off + col] - heights[ru_off + col]
			normals[gi] = Vector3(-dx / dx_span, 1.0, -dz / dz_span).normalized()
			if col < COUNT - 1 and row < HEIGHT.DEPTH - 1:
				indices[idx_cursor] = gi
				indices[idx_cursor + 1] = gi + 1
				indices[idx_cursor + 2] = gi + COUNT
				indices[idx_cursor + 3] = gi + 1
				indices[idx_cursor + 4] = gi + COUNT + 1
				indices[idx_cursor + 5] = gi + COUNT
				idx_cursor += 6
	var full_arrays: Array = []
	full_arrays.resize(Mesh.ARRAY_MAX)
	full_arrays[Mesh.ARRAY_VERTEX] = points
	full_arrays[Mesh.ARRAY_NORMAL] = normals
	full_arrays[Mesh.ARRAY_INDEX] = indices
	var full_mesh := ArrayMesh.new()
	full_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, full_arrays)
	CollisionSurface.add_to(g.node, full_mesh, region)
	var ridge_root := Node3D.new()
	ridge_root.name = "WalkableRidge"
	g.node.add_child(ridge_root)
	var rz := 0
	while rz < HEIGHT.DEPTH - 1:
		var rz_end := mini(HEIGHT.DEPTH - 1, rz + CHUNK)
		var rx := 0
		while rx < COUNT - 1:
			var rx_end := mini(COUNT - 1, rx + CHUNK)
			var w := rx_end - rx + 1
			var ch := rz_end - rz + 1
			var c_pts := PackedVector3Array()
			var c_nrm := PackedVector3Array()
			var c_idx := PackedInt32Array()
			c_pts.resize(w * ch)
			c_nrm.resize(w * ch)
			c_idx.resize((w - 1) * (ch - 1) * 6)
			var v_cursor := 0
			for r in range(rz, rz_end + 1):
				var row_off := r * COUNT
				for c in range(rx, rx_end + 1):
					var gi := row_off + c
					c_pts[v_cursor] = points[gi]
					c_nrm[v_cursor] = normals[gi]
					v_cursor += 1
			var ci_cursor := 0
			for lr in range(ch - 1):
				for lc in range(w - 1):
					var i := lr * w + lc
					c_idx[ci_cursor] = i
					c_idx[ci_cursor + 1] = i + 1
					c_idx[ci_cursor + 2] = i + w
					c_idx[ci_cursor + 3] = i + 1
					c_idx[ci_cursor + 4] = i + w + 1
					c_idx[ci_cursor + 5] = i + w
					ci_cursor += 6
			var ca := []
			ca.resize(Mesh.ARRAY_MAX)
			ca[Mesh.ARRAY_VERTEX] = c_pts
			ca[Mesh.ARRAY_NORMAL] = c_nrm
			ca[Mesh.ARRAY_INDEX] = c_idx
			var cm := ArrayMesh.new()
			cm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ca)
			cm.surface_set_material(0, material)
			var mi := MeshInstance3D.new()
			mi.mesh = cm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 76.0
			mi.visibility_range_end_margin = 8.0
			ridge_root.add_child(mi)
			rx = rx_end
		rz = rz_end


func distant_ridges() -> void:
	var shades := ["849b89", "819b8b", "bb987a", "839691", "78998d", "8ba8b4", "8f7770"]
	var cap_colors := ["d9e3d4", "b8c6ad", "e2bc89", "acb8a8", "9fb7a7", "eef1e6", "bf9279"]
	var total := 24 if region < 0 else 36
	for i in total:
		var p: Vector3
		if region < 0:
			p = Vector3(-78 + i % 12 * 14.2 + g.rng.randf_range(-2.5, 2.5), 0, -52 - float(i / 12) * 10.5 + g.rng.randf_range(-2.0, 2.0))
		else:
			var band := i / 18
			var col := i % 18
			p = Vector3(-310 + col * 36.5 + g.rng.randf_range(-8.0, 8.0), 0, -252 - band * 26.0 + g.rng.randf_range(-6.0, 6.0))
		var h := (g.rng.randf_range(3.4, 9.1) + (2.2 if i >= total / 2 else 0.0)) * (1.45 if region < 0 else 1.85)
		var r := g.rng.randf_range(4.5, 7.8) * (1.65 if region < 0 else 2.4)
		g.at(p, g.rng.randf() * TAU)
		var top := Vector3(g.rng.randf_range(-1.2, 1.2), h, 0)
		var base := PackedVector3Array()
		var snow := PackedVector3Array()
		for j in 9:
			var a := TAU * j / 9
			var foot := Vector3(cos(a) * r * g.rng.randf_range(0.88, 1.12), -0.2, sin(a) * r * 0.83)
			base.append(foot)
			snow.append(top.lerp(foot, g.rng.randf_range(0.17, 0.43)))
		for j in 9:
			var k := (j + 1) % 9
			g.quad(base[j], base[k], snow[k], snow[j], Vector3.UP, g.tint(shades[region + 1], 1.0 + 0.07 * sin(j)))
			g.tri(top, snow[j], snow[k], Vector3.UP, g.tint(cap_colors[region + 1], 1.0 + 0.045 * sin(j)))


func village_ground() -> void:
	stamp(Vector2(0.0, 0.5), Vector2(11.5, 9.0))
	for road: PackedVector2Array in VillageLayout.roads():
		path(road, 3.0)
	var center := Vector3(VillageLayout.FOUNTAIN_POS.x, 0.04, VillageLayout.FOUNTAIN_POS.y)
	g.at(Vector3.ZERO)
	g.patch(center.x, center.z, 4.4, 4.4, "aa987b", 0.026, 36, 0.008)
	var stones := ["cebb9c", "d1bf9c", "d8c6a6", "c8b89b", "d9c4a4", "decbac"]
	for row in 3:
		var r0 := 2.0 + row * 0.78
		var r1 := r0 + 0.75
		var count := 16 + row * 8
		for i in count:
			var a := TAU * (i + (0.45 if row % 2 else 0.1)) / count
			var b := a + TAU / count - 0.020 / r1
			var v := Vector3(cos(a), 0, sin(a))
			var w := Vector3(cos(b), 0, sin(b))
			g.quad(center + v * r0, center + w * r0, center + w * r1, center + v * r1, Vector3.UP, g.clr(stones[g.rng.randi() % stones.size()]))
	g.ring(center + Vector3.UP * 0.004, Vector3.UP, 4.35, 0.09, "ecdaa9", 40)
	g.ring(center + Vector3.UP * 0.005, Vector3.UP, 2.8, 0.05, "b29974", 36)
	# 동쪽 시냇물(개울) 수면 메시 및 자갈 기슭 (water.gdshader는 정점 COLOR.rgb를 사용)
	var brook_mat := ShaderMaterial.new()
	brook_mat.shader = WATER
	brook_mat.set_shader_parameter("flow_speed", 1.1)
	var brook_tint := Color("#6db3b8")
	var b_verts := PackedVector3Array()
	var b_norms := PackedVector3Array()
	var b_cols := PackedColorArray()
	var b_uvs := PackedVector2Array()
	var b_idx := PackedInt32Array()
	var steps := 64
	for i in steps + 1:
		var t := float(i) / float(steps)
		var z := lerpf(-78.0, 78.0, t)
		var cx := VillageLayout.brook_center_x(z)
		var hw := VillageLayout.BROOK_HALF_W + 0.25 * cos(z * 0.14)
		b_verts.append(Vector3(cx - hw, 0.035, z))
		b_verts.append(Vector3(cx + hw, 0.035, z))
		b_norms.append(Vector3.UP)
		b_norms.append(Vector3.UP)
		b_cols.append(brook_tint)
		b_cols.append(brook_tint)
		b_uvs.append(Vector2(0.0, t * 14.0))
		b_uvs.append(Vector2(1.0, t * 14.0))
		if z >= -52.0 and z <= 56.0:
			g.patch(cx - hw - 0.35, z, 0.65, 1.35, "b7aa8e", 0.018, 6, 0.18)
			g.patch(cx + hw + 0.35, z, 0.65, 1.35, "b7aa8e", 0.018, 6, 0.18)
		if i < steps:
			var j := i * 2
			b_idx.append_array(PackedInt32Array([j, j + 1, j + 2, j + 1, j + 3, j + 2]))
	var b_arr := []
	b_arr.resize(Mesh.ARRAY_MAX)
	b_arr[Mesh.ARRAY_VERTEX] = b_verts
	b_arr[Mesh.ARRAY_NORMAL] = b_norms
	b_arr[Mesh.ARRAY_COLOR] = b_cols
	b_arr[Mesh.ARRAY_TEX_UV] = b_uvs
	b_arr[Mesh.ARRAY_INDEX] = b_idx
	var b_mesh := ArrayMesh.new()
	b_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b_arr)
	b_mesh.surface_set_material(0, brook_mat)
	var b_inst := MeshInstance3D.new()
	b_inst.name = "VillageBrook"
	b_inst.mesh = b_mesh
	b_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.node.add_child(b_inst)
	for j in 240:
		var x := g.rng.randf_range(-20, 22)
		var z := g.rng.randf_range(-12, 16)
		if Vector2(x - center.x, z - center.z).length() > 4.6 and (x * x / 180.0 + z * z / 120.0) < 0.96:
			g.patch(x, z, g.rng.randf_range(0.06, 0.15), 0.04, "c5ad8c", 0.039, 5, 0.16)


func field_ground() -> void:
	var tier_widths := [4.2, 3.0, 2.1]
	for i in layout.routes.size():
		var tier := int(layout.route_tiers[i]) if i < layout.route_tiers.size() else 1
		path(layout.routes[i], tier_widths[clampi(tier, 0, 2)])
	stamp(Layout.ENTRY, Vector2(5.2, 4.6))
	stamp(Layout.ARENAS[region], Vector2(9.0, 8.2))
	for landmark in layout.landmarks:
		stamp(landmark.pos, Vector2(4.6, 4.0))
	for cache in layout.caches:
		stamp(cache.pos, Vector2(4.8, 4.4))
	for wp in layout.waypoints:
		stamp(wp.pos, Vector2(3.4, 3.2))
	for j in 900:
		var p := Vector2(g.rng.randf_range(-252, 252), g.rng.randf_range(-220, 220))
		g.at(Vector3(p.x, 0, p.y))
		var s := g.rng.randf_range(0.06, 0.22)
		g.patch(0, 0, s * 1.23, s * 0.55, colors[5], 0.034, 5, 0.28)


func _build_river_surface(water: Dictionary, color: String, y: float, extra_width: float) -> void:
	var holder := Node3D.new()
	holder.name = "Water_" + water.id.replace(":", "_")
	holder.set_meta("surface_kind", water.kind)
	g.node.add_child(holder)
	var fluid := Painter.new(holder, 91)
	fluid.opaque.shader = WATER
	fluid.opaque.set_shader_parameter("flow_speed", 1.0)
	fluid.at(Vector3.ZERO)
	var col := fluid.clr(color)
	var step := 4.0
	var z := -232.0
	while z < 231.99:
		var z2 := minf(232.0, z + step)
		var cx0 := Layout.river_center_x(region, z)
		var hw0 := Layout.river_half_width(region, z) + extra_width
		var cx1 := Layout.river_center_x(region, z2)
		var hw1 := Layout.river_half_width(region, z2) + extra_width
		for s in 2:
			var t0 := -1.0 + float(s)
			var t1 := t0 + 1.0
			var p00 := Vector2(cx0 + t0 * hw0, z)
			var p10 := Vector2(cx0 + t1 * hw0, z)
			var p11 := Vector2(cx1 + t1 * hw1, z2)
			var p01 := Vector2(cx1 + t0 * hw1, z2)
			fluid.quad(
				Vector3(p00.x, HEIGHT.altitude(p00, region) + y, p00.y),
				Vector3(p10.x, HEIGHT.altitude(p10, region) + y, p10.y),
				Vector3(p11.x, HEIGHT.altitude(p11, region) + y, p11.y),
				Vector3(p01.x, HEIGHT.altitude(p01, region) + y, p01.y),
				Vector3.UP, col)
		z = z2
	fluid.finish()
	for part: MeshInstance3D in holder.get_children():
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_pond_surface(water: Dictionary, color: String, y: float) -> void:
	var holder := Node3D.new()
	holder.name = "Water_" + water.id.replace(":", "_")
	holder.set_meta("surface_kind", water.kind)
	g.node.add_child(holder)
	var fluid := Painter.new(holder, 91)
	fluid.opaque.shader = WATER
	fluid.opaque.set_shader_parameter("flow_speed", 0.25 if water.kind == "swamp" else 0.7)
	fluid.at(Vector3.ZERO)
	var col := fluid.clr(color)
	var center: Vector2 = water.center
	var c3 := Vector3(center.x, HEIGHT.altitude(center, region) + y, center.y)
	var poly: PackedVector2Array = water.polygon
	var n := poly.size()
	for i in n:
		var p0 := poly[i]
		var p1 := poly[(i + 1) % n]
		var m0 := center.lerp(p0, 0.55)
		var m1 := center.lerp(p1, 0.55)
		var m0_3 := Vector3(m0.x, HEIGHT.altitude(m0, region) + y, m0.y)
		var m1_3 := Vector3(m1.x, HEIGHT.altitude(m1, region) + y, m1.y)
		var p0_3 := Vector3(p0.x, HEIGHT.altitude(p0, region) + y, p0.y)
		var p1_3 := Vector3(p1.x, HEIGHT.altitude(p1, region) + y, p1.y)
		fluid.tri(c3, m0_3, m1_3, Vector3.UP, col)
		fluid.quad(m0_3, p0_3, p1_3, m1_3, Vector3.UP, col)
	fluid.finish()
	for part: MeshInstance3D in holder.get_children():
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func waterways() -> void:
	for water in layout.waters:
		var color := "607b6a" if water.kind == "swamp" else ("376f79" if water.kind == "deep" else "8bb6a6")
		if region == 1:
			color = "507f81" if water.kind == "deep" else "a4ba9d"
		if region == 4:
			color = "548caa" if water.kind == "deep" else "b4d9db"
		if region == 5:
			color = "466965" if water.kind == "deep" else "b4a27d"
		var y := 0.052 if water.kind == "deep" else 0.035
		if water.is_river:
			_build_river_surface(water, color, y, 0.0 if water.kind == "deep" else 3.0)
		else:
			_build_pond_surface(water, color, y)

	# 사행 강 양쪽 수변 물거품·돌 띠
	g.at(Vector3.ZERO)
	for side: float in [-1.0, 1.0]:
		var z := -224.0
		var idx := 0
		while z <= 224.0:
			var cx := Layout.river_center_x(region, z)
			var hw := Layout.river_half_width(region, z)
			var x := cx + side * hw
			g.at(Vector3(x + side * 0.22, 0, z))
			g.patch(0, 0, 0.24, 0.95, "c1d3be", 0.065, 6, 0.14)
			if idx % 3 == 0:
				g.block(Vector3(side * 0.72, 0.10, 0), Vector3(0.42, 0.22, 0.95), colors[5])
			z += 5.5
			idx += 1

	# 교량·여울 렌더 및 보행/난간 물리 충돌
	for crossing in layout.crossings:
		var center: Vector2 = crossing.pos
		var half: Vector2 = crossing.half_size
		var full_w := half.x * 2.0
		var full_d := half.y * 2.0
		if crossing.kind == "ford":
			var count := maxi(14, int(full_w / 1.15))
			for j in count:
				var sx := -half.x + 1.0 + float(j) * (full_w - 2.0) / maxf(1.0, float(count - 1))
				g.at(Vector3(center.x + sx, 0, center.y + sin(j * 0.9) * 0.45))
				g.patch(0, 0, 0.48, 0.76, "d7ceb0", 0.061, 7, 0.08)
		else:
			g.at(Vector3(center.x, 0, center.y))
			var plank_count := maxi(16, int(full_w / 0.44))
			var plank_w := full_w / float(plank_count)
			for j in plank_count:
				var px := -half.x + plank_w * (float(j) + 0.5)
				var h := HEIGHT.walking_surface(Vector3(center.x + px, 0, center.y), region)
				g.block(Vector3(px, h - 0.045, 0), Vector3(plank_w - 0.03, 0.09, full_d), ["ad8d65", "c4a678", "b89a6c"][j % 3])
			var post_span := half.x - 1.5
			var post_count := maxi(4, int(post_span * 2.0 / 3.8))
			for rz: float in [-(half.y - 0.10), half.y - 0.10]:
				for k in post_count + 1:
					var px := -post_span + float(k) * (post_span * 2.0) / float(post_count)
					var ph := HEIGHT.walking_surface(Vector3(center.x + px, 0, center.y), region)
					g.column(px, rz, ph + 0.02, 0.90, 0.09, 0.075, "876b50", 6)
				g.tube(Vector3(-post_span, 1.02, rz), Vector3(post_span, 1.02, rz), 0.048, 0.048, "b7a17b", 6)
			# 보행면과 동일한 완만한 교량 충돌 램프
			var faces := PackedVector3Array()
			var rsteps := maxi(16, int(full_w / 0.6))
			var dx := full_w / float(rsteps)
			for j in rsteps:
				var x0 := -half.x + float(j) * dx
				var x1 := x0 + dx
				var y0a := HEIGHT.walking_surface(Vector3(center.x + x0, 0, center.y - (half.y - 0.01)), region)
				var y0b := HEIGHT.walking_surface(Vector3(center.x + x0, 0, center.y + (half.y - 0.01)), region)
				var y1a := HEIGHT.walking_surface(Vector3(center.x + x1, 0, center.y - (half.y - 0.01)), region)
				var y1b := HEIGHT.walking_surface(Vector3(center.x + x1, 0, center.y + (half.y - 0.01)), region)
				var a := Vector3(center.x + x0, y0a, center.y - half.y)
				var b := Vector3(center.x + x0, y0b, center.y + half.y)
				var c := Vector3(center.x + x1, y1a, center.y - half.y)
				var d := Vector3(center.x + x1, y1b, center.y + half.y)
				faces.append_array(PackedVector3Array([a, c, b, c, d, b]))
			var bridge_body := StaticBody3D.new()
			bridge_body.collision_mask = 0
			var bridge_shape := CollisionShape3D.new()
			var triangles := ConcavePolygonShape3D.new()
			triangles.set_faces(faces)
			bridge_shape.shape = triangles
			bridge_body.add_child(bridge_shape)
			g.node.add_child(bridge_body)
			# 양측 난간 충돌체로 깊은 물 추락 소프트락 방지
			var deck_y := HEIGHT.walking_surface(Vector3(center.x, 0, center.y), region)
			var rail_idx := 0
			for rail_z: float in [-(half.y + 0.05), half.y + 0.05]:
				var rail_body := StaticBody3D.new()
				rail_body.name = "BridgeRail_%s_%d" % [str(crossing.id).replace(":", "_"), rail_idx]
				rail_body.collision_mask = 0
				var rail_shape := CollisionShape3D.new()
				var rail_box := BoxShape3D.new()
				rail_box.size = Vector3(maxf(4.0, full_w - 3.6), 1.8, 0.24)
				rail_shape.shape = rail_box
				rail_shape.position = Vector3(center.x, deck_y + 0.85, center.y + rail_z)
				rail_body.add_child(rail_shape)
				g.node.add_child(rail_body)
				rail_idx += 1

	# 곡선 깊은물 정적 충돌 벽 — 교량·여울 구간을 정확히 제외하고 비회전 수직 프리즘으로 배치해 다리 침범을 차단한다.
	var spans := _river_solid_spans()
	var wall_faces := PackedVector3Array()
	for span: Vector2 in spans:
		var seg_count := maxi(1, ceili((span.y - span.x) / 4.0))
		for s in seg_count:
			var za := lerpf(span.x, span.y, float(s) / float(seg_count))
			var zb := lerpf(span.x, span.y, float(s + 1) / float(seg_count))
			var cxa := Layout.river_center_x(region, za)
			var hwa := Layout.river_half_width(region, za)
			var cxb := Layout.river_center_x(region, zb)
			var hwb := Layout.river_half_width(region, zb)
			var l0 := Vector3(cxa - hwa, 0.0, za)
			var r0 := Vector3(cxa + hwa, 0.0, za)
			var l1 := Vector3(cxb - hwb, 0.0, zb)
			var r1 := Vector3(cxb + hwb, 0.0, zb)
			var up := Vector3.UP * 2.4
			# 좌/우 수변 벽 + 상판(레이·돌진·넉백 차단)
			wall_faces.append_array(PackedVector3Array([l0, l1, l1 + up, l0, l1 + up, l0 + up]))
			wall_faces.append_array(PackedVector3Array([r0, r1 + up, r1, r0, r0 + up, r1 + up]))
			wall_faces.append_array(PackedVector3Array([l0 + up, r0 + up, r1 + up, l0 + up, r1 + up, l1 + up]))
			if s == 0:
				wall_faces.append_array(PackedVector3Array([l0, r0, r0 + up, l0, r0 + up, l0 + up]))
			if s == seg_count - 1:
				wall_faces.append_array(PackedVector3Array([l1, r1 + up, r1, l1, l1 + up, r1 + up]))
	if not wall_faces.is_empty():
		var river_body := StaticBody3D.new()
		river_body.name = "DeepRiverWalls"
		river_body.collision_layer = 1
		river_body.collision_mask = 0
		var river_col := CollisionShape3D.new()
		var river_shape := ConcavePolygonShape3D.new()
		river_shape.backface_collision = true
		river_shape.set_faces(wall_faces)
		river_col.shape = river_shape
		river_body.add_child(river_col)
		g.node.add_child(river_body)


func _river_solid_spans() -> Array[Vector2]:
	var cuts := []
	for crossing in layout.crossings:
		cuts.append(Vector2(crossing.pos.y - crossing.half_size.y, crossing.pos.y + crossing.half_size.y))
	cuts.sort_custom(func(a: Vector2, b: Vector2): return a.x < b.x)
	var spans: Array[Vector2] = []
	var cursor := -228.0
	for cut: Vector2 in cuts:
		if cut.x > cursor + 0.5:
			spans.append(Vector2(cursor, cut.x))
		cursor = maxf(cursor, cut.y)
	if cursor < 228.0 - 0.5:
		spans.append(Vector2(cursor, 228.0))
	return spans
