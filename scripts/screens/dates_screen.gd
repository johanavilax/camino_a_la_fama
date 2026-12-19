class_name DatesScreen
extends Screen
## Todos los chicos que se pueden conocer, dónde están y cómo va la relación.


func music() -> String:
	return "date"


func background() -> String:
	return "cafe"


func build() -> void:
	header(UI.t("UI_NAV_DATES"), UI.t("UI_DATES_HINT"))
	var grid := UI.grid(self, 2)
	for c in Db.characters:
		if c.dateable:
			_character_card(grid, c)


func _character_card(grid: GridContainer, c: CharacterData) -> void:
	var loc := GameState.whereabouts(c)
	var v := UI.card(grid, UI.PAPER_PINK)
	var row := UI.hbox(v, 18)
	var face := PersonArt.full(c.id, c.look, 120, 200)
	row.add_child(face)
	var info := UI.vbox(row, 6)
	if not GameState.relationships.knows(c.id):
		_unknown(v, info, face, loc, GameState.has_appeared(c))
		return
	info.add_child(UI.label("%s  ·  %s" % [c.display_name(), GameState.relationships.level_name(c.id)], 36, UI.DARK))
	info.add_child(UI.label(c.description(), 24, UI.MUTED))
	var bar := UI.bar(UI.PINK, 22)
	bar.max_value = 100
	bar.value = GameState.relationships.of(c.id)
	info.add_child(bar)
	info.add_child(UI.label(UI.t("UI_AFFECTION_AT") % [GameState.relationships.of(c.id), loc.display_name()], 24, UI.DARK))
	info.add_child(UI.label(StoryDirector.where_text(c).get_slice("\n", 1), 20, UI.MUTED))
	_romance_button(v, c)
	_go_button(v, loc)


## Todavía no lo conoces: silueta negra, sin nombre, y dónde encontrarlo.
## Si la historia aún no lo trae (appears_at), solo dice que llegará más adelante.
func _unknown(v: VBoxContainer, info: VBoxContainer, face: Control, loc: LocationData, appeared: bool) -> void:
	face.modulate = Color(0, 0, 0, 0.9)
	info.add_child(UI.label(UI.t("UI_DATES_UNKNOWN_NAME"), 36, UI.DARK))
	info.add_child(UI.label(UI.t("UI_DATES_UNKNOWN"), 24, UI.MUTED))
	if not appeared:
		info.add_child(UI.label(UI.t("UI_DATES_LATER"), 24, UI.DARK))
		return
	info.add_child(UI.label(UI.t("UI_DATES_MEET_AT") % loc.display_name(), 24, UI.DARK))
	_go_button(v, loc)


func _go_button(v: VBoxContainer, loc: LocationData) -> void:
	if not GameState.is_location_open(loc):
		v.add_child(UI.disabled_button(UI.t("UI_OPENS_AT_RANK") % GameState.fame.rank_name(loc.min_rank)))
	elif loc.city_id != GameState.current_city:
		v.add_child(UI.button(UI.t("UI_IN_OTHER_CITY") % Db.city(loc.city_id).display_name(), func() -> void: app.go(TravelScreen.new()), 84, UI.TEAL))
	else:
		v.add_child(UI.button(UI.t("UI_GO_TO") % loc.display_name(), app.open_location.bind(loc.id), 84))


## Noviazgo -> compromiso -> boda: el botón dice qué sigue y qué falta.
func _romance_button(v: VBoxContainer, c: CharacterData) -> void:
	var next := GameState.romance_next(c.id)
	if next.is_empty():
		v.add_child(UI.disabled_button(UI.t("UI_ROMANCE_MARRIED")))
		return
	var label := UI.t("UI_ROMANCE_NEXT_%d" % int(next["stage"]))
	if int(next["money"]) > 0:
		label += "  " + UI.cost(int(next["money"]), false)
	match GameState.can_advance_romance(c.id):
		GameState.RomanceResult.OK:
			v.add_child(UI.button(label, _advance.bind(c.id), 84, UI.GOLD))
		GameState.RomanceResult.TAKEN:
			return
		GameState.RomanceResult.NOT_THE_ONE:
			var one := Db.character(str(Db.romance.get("the_one", "")))
			if one and GameState.has_appeared(one):
				v.add_child(UI.disabled_button(UI.t("UI_ROMANCE_FRIENDS") % one.display_name()))
			elif one:
				v.add_child(UI.disabled_button(UI.t("UI_ROMANCE_WAITING")))
		GameState.RomanceResult.LOW_AFFECTION:
			v.add_child(UI.disabled_button(UI.t("UI_ROMANCE_NEED_AFFECTION") % int(next["affection"])))
		GameState.RomanceResult.NO_MONEY:
			v.add_child(UI.disabled_button(label))
		GameState.RomanceResult.NEED_LOOK:
			v.add_child(UI.disabled_button(UI.t("UI_ROMANCE_NEED_LOOK") % [int(next["points"]), Db.style_name(str(next["look"]))]))


func _advance(id: String) -> void:
	if GameState.advance_romance(id) == GameState.RomanceResult.OK:
		app.story.romance(Db.character(id))
		rebuild()
