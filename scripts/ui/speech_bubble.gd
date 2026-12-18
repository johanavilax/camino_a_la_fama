class_name SpeechBubble
extends PanelContainer
## Globo de diálogo con piquito hacia la derecha (hacia quien habla).
## Se le agregan cosas en body.

var body: VBoxContainer


func _init(border: Color) -> void:
	var sb := UI.bubble_box(border, 36, 5)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 24
	sb.content_margin_bottom = 26
	add_theme_stylebox_override("panel", sb)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	add_child(body)
	var tail := Polygon2D.new()
	tail.polygon = PackedVector2Array([Vector2(0, -30), Vector2(46, 0), Vector2(0, 26)])
	tail.color = sb.bg_color
	add_child(tail)
	resized.connect(func() -> void: tail.position = Vector2(size.x - 4, size.y * 0.32))
