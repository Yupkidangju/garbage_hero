extends "res://scripts/enemy.gd"

var probe
var bound_end := 0
var resting := false
var last_position := Vector3.INF

func _ready() -> void:
	probe = Engine.get_singleton("CombatFrameProbe")
	super()

func _physics_process(dt: float) -> void:
	var start := Time.get_ticks_usec()
	bound_end = 0
	super(dt)
	var end := Time.get_ticks_usec()
	probe.enemy_us += end-start
	probe.actor_calls += 1
	if bound_end:
		# bound_motion 이후의 원본 경로는 move_and_slide와 이동 결과 검사다.
		probe.slide_us += end-bound_end
		if resting:
			probe.rest_calls += 1
			probe.rest_us += end-bound_end
			if global_position == last_position and is_on_floor_only():
				probe.settled_calls += 1

func bound_motion(dt: float) -> void:
	var start := Time.get_ticks_usec()
	super(dt)
	bound_end = Time.get_ticks_usec()
	resting = velocity.x == 0 and velocity.z == 0 and velocity.y < 0 and is_on_floor()
	last_position = global_position
	probe.bound_us += bound_end-start

func mark(at:Vector3,dir:Vector3,shape:String,extent:float,breadth:float,angle:float,delay:float,active:float,style:String="",extra:String="")->void:
	var start := Time.get_ticks_usec()
	super(at,dir,shape,extent,breadth,angle,delay,active,style,extra)
	probe.mark_us += Time.get_ticks_usec()-start
