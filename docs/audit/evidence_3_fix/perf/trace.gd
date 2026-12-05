extends Node

# 원래 배포판의 벤치마크 입력·스폰·수집기를 실행하고 프레임별 엔진 계측값만 수집한다.
class Edge extends Node:
	var callback: Callable
	func _physics_process(_dt: float) -> void:
		callback.call()

var scenario
var last_tick_us := 0
var physics_us := 0
var tick_count := 0
var last_frame_us := 0
var rows: PackedStringArray
var trace_path := ""
var measure_gpu := true
var sites := false
var enemy_us := 0
var bound_us := 0
var slide_us := 0
var mark_us := 0
var actor_calls := 0
var surface_us := 0
var probes: Array[GDScript] = []
var rest_calls := 0
var rest_us := 0
var settled_calls := 0

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--trace="):
			trace_path = arg.trim_prefix("--trace=")
		if arg == "--frame-clock-only":
			measure_gpu = false
		if arg == "--trace-sites":
			sites = true
	if sites:
		Engine.register_singleton("CombatFrameProbe",self)
		for id in ["enemy","world"]:
			var script: GDScript = load(get_script().resource_path.get_base_dir().path_join(id+"_probe.gd"))
			script.take_over_path("res://scripts/"+id+".gd")
			probes.append(script)
	_start.call_deferred()

func _start() -> void:
	while scenario == null:
		for child in get_tree().root.get_children():
			if child.has_method("_combat") and child.has_method("_complete") and child.has_method("configure"):
				scenario = child
		if scenario == null:
			await get_tree().process_frame
	print("FRAME_TRACE bound ",scenario.get_script().resource_path)
	rows.append("elapsed_s,interval_ms,physics_ticks,script_physics_ms,gpu_ms,render_cpu_ms,draws,primitives,objects,enemy_ms,bound_ms,slide_ms,mark_ms,surface_ms,actor_calls,rest_calls,rest_ms,settled_calls")
	if measure_gpu:
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	for first in [true,false]:
		var edge := Edge.new()
		edge.process_physics_priority = -100000 if first else 100000
		edge.callback = begin_tick if first else end_tick
		add_child(edge)
	get_tree().process_frame.connect(sample)

func begin_tick() -> void:
	last_tick_us = Time.get_ticks_usec()

func end_tick() -> void:
	physics_us += Time.get_ticks_usec()-last_tick_us
	tick_count += 1

func sample() -> void:
	var now := Time.get_ticks_usec()
	if is_instance_valid(scenario) and scenario.positioned:
		var elapsed: float = (now-int(scenario.start_usec))*0.000001
		if elapsed >= float(scenario.warmup) and elapsed <= float(scenario.warmup+scenario.measure) and last_frame_us:
			var rid := get_viewport().get_viewport_rid()
			rows.append("%.4f,%.3f,%d,%.3f,%.3f,%.3f,%d,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d,%.3f,%d" % [elapsed,(now-last_frame_us)*0.001,
				tick_count,physics_us*0.001,RenderingServer.viewport_get_measured_render_time_gpu(rid) if measure_gpu else 0.0,
				RenderingServer.viewport_get_measured_render_time_cpu(rid) if measure_gpu else 0.0,
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
				enemy_us*.001,bound_us*.001,slide_us*.001,mark_us*.001,surface_us*.001,actor_calls,
				rest_calls,rest_us*.001,settled_calls])
	rest_calls = 0
	rest_us = 0
	settled_calls = 0
	enemy_us = 0
	bound_us = 0
	slide_us = 0
	mark_us = 0
	surface_us = 0
	actor_calls = 0
	physics_us = 0
	tick_count = 0
	last_frame_us = now
	if is_instance_valid(scenario) and scenario.finishing:
		flush()

func flush() -> void:
	if get_tree().process_frame.is_connected(sample):
		get_tree().process_frame.disconnect(sample)
	if trace_path.is_empty(): return
	var out := FileAccess.open(trace_path,FileAccess.WRITE)
	if out:
		out.store_string("\n".join(rows)+"\n")
		out.close()
