class_name PersonArt
extends RefCounted
## Dibujos ilustrados de personas (art/people/<id>.png, con fondo transparente, recortados
## justo a la figura y con los pies abajo). Si una persona no tiene dibujo, se usa la muñeca (DollView).
## Los dibujos se hicieron con un modelo de IA gratis (SDXL-Turbo); ver tools/make_people.py.

const DIR := "res://art/people/"
const HEAD_PART := 0.2   ## qué parte de arriba del dibujo es la cabeza (para los retratos)


static func path_for(id: String) -> String:
	return DIR + id + ".png"


static func has_art(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_for(id))


## La persona de cuerpo entero, parada sobre el borde de abajo del cuadro w x h.
static func full(id: String, look: Look, w: float, h: float, spotlight := false) -> Control:
	if not has_art(id) or LayeredFigure.can_draw(look):   # la Laura por piezas gana al dibujo viejo
		var d := DollView.create(look, w, h, spotlight)
		d.hair_moves = true
		return d
	var tex: Texture2D = load(path_for(id))
	var box := Control.new()
	box.custom_minimum_size = Vector2(w, h)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.28)
	sb.set_corner_radius_all(999)
	shadow.add_theme_stylebox_override("panel", sb)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(shadow)
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(r)
	var place := func() -> void:
		# fuera de un contenedor el tamaño puede seguir en 0: se usa el mínimo pedido
		var bs := box.size if box.size.x > 0 and box.size.y > 0 else box.custom_minimum_size
		var k := minf(bs.x / tex.get_width(), bs.y / tex.get_height())
		var sz := Vector2(tex.get_width(), tex.get_height()) * k
		r.position = Vector2((bs.x - sz.x) / 2, bs.y - sz.y)
		r.size = sz
		shadow.size = Vector2(sz.x * 0.8, 22)
		shadow.position = Vector2((bs.x - shadow.size.x) / 2, bs.y - 16)
	box.resized.connect(place)
	place.call()
	_breathe(r)
	return box


## Retrato: la cabeza y los hombros, recortados de arriba del dibujo.
static func portrait(id: String, look: Look, w: float, h: float) -> Control:
	if not has_art(id) or LayeredFigure.can_draw(look):
		return DollView.create_portrait(look, w, h)
	var tex: Texture2D = load(path_for(id))
	var at := AtlasTexture.new()
	at.atlas = tex
	var tw := float(tex.get_width())
	var th := float(tex.get_height()) * HEAD_PART * 1.5
	at.region = Rect2(0, 0, tw, minf(th, tex.get_height()))
	var r := TextureRect.new()
	r.texture = at
	r.custom_minimum_size = Vector2(w, h)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func _breathe(r: TextureRect) -> void:
	r.resized.connect(func() -> void:
		r.pivot_offset = Vector2(r.size.x / 2.0, r.size.y))
	r.pivot_offset = Vector2(r.size.x / 2.0, r.size.y)
	var tw := r.create_tween().set_loops()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(r, "scale:y", 1.012, 1.4)
	tw.tween_property(r, "scale:y", 0.995, 1.4)


## Un cliente de trabajo: uno de los dibujos client_<estilo>_<a|b|c>, siempre el mismo para el mismo trabajo.
static func client_for(seed_text: String, style: String) -> String:
	var options: Array[String] = []
	for v in ["a", "b", "c", "d"]:
		var id := "client_%s_%s" % [style, v]
		if has_art(id):
			options.append(id)
	if options.is_empty():
		return ""
	return options[absi(hash(seed_text)) % options.size()]
