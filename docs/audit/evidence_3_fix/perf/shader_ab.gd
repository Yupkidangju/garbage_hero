extends Node

# 동일 원정의 단일 프레임을 고정해 원본/후보/후보/원본의 픽셀과 GPU 시간을 짝지어 비교한다.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run() -> void:
	var output := ""
	var candidate := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--benchmark-output="): output = arg.trim_prefix("--benchmark-output=")
		if arg.begins_with("--shader-candidate="): candidate = arg.trim_prefix("--shader-candidate=")
	var bench
	while not is_instance_valid(bench) or not bench.positioned or bench.ticks < 120:
		await get_tree().process_frame
		for node in get_tree().root.get_children():
			if node.has_method("_combat") and node.has_method("_complete"): bench = node
	bench.set_process(false)
	get_tree().physics_frame.disconnect(bench._combat)
	bench.main.hud.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = true
	var shader: Shader = load("res://scripts/world/landscape.gdshader")
	var original := shader.code
	var replacement := FileAccess.get_file_as_string(candidate)
	assert(not replacement.is_empty() and replacement != original)
	var rid := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var captures := []
	for index in 4:
		shader.code = replacement if index in [1,2] else original
		for frame in 75:
			await RenderingServer.frame_post_draw
		var times := []
		for frame in 180:
			await RenderingServer.frame_post_draw
			times.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		times.sort()
		var screenshot := get_viewport().get_texture().get_image()
		var png := output.get_base_dir().path_join("frame-%d.png"%index)
		screenshot.save_png(png)
		captures.append({"shader":"candidate" if index in [1,2] else "original","gpu_p50":times[89],
			"gpu_p95":times[170],"gpu_p99":times[178],"draws":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
	var result := {"gpu":RenderingServer.get_video_adapter_name(),"captures":captures,"size":str(get_viewport().size),
		"renderer":RenderingServer.get_current_rendering_method(),"actors":get_tree().get_nodes_in_group("enemies").size()}
	print("STATIC_AB ",JSON.stringify(result))
	get_tree().paused = false
	bench._complete(result,0)
