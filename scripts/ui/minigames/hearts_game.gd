class_name HeartsGame
extends MiniGame
## "Lluvia de corazones": caen corazones (y algún corazón roto). Toca o arrastra para mover
## la cesta y atrapa los corazones; los rotos restan.

const DURATION_BEATS := 14.0
const BASKET := Vector2(150, 60)
const FALL_SPEED := 260.0

var caught := 0
var _t := 0.0
var _next := 0.4
var _basket_x := SIZE.x / 2
var _target_x := SIZE.x / 2
var _drops: Array[Dictionary] = []   # {pos: Vector2, bad: bool}


static func score_for(got: int) -> int:
	if got >= 7:
		return 2
	if got >= 4:
		return 1
	return 0


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed or e is InputEventMouseMotion and e.button_mask != 0:
		move_to(e.position.x)


## Mover la cesta (las pruebas también lo usan).
func move_to(x: float) -> void:
	_target_x = clampf(x, BASKET.x / 2, SIZE.x - BASKET.x / 2)


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	_basket_x = lerpf(_basket_x, _target_x, minf(1.0, delta * 12.0))
	var b := MiniGame.beat("hearts")
	if _t >= _next and _t < DURATION_BEATS * b:
		_next += b
		_drops.append({"pos": Vector2(randf_range(40, SIZE.x - 40), -30), "bad": randf() < 0.2})
	var catch_y := SIZE.y - BASKET.y
	for d in _drops.duplicate():
		d["pos"].y += FALL_SPEED * delta
		if d["pos"].y >= catch_y and d["pos"].y < catch_y + 30 and absf(d["pos"].x - _basket_x) < BASKET.x / 2 + 20:
			caught += -1 if d["bad"] else 1
			caught = maxi(caught, 0)
			Sound.sfx("miss" if d["bad"] else "note_%d" % (caught % 4))
			_drops.erase(d)
		elif d["pos"].y > SIZE.y + 30:
			_drops.erase(d)
	if _t >= DURATION_BEATS * b + 2.0:
		finish(score_for(caught))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#5a2050"))
	var font := get_theme_default_font()
	for d in _drops:
		var c := Color("#8a6b93") if d["bad"] else UI.PINK
		draw_string(font, d["pos"] - Vector2(28, -20), "♥" if not d["bad"] else "✗", HORIZONTAL_ALIGNMENT_CENTER, 56, 64, c)
	var r := Rect2(_basket_x - BASKET.x / 2, SIZE.y - BASKET.y, BASKET.x, BASKET.y - 8)
	draw_rect(r, UI.GOLD)
	draw_rect(r, Color("#3a1440"), false, 4)
	draw_string(font, Vector2(20, 46), "♥ %d" % caught, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO, SIZE), UI.PINK, false, 4)
