class_name TopBar
extends PanelContainer
## Barra de arriba: energía, dinero, estrellas, rango y progreso de fans.
## Se actualiza sola cuando cambia la partida o cada segundo.

var _energy: Label
var _money: Label
var _stars: Label
var _rank: Label
var _fans: Label
var _fans_bar: ProgressBar


func _ready() -> void:
	var sb := UI.box(Color(0.07, 0.02, 0.1, 0.85), 0, 14)
	sb.border_width_bottom = 3
	sb.border_color = Color(UI.GOLD, 0.6)
	add_theme_stylebox_override("panel", sb)
	var row := UI.hbox(self, 28)
	_energy = _stat(row, Color("#7ef0c8"), 300, "i_energy")
	_money = _stat(row, Color("#9fe870"), 200, "i_money")
	_stars = _stat(row, UI.GOLD, 170, "i_star")
	_rank = _stat(row, UI.PINK, 230, "i_crown")
	var fans_box := VBoxContainer.new()
	fans_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fans_box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(fans_box)
	_fans = UI.label("", 24, UI.SOFT, HORIZONTAL_ALIGNMENT_LEFT, false)
	fans_box.add_child(_fans)
	_fans_bar = UI.bar(UI.GOLD, 20)
	fans_box.add_child(_fans_bar)
	GameState.changed.connect(refresh)
	GameState.tick.connect(refresh)
	refresh()


func refresh() -> void:
	var e := UI.t("UI_TOP_ENERGY") % [GameState.energy.current, Energy.MAX]
	var secs := GameState.energy.seconds_to_next()
	if secs > 0:
		e += UI.t("UI_TOP_ENERGY_NEXT") % ("%d:%02d" % [secs / 60, secs % 60])
	_energy.text = e
	_money.text = UI.t("UI_TOP_MONEY") % UI.num(GameState.fame.money)
	_stars.text = UI.t("UI_TOP_STARS") % GameState.fame.stars
	_rank.text = UI.t("UI_TOP_RANK") % GameState.fame.rank_name()
	var next := GameState.fame.next_rank_fans()
	if next < 0:
		_fans.text = UI.t("UI_TOP_FANS_MAX") % [UI.num(GameState.fame.fans), GameState.fame.ranking_position()]
		_fans_bar.min_value = 0
		_fans_bar.max_value = 1
		_fans_bar.value = 1
	else:
		_fans.text = UI.t("UI_TOP_FANS") % [UI.num(GameState.fame.fans), UI.num(next), GameState.fame.rank_name(GameState.fame.rank + 1), GameState.fame.ranking_position()]
		_fans_bar.min_value = GameState.fame.rank_floor()
		_fans_bar.max_value = next
		_fans_bar.value = GameState.fame.fans


func _stat(parent: Control, color: Color, width: int, icon: String) -> Label:
	var h := UI.hbox(parent, 10)
	h.custom_minimum_size = Vector2(width, 0)
	var tr := TextureRect.new()
	tr.texture = load("res://art/ui/%s.png" % icon)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(54, 54)
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tr)
	var l := UI.label("", 24, color, HORIZONTAL_ALIGNMENT_LEFT, false)
	l.add_theme_font_override("font", UI.FONT_SEMI)
	h.add_child(l)
	return l
