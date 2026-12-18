class_name LayeredFigure
extends FigurePainter
## Laura por piezas: en vez de dibujarla a mano, pone capas PNG una encima de otra
## (art/doll/<pose>/). Se usa solo cuando el peinado y toda la ropa puesta tienen su dibujo
## ("art" en items.json); si falta alguno, DollView vuelve a la figura dibujada a mano.
##
## Las capas miden 460 x 960 y comparten la misma posición: se ponen tal cual, una sobre otra.

const LAYER_SIZE := Vector2(460, 960)
const LAYER_FEET_Y := 942.0      ## dónde pisan los pies en la imagen
const LAYER_CENTER_X := 230.0
const LAYER_FIGURE_H := 936.0    ## de la punta del pelo a los pies
const FIGURE_H := 420.0          ## alto que ocupa en el espacio de FigurePainter
## Orden de abajo hacia arriba (el pelo de atrás va antes que el cuerpo).
const CLOTHES_ORDER := ["bottom", "top", "dress", "outer", "shoes"]
## Accesorios: los que quedan bajo el pelo de adelante y los que van encima.
## Un accesorio sin dibujo simplemente no se ve (no hace volver la muñeca vieja).
const ACC_UNDER_HAIR := ["belt", "necklace"]
const ACC_OVER_HAIR := ["wrist", "bag", "earrings", "glasses", "hat"]
## Las capas de sombrero están guardadas esta cantidad de px más abajo, para que la copa quepa
## por encima de la cabeza (ver tools/clothes_sheets/hoja6.py).
const HAT_LIFT := 120.0

static var _cache := {}   # ruta -> Texture2D


## ¿Se puede dibujar este look con capas? (todas las piezas que se ven tienen dibujo)
static func can_draw(l: Look) -> bool:
	if l.male:
		return false
	var p := Db.pose_for("")
	var hair := l.garment("hair")
	if p == null or hair == null or hair.art == "":
		return false
	if not ResourceLoader.exists(p.folder() + hair.art + "_atras.png"):
		return false
	for slot in CLOTHES_ORDER:
		var g := l.garment(slot)
		if g != null and (g.art == "" or not ResourceLoader.exists(p.folder() + g.art + ".png")):
			return false
	return true


func paint() -> void:
	var folder := Db.pose_for("").folder()
	var hair := look.garment("hair").art
	var layers: Array[String] = [hair + "_atras", "base"]
	for slot in CLOTHES_ORDER:
		var g := look.garment(slot)
		if g != null:
			layers.append(g.art)
	layers.append_array(_accessories(ACC_UNDER_HAIR, folder))
	layers.append(hair + "_adelante")
	layers.append_array(_accessories(ACC_OVER_HAIR, folder))
	canvas.draw_set_transform(_origin, 0.0, Vector2(_s, _s))
	var k := FIGURE_H / LAYER_FIGURE_H
	var rect := Rect2(FEET - Vector2(LAYER_CENTER_X, LAYER_FEET_Y) * k, LAYER_SIZE * k)
	var hat := look.garment("hat")
	for name in layers:
		var r := rect
		if hat != null and name == hat.art:
			r.position.y -= HAT_LIFT * k
		canvas.draw_texture_rect(_texture(folder + name + ".png"), r, false)


func _accessories(slots: Array, folder: String) -> Array[String]:
	var out: Array[String] = []
	for slot in slots:
		var g := look.garment(slot)
		if g != null and g.art != "" and ResourceLoader.exists(folder + g.art + ".png"):
			out.append(g.art)
	return out


static func _texture(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]
