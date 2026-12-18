class_name RhythmGame
extends MiniGame
## "Ritmo de pasarela": caen estrellas por tres carriles al compás de la música;
## toca el botón de su carril cuando la estrella cruce la línea dorada.

const LANES := 3
const NOTES := 8
const HIT_Y := 300.0
const WINDOW := 55.0           ## qué tan cerca de la línea cuenta como acierto
const FALL_BEATS := 2.0        ## cada estrella tarda dos pulsos en llegar a la línea
const LANE_COLORS := [Color("#ff4f9a"), Color("#ffc94d"), Color("#1fa3b8")]

var hits := 0
var _notes: Array[Dictionary] = []   # {lane, t0 (cuándo nace), node}
var _t := 0.0
var _plan: Array[Dictionary] = []    # {lane, at}: cuándo nace cada estrella
var _lane_w := 0.0


func _init() -> void:
	super()
	_lane_w = SIZE.x / LANES
	var b := MiniGame.beat("rhythm")
	var at := 0.8
	for i in NOTES:
		_plan.append({"lane": randi() % LANES, "at": at})
		at += b * (1.0 if i % 3 != 2 else 0.5)
	var row := HBoxContainer.new()
	row.position = Vector2(0, HIT_Y + 40)
	row.size = Vector2(SIZE.x, 90)
	row.add_theme_constant_override("separation", 0)
	add_child(row)
	for lane in LANES:
		var btn := UI.button("★", hit_lane.bind(lane), 90, LANE_COLORS[lane])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(btn)


static func score_for(got: int) -> int:
	if got >= NOTES - 1:
		return 2
	if got >= NOTES / 2:
		return 1
	return 0


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	while not _plan.is_empty() and _plan[0]["at"] <= _t:
		var p: Dictionary = _plan.pop_front()
		var star := TextureRect.new()
		star.texture = UI.texture("res://art/ui/star.png")
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.size = Vector2(80, 80)
		star.modulate = LANE_COLORS[p["lane"]].lightened(0.3)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(star)
		_notes.append({"lane": p["lane"], "t0": _t, "node": star})
	var speed := HIT_Y / (FALL_BEATS * MiniGame.beat("rhythm"))
	for n in _notes.duplicate():
		var y := (_t - float(n["t0"])) * speed
		var star: Control = n["node"]
		star.position = Vector2(_lane_w * (int(n["lane"]) + 0.5) - 40, y - 40)
		if y > HIT_Y + WINDOW:
			_remove(n)
	if _plan.is_empty() and _notes.is_empty():
		finish(score_for(hits))
	queue_redraw()


## Tocar un carril (las pruebas también lo usan).
func hit_lane(lane: int) -> void:
	if _done:
		return
	var speed := HIT_Y / (FALL_BEATS * MiniGame.beat("rhythm"))
	for n in _notes:
		var y := (_t - float(n["t0"])) * speed
		if int(n["lane"]) == lane and absf(y - HIT_Y) <= WINDOW:
			hits += 1
			Sound.sfx("note_%d" % lane)
			Fx.star_burst((n["node"] as Control).get_global_rect().get_center(), 8)
			_remove(n)
			return
	Sound.sfx("miss")


func _remove(n: Dictionary) -> void:
	_notes.erase(n)
	(n["node"] as Node).queue_free()


func _draw() -> void:
	draw_rect(Rect2(0, 0, SIZE.x, HIT_Y + 40), Color("#3d1a4d"))
	for lane in range(1, LANES):
		draw_line(Vector2(_lane_w * lane, 0), Vector2(_lane_w * lane, HIT_Y + 40), Color(1, 1, 1, 0.15), 2)
	draw_line(Vector2(0, HIT_Y), Vector2(SIZE.x, HIT_Y), UI.GOLD, 6)
