extends Control

signal requested(index: int, mode: String, job: String, seq: int, initial_difficulty: int)
signal exit_requested

const Store = preload("res://scripts/slot_store.gd")
const Style = preload("res://scripts/hud_style.gd")
const Text = preload("res://data/title_ko.tres")
const Equipment = preload("res://scripts/equipment.gd")
const Loot = preload("res://data/loot_rules.gd")
const Growth = preload("res://data/progression.gd")
const Difficulty = preload("res://data/difficulty_rules.gd")
var save_root := ""
var text_scale := 1.0
var slots: Array[Dictionary] = []
var body: VBoxContainer
var step := "home"
var mode := "new"
var slot_index := 1
var pending_job := ""

func _ready() -> void:
	name = "TitleScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var landscape := TextureRect.new()
	landscape.texture = preload("res://assets/ui/regions/forest.png")
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	landscape.modulate = Color(0.46, 0.50, 0.50)
	landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(landscape)
	landscape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Style.box(Style.DEEP, Style.BRASS))
	center.add_child(card)
	var margin := MarginContainer.new()
	card.add_child(margin)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	body = VBoxContainer.new()
	body.custom_minimum_size.x = 350
	body.add_theme_constant_override("separation", 8)
	margin.add_child(body)
	home()

func _caption(key: String) -> String:
	return String(Text.get_message(key))

func _slots() -> void:
	slots.clear()
	for index in range(1, 4):
		slots.append(Store.new(Store.profile_path(save_root, index)).summary())

func _page(id: String, heading: String) -> void:
	step = id
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var label := Label.new()
	label.text = heading
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", roundi(26 * text_scale))
	label.add_theme_color_override("font_color", Style.GOLD)
	body.add_child(label)

func _button(id: String, caption: String, callback: Callable, disabled := false) -> Button:
	var button := Button.new()
	button.name = id
	button.text = caption
	button.accessibility_name = caption
	button.disabled = disabled
	button.custom_minimum_size.y = maxf(44, 36 * text_scale)
	button.add_theme_font_size_override("font_size", roundi(17 * text_scale))
	button.add_theme_stylebox_override("normal", Style.box(Style.PANEL, Style.LINE))
	button.add_theme_stylebox_override("focus", Style.box(Color.TRANSPARENT, Style.MINT, 2))
	button.pressed.connect(callback)
	body.add_child(button)
	return button

func home() -> void:
	_slots()
	_page("home", _caption("name"))
	var available := slots.any(func(s): return s.state in ["ready", "legacy"])
	var start := _button("NewGame", _caption("new"), _choose_slot.bind("new"))
	var resume := _button("ContinueGame", _caption("continue"), _choose_slot.bind("continue"), not available)
	_button("Exit", _caption("exit"), func(): exit_requested.emit())
	(resume if available else start).grab_focus()

func _slot_name(item: Dictionary) -> String:
	var destination := ""
	if item.has("route"):
		var route := int(item.route)
		destination = " · " + Style.t("diff%d" % floori(route / 6.0)) + " " + Style.t("region%d" % (route % 6))
	if item.state == "ready":
		return _caption("hero") % [_caption(item.job), item.level] + destination
	if item.state == "legacy":
		return _caption("legacy") % item.level + destination
	return _caption(item.state)

func _choose_slot(choice: String) -> void:
	mode = choice
	_slots()
	_page("slots", _caption("slots"))
	var first: Button
	for i in slots.size():
		var item := slots[i]
		var blocked: bool = item.state == "damaged" or (mode == "continue" and item.state == "empty")
		var button := _button("Slot%d" % (i + 1), _caption("slot") % [i + 1, _slot_name(item)], _pick_slot.bind(i + 1), blocked)
		if not blocked and first == null:
			first = button
	var back := _button("Back", _caption("back"), home)
	(first if first else back).grab_focus()

func _pick_slot(index: int) -> void:
	slot_index = index
	var item := slots[index - 1]
	if mode == "continue" and item.state == "ready":
		requested.emit(index, mode, item.job, item.seq, 0)
		return
	_page("classes", _caption("classes"))
	var legacy: bool = mode == "continue" and item.state == "legacy"
	if legacy:
		var names := PackedStringArray()
		for worn in item.gear.values():
			if not worn.is_empty():
				names.append(worn.name)
		var gear := Label.new()
		gear.name = "RetainedGear"
		gear.text = _caption("origin") % (", ".join(names) if not names.is_empty() else _caption("empty_gear"))
		gear.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		gear.add_theme_font_size_override("font_size", roundi(14 * text_scale))
		body.add_child(gear)
	for job: String in ["warrior", "mage", "archer"]:
		var weapon := Loot.design_view(Equipment.starter_weapon(job), 0)
		var armor := Loot.design_view(Equipment.starter_armor(job), 0)
		var caption := _caption(job + "_pick") + " · " + Growth.caption("SKILL_" + str(Growth.JOB_SKILLS[job]))
		if not legacy:
			caption += "\n" + _caption("starting") % [weapon.name, armor.name]
		var button := _button("Class" + job.capitalize(), caption, _pick_class.bind(job))
		button.icon = Style.item_art(weapon)
		button.add_theme_constant_override("icon_max_width", 36)
		if job == "warrior":
			button.grab_focus()
	_button("Back", _caption("back"), _choose_slot.bind(mode))

func _pick_class(job: String) -> void:
	pending_job = job
	if mode == "continue":
		requested.emit(slot_index, mode, job, slots[slot_index - 1].seq, 0)
		return
	_choose_difficulty()

func _choose_difficulty() -> void:
	_page("difficulty", Style.t("difficulty_title"))
	for rank in Difficulty.COUNT:
		var button := _button("StartDifficulty%d" % rank,
			Difficulty.caption(rank) + "  ·  " + Style.difficulty_effects(rank), _pick_difficulty.bind(rank))
		button.add_theme_font_size_override("font_size", roundi(15 * text_scale))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if rank == 0: button.grab_focus()
	_button("Back", _caption("back"), _pick_slot.bind(slot_index))

func _pick_difficulty(rank: int) -> void:
	var item := slots[slot_index - 1]
	if item.state != "empty":
		_page("confirm", _caption("new"))
		var warning := Label.new()
		warning.text = (_caption("replace") % [slot_index, _slot_name(item)]) + "\n" + (Style.t("difficulty_current") % Difficulty.caption(rank))
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning.add_theme_font_size_override("font_size", roundi(16 * text_scale))
		body.add_child(warning)
		_button("ConfirmReplace", _caption("confirm"), requested.emit.bind(slot_index, "replace", pending_job, item.seq, rank))
		_button("CancelReplace", _caption("back"), _choose_difficulty).grab_focus()
		return
	requested.emit(slot_index, mode, pending_job, item.seq, rank)

func show_error(message: String) -> void:
	_page("error", _caption("slots"))
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Style.HOT)
	body.add_child(label)
	_button("Retry", _caption("retry"), _choose_slot.bind(mode)).grab_focus()
	_button("Back", _caption("back"), home)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and step != "home":
		get_viewport().set_input_as_handled()
		match step:
			"classes": _choose_slot(mode)
			"difficulty": _pick_slot(slot_index)
			"confirm": _choose_difficulty()
			_: home()
