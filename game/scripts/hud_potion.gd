extends RefCounted

const S = preload("res://scripts/hud_style.gd")
const Potions = preload("res://data/potions.gd")

static func _details(hud, potion: Dictionary) -> void:
	var row: HBoxContainer = hud._row(hud.body, 14)
	hud._image(row, "res://assets/ui/glyphs/potion.svg", Vector2(64, 64))
	var details: VBoxContainer = hud._col(row, 4)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud._label(details, Potions.caption("NAME"), 22, S.PAPER, true)
	hud._label(details, S.t("potion_effect") % [Potions.recovery(100), Potions.COOLDOWN], 16, S.MUTED, false, true)
	hud._label(details, S.t("potion_count") % [int(potion.count), int(potion.capacity)], 17, S.MINT, true).name = "PotionCount"

static func inventory(hud) -> void:
	var potion: Dictionary = hud.info.get("potion", {})
	if potion.is_empty():
		return
	_details(hud, potion)
	var assigned := bool(potion.assigned)
	var binding := S.binding("use_potion")
	var shortcut := S.t("potion_bound") % binding if assigned else S.t("potion_unbound")
	hud._label(hud.body, shortcut, 16, S.GOLD, false, true)
	var toggle: Button = hud._button(hud.body,
		S.t("potion_remove") if assigned else S.t("potion_assign") % binding,
		hud._act.bind("assign_potion", {"assigned":not assigned}), "AssignPotion")
	toggle.icon = S.glyph("potion")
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

static func shop(hud, vendor: String) -> void:
	var potion: Dictionary = hud.info.get("potion", {})
	if potion.is_empty():
		return
	_details(hud, potion)
	var price := int(potion.price)
	var full := int(potion.count) >= int(potion.capacity)
	var afford := int(hud.info.get("coins", 0)) >= price
	var button: Button = hud._button(hud.body, S.t("buy") % price, hud._act.bind("buy_potion", {"vendor":vendor}),
		"BuyPotion", true, full or not afford)
	button.icon = S.glyph("potion")
	if full or not afford:
		hud._label(hud.body, S.t("potion_at_capacity" if full else "no_funds"), 15, S.MUTED, false, true)
