class_name PhotoGame
extends MiniGame
## "Foto con encuadre": arrastra el marco para centrar a la modelo y toma tres fotos.

const SHOTS := 3
const ROUND_BEATS := 8.0
const FRAME_WIDTH := 180.0
const HIT_TOLERANCE := 55.0
const FRAME_TOP := 112.0
const FRAME_HEIGHT := 220.0

var good_shots := 0
var shots_taken := 0
var subject_x := SIZE.x / 2.0
var frame_x := SIZE.x / 2.0
var _elapsed := 0.0
var _time_left := 0.0
var _flash := 0.0
var _prompt: Label
var _bar: ProgressBar


func _ready() -> void:
	var v := VBoxContainer.new()
	v.size = SIZE
	v.add_theme_constant_override("separation", 10)
	add_child(v)

	_prompt = UI.label("", 30, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_prompt)
	_bar = UI.bar(UI.GOLD, 16)
	_bar.max_value = ROUND_BEATS * MiniGame.beat("photo")
	v.add_child(_bar)
	var button := UI.button(UI.t("MINI_PHOTO_CAPTURE"), capture, 100, UI.PINK)
	button.custom_minimum_size.y = 76
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(button)
	_start_shot()


static func score_for(got: int) -> int:
	if got >= SHOTS:
		return 2
	if got >= 2:
		return 1
	return 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		move_frame_to(event.position.x)
	elif event is InputEventMouseMotion and event.button_mask != 0:
		move_frame_to(event.position.x)


func move_frame_to(x: float) -> void:
	frame_x = clampf(x, FRAME_WIDTH / 2.0, SIZE.x - FRAME_WIDTH / 2.0)
	queue_redraw()


func capture() -> void:
	if _done:
		return
	if absf(frame_x - subject_x) <= HIT_TOLERANCE:
		good_shots += 1
		Sound.sfx("click")
	else:
		Sound.sfx("miss")
	shots_taken += 1
	_flash = 0.12
	if shots_taken >= SHOTS:
		finish(score_for(good_shots))
	else:
		_start_shot()


func _start_shot() -> void:
	_time_left = ROUND_BEATS * MiniGame.beat("photo")
	if is_instance_valid(_prompt):
		_prompt.text = UI.t("MINI_PHOTO_ASK") % [shots_taken + 1, SHOTS]


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	_time_left -= delta
	_flash = maxf(0.0, _flash - delta)
	subject_x = SIZE.x / 2.0 + sin(_elapsed * 1.8) * 250.0
	_bar.value = maxf(_time_left, 0.0)
	if _time_left <= 0.0:
		capture()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#302047"))
	for x in range(100, int(SIZE.x), 110):
		draw_line(Vector2(x, FRAME_TOP), Vector2(x, FRAME_TOP + FRAME_HEIGHT), Color(1, 1, 1, 0.12), 2)

	var head := Vector2(subject_x, FRAME_TOP + 60)
	draw_circle(head, 19, Color("#f1c29c"))
	draw_arc(head, 19, PI, TAU, 24, Color("#57364f"), 7)
	draw_colored_polygon(PackedVector2Array([
		Vector2(subject_x - 30, FRAME_TOP + 100),
		Vector2(subject_x + 30, FRAME_TOP + 100),
		Vector2(subject_x + 45, FRAME_TOP + 190),
		Vector2(subject_x - 45, FRAME_TOP + 190),
	]), Color("#e85d91"))
	draw_line(Vector2(subject_x - 22, FRAME_TOP + 125), Vector2(subject_x - 48, FRAME_TOP + 178), Color("#f1c29c"), 9, true)
	draw_line(Vector2(subject_x + 22, FRAME_TOP + 125), Vector2(subject_x + 48, FRAME_TOP + 178), Color("#f1c29c"), 9, true)
	draw_line(Vector2(subject_x - 18, FRAME_TOP + 190), Vector2(subject_x - 22, FRAME_TOP + 218), Color("#f1c29c"), 9, true)
	draw_line(Vector2(subject_x + 18, FRAME_TOP + 190), Vector2(subject_x + 22, FRAME_TOP + 218), Color("#f1c29c"), 9, true)

	var frame := Rect2(frame_x - FRAME_WIDTH / 2.0, FRAME_TOP, FRAME_WIDTH, FRAME_HEIGHT)
	draw_rect(frame, Color(1, 1, 1, 0.04), true)
	draw_rect(frame, UI.GOLD, false, 5)
	for fraction in [0.33, 0.66]:
		draw_line(Vector2(frame.position.x + frame.size.x * fraction, FRAME_TOP),
			Vector2(frame.position.x + frame.size.x * fraction, FRAME_TOP + FRAME_HEIGHT), Color(1, 1, 1, 0.35), 2)
		draw_line(Vector2(frame.position.x, FRAME_TOP + FRAME_HEIGHT * fraction),
			Vector2(frame.position.x + FRAME_WIDTH, FRAME_TOP + FRAME_HEIGHT * fraction), Color(1, 1, 1, 0.35), 2)
	if _flash > 0.0:
		draw_rect(frame, Color(1, 1, 1, _flash * 2.5), true)
