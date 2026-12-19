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
var _sway_tween: Tween
var _move_tween: Tween
var hair_moves := false   ## el pelo se mece (redibuja cada cuadro: solo para la muñeca grande de cada pantalla)
var _layered := false     ## la última vez se dibujó con capas
var _time := 0.0

## Animación de reposo, toda por código (no necesita dibujos nuevos):
## respira (sube y baja un poquito), se balancea apoyada en los pies y, si es Laura por capas,
## el pelo se mece. cheer() = saltito al tocarla; twirl() = da una vuelta al cambiar de ropa.
const BREATH := 0.012          ## cuánto se estira al respirar
const BREATH_TIME := 1.5       ## segundos de inhalar (y lo mismo de exhalar)
const SWAY := 0.006            ## radianes que se inclina a cada lado
const SWAY_TIME := 2.6
const HAIR_SWAY := 0.02        ## inclinación de las puntas del pelo
const HAIR_SPEED := 1.7


func _ready() -> void:
	if portrait:
		return
	_set_breath_pivot()
	resized.connect(_set_breath_pivot)
	_breathe_tween = create_tween().set_loops()
	_breathe_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breathe_tween.tween_property(self, "scale:y", 1.0 + BREATH, BREATH_TIME)
	_breathe_tween.tween_property(self, "scale:y", 1.0 - BREATH * 0.4, BREATH_TIME)
	_sway_tween = create_tween().set_loops()
	_sway_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_sway_tween.tween_property(self, "rotation", SWAY, SWAY_TIME)
	_sway_tween.tween_property(self, "rotation", -SWAY, SWAY_TIME * 2.0)
	_sway_tween.tween_property(self, "rotation", 0.0, SWAY_TIME)
	_time = randf() * 10.0   # para que dos muñecas juntas no se muevan igual


func _process(delta: float) -> void:
	if hair_moves and _layered and not portrait and is_visible_in_tree():
		_time += delta
		queue_redraw()


## Saltito con estrellitas (por ejemplo, al tocarla).
func cheer() -> void:
	if portrait or not is_inside_tree():
		return
	if _move_tween and _move_tween.is_running():
		return
	var y := position.y
	_move_tween = create_tween()
	_move_tween.tween_property(self, "position:y", y - size.y * 0.04, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_move_tween.tween_property(self, "position:y", y, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	Fx.star_burst(get_global_rect().get_center() - Vector2(0, size.y * 0.2), 10)


## Da una vuelta (se angosta y vuelve) y brilla: para cuando cambia de ropa.
func twirl() -> void:
	if portrait or not is_inside_tree():
		return
	if _move_tween:
		_move_tween.kill()
		scale.x = 1.0
	_move_tween = create_tween()
	for i in 2:
		_move_tween.tween_property(self, "scale:x", 0.08, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_move_tween.tween_property(self, "scale:x", 1.0, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame   # recién creada, el contenedor todavía no la ubicó
	if is_inside_tree():
		Fx.star_burst(get_global_rect().get_center(), 14, true)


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


## Que salte con estrellitas al tocarla (Armario, Creador).
func make_tappable() -> void:
	hair_moves = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
			cheer())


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
	_layered = painter is LayeredFigure
	if _layered:
		painter.hair_sway = sin(_time * HAIR_SPEED) * HAIR_SWAY if hair_moves and not portrait else 0.0
	painter.begin(self, look, size, portrait)
	if not portrait:
		painter.paint_stage(spotlight)
	painter.paint()
	painter.end()
