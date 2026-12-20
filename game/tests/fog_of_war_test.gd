extends SceneTree

const FogOfWar = preload("res://scripts/world/fog_of_war.gd")
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(msg)


func run() -> void:
	var fog := FogOfWar.new()
	check(fog.to_bytes().size() == 448, "FoW 64x56 bitset is 448 bytes")
	check(fog.revealed_count == 0 and is_zero_approx(fog.progress()), "FoW starts empty")
	var v0 := fog.version
	var added := fog.reveal_circle(Vector2(0.0, 176.0), 34.0)
	check(added > 40 and fog.version == v0 + 1, "FoW reveal_circle reveals cells and bumps version")
	var dup := fog.reveal_circle(Vector2(0.0, 176.0), 34.0)
	check(dup == 0 and fog.version == v0 + 1, "FoW duplicate reveal is idempotent")
	check(fog.is_revealed(Vector2(0.0, 176.0)), "FoW center is revealed")
	check(not fog.is_revealed(Vector2(0.0, -170.0)), "FoW far arena stays hidden")
	check(not fog.is_revealed(Vector2(-999.0, 999.0)), "FoW out-of-bounds is safely false")
	var saved := fog.to_bytes()
	var bad := PackedByteArray()
	bad.resize(123)
	check(not fog.load_bytes(bad), "FoW rejects malformed byte length")
	check(fog.revealed_count == added and fog.is_revealed(Vector2(0.0, 176.0)), "FoW preserves state on bad load")
	var fog2 := FogOfWar.new()
	check(fog2.load_bytes(saved) and fog2.revealed_count == added, "FoW round-trips bytes losslessly")
	check(is_equal_approx(fog2.progress(), float(added) / float(FogOfWar.TOTAL_CELLS)), "FoW progress ratio exact")
	var img := fog2.build_image(Color("#cbb98f"), 0.72)
	check(img.get_width() == FogOfWar.GRID_W and img.get_height() == FogOfWar.GRID_H, "FoW image dimensions match grid")
	var center_a := img.get_pixel(32, 50).a
	var far_a := img.get_pixel(32, 6).a
	check(center_a < 0.05 and far_a > 0.65, "FoW image alpha low inside revealed area and high in hidden area: %.3f vs %.3f" % [center_a, far_a])
	fog2.reveal_circle(Vector2(0.0, -170.0), 36.0)
	check(fog2.revealed_count > added, "FoW reveals additional circle")
	fog2.reset()
	check(fog2.revealed_count == 0 and fog2.to_bytes().size() == 448, "FoW reset clears all bits")
	# SEC-F009: Non-finite & negative input guards + mutation isolation
	var guard_fog := FogOfWar.new()
	var gv0 := guard_fog.version
	var bad_inputs := [
		[Vector2(NAN, 0.0), 34.0],
		[Vector2(0.0, NAN), 34.0],
		[Vector2(NAN, NAN), 34.0],
		[Vector2(INF, 0.0), 34.0],
		[Vector2(0.0, 0.0), NAN],
		[Vector2(0.0, 0.0), INF],
		[Vector2(0.0, 0.0), -INF],
		[Vector2(0.0, 0.0), -10.0],
	]
	for entry in bad_inputs:
		var res_added := guard_fog.reveal_circle(entry[0], float(entry[1]))
		check(res_added == 0 and guard_fog.revealed_count == 0 and guard_fog.version == gv0,
			"SEC-F009 rejects invalid reveal_circle(%s, %s)" % [str(entry[0]), str(entry[1])])
	check(not guard_fog.is_revealed(Vector2(NAN, 0.0)) and not guard_fog.is_revealed(Vector2(0.0, INF)),
		"SEC-F009 is_revealed rejects non-finite positions")
	var exported := guard_fog.to_bytes()
	exported[0] = 255
	check(guard_fog.revealed_count == 0 and not guard_fog.is_cell_revealed(0, 0),
		"SEC-F009 to_bytes returns isolated copy")
	var mut_in := PackedByteArray()
	mut_in.resize(FogOfWar.BYTE_COUNT)
	mut_in.fill(0)
	check(guard_fog.load_bytes(mut_in), "SEC-F009 load_bytes accepts valid buffer")
	mut_in[0] = 255
	check(guard_fog.revealed_count == 0 and not guard_fog.is_cell_revealed(0, 0),
		"SEC-F009 load_bytes stores isolated copy")
	# DBG-F059: 100% pixel parity (incremental vs fresh full rebuild vs reference 3x3 formula)
	var inc_fog := FogOfWar.new()
	var fc := Color("#cbb98f")
	var ma := 0.72
	inc_fog.update_image(fc, ma)
	for pt: Vector2 in [Vector2(0.0, 176.0), Vector2(-120.0, -40.0), Vector2(252.0, -220.0), Vector2(-252.0, 220.0), Vector2(18.0, 140.0)]:
		inc_fog.reveal_circle(pt, 34.0)
		inc_fog.update_image(fc, ma)
	var inc_img := inc_fog.build_image(fc, ma)
	var fresh_img := FogOfWar.new(inc_fog.to_bytes()).build_image(fc, ma)
	var ref_img := _reference_build_image(inc_fog.to_bytes(), fc, ma)
	var diff_fresh := 0
	var diff_ref := 0
	var max_delta := 0
	for cz in FogOfWar.GRID_H:
		for cx in FogOfWar.GRID_W:
			var p_inc := inc_img.get_pixel(cx, cz)
			var p_fr := fresh_img.get_pixel(cx, cz)
			var p_rf := ref_img.get_pixel(cx, cz)
			if p_inc.r8 != p_fr.r8 or p_inc.g8 != p_fr.g8 or p_inc.b8 != p_fr.b8 or p_inc.a8 != p_fr.a8:
				diff_fresh += 1
			var d := maxi(maxi(absi(p_inc.r8 - p_rf.r8), absi(p_inc.g8 - p_rf.g8)), maxi(absi(p_inc.b8 - p_rf.b8), absi(p_inc.a8 - p_rf.a8)))
			if d > 0:
				diff_ref += 1
				max_delta = maxi(max_delta, d)
	check(diff_fresh == 0 and diff_ref == 0,
		"DBG-F059 FoW incremental pixel parity exact (diff_fresh=%d diff_ref=%d max_delta=%d)" % [diff_fresh, diff_ref, max_delta])
	# DBG-F065: _reset_clean = false regression cases (1A reset, 1B color swap, 1C load_bytes(zeros))
	var f1a := FogOfWar.new()
	f1a.update_image(fc, ma)
	f1a.reset()
	f1a.reveal_circle(Vector2(0.0, 176.0), 34.0)
	var d1a := _count_img_diffs(f1a.update_image(fc, ma), _reference_build_image(f1a.to_bytes(), fc, ma))
	check(d1a == 0, "DBG-F065 Case 1A (update->reset->reveal->update) diffs == 0: %d" % d1a)
	var f1b := FogOfWar.new()
	f1b.reveal_circle(Vector2(-40.0, 60.0), 34.0)
	f1b.update_image(fc, ma)
	var fc2 := Color("#9fb6a8")
	var d1b := _count_img_diffs(f1b.build_image(fc2, 0.65), _reference_build_image(f1b.to_bytes(), fc2, 0.65))
	check(d1b == 0, "DBG-F065 Case 1B (reveal->update(c1)->build(c2)) diffs == 0: %d" % d1b)
	var f1c := FogOfWar.new()
	f1c.update_image(fc, ma)
	var zeros := PackedByteArray()
	zeros.resize(FogOfWar.BYTE_COUNT)
	zeros.fill(0)
	f1c.load_bytes(zeros)
	f1c.reveal_circle(Vector2(48.0, -32.0), 34.0)
	var d1c := _count_img_diffs(f1c.update_image(fc, ma), _reference_build_image(f1c.to_bytes(), fc, ma))
	check(d1c == 0, "DBG-F065 Case 1C (update->load_bytes(zeros)->reveal->update) diffs == 0: %d" % d1c)
	# DBG-F059: 30-iteration idle CPU benchmark (incremental < 0.5ms, cold full build < 2.0ms)
	var inc_times := PackedFloat64Array()
	var bench_fog := FogOfWar.new()
	bench_fog.update_image(fc, ma)
	bench_fog.reveal_circle(Vector2(-180.0, 150.0), 34.0)
	bench_fog.update_image(fc, ma)
	for i in 30:
		var cx := -170.0 + float(i) * 10.0
		var cy := 140.0 - float(i % 6) * 28.0
		bench_fog.reveal_circle(Vector2(cx, cy), 34.0)
		var t0 := Time.get_ticks_usec()
		bench_fog.update_image(fc, ma)
		inc_times.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	inc_times.sort()
	var inc_med := inc_times[15]
	var inc_p95 := inc_times[28]
	var saved_bench := bench_fog.to_bytes()
	var full_times := PackedFloat64Array()
	for i in 30:
		var cold := FogOfWar.new(saved_bench)
		var t0 := Time.get_ticks_usec()
		cold.update_image(fc, ma)
		full_times.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	full_times.sort()
	var full_med := full_times[15]
	var full_p95 := full_times[28]
	print("FOG_BENCH inc_median_ms=%.3f inc_p95_ms=%.3f full_median_ms=%.3f full_p95_ms=%.3f" % [inc_med, inc_p95, full_med, full_p95])
	check(inc_med < 0.5, "DBG-F059 incremental update median < 0.5ms: %.3fms" % inc_med)
	check(full_med < 2.0, "DBG-F059 cold full build median < 2.0ms: %.3fms" % full_med)
	print("FOG_OF_WAR checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)


func _count_img_diffs(a: Image, b: Image) -> int:
	var diffs := 0
	for cz in FogOfWar.GRID_H:
		for cx in FogOfWar.GRID_W:
			var pa := a.get_pixel(cx, cz)
			var pb := b.get_pixel(cx, cz)
			if pa.r8 != pb.r8 or pa.g8 != pb.g8 or pa.b8 != pb.b8 or pa.a8 != pb.a8:
				diffs += 1
	return diffs


func _reference_build_image(raw: PackedByteArray, fog_color: Color, max_alpha: float) -> Image:
	var img := Image.create_empty(FogOfWar.GRID_W, FogOfWar.GRID_H, false, Image.FORMAT_RGBA8)
	var hidden := PackedFloat32Array()
	hidden.resize(FogOfWar.TOTAL_CELLS)
	for cz in FogOfWar.GRID_H:
		for cx in FogOfWar.GRID_W:
			var idx := cz * FogOfWar.GRID_W + cx
			hidden[idx] = 0.0 if (raw[idx >> 3] & (1 << (idx & 7))) != 0 else 1.0
	for cz in FogOfWar.GRID_H:
		for cx in FogOfWar.GRID_W:
			var sum := 0.0
			var weight := 0.0
			for dz in range(-1, 2):
				var nz := cz + dz
				if nz < 0 or nz >= FogOfWar.GRID_H:
					continue
				for dx in range(-1, 2):
					var nx := cx + dx
					if nx < 0 or nx >= FogOfWar.GRID_W:
						continue
					var w := 2.0 if (dx == 0 and dz == 0) else (1.0 if (dx == 0 or dz == 0) else 0.7)
					sum += hidden[nz * FogOfWar.GRID_W + nx] * w
					weight += w
			var h_val := sum / maxf(1.0, weight)
			var base_h := hidden[cz * FogOfWar.GRID_W + cx]
			var alpha := clampf((base_h * 0.52 + h_val * 0.48) * max_alpha, 0.0, max_alpha)
			var tone := 0.94 + 0.06 * sin(float(cx) * 0.91 + float(cz) * 1.37)
			img.set_pixel(cx, cz, Color(fog_color.r * tone, fog_color.g * tone, fog_color.b * tone, alpha))
	return img
