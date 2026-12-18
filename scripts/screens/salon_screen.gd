class_name SalonScreen
extends Screen
## Salón de belleza: labios, sombra de ojos, rubor y tinte de pelo. Tocas un color para
## probarlo (se ve en el retrato) y pagas para quedártelo. "Natural" vuelve al de tu cara, gratis.

const KINDS := ["lips", "shadow", "blush", "hair"]
const TABS := {"lips": "SALON_LIPS", "shadow": "SALON_SHADOW", "blush": "SALON_BLUSH", "hair": "SALON_HAIR"}

var kind := "lips"
var _preview := ""      ## color que se está probando ("" = nada)
var _portrait: DollView
var _pay: Container


func background() -> String:
	return "boutique"


func build() -> void:
	header(UI.t("UI_SALON"), UI.t("UI_SALON_HINT"), func() -> void: app.go(LifeScreen.new()))
	var row := UI.hbox(self, 26)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.card_box(Color(0.22, 0.08, 0.3, 0.75), 30, 10))
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(frame)
	_portrait = DollView.create_portrait(_look(), 520, 600)
	frame.add_child(_portrait)

	var right := UI.vbox(row, 20)
	var tabs := UI.hbox(right, 12)
	for k in KINDS:
		tabs.add_child(UI.button(UI.t(TABS[k]), _set_kind.bind(k), 74, UI.PINK if k == kind else UI.ROW))
	var v := UI.card(right)
	var info: Dictionary = Db.makeup.get(kind, {})
	v.add_child(UI.label(UI.t("UI_SALON_PRICES") % [UI.cost(int(info.get("price", 0)), false), UI.cost(int(Db.makeup.get("star_price", 2)), true)], 24, UI.MUTED))
	var grid := UI.grid(v, 6)
	for hex in info.get("colors", []) + info.get("stars", []):
		grid.add_child(_swatch(str(hex), str(hex) in info.get("stars", [])))
	_pay = UI.vbox(right, 14)
	_pay_row()


func _look() -> Look:
	return GameState.look({}, {kind: _preview} if _preview != "" else {})


func _set_kind(k: String) -> void:
	kind = k
	_preview = ""
	rebuild()


func _swatch(hex: String, premium: bool) -> Button:
	var b := UI.invisible_button()
	b.flat = false
	b.custom_minimum_size = Vector2(110, 110)
	var mine := GameState.beauty.get_color(kind) == hex
	var sel := _preview == hex
	var sb := UI.box(Color(hex), 55, 0)
	sb.border_width_left = 6 if sel or mine else 3
	sb.border_width_right = sb.border_width_left
	sb.border_width_top = sb.border_width_left
	sb.border_width_bottom = sb.border_width_left
	sb.border_color = UI.PINK if sel else (UI.GOLD if mine or premium else Color(1, 1, 1, 0.8))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	if premium:
		var s := UI.picture(UI.texture("res://art/ui/star.png"), 40, 40)
		s.position = Vector2(66, 4)
		b.add_child(s)
	b.pressed.connect(_try.bind(hex))
	return b


func _try(hex: String) -> void:
	_preview = hex
	rebuild()


func _pay_row() -> void:
	var row := UI.hbox(_pay, 14)
	if _preview != "" and _preview != GameState.beauty.get_color(kind):
		var p := Beauty.price(kind, _preview)
		row.add_child(UI.button(UI.t("UI_SALON_BUY") % UI.cost(int(p[0]), bool(p[1])), _buy, 86, UI.GOLD if p[1] else UI.PINK))
	else:
		row.add_child(UI.disabled_button(UI.t("UI_SALON_PICK")))
	if GameState.beauty.get_color(kind) != "":
		row.add_child(UI.button(UI.t("UI_SALON_NATURAL"), _natural, 86, UI.ROW))


func _buy() -> void:
	var r := GameState.apply_makeup(kind, _preview)
	if r != GameState.BuyResult.OK:
		toast(UI.t("UI_NO_MONEY") if r == GameState.BuyResult.NO_MONEY else UI.t("UI_NO_STARS"))
		return
	Fx.star_burst(_portrait.get_global_rect().get_center(), 26, true)
	toast(UI.t("UI_SALON_DONE"))
	_preview = ""
	rebuild()


func _natural() -> void:
	GameState.apply_makeup(kind, "")
	_preview = ""
	rebuild()
