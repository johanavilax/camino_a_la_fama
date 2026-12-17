class_name MaleFigure
extends FigurePainter
## Los chicos (citas y clientes): cuerpo más ancho, cara y peinados propios.
## Su ropa básica se dibuja aquí; los lentes y sombreros los dibuja Clothes.

var clothes := Clothes.new()


func begin(target: CanvasItem, l: Look, area: Vector2, portrait := false) -> void:
	super(target, l, area, portrait)
	clothes.begin(target, l, area, portrait)


func paint() -> void:
	var hair := _item("hair")
	var top := _item("top")
	var bottom := _item("bottom")
	var shoes := _item("shoes")
	var necklace := _item("necklace")
	var hs := (hair.shape if hair.shape != "" else "short")
	var hc := (hair.color if hair.shape != "" else Color("#3a2418"))
	if hs in ["long", "afro", "manbun"]:
		_head_space()
		match hs:
			"long":
				_shape([Vector2(100, 20), Vector2(126, 28), Vector2(134, 60), Vector2(136, 104), Vector2(118, 100), Vector2(100, 76), Vector2(82, 100), Vector2(64, 104), Vector2(66, 60), Vector2(74, 28)], hc.darkened(0.22))
			"afro":
				_ellipse(Vector2(100, 40), Vector2(40, 34), hc.darkened(0.2))
			"manbun":
				_ellipse(Vector2(100, 14), Vector2(13, 11), hc.darkened(0.1))
		_body_space()
	if hs == "wavy":
		_head_space()
		_shape([Vector2(100, 20), Vector2(124, 28), Vector2(131, 56), Vector2(130, 84), Vector2(118, 80), Vector2(100, 70), Vector2(82, 80), Vector2(70, 84), Vector2(69, 56), Vector2(76, 28)], hc.darkened(0.22))
		_body_space()
	var sk := look.skin
	# Brazos
	var arm_l := [Vector2(66, 104), Vector2(56, 114), Vector2(52, 142), Vector2(50, 172), Vector2(46, 202), Vector2(44, 228), Vector2(55, 231), Vector2(59, 204), Vector2(64, 174), Vector2(69, 145), Vector2(73, 122)]
	_shape(arm_l, sk.darkened(0.04))
	_shape(_mirror(arm_l), sk.darkened(0.08))
	_shape(_mirror(HAND_DOWN), sk.darkened(0.04), true, 0.12)
	_shape(HAND_DOWN, sk.darkened(0.08), true, 0.12)
	# Piernas
	_shape([Vector2(74, 214), Vector2(99, 222), Vector2(98, 262), Vector2(95, 302), Vector2(94, 350), Vector2(93, 408), Vector2(82, 408), Vector2(80, 352), Vector2(77, 302), Vector2(73, 262)], sk.darkened(0.03))
	_shape([Vector2(126, 214), Vector2(101, 222), Vector2(102, 262), Vector2(105, 302), Vector2(106, 350), Vector2(107, 408), Vector2(118, 408), Vector2(120, 352), Vector2(123, 302), Vector2(127, 262)], sk.darkened(0.07))
	# Torso ancho
	_shape([Vector2(100, 96), Vector2(120, 98), Vector2(136, 106), Vector2(138, 124), Vector2(132, 152), Vector2(126, 178), Vector2(127, 210), Vector2(123, 232), Vector2(100, 236), Vector2(77, 232), Vector2(73, 210), Vector2(74, 178), Vector2(68, 152), Vector2(62, 124), Vector2(64, 106), Vector2(80, 98)], sk)
	_shape([Vector2(92, 74), Vector2(108, 74), Vector2(110, 100), Vector2(100, 105), Vector2(90, 100)], sk.darkened(0.1), false)

	var bshape := (bottom.shape if bottom.shape != "" else "pants")
	var bc := (bottom.color if bottom.shape != "" else Color("#2f3550"))
	if bshape == "shorts":
		_shape([Vector2(75, 196), Vector2(125, 196), Vector2(128, 222), Vector2(130, 268), Vector2(103, 270), Vector2(100, 244), Vector2(97, 270), Vector2(70, 268), Vector2(72, 222)], bc)
	else:
		_shape([Vector2(75, 196), Vector2(125, 196), Vector2(128, 222), Vector2(129, 262), Vector2(126, 302), Vector2(123, 350), Vector2(122, 406), Vector2(104, 406), Vector2(103, 350), Vector2(102, 290), Vector2(100, 240), Vector2(98, 290), Vector2(97, 350), Vector2(96, 406), Vector2(78, 406), Vector2(77, 350), Vector2(74, 302), Vector2(71, 262), Vector2(72, 222)], bc)
	draw_polyline(_curve([Vector2(100, 206), Vector2(100, 236)], false), bc.darkened(0.3), 1.2, true)
	if bshape == "jeans":
		draw_polyline(_curve([Vector2(86, 214), Vector2(86, 300), Vector2(87, 400)], false), bc.lightened(0.18), 1.0, true)

	var shp := (shoes.shape if shoes.shape != "" else "sneakers")
	var shc := (shoes.color if shoes.shape != "" else Color("#f4f1ec"))
	if shp == "boots":
		_shape([Vector2(77, 372), Vector2(97, 372), Vector2(97, 408), Vector2(100, 420), Vector2(74, 420), Vector2(77, 408)], shc)
		_shape([Vector2(103, 372), Vector2(123, 372), Vector2(123, 408), Vector2(126, 420), Vector2(100, 420), Vector2(103, 408)], shc.darkened(0.06))
	else:
		_shape([Vector2(78, 402), Vector2(96, 402), Vector2(99, 414), Vector2(98, 421), Vector2(72, 421), Vector2(73, 412)], shc)
		_shape([Vector2(104, 402), Vector2(122, 402), Vector2(127, 412), Vector2(128, 421), Vector2(102, 421), Vector2(101, 414)], shc.darkened(0.05))
		if shp == "sneakers":
			draw_line(Vector2(72, 419), Vector2(99, 419), Color(0, 0, 0, 0.2), 2.0)
			draw_line(Vector2(101, 419), Vector2(128, 419), Color(0, 0, 0, 0.2), 2.0)

	var ts := (top.shape if top.shape != "" else "tshirt")
	var tc := (top.color if top.shape != "" else Color("#ffffff"))
	var torso := [Vector2(100, 104), Vector2(118, 100), Vector2(136, 106), Vector2(140, 124), Vector2(134, 152), Vector2(128, 178), Vector2(130, 208), Vector2(100, 212), Vector2(70, 208), Vector2(72, 178), Vector2(66, 152), Vector2(60, 124), Vector2(64, 106), Vector2(82, 100)]
	var long_l := [Vector2(64, 103), Vector2(52, 114), Vector2(48, 142), Vector2(46, 172), Vector2(42, 202), Vector2(40, 226), Vector2(55, 229), Vector2(58, 204), Vector2(64, 174), Vector2(70, 145), Vector2(75, 122)]
	var short_l := [Vector2(64, 102), Vector2(50, 114), Vector2(46, 144), Vector2(63, 148), Vector2(73, 124)]
	match ts:
		"tank":
			_shape([Vector2(84, 100), Vector2(90, 100), Vector2(100, 114), Vector2(110, 100), Vector2(116, 100), Vector2(128, 116), Vector2(132, 150), Vector2(128, 178), Vector2(130, 208), Vector2(100, 212), Vector2(70, 208), Vector2(72, 178), Vector2(68, 150), Vector2(72, 116)], tc)
		"shirt":
			_shape(long_l, tc.darkened(0.06))
			_shape(_mirror(long_l), tc.darkened(0.1))
			_shape(torso, tc)
			_shape([Vector2(88, 100), Vector2(100, 112), Vector2(94, 118), Vector2(86, 106)], tc.lightened(0.15))
			_shape([Vector2(112, 100), Vector2(100, 112), Vector2(106, 118), Vector2(114, 106)], tc.lightened(0.1))
			draw_polyline(_curve([Vector2(100, 112), Vector2(100, 160), Vector2(100, 208)], false), tc.darkened(0.25), 1.0, true)
			for y in [128.0, 148.0, 168.0, 188.0]:
				draw_circle(Vector2(100, y), 1.3, tc.darkened(0.35))
		"suit":
			_shape(long_l, tc.darkened(0.06))
			_shape(_mirror(long_l), tc.darkened(0.12))
			_shape([Vector2(100, 104), Vector2(118, 100), Vector2(136, 106), Vector2(140, 124), Vector2(134, 152), Vector2(128, 178), Vector2(132, 224), Vector2(100, 228), Vector2(68, 224), Vector2(72, 178), Vector2(66, 152), Vector2(60, 124), Vector2(64, 106), Vector2(82, 100)], tc)
			_shape([Vector2(88, 100), Vector2(100, 108), Vector2(112, 100), Vector2(106, 150), Vector2(100, 170), Vector2(94, 150)], Color("#fbf8f4"), false)
			var tie := (top.accent if top.has_accent() else Color("#c8466a"))
			_shape([Vector2(97, 108), Vector2(103, 108), Vector2(105, 150), Vector2(100, 158), Vector2(95, 150)], tie, false)
			draw_polyline(_curve([Vector2(88, 100), Vector2(84, 124), Vector2(98, 166)], false), tc.darkened(0.4), 1.8, true)
			draw_polyline(_curve([Vector2(112, 100), Vector2(116, 124), Vector2(102, 166)], false), tc.darkened(0.4), 1.8, true)
			draw_circle(Vector2(103, 190), 2.0, tc.lightened(0.3))
		"jacket":
			_shape(long_l, tc.darkened(0.06))
			_shape(_mirror(long_l), tc.darkened(0.12))
			_shape(torso, tc)
			_shape([Vector2(90, 100), Vector2(110, 100), Vector2(108, 208), Vector2(92, 208)], (top.accent if top.has_accent() else Color("#f2efe9")), false)
			draw_line(Vector2(91, 104), Vector2(92, 206), tc.darkened(0.35), 1.6)
			draw_line(Vector2(109, 104), Vector2(108, 206), tc.darkened(0.35), 1.6)
		_:
			_shape(short_l, tc.darkened(0.06))
			_shape(_mirror(short_l), tc.darkened(0.1))
			_shape(torso, tc)
			draw_polyline(_curve([Vector2(88, 101), Vector2(100, 110), Vector2(112, 101)], false), tc.darkened(0.25), 1.5, true)

	if necklace.shape != "":
		draw_polyline(_curve([Vector2(88, 102), Vector2(100, 114), Vector2(112, 102)], false), necklace.color, 1.4, true)

	_head_space()
	_ellipse(Vector2(76, 60), Vector2(3.4, 6.5), sk.darkened(0.1))
	_ellipse(Vector2(124, 60), Vector2(3.4, 6.5), sk.darkened(0.12))
	_shape(_face_outline("square", 1.02), sk, true, 0.05)
	_male_face()
	_male_hair(hs, hc)
	var glasses := _item("glasses")
	if glasses.shape != "":
		clothes.glasses(glasses.shape, glasses.color)
	var hat := _item("hat")
	if hat.shape != "":
		clothes.hat(hat.shape, hat.color)
	_signature()


func _male_face() -> void:
	var sk := look.skin
	var brow_c := look.hair_color().darkened(0.25)
	if CARTOON:
		_cartoon_face(false, brow_c)
		return
	# Pómulos y mandíbula marcados (sombras suaves)
	for side in [-1.0, 1.0]:
		draw_colored_polygon(_curve([Vector2(100 + side * 23, 62), Vector2(100 + side * 19, 76), Vector2(100 + side * 12, 84), Vector2(100 + side * 20, 70)], true, 4), Color(sk.darkened(0.3), 0.2))
	for side in [-1.0, 1.0]:
		var cx: float = 100.0 + side * 11.0
		# Párpado y sombra
		draw_colored_polygon(_curve([Vector2(cx - 7, 56), Vector2(cx, 51), Vector2(cx + 7, 55.5), Vector2(cx, 54)], true, 4), Color(sk.darkened(0.25), 0.4))
		var eye := [Vector2(cx - 6.6, 57.4), Vector2(cx, 53.2), Vector2(cx + 6.6, 57.0), Vector2(cx, 60.8)]
		draw_colored_polygon(_curve(eye, true, 6), Color("#fbf4f0"))
		var ic := Vector2(cx + side * 0.4, 57.0)
		draw_circle(ic, 3.9, look.eyes.darkened(0.45))
		draw_circle(ic, 3.3, look.eyes.darkened(0.05))
		draw_colored_polygon(_curve([ic + Vector2(-2.8, 0.5), ic + Vector2(0, 3.1), ic + Vector2(2.8, 0.5), ic + Vector2(0, 1.4)], true, 4), look.eyes.lightened(0.3))
		draw_circle(ic, 1.6, Color("#140905"))
		draw_circle(ic + Vector2(-1.2, -1.3), 1.0, Color.WHITE)
		# Línea de arriba gruesa y de abajo fina
		draw_polyline(_curve([Vector2(cx - 6.9, 57.2), Vector2(cx - 2, 53.4), Vector2(cx + 3, 53.4), Vector2(cx + 7.2, 56.6)], false), Color("#1c0e0a"), 1.6, true)
		draw_polyline(_curve([Vector2(cx - 5, 60), Vector2(cx, 61.2), Vector2(cx + 5, 60)], false), Color(0.2, 0.1, 0.08, 0.35), 0.8, true)
		draw_polyline(_curve([Vector2(cx - 6, 52.4), Vector2(cx, 50.4), Vector2(cx + 6.5, 52.6)], false), Color(sk.darkened(0.35), 0.5), 0.8, true)
		# Ceja gruesa y recta, rellena
		var brow := _curve([Vector2(cx - side * 7.2, 46.4), Vector2(cx + side * 2, 43.0), Vector2(cx + side * 9.4, 44.2)], false, 5)
		brow.append_array(_curve([Vector2(cx + side * 9.4, 45.4), Vector2(cx + side * 2, 45.6), Vector2(cx - side * 7, 48.8)], false, 5))
		draw_colored_polygon(brow, brow_c)
	# Nariz con sombra lateral, punta y fosas
	draw_colored_polygon(_curve([Vector2(97.4, 50), Vector2(98, 62), Vector2(96.2, 69), Vector2(95.8, 62)], true, 4), Color(sk.darkened(0.28), 0.4))
	draw_polyline(_curve([Vector2(95.4, 68.6), Vector2(97.8, 70.4), Vector2(100, 69.6), Vector2(102.2, 70.4), Vector2(104.6, 68.6)], false), sk.darkened(0.35), 1.0, true)
	_ellipse(Vector2(100.4, 67.4), Vector2(1.6, 1.2), Color(1, 1, 1, 0.25))
	# Boca: labio de arriba fino, de abajo con algo de color
	var lip := look.skin.darkened(0.2).lerp(Color("#b5606a"), 0.35)
	draw_colored_polygon(_curve([Vector2(93, 76.4), Vector2(97, 75.2), Vector2(100, 75.8), Vector2(103, 75.2), Vector2(107, 76.4), Vector2(100, 77.4)], true, 4), lip.darkened(0.1))
	draw_colored_polygon(_curve([Vector2(94, 77.0), Vector2(100, 77.4), Vector2(106, 77.0), Vector2(103, 80.0), Vector2(97, 80.0)], true, 4), lip)
	draw_polyline(_curve([Vector2(93, 76.6), Vector2(100, 77.6), Vector2(107, 76.6)], false), sk.darkened(0.45), 1.1, true)
	_ellipse(Vector2(100, 83.4), Vector2(4.4, 1.2), Color(sk.darkened(0.3), 0.25))


func _male_hair(shape: String, c: Color) -> void:
	var hl := c.lightened(0.35)
	match shape:
		"buzz":
			_shape([Vector2(100, 25), Vector2(117, 28), Vector2(125, 40), Vector2(125, 52), Vector2(119, 40), Vector2(100, 34), Vector2(81, 40), Vector2(75, 52), Vector2(75, 40), Vector2(83, 28)], Color(c, 0.85), false)
		"quiff":
			_shape([Vector2(100, 22), Vector2(118, 24), Vector2(128, 38), Vector2(128, 56), Vector2(122, 48), Vector2(118, 38), Vector2(100, 36), Vector2(82, 40), Vector2(78, 52), Vector2(72, 56), Vector2(72, 36), Vector2(82, 24)], c)
			_shape([Vector2(80, 30), Vector2(90, 10), Vector2(112, 6), Vector2(126, 18), Vector2(124, 32), Vector2(104, 28)], c)
			draw_polyline(_curve([Vector2(90, 16), Vector2(104, 10), Vector2(118, 14)], false), Color(hl, 0.7), 2.0, true)
		"curly":
			for p in [Vector2(80, 34), Vector2(92, 24), Vector2(106, 22), Vector2(119, 28), Vector2(126, 40), Vector2(74, 44)]:
				_ellipse(p, Vector2(11, 10), c)
			_ellipse(Vector2(100, 30), Vector2(22, 9), c)
		"wavy":
			_shape([Vector2(100, 20), Vector2(120, 24), Vector2(130, 40), Vector2(131, 66), Vector2(124, 70), Vector2(122, 46), Vector2(110, 36), Vector2(94, 42), Vector2(82, 40), Vector2(78, 56), Vector2(70, 66), Vector2(70, 40), Vector2(80, 24)], c)
			draw_polyline(_curve([Vector2(84, 28), Vector2(100, 24), Vector2(116, 28)], false), Color(hl, 0.6), 2.0, true)
		"afro":
			for p in [Vector2(78, 32), Vector2(90, 22), Vector2(104, 20), Vector2(118, 24), Vector2(127, 38), Vector2(73, 44)]:
				_ellipse(p, Vector2(12, 11), c)
		"long", "manbun":
			_shape([Vector2(100, 20), Vector2(120, 24), Vector2(128, 40), Vector2(129, 60), Vector2(123, 50), Vector2(116, 34), Vector2(100, 30), Vector2(84, 34), Vector2(77, 50), Vector2(71, 60), Vector2(72, 40), Vector2(80, 24)], c)
			draw_polyline(_curve([Vector2(84, 26), Vector2(100, 22), Vector2(116, 26)], false), Color(hl, 0.6), 2.0, true)
		_:
			_shape([Vector2(100, 22), Vector2(118, 24), Vector2(128, 38), Vector2(128, 56), Vector2(122, 48), Vector2(118, 38), Vector2(100, 33), Vector2(84, 38), Vector2(80, 44), Vector2(76, 54), Vector2(72, 54), Vector2(72, 36), Vector2(82, 24)], c)
			draw_polyline(_curve([Vector2(84, 28), Vector2(100, 24), Vector2(114, 27)], false), Color(hl, 0.6), 2.0, true)
