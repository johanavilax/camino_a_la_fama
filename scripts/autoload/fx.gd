extends CanvasLayer
## Efectos de "juice" (autoload "Fx"): lluvia de estrellitas, rebote al tocar y entrada de ventanas.
## Va en una capa por encima de todo, así el efecto sigue aunque el botón ya no exista
## (por ejemplo, si el botón cambió de pantalla).

const SPARKLE := preload("res://art/ui/sparkle.png")
const STAR := preload("res://art/ui/star.png")

## Grupo de los dibujos de Laura en pantalla (para que salten al conseguir algo).
const PLAYER_GROUP := "player_figure"

var _ramp: Gradient


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ramp = Gradient.new()
	_ramp.set_color(0, Color(1, 0.95, 0.7, 1))
	_ramp.set_color(1, Color(1, 0.75, 0.9, 0))   # termina transparente (salida suave)
	_ramp.add_point(0.6, Color(1, 0.85, 0.4, 0.9))
	GameState.got_something.connect(cheer_player)


## Estallido de estrellitas doradas en una posición de pantalla.
func star_burst(at: Vector2, amount := 12, big := false) -> void:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.9 if big else 0.6
	p.texture = STAR if big else SPARKLE
	p.position = at
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 160.0 if not big else 260.0
	p.initial_velocity_max = 320.0 if not big else 560.0
	p.gravity = Vector2(0, 520)
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	p.scale_amount_min = 0.35 if not big else 0.5
	p.scale_amount_max = 0.75 if not big else 1.0
	p.color_ramp = _ramp
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


## Rebote corto al tocar (se aplasta y vuelve con un saltito).
func bounce(c: Control) -> void:
	if not is_instance_valid(c) or not c.is_inside_tree():
		return
	_kill(c)
	c.pivot_offset = c.size / 2.0
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(0.93, 0.93), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	c.set_meta("fx_tween", tw)


## Entrada de una ventana: crece un poco y aparece.
func pop_in(c: Control) -> void:
	_kill(c)
	c.modulate.a = 0.0
	c.scale = Vector2(0.86, 0.86)
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	c.set_meta("fx_tween", tw)
	# El tamaño real se conoce un cuadro después: centra el pivote entonces.
	c.resized.connect(func() -> void: c.pivot_offset = c.size / 2.0, CONNECT_ONE_SHOT)
	c.pivot_offset = c.size / 2.0


## Saltito de alegría (sube y cae con rebote). Repetirlo mientras salta no hace nada.
func hop(c: Control, height_part := 0.05) -> void:
	if not is_instance_valid(c) or not c.is_inside_tree():
		return
	if c.has_meta("hop_tween") and (c.get_meta("hop_tween") as Tween).is_running():
		return
	var y := c.position.y
	var tw := c.create_tween()
	tw.tween_property(c, "position:y", y - c.size.y * height_part, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "position:y", y, 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	c.set_meta("hop_tween", tw)
	star_burst(c.get_global_rect().get_center() - Vector2(0, c.size.y * 0.2), 10)


## Laura salta cuando consigues algo (dinero, fans, estrellas o una prenda): a la que esté
## en pantalla (grupo PLAYER_GROUP). Espera un poquito por si la pantalla se está rearmando.
func cheer_player() -> void:
	await get_tree().create_timer(0.15).timeout
	for n in get_tree().get_nodes_in_group(PLAYER_GROUP):
		if n is Control and (n as Control).is_visible_in_tree():
			if n.has_method("cheer"):
				n.cheer()   # la muñeca por capas además levanta los brazos
			else:
				hop(n)


func _kill(c: Control) -> void:
	if c.has_meta("fx_tween"):
		var old: Tween = c.get_meta("fx_tween")
		if old and old.is_valid():
			old.kill()
