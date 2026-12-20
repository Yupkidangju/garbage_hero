extends RefCounted
## 탐험 안개(FoW) 1비트 비트셋 — 512×448m 필드를 8.0m 셀(64×56 = 3,584셀, 448바이트)로 추적한다.

const CELL_SIZE := 8.0
const GRID_W := 64
const GRID_H := 56
const TOTAL_CELLS := GRID_W * GRID_H
const BYTE_COUNT := TOTAL_CELLS / 8
const REVEAL_RADIUS := 34.0
const BOUNDS := Rect2(-256.0, -224.0, 512.0, 448.0)

static var _tone_table := PackedFloat32Array()
static var _hidden_rgba_cache: Dictionary = {}
static var _alpha_lut_cache: Dictionary = {}

var bits := PackedByteArray()
var revealed_count := 0
var version := 0
var _hidden := PackedByteArray()
var _rgba := PackedByteArray()
var _cached_img: Image
var _cached_color := Color(-1.0, -1.0, -1.0, -1.0)
var _cached_alpha := -1.0
var _dirty_all := true
var _reset_clean := true
var _dirty_min_x := GRID_W
var _dirty_min_z := GRID_H
var _dirty_max_x := -1
var _dirty_max_z := -1


static func _ensure_tables() -> void:
	if not _tone_table.is_empty():
		return
	_tone_table.resize(TOTAL_CELLS)
	for cz in GRID_H:
		var row_off := cz * GRID_W
		for cx in GRID_W:
			_tone_table[row_off + cx] = 0.94 + 0.06 * sin(float(cx) * 0.91 + float(cz) * 1.37)


static func _alpha_lut_for(ma: float, w_key: int) -> PackedByteArray:
	var key := "%d_%d" % [clampi(roundi(ma * 1000.0), 0, 1000), w_key]
	if _alpha_lut_cache.has(key):
		return _alpha_lut_cache[key]
	var max_s := w_key
	var stride := max_s + 1
	var lut := PackedByteArray()
	lut.resize(stride * 2)
	var inv_w := 1.0 / maxf(1.0, float(w_key) * 0.1)
	for base_i in 2:
		var base_h := float(base_i)
		var off := base_i * stride
		for s in stride:
			var h_val := (float(s) * 0.1) * inv_w
			var alpha := clampf((base_h * 0.52 + h_val * 0.48) * ma, 0.0, ma)
			lut[off + s] = clampi(int(alpha * 255.0), 0, 255)
	_alpha_lut_cache[key] = lut
	return lut


static func _hidden_rgba_for(fog_color: Color, max_alpha: float) -> PackedByteArray:
	var key := "%d_%d_%d_%d" % [fog_color.r8, fog_color.g8, fog_color.b8, clampi(roundi(max_alpha * 1000.0), 0, 1000)]
	if _hidden_rgba_cache.has(key):
		return (_hidden_rgba_cache[key] as PackedByteArray).duplicate()
	var buf := PackedByteArray()
	buf.resize(TOTAL_CELLS * 4)
	var a8 := clampi(int(clampf(max_alpha, 0.0, 1.0) * 255.0), 0, 255)
	for i in TOTAL_CELLS:
		var tone := _tone_table[i]
		var off := i * 4
		buf[off] = clampi(int(clampf(fog_color.r * tone, 0.0, 1.0) * 255.0), 0, 255)
		buf[off + 1] = clampi(int(clampf(fog_color.g * tone, 0.0, 1.0) * 255.0), 0, 255)
		buf[off + 2] = clampi(int(clampf(fog_color.b * tone, 0.0, 1.0) * 255.0), 0, 255)
		buf[off + 3] = a8
	_hidden_rgba_cache[key] = buf
	return buf.duplicate()


func _init(initial_bits := PackedByteArray()) -> void:
	reset()
	if not initial_bits.is_empty():
		load_bytes(initial_bits)


func reset() -> void:
	bits = PackedByteArray()
	bits.resize(BYTE_COUNT)
	bits.fill(0)
	_hidden = PackedByteArray()
	_hidden.resize(TOTAL_CELLS)
	_hidden.fill(1)
	revealed_count = 0
	version += 1
	_dirty_all = true
	_reset_clean = true
	_dirty_min_x = GRID_W
	_dirty_min_z = GRID_H
	_dirty_max_x = -1
	_dirty_max_z = -1


func to_bytes() -> PackedByteArray:
	return bits.duplicate()


func load_bytes(raw: PackedByteArray) -> bool:
	if raw.size() != BYTE_COUNT:
		return false
	bits = raw.duplicate()
	if _hidden.size() != TOTAL_CELLS:
		_hidden.resize(TOTAL_CELLS)
	var count := 0
	for i in TOTAL_CELLS:
		var set_bit := (bits[i >> 3] & (1 << (i & 7))) != 0
		_hidden[i] = 0 if set_bit else 1
		if set_bit:
			count += 1
	revealed_count = count
	version += 1
	_dirty_all = true
	_reset_clean = count == 0
	_dirty_min_x = GRID_W
	_dirty_min_z = GRID_H
	_dirty_max_x = -1
	_dirty_max_z = -1
	return true


func is_cell_revealed(cx: int, cz: int) -> bool:
	if cx < 0 or cx >= GRID_W or cz < 0 or cz >= GRID_H:
		return false
	var idx := cz * GRID_W + cx
	return (bits[idx >> 3] & (1 << (idx & 7))) != 0


func is_revealed(local_pos: Vector2) -> bool:
	if not local_pos.is_finite():
		return false
	var cx := floori((local_pos.x - BOUNDS.position.x) / CELL_SIZE)
	var cz := floori((local_pos.y - BOUNDS.position.y) / CELL_SIZE)
	return is_cell_revealed(cx, cz)


func reveal_circle(local_pos: Vector2, radius := REVEAL_RADIUS) -> int:
	if not local_pos.is_finite() or not is_finite(radius) or radius <= 0.0:
		return 0
	var r := minf(radius, 1024.0)
	var r_sq := r * r
	var min_x := clampi(floori((local_pos.x - r - BOUNDS.position.x) / CELL_SIZE), 0, GRID_W - 1)
	var max_x := clampi(floori((local_pos.x + r - BOUNDS.position.x) / CELL_SIZE), 0, GRID_W - 1)
	var min_z := clampi(floori((local_pos.y - r - BOUNDS.position.y) / CELL_SIZE), 0, GRID_H - 1)
	var max_z := clampi(floori((local_pos.y + r - BOUNDS.position.y) / CELL_SIZE), 0, GRID_H - 1)
	var added := 0
	var chg_min_x := GRID_W
	var chg_max_x := -1
	var chg_min_z := GRID_H
	var chg_max_z := -1
	for cz in range(min_z, max_z + 1):
		var wy := BOUNDS.position.y + (float(cz) + 0.5) * CELL_SIZE
		var dz := wy - local_pos.y
		var row_off := cz * GRID_W
		for cx in range(min_x, max_x + 1):
			var wx := BOUNDS.position.x + (float(cx) + 0.5) * CELL_SIZE
			var dx := wx - local_pos.x
			if dx * dx + dz * dz > r_sq:
				continue
			var idx := row_off + cx
			var byte_i := idx >> 3
			var mask := 1 << (idx & 7)
			if (bits[byte_i] & mask) == 0:
				bits[byte_i] |= mask
				_hidden[idx] = 0
				added += 1
				if cx < chg_min_x:
					chg_min_x = cx
				if cx > chg_max_x:
					chg_max_x = cx
				if cz < chg_min_z:
					chg_min_z = cz
				if cz > chg_max_z:
					chg_max_z = cz
	if added > 0:
		revealed_count += added
		version += 1
		_reset_clean = false
		if chg_min_x - 1 < _dirty_min_x:
			_dirty_min_x = maxi(0, chg_min_x - 1)
		if chg_max_x + 1 > _dirty_max_x:
			_dirty_max_x = mini(GRID_W - 1, chg_max_x + 1)
		if chg_min_z - 1 < _dirty_min_z:
			_dirty_min_z = maxi(0, chg_min_z - 1)
		if chg_max_z + 1 > _dirty_max_z:
			_dirty_max_z = mini(GRID_H - 1, chg_max_z + 1)
	return added


func progress() -> float:
	return float(revealed_count) / float(TOTAL_CELLS)


func _update_alpha_rect(x0: int, z0: int, x1: int, z1: int, ma: float, skip_hidden := false) -> void:
	var h := _hidden
	var b := bits
	var rgba := _rgba
	var lut_int := _alpha_lut_for(ma, 88)
	var lut_edge := _alpha_lut_for(ma, 64)
	var lut_corner := _alpha_lut_for(ma, 47)
	# 내부 행 빠른 경로(함수 호출·부동소수점 연산 없음, 정수 LUT 직기록)
	var iz0 := maxi(1, z0)
	var iz1 := mini(GRID_H - 2, z1)
	var ix0 := maxi(1, x0)
	var ix1 := mini(GRID_W - 2, x1)
	if skip_hidden and ix0 == 1 and ix1 == GRID_W - 2:
		for cz in range(iz0, iz1 + 1):
			var row := cz * GRID_W
			var row_b := cz * 8
			var up_b := row_b - 8
			var dn_b := row_b + 8
			for bx in 8:
				if (b[row_b + bx] | b[up_b + bx] | b[dn_b + bx]) == 0:
					var left_clear := bx == 0 or ((b[row_b + bx - 1] | b[up_b + bx - 1] | b[dn_b + bx - 1]) & 0x80) == 0
					var right_clear := bx == 7 or ((b[row_b + bx + 1] | b[up_b + bx + 1] | b[dn_b + bx + 1]) & 1) == 0
					if left_clear and right_clear:
						continue
				var cx_start := maxi(1, bx * 8)
				var cx_end := mini(GRID_W - 2, bx * 8 + 7)
				for cx in range(cx_start, cx_end + 1):
					var idx := row + cx
					var c_h := h[idx]
					var s := c_h * 20 + (h[idx - 1] + h[idx + 1] + h[idx - GRID_W] + h[idx + GRID_W]) * 10 + (h[idx - GRID_W - 1] + h[idx - GRID_W + 1] + h[idx + GRID_W - 1] + h[idx + GRID_W + 1]) * 7
					rgba[idx * 4 + 3] = lut_int[c_h * 89 + s]
	else:
		for cz in range(iz0, iz1 + 1):
			var row := cz * GRID_W
			for cx in range(ix0, ix1 + 1):
				var idx := row + cx
				var c_h := h[idx]
				var s := c_h * 20 + (h[idx - 1] + h[idx + 1] + h[idx - GRID_W] + h[idx + GRID_W]) * 10 + (h[idx - GRID_W - 1] + h[idx - GRID_W + 1] + h[idx + GRID_W - 1] + h[idx + GRID_W + 1]) * 7
				rgba[idx * 4 + 3] = lut_int[c_h * 89 + s]
	# 경계 셀(상·하·좌·우) 처리
	var has_border := z0 == 0 or z1 == GRID_H - 1 or x0 == 0 or x1 == GRID_W - 1
	if not has_border:
		return
	for cz in range(z0, z1 + 1):
		var is_z_edge := cz == 0 or cz == GRID_H - 1
		var row := cz * GRID_W
		var has_up := cz > 0
		var has_dn := cz < GRID_H - 1
		for cx in range(x0, x1 + 1):
			if not is_z_edge and cx > 0 and cx < GRID_W - 1:
				continue
			var idx := row + cx
			var c_h := h[idx]
			var has_l := cx > 0
			var has_r := cx < GRID_W - 1
			var s := c_h * 20
			if has_l:
				s += h[idx - 1] * 10
			if has_r:
				s += h[idx + 1] * 10
			if has_up:
				var up := idx - GRID_W
				s += h[up] * 10
				if has_l:
					s += h[up - 1] * 7
				if has_r:
					s += h[up + 1] * 7
			if has_dn:
				var dn := idx + GRID_W
				s += h[dn] * 10
				if has_l:
					s += h[dn - 1] * 7
				if has_r:
					s += h[dn + 1] * 7
			if is_z_edge and (cx == 0 or cx == GRID_W - 1):
				rgba[idx * 4 + 3] = lut_corner[c_h * 48 + s]
			else:
				rgba[idx * 4 + 3] = lut_edge[c_h * 65 + s]


func update_image(fog_color := Color("#c6b388"), max_alpha := 0.72) -> Image:
	# 가장자리 부드러운 페더링(3×3 가중 평균)을 정적 tone/alpha LUT + RGBA8 버퍼 증분 갱신으로 수행한다.
	_ensure_tables()
	var ma := clampf(max_alpha, 0.0, 1.0)
	var color_changed := fog_color != _cached_color or not is_equal_approx(ma, _cached_alpha)
	var need_alloc := _rgba.size() != TOTAL_CELLS * 4 or color_changed
	if need_alloc:
		_rgba = _hidden_rgba_for(fog_color, ma)
		_cached_color = fog_color
		_cached_alpha = ma
		_dirty_all = not _reset_clean
	if _dirty_all:
		if not need_alloc:
			_rgba = _hidden_rgba_for(fog_color, ma)
		if not _reset_clean:
			_update_alpha_rect(0, 0, GRID_W - 1, GRID_H - 1, ma, true)
		_dirty_all = false
		_reset_clean = false
		_dirty_min_x = GRID_W
		_dirty_min_z = GRID_H
		_dirty_max_x = -1
		_dirty_max_z = -1
	elif _dirty_max_x >= _dirty_min_x and _dirty_max_z >= _dirty_min_z:
		_update_alpha_rect(_dirty_min_x, _dirty_min_z, _dirty_max_x, _dirty_max_z, ma)
		_dirty_min_x = GRID_W
		_dirty_min_z = GRID_H
		_dirty_max_x = -1
		_dirty_max_z = -1
	if _cached_img == null:
		_cached_img = Image.create_from_data(GRID_W, GRID_H, false, Image.FORMAT_RGBA8, _rgba)
	else:
		_cached_img.set_data(GRID_W, GRID_H, false, Image.FORMAT_RGBA8, _rgba)
	return _cached_img


func build_image(fog_color := Color("#c6b388"), max_alpha := 0.72) -> Image:
	update_image(fog_color, max_alpha)
	return Image.create_from_data(GRID_W, GRID_H, false, Image.FORMAT_RGBA8, _rgba)
