extends SceneTree

const Height = preload("res://scripts/world/height.gd")
const FloorMesh = preload("res://scripts/world/collision_surface.gd")
var game
var folder: DirAccess
var actors := []
var places := PackedVector3Array()
var slope: StaticBody3D
var tiles: Array[StaticBody3D] = []
var reference := {}
var mismatches := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	folder = DirAccess.create_temp("garbagehero-contact-pair")
	OS.set_environment("GARBAGEHERO_SAVE_DIR",folder.get_current_dir())
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH",folder.get_current_dir().path_join("settings.cfg"))
	ProjectSettings.set_setting("garbage_hero/test_auto_start",true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.session._data.routes[22].cleared = true
	game.session._data.routes[23].phase = "boss"
	game.session.act("depart",{"region":5,"difficulty":3})
	game._enter(5,3)
	game.player.position = game.world.boss_point()+Vector3(0,0,2.5)
	game.director._physics_process(2.01)
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.director.set_physics_process(false)
	actors = game.director.enemies.duplicate()
	actors.append(game.director.boss)
	for i in actors.size():
		var a = actors[i]
		a.set_physics_process(false)
		var angle := TAU*float(i%20)/20
		var pos: Vector3 = game.world.boss_point() if i == 40 else game.player.position + Vector3(cos(angle),0,sin(angle))*(3.4 + 3.0*floorf(i/20.0))
		pos.y = game.world.ground_at(pos)
		places.append(pos)
	slope = game.world.axes.get_node("SlopingTerrainCollision")
	var faces: PackedVector3Array = slope.get_child(0).shape.get_faces()
	var per_tile := {}
	for i in range(0, faces.size(),3):
		var lo := faces[i].min(faces[i+1]).min(faces[i+2])
		var cell := Vector2i(floori(lo.x/16.0),floori(lo.z/16.0))
		if not per_tile.has(cell):
			per_tile[cell] = PackedVector3Array()
		var section: PackedVector3Array = per_tile[cell]
		section.push_back(faces[i])
		section.push_back(faces[i+1])
		section.push_back(faces[i+2])
		per_tile[cell] = section
	for tile: PackedVector3Array in per_tile.values():
		var shape := ConcavePolygonShape3D.new()
		shape.set_faces(tile)
		FloorMesh.add_body(game.world.axes,shape,"ProfileTile")
		tiles.append(game.world.axes.get_child(-1))
	print("SLOPE_CONTACT_PAIR triangles=",faces.size()/3," native tiles=",tiles.size()," actors=",actors.size())
	for mode: String in ["original","tiled","tiled","original"]:
		slope.collision_layer = 1 if mode == "original" else 0
		for tile in tiles:
			tile.collision_layer = 1 if mode == "tiled" else 0
		await physics_frame
		await physics_frame
		for travel: float in [0.0, 0.035, 0.10]:
			var timer := []
			for sample in 90:
				for i in actors.size():
					var a = actors[i]
					a.global_position = places[i]
					var dir: Vector3 = game.player.global_position-places[i]
					dir.y = 0
					a.velocity = dir.normalized()*travel*60.0 + Vector3.DOWN*.1
				var start := Time.get_ticks_usec()
				for a in actors:
					a.move_and_slide()
				if sample < 10: continue
				timer.append((Time.get_ticks_usec()-start)*.001)
				for i in actors.size():
					var a = actors[i]
					var key := "%f-%d"%[travel,i]
					var state := [a.global_position,a.is_on_floor(),a.get_slide_collision_count()]
					if mode == "original":
						reference[key] = state
					elif reference[key][0].distance_to(state[0]) > .0001 or reference[key][1] != state[1] or reference[key][2] != state[2]:
						mismatches += 1
			timer.sort()
			print("PAIR ",JSON.stringify({"mode":mode,"step":travel,"p50":timer[39],"p95":timer[75],"p99":timer[79]}))
	print("CONTACT_PAIR_END mismatches=",mismatches)
	await game.prepare_shutdown()
	game.free()
	quit(1 if mismatches else 0)
