class_name RankingScreen
extends Screen
## El ranking de famosas; tu fila sale en dorado.


func background() -> String:
	return "hotel"


func build() -> void:
	header(UI.t("UI_RANKING_TITLE"), UI.t("UI_RANKING_HINT"))
	var me_row: Control = null
	var list := GameState.ranking()
	for i in list.size():
		var e: Dictionary = list[i]
		var mine: bool = e["me"]
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UI.box(UI.GOLD if mine else UI.ROW, 18, 14))
		add_child(p)
		var h := UI.hbox(p, 20)
		var col: Color = UI.DARK if mine else Color.WHITE
		var pos := UI.label("#%d" % (i + 1), 30, col, HORIZONTAL_ALIGNMENT_LEFT, false)
		pos.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		pos.custom_minimum_size = Vector2(110, 0)
		h.add_child(pos)
		h.add_child(UI.label(str(e["name"]), 30, col, HORIZONTAL_ALIGNMENT_LEFT, false))
		h.add_child(UI.label(UI.t("UI_N_FANS") % UI.num(int(e["fans"])), 28, col, HORIZONTAL_ALIGNMENT_RIGHT, false))
		if mine:
			me_row = p
	if me_row:
		app.scroll_to(me_row)
