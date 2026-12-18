class_name TravelScreen
extends Screen
## Las ciudades: dónde estás, cuáles se abren con más rango y cuánto cuesta el viaje.


func background() -> String:
	return GameState.city().bg


func build() -> void:
	header(UI.t("UI_TRAVEL"), UI.t("UI_TRAVEL_HINT"), func() -> void: app.go(MapScreen.new()))
	var grid := UI.grid(self, 2)
	for c in Db.cities:
		_city_card(grid, c)


func _city_card(grid: GridContainer, c: CityData) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.card_box(Color(0.1, 0.03, 0.15, 0.9), 30, 0))
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(p)
	var v := UI.vbox(p, 0)
	var img := TextureRect.new()
	img.texture = UI.texture(c.map_texture_path(), "res://art/bg/%s.png" % c.bg)
	img.custom_minimum_size = Vector2(0, 220)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	v.add_child(img)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 22)
	v.add_child(m)
	var info := UI.vbox(m, 10)
	info.add_child(UI.title(c.display_name(), 40))
	info.add_child(UI.label(c.description(), 24, UI.SOFT))
	if c.id == GameState.current_city:
		var b := UI.button(UI.t("UI_YOU_ARE_HERE"), Callable(), 80, UI.GREEN)
		b.disabled = true
		info.add_child(b)
	elif GameState.fame.rank < c.min_rank:
		info.add_child(UI.disabled_button(UI.t("UI_OPENS_AT_RANK") % GameState.fame.rank_name(c.min_rank), 80))
	else:
		var cost := UI.t("UI_FREE") if c.cost == 0 else "$" + UI.num(c.cost)
		info.add_child(UI.button(UI.t("UI_TRAVEL_COST") % cost, _travel.bind(c.id), 80, UI.TEAL))


func _travel(city_id: String) -> void:
	match GameState.travel(city_id):
		GameState.TravelResult.OK:
			toast(UI.t("UI_WELCOME_TO") % Db.city(city_id).display_name())
			app.go(MapScreen.new())
			app.story.check_missions()
		GameState.TravelResult.NO_MONEY:
			toast(UI.t("UI_NO_MONEY_TRAVEL"))
		GameState.TravelResult.LOCKED:
			toast(UI.t("UI_NO_RANK_TRAVEL"))
