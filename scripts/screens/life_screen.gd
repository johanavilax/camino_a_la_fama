class_name LifeScreen
extends Screen
## "Mi vida": el centro de todo lo que no es trabajo. Regalo diario, evento de la semana,
## casa, salón de belleza, mascotas y pareja; cada tarjeta lleva a su pantalla.


func background() -> String:
	return "rooftop"


func build() -> void:
	header(UI.t("UI_NAV_LIFE"), UI.t("UI_LIFE_HINT"))
	var grid := UI.grid(self, 3)
	_daily_card(grid)
	_event_card(grid)
	_home_card(grid)
	_salon_card(grid)
	_pet_card(grid)
	_love_card(grid)


func _card(grid: GridContainer, title_key: String, color := UI.CARD) -> VBoxContainer:
	var v := UI.card(grid, color)
	v.add_child(UI.title(UI.t(title_key), 40, UI.PINK if color == UI.CARD else UI.GOLD))
	return v


func _daily_card(grid: GridContainer) -> void:
	var v := _card(grid, "UI_DAILY")
	var days := UI.hbox(v, 6)
	var today := GameState.daily.today_index()
	var claimed := not GameState.daily.can_claim()
	for i in Db.daily_rewards.size():
		var done := i < today or (i == today and claimed)
		var chip := UI.button(str(i + 1), Callable(), 60, UI.GREEN if done else (UI.PINK if i == today else UI.ROW))
		chip.custom_minimum_size = Vector2(60, 60)
		chip.disabled = true
		days.add_child(chip)
	v.add_child(UI.label(UI.t("UI_DAILY_TODAY") % [today + 1, GameState.reward_text(GameState.daily.today_reward())], 26, UI.DARK))
	if claimed:
		v.add_child(UI.disabled_button(UI.t("UI_DAILY_COME_BACK")))
	else:
		v.add_child(UI.button(UI.t("UI_DAILY_CLAIM"), _claim_daily, 84, UI.GREEN))


func _claim_daily() -> void:
	var r := GameState.claim_daily()
	if not r.is_empty():
		Fx.star_burst(get_global_mouse_position(), 24, true)
		toast(UI.t("UI_DAILY_GOT") % GameState.reward_text(r))
	rebuild()


func _event_card(grid: GridContainer) -> void:
	var e := GameState.events.current()
	var v := _card(grid, "UI_EVENT", UI.PAPER_GOLD)
	if e == null:
		return
	v.add_child(UI.label(e.display_name(), 32, UI.DARK))
	var bar := UI.bar(UI.PINK, 22)
	bar.max_value = e.target()
	bar.value = GameState.events.value()
	v.add_child(bar)
	v.add_child(UI.label(UI.t("UI_EVENT_PROGRESS") % [GameState.events.value(), e.target(), Clock.span_text(Clock.seconds_to_week_end())], 24, UI.MUTED))
	var ready := GameState.events.ready_count()
	v.add_child(UI.button(UI.t("UI_EVENT_CLAIM_N") % ready if ready > 0 else UI.t("UI_EVENT_SEE"), func() -> void: app.go(EventScreen.new()), 84, UI.GREEN if ready > 0 else UI.PURPLE))


func _home_card(grid: GridContainer) -> void:
	var h := GameState.home.home()
	var v := _card(grid, "UI_HOME")
	v.add_child(UI.picture(UI.texture(h.texture_path()), 0, 190, true))
	v.add_child(UI.label("%s  ·  %s" % [h.display_name(), UI.t("UI_COMFORT") % GameState.home.comfort()], 26, UI.DARK))
	v.add_child(UI.button(UI.t("UI_HOME_GO"), func() -> void: app.go(HomeScreen.new()), 84))


func _salon_card(grid: GridContainer) -> void:
	var v := _card(grid, "UI_SALON")
	var row := UI.hbox(v, 14)
	row.add_child(PersonArt.portrait(GameState.art_id(), GameState.look(), 170, 190))
	row.add_child(UI.label(UI.t("UI_SALON_HINT"), 24, UI.MUTED))
	row.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UI.button(UI.t("UI_SALON_GO"), func() -> void: app.go(SalonScreen.new()), 84, UI.PURPLE))


func _pet_card(grid: GridContainer) -> void:
	var v := _card(grid, "UI_PETS")
	var p := GameState.pets.pet()
	var row := UI.hbox(v, 14)
	if p:
		row.add_child(UI.picture(UI.texture(p.texture_path()), 170, 190))
		row.add_child(UI.label(UI.t("UI_PET_WITH_YOU") % [p.display_name(), p.bonus], 24, UI.DARK))
	else:
		row.add_child(UI.picture(UI.texture("res://art/pets/cat.png"), 170, 190))
		row.add_child(UI.label(UI.t("UI_PETS_HINT"), 24, UI.MUTED))
	row.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UI.button(UI.t("UI_PETS_GO"), func() -> void: app.go(PetScreen.new()), 84, UI.TEAL))


func _love_card(grid: GridContainer) -> void:
	var v := _card(grid, "UI_LOVE", UI.PAPER_PINK)
	var rel := GameState.relationships
	var c := Db.character(rel.partner)
	if c:
		var row := UI.hbox(v, 14)
		row.add_child(PersonArt.portrait(c.id, c.look, 170, 190))
		row.add_child(UI.label(UI.t("UI_LOVE_WITH") % [c.display_name(), rel.level_name(c.id)], 26, UI.DARK))
		row.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		v.add_child(UI.label(UI.t("UI_LOVE_SINGLE") % int(Db.romance.get("dating_affection", 50)), 24, UI.MUTED))
	v.add_child(UI.button(UI.t("UI_NAV_DATES"), func() -> void: app.go(DatesScreen.new()), 84))
