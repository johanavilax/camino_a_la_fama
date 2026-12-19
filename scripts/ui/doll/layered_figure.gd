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

## Punto de la cabeza (en la imagen de capas) desde donde se mece el pelo: arriba queda quieto
## y las puntas se mueven.
const HAIR_PIVOT := Vector2(230, 60)
## Lo que se ve en modo retrato (en px de la capa): la cabeza y los hombros.
const PORTRAIT_VIEW := Rect2(120, 10, 220, 250)

## Brazos que se levantan (al celebrar): se cortan de estas capas con las máscaras de
## tools/make_arm_masks.py y se giran desde el hombro. El resto (falda, pantalón, pelo...) no se mueve.
const ARM_PIVOT_L := Vector2(165, 212)
const ARM_PIVOT_R := Vector2(295, 212)
const ARM_UP := 2.35  ## radianes con los brazos arriba del todo (unos 135°)

static var _cache := {}   # ruta -> Texture2D
static var _split_cache := {}   # ruta -> [cuerpo, brazo izq, brazo der] (Texture2D)
static var _masks: Array[Image] = []
## Piel: el color de la base (Clásica) y las capas en gris que se tiñen para otros tonos.
const BASE_SKIN := Color("#e8b08b")
const SKIN_GRAY := 0.75   ## el mismo GRAY de tools/make_skin_masks.py
const SKIN_PREFIX := "mascaras/piel_"

static var _dyed := {}   # "ruta|#color" -> Texture2D (pelo teñido en el salón)
## Maquillaje del salón sobre la cara (máscaras de tools/make_face_masks.py) y cuánto se nota.
const MAKEUP := {"shadow": ["sombra", 0.7], "blush": ["rubor", 0.45], "lips": ["labios", 1.0]}

var hair_sway := 0.0   ## inclinación de las puntas del pelo (la pone DollView cada cuadro)
var arm_raise := 0.0   ## 0 = brazos abajo, 1 = arriba (la pone DollView al celebrar)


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
	var skin := _skin_tint()
	var body := _body_layers(skin)
	var layers: Array[String] = [hair + "_atras"]
	layers.append_array(body)
	for slot in CLOTHES_ORDER:
		var g := look.garment(slot)
		if g != null:
			layers.append(g.art)
	layers.append_array(_accessories(ACC_UNDER_HAIR, folder))
	layers.append(hair + "_adelante")
	layers.append_array(_accessories(ACC_OVER_HAIR, folder))
	var k := FIGURE_H / LAYER_FIGURE_H
	var rect := Rect2(FEET - Vector2(LAYER_CENTER_X, LAYER_FEET_Y) * k, LAYER_SIZE * k)
	var base := Transform2D(0.0, Vector2(_s, _s), 0.0, _origin)
	if _portrait:   # retrato: la cabeza y los hombros llenan el cuadro
		k = 1.0
		rect = Rect2(Vector2.ZERO, LAYER_SIZE)
		var ps := minf(_area.x / PORTRAIT_VIEW.size.x, _area.y / PORTRAIT_VIEW.size.y)
		base = Transform2D(0.0, Vector2(ps, ps), 0.0, _area / 2.0 - PORTRAIT_VIEW.get_center() * ps)
	canvas.draw_set_transform_matrix(base)
	var hat := look.garment("hat")
	var swayed := base * _hair_transform(rect.position + HAIR_PIVOT * k)
	var arms: Array[String] = []
	if arm_raise > 0.001:
		arms = _arm_layers(folder)
	for name in layers:
		var r := rect
		if hat != null and name == hat.art:
			r.position.y -= HAT_LIFT * k
		var tex := _texture(folder + name + ".png")
		if arms.has(name):
			tex = _split(folder + name + ".png", tex)[0]   # sin los brazos
		if name == "base" and not arms.is_empty():
			_draw_arms(base, rect, k, arms, folder, skin)   # bajo el cuerpo: el hombro queda tapado
		var is_hair := name == hair + "_atras" or name == hair + "_adelante"
		if is_hair and look.salon.has("hair"):
			tex = _dye(folder + name + ".png", tex, look.garment("hair").color)
		canvas.draw_set_transform_matrix(swayed if is_hair else base)
		canvas.draw_texture_rect(tex, r, false, skin if name.begins_with(SKIN_PREFIX) else Color.WHITE)
		if name == body[-1]:
			_makeup(rect)
	canvas.draw_set_transform_matrix(base)


## Cuerpo y cara: la base, la cara elegida (cara_N, encima de la de la base) y, si el tono de piel
## no es el del dibujo, las capas de piel en gris teñidas (tools/make_skin_masks.py).
func _body_layers(skin: Color) -> Array[String]:
	var tinted := skin != Color.WHITE
	var out: Array[String] = ["base"]
	if tinted:
		out.append(SKIN_PREFIX + "base")
	if look.face_art != "":
		out.append(look.face_art)
		if tinted:
			out.append(SKIN_PREFIX + look.face_art)
	return out


## Color con que se tiñen las capas de piel en gris (blanco = la piel del dibujo, no se tiñe).
func _skin_tint() -> Color:
	var d := Vector3(look.skin.r - BASE_SKIN.r, look.skin.g - BASE_SKIN.g, look.skin.b - BASE_SKIN.b)
	if d.length() < 0.03:
		return Color.WHITE
	return Color(look.skin.r / SKIN_GRAY, look.skin.g / SKIN_GRAY, look.skin.b / SKIN_GRAY)


## Labios, sombra y rubor del salón, pintados sobre la cara de la base.
func _makeup(rect: Rect2) -> void:
	var colors := {"lips": look.lips, "shadow": look.shadow, "blush": look.blush}
	for kind in MAKEUP:
		if look.salon.has(kind):
			var c: Color = colors[kind]
			c.a = MAKEUP[kind][1]
			canvas.draw_texture_rect(_texture("res://art/doll/front/mascaras/%s.png" % MAKEUP[kind][0]), rect, false, c)


## Tiñe una capa de pelo: guarda las luces y sombras del dibujo y cambia el color (una vez por color).
static func _dye(path: String, tex: Texture2D, color: Color) -> Texture2D:
	var key := path + "|" + color.to_html(false)
	if _dyed.has(key):
		return _dyed[key]
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	# brillo promedio del pelo, para que el color elegido quede en los tonos medios
	var total := 0.0
	var n := 0
	for i in range(0, data.size(), 4):
		if data[i + 3] > 128:
			total += 0.299 * data[i] + 0.587 * data[i + 1] + 0.114 * data[i + 2]
			n += 1
	var mid := maxf(total / maxf(n, 1), 1.0)
	for i in range(0, data.size(), 4):
		if data[i + 3] == 0:
			continue
		var k := (0.299 * data[i] + 0.587 * data[i + 1] + 0.114 * data[i + 2]) / mid
		var shine := clampf((k - 1.0) * 0.35, 0.0, 0.6)   # las luces se aclaran hacia blanco
		data[i] = int(clampf(lerpf(color.r * k, 1.0, shine), 0.0, 1.0) * 255.0)
		data[i + 1] = int(clampf(lerpf(color.g * k, 1.0, shine), 0.0, 1.0) * 255.0)
		data[i + 2] = int(clampf(lerpf(color.b * k, 1.0, shine), 0.0, 1.0) * 255.0)
	var out := ImageTexture.create_from_image(Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, data))
	_dyed[key] = out
	return out


## Las capas que tienen brazo o manga (y lo que va en la mano), por nombre de dibujo.
func _arm_layers(folder: String) -> Array[String]:
	var out: Array[String] = ["base"]
	if _skin_tint() != Color.WHITE:
		out.append(SKIN_PREFIX + "base")
	for slot in ["top", "outer"]:
		var g := look.garment(slot)
		if g != null:
			out.append(g.art)
	out.append_array(_accessories(["wrist", "bag"], folder))
	return out


## Dibuja los dos brazos girados desde el hombro. Las mangas van arriba de la piel.
func _draw_arms(base: Transform2D, rect: Rect2, k: float, names: Array[String], folder: String, skin: Color) -> void:
	var left: Array[Texture2D] = []
	var right: Array[Texture2D] = []
	var tints: Array[Color] = []
	for name in names:
		var parts := _split(folder + name + ".png", _texture(folder + name + ".png"))
		left.append(parts[1])
		right.append(parts[2])
		tints.append(skin if name.begins_with(SKIN_PREFIX) else Color.WHITE)
	var a := arm_raise * ARM_UP
	for side in 2:
		var pivot := rect.position + (ARM_PIVOT_L if side == 0 else ARM_PIVOT_R) * k
		var turn := Transform2D(0.0, pivot) * Transform2D(a if side == 0 else -a, Vector2.ZERO) * Transform2D(0.0, -pivot)
		canvas.draw_set_transform_matrix(base * turn)
		var pieces := left if side == 0 else right
		for i in pieces.size():
			canvas.draw_texture_rect(pieces[i], rect, false, tints[i])


## Corta una capa en cuerpo / brazo izquierdo / brazo derecho (una vez por capa).
static func _split(path: String, tex: Texture2D) -> Array:
	if _split_cache.has(path):
		return _split_cache[path]
	if _masks.is_empty():
		for m in ["cuerpo", "brazo_izq", "brazo_der"]:
			var mi: Image = (load("res://art/doll/front/mascaras/%s.png" % m) as Texture2D).get_image()
			mi.convert(Image.FORMAT_RGBA8)
			_masks.append(mi)
	var src := tex.get_image()
	src.convert(Image.FORMAT_RGBA8)
	var out := []
	for mi in _masks:
		var dst := Image.create_empty(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
		dst.blit_rect_mask(src, mi, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i.ZERO)
		out.append(ImageTexture.create_from_image(dst))
	_split_cache[path] = out
	return out


## Inclina el pelo como una cortina: el punto de la cabeza queda quieto, las puntas se corren.
func _hair_transform(pivot: Vector2) -> Transform2D:
	var shear := Transform2D(Vector2(1, 0), Vector2(tan(hair_sway), 1), Vector2.ZERO)
	return Transform2D(0.0, pivot) * shear * Transform2D(0.0, -pivot)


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
