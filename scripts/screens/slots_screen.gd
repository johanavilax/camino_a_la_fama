class_name SlotsScreen
extends Screen
## Las partidas guardadas: jugar, borrar o empezar una nueva en un espacio.

var choosing_new := false   ## true si se llegó aquí para empezar una partida y no había espacio


func _init(for_new_game := false) -> void:
	super()
	choosing_new = for_new_game


func fullscreen() -> bool:
	return true


func music() -> String:
	return "title"


func background() -> String:
	return "hotel"


func build() -> void:
	header(UI.t("UI_SLOTS_TITLE"), UI.t("UI_SLOTS_FULL") if choosing_new else UI.t("UI_SLOTS_HINT") % SaveSlots.COUNT,
		func() -> void: app.go(TitleScreen.new()))
	var row := UI.hbox(self, 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for n in range(1, SaveSlots.COUNT + 1):
		_slot_card(row, n)


func _slot_card(row: HBoxContainer, n: int) -> void:
	var d := SaveSlots.read(n)
	var v := UI.card(row, UI.CREAM, 22)
	v.custom_minimum_size = Vector2(520, 0)
	v.add_child(UI.label(UI.t("UI_SLOT_N") % n, 26, UI.MUTED))
	if d.is_empty():
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", UI.box(Color(0.22, 0.08, 0.3, 0.15), 24, 0))
		frame.custom_minimum_size = Vector2(0, 360)
		v.add_child(frame)
		v.add_child(UI.label(UI.t("UI_SLOT_EMPTY"), 40, UI.DARK))
		v.add_child(UI.button(UI.t("UI_NEW_HERE"), app.new_game.bind(n), 84, UI.PURPLE))
		return
	var face := PersonArt.portrait(SaveSlots.art_of(d), SaveSlots.look_of(d), 300, 360)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.box(Color(0.22, 0.08, 0.3, 0.85), 24, 0))
	frame.clip_contents = true
	frame.add_child(face)
	v.add_child(frame)
	var name := str(d.get("player_name", ""))
	v.add_child(UI.label(name, 40, UI.DARK))
	v.add_child(UI.label(UI.t("UI_SLOT_INFO") % [TitleScreen._rank_name(d), UI.num(int(d.get("fans", 0))), UI.num(int(d.get("money", 0)))], 24, UI.MUTED))
	var when := SaveSlots.saved_text(d)
	if when != "":
		v.add_child(UI.label(UI.t("UI_SLOT_SAVED") % when, 22, UI.MUTED))
	var btns := UI.hbox(v, 12)
	if choosing_new:
		btns.add_child(UI.button(UI.t("UI_NEW_HERE"), _confirm_overwrite.bind(n, name), 84, UI.PURPLE))
	else:
		btns.add_child(UI.button(UI.t("UI_PLAY"), app.play_slot.bind(n), 84))
		btns.add_child(UI.button(UI.t("UI_DELETE"), _confirm_delete.bind(n, name), 84, UI.ROW))


func _confirm_delete(n: int, name: String) -> void:
	app.overlays.popup(UI.t("UI_DELETE_Q"), UI.t("UI_DELETE_BODY") % name,
		[[UI.t("UI_DELETE_YES"), func() -> void:
			GameState.delete_slot(n)
			rebuild()], [UI.t("UI_CANCEL"), Callable()]])


func _confirm_overwrite(n: int, name: String) -> void:
	app.overlays.popup(UI.t("UI_OVERWRITE_Q"), UI.t("UI_OVERWRITE_BODY") % name,
		[[UI.t("UI_OVERWRITE_YES"), app.new_game.bind(n)], [UI.t("UI_CANCEL"), Callable()]])
