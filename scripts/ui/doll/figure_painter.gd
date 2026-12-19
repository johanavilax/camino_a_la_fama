class_name FigurePainter
extends RefCounted
## Base de los que dibujan una figura (cuerpo, ropa...) dentro de un DollView.
## Guarda el lienzo (canvas), el Look y la escala, y tiene las ayudas de dibujo comunes:
## formas con curva suave y luz (_shape), curvas (_curve), elipses (_ellipse) y espejo (_mirror).
## Todas las coordenadas están en un espacio fijo de W x H (200 x 440) y se escalan al tamaño real.

const W := 200.0
const H := 440.0
const LINE := Color(0.18, 0.08, 0.12, 0.55)
const HEAD_SCALE := 1.38               ## cabeza más grande que el cuerpo (estilo muñeca fashion)
const HEAD_PIVOT := Vector2(100, 96)
const FEET := Vector2(100, 428)
## Brazo izquierdo con la mano en la cadera y brazo derecho relajado (figura femenina).
const ARM_HIP := [Vector2(74, 103), Vector2(63, 110), Vector2(56, 126), Vector2(50, 146), Vector2(45, 162), Vector2(48, 170), Vector2(58, 180), Vector2(70, 190), Vector2(75, 184), Vector2(64, 174), Vector2(56, 164), Vector2(59, 148), Vector2(66, 130), Vector2(76, 120)]
const ARM_DOWN := [Vector2(127, 104), Vector2(137, 114), Vector2(143, 142), Vector2(147, 172), Vector2(153, 202), Vector2(156, 228), Vector2(147, 231), Vector2(143, 204), Vector2(136, 174), Vector2(130, 145), Vector2(124, 122)]
const HAND_HIP := [Vector2(67, 185), Vector2(75, 181), Vector2(83, 184), Vector2(87, 190), Vector2(85, 195), Vector2(78, 197), Vector2(71, 195), Vector2(66, 191)]
const HAND_DOWN := [Vector2(146, 228), Vector2(155, 227), Vector2(159, 234), Vector2(159, 244), Vector2(156, 251), Vector2(151, 252), Vector2(147, 247), Vector2(145, 238)]
const WRIST_HIP := Vector2(71, 187)
const WRIST_DOWN := Vector2(151, 224)        ## el cuerpo crece o se ensancha desde los pies
## Mandíbula y mentón según la forma de cara (del lado derecho al izquierdo, en el espacio de la cabeza).
const JAWS := {
	"oval": [Vector2(123, 63), Vector2(116, 77), Vector2(100, 87), Vector2(84, 77), Vector2(77, 63)],
	"round": [Vector2(125, 62), Vector2(121, 78), Vector2(100, 87), Vector2(79, 78), Vector2(75, 62)],
	"heart": [Vector2(123, 60), Vector2(114, 77), Vector2(104, 86), Vector2(100, 87), Vector2(96, 86), Vector2(86, 77), Vector2(77, 60)],
	"square": [Vector2(125, 64), Vector2(123, 78), Vector2(110, 86), Vector2(90, 86), Vector2(77, 78), Vector2(75, 64)],
	"sharp": [Vector2(124, 58), Vector2(117, 74), Vector2(106, 85), Vector2(100, 88), Vector2(94, 85), Vector2(83, 74), Vector2(76, 58)],
}

var canvas: CanvasItem
var look: Look
var _s := 1.0
var _origin := Vector2.ZERO
var _build := Vector2.ONE
var _portrait := false
var _area := Vector2.ZERO


## Prepara el dibujo para un lienzo de un tamaño dado.
## Zona que se ve en modo retrato (la cabeza y los hombros).
const PORTRAIT := Rect2(46, -30, 108, 128)


func begin(target: CanvasItem, l: Look, area: Vector2, portrait := false) -> void:
	canvas = target
	look = l
	_portrait = portrait
	_area = area
	_build = Vector2(l.width, l.height)
	var view := PORTRAIT if portrait else Rect2(0, 0, W, H)
	if portrait:
		view.position += _head_pivot() - HEAD_PIVOT      # el retrato sigue a la cabeza
	_s = minf(area.x / view.size.x, area.y / view.size.y)
	_origin = area / 2.0 - view.get_center() * _s


## Dibuja la figura. Lo implementa cada tipo de figura.
func paint() -> void:
	pass


## Luz de fondo (opcional) y sombra en el piso.
func paint_stage(spotlight: bool) -> void:
	_body_space()
	if spotlight:
		for i in 10:
			var r := 95.0 - i * 8.0
			_ellipse(Vector2(100, 230), Vector2(r, r * 2.1), Color(1, 0.85, 0.95, 0.035))
	_ellipse(Vector2(100, 428), Vector2(58, 8), Color(0, 0, 0, 0.22))


func end() -> void:
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _body_space() -> void:
	canvas.draw_set_transform(_origin + _s * (FEET - FEET * _build), 0.0, _s * _build)


## La cabeza no se deforma con la complexión: solo sigue al cuello.
func _head_space() -> void:
	var k := HEAD_SCALE
	canvas.draw_set_transform(_origin + _s * (_head_pivot() - HEAD_PIVOT * k), 0.0, Vector2(_s * k, _s * k))


func _head_pivot() -> Vector2:
	return FEET + (HEAD_PIVOT - FEET) * _build


## Contorno de la cara: frente y sienes comunes + mandíbula según look.face_shape.
func _face_outline(default_shape: String, widen := 1.0) -> Array:
	var jaw: Array = JAWS.get(look.face_shape if look.face_shape != "" else default_shape, JAWS["oval"])
	var pts := [Vector2(100, 27), Vector2(117, 31), Vector2(124, 46)]
	pts.append_array(jaw)
	pts.append_array([Vector2(76, 46), Vector2(83, 31)])
	var out := []
	for p in pts:
		out.append(Vector2(100 + (p.x - 100) * widen, p.y))
	return out


## Rasgo propio dibujado sobre el peinado (en el espacio de la cabeza).
func _signature() -> void:
	match look.signature:
		"star_clip":
			_star(Vector2(119, 33), 7.5, Color("#ffc94d"))
			_star(Vector2(110, 29), 3.2, Color("#fff2b0"))
		"rose":
			for i in 5:
				var a := TAU * i / 5.0
				_ellipse(Vector2(124, 40) + Vector2(cos(a), sin(a)) * 3.4, Vector2(3.6, 3.6), Color("#d81b4a"))
			_ellipse(Vector2(124, 40), Vector2(2.6, 2.6), Color("#8e0f2e"))
			_shape([Vector2(118, 46), Vector2(122, 44), Vector2(120, 50)], Color("#2f8f4e"), false)
		"headphones":
			draw_polyline(_curve([Vector2(74, 58), Vector2(76, 30), Vector2(100, 16), Vector2(124, 30), Vector2(126, 58)], false), Color("#25202e"), 4.0, true)
			_ellipse(Vector2(74, 60), Vector2(6, 9), Color("#ff4f9a"))
			_ellipse(Vector2(126, 60), Vector2(6, 9), Color("#ff4f9a"))


func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, col.darkened(0.35), 0.8, true)


## La prenda de un hueco, o una vacía (shape "") si no lleva nada.
func _item(slot: String) -> Garment:
	var g := look.garment(slot)
	return g if g != null else Garment.new()


## Manos (van encima de la ropa: una apoyada en la cadera y la otra suelta).
func _hands() -> void:
	var sk := look.skin
	_shape(HAND_HIP, sk.darkened(0.02), true, 0.12)
	for i in 3:   # dedos sobre la cadera
		var x := 76.0 + i * 3.4
		draw_line(Vector2(x, 190), Vector2(x + 1.5, 196), Color(sk.darkened(0.3), 0.6), 0.8, true)
	_shape(HAND_DOWN, sk.darkened(0.06), true, 0.12)
	draw_polyline(_curve([Vector2(147, 233), Vector2(145, 240), Vector2(148, 245)], false), Color(sk.darkened(0.3), 0.6), 0.9, true)
	for i in 2:
		var x := 151.0 + i * 3.2
		draw_line(Vector2(x, 244), Vector2(x, 251), Color(sk.darkened(0.3), 0.5), 0.8, true)


## Pies descalzos (los usan el cuerpo y las sandalias).
func _bare_feet() -> void:
	_shape([Vector2(83, 404), Vector2(92, 404), Vector2(94, 416), Vector2(80, 418)], look.skin.darkened(0.05))
	_shape([Vector2(108, 404), Vector2(117, 404), Vector2(120, 418), Vector2(106, 416)], look.skin.darkened(0.08))



## Refleja puntos de izquierda a derecha (para dibujar solo un lado).
func _mirror(points: Array) -> Array:
	var out := []
	for p in points:
		out.append(Vector2(200.0 - p.x, p.y))
	return out



# ---------- Atajos al lienzo ----------

func draw_line(a: Vector2, b: Vector2, c: Color, width := -1.0, antialiased := false) -> void:
	canvas.draw_line(a, b, c, width, antialiased)


func draw_polyline(pts: PackedVector2Array, c: Color, width := -1.0, antialiased := false) -> void:
	canvas.draw_polyline(pts, c, width, antialiased)


func draw_arc(center: Vector2, radius: float, from: float, to: float, points: int, c: Color, width := -1.0, antialiased := false) -> void:
	canvas.draw_arc(center, radius, from, to, points, c, width, antialiased)


func draw_circle(center: Vector2, radius: float, c: Color) -> void:
	canvas.draw_circle(center, radius, c)


func draw_colored_polygon(pts: PackedVector2Array, c: Color) -> void:
	canvas.draw_colored_polygon(pts, c)


# ---------- Ayudas de dibujo ----------

## Forma con volumen (sombreado tipo ilustración): base en sombra, zona iluminada desde
## arriba a la izquierda, un brillo suave y contorno del mismo color pero más oscuro
## (no negro), que se ve más pintado y menos "caricatura de computadora".
func _shape(points: Array, c: Color, outline := true, shade := 0.2) -> void:
	var pts := _curve(points, true)
	var bb := _bounds(pts)
	var d := clampf(minf(bb.size.x, bb.size.y) * 0.16, 0.7, 5.5)
	if CARTOON:
		_cartoon_shape(pts, c, outline, shade, d)
		return
	canvas.draw_colored_polygon(pts, c.darkened(shade))
	for mid in _lit_area(pts, d * 0.45, LIGHT * d * 0.4):
		canvas.draw_colored_polygon(mid, c.darkened(shade * 0.45))
	for lit in _lit_area(pts, d, LIGHT * d * 0.9):
		var colors := PackedColorArray()
		for p in lit:
			var t := clampf((p.y - bb.position.y) / maxf(1.0, bb.size.y), 0.0, 1.0)
			colors.append(c.lightened(0.1 * (1.0 - t)))
		canvas.draw_polygon(lit, colors)
	if outline:
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, Color(c.darkened(0.6), 0.85), 0.9, true)


const LIGHT := Vector2(-0.55, -0.85)    ## de dónde viene la luz (arriba a la izquierda)
## Estilo cartoon: colores planos, una sola sombra de borde duro y contorno grueso
## del mismo color ciruela que los muebles y mascotas (tools/make_home.py).
const CARTOON := true
const INK := Color("#3a1a40")


func _cartoon_shape(pts: PackedVector2Array, c: Color, outline: bool, shade: float, d: float) -> void:
	canvas.draw_colored_polygon(pts, c.darkened(shade * 0.9))
	for lit in _lit_area(pts, d * 0.55, LIGHT * d * 0.9):
		canvas.draw_colored_polygon(lit, c)
	if outline:
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, INK, 1.5, true)


## La forma achicada `inset` y corrida hacia la luz, recortada para no salirse de la original.
func _lit_area(pts: PackedVector2Array, inset: float, shift: Vector2) -> Array:
	var out := []
	for small in Geometry2D.offset_polygon(pts, -inset, Geometry2D.JOIN_ROUND):
		var moved := PackedVector2Array()
		for p in small:
			moved.append(p + shift)
		for piece in Geometry2D.intersect_polygons(moved, pts):
			if piece.size() >= 3:
				out.append(piece)
	return out


func _bounds(pts: PackedVector2Array) -> Rect2:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r


## Curva Catmull-Rom que pasa por los puntos.
func _curve(points: Array, closed: bool, steps: int = 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := points.size()
	if n < 3:
		for p in points:
			out.append(p)
		return out
	var count := n if closed else n - 1
	for i in count:
		var p0: Vector2 = points[(i - 1 + n) % n] if closed else points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[(i + 1) % n]
		var p3: Vector2 = points[(i + 2) % n] if closed else points[mini(i + 2, n - 1)]
		for k in steps:
			var t := float(k) / steps
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	if not closed:
		out.append(points[n - 1])
	return out


func _ellipse(center: Vector2, radius: Vector2, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		var a := TAU * float(i) / 32.0
		pts.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(pts, c)


# ---------- Cara cartoon (la comparten chicas y chicos) ----------

## Ojos grandes y redondos con brillos, cejas simples, nariz chiquita, rubor redondo
## y boca sencilla: el mismo lenguaje que las mascotas. `girl` agrega pestañas y labios pintados.
func _cartoon_face(girl: bool, brow_c: Color) -> void:
	var sk := look.skin
	var e := look.eye_scale / 1.32
	for side in [-1.0, 1.0]:
		var cx: float = 100.0 + side * 10.5
		var c := Vector2(cx, 57.5)
		if girl:   # sombra de ojos: media luna arriba
			draw_colored_polygon(_curve([c + Vector2(-side * 7.5 * e, 0), c + Vector2(0, -8.6 * e), c + Vector2(side * 8 * e, -1.5), c + Vector2(0, -5.6 * e)], true, 5), Color(look.shadow, 0.75))
		var r := Vector2(6.0, 6.8) * e
		_ellipse(c, r + Vector2(0.9, 0.9), INK)
		_ellipse(c, r, Color("#fffaf6"))
		var ic := c + Vector2(side * 0.5, 0.6)
		_ellipse(ic, Vector2(4.2, 4.9) * e, look.eyes.darkened(0.15))
		_ellipse(ic + Vector2(0, 1.2), Vector2(3.2, 2.6) * e, look.eyes.lightened(0.25))
		_ellipse(ic, Vector2(2.4, 2.9) * e, Color("#1a0a14"))
		draw_circle(ic + Vector2(-1.6, -2.0) * e, 1.5 * e, Color.WHITE)
		draw_circle(ic + Vector2(1.5, 1.8) * e, 0.7 * e, Color.WHITE)
		# párpado de arriba grueso (y pestañas en las chicas)
		var lid := _curve([c + Vector2(-side * 6.4 * e, 0.5), c + Vector2(0, -7.2 * e), c + Vector2(side * 6.6 * e, -0.5 - look.eye_tilt * 0.5)], false, 6)
		draw_polyline(lid, INK, 2.2 if girl else 1.6, true)
		if girl:
			var tip := lid[lid.size() - 1]
			for k in 3:
				var base := tip + Vector2(-side * k * 1.6, -k * 1.4)
				draw_line(base, base + Vector2(side * (2.6 - k * 0.4), -1.8 - k * 0.5), INK, 1.4, true)
		# ceja: una curva gruesa
		draw_polyline(_curve([Vector2(cx - side * 5.5, 46.5), Vector2(cx + side * 2, 43.2 - look.eye_tilt * 0.3), Vector2(cx + side * 7.5, 45.4 - look.eye_tilt * 0.5)], false, 5), brow_c, 2.4 if girl else 3.0, true)
		# rubor redondo
		_ellipse(Vector2(100 + side * 17, 67.5), Vector2(4.6, 2.8), Color(look.blush, 0.45 if girl else 0.25))
	if look.freckles:
		for p in [Vector2(84, 65), Vector2(87, 66.5), Vector2(116, 65), Vector2(113, 66.5)]:
			draw_circle(p, 0.8, sk.darkened(0.35))
	if look.mole:
		draw_circle(Vector2(109.5, 71.5), 0.9, INK)
	# nariz: un ganchito
	_ellipse(Vector2(100, 66.6), Vector2(2.2, 1.6), Color(sk.darkened(0.2), 0.6))
	draw_polyline(_curve([Vector2(97.8, 68.2), Vector2(100, 69.3), Vector2(102.2, 68.2)], false, 4), sk.darkened(0.4), 1.1, true)
	draw_circle(Vector2(100.8, 65.8), 0.7, Color(1, 1, 1, 0.5))
	if girl:
		var upper := [Vector2(94, 74.4), Vector2(97.6, 72.4), Vector2(100, 73.4), Vector2(102.4, 72.4), Vector2(106, 74.4), Vector2(100, 75.2)]
		var lower := [Vector2(94.4, 74.6), Vector2(100, 75.2), Vector2(105.6, 74.6), Vector2(102.6, 78.4), Vector2(97.4, 78.4)]
		draw_colored_polygon(_curve(lower, true, 4), look.lips)
		draw_colored_polygon(_curve(upper, true, 4), look.lips.darkened(0.12))
		draw_polyline(_curve([Vector2(94.2, 74.6), Vector2(100, 75.4), Vector2(105.8, 74.6)], false), INK, 1.0, true)
		_ellipse(Vector2(101.6, 76.8), Vector2(1.8, 0.8), Color(1, 1, 1, 0.7))
	else:
		draw_polyline(_curve([Vector2(95, 75), Vector2(100, 77.4), Vector2(105, 75)], false, 5), INK, 1.4, true)
