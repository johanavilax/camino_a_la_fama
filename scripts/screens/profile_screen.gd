class_name ProfileScreen
extends Screen
## Perfil: cambiar el nombre, ver estadísticas, música y sonidos, volver al menú
## principal y reiniciar la partida.


func background() -> String:
	return "estudio"


func build() -> void:
	header(UI.t("UI_NAV_PROFILE"))
	var row := UI.hbox(self, 26)
	standing_me(row)
	var right := UI.vbox(row, 22)

	var v := UI.card(right)
	v.add_child(UI.label(UI.t("UI_NAME"), 28, UI.MUTED))
	var name_row := UI.hbox(v, 14)
	var edit := LineEdit.new()
	edit.text = GameState.player_name
	edit.max_length = 20
	edit.custom_minimum_size = Vector2(0, 86)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.add_theme_font_size_override("font_size", 36)
	name_row.add_child(edit)
	var save := UI.button(UI.t("UI_SAVE"), _save_name.bind(edit), 86)
	save.size_flags_horizontal = Control.SIZE_SHRINK_END
	save.custom_minimum_size = Vector2(220, 86)
	name_row.add_child(save)

	var s := UI.card(right)
	s.add_child(UI.label(UI.t("UI_STATS"), 36, UI.DARK))
	s.add_child(UI.label(UI.t("UI_STATS_1") % [GameState.fame.rank_name(), UI.num(GameState.fame.fans), GameState.fame.ranking_position()], 28, UI.DARK))
	s.add_child(UI.label(UI.t("UI_STATS_2") % [UI.num(GameState.fame.money), GameState.fame.stars], 28, UI.DARK))
	s.add_child(UI.label(UI.t("UI_STATS_3") % [GameState.work.total_completed(), GameState.wardrobe.owned.size()], 28, UI.DARK))

	var a := UI.card(right, UI.ROW)
	a.add_child(UI.label(UI.t("UI_SETTINGS"), 30, UI.GOLD))
	var arow := UI.hbox(a, 14)
	arow.add_child(UI.button(UI.t("UI_MUSIC_ON") if Settings.music_on else UI.t("UI_MUSIC_OFF"), func() -> void:
		Settings.set_music(not Settings.music_on)
		rebuild(), 76, UI.TEAL))
	arow.add_child(UI.button(UI.t("UI_SFX_ON") if Settings.sfx_on else UI.t("UI_SFX_OFF"), func() -> void:
		Settings.set_sfx(not Settings.sfx_on)
		rebuild(), 76, UI.TEAL))
	arow.add_child(UI.button(UI.t("UI_MAIN_MENU"), app.main_menu, 76, UI.PURPLE))

	var dedication := UI.card(right, UI.PAPER_GOLD)
	dedication.add_child(UI.label(UI.t("UI_DEDICATION_TITLE"), 30, UI.GOLD))
	dedication.add_child(UI.button(UI.t("UI_DEDICATION_OPEN"), _show_dedication, 76, UI.PINK))

	var r := UI.card(right, UI.ROW)
	r.add_child(UI.label(UI.t("UI_RESET_HINT"), 26, UI.SOFT))
	r.add_child(UI.button(UI.t("UI_RESET"), _confirm_reset, 80))


func _save_name(edit: LineEdit) -> void:
	GameState.set_player_name(edit.text)
	edit.text = GameState.player_name
	toast(UI.t("UI_NAME_SAVED"))


func _confirm_reset() -> void:
	app.overlays.popup(UI.t("UI_RESET_Q"), UI.t("UI_RESET_BODY"), [[UI.t("UI_RESET_YES"), _do_reset], [UI.t("UI_CANCEL"), Callable()]])


func _show_dedication() -> void:
	app.overlays.popup(UI.t("UI_DEDICATION_TITLE"), UI.t("UI_DEDICATION_BODY"),
		[[UI.t("UI_CONTINUE"), Callable()]])


func _do_reset() -> void:
	app.new_game(GameState.slot)
