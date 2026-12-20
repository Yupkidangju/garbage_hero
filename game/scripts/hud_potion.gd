extends RefCounted

const S = preload("res://scripts/hud_style.gd")
const Potions = preload("res://data/potions.gd")
const SLOT_ACTIONS := ["use_potion", "use_item_2", "use_item_3"]

static func _details(hud, potion: Dictionary) -> void:
	var row: HBoxContainer = hud._row(hud.body, 14)
	hud._image(row, "res://assets/ui/glyphs/potion.svg", Vector2(64, 64))
	var details: VBoxContainer = hud._col(row, 4)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud._label(details, Potions.caption("NAME"), 22, S.PAPER, true)
	hud._label(details, S.t("potion_effect") % [Potions.recovery(100), Potions.COOLDOWN], 16, S.MUTED, false, true)
	hud._label(details, S.t("potion_count") % [int(potion.count), int(potion.capacity)], 17, S.MINT, true).name = "PotionCount"

static func _count_label(item_id: String, count: int, capacity: int) -> String:
	var key := "consumable_count" if item_id == "return_scroll" else "potion_count"
	return S.t(key) % [count, capacity]

static func _extra_reason(hud, item_id: String, entry: Dictionary) -> String:
	var count := int(entry.get("count", 0))
	var rem := float(entry.get("remaining", 0.0))
	var name := str(entry.get("name", item_id))
	if count <= 0:
		return Potions.caption("EMPTY_ITEM") % name
	if rem > 0.0:
		return Potions.caption("COOLDOWN_ITEM") % name
	if item_id == "mp_potion" and int(hud.info.get("mp", 0)) >= int(hud.info.get("max_mp", 30)):
		return Potions.caption("FULL_MP")
	if item_id in ["atk_elixir", "swift_elixir", "guard_elixir"] and int(hud.info.get("region", -1)) < 0:
		return Potions.caption("ELIXIR_TOWN")
	if item_id == "return_scroll":
		if int(hud.info.get("region", -1)) < 0:
			return Potions.caption("SCROLL_TOWN")
		if bool(hud.info.get("in_combat", false)):
			return Potions.caption("SCROLL_COMBAT")
	return ""

static func inventory(hud) -> void:
	var potion: Dictionary = hud.info.get("potion", {})
	if potion.is_empty():
		return
	_details(hud, potion)
	var cons: Dictionary = hud.info.get("consumables", {})
	var slots: Array = cons.get("slots", ["", "", ""])
	var hp_slot := slots.find("hp_potion")
	var assigned := hp_slot >= 0 if cons.has("slots") else bool(potion.assigned)
	var binding := S.binding(SLOT_ACTIONS[hp_slot if hp_slot >= 0 else 0])
	var shortcut := S.t("potion_bound") % binding if assigned else S.t("potion_unbound")
	hud._label(hud.body, shortcut, 16, S.GOLD, false, true).name = "PotionSlotLabel"
	var toggle: Button = hud._button(hud.body,
		S.t("potion_remove") if assigned else S.t("potion_assign") % binding,
		hud._act.bind("assign_potion", {"assigned": not assigned}), "AssignPotion")
	toggle.icon = S.glyph("potion")
	if cons.has("slots"):
		var hp_slots_row: HBoxContainer = hud._row(hud.body, 6)
		for s_idx in Potions.SLOT_COUNT:
			var is_here: bool = s_idx < slots.size() and str(slots[s_idx]) == "hp_potion"
			var skey := S.binding(SLOT_ACTIONS[s_idx])
			var slabel := (S.t("consumable_slot_clear") % (s_idx + 1)) if is_here else (S.t("consumable_slot") % [s_idx + 1, skey])
			var s_btn: Button = hud._button(hp_slots_row, slabel, hud._act.bind("assign_consumable", {"slot": s_idx, "item": "" if is_here else "hp_potion"}), "AssignItem_hp_potion_%d" % s_idx, is_here)
			s_btn.custom_minimum_size.y = 44
			s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cooldown := float(hud.info.get("potion_cooldown", 0.0))
	var reason := ""
	if int(potion.count) == 0:
		reason = S.t("potion_empty")
	elif cooldown > 0.0:
		reason = S.t("potion_cooldown") % cooldown
	elif int(hud.info.get("hp", 0)) >= int(hud.info.get("max_hp", 0)):
		reason = S.t("potion_hp_full")
	var drink: Button = hud._button(hud.body, S.t("potion_drink"), hud._act.bind("drink_potion", {}),
		"DrinkPotion", true, not reason.is_empty())
	drink.icon = S.glyph("potion")
	if not reason.is_empty():
		hud._label(hud.body, reason, 15, S.MUTED, false, true)
	var items: Dictionary = cons.get("items", {})
	if items.is_empty():
		return
	hud._line(hud.body)
	hud._label(hud.body, S.t("consumables_title"), 18, S.GOLD, true)
	for item_id: String in Potions.EXTRA_IDS:
		var entry: Dictionary = items.get(item_id, {})
		if entry.is_empty():
			continue
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", S.box(S.DEEP, S.LINE, 1, 5))
		hud.body.add_child(card)
		var col: VBoxContainer = hud._col(card, 6)
		var top: HBoxContainer = hud._row(col, 10)
		hud._image(top, "res://assets/ui/glyphs/%s.svg" % str(entry.glyph), Vector2(44, 44))
		var meta: VBoxContainer = hud._col(top, 2)
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud._label(meta, str(entry.name), 18, S.PAPER, true)
		hud._label(meta, str(entry.description), 14, S.MUTED, false, true)
		hud._label(meta, _count_label(item_id, int(entry.count), int(entry.capacity)), 15, S.MINT, true).name = "ItemCount_" + item_id
		var actions: HBoxContainer = hud._row(col, 6)
		var use_reason := _extra_reason(hud, item_id, entry)
		var use_btn: Button = hud._button(actions, S.t("consumable_use"), hud._act.bind("use_consumable", {"item": item_id}), "UseItem_" + item_id, true, not use_reason.is_empty())
		use_btn.icon = S.glyph(str(entry.glyph))
		use_btn.custom_minimum_size.y = 44
		use_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for s_idx in Potions.SLOT_COUNT:
			var is_here: bool = s_idx < slots.size() and str(slots[s_idx]) == item_id
			var skey := S.binding(SLOT_ACTIONS[s_idx])
			var slabel := (S.t("consumable_slot_clear") % (s_idx + 1)) if is_here else (S.t("consumable_slot") % [s_idx + 1, skey])
			var s_btn: Button = hud._button(actions, slabel, hud._act.bind("assign_consumable", {"slot": s_idx, "item": "" if is_here else item_id}), "AssignItem_%s_%d" % [item_id, s_idx], is_here)
			s_btn.custom_minimum_size.y = 44
			s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if not use_reason.is_empty():
			hud._label(col, use_reason, 13, S.MUTED, false, true)

static func shop(hud, vendor: String) -> void:
	var potion: Dictionary = hud.info.get("potion", {})
	if potion.is_empty():
		return
	_details(hud, potion)
	var price := int(potion.price)
	var full := int(potion.count) >= int(potion.capacity)
	var afford := int(hud.info.get("coins", 0)) >= price
	var button: Button = hud._button(hud.body, S.t("buy") % price, hud._act.bind("buy_potion", {"vendor": vendor}),
		"BuyPotion", true, full or not afford)
	button.icon = S.glyph("potion")
	if full or not afford:
		hud._label(hud.body, S.t("potion_at_capacity" if full else "no_funds"), 15, S.MUTED, false, true)
	var cons: Dictionary = hud.info.get("consumables", {})
	var items: Dictionary = cons.get("items", {})
	if items.is_empty():
		return
	hud._line(hud.body)
	var coins_now := int(hud.info.get("coins", 0))
	for item_id: String in Potions.EXTRA_IDS:
		var entry: Dictionary = items.get(item_id, {})
		if entry.is_empty():
			continue
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", S.box(S.DEEP, S.LINE, 1, 5))
		hud.body.add_child(card)
		var col: VBoxContainer = hud._col(card, 4)
		var row: HBoxContainer = hud._row(col, 12)
		hud._image(row, "res://assets/ui/glyphs/%s.svg" % str(entry.glyph), Vector2(48, 48))
		var meta: VBoxContainer = hud._col(row, 2)
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud._label(meta, str(entry.name), 18, S.PAPER, true)
		hud._label(meta, str(entry.description), 14, S.MUTED, false, true)
		hud._label(meta, _count_label(item_id, int(entry.count), int(entry.capacity)), 14, S.MINT, true).name = "ItemCount_" + item_id
		var item_price := int(entry.price)
		var is_full := int(entry.count) >= int(entry.capacity)
		var can_buy := coins_now >= item_price and not is_full
		var buy_btn: Button = hud._button(row, S.t("buy") % item_price, hud._act.bind("buy_consumable", {"vendor": vendor, "item": item_id}), "BuyItem_" + item_id, can_buy, not can_buy)
		buy_btn.custom_minimum_size.y = 44
		if not can_buy:
			var r_lbl: Label = hud._label(col, S.t("consumable_at_capacity" if is_full else "no_funds"), 13, S.MUTED, false, true)
			r_lbl.name = "BuyReason_" + item_id
