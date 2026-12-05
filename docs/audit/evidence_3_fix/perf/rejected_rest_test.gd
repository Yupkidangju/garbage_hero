extends SceneTree

const Enemy = preload("res://scripts/enemy.gd")
var actors: Array[Enemy] = []
var floors: Array[StaticBody3D] = []
var spaces: Array[Node3D] = []
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func body(space: Node3D, shape: Shape3D, at: Vector3, layer := 1) -> StaticBody3D:
	var obstacle := StaticBody3D.new()
	obstacle.collision_layer = layer
	obstacle.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.shape = shape
	obstacle.add_child(collision)
	space.add_child(obstacle)
	obstacle.position = at
	return obstacle

func run() -> void:
	for i in 2:
		var viewport := SubViewport.new()
		viewport.own_world_3d = true
		root.add_child(viewport)
		var space := Node3D.new()
		viewport.add_child(space)
		spaces.append(space)
		var floor_shape := WorldBoundaryShape3D.new()
		floor_shape.plane = Plane(Vector3.UP,0)
		var floor_body := body(space,floor_shape,Vector3.ZERO)
		floors.append(floor_body)
		var enemy := Enemy.new()
		space.add_child(enemy)
		enemy.set_physics_process(false)
		enemy._level_floor = floor_body
		enemy.position = Vector3(0,.002,0)
		actors.append(enemy)
	for step in 12:
		await physics_frame
		paired_step(Vector3.DOWN*.1, "settling")
	check(actors[1]._can_reuse_level_contact(actors[1].position), "reuses only a settled empty level floor")
	floors[1].constant_linear_velocity = Vector3.RIGHT
	check(not actors[1]._can_reuse_level_contact(actors[1].position), "conveyor keeps native platform velocity")
	floors[1].constant_linear_velocity = Vector3.ZERO
	for step in 4:
		await physics_frame
		paired_step(Vector3(0.8,-.1,.3), "resumed walk")
	for step in 8:
		await physics_frame
		paired_step(Vector3.DOWN*.1, "rest after walk")
	for layer in [2,4,1]:
		var blockers := []
		for i in 2:
			var box := BoxShape3D.new()
			box.size = Vector3(.35,.75,.35)
			blockers.append(body(spaces[i],box,actors[i].position+Vector3(.18,.35,0),layer))
		await physics_frame
		check(not actors[1]._can_reuse_level_contact(actors[1].position),"player, enemy and static intrusions invalidate contact")
		paired_step(Vector3.DOWN*.1,"contact recovery")
		for blocker in blockers: blocker.queue_free()
		await physics_frame
		for step in 4:
			paired_step(Vector3.DOWN*.1,"rest after intrusion")
			await physics_frame
	for actor in actors:
		actor.position += Vector3(.7,.08,.5)
	check(not actors[1]._can_reuse_level_contact(actors[1].position),"knockback invalidates floor result")
	for step in 12:
		await physics_frame
		paired_step(Vector3(0,-.2-step*.1,0),"ground after knockback")
	for i in 2:
		var ramp := BoxShape3D.new()
		ramp.size = Vector3(3,.4,2)
		var support := body(spaces[i],ramp,Vector3(0,.5,0))
		support.rotation.z = .2
		actors[i].position = Vector3(0,1,0)
	for step in 25:
		await physics_frame
		paired_step(Vector3(.2,-1,0),"slope")
	check(not actors[1]._can_reuse_level_contact(actors[1].position),"slope keeps native contact")
	for floor_body in floors:
		floor_body.position.y = -2
	for actor in actors:
		actor.position = Vector3(3,0,0)
	for step in 35:
		await physics_frame
		paired_step(Vector3(0,-1-step*.2,0),"support drop")
	print("ENEMY_FLOOR_CONTACT checks=",checks," failures=",failures)
	quit(1 if failures else 0)

func paired_step(motion: Vector3, phase: String) -> void:
	for actor in actors:
		actor.velocity = motion
	actors[0].move_and_slide()
	actors[1]._slide_on_terrain()
	check(actors[0].position.distance_to(actors[1].position)<.00001 and actors[0].velocity.is_equal_approx(actors[1].velocity)
		and actors[0].is_on_floor()==actors[1].is_on_floor() and actors[0].is_on_wall()==actors[1].is_on_wall()
		and actors[0].get_slide_collision_count()==actors[1].get_slide_collision_count(),phase)
