class_name StarsGame
extends MiniGame
## "Atrapa los destellos": aparecen estrellas en lugares al azar; tócalas antes de que se vayan.

const COUNT := 6
const LIFE := 1.2       ## cuánto dura cada una
const STAR_SIZE := 110.0

var caught := 0
var _spawned := 0


func _init() -> void:
	super()
	var tm := Timer.new()
	tm.wait_time = MiniGame.beat("stars") * 1.5   # una estrella cada pulso y medio
	tm.autostart = true
	tm.timeout.connect(_spawn.bind(tm))
	add_child(tm)



static func score_for(got: int) -> int:
	if got >= COUNT - 1:
		return 2
	if got >= COUNT / 2:
		return 1
	return 0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#3d1a4d"))
	draw_rect(Rect2(Vector2.ZERO, SIZE), UI.PINK, false, 4.0)


func _spawn(tm: Timer) -> void:
	if _done:
		return
	if _spawned >= COUNT:
		tm.stop()
		get_tree().create_timer(LIFE).timeout.connect(func() -> void: finish(score_for(caught)))
		return
	_spawned += 1
	var b := TextureButton.new()
	b.texture_normal = UI.texture("res://art/ui/star.png")
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.size = Vector2(STAR_SIZE, STAR_SIZE)
	b.pivot_offset = b.size / 2
	b.position = Vector2(randf_range(20, SIZE.x - STAR_SIZE - 20), randf_range(20, SIZE.y - STAR_SIZE - 20))
	b.pressed.connect(catch_star.bind(b))
	add_child(b)
	var tw := b.create_tween()
	b.scale = Vector2(0.3, 0.3)
	tw.tween_property(b, "scale", Vector2.ONE, 0.15)
	tw.tween_interval(LIFE - 0.4)
	tw.tween_property(b, "modulate:a", 0.0, 0.25)
	tw.tween_callback(b.queue_free)


## Atrapar una estrella (también lo usan las pruebas).
func catch_star(b: Control) -> void:
	if _done or not is_instance_valid(b) or b.is_queued_for_deletion():
		return
	caught += 1
	Sound.sfx("tap")
	Fx.star_burst(b.get_global_rect().get_center(), 10)
	b.queue_free()
	if caught >= COUNT:
		finish(score_for(caught))
