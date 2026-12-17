class_name DollView
extends Control
## Muestra a una persona (Look) estilo ilustración de moda. Este nodo solo elige quién dibuja:
##   FemaleFigure (cuerpo, cara, cabello) + Clothes (ropa)  ó  MaleFigure.
## Todos heredan de FigurePainter (scripts/ui/doll/), que tiene las ayudas de dibujo.

var look: Look = Look.new()
var spotlight := true
var portrait := false   ## solo la cara y los hombros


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
	var painter: FigurePainter = MaleFigure.new() if look.male else FemaleFigure.new()
	painter.begin(self, look, size, portrait)
	if not portrait:
		painter.paint_stage(spotlight)
	painter.paint()
	painter.end()
