class_name MakeupGame
extends MiniGame
## "Maquillaje rápido": completa tres looks eligiendo el tono pedido antes de que acabe el tiempo.

const ROUNDS := 3
const ROUND_BEATS := 7.0
const AREAS := ["MINI_MAKEUP_AREA_EYES", "MINI_MAKEUP_AREA_LIPS", "MINI_MAKEUP_AREA_CHEEKS"]
const SHADE_KEYS := ["MINI_MAKEUP_SHADE_ROSE", "MINI_MAKEUP_SHADE_CORAL", "MINI_MAKEUP_SHADE_BERRY"]
const SHADES := [Color("#a83e70"), Color("#c84c62"), Color("#704064")]

var correct := 0
var round_index := 0
var answer := -1
var _area := 0
var _applied_area := -1
var _applied_shade := Color("#c84c78")
var _left := 0.0
var _ask: Label
var _bar: ProgressBar
var _row: HBoxContainer


static func score_for(right: int) -> int:
	if right >= ROUNDS:
		return 2
	if right >= 2:
		return 1
	return 0


func _ready() -> void:
	var v := VBoxContainer.new()
	v.size = SIZE
	v.add_theme_constant_override("separation", 14)
	add_child(v)
	_ask = UI.label("", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)   # se lee sobre el fondo oscuro
	v.add_child(_ask)
	_bar = UI.bar(UI.GOLD, 16)
	v.add_child(_bar)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 18)
	v.add_child(_row)
	_next_round()


func _next_round() -> void:
	if round_index >= ROUNDS:
		finish(score_for(correct))
		return
	round_index += 1
	for child in _row.get_children():
		child.queue_free()
	answer = randi_range(0, SHADES.size() - 1)
	_area = randi_range(0, AREAS.size() - 1)
	_ask.text = UI.t("MINI_MAKEUP_ASK") % [
		round_index, ROUNDS, UI.t(SHADE_KEYS[answer]), UI.t(AREAS[_area])
	]
	for i in SHADES.size():
		var button := UI.button(UI.t(SHADE_KEYS[i]), pick.bind(i), 90, SHADES[i])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_row.add_child(button)
	_left = ROUND_BEATS * MiniGame.beat("makeup")
	_bar.max_value = _left
	_bar.value = _left


func pick(shade: int) -> void:
	if _done:
		return
	if shade >= 0 and shade < SHADES.size():
		_applied_area = _area
		_applied_shade = SHADES[shade]
	if shade == answer:
		correct += 1
		Sound.sfx("coin")
	else:
		Sound.sfx("miss")
	queue_redraw()
	_next_round()


func _process(delta: float) -> void:
	if _done or _left <= 0.0:
		return
	_left -= delta
	_bar.value = maxf(_left, 0.0)
	if _left <= 0.0:
		pick(-1)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#5a244a"))
	var center := Vector2(SIZE.x / 2.0, 285)
	draw_circle(center, 83, Color("#43243e"))
	draw_circle(center, 70, Color("#f2c5a5"))
	var blush := Color("#df8296") if _applied_area != 2 else _applied_shade
	draw_circle(center + Vector2(-38, 17), 12, Color(blush.r, blush.g, blush.b, 0.42))
	draw_circle(center + Vector2(38, 17), 12, Color(blush.r, blush.g, blush.b, 0.42))
	var shadow := Color("#d98aa6") if _applied_area != 0 else _applied_shade
	for side in [-1, 1]:
		var eye := center + Vector2(side * 28, -12)
		draw_circle(eye, 13, Color(shadow.r, shadow.g, shadow.b, 0.62))
		draw_line(eye + Vector2(-10, 0), eye + Vector2(10, 0), Color("#382438"), 4, true)
		draw_circle(eye + Vector2(0, 2), 3, Color("#382438"))
	var lip_color := Color("#c75e79") if _applied_area != 1 else _applied_shade
	# labio de arriba y de abajo por separado (un solo polígono que pasa dos veces por el centro no se puede rellenar)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-17, 30), center + Vector2(-8, 26), center + Vector2(0, 28),
		center + Vector2(8, 26), center + Vector2(17, 30)
	]), lip_color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-17, 30), center + Vector2(17, 30), center + Vector2(8, 37), center + Vector2(-8, 37)
	]), lip_color)
