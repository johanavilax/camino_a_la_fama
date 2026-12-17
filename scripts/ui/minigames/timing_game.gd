class_name TimingGame
extends MiniGame
## "Pose perfecta": una estrella va y viene por una barra; toca cuando pase por la zona dorada.

const BAR := Rect2(50, 150, 760, 70)
const ZONE_W := 120.0
const NEAR := 90.0     ## cerca de la zona también cuenta (score 1)
## Una ida (o una vuelta) de la estrella dura dos pulsos de su música.
const SWEEP_BEATS := 2.0

var zone_x := 0.0      ## centro de la zona dorada, en píxeles dentro de la barra
var _t := 0.0
var _star: Texture2D


func _init() -> void:
	super()
	zone_x = randf_range(ZONE_W, BAR.size.x - ZONE_W)
	_t = randf()
	_star = UI.texture("res://art/ui/star.png")
	var go := UI.button(UI.t("MINI_GO"), func() -> void: finish(score_for(marker_x() - zone_x)), 110, UI.GOLD)
	go.position = Vector2(SIZE.x / 2 - 170, 280)
	go.size = Vector2(340, 110)
	add_child(go)



## Puntaje según qué tan lejos del centro de la zona quedó la estrella.
static func score_for(offset: float) -> int:
	var d := absf(offset)
	if d <= ZONE_W / 2:
		return 2
	if d <= ZONE_W / 2 + NEAR:
		return 1
	return 0


## Dónde va la estrella (ida y vuelta suave).
func marker_x() -> float:
	return (0.5 - 0.5 * cos(PI * _t / (SWEEP_BEATS * MiniGame.beat("timing")))) * BAR.size.x


func _process(delta: float) -> void:
	if not _done:
		_t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(BAR, Color("#3d1a4d"))
	var near := Rect2(BAR.position.x + zone_x - ZONE_W / 2 - NEAR, BAR.position.y, ZONE_W + NEAR * 2, BAR.size.y)
	draw_rect(near.intersection(BAR), Color(1, 0.79, 0.3, 0.3))
	draw_rect(Rect2(BAR.position.x + zone_x - ZONE_W / 2, BAR.position.y, ZONE_W, BAR.size.y), UI.GOLD)
	draw_rect(BAR, UI.PINK, false, 4.0)
	var c := Vector2(BAR.position.x + marker_x(), BAR.get_center().y)
	if _star:
		draw_texture_rect(_star, Rect2(c - Vector2(48, 48), Vector2(96, 96)), false)
	else:
		draw_circle(c, 36, Color.WHITE)
