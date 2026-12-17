class_name WardrobeScreen
extends Screen
## Armario (lo que ya tienes) o Tienda (lo que puedes comprar). Arriba se elige el grupo
## (Peinado, Ropa, Zapatos, Accesorios) y, si tiene varios huecos, cuál (Aretes, Collares...).
## En la tienda puedes probarte algo antes de comprarlo.

var shop := false
var slot := "top"
var _doll: DollView
var _city: Control   ## cómo se verá en las escenas (su dibujo del estilo que domina)


func _init(is_shop: bool, start_slot: String = "top") -> void:
	super()
	shop = is_shop
	slot = start_slot


func background() -> String:
	return "boutique"


func build() -> void:
	if shop:
		header(UI.t("UI_NAV_SHOP"), UI.t("UI_SHOP_HINT"))
	else:
		header(UI.t("UI_NAV_WARDROBE"), UI.t("UI_WARDROBE_HINT") % Wardrobe.STYLE_BONUS_PER_PIECE)
	var row := UI.hbox(self, 26)
	var left := UI.vbox(row, 14, false)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.card_box(Color(0.22, 0.08, 0.3, 0.75), 30, 10))
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_child(frame)
	_doll = DollView.create(GameState.look(), 330, 693, true)
	frame.add_child(_doll)
	_show_city_look({})
	_style_summary(left)

	var right := UI.vbox(row, 20)
	var current := Db.slot(slot)
	var tabs := UI.hbox(right, 12)
	for g in Db.slot_groups:
		var gid := str(g["id"])
		tabs.add_child(UI.button(UI.t(str(g["name"])), _set_group.bind(gid), 74, UI.PINK if gid == current.group else UI.ROW))
	var in_group := Db.slots_in_group(current.group)
	if in_group.size() > 1:
		var sub_tabs := UI.hbox(right, 10)
		for sd in in_group:
			var b := UI.button(sd.display_name(), _set_slot.bind(sd.id), 60, UI.PURPLE if sd.id == slot else UI.ROW.lightened(0.12))
			b.add_theme_font_size_override("font_size", 24)
			sub_tabs.add_child(b)

	var grid := UI.grid(right, 3)
	var any := false
	for it in Db.items_for_slot(slot):
		if shop == GameState.wardrobe.is_owned(it.id) or (shop and it.exclusive):
			continue
		any = true
		_item_card(grid, it)
	if not any:
		right.add_child(UI.label(UI.t("UI_SHOP_EMPTY") if shop else UI.t("UI_WARDROBE_EMPTY"), 28, UI.SOFT))


func _item_card(grid: GridContainer, it: ClothingItem) -> void:
	var v := UI.card(grid, UI.CARD, 18)
	var mini := DollView.create(GameState.look({slot: it.id}), 0, 230)
	v.add_child(mini)
	v.add_child(UI.label(it.display_name(), 28, UI.DARK))
	v.add_child(UI.label(UI.t("UI_STYLE_X") % Db.style_name(it.style), 22, UI.MUTED))
	if shop:
		var r := UI.hbox(v, 10)
		r.add_child(UI.button(UI.t("UI_TRY_ON"), _try_on.bind(it), 76, UI.PURPLE))
		r.add_child(UI.button(UI.price(it), _ask_buy.bind(it), 76, UI.GREEN))
		return
	var worn := GameState.wardrobe.is_worn(it.id)
	if worn and Db.slot(it.slot).optional:
		v.add_child(UI.button(UI.t("UI_TAKE_OFF"), _equip.bind(it.id), 76, UI.ROW))
	elif worn:
		v.add_child(UI.disabled_button(UI.t("UI_WORN"), 76))
	else:
		v.add_child(UI.button(UI.t("UI_WEAR"), _equip.bind(it.id), 76))


func _style_summary(parent: Control) -> void:
	var v := UI.card(parent, UI.ROW, 16)
	v.custom_minimum_size = Vector2(330, 0)
	v.add_child(UI.label(UI.t("UI_YOUR_LOOK"), 28, UI.GOLD))
	for style in Db.style_keys:
		var n := GameState.wardrobe.style_matches(style)
		if n > 0:
			v.add_child(UI.label("%s: +%d%%" % [Db.style_name(style), n * Wardrobe.STYLE_BONUS_PER_PIECE], 24, UI.SOFT))


func _set_group(group: String) -> void:
	slot = Db.slots_in_group(group)[0].id
	rebuild()


func _set_slot(s: String) -> void:
	slot = s
	rebuild()


func _equip(id: String) -> void:
	GameState.wardrobe.equip(id)
	rebuild()
	app.story.check_missions()


func _try_on(it: ClothingItem) -> void:
	_doll.set_look(GameState.look({it.slot: it.id}))
	_show_city_look({it.slot: it.id})


## Esquina del cuadro: el dibujo con el que saldrá en la ciudad con esta ropa.
func _show_city_look(override: Dictionary) -> void:
	if is_instance_valid(_city):
		_city.queue_free()
	_city = VBoxContainer.new()
	_city.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_city.add_child(PersonArt.full(GameState.art_id(override), GameState.look(override), 120, 230))
	var l := UI.label(UI.t("UI_CITY_LOOK"), 18, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(130, 0)
	_city.add_child(l)
	_city.position = Vector2(205, 410)
	_doll.add_child(_city)


func _ask_buy(it: ClothingItem) -> void:
	app.overlays.popup(UI.t("UI_BUY_Q"), UI.t("UI_BUY_BODY") % [it.display_name(), UI.price(it)],
		[[UI.t("UI_BUY"), _buy.bind(it.id)], [UI.t("UI_CANCEL"), Callable()]])


func _buy(id: String) -> void:
	match GameState.buy_item(id):
		GameState.BuyResult.OK:
			Sound.sfx("coin")
			toast(UI.t("UI_BOUGHT"))
			rebuild()
			app.story.check_missions()
		GameState.BuyResult.NO_MONEY:
			toast(UI.t("UI_NO_MONEY"))
		GameState.BuyResult.NO_STARS:
			toast(UI.t("UI_NO_STARS"))
