class_name FemaleFigure
extends FigurePainter
## La protagonista y las chicas: cuerpo, cara y cabello. La ropa la dibuja Clothes.

var clothes := Clothes.new()


func begin(target: CanvasItem, l: Look, area: Vector2, portrait := false) -> void:
	super(target, l, area, portrait)
	clothes.begin(target, l, area, portrait)


## Orden de las capas: pelo de atrás, cuerpo, ropa (abajo, zapatos, arriba o vestido, cinturón,
## collar, chaqueta, pulseras, bolso), cabeza, pelo de adelante y accesorios de la cabeza.
func paint() -> void:
	var hair := _item("hair")
	var dress := _item("dress")
	var shoes := _item("shoes")
	var wearing_dress := dress.shape != ""

	if hair.shape != "":
		_head_space()
		_hair_back(hair.shape, hair.color)
		_body_space()
	_body(shoes.shape in Clothes.HEELED)
	if not wearing_dress:
		_wear("bottom", clothes.bottom)
	if shoes.shape != "":
		clothes.shoes(shoes.shape, shoes.color)
	else:
		_bare_feet()
	if wearing_dress:
		clothes.dress(dress.shape, dress.color)
	else:
		_wear("top", clothes.top)
	_wear("belt", clothes.belt)
	_wear("necklace", clothes.necklace)
	_wear("outer", clothes.outer)
	_wear("wrist", clothes.wrist)
	_wear("bag", clothes.bag)
	_hands()
	_head_space()
	_head()
	_face()
	if hair.shape != "":
		_hair_front(hair.shape, hair.color)
		_hair_strands(hair.shape, hair.color)
	_wear("earrings", clothes.earrings)
	_wear("glasses", clothes.glasses)
	_wear("hat", clothes.hat)
	_signature()


## Dibuja la prenda de un hueco con la función de Clothes que le toca (si lleva algo).
func _wear(slot: String, painter: Callable) -> void:
	var g := _item(slot)
	if g.shape != "":
		painter.call(g.shape, g.color)


# ---------- Cuerpo ----------

## Pose con vida: la mano izquierda en la cadera y la derecha relajada.
## Los brazos y las manos están en FigurePainter (ARM_HIP, ARM_DOWN) porque la ropa los sigue.
func _body(heels: bool) -> void:
	var sk := look.skin
	_shape(ARM_HIP, sk.darkened(0.02), true, 0.14)
	_shape(ARM_DOWN, sk.darkened(0.06), true, 0.14)
	# Piernas con rodilla y pantorrilla
	var ank := 404.0 if heels else 408.0
	_shape([Vector2(72, 214), Vector2(99, 222), Vector2(98, 262), Vector2(95, 300), Vector2(96, 318), Vector2(94, 352), Vector2(91, ank), Vector2(84, ank), Vector2(80, 362), Vector2(75, 328), Vector2(76, 300), Vector2(71, 262)], sk.darkened(0.03), true, 0.14)
	_shape([Vector2(128, 214), Vector2(101, 222), Vector2(102, 262), Vector2(105, 300), Vector2(104, 318), Vector2(106, 352), Vector2(109, ank), Vector2(116, ank), Vector2(120, 362), Vector2(125, 328), Vector2(124, 300), Vector2(129, 262)], sk.darkened(0.07), true, 0.14)
	for x in [86.0, 114.0]:   # rodillas
		draw_polyline(_curve([Vector2(x - 4, 304), Vector2(x, 308), Vector2(x + 4, 304)], false), Color(sk.darkened(0.3), 0.5), 1.0, true)
	# Torso
	_shape([Vector2(100, 96), Vector2(118, 99), Vector2(131, 106), Vector2(133, 120), Vector2(129, 142), Vector2(118, 170), Vector2(126, 192), Vector2(131, 210), Vector2(124, 232), Vector2(100, 236), Vector2(76, 232), Vector2(69, 210), Vector2(74, 192), Vector2(82, 170), Vector2(71, 142), Vector2(67, 120), Vector2(69, 106), Vector2(82, 99)], sk, true, 0.12)
	# Cuello con sombra bajo el mentón
	_shape([Vector2(93, 76), Vector2(107, 76), Vector2(108, 100), Vector2(100, 104), Vector2(92, 100)], sk.darkened(0.06), false, 0.1)
	draw_colored_polygon(_curve([Vector2(92, 78), Vector2(108, 78), Vector2(107, 90), Vector2(100, 94), Vector2(93, 90)], true), Color(sk.darkened(0.35), 0.45))
	# Clavículas
	draw_polyline(_curve([Vector2(84, 108), Vector2(94, 110), Vector2(99, 108)], false), sk.darkened(0.18), 1.2, true)
	draw_polyline(_curve([Vector2(116, 108), Vector2(106, 110), Vector2(101, 108)], false), sk.darkened(0.18), 1.2, true)


func _head() -> void:
	var sk := look.skin
	_ellipse(Vector2(77, 60), Vector2(3.2, 6), sk.darkened(0.1))
	_ellipse(Vector2(123, 60), Vector2(3.2, 6), sk.darkened(0.12))
	_shape(_face_outline("oval"), sk, true, 0.05)




# ---------- Cara ----------

func _face() -> void:
	if CARTOON:
		_cartoon_face(true, look.brows)
		return
	var sk := look.skin
	# Contorno suave bajo los pómulos y rubor en capas (degradado)
	for side in [-1.0, 1.0]:
		draw_colored_polygon(_curve([Vector2(100 + side * 22, 62), Vector2(100 + side * 17, 72), Vector2(100 + side * 12, 76), Vector2(100 + side * 19, 66)], true, 4), Color(sk.darkened(0.3), 0.18))
		for k in 3:
			_ellipse(Vector2(100 + side * 15.5, 67), Vector2(7.5 - k * 2, 4 - k), Color(look.blush, 0.12))
	for side in [-1.0, 1.0]:
		var cx: float = 100.0 + side * 10.5
		var e := look.eye_scale
		# Sombra de ojos difuminada (dos capas)
		var shadow := [Vector2(cx - side * 7 * e, 56), Vector2(cx + side * 1.5, 48.5), Vector2(cx + side * 8.5 * e, 51.5), Vector2(cx + side * 6 * e, 55.5)]
		draw_colored_polygon(_curve(shadow, true, 5), Color(look.shadow, look.shadow.a * 0.6))
		var shadow2 := [Vector2(cx - side * 5 * e, 55.5), Vector2(cx + side * 1.5, 51), Vector2(cx + side * 7 * e, 53), Vector2(cx + side * 5 * e, 56)]
		draw_colored_polygon(_curve(shadow2, true, 5), look.shadow)
		# Pliegue del párpado
		draw_polyline(_curve([Vector2(cx - side * 6, 52.6), Vector2(cx + side * 1, 49.8), Vector2(cx + side * 7.5, 51.8)], false), Color(sk.darkened(0.35), 0.55), 0.8, true)
		# Ojo almendrado: blanco con sombra arriba (el párpado proyecta sombra)
		var eye := [Vector2(cx - 6.5 * e, 57.6), Vector2(cx, 52.6), Vector2(cx + 6.8 * e, 56.4), Vector2(cx, 61.6)]
		var eye_pts := _curve(eye, true, 6)
		draw_colored_polygon(eye_pts, Color("#f6ece9"))
		draw_colored_polygon(_curve([Vector2(cx - 6.2 * e, 57.2), Vector2(cx, 52.8), Vector2(cx + 6.5 * e, 56.2), Vector2(cx, 55.6)], true, 5), Color(0.55, 0.35, 0.4, 0.25))
		# Iris con degradado (aro oscuro, color, brillo abajo), pupila y reflejos
		var ic := Vector2(cx + side * 0.6, 57.3)
		draw_circle(ic, 4.4, look.eyes.darkened(0.45))
		draw_circle(ic, 3.8, look.eyes.darkened(0.1))
		draw_colored_polygon(_curve([ic + Vector2(-3.2, 0.6), ic + Vector2(0, 3.6), ic + Vector2(3.2, 0.6), ic + Vector2(0, 1.6)], true, 4), look.eyes.lightened(0.35))
		draw_circle(ic, 1.9, Color("#120806"))
		draw_circle(ic + Vector2(-1.5, -1.6), 1.15, Color.WHITE)
		draw_circle(ic + Vector2(1.4, 1.5), 0.55, Color(1, 1, 1, 0.8))
		# Delineado afinado (un polígono que se engrosa hacia la "cola de gato")
		var top := _curve([Vector2(cx - side * 7.4, 57), Vector2(cx - side * 3, 53.2), Vector2(cx + side * 2.5, 52.4), Vector2(cx + side * 8.2, 55.4), Vector2(cx + side * 11.5, 52.6 - look.eye_tilt)], false, 6)
		var n := top.size()
		for i in n - 1:   # se engrosa hacia afuera
			var t := float(i) / (n - 2)
			draw_line(top[i], top[i + 1], Color("#1a0a0c"), 0.8 + 1.6 * t, true)
		# Pestañas curvas, más largas hacia afuera
		for i in 5:
			var t := 0.42 + i * 0.13
			var base := top[int(t * (n - 1))]
			var tip := base + Vector2(side * (1.6 + i * 0.5), -2.4 - i * 0.35)
			draw_polyline(_curve([base, base.lerp(tip, 0.5) + Vector2(0, -0.6), tip], false, 3), Color("#1a0a0c"), 0.9, true)
		# Línea de abajo suave
		draw_polyline(_curve([Vector2(cx - side * 5, 61.3), Vector2(cx + side * 1, 62.2), Vector2(cx + side * 7, 59.4)], false), Color(0.3, 0.12, 0.15, 0.5), 0.8, true)
		# Ceja afinada y arqueada (rellena, gruesa adentro y fina afuera)
		var brow_top := [Vector2(cx - side * 6.8, 45.0), Vector2(cx + side * 3.5, 40.8), Vector2(cx + side * 10.8, 44.2 - look.eye_tilt * 0.5)]
		var brow_bot := [Vector2(cx + side * 10.8, 44.4 - look.eye_tilt * 0.5), Vector2(cx + side * 3.5, 42.6), Vector2(cx - side * 6.4, 47.0)]
		var brow := _curve(brow_top, false, 5)
		brow.append_array(_curve(brow_bot, false, 5))
		draw_colored_polygon(brow, look.brows)
	# Pecas y lunar
	if look.freckles:
		for p in [Vector2(83, 64), Vector2(86, 66.5), Vector2(81, 67), Vector2(88, 63.5), Vector2(117, 64), Vector2(114, 66.5), Vector2(119, 67), Vector2(112, 63.5)]:
			draw_circle(p, 0.7, sk.darkened(0.35))
	if look.mole:
		draw_circle(Vector2(109.5, 71.5), 0.9, Color("#3a2016"))
	# Nariz: sombra de un lado del tabique, punta con luz y fosas suaves
	draw_colored_polygon(_curve([Vector2(97.6, 52), Vector2(98.4, 62), Vector2(97.2, 67.8), Vector2(96.6, 63)], true, 4), Color(sk.darkened(0.25), 0.35))
	_ellipse(Vector2(100.6, 66.2), Vector2(1.6, 1.2), Color(1, 1, 1, 0.3))
	draw_polyline(_curve([Vector2(96.4, 68.2), Vector2(98.2, 69.4), Vector2(100, 68.8)], false), sk.darkened(0.32), 0.9, true)
	draw_polyline(_curve([Vector2(103.6, 68.2), Vector2(101.8, 69.4), Vector2(100, 68.8)], false), Color(sk.darkened(0.32), 0.6), 0.9, true)
	# Labios llenos con brillo y sombra debajo
	_ellipse(Vector2(100, 82.4), Vector2(5.2, 1.4), Color(sk.darkened(0.3), 0.25))
	var upper := [Vector2(91.5, 74.2), Vector2(96.6, 71.0), Vector2(100, 72.6), Vector2(103.4, 71.0), Vector2(108.5, 74.2), Vector2(100, 75.2)]
	var lower := [Vector2(92.2, 74.6), Vector2(100, 75.2), Vector2(107.8, 74.6), Vector2(104, 79.8), Vector2(100, 80.6), Vector2(96, 79.8)]
	draw_colored_polygon(_curve(upper, true, 4), look.lips.darkened(0.15))
	draw_colored_polygon(_curve(lower, true, 4), look.lips)
	draw_colored_polygon(_curve([Vector2(94, 75.6), Vector2(100, 76.2), Vector2(106, 75.6), Vector2(103, 77.4), Vector2(97, 77.4)], true, 3), look.lips.lightened(0.12))
	draw_polyline(_curve([Vector2(92.5, 74.6), Vector2(100, 75.4), Vector2(107.5, 74.6)], false), look.lips.darkened(0.5), 0.9, true)
	_ellipse(Vector2(102, 77.8), Vector2(2.6, 1.0), Color(1, 1, 1, 0.55))
	_ellipse(Vector2(97.4, 72.6), Vector2(1.3, 0.55), Color(1, 1, 1, 0.4))



# ---------- Cabello ----------

func _hair_back(shape: String, c: Color) -> void:
	var d := c.darkened(0.22)
	match shape:
		"long":
			_shape([Vector2(100, 24), Vector2(124, 32), Vector2(132, 60), Vector2(134, 110), Vector2(140, 160), Vector2(134, 196), Vector2(116, 186), Vector2(100, 120), Vector2(84, 186), Vector2(66, 196), Vector2(60, 160), Vector2(66, 110), Vector2(68, 60), Vector2(76, 32)], d)
		"bob":
			_shape([Vector2(100, 22), Vector2(126, 32), Vector2(134, 64), Vector2(132, 96), Vector2(116, 100), Vector2(100, 84), Vector2(84, 100), Vector2(68, 96), Vector2(66, 64), Vector2(74, 32)], d)
		"ponytail":
			_shape([Vector2(118, 30), Vector2(140, 36), Vector2(150, 70), Vector2(146, 130), Vector2(138, 172), Vector2(130, 140), Vector2(132, 84), Vector2(122, 50)], d)
		"bun":
			_ellipse(Vector2(100, 22), Vector2(19, 15), d)
		"curly":
			for p in [Vector2(70, 60), Vector2(130, 60), Vector2(64, 92), Vector2(136, 92), Vector2(66, 124), Vector2(134, 124), Vector2(74, 150), Vector2(126, 150), Vector2(88, 160), Vector2(112, 160)]:
				_ellipse(p, Vector2(19, 19), d)
		"afro":   # silueta redonda enorme
			_ellipse(Vector2(100, 50), Vector2(50, 46), d)
			for i in 14:
				var a := TAU * i / 14.0
				_ellipse(Vector2(100, 50) + Vector2(cos(a) * 46, sin(a) * 42), Vector2(12, 12), d)
		"twintails":   # dos colas largas que salen de los lados
			for side in [-1.0, 1.0]:
				var x: float = 100.0 + side * 30.0
				_shape([Vector2(x, 34), Vector2(x + side * 20, 46), Vector2(x + side * 26, 100), Vector2(x + side * 22, 160), Vector2(x + side * 10, 196), Vector2(x + side * 6, 150), Vector2(x + side * 10, 96), Vector2(x + side * 2, 52)], d)
		"beehive":   # moño alto y elegante (silueta vertical)
			_ellipse(Vector2(100, 12), Vector2(27, 26), d)
			_ellipse(Vector2(100, 30), Vector2(30, 14), d)
		"waves":   # melena larga con volumen hacia afuera
			_shape([Vector2(100, 22), Vector2(128, 30), Vector2(140, 64), Vector2(146, 110), Vector2(158, 150), Vector2(150, 186), Vector2(132, 176), Vector2(100, 120), Vector2(68, 176), Vector2(50, 186), Vector2(42, 150), Vector2(54, 110), Vector2(60, 64), Vector2(72, 30)], d)


func _hair_front(shape: String, c: Color) -> void:
	var hl := c.lightened(0.35)
	# Casquete con raya de lado
	_shape([Vector2(100, 22), Vector2(116, 25), Vector2(127, 36), Vector2(129, 56), Vector2(124, 52), Vector2(116, 38), Vector2(104, 34), Vector2(92, 40), Vector2(82, 52), Vector2(77, 64), Vector2(71, 54), Vector2(74, 36), Vector2(85, 26)], c)
	draw_polyline(_curve([Vector2(84, 30), Vector2(96, 25), Vector2(110, 26)], false), Color(hl, 0.7), 2.2, true)
	match shape:
		"long":
			_shape([Vector2(73, 46), Vector2(79, 60), Vector2(78, 100), Vector2(82, 140), Vector2(76, 176), Vector2(66, 150), Vector2(68, 100), Vector2(68, 60)], c)
			_shape([Vector2(127, 46), Vector2(132, 60), Vector2(133, 110), Vector2(136, 150), Vector2(128, 178), Vector2(121, 140), Vector2(124, 100), Vector2(122, 60)], c)
			draw_polyline(_curve([Vector2(72, 70), Vector2(71, 110), Vector2(74, 150)], false), Color(hl, 0.55), 1.6, true)
			draw_polyline(_curve([Vector2(129, 70), Vector2(130, 110), Vector2(128, 150)], false), Color(hl, 0.4), 1.6, true)
		"curly":
			for p in [Vector2(74, 70), Vector2(126, 70), Vector2(72, 100), Vector2(128, 100), Vector2(76, 130), Vector2(124, 130)]:
				_ellipse(p, Vector2(9, 11), c)
		"bob":
			_shape([Vector2(73, 46), Vector2(79, 60), Vector2(80, 92), Vector2(70, 96), Vector2(67, 70)], c)
			_shape([Vector2(127, 46), Vector2(133, 70), Vector2(132, 96), Vector2(120, 92), Vector2(122, 60)], c)
		"ponytail":
			_ellipse(Vector2(122, 34), Vector2(5, 4), Color("#ff6fa8"))
		"bun":
			_ellipse(Vector2(100, 22), Vector2(16, 13), c)
			draw_polyline(_curve([Vector2(88, 20), Vector2(100, 14), Vector2(112, 20)], false), Color(hl, 0.6), 1.6, true)
		"afro":
			for p in [Vector2(80, 28), Vector2(92, 20), Vector2(108, 20), Vector2(120, 28), Vector2(128, 42), Vector2(72, 42)]:
				_ellipse(p, Vector2(12, 11), c)
		"pixie":   # flequillo de lado, corto y atrevido
			_shape([Vector2(76, 52), Vector2(80, 32), Vector2(98, 22), Vector2(120, 26), Vector2(130, 40), Vector2(116, 36), Vector2(100, 40), Vector2(88, 48)], c)
			draw_polyline(_curve([Vector2(86, 32), Vector2(100, 26), Vector2(116, 30)], false), Color(hl, 0.7), 2.0, true)
		"twintails":
			_ellipse(Vector2(72, 40), Vector2(5, 5), Color("#ff6fa8"))
			_ellipse(Vector2(128, 40), Vector2(5, 5), Color("#ff6fa8"))
		"beehive":
			_shape([Vector2(74, 34), Vector2(86, 20), Vector2(100, 16), Vector2(114, 20), Vector2(126, 34), Vector2(100, 28)], c)
			draw_polyline(_curve([Vector2(84, 8), Vector2(100, 0), Vector2(114, 8)], false), Color(hl, 0.6), 2.0, true)
			draw_polyline(_curve([Vector2(76, 32), Vector2(100, 26), Vector2(124, 32)], false), Color("#ffc94d"), 1.6, true)
		"waves":
			for side in [-1.0, 1.0]:
				var x: float = 100.0 + side * 27.0
				_shape([Vector2(x, 46), Vector2(x + side * 6, 70), Vector2(x - side * 2, 100), Vector2(x + side * 8, 130), Vector2(x + side * 2, 170), Vector2(x - side * 8, 140), Vector2(x - side * 2, 104), Vector2(x - side * 6, 70)], c)
				draw_polyline(_curve([Vector2(x + side * 2, 74), Vector2(x - side * 1, 104), Vector2(x + side * 4, 134)], false), Color(hl, 0.5), 1.6, true)


## Mechones: líneas finas claras y oscuras que siguen la caída del pelo, y un brillo en la coronilla.
func _hair_strands(shape: String, c: Color) -> void:
	var hl := Color(c.lightened(0.45), 0.5)
	var dk := Color(c.darkened(0.35), 0.55)
	# Brillo en forma de arco sobre la coronilla (todos los peinados menos el afro)
	if shape != "afro":
		draw_polyline(_curve([Vector2(84, 33), Vector2(92, 27), Vector2(104, 26), Vector2(114, 30)], false), Color(c.lightened(0.55), 0.55), 2.6, true)
		draw_polyline(_curve([Vector2(88, 38), Vector2(96, 33), Vector2(108, 33)], false), Color(c.lightened(0.4), 0.35), 1.4, true)
	var lines := []
	match shape:
		"long":
			lines = [[Vector2(70, 60), Vector2(68, 110), Vector2(72, 160)], [Vector2(75, 66), Vector2(74, 118), Vector2(76, 168)],
					[Vector2(130, 60), Vector2(131, 110), Vector2(129, 160)], [Vector2(125, 66), Vector2(127, 116), Vector2(125, 170)]]
		"waves":
			for side in [-1.0, 1.0]:
				var x: float = 100.0 + side * 27.0
				lines.append([Vector2(x, 54), Vector2(x + side * 5, 80), Vector2(x - side * 1, 106), Vector2(x + side * 6, 136), Vector2(x + side * 1, 162)])
		"bob":
			lines = [[Vector2(72, 56), Vector2(71, 76), Vector2(74, 92)], [Vector2(128, 56), Vector2(129, 76), Vector2(126, 92)]]
		"ponytail", "bun", "beehive", "pixie", "twintails":
			lines = [[Vector2(80, 44), Vector2(88, 32), Vector2(100, 28)], [Vector2(120, 44), Vector2(113, 32), Vector2(102, 28)]]
	for i in lines.size():
		draw_polyline(_curve(lines[i], false), hl if i % 2 == 0 else dk, 1.1, true)
	if shape in ["curly", "afro"]:   # rulos: arquitos de luz
		for p in [Vector2(80, 30), Vector2(96, 22), Vector2(112, 24), Vector2(124, 36), Vector2(74, 44)]:
			draw_arc(p, 4.0, PI * 1.15, PI * 1.75, 5, Color(c.lightened(0.35), 0.3), 0.9, true)
