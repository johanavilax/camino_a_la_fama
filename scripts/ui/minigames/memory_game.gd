class_name MemoryGame
extends MiniGame
## "Memoria de estrella": se iluminan unas estrellas en orden; repítelo tocándolas igual.

const LENGTH := 4
const COLORS := [Color("#ff4f9a"), Color("#ffc94d"), Color("#b05cff"), Color("#1fa3b8")]

var sequence: Array[int] = []
var correct := 0
var _buttons: Array[Button] = []
var _showing := true


func _init() -> void:
	super()
	for i in LENGTH:
		sequence.append(randi() % COLORS.size())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.position = Vector2(40, 120)
	row.size = Vector2(SIZE.x - 80, 200)
	add_child(row)
	for i in COLORS.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(170, 170)
		b.text = "★"
		b.add_theme_font_size_override("font_size", 90)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(state, UI.box(COLORS[i], 40, 10))
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_disabled_color", Color.WHITE)
		b.modulate = Color(1, 1, 1, 0.45)
		b.pressed.connect(press.bind(i))
		row.add_child(b)
		_buttons.append(b)


func _ready() -> void:
	var tw := create_tween()
	tw.tween_interval(0.6)
	for i in sequence:
		var b := MiniGame.beat("memory")
		tw.tween_callback(Sound.sfx.bind("note_%d" % i))
		tw.tween_property(_buttons[i], "modulate:a", 1.0, 0.06)
		tw.tween_interval(b * 0.7)
		tw.tween_property(_buttons[i], "modulate:a", 0.45, 0.06)
		tw.tween_interval(b * 0.3)
	tw.tween_callback(func() -> void:
		_showing = false
		for b in _buttons:
			b.modulate.a = 1.0)



static func score_for(right: int) -> int:
	if right >= LENGTH:
		return 2
	if right >= LENGTH / 2:
		return 1
	return 0


## Tocar una estrella (las pruebas también lo usan). Un error termina el juego.
func press(i: int) -> void:
	if _done or _showing:
		return
	if sequence[correct] != i:
		finish(score_for(correct))
		return
	correct += 1
	Sound.sfx("note_%d" % i)
	Fx.bounce(_buttons[i])
	if correct >= LENGTH:
		finish(score_for(correct))


## Para las pruebas: saltarse la demostración.
func skip_demo() -> void:
	_showing = false
