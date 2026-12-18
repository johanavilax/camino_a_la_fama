class_name DollView
extends Control
## Muestra a una persona (Look) estilo ilustración de moda. Este nodo solo elige quién dibuja:
##   LayeredFigure (Laura por piezas, capas PNG) si todo lo que lleva tiene dibujo;
##   si no, FemaleFigure (cuerpo, cara, cabello) + Clothes (ropa)  ó  MaleFigure.
## Todos heredan de FigurePainter (scripts/ui/doll/), que tiene las ayudas de dibujo.

var look: Look = Look.new()
var spotlight := true
var portrait := false   ## solo la cara y los hombros
var _breathe_tween: Tween


func _ready() -> void:
	if portrait:
		return
	pivot_offset = size / 2.0
	pivot_offset.y = size.y
	resized.connect(_set_breath_pivot)
	_breathe_tween = create_tween().set_loops()
	_breathe_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breathe_tween.tween_property(self, "scale:y", 1.012, 1.5)
	_breathe_tween.tween_property(self, "scale:y", 0.995, 1.5)


func _set_breath_pivot() -> void:
	pivot_offset = Vector2(size.x / 2.0, size.y)


func set_look(l: Look) -> void:
	look = l if l != null else Look.new()
	queue_redraw()


## Atajo para crear una muñeca de un tamaño dado.
static func create(l: Look, w: float, h: float, with_spotlight := false) -> DollView:
	var d := DollView.new()
	d.custom_minimum_size = Vector2(w, h)
	d.spotlight = with_spotlight
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.set_look(l)
	return d


## Retrato: solo la cabeza y los hombros, para elegir caras o mostrar partidas.
static func create_portrait(l: Look, w: float, h: float) -> DollView:
	var d := create(l, w, h)
	d.portrait = true
	d.clip_contents = true
	return d


func _draw() -> void:
	var painter: FigurePainter
	if LayeredFigure.can_draw(look):
		painter = LayeredFigure.new()
	elif look.male:
		painter = MaleFigure.new()
	else:
		painter = FemaleFigure.new()
	painter.begin(self, look, size, portrait)
	if not portrait:
		painter.paint_stage(spotlight)
	painter.paint()
	painter.end()
