class_name HomeScreen
extends Screen
## La casa: el cuarto con los muebles, Laura y su mascota. Se puede descansar (recarga
## energía según la comodidad), decorar (comprar y poner muebles) y mudarse a otra casa.

const ROOM_W := 1060.0
const ROOM_H := 596.0

var tab := "decor"   ## "decor" o "move"


func _init(start_tab: String = "decor") -> void:
	super()
	tab = start_tab


func music() -> String:
	return "date"


func background() -> String:
	return "hotel"


func build() -> void:
	var h := GameState.home.home()
	header(h.display_name(), h.description(), func() -> void: app.go(LifeScreen.new()))
	var row := UI.hbox(self, 24)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.card_box(Color(0.22, 0.08, 0.3, 0.75), 30, 10))
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	frame.add_child(RoomView.create(h, GameState.home.placed, GameState.home.placed_pos, GameState.look(), GameState.pets.pet(), ROOM_W, ROOM_H))
	row.add_child(frame)

	var side := UI.vbox(row, 16)
	var info := UI.card(side)
	info.add_child(UI.title(UI.t("UI_COMFORT") % GameState.home.comfort(), 40, UI.PINK))
	info.add_child(UI.label(UI.t("UI_REST_HINT") % GameState.home.rest_energy(), 24, UI.MUTED))
	var wait := GameState.home.seconds_to_rest()
	if wait > 0:
		info.add_child(UI.disabled_button(UI.t("UI_REST_WAIT") % Clock.span_text(wait)))
	else:
		info.add_child(UI.button(UI.t("UI_REST"), _rest, 84, UI.GREEN))
	var tabs := UI.card(side, UI.ROW)
	tabs.add_child(UI.button(UI.t("UI_HOME_DECOR"), _set_tab.bind("decor"), 76, UI.PINK if tab == "decor" else UI.ROW))
	tabs.add_child(UI.button(UI.t("UI_HOME_MOVE"), _set_tab.bind("move"), 76, UI.PINK if tab == "move" else UI.ROW))
	tabs.add_child(UI.button(UI.t("UI_PETS_GO"), func() -> void: app.go(PetScreen.new()), 76, UI.TEAL))

	if tab == "decor":
		_decor_grid()
	else:
		_homes_grid()


func _set_tab(t: String) -> void:
	tab = t
	rebuild()


func _rest() -> void:
	var got := GameState.rest_at_home()
	Fx.star_burst(get_global_mouse_position(), 16)
	toast(UI.t("UI_RESTED") % got)
	rebuild()


func _decor_grid() -> void:
	var grid := UI.grid(self, 5)
	for slot in Db.decor_slots:
		for it in Db.decor_for_slot(slot):
			_decor_card(grid, it)


func _decor_card(grid: GridContainer, it: DecorData) -> void:
	var v := UI.card(grid, UI.PAPER_PINK if GameState.home.is_placed(it.id) else UI.CARD, 18)
	v.add_child(UI.picture(UI.texture(it.texture_path()), 0, 140))
	v.add_child(UI.label(UI.t("DECOR_SLOT_" + it.slot.to_upper()) + "  ·  " + UI.t("UI_COMFORT_PLUS") % it.comfort, 20, UI.MUTED))
	v.add_child(UI.label(it.display_name(), 24, UI.DARK))
	if GameState.home.is_placed(it.id):
		v.add_child(UI.button(UI.t("UI_DECOR_REMOVE"), _decor.bind(it.id), 70, UI.ROW))
	elif GameState.home.owns_decor(it.id):
		v.add_child(UI.button(UI.t("UI_DECOR_PLACE"), _decor.bind(it.id), 70, UI.PURPLE))
	else:
		v.add_child(UI.button(UI.cost(it.price, it.in_stars), _decor.bind(it.id), 70, UI.GOLD if it.in_stars else UI.PINK))


func _decor(id: String) -> void:
	var owned := GameState.home.owns_decor(id)
	var r := GameState.buy_decor(id)
	if r == GameState.BuyResult.OK:
		if not owned:
			Fx.star_burst(get_global_mouse_position(), 14)
		rebuild()
	else:
		toast(UI.t("UI_NO_MONEY") if r == GameState.BuyResult.NO_MONEY else UI.t("UI_NO_STARS"))


func _homes_grid() -> void:
	var grid := UI.grid(self, 2)
	for h in Db.homes:
		var here := h.id == GameState.home.current
		var v := UI.card(grid, UI.PAPER_PINK if here else UI.CARD)
		v.add_child(UI.picture(UI.texture(h.texture_path()), 0, 300, true))
		v.add_child(UI.label(h.display_name(), 34, UI.DARK))
		v.add_child(UI.label(h.description() + "  ·  " + UI.t("UI_COMFORT") % h.comfort, 22, UI.MUTED))
		if here:
			v.add_child(UI.disabled_button(UI.t("UI_HOME_HERE")))
		elif GameState.home.owns_home(h.id):
			v.add_child(UI.button(UI.t("UI_HOME_MOVE_IN"), _home.bind(h.id), 80, UI.PURPLE))
		elif GameState.fame.rank < h.min_rank:
			v.add_child(UI.disabled_button(UI.t("UI_OPENS_AT_RANK") % GameState.fame.rank_name(h.min_rank)))
		else:
			v.add_child(UI.button(UI.t("UI_HOME_BUY") % [UI.cost(h.price, h.in_stars), UI.num(h.fans)], _home.bind(h.id), 80))


func _home(id: String) -> void:
	var owned := GameState.home.owns_home(id)
	var r := GameState.buy_home(id)
	if r != GameState.BuyResult.OK:
		toast(UI.t("UI_NO_MONEY") if r == GameState.BuyResult.NO_MONEY else UI.t("UI_NO_STARS"))
		return
	if not owned:
		Fx.star_burst(get_global_mouse_position(), 30, true)
		app.overlays.popup(UI.t("UI_HOME_NEW"), UI.t("UI_HOME_NEW_BODY") % Db.home(id).display_name(), [[UI.t("UI_NICE"), Callable()]])
	tab = "decor"
	rebuild()
