extends RefCounted

const DEFAULT_PATH = "user://interface.cfg"
const ACTIONS = ["move_up","move_left","move_down","move_right","attack","dodge","hook","spin","slam","skill_4","use_potion","use_item_2","use_item_3","interact","inventory","skills","map","minimap"]
const UI_ACTIONS = ["use_potion","use_item_2","use_item_3","interact","inventory","skills","map","minimap"]
const S = preload("res://scripts/hud_style.gd")
var prefs := {"text_scale":1.0,"screen_shake":true,"reduced_flash":false,"show_minimap":true}
var settings_path := DEFAULT_PATH
var bindings: Dictionary = {}
var defaults: Dictionary = {}
static var _boot_defaults: Dictionary = {}

func start() -> void:
	var override := OS.get_environment("GARBAGEHERO_SETTINGS_PATH")
	if override != "": settings_path = override
	if _boot_defaults.is_empty():
		for action in ACTIONS:
			if InputMap.has_action(action):
				var list: Array = []
				for ev in InputMap.action_get_events(action):
					list.append(ev.duplicate())
				_boot_defaults[action] = list
	defaults.clear()
	bindings.clear()
	for action in _boot_defaults:
		var copied: Array = []
		for ev in _boot_defaults[action]:
			copied.append(ev.duplicate())
		defaults[action] = copied
		InputMap.action_erase_events(action)
		for ev in copied:
			InputMap.action_add_event(action, ev.duplicate())
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) != OK: return
	var scale_value = cfg.get_value("display","text_scale",1.0)
	if scale_value in [1.0,1.25,1.5]:
		prefs.text_scale = float(scale_value)
	for option in ["screen_shake","reduced_flash","show_minimap"]:
		var saved = cfg.get_value("display",option,prefs[option])
		if saved is bool: prefs[option] = saved
	for action in ACTIONS:
		var saved = cfg.get_value("input",action,[])
		if not saved is Array or saved.size()!=2 or not defaults.has(action): continue
		if typeof(saved[0])!=TYPE_STRING or typeof(saved[1])!=TYPE_INT or saved[1]<=0: continue
		var event: InputEvent
		if saved[0]=="key":
			if action in UI_ACTIONS and saved[1] == KEY_SPACE:
				continue
			event = InputEventKey.new()
			event.physical_keycode = saved[1]
		elif saved[0]=="mouse" and saved[1] in [1,2,3,8,9]:
			if action in UI_ACTIONS and saved[1] == MOUSE_BUTTON_LEFT:
				continue
			event = InputEventMouseButton.new()
			event.button_index = saved[1]
		else: continue
		_apply(action,event)
	# 예전 설정에서 숫자 1~3 또는 T/N을 쓰면 사용자가 명시 저장한 키를 우선 보존하고 미저장 신규 기본 액션을 대체 키로 옮긴다.
	var migration_plan := [
		["skill_4",[KEY_Y,KEY_G,KEY_U,KEY_C,KEY_V,KEY_H,KEY_J,KEY_B]],
		["use_potion",[KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]],
		["use_item_2",[KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_4]],
		["use_item_3",[KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_4,KEY_5]],
		["skills",[KEY_J,KEY_G,KEY_H,KEY_U,KEY_Y,KEY_B,KEY_N,KEY_V,KEY_C,KEY_Z,KEY_X,KEY_P,KEY_O,KEY_L,KEY_7]],
		["minimap",[KEY_B,KEY_V,KEY_C,KEY_G,KEY_H,KEY_J,KEY_U,KEY_Y,KEY_O,KEY_P,KEY_L,KEY_Z,KEY_X,KEY_0]],
	]
	for entry in migration_plan:
		if not bindings.has(str(entry[0])):
			_keep_shortcut_free(str(entry[0]), entry[1])
	for entry in migration_plan:
		if bindings.has(str(entry[0])):
			_keep_shortcut_free(str(entry[0]), entry[1])

func _key_in_use(event: InputEvent, except_action: String) -> bool:
	for action in ACTIONS:
		if action==except_action or not InputMap.has_action(action): continue
		for existing in InputMap.action_get_events(action):
			if S.key_name(existing)==S.key_name(event): return true
	return false

func _keep_shortcut_free(action: String, alternatives: Array) -> void:
	if not InputMap.has_action(action): return
	var current := InputMap.action_get_events(action)
	if not current.is_empty() and not _key_in_use(current[0],action): return
	for code in alternatives:
		var fallback := InputEventKey.new()
		fallback.physical_keycode = code
		if not _key_in_use(fallback,action):
			_apply(action,fallback)
			return
	InputMap.action_erase_events(action)
	bindings.erase(action)

func _apply(action: String, event: InputEvent) -> void:
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action,event)
	bindings[action] = ["key",event.physical_keycode] if event is InputEventKey else ["mouse",event.button_index]

func remap(action: String, input: InputEvent) -> String:
	var event: InputEvent
	if input is InputEventKey:
		if not input.pressed or input.echo: return ""
		var code: Key = input.physical_keycode if input.physical_keycode else input.keycode
		var reserved := [KEY_TAB,KEY_ENTER,KEY_KP_ENTER,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ESCAPE,KEY_SHIFT,KEY_ALT,KEY_CTRL,KEY_META]
		if input.keycode in reserved or code in reserved or input.alt_pressed or input.ctrl_pressed or input.meta_pressed:
			return "key_reserved"
		if action in UI_ACTIONS and (input.keycode == KEY_SPACE or code == KEY_SPACE):
			return "key_reserved"
		event = InputEventKey.new()
		event.physical_keycode = code
	elif input is InputEventMouseButton:
		if not input.pressed or input.button_index not in [1,2,3,8,9]: return ""
		if action in UI_ACTIONS and input.button_index == MOUSE_BUTTON_LEFT:
			return "key_reserved"
		event = InputEventMouseButton.new()
		event.button_index = input.button_index
	else: return ""
	if _key_in_use(event,action): return "key_used"
	_apply(action,event)
	return "ok"

func reset() -> void:
	for action in defaults:
		InputMap.action_erase_events(action)
		for event in defaults[action]:
			InputMap.action_add_event(action,event.duplicate())
	bindings.clear()

func save() -> Error:
	var cfg := ConfigFile.new()
	for key in prefs: cfg.set_value("display",key,prefs[key])
	for key in bindings: cfg.set_value("input",key,bindings[key])
	return cfg.save(settings_path)
