class_name TitleScreen
extends Screen
## Pantalla de inicio: el nombre del juego, la protagonista y las opciones
## (continuar la última partida, empezar una nueva, ver las partidas, música).


func fullscreen() -> bool:
	return true


func music() -> String:
	return "title"


func background() -> String:
	return "ciudad"


func build() -> void:
	var row := UI.hbox(self, 60)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var star := PersonArt.full("laura_elegante", _star_look(), 400, 860, true)
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(star)
	star.add_child(Sparkles.create(16, 44, 3))

	var v := UI.vbox(row, 26, false)
	v.custom_minimum_size = Vector2(760, 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var t := UI.title(UI.t("UI_GAME_TITLE"), 110, UI.GOLD)
	t.add_theme_color_override("font_shadow_color", Color(0.3, 0, 0.2, 0.8))
	t.add_theme_constant_override("shadow_offset_y", 6)
	var title_box := MarginContainer.new()
	title_box.add_child(t)
	title_box.add_child(Sparkles.create(12, 46, 11))
	v.add_child(title_box)
	v.add_child(UI.label(UI.t("UI_TAGLINE"), 34, Color.WHITE))
	v.add_child(Control.new())

	var last := Settings.last_slot
	if last > 0 and SaveSlots.exists(last):
		var d := SaveSlots.read(last)
		var b := UI.button(UI.t("UI_CONTINUE_GAME"), app.play_slot.bind(last), 110)
		v.add_child(b)
		v.add_child(UI.label(UI.t("UI_CONTINUE_AS") % [str(d.get("player_name", "")), _rank_name(d), UI.num(int(d.get("fans", 0)))], 26, UI.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.button(UI.t("UI_NEW_GAME"), _new_game, 100, UI.PURPLE))
	v.add_child(UI.button(UI.t("UI_SAVES"), func() -> void: app.go(SlotsScreen.new()), 90, UI.ROW))
	var audio := UI.hbox(v, 16)
	audio.add_child(UI.button(UI.t("UI_MUSIC_ON") if Settings.music_on else UI.t("UI_MUSIC_OFF"), _toggle_music, 76, UI.TEAL))
	audio.add_child(UI.button(UI.t("UI_SFX_ON") if Settings.sfx_on else UI.t("UI_SFX_OFF"), _toggle_sfx, 76, UI.TEAL))


## La protagonista por defecto (cara y ropa del inicio).
func _star_look() -> Look:
	var w := Wardrobe.new()
	w.reset()
	return w.look()


static func _rank_name(d: Dictionary) -> String:
	return Db.ranks[clampi(int(d.get("rank", 0)), 0, Db.ranks.size() - 1)].display_name()


func _new_game() -> void:
	var free := SaveSlots.first_free()
	if free > 0:
		app.new_game(free)
	else:
		app.go(SlotsScreen.new(true))


func _toggle_music() -> void:
	Settings.set_music(not Settings.music_on)
	rebuild()


func _toggle_sfx() -> void:
	Settings.set_sfx(not Settings.sfx_on)
	rebuild()
