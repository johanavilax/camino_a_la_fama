class_name PetScreen
extends Screen
## Mascotas: adoptar (dinero o estrellas), elegir cuál te acompaña y jugar con ella.
## La que te acompaña da más fans en cada trabajo y sale contigo en casa.


func background() -> String:
	return "playa"


func build() -> void:
	header(UI.t("UI_PETS"), UI.t("UI_PETS_HINT"), func() -> void: app.go(LifeScreen.new()))
	var p := GameState.pets.pet()
	if p:
		var v := UI.card(self, UI.PAPER_PINK)
		var row := UI.hbox(v, 24)
		row.add_child(UI.picture(UI.texture(p.texture_path()), 240, 240))
		var info := UI.vbox(row, 12)
		info.add_child(UI.title(p.display_name(), 46, UI.PINK))
		info.add_child(UI.label(UI.t("UI_PET_WITH_YOU") % [p.display_name(), p.bonus], 28, UI.DARK))
		var wait := GameState.pets.seconds_to_play()
		if wait > 0:
			info.add_child(UI.disabled_button(UI.t("UI_PET_PLAY_WAIT") % Clock.span_text(wait)))
		else:
			info.add_child(UI.button(UI.t("UI_PET_PLAY"), _play, 84, UI.GREEN))
	var grid := UI.grid(self, 4)
	for pd in Db.pets:
		_pet_card(grid, pd)


func _pet_card(grid: GridContainer, pd: PetData) -> void:
	var active := pd.id == GameState.pets.active
	var v := UI.card(grid, UI.PAPER_PINK if active else UI.CARD, 18)
	v.add_child(UI.picture(UI.texture(pd.texture_path()), 0, 190))
	v.add_child(UI.label(pd.display_name(), 28, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label(pd.description(), 20, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label(UI.t("UI_PET_BONUS") % pd.bonus, 22, UI.PINK, HORIZONTAL_ALIGNMENT_CENTER))
	if active:
		v.add_child(UI.disabled_button(UI.t("UI_PET_ACTIVE"), 70))
	elif GameState.pets.owns(pd.id):
		v.add_child(UI.button(UI.t("UI_PET_CHOOSE"), _adopt.bind(pd.id), 70, UI.PURPLE))
	elif GameState.fame.rank < pd.min_rank:
		v.add_child(UI.disabled_button(UI.t("UI_OPENS_AT_RANK") % GameState.fame.rank_name(pd.min_rank), 70))
	else:
		v.add_child(UI.button(UI.t("UI_PET_ADOPT") % UI.cost(pd.price, pd.in_stars), _adopt.bind(pd.id), 70, UI.GOLD if pd.in_stars else UI.PINK))


func _adopt(id: String) -> void:
	var owned := GameState.pets.owns(id)
	var r := GameState.adopt_pet(id)
	if r != GameState.BuyResult.OK:
		toast(UI.t("UI_NO_MONEY") if r == GameState.BuyResult.NO_MONEY else UI.t("UI_NO_STARS"))
		return
	if not owned:
		Fx.star_burst(get_global_mouse_position(), 24, true)
		app.overlays.popup(UI.t("UI_PET_NEW"), UI.t("UI_PET_NEW_BODY") % [Db.pet(id).display_name(), Db.pet(id).bonus], [[UI.t("UI_NICE"), Callable()]])
	rebuild()


func _play() -> void:
	if GameState.play_with_pet():
		Fx.star_burst(get_global_mouse_position(), 18)
		toast(UI.t("UI_PET_PLAYED") % GameState.pets.pet().display_name())
	rebuild()
