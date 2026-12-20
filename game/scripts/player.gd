extends CharacterBody3D

signal died
signal health_changed(current: int, maximum: int)
signal cue(kind: String)

const MoveBook = preload("res://data/combat_moves.gd")
const CombatFX = preload("res://scripts/combat_fx.gd")
const Projectile = preload("res://scripts/hero_projectile.gd")
const Growth = preload("res://data/progression.gd")
const Loot = preload("res://data/loot_rules.gd")
const StatusEffects = preload("res://data/status_effects.gd")
const CharacterInk = preload("res://scripts/character_ink.gd")
const Wardrobe = preload("res://scripts/hero_equipment.gd")
const HERO_PATH := "res://assets/models/hero.glb"
const BASE_HP := 100
const SPEED := 5.0
const SCREEN_RIGHT := Vector3(0.70710678, 0.0, -0.70710678)
const SCREEN_DOWN := Vector3(0.70710678, 0.0, 0.70710678)
const BODY_RADIUS := 0.34

var preview_mode := false
var terrain_world: Node3D

var hp := BASE_HP
var max_hp := BASE_HP
var mp := 30.0
var max_mp := 30
var _spell_power := 10
var _brace_time := 0.0
var _peace_time := 0.0
var _recent_combat := false
var _healing_fraction := 0.0
var facing := Vector3(0.2, 0.0, 0.98).normalized()
var _power := 10
var _critical := 3
var _defense := 0
var _speed := SPEED
var _build_configured := false
var _weapon_type := "sword"
var _has_shield := false
var _grade := 0
var _visible_grade := 0
var _visible_weapon := "sword"
var _ranks := {"hook":1}
var _loadout: Array = ["hook","","",""]
var _gear: Dictionary = {}
var _equipment: Dictionary = {}
var _effects: Dictionary = {}
var _strike_effects: Dictionary = {}
var statuses: Dictionary = {}
var _lifesteal_fraction := 0.0
var _surface := {"kind":"ground", "speed":1.0, "walkable":true}
var _wet_time := 0.0
var _foot_distance := 0.0
var _foot_side := 1
var _preview_accumulator := 0.0
var _blocked_surface_time := 0.0
var _timers := {"dodge":0.0, "hook":0.0, "spin":0.0, "slam":0.0, "volley":0.0, "nova":0.0, "rush":0.0,
	"ignite_slash":0.0, "frost_wave":0.0, "venom_dart":0.0, "shock_stomp":0.0, "aegis_ward":0.0, "war_cry":0.0,
	"brace":0.0, "iron_cleave":0.0, "fortress_roar":0.0,
	"ember":0.0, "glacial_lance":0.0, "arcane_tempest":0.0,
	"piercing_arrow":0.0, "viper_shot":0.0, "rain_of_scrap":0.0}

var _move := ""
var _spec: Dictionary = {}
var _strike_power := 0.0
var _strike_critical := 0
var _frame := 0
var _chain := false
var _hit_ids := {}
var _dodge_safe := false
var _hurt_lock := 0.0
var _hurt_grace := 0.0
var _death_time := 0.0
var _pointer_aim := false
var _wait_for_release := false
var _wait_release_actions: Array[String] = []
var _unpause_grace := 0
var _pending_mouse_attack := false
var _mouse_attack_unhandled := false
var _latched_actions: Dictionary = {}
var _keyboard_aim := false
var _crit_damage_mult := 1.5
var _rng := RandomNumberGenerator.new()

var _pivot := Node3D.new()
var _camera := Camera3D.new()
var _fx := CombatFX.new()
var _skeleton: Skeleton3D
var _grip_bone := -1
var _nock_bone := -1
var _base_bone := -1
var _tip_bone := -1
var _grade_nodes: Array[Node3D] = []
var _equipment_meshes := {}
var _tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback
var _clips := {}
var _clip_speed := 1.0
var _hitstop := 0
var _hold_impact_pose := false
var _shake := 0.0
var _shake_age := 0.0
var _shake_enabled := true
var _wardrobe := Wardrobe.new()
var _modeled_slots: Dictionary = {}


func _ready() -> void:
	if not preview_mode:
		add_to_group("player")
	collision_layer = 0 if preview_mode else 2
	collision_mask = 0 if preview_mode else 1 | 4
	floor_snap_length = 0.35
	floor_constant_speed = true
	floor_block_on_wall = true
	var body_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.52
	capsule.radius = BODY_RADIUS
	body_shape.shape = capsule
	body_shape.position.y = capsule.height * 0.5
	body_shape.disabled = preview_mode
	add_child(body_shape)
	_pivot.name = "Facing"
	add_child(_pivot)
	_turn_to(facing)
	var shadow := MeshInstance3D.new()
	var shadow_plane := PlaneMesh.new()
	shadow_plane.size = Vector2(0.88, 0.60)
	shadow.mesh = shadow_plane
	var shadow_material := ShaderMaterial.new()
	shadow_material.shader = preload("res://assets/models/foot_shadow.gdshader")
	shadow_material.render_priority = -6
	shadow.material_override = shadow_material
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.position.y = 0.053
	_pivot.add_child(shadow)
	_install_art()
	_camera.name = "FieldCamera"
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = 15.0
	_camera.near = 0.12
	_camera.far = 100.0
	if not preview_mode:
		add_child(_camera)
	var axis := SCREEN_DOWN*cos(deg_to_rad(38.0)) + Vector3.UP*sin(deg_to_rad(38.0))
	_camera.position = Vector3.UP*0.65 + axis*24.0
	_camera.basis = Basis.looking_at(-axis)
	_camera.current = not preview_mode
	_fx.name = "AttackEffects"
	_fx.top_level = true
	add_child(_fx)
	_fx.global_transform = Transform3D.IDENTITY
	if preview_mode:
		set_process_input(false)
		set_physics_process(false)
		_fx.set_process(false)
	health_changed.emit(hp, max_hp)


func configure(gear: Dictionary, first_merge: bool, forest_clear: bool) -> void:
	var ranks := {"hook":1, "spin":int(first_merge), "slam":int(forest_clear)}
	var slots := ["hook", "spin" if first_merge else "", "slam" if forest_clear else ""]
	configure_build(gear, gear, {"ranks":ranks, "loadout":slots}, {})


func configure_build(gear: Dictionary, stats: Dictionary, progression: Dictionary, equipment: Dictionary) -> void:
	_power = maxi(1, int(stats.get("atk", 4)))
	_spell_power = maxi(1,int(stats.get("spell_power",_power)))
	max_mp = maxi(1,int(stats.get("max_mp",30)))
	mp = minf(mp,max_mp) if _build_configured else float(max_mp)
	_critical = clampi(int(stats.get("crit", 0)), 0, 100)
	_defense = maxi(0, int(stats.get("defense", 0)))
	_speed = maxf(0.1, float(stats.get("speed", SPEED)))
	var previous_max := max_hp
	max_hp = maxi(1, int(stats.get("max_hp", BASE_HP)))
	hp = mini(hp, max_hp) if _build_configured else max_hp
	_build_configured = true
	_weapon_type = str(gear.get("weapon_type", "sword"))
	_gear = gear.duplicate(true)
	_equipment = equipment.duplicate(true)
	_effects = stats.get("effects", {}).duplicate(true)
	if stats.has("crit_damage_multiplier"):
		_crit_damage_mult = float(stats.crit_damage_multiplier)
	else:
		var gear_crit := 0
		for item: Dictionary in equipment.values():
			gear_crit += int(item.get("crit",0))
		_crit_damage_mult = Growth.crit_damage_multiplier(progression,{"crit":gear_crit})
	_grade = int(gear.get("grade", -1))
	var shield: Dictionary = equipment.get("shield", {})
	_has_shield = not shield.is_empty() and _weapon_type in ["sword", "mace"]
	_ranks = progression.get("ranks", {}).duplicate()
	_loadout = progression.get("loadout", []).duplicate()
	if _move.is_empty():
		_update_gear_mesh()
	if previous_max != max_hp:
		health_changed.emit(hp, max_hp)


func set_camera_mode(indoor: bool) -> void:
	var axis := SCREEN_DOWN * cos(deg_to_rad(38.0)) + Vector3.UP * sin(deg_to_rad(38.0))
	_camera.size = 11.2 if indoor else 15.0
	var focus_offset := (Vector3.UP * 1.25 - SCREEN_DOWN * 1.85) if indoor else Vector3.UP * 0.65
	_camera.position = focus_offset + axis * 24.0


func restore_full() -> void:
	if hp <= 0 or preview_mode:
		return
	hp = max_hp
	mp = float(max_mp)
	_healing_fraction = 0.0
	health_changed.emit(hp, max_hp)


func bind_terrain(world: Node3D) -> void:
	terrain_world = null if preview_mode else world


func mark_combat() -> void:
	_recent_combat = true
	_peace_time = 0.0
	_healing_fraction = 0.0


func combat_recent() -> bool:
	return _recent_combat


func heal(amount: int, apply_status_mult: bool = true) -> int:
	if hp <= 0 or preview_mode:
		return 0
	var mult := StatusEffects.heal_mult(statuses) if apply_status_mult else 1.0
	var adjusted := maxi(0, roundi(float(amount) * mult))
	var gain := clampi(adjusted, 0, max_hp - hp)
	if gain > 0:
		hp += gain
		health_changed.emit(hp,max_hp)
	return gain


func restore_mp(amount: int) -> int:
	if hp <= 0 or preview_mode or amount <= 0:
		return 0
	var before := floori(mp)
	mp = minf(float(max_mp), mp + float(amount))
	return floori(mp) - before


func apply_status(kind: String, duration: float = -1.0, power_val: float = -1.0) -> bool:
	if hp <= 0 or preview_mode:
		return false
	var applied := StatusEffects.apply(statuses, kind, duration, power_val, false, false, false)
	if applied:
		if kind == "stun":
			interrupt_action()
		elif kind == "shield":
			health_changed.emit(hp, max_hp)
	return applied


func apply_elixir(elixir_id: String) -> bool:
	if elixir_id not in StatusEffects.ELIXIR_IDS:
		return false
	return apply_status(elixir_id, 30.0, -1.0)


func active_statuses() -> Array[Dictionary]:
	return StatusEffects.view_list(statuses)


func shield_amount() -> int:
	return StatusEffects.shield_amount(statuses)


func interrupt_action() -> void:
	velocity = Vector3.ZERO
	_move = ""
	_spec = {}
	_frame = 0
	_chain = false
	_hit_ids.clear()
	_dodge_safe = false
	_hitstop = 0
	_hold_impact_pose = false
	_latched_actions.clear()
	_pending_mouse_attack = false
	_mouse_attack_unhandled = false
	if not preview_mode:
		collision_mask = 1 | 4
	_fx.interrupt()
	_update_gear_mesh()
	if _hurt_lock <= 0.0 and hp > 0:
		_play("Locomotion")


func tick_recovery(delta: float, field: bool, threat: bool) -> void:
	if preview_mode or hp <= 0 or delta <= 0:
		return
	_brace_time = maxf(0.0,_brace_time-delta)
	if threat:
		mark_combat()
	var until_safe := maxf(0.0,5.0-_peace_time)
	var combat_seconds := delta if threat else (minf(delta,until_safe) if _recent_combat else 0.0)
	var safe_seconds := 0.0 if threat else maxf(0.0,delta-until_safe)
	if not threat:
		_peace_time = minf(5.0,_peace_time+delta)
		_recent_combat = _recent_combat and _peace_time < 5.0
	mp = minf(max_mp, mp+combat_seconds+3.0*(delta-combat_seconds))
	if field and hp < max_hp:
		_healing_fraction += max_hp*0.01*safe_seconds
		var whole := floori(_healing_fraction+0.000001)
		_healing_fraction -= whole
		heal(whole)
	if hp >= max_hp:
		_healing_fraction = 0.0


func terrain_state() -> Dictionary:
	var state := _surface.duplicate()
	state.wet_seconds = _wet_time
	state.blocked_kind = "deep" if _blocked_surface_time > 0.0 else ""
	return state


func preview_cast(action: String) -> bool:
	if not preview_mode or not MoveBook.MOVES.has(action):
		return false
	position = Vector3.ZERO
	velocity = Vector3.ZERO
	_move = ""
	_hurt_lock = 0.0
	_hitstop = 0
	_hold_impact_pose = false
	_preview_accumulator = 0.0
	_fx.interrupt()
	for child in get_children():
		if child is Projectile:
			child.queue_free()
	_start_move(action, Vector3.FORWARD)
	return true


func preview_tick(delta: float) -> void:
	if not preview_mode or delta <= 0.0:
		return
	_preview_accumulator += minf(delta, 0.25)
	while _preview_accumulator >= 1.0/60.0:
		_preview_accumulator -= 1.0/60.0
		for key in _timers:
			_timers[key] = maxf(0.0, float(_timers[key])-1.0/60.0)
		if not _move.is_empty():
			_tick_move(1.0/60.0)
		_animate(1.0/60.0)
		_sample_blade()
		if hp > 0 and _hurt_lock <= 0.0 and not StatusEffects.is_stunned(statuses):
			_advance_action_frame()
		for child in get_children():
			if child is Projectile and not child.is_queued_for_deletion():
				child.advance(1.0/60.0)
	_fx._process(delta)


func set_feedback(shake_enabled: bool, reduced_flash: bool) -> void:
	_shake_enabled = shake_enabled
	_fx.reduced_flash = reduced_flash


func _emit_cue(kind: String) -> void:
	if not preview_mode:
		cue.emit(kind)


func _exit_tree() -> void:
	if is_instance_valid(_camera) and not _camera.is_inside_tree():
		_camera.free()


func cooldowns() -> Dictionary:
	var slots := {"dodge":_timers.dodge}
	for i in MoveBook.SLOT_ACTIONS.size():
		slots[MoveBook.SLOT_ACTIONS[i]] = _timers.get(_slot_skill(i), 0.0)
	return slots


func _slot_skill(index: int) -> String:
	return str(_loadout[index]) if index < _loadout.size() else ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_unpause_grace = 2
		_wait_release_actions.clear()
		for act_name: String in ["attack", "dodge", "hook", "spin", "slam", "skill_4"]:
			if Input.is_action_pressed(act_name):
				_wait_release_actions.append(act_name)
		_wait_for_release = "attack" in _wait_release_actions
		_latched_actions.clear()
		_pending_mouse_attack = false
		_mouse_attack_unhandled = false


func _input(event: InputEvent) -> void:
	if preview_mode:
		return
	if event is InputEventMouseMotion:
		if event.relative.length_squared() > 0.1:
			_pointer_aim = true
			_keyboard_aim = false
	elif event is InputEventMouseButton and event.pressed and event.is_action_pressed("attack"):
		_pending_mouse_attack = true
		_mouse_attack_unhandled = false
	elif event is InputEventKey and event.pressed and event.is_action_pressed("attack"):
		_pointer_aim = false
		_keyboard_aim = true


func _unhandled_input(event: InputEvent) -> void:
	if preview_mode or hp <= 0:
		return
	if event.is_action_pressed("attack"):
		_pointer_aim = event is InputEventMouseButton
		_keyboard_aim = not _pointer_aim
		if event is InputEventMouseButton:
			_mouse_attack_unhandled = true
		_latched_actions["attack"] = true
	elif event.is_action_pressed("dodge"):
		_latched_actions["dodge"] = true
	else:
		for act_name: String in MoveBook.SLOT_ACTIONS:
			if event.is_action_pressed(act_name):
				_latched_actions[act_name] = true
				break


func _physics_process(delta: float) -> void:
	if preview_mode:
		return
	_refresh_surface(delta)
	for key in _timers:
		_timers[key] = maxf(0.0, float(_timers[key])-delta)
	_hurt_grace = maxf(0.0, _hurt_grace-delta)
	_dodge_safe = false
	var st_tick: Dictionary = StatusEffects.tick(statuses, delta)
	var dot_dmg := int(st_tick.get("dot_damage", 0))
	if dot_dmg > 0 and hp > 0:
		var abs_res := StatusEffects.absorb_shield(statuses, dot_dmg)
		var rem_dot := int(abs_res.remaining)
		if rem_dot > 0:
			hp = maxi(0, hp - rem_dot)
			if hp <= 0:
				interrupt_action()
				_death_time = 0.62
				_play("Death", _death_time)
				_emit_cue("death")
			health_changed.emit(hp, max_hp)
		elif int(abs_res.absorbed) > 0:
			health_changed.emit(hp, max_hp)
	var expired: Array = st_tick.get("expired", [])
	if "shield" in expired:
		health_changed.emit(hp, max_hp)
	var spd_mult := StatusEffects.speed_mult(statuses)
	if not preview_mode:
		var pass_through := _move in ["dodge", "rush"] and _frame >= int(_spec.get("windup", 0)) and _frame < int(_spec.get("windup", 0)) + int(_spec.get("active", 0))
		collision_mask = 1 if pass_through else (1 | 4)
	for i in range(_wait_release_actions.size() - 1, -1, -1):
		if not Input.is_action_pressed(_wait_release_actions[i]):
			_wait_release_actions.remove_at(i)
	_wait_for_release = "attack" in _wait_release_actions
	if _unpause_grace > 0:
		_unpause_grace -= 1
	var motion := Vector3.ZERO
	if hp <= 0:
		_death_time -= delta
		if _death_time <= 0:
			set_physics_process(false)
			died.emit()
			return
	elif _hurt_lock > 0.0:
		_hurt_lock -= delta
		if _hurt_lock <= 0.0:
			_play("Locomotion")
	elif StatusEffects.is_stunned(statuses):
		motion = Vector3.ZERO
	else:
		var stick := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var walk := SCREEN_RIGHT*stick.x + SCREEN_DOWN*stick.y
		var mouse_blocked := _pending_mouse_attack and not _mouse_attack_unhandled
		var raw_attack := _latched_actions.has("attack") or (Input.is_action_just_pressed("attack") and not mouse_blocked)
		var pressed := raw_attack and not _wait_for_release and _unpause_grace == 0
		_handle_controls(walk, pressed)
		if _move.is_empty():
			motion = walk * _speed * spd_mult
			var aim := _aim(walk)
			if not aim.is_zero_approx():
				_turn_to(facing.lerp(aim.normalized(), 1.0-exp(-22.0*delta)) if facing.dot(aim)>-0.98 else aim)
		else:
			motion = _tick_move(delta)
		if _tree != null:
			_tree.set("parameters/Locomotion/blend_position", minf(1.0, motion.length()/SPEED))
	_latched_actions.clear()
	_pending_mouse_attack = false
	_mouse_attack_unhandled = false
	var safe_motion := _constrained_motion(motion * delta, true)/delta
	velocity.x = safe_motion.x
	velocity.z = safe_motion.z
	velocity.y = minf(0.0, velocity.y) if is_on_floor() else maxf(-30.0, velocity.y-22.0*delta)
	var before := global_position
	move_and_slide()
	_surface_feedback(global_position-before)
	_animate(delta)
	_sample_blade()
	if hp > 0 and _hurt_lock <= 0.0 and not StatusEffects.is_stunned(statuses):
		_advance_action_frame()


func _sample_blade() -> void:
	if (_fx.ribbon_live or _visible_grade >= 5) and _base_bone >= 0 and _tip_bone >= 0:
		var base := _bone_world(_base_bone)
		var tip := _bone_world(_tip_bone)
		if (_visible_weapon in MoveBook.WEAPON_ATTACKS or _modeled_slots.get("weapon",false)) and _grip_bone >= 0:
			base = _bone_world(_grip_bone)
			if _visible_weapon == "bow" and _nock_bone >= 0:
				tip = _bone_world(_nock_bone)
			else:
				tip = base.direction_to(tip) * _weapon_tip_length() + base
		_fx.blade_sample(base, tip)
		_fx.enchanted_blade(_visible_grade, base, tip)


func _advance_action_frame() -> void:
	if not _move.is_empty():
		_frame += 1
		if _frame >= int(_spec.windup)+int(_spec.active)+int(_spec.recovery):
			_finish_move()


func _refresh_surface(delta: float) -> void:
	_wet_time = maxf(0.0, _wet_time-delta)
	_blocked_surface_time = maxf(0.0,_blocked_surface_time-delta)
	if is_instance_valid(terrain_world):
		_surface = terrain_world.call("movement_surface_at", global_position) if terrain_world.has_method("movement_surface_at") else terrain_world.call("surface_at", global_position)
	else:
		_surface = {"kind":"ground", "speed":1.0, "walkable":true}
	if _surface.get("kind", "ground") in ["shallow", "swamp"]:
		_wet_time = 3.5


func _constrained_motion(displacement: Vector3, slow: bool) -> Vector3:
	if not is_instance_valid(terrain_world):
		return displacement
	if slow:
		var mult := clampf(float(_surface.get("speed", 1.0)), 0.0, 1.0)
		if mult <= 0.01 and not displacement.is_zero_approx():
			# 깊은 물/경계 안에 밀려 들어왔을 때 탈출 이동이 영구 정지하지 않도록 최소 속도를 보장한다.
			mult = 0.55
		displacement *= mult
	var adjusted: Vector3 = terrain_world.call("constrain_motion", global_position, displacement, BODY_RADIUS)
	if adjusted.distance_squared_to(displacement)>0.000001:
		var probe_pos := global_position+displacement+displacement.normalized()*BODY_RADIUS
		var intended: Dictionary = terrain_world.call("movement_surface_at", probe_pos) if terrain_world.has_method("movement_surface_at") else terrain_world.call("surface_at", probe_pos)
		if str(intended.get("kind","")) == "deep":
			_blocked_surface_time = 0.8
	return adjusted


func _surface_feedback(displacement: Vector3) -> void:
	if not is_on_floor() or hp <= 0:
		return
	_foot_distance += Vector2(displacement.x,displacement.z).length()
	if _foot_distance < 0.62:
		return
	_foot_distance = fmod(_foot_distance,0.62)
	_foot_side *= -1
	var at := global_position + facing.cross(Vector3.UP)*float(_foot_side)*0.14
	_fx.footfall(at, facing, str(_surface.get("kind","ground")), _wet_time > 0.0)


func _handle_controls(walk: Vector3, attack_pressed: bool) -> void:
	var dodge_ok := _unpause_grace == 0 and "dodge" not in _wait_release_actions
	var dodge_pressed: bool = dodge_ok and (_latched_actions.has("dodge") or Input.is_action_just_pressed("dodge")) and _timers.dodge <= 0.0
	if _move.is_empty():
		if dodge_pressed:
			_start_move("dodge", walk.normalized() if not walk.is_zero_approx() else facing)
			return
		for i in MoveBook.SLOT_ACTIONS.size():
			var act_name: String = MoveBook.SLOT_ACTIONS[i]
			var skill := _slot_skill(i)
			var slot_ok := _unpause_grace == 0 and act_name not in _wait_release_actions
			if slot_ok and (_latched_actions.has(act_name) or Input.is_action_just_pressed(act_name)) and int(_ranks.get(skill, 0)) > 0 and _timers.get(skill, 1.0) <= 0.0:
				_start_move(skill, _aim(facing))
				return
		if attack_pressed:
			_start_move("attack1", _aim(facing))
	elif _move.begins_with("attack") or _move in MoveBook.WEAPON_ATTACKS:
		var remaining := int(_spec.windup)+int(_spec.active)+int(_spec.recovery)-_frame
		if remaining <= 6 and dodge_pressed:
			_fx.interrupt()
			_start_move("dodge", walk.normalized() if not walk.is_zero_approx() else facing)
		elif remaining <= 8 and attack_pressed and _move != "attack3":
			_chain = true


func _aim(fallback: Vector3) -> Vector3:
	if not _pointer_aim or _keyboard_aim:
		return fallback
	var mouse := get_viewport().get_mouse_position()
	var start := _camera.project_ray_origin(mouse)
	var ray := _camera.project_ray_normal(mouse)
	var query := PhysicsRayQueryParameters3D.create(start, start+ray*80.0, 4)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var ground: Variant = Plane(Vector3.UP, global_position.y).intersects_ray(start, ray)
	if not hit.is_empty() and hit.collider is Node3D and hit.collider.is_in_group("enemies"):
		ground = hit.collider.global_position
	if ground is Vector3:
		var toward: Vector3 = ground-global_position
		toward.y = 0.0
		if toward.length_squared() > 0.02:
			return toward.normalized()
	return fallback


func _turn_to(direction: Vector3) -> void:
	if direction.is_zero_approx():
		return
	facing = direction.normalized()
	_pivot.rotation.y = atan2(-facing.x, -facing.z)


func _start_move(action: String, direction: Vector3) -> void:
	if action == "attack1" and _weapon_type in MoveBook.WEAPON_ATTACKS:
		action = _weapon_type
	var spec := MoveBook.for_gear(action,_gear)
	var cost := int(spec.get("mana",0))
	if not preview_mode:
		if mp < cost:
			_emit_cue("low_mana")
			return
		mp -= cost
		if action != "dodge":
			mark_combat()
	_move = action
	_spec = spec
	_strike_effects = {}
	for ek: String in Loot.EFFECT_KEYS:
		if ek in Loot.EFFECT_INT_KEYS:
			_strike_effects[ek] = clampi(int(_effects.get(ek, 0)), 0, int(Loot.EFFECT_CAPS[ek]))
		else:
			_strike_effects[ek] = clampf(float(_effects.get(ek, 0.0)), 0.0, float(Loot.EFFECT_CAPS[ek]))
	if action in ["hook","spin","slam","nova","rush","ignite_slash","frost_wave","shock_stomp","war_cry","iron_cleave","fortress_roar","arcane_tempest"] and _spec.has("range"):
		_spec.range *= 1.0+float(_strike_effects.area)
		if _spec.has("width"):
			_spec.width *= 1.0+float(_strike_effects.area)
	var power := _spell_power if action in ["staff","nova","ember","frost_wave","glacial_lance","arcane_tempest"] else _power
	_strike_power = power * float(_spec.get("power", 0.0)) * Growth.damage_multiplier(int(_ranks.get(action, 1))) * StatusEffects.damage_mult(statuses)
	_strike_critical = _critical
	_frame = 0
	_chain = false
	_hit_ids.clear()
	_turn_to(direction)
	if _spec.has("cooldown"):
		var cd_mult := 1.0 if action == "dodge" else maxf(0.50, 1.0 - float(_strike_effects.cdr) - StatusEffects.cdr_bonus(statuses))
		_timers[action] = float(_spec.cooldown) * cd_mult
	_play(_spec.clip, (float(_spec.windup)+float(_spec.active)+float(_spec.recovery))/60.0)
	if action == "dodge":
		_emit_cue("dodge")


func _tick_move(delta: float) -> Vector3:
	var tick := _frame - int(_spec.windup)
	if tick < 0:
		return Vector3.ZERO
	if tick >= int(_spec.active):
		_fx.end_ribbon()
		if _move == "dodge" and tick == int(_spec.active):
			_fx.dust(global_position, -facing)
		return Vector3.ZERO
	match _move:
		"dodge":
			_dodge_safe = true
			if tick == 0:
				_fx.dust(global_position, -facing)
			return facing * float(_spec.distance)/(float(_spec.active)*delta)
		"hook":
			if tick == 0:
				_hook()
		"brace":
			if tick == 0:
				var rank_b := maxi(1, int(_ranks.get("brace", 1)))
				_brace_time = 3.0
				apply_status("shield", 4.0, float(roundi(float(max_hp) * (0.08 + 0.05 * float(rank_b)))))
				_fx.nova(global_position,facing,0.95)
				_emit_cue("nova")
		"aegis_ward":
			if tick == 0:
				var rank_a := maxi(1, int(_ranks.get("aegis_ward", 1)))
				apply_status("shield", 6.0, float(roundi(float(max_hp) * (0.22 + 0.05 * float(rank_a)))))
				_fx.nova(global_position,facing,1.4)
				_emit_cue("nova")
		"war_cry":
			if tick == 0:
				apply_status("berserk", 6.0, 0.25)
				_fx.nova(global_position,facing,float(_spec.range))
				_emit_cue("nova")
				_sector_hits()
		"fortress_roar":
			if tick == 0:
				var rank_f := maxi(1, int(_ranks.get("fortress_roar", 1)))
				apply_status("shield", 6.0, float(roundi(float(max_hp) * (0.20 + 0.04 * float(rank_f)))))
				apply_status("berserk", 5.0, 0.25)
				_fx.nova(global_position,facing,float(_spec.range))
				_emit_cue("nova")
				_sector_hits()
		"bow", "staff", "volley", "ember", "piercing_arrow", "venom_dart", "glacial_lance", "viper_shot", "rain_of_scrap":
			if tick == 0:
				_release_projectiles()
		"nova", "frost_wave":
			if tick == 0:
				_fx.nova(global_position, facing, _spec.range)
				_emit_cue("nova")
				_sector_hits()
		"arcane_tempest":
			if tick == 0 or tick == 12:
				_hit_ids.clear()
				_fx.nova(global_position, facing, _spec.range)
				_emit_cue("nova")
				_sector_hits()
		"shock_stomp", "iron_cleave":
			if tick == 0:
				_fx.begin_ribbon()
				_fx.slam(global_position, facing, _spec.range)
				_emit_cue("slam")
				_sector_hits()
		"ignite_slash":
			if tick == 0:
				_fx.begin_ribbon()
				_fx.strike(global_position, facing, 2, _spec.range)
				_emit_cue("swing2")
				_sector_hits()
		"rush":
			if tick == 0:
				_emit_cue("rush")
			if tick % 3 == 0:
				_fx.dust(global_position, -facing)
			_sector_hits()
			return facing * float(_spec.distance)/(float(_spec.active)*delta)
		"mace", "spear":
			if tick == 0:
				_fx.begin_ribbon()
				if _move == "mace":
					_fx.slam(global_position, facing, _spec.range)
				else:
					_fx.thrust(global_position, facing, _spec.range)
				_emit_cue(_move)
			_sector_hits()
		"spin":
			if tick == 0 or tick == 9:
				_hit_ids.clear()
				_fx.begin_ribbon()
				_fx.spin(global_position, facing, tick/9, _spec.range)
				_emit_cue("spin")
				_sector_hits()
		_:
			if tick == 0:
				_fx.begin_ribbon()
				if _move == "slam":
					_fx.slam(global_position, facing, _spec.range)
					_emit_cue("slam")
				else:
					var step := _move.right(1).to_int()
					_fx.strike(global_position, facing, step, _spec.range)
					_emit_cue("swing%d" % step)
			_sector_hits()
	return Vector3.ZERO


func _finish_move() -> void:
	var next := ""
	if _chain:
		next = "attack1"
		if _weapon_type == "sword" and _move in ["attack1","attack2"]:
			next = "attack2" if _move == "attack1" else "attack3"
	_move = ""
	_chain = false
	_fx.end_ribbon()
	_update_gear_mesh()
	if next.is_empty():
		_play("Locomotion")
	else:
		_start_move(next, _aim(facing))


func _target_radius(enemy: Node3D) -> float:
	return maxf(0.0, float(enemy.get("hit_radius")))


func _sector_hits() -> void:
	if preview_mode or _in_entry_safe_zone():
		return
	var radius := float(_spec.range)
	var half_angle := deg_to_rad(float(_spec.angle)*0.5)
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node3D
		if enemy == null or enemy.is_queued_for_deletion() or _hit_ids.has(enemy.get_instance_id()):
			continue
		var offset := enemy.global_position-global_position
		if absf(offset.y)>1.8:
			continue
		offset.y = 0.0
		var body_radius := _target_radius(enemy)
		if offset.length() > radius+body_radius:
			continue
		if half_angle < PI-0.001 and not offset.is_zero_approx():
			var angle := facing.signed_angle_to(offset.normalized(), Vector3.UP)
			if absf(angle) > half_angle:
				var boundary := facing.rotated(Vector3.UP, signf(angle)*half_angle)
				var nearest := boundary*clampf(offset.dot(boundary), 0.0, radius)
				if nearest.distance_squared_to(offset)>body_radius*body_radius:
					continue
		if not _has_clear_path(enemy):
			continue
		_hit(enemy, Vector3.ZERO)


func _ground_point(pos: Vector3, lift: float = 0.72) -> Vector3:
	if is_instance_valid(terrain_world) and terrain_world.has_method("ground_at"):
		return Vector3(pos.x, float(terrain_world.call("ground_at", pos)) + lift, pos.z)
	return Vector3(pos.x, pos.y + lift, pos.z)


func _in_entry_safe_zone() -> bool:
	if not is_instance_valid(terrain_world) or not terrain_world.has_method("entry_point") or int(terrain_world.get("region")) < 0:
		return false
	var entry: Vector3 = terrain_world.call("entry_point")
	return Vector2(global_position.x - entry.x, global_position.z - entry.z).length_squared() <= 4.0 * 4.0


func _has_clear_path(enemy: Node3D) -> bool:
	return _clear_path_from(global_position, enemy)


func _clear_path_from(start: Vector3, enemy: Node3D) -> bool:
	var finish := enemy.global_position
	var flat_dist := Vector2(finish.x - start.x, finish.z - start.z).length()
	var steps := maxi(1, ceili(flat_dist / 1.1))
	var space := get_world_3d().direct_space_state
	var prev := _ground_point(start, 0.72)
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var sample := start.lerp(finish, t)
		var curr := _ground_point(sample, 0.72)
		var query := PhysicsRayQueryParameters3D.create(prev, curr, 1)
		if not space.intersect_ray(query).is_empty():
			return false
		prev = curr
	return true


func _release_projectiles() -> void:
	if not preview_mode and _in_entry_safe_zone():
		_emit_cue(_move)
		return
	var chest := global_position + Vector3.UP * 0.72
	var base_origin := _bone_world(_grip_bone) if _grip_bone >= 0 else chest
	if _move == "staff" and _tip_bone >= 0:
		base_origin += base_origin.direction_to(_bone_world(_tip_bone)) * _weapon_tip_length()
	if is_instance_valid(terrain_world) and terrain_world.has_method("ground_at"):
		var min_y: float = float(terrain_world.call("ground_at", base_origin)) + 0.38
		base_origin.y = maxf(base_origin.y, min_y)
	var spread := [-17.0, 0.0, 17.0] if _move == "volley" else ([-7.5, 7.5] if _move == "viper_shot" else ([-26.0, -13.0, 0.0, 13.0, 26.0] if _move == "rain_of_scrap" else [0.0]))
	var skill_status := str(_spec.get("status", ""))
	var skill_status_dur := float(_spec.get("status_dur", 0.0))
	var space := get_world_3d().direct_space_state
	for degrees in spread:
		var heading := facing.rotated(Vector3.UP, deg_to_rad(degrees))
		var origin := base_origin
		var pierce := maxi(2, int(_strike_effects.pierce)) if _move in ["piercing_arrow", "glacial_lance"] else int(_strike_effects.pierce)
		var excluded: Array[RID] = []
		var blocked := false
		# 각 탄환별로 근접 벽·적 충돌을 독립 판정해 volley 3발이 1발 피격으로 전탄 증발하지 않게 한다.
		if not preview_mode and not origin.is_equal_approx(chest):
			var pellet_origin := chest + heading * minf(origin.distance_to(chest), 0.95)
			pellet_origin.y = origin.y
			if _move in ["volley", "viper_shot", "rain_of_scrap"]:
				origin = pellet_origin
			var query := PhysicsRayQueryParameters3D.create(chest, origin, 1 | 4)
			query.hit_from_inside = true
			var contact := space.intersect_ray(query)
			if not contact.is_empty():
				var body := contact.collider as Node3D
				if _move == "ember":
					_ember_impact(contact.position,_strike_power,_strike_critical,heading,_strike_effects)
					continue
				if body != null and body.is_in_group("enemies"):
					if body is CollisionObject3D:
						excluded.append(body.get_rid())
					_projectile_hit(body, _strike_power, _strike_critical, heading, _strike_effects, skill_status, skill_status_dur)
					if pierce > 0:
						pierce -= 1
						origin = contact.position
					else:
						blocked = true
				else:
					blocked = true
		if blocked:
			continue
		var reach := maxf(0.15, float(_spec.range) - origin.distance_to(chest))
		var direction := _shot_direction(origin, heading, reach, excluded)
		var shot := Projectile.new()
		shot.preview_mode = preview_mode
		add_child(shot)
		if _move=="ember":
			shot.burst.connect(_ember_impact.bind(_strike_power,_strike_critical,direction,_strike_effects.duplicate()))
		else:
			shot.struck.connect(_projectile_hit.bind(_strike_power, _strike_critical, direction, _strike_effects.duplicate(), skill_status, skill_status_dur))
		shot.launch(_move, origin, direction, _spec.speed, reach, pierce, excluded)
		if preview_mode:
			shot.set_physics_process(false)
	_emit_cue(_move)


func _shot_direction(origin: Vector3, heading: Vector3, reach: float, excluded: Array[RID] = []) -> Vector3:
	if preview_mode:
		return heading
	# 발사 원점(origin) 기준 전방 대상만 조준해 초근접 적에게 역방향 발사되는 현상을 차단한다.
	var deepest := _move in ["piercing_arrow", "glacial_lance"]
	var selected_distance := 0.0 if deepest else reach
	var destination := origin + heading * reach
	for enemy: Node3D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion() or (enemy is CollisionObject3D and enemy.get_rid() in excluded):
			continue
		var offset := enemy.global_position - origin
		var along := Vector3(offset.x, 0.0, offset.z).dot(heading)
		if along <= 0.12 or along > reach or (along < selected_distance if deepest else along > selected_distance):
			continue
		var radius := _target_radius(enemy)
		var flat := Vector3(offset.x, 0.0, offset.z)
		if (flat - heading * along).length_squared() > radius * radius:
			continue
		selected_distance = along
		destination = origin + heading * along + Vector3.UP * (enemy.global_position.y + clampf(radius, 0.16, 1.45) - origin.y)
	var dir := origin.direction_to(destination)
	if Vector3(dir.x, 0.0, dir.z).dot(heading) <= 0.05:
		return heading
	return dir


func _weapon_tip_length() -> float:
	if _modeled_slots.get("weapon",false):
		return _wardrobe.weapon_length
	match _visible_weapon:
		"spear": return 1.52
		"staff": return 1.17
		"mace": return 0.93
	return 1.04


func _projectile_hit(enemy: Node3D, power: float, crit: int, direction: Vector3, effects: Dictionary = {}, skill_status := "", skill_status_dur := 0.0) -> void:
	_deal_hit(enemy, Vector3.ZERO, power, crit, direction, true, effects, skill_status, skill_status_dur)


func _ember_impact(at: Vector3, power: float, crit: int, direction: Vector3, effects: Dictionary) -> void:
	var center := at-direction*0.05
	var blast_r := 2.5 * (1.0 + clampf(float(effects.get("area", 0.0)), 0.0, 0.35))
	_fx.nova(center,direction,blast_r)
	if preview_mode or hp<=0:
		return
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node3D
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		var offset := enemy.global_position-center
		if absf(offset.y)<=2.0 and Vector2(offset.x,offset.z).length()<=blast_r+_target_radius(enemy) and _clear_path_from(center,enemy):
			_deal_hit(enemy,Vector3.ZERO,power,crit,direction,true,effects,"burn",4.0)


func _hook() -> void:
	var reach := float(_spec.range)
	var origin := global_position + Vector3.UP * 0.72
	if preview_mode:
		_fx.hook(origin, facing, reach)
		return
	if _in_entry_safe_zone():
		_emit_cue("hook")
		return
	var steps := maxi(1, ceili(reach / 1.1))
	var space := get_world_3d().direct_space_state
	var prev := _ground_point(global_position, 0.72)
	for i in range(1, steps + 1):
		var d := reach * float(i) / float(steps)
		var curr := _ground_point(global_position + facing * d, 0.72)
		var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(prev, curr, 1))
		if not wall.is_empty():
			reach = Vector2(wall.position.x - global_position.x, wall.position.z - global_position.z).length()
			break
		prev = curr
	var closest: Node3D
	var travel := reach
	for body in get_tree().get_nodes_in_group("enemies"):
		var enemy := body as Node3D
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		var offset := enemy.global_position-global_position
		if absf(offset.y)>1.8:
			continue
		offset.y = 0.0
		var along := offset.dot(facing)
		var radius := float(_spec.width)*0.5 + _target_radius(enemy)
		var lateral := (offset-facing*along).length_squared()
		if along < 0 or lateral>radius*radius:
			continue
		var contact := maxf(0.0, along-sqrt(maxf(0.0, radius*radius-lateral)))
		if contact <= travel and _has_clear_path(enemy):
			closest = enemy
			travel = contact
	_emit_cue("hook")
	_fx.hook(origin, facing, minf(travel + (0.28 if closest != null else 0.0), reach))
	if closest != null:
		var pull := Vector3.ZERO
		if str(closest.get("kind")) == "normal":
			var offset := global_position-closest.global_position
			offset.y = 0.0
			pull = offset.normalized()*clampf(offset.length()-0.9,0.0,2.0)
		_hit(closest, pull)


func _hit(enemy: Node3D, pull: Vector3) -> void:
	_hit_ids[enemy.get_instance_id()] = true
	var skill_status := str(_spec.get("status", ""))
	var skill_status_dur := float(_spec.get("status_dur", 0.0))
	if skill_status in ["shield", "berserk"]:
		skill_status = ""
	if _deal_hit(enemy, pull, _strike_power, _strike_critical, facing, false, _strike_effects, skill_status, skill_status_dur) and _move in ["slam", "mace", "attack3", "shock_stomp", "iron_cleave"]:
		_hold_impact_pose = true
		_shake = maxf(_shake, 0.10 if _move in ["slam", "shock_stomp", "iron_cleave"] else 0.05)


func _deal_hit(enemy: Node3D, pull: Vector3, power: float, crit: int, direction: Vector3, projectile := false, effects: Dictionary = {}, skill_status := "", skill_status_dur := 0.0) -> bool:
	if preview_mode or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
		return false
	var critical := _rng.randf()*100.0 < crit
	var boss_bonus := 1.0 + clampf(float(effects.get("boss_damage", 0.0)), 0.0, 0.30) if (str(enemy.get("kind")) in ["mini", "boss"] or enemy.get("is_named") == true) else 1.0
	var damage := maxi(1, roundi(power * boss_bonus * (_crit_damage_mult if critical else 1.0)))
	var at := enemy.global_position + Vector3.UP*clampf(_target_radius(enemy)*1.4,0.55,1.55)
	var e_hp_raw: Variant = enemy.get("hp")
	var had_shield := e_hp_raw != null and int(e_hp_raw) > 0 and enemy.has_method("shield_amount") and int(enemy.call("shield_amount")) > 0
	var result: Variant
	if projectile:
		result = enemy.call("take_hit", damage, pull, direction)
	else:
		result = enemy.call("take_hit", damage, pull)
	if result is int:
		damage = result
	if damage <= 0:
		if had_shield and enemy.get("hp") != null and int(enemy.get("hp")) > 0:
			mark_combat()
		return false
	mark_combat()
	if enemy.has_method("apply_status"):
		if not skill_status.is_empty():
			enemy.call("apply_status", skill_status, skill_status_dur if skill_status_dur > 0.0 else -1.0, -1.0)
			if not projectile and _move == "arcane_tempest":
				enemy.call("apply_status", "chill", 3.5, -1.0)
		for pair in [["burn_chance","burn"], ["chill_chance","chill"], ["poison_chance","poison"], ["stun_chance","stun"]]:
			var chance := float(effects.get(pair[0], 0.0))
			if chance > 0.0 and _rng.randf() < chance:
				enemy.call("apply_status", pair[1], -1.0, -1.0)
	var mana_gain := int(effects.get("mana_on_hit", 0))
	if mana_gain > 0:
		restore_mp(mana_gain)
	if hp > 0 and hp < max_hp:
		_lifesteal_fraction += damage * clampf(float(effects.get("lifesteal",0.0)),0.0,0.12) * StatusEffects.heal_mult(statuses)
		var healing := floori(_lifesteal_fraction+0.00001)
		if healing > 0:
			_lifesteal_fraction -= healing
			hp = mini(max_hp, hp+healing)
			health_changed.emit(hp,max_hp)
			if hp == max_hp:
				_lifesteal_fraction = 0.0
	_emit_cue("hit")
	_fx.impact(at, direction, damage, critical)
	return true


func take_damage(amount: int, source_enemy: Node3D = null) -> bool:
	if preview_mode or hp <= 0 or amount <= 0 or _dodge_safe or _hurt_grace > 0.0:
		return false
	mark_combat()
	var guard := 0.7 if _brace_time > 0.0 else 1.0
	amount = maxi(1, roundi(float(amount) * guard * StatusEffects.damage_taken_mult(statuses) * 60.0 / (60.0 + float(maxi(0, _defense)))))
	var thorns_ratio := clampf(float(_effects.get("thorns", 0.0)), 0.0, 0.35)
	if thorns_ratio > 0.0 and is_instance_valid(source_enemy) and not source_enemy.is_queued_for_deletion() and source_enemy.has_method("take_hit"):
		var reflect_dmg := maxi(1, roundi(float(amount) * thorns_ratio))
		source_enemy.call("take_hit", reflect_dmg, Vector3.ZERO, Vector3.ZERO, true)
	var abs_res := StatusEffects.absorb_shield(statuses, amount)
	var remaining_dmg := int(abs_res.remaining)
	hp = maxi(0, hp - remaining_dmg)
	_move = ""
	_chain = false
	_hitstop = 0
	_hold_impact_pose = false
	_fx.interrupt()
	_update_gear_mesh()
	_fx.impact(global_position+Vector3.UP, -facing, amount, false, true)
	health_changed.emit(hp, max_hp)
	_shake = 0.08
	if hp <= 0:
		_death_time = 0.62
		_play("Death", _death_time)
		_emit_cue("death")
	else:
		_hurt_grace = 0.48
		_hurt_lock = 0.17
		_play("Hit", _hurt_lock)
		_emit_cue("hurt")
	return true


func apply_knockback(displacement: Vector3) -> void:
	if preview_mode or hp <= 0 or _dodge_safe:
		return
	_refresh_surface(0.0)
	var motion := _constrained_motion(Vector3(displacement.x,0.0,displacement.z),true)
	var count := maxi(1,ceili(motion.length()/0.20))
	var step := motion/float(count)
	for i in count:
		var grounded := step
		if is_instance_valid(terrain_world):
			var next: Dictionary = terrain_world.call("surface_at",global_position+step)
			var lift := float(next.get("height",global_position.y))-global_position.y
			# 지면보다 가파른 수직 차이는 넉백으로 올라탈 수 없다.
			if lift > step.length()+0.03:
				break
			grounded.y = lift
		var blocked := false
		for slide in 4:
			if grounded.is_zero_approx():
				break
			var collision := move_and_collide(grounded)
			if collision == null:
				break
			if collision.get_normal().dot(Vector3.UP) < cos(floor_max_angle):
				blocked = true
				break
			grounded = collision.get_remainder().slide(collision.get_normal())
		if blocked:
			break
	apply_floor_snap()
	velocity.y = minf(0.0,velocity.y)


func _install_art() -> void:
	if not ResourceLoader.exists(HERO_PATH):
		push_warning("Hero model is missing: " + HERO_PATH)
		return
	var packed := load(HERO_PATH) as PackedScene
	if packed == null:
		return
	var model := packed.instantiate() as Node3D
	_pivot.add_child(model)
	CharacterInk.apply(model)
	for item in model.find_children("*", "Node3D", true, false):
		if str(item.name).begins_with("Grade") or str(item.name).begins_with("WeaponBase"):
			_grade_nodes.append(item)
		elif str(item.name).begins_with("Loadout"):
			_equipment_meshes[str(item.name).trim_prefix("Loadout").to_lower()] = item
	_update_gear_mesh()
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		_skeleton = skeletons[0]
		_grip_bone = _skeleton.find_bone("WeaponGrip")
		_nock_bone = _skeleton.find_bone("BowNock")
		_base_bone = _skeleton.find_bone("SwordBase")
		_tip_bone = _skeleton.find_bone("SwordTip")
		_wardrobe.install(_skeleton)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_install_animations(players[0])
	_update_gear_mesh()


func _update_gear_mesh() -> void:
	_visible_weapon = _weapon_type
	_visible_grade = _grade
	_modeled_slots = _wardrobe.refresh(_gear,_equipment,_has_shield)
	if _visible_grade < 5:
		_fx.enchanted_blade(_visible_grade, Vector3.ZERO, Vector3.ZERO)
	for item in _grade_nodes:
		var label := str(item.name)
		var rank := label.substr(5,1).to_int() if label.begins_with("Grade") else 0
		item.visible = _weapon_type == "sword" and _grade >= rank and (not _modeled_slots.get("weapon",false) or (rank > 0 and int(_gear.get("design",-1)) == 0))
	for key in _equipment_meshes:
		_equipment_meshes[key].visible = (_has_shield and not _modeled_slots.get("shield",false)) if key == "shield" else (key == _weapon_type and not _modeled_slots.get("weapon",false))


func _install_animations(player: AnimationPlayer) -> void:
	var machine := AnimationNodeStateMachine.new()
	var locomotion := AnimationNodeBlendSpace1D.new()
	locomotion.min_space = 0.0
	locomotion.max_space = 1.0
	for name_key in player.get_animation_list():
		var clip := str(name_key).get_slice("|",str(name_key).count("|")).get_file()
		if clip not in ["Idle","Run","Dodge","Attack1","Attack2","Attack3","Hook","Spin","Slam","Hit","Death",
				"BowDraw","StaffCast","MaceCrush","SpearThrust","Volley","Nova","Rush"]:
			continue
		var animation := player.get_animation(name_key)
		_clips[clip] = animation.length
		var node := AnimationNodeAnimation.new()
		node.animation = name_key
		if clip == "Idle" or clip == "Run":
			animation.loop_mode = Animation.LOOP_LINEAR
			locomotion.add_blend_point(node, 0.0 if clip == "Idle" else 1.0, -1, clip)
		else:
			machine.add_node(clip, node)
	machine.add_node("Locomotion", locomotion)
	_tree = AnimationTree.new()
	_tree.name = "HeroAnimationTree"
	_tree.tree_root = machine
	_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_pivot.add_child(_tree)
	_tree.anim_player = _tree.get_path_to(player)
	_tree.root_node = _tree.get_path_to(player.get_node(player.root_node))
	_tree.active = true
	_playback = _tree.get("parameters/playback")
	_play("Locomotion")
	_tree.advance(0)


func _play(clip: String, duration := 0.0) -> void:
	if _playback == null or (clip != "Locomotion" and not _clips.has(clip)):
		return
	_playback.start(clip, true)
	_clip_speed = float(_clips.get(clip, 1.0))/duration if duration > 0.0 else 1.0


func _animate(delta: float) -> void:
	if _hold_impact_pose:
		if _tree != null:
			_tree.advance(delta*_clip_speed)
		_hitstop = 3
		_hold_impact_pose = false
	elif _hitstop > 0:
		_hitstop -= 1
	elif _tree != null:
		_tree.advance(delta*_clip_speed)
	_shake_age += delta
	_shake = maxf(0.0, _shake-delta*0.62)
	if is_instance_valid(_camera):
		_camera.h_offset = sin(_shake_age*95.0)*_shake if _shake_enabled else 0.0
		_camera.v_offset = cos(_shake_age*77.0)*_shake*0.52 if _shake_enabled else 0.0


func _bone_world(index: int) -> Vector3:
	return _skeleton.to_global(_skeleton.get_bone_global_pose(index).origin)
