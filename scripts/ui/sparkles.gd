class_name Sparkles
extends Control
## Destellos que titilan (crecen, giran un poco y se apagan) dentro de su rectángulo.
## Se pone encima de títulos, ventanas o la pantalla de inicio; no bloquea toques.

const SPARKLE := preload("res://art/ui/sparkle.png")
const STAR := preload("res://art/ui/star.png")

var count := 14
var max_size := 34.0
var seed_value := 7
var _items := []     # [pos (0..1), fase, velocidad, tamaño, es_estrella]
var _time := 0.0


static func create(n := 14, size := 34.0, rng_seed := 7) -> Sparkles:
	var s := Sparkles.new()
	s.count = n
	s.max_size = size
	s.seed_value = rng_seed
	return s


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in count:
		_items.append([Vector2(rng.randf(), rng.randf()), rng.randf() * TAU, rng.randf_range(1.2, 2.6),
				rng.randf_range(0.45, 1.0) * max_size, rng.randf() < 0.25])


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for it in _items:
		var k := 0.5 + 0.5 * sin(_time * it[2] + it[1])
		k = k * k * k                                  # brillan un momento y descansan
		if k < 0.03:
			continue
		var sz: float = it[3] * (0.4 + 0.6 * k)
		var pos: Vector2 = it[0] * size
		var tex: Texture2D = STAR if it[4] else SPARKLE
		draw_set_transform(pos, (_time * 0.6 + it[1]) * (0.4 if it[4] else 0.0), Vector2.ONE)
		draw_texture_rect(tex, Rect2(-sz / 2.0, -sz / 2.0, sz, sz), false, Color(1, 1, 1, k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
