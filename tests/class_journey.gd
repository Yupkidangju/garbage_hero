extends "first_expedition.gd"

# 실제 슬롯에 타이틀부터 재접속까지 키와 마우스로 진행한다. 세션 상태는 판정에만 읽는다.
var job := "warrior"
var phase := "accept"
var paid := 0
var healed := 0
var money_at_claim := 0
var first_weapon := -1
var last_stage := -1
var class_cast := false
var starter_drops := {}
var stone_used := false

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--job="): job=arg.trim_prefix("--job=")
	folder=DirAccess.create_temp("garbagehero-journey-"+job)
	OS.set_environment("GARBAGEHERO_SAVE_DIR",folder.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH",folder.get_current_dir().path_join("settings.cfg"))
	root.size=Vector2i(1280,720)
	_run.call_deferred()

func activate(scope: Node,id: String) -> bool:
	var button: Button = scope.find_child(id,true,false)
	if not button or not button.is_visible_in_tree() or button.disabled:
		return false
	button.grab_focus()
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=KEY_ENTER
		event.physical_keycode=KEY_ENTER
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	return true

func open_title() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game=current_scene
	await process_frame

func _run() -> void:
	started=Time.get_ticks_msec()
	await open_title()
	for id in ["NewGame","Slot1","Class"+job.capitalize(),"StartDifficulty0"]:
		if not await activate(game.title_screen,id):
			_stop(false,"title "+id)
			return
	if not is_instance_valid(game.player) or game.snapshot.progression.job!=job:
		_stop(false,"job selection")
		return
	first_weapon=game.snapshot.equipped.design
	game.session.changed.connect(observe_drops)
	_mark("title_"+job)
	while ticks<36000:
		await physics_frame
		ticks+=1
		_release_pulses()
		if game.region>=0 and is_instance_valid(game.player) and last_stage!=game.player.get_instance_id():
			last_stage=game.player.get_instance_id()
			trips+=1
			game.player.died.connect(func(): deaths+=1)
		if is_instance_valid(game.error_layer):
			_stop(false,"save error")
			return
		if ticks%600==0:
			print("JOURNEY ",job," ",ticks," ",phase," ",_status()," damage=",game.player.max_hp-game.player.hp)
		if game.transitioning or ticks<next_ui:
			continue
		if game.hud.panel_open():
			_stop_walking()
			if game.hud.active=="elder":
				if phase=="accept" and await activate(game.hud,"AcceptQuest"):
					if not game.snapshot.quests[0].accepted:
						_stop(false,"first quest not accepted")
						return
					_mark("elder_accepted")
					phase="depart"
				elif phase=="claim":
					money_at_claim=game.snapshot.coins
					if not await activate(game.hud,"Claim") or not game.snapshot.quests[0].claimed or game.snapshot.coins != money_at_claim + game.snapshot.quests[0].reward:
						_stop(false,"quest reward")
						return
					_mark("reward")
					break
				_tap(KEY_ESCAPE)
			elif game.hud.active=="coach":
				await activate(game.hud,"Route0")
				if not await activate(game.hud,"Depart"):
					_stop(false,"depart")
					return
				if phase=="depart": phase="hunt"
			elif game.hud.active=="healer":
				var balance: int=game.snapshot.coins
				var missing: int=game.player.max_hp-game.player.hp
				if missing>0 and await activate(game.hud,"Heal"):
					paid=balance-game.snapshot.coins
					healed=missing
					if game.player.hp!=game.player.max_hp or paid!=ceili(missing/10.0):
						_stop(false,"paid recovery amount")
						return
					_mark("paid_heal")
					phase="home" if game.snapshot.first_merge else "hunt"
				else:
					phase="wound"
				_tap(KEY_ESCAPE)
			next_ui=ticks+5
		elif game.region<0:
			var id:="elder" if phase in ["accept","claim","home"] else "coach"
			if phase=="home" and stone_used:
				_mark("return_stone")
				phase="claim"
			elif phase=="home":
				id="coach"
			visit(id)
		else:
			if game.snapshot.first_merge and not milestones.has("starter_merge"):
				var same_design: bool=game.snapshot.bag.any(func(item): return item.design==first_weapon and item.grade>=1)
				if not same_design or starter_drops.size()<3:
					_stop(false,"first merge result missing")
					return
				_mark("starter_merge")
				phase="home" if paid>0 else "camp"
			if game.player._move==game.snapshot.progression.loadout[1]:
				class_cast=true
			if phase=="home":
				visit("return")
			elif phase=="camp":
				visit("healer")
			elif phase=="wound":
				var attacker=_nearest()
				if game.player.max_hp-game.player.hp >= 18 and game.snapshot.coins>=ceili((game.player.max_hp-game.player.hp)/10.0):
					phase="camp"
				elif is_instance_valid(attacker):
					_navigate(attacker.position)
			elif game.player.hp>0:
				hunt()
	if not milestones.has("reward"):
		_stop(false,"journey time limit")
		return
	var balance: int=game.snapshot.coins
	var kills: int=game.session._data.forest_kills
	_stop_walking()
	paused=false
	await open_title()
	for id in ["ContinueGame","Slot1"]:
		if not await activate(game.title_screen,id):
			_stop(false,"continue "+id)
			return
	var ok: bool=game.snapshot.progression.job==job and game.snapshot.first_merge and game.snapshot.quests[0].claimed and game.snapshot.coins==balance and game.session._data.forest_kills==kills and healed>0 and paid>0 and class_cast and milestones.has("return_stone")
	print("CLASS_JOURNEY ",JSON.stringify({"job":job,"merge_design":first_weapon,"observed_starter_drop_ids":starter_drops.keys(),"kills":kills,"coins":balance,"healed":healed,"price":paid,"class_skill_cast":class_cast,"visits":trips,"deaths":deaths,"resumed":ok}))
	_stop(ok,"resumed after reward")

func observe_drops() -> void:
	if not is_instance_valid(game) or game.region!=0: return
	for drop in game.session._data.routes[0].drops:
		if drop.design==first_weapon and drop.grade==0:
			starter_drops[drop.id]=true

func visit(id: String) -> void:
	if game.world.service_near(game.player.position)==id:
		_stop_walking()
		if id=="healer" and game.has_field_threat():
			# 적이 계속 추격하면 야영지 반대편으로 이동해 추격 거리를 끊는다.
			var enemy=_nearest()
			if is_instance_valid(enemy) and enemy.pursuing_hero:
				var center: Vector3=game.world.anchors.healer
				var away: Vector3=(center-enemy.position).slide(Vector3.UP).normalized()
				_walk_towards(center+away*2.0)
			return
		if id=="return" and game.combat_lock>0: return
		if id=="return": stone_used=true
		_tap(KEY_F)
		next_ui=ticks+4
	else:
		_navigate(game.world.anchors[id])
		if game.region>=0 and game.player.cooldowns().dodge<=0 and ticks%15==0:
			var enemy=_nearest()
			if is_instance_valid(enemy) and enemy.position.distance_to(game.player.position)<1.6:
				_tap(KEY_SPACE)

func hunt() -> void:
	var state: Dictionary=game.director.state
	for drop in state.drops:
		if drop.design==first_weapon and drop.grade==0:
			_navigate(drop.pos)
			return
	var target=_nearest()
	if not is_instance_valid(target):
		_navigate(game.world.anchors.healer)
		return
	var distance: float=game.player.position.distance_to(target.position)
	_aim_enemy(target)
	if distance>_reach(target):
		_navigate(target.position)
	else:
		_stop_walking()
	if ticks%7==0 and distance<7 and game.player.cooldowns().spin<=0:
		_tap(KEY_E)
	elif ticks%5==0 and distance<4.7 and game.player.cooldowns().hook<=0:
		_tap(KEY_Q)
	elif ticks%4==0 and distance<=_reach(target) and not mouse_held:
		_mouse(true)
