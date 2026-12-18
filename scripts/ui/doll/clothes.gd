class_name Clothes
extends FigurePainter
## Dibuja la ropa sobre el cuerpo. Hay una función por hueco (igual que en config.json "slots"):
##   top, bottom, dress, outer, shoes, earrings, necklace, glasses, hat, bag, wrist, belt.
## Cada una recibe la forma del Garment ("tshirt", "wide", "slip", "hoops"...) y su color.
## Para una forma nueva, agrega un caso al "match" de su hueco.
## Coordenadas: el cuerpo mide 200 x 440. Cuello ~(100, 98), cintura ~y 172,
## muñecas ~(49, 224) y (151, 224), manos ~(48, 238) y (152, 238). La cabeza va en su propio espacio.

## Manga larga del brazo en la cadera (izq.) y del brazo suelto (der.).
const LONG_L := [Vector2(73, 102), Vector2(61, 109), Vector2(54, 126), Vector2(48, 146), Vector2(42, 163), Vector2(46, 173), Vector2(57, 183), Vector2(68, 192), Vector2(76, 185), Vector2(65, 174), Vector2(57, 164), Vector2(60, 148), Vector2(67, 131), Vector2(78, 121)]
const LONG_R := [Vector2(128, 103), Vector2(139, 112), Vector2(145, 142), Vector2(149, 172), Vector2(155, 202), Vector2(158, 226), Vector2(145, 229), Vector2(142, 204), Vector2(135, 174), Vector2(129, 145), Vector2(122, 122)]
const SHORT_L := [Vector2(72, 102), Vector2(60, 112), Vector2(55, 140), Vector2(68, 144), Vector2(76, 124)]


## Manga larga a los dos lados (la derecha un poco en sombra).
func _long_sleeves(c: Color, dark := 0.1) -> void:
	_shape(LONG_L, c.darkened(0.06))
	_shape(LONG_R, c.darkened(dark))


func _short_sleeves(c: Color) -> void:
	_shape(SHORT_L, c.darkened(0.06))
	_shape(_mirror(SHORT_L), c.darkened(0.1))


## Una forma del lado izquierdo y su espejo del derecho.
func _pair(left: Array, c: Color, dark := 0.06) -> void:
	_shape(left, c)
	_shape(_mirror(left), c.darkened(dark))


# ---------- Parte de arriba ----------

func top(shape: String, c: Color) -> void:
	match shape:
		"tshirt":
			_short_sleeves(c)
			_shape([Vector2(100, 104), Vector2(112, 101), Vector2(128, 103), Vector2(132, 120), Vector2(128, 144), Vector2(123, 172), Vector2(128, 200), Vector2(100, 204), Vector2(72, 200), Vector2(77, 172), Vector2(72, 144), Vector2(68, 120), Vector2(72, 103), Vector2(88, 101)], c)
			draw_polyline(_curve([Vector2(88, 101), Vector2(100, 110), Vector2(112, 101)], false), c.darkened(0.25), 1.5, true)
		"tank":
			_shape([Vector2(84, 100), Vector2(90, 100), Vector2(100, 116), Vector2(110, 100), Vector2(116, 100), Vector2(126, 116), Vector2(129, 140), Vector2(123, 172), Vector2(128, 200), Vector2(100, 204), Vector2(72, 200), Vector2(77, 172), Vector2(71, 140), Vector2(74, 116)], c)
		"crop":
			_short_sleeves(c)
			_shape([Vector2(100, 106), Vector2(114, 102), Vector2(128, 103), Vector2(132, 122), Vector2(128, 152), Vector2(100, 158), Vector2(72, 152), Vector2(68, 122), Vector2(72, 103), Vector2(86, 102)], c)
		"blouse":
			_long_sleeves(c)
			_shape([Vector2(100, 122), Vector2(110, 102), Vector2(128, 103), Vector2(133, 122), Vector2(129, 146), Vector2(122, 172), Vector2(129, 204), Vector2(100, 208), Vector2(71, 204), Vector2(78, 172), Vector2(71, 146), Vector2(67, 122), Vector2(72, 103), Vector2(90, 102)], c)
			draw_polyline(_curve([Vector2(100, 128), Vector2(100, 150), Vector2(100, 170)], false), c.darkened(0.2), 1.0, true)
			for y in [140.0, 156.0, 172.0]:
				draw_circle(Vector2(100, y), 1.3, c.darkened(0.3))
		"offshoulder":
			_pair([Vector2(70, 114), Vector2(58, 118), Vector2(54, 132), Vector2(60, 140), Vector2(72, 136)], c.darkened(0.04))
			_shape([Vector2(68, 116), Vector2(84, 120), Vector2(100, 122), Vector2(116, 120), Vector2(132, 116), Vector2(131, 140), Vector2(123, 172), Vector2(128, 200), Vector2(100, 204), Vector2(72, 200), Vector2(77, 172), Vector2(69, 140)], c)
			draw_polyline(_curve([Vector2(58, 118), Vector2(80, 124), Vector2(100, 126), Vector2(120, 124), Vector2(142, 118)], false), c.lightened(0.25), 2.4, true)
		"corset":
			_shape([Vector2(74, 118), Vector2(86, 111), Vector2(100, 120), Vector2(114, 111), Vector2(126, 118), Vector2(128, 140), Vector2(119, 168), Vector2(123, 186), Vector2(100, 190), Vector2(77, 186), Vector2(81, 168), Vector2(72, 140)], c)
			for x in [86.0, 114.0]:
				draw_polyline(_curve([Vector2(x, 118), Vector2(x + (100 - x) * 0.25, 150), Vector2(x, 186)], false), c.darkened(0.3), 1.0, true)
			for i in 5:
				var y := 130.0 + i * 11.0
				draw_line(Vector2(96, y), Vector2(104, y + 7), c.lightened(0.45), 1.0)
				draw_line(Vector2(104, y), Vector2(96, y + 7), c.lightened(0.45), 1.0)
		"sweater":
			_long_sleeves(c)
			_shape([Vector2(100, 108), Vector2(114, 101), Vector2(130, 104), Vector2(135, 124), Vector2(131, 150), Vector2(126, 176), Vector2(132, 210), Vector2(100, 214), Vector2(68, 210), Vector2(74, 176), Vector2(69, 150), Vector2(65, 124), Vector2(70, 104), Vector2(86, 101)], c)
			draw_polyline(_curve([Vector2(86, 101), Vector2(100, 108), Vector2(114, 101)], false), c.darkened(0.25), 3.0, true)
			for x in range(72, 130, 6):
				draw_line(Vector2(x, 204), Vector2(x, 212), c.darkened(0.18), 1.0)
		"halter":
			_shape([Vector2(95, 96), Vector2(105, 96), Vector2(118, 116), Vector2(129, 140), Vector2(123, 172), Vector2(128, 198), Vector2(100, 202), Vector2(72, 198), Vector2(77, 172), Vector2(71, 140), Vector2(82, 116)], c)
			draw_polyline(_curve([Vector2(92, 98), Vector2(100, 92), Vector2(108, 98)], false), c.darkened(0.2), 2.0, true)
			draw_polyline(_curve([Vector2(100, 120), Vector2(100, 150), Vector2(100, 176)], false), c.lightened(0.25), 1.0, true)


# ---------- Parte de abajo ----------

func bottom(shape: String, c: Color) -> void:
	match shape:
		"jeans":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(129, 200), Vector2(131, 222), Vector2(131, 262), Vector2(126, 302), Vector2(122, 350), Vector2(121, 404), Vector2(105, 404), Vector2(104, 350), Vector2(102, 290), Vector2(100, 238), Vector2(98, 290), Vector2(96, 350), Vector2(95, 404), Vector2(79, 404), Vector2(78, 350), Vector2(74, 302), Vector2(69, 262), Vector2(68, 222), Vector2(71, 200)], c)
			draw_polyline(_curve([Vector2(78, 178), Vector2(100, 181), Vector2(122, 178)], false), c.darkened(0.3), 1.4, true)
			draw_polyline(_curve([Vector2(86, 182), Vector2(87, 230), Vector2(87, 300)], false), c.lightened(0.15), 1.0, true)
		"leggings":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(128, 200), Vector2(130, 222), Vector2(130, 262), Vector2(125, 302), Vector2(121, 350), Vector2(118, 402), Vector2(107, 402), Vector2(106, 350), Vector2(103, 290), Vector2(100, 238), Vector2(97, 290), Vector2(94, 350), Vector2(93, 402), Vector2(82, 402), Vector2(79, 350), Vector2(75, 302), Vector2(70, 262), Vector2(70, 222), Vector2(72, 200)], c)
			draw_polyline(_curve([Vector2(125, 200), Vector2(121, 300), Vector2(118, 398)], false), Color("#ff5c8a"), 1.6, true)
		"skirt":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(128, 200), Vector2(140, 250), Vector2(148, 292), Vector2(100, 298), Vector2(52, 292), Vector2(60, 250), Vector2(72, 200)], c)
			for x in [88.0, 112.0]:
				draw_polyline(_curve([Vector2(x, 186), Vector2(x + (x - 100) * 0.6, 240), Vector2(x + (x - 100) * 1.1, 292)], false), c.darkened(0.15), 1.2, true)
		"mini":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(129, 200), Vector2(136, 240), Vector2(100, 246), Vector2(64, 240), Vector2(71, 200)], c)
			for i in 14:
				draw_circle(Vector2(74 + (i % 7) * 9 + (i / 7) * 4, 190 + (i / 7) * 26 + (i % 2) * 6), 1.4, Color(1, 1, 1, 0.75))
		"shorts":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(129, 200), Vector2(132, 226), Vector2(132, 256), Vector2(104, 258), Vector2(100, 236), Vector2(96, 258), Vector2(68, 256), Vector2(68, 226), Vector2(71, 200)], c)
			draw_polyline(_curve([Vector2(70, 250), Vector2(84, 253), Vector2(96, 252)], false), c.lightened(0.3), 1.6, true)
			draw_polyline(_curve([Vector2(104, 252), Vector2(116, 253), Vector2(130, 250)], false), c.lightened(0.3), 1.6, true)
		"wide":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(130, 200), Vector2(134, 240), Vector2(142, 330), Vector2(150, 410), Vector2(128, 412), Vector2(104, 412), Vector2(103, 330), Vector2(102, 270), Vector2(100, 240), Vector2(98, 270), Vector2(97, 330), Vector2(96, 412), Vector2(72, 412), Vector2(50, 410), Vector2(58, 330), Vector2(66, 240), Vector2(70, 200)], c)
			draw_polyline(_curve([Vector2(78, 178), Vector2(100, 181), Vector2(122, 178)], false), c.darkened(0.3), 1.4, true)
			for x in [80.0, 120.0]:
				draw_polyline(_curve([Vector2(x, 200), Vector2(x + (x - 100) * 0.2, 300), Vector2(x + (x - 100) * 0.5, 408)], false), c.darkened(0.15), 1.2, true)
		"pencil":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(129, 200), Vector2(131, 222), Vector2(129, 262), Vector2(125, 302), Vector2(75, 302), Vector2(71, 262), Vector2(69, 222), Vector2(71, 200)], c)
			draw_polyline(_curve([Vector2(78, 178), Vector2(100, 181), Vector2(122, 178)], false), c.darkened(0.3), 1.6, true)
			draw_line(Vector2(112, 280), Vector2(112, 302), c.darkened(0.35), 1.4)
		"pleated":
			_shape([Vector2(78, 172), Vector2(122, 172), Vector2(129, 200), Vector2(138, 242), Vector2(100, 248), Vector2(62, 242), Vector2(71, 200)], c)
			for i in 9:
				var x := 74.0 + i * 6.5
				draw_line(Vector2(x + (x - 100) * -0.1, 184), Vector2(x + (x - 100) * 0.25, 244), c.darkened(0.2), 1.0)
			draw_line(Vector2(66, 236), Vector2(134, 236), c.lightened(0.4), 1.6)
		"cargo":
			_shape([Vector2(77, 172), Vector2(123, 172), Vector2(131, 200), Vector2(134, 222), Vector2(135, 262), Vector2(130, 302), Vector2(126, 350), Vector2(125, 404), Vector2(104, 404), Vector2(103, 350), Vector2(102, 290), Vector2(100, 238), Vector2(98, 290), Vector2(97, 350), Vector2(96, 404), Vector2(75, 404), Vector2(74, 350), Vector2(70, 302), Vector2(65, 262), Vector2(66, 222), Vector2(69, 200)], c)
			draw_polyline(_curve([Vector2(77, 178), Vector2(100, 181), Vector2(123, 178)], false), c.darkened(0.3), 1.4, true)
			for x in [70.0, 113.0]:
				_shape([Vector2(x, 262), Vector2(x + 17, 262), Vector2(x + 17, 288), Vector2(x, 288)], c.darkened(0.08))
				draw_line(Vector2(x, 268), Vector2(x + 17, 268), c.darkened(0.3), 1.0)
			for x in [80.0, 120.0]:
				draw_line(Vector2(x - 3, 398), Vector2(x + 3, 398), c.darkened(0.35), 2.0)


# ---------- Vestidos (tapan arriba y abajo) ----------

func dress(shape: String, c: Color) -> void:
	match shape:
		"dress":
			_shape([Vector2(86, 102), Vector2(100, 116), Vector2(114, 102), Vector2(126, 108), Vector2(129, 132), Vector2(122, 170), Vector2(130, 200), Vector2(142, 250), Vector2(150, 302), Vector2(126, 310), Vector2(100, 306), Vector2(74, 310), Vector2(50, 302), Vector2(58, 250), Vector2(70, 200), Vector2(78, 170), Vector2(71, 132), Vector2(74, 108)], c)
			draw_polyline(_curve([Vector2(78, 172), Vector2(100, 176), Vector2(122, 172)], false), c.darkened(0.3), 2.0, true)
			for x in [88.0, 112.0]:
				draw_polyline(_curve([Vector2(x, 182), Vector2(x + (x - 100) * 0.4, 240), Vector2(x + (x - 100) * 0.8, 300)], false), c.darkened(0.15), 1.2, true)
		"gown":
			_shape([Vector2(84, 104), Vector2(100, 120), Vector2(116, 104), Vector2(127, 110), Vector2(129, 134), Vector2(122, 172), Vector2(128, 210), Vector2(140, 280), Vector2(158, 360), Vector2(172, 420), Vector2(136, 428), Vector2(100, 424), Vector2(64, 428), Vector2(28, 420), Vector2(42, 360), Vector2(60, 280), Vector2(72, 210), Vector2(78, 172), Vector2(71, 134), Vector2(73, 110)], c)
			draw_polyline(_curve([Vector2(78, 172), Vector2(100, 177), Vector2(122, 172)], false), c.lightened(0.4), 2.4, true)
			for x in [86.0, 100.0, 114.0]:
				draw_polyline(_curve([Vector2(x, 184), Vector2(x + (x - 100) * 0.8, 300), Vector2(x + (x - 100) * 1.8, 420)], false), c.darkened(0.2), 1.2, true)
			for p in [Vector2(90, 140), Vector2(108, 150), Vector2(96, 160), Vector2(112, 132)]:
				draw_circle(p, 1.0, Color(1, 1, 1, 0.8))
		"slip":
			draw_line(Vector2(83, 113), Vector2(85, 100), c.darkened(0.2), 1.2)
			draw_line(Vector2(117, 113), Vector2(115, 100), c.darkened(0.2), 1.2)
			_shape([Vector2(80, 112), Vector2(100, 122), Vector2(120, 112), Vector2(128, 136), Vector2(121, 170), Vector2(128, 200), Vector2(136, 240), Vector2(138, 282), Vector2(100, 286), Vector2(62, 282), Vector2(64, 240), Vector2(72, 200), Vector2(79, 170), Vector2(72, 136)], c)
			draw_polyline(_curve([Vector2(82, 130), Vector2(80, 190), Vector2(74, 276)], false), c.lightened(0.35), 2.2, true)
			draw_polyline(_curve([Vector2(110, 180), Vector2(116, 230), Vector2(118, 280)], false), c.darkened(0.15), 1.2, true)
		"bodycon":
			_shape([Vector2(76, 110), Vector2(124, 110), Vector2(129, 136), Vector2(119, 170), Vector2(129, 204), Vector2(132, 226), Vector2(130, 246), Vector2(100, 250), Vector2(70, 246), Vector2(68, 226), Vector2(71, 204), Vector2(81, 170), Vector2(71, 136)], c)
			for i in 6:
				var y := 128.0 + i * 20.0
				draw_polyline(_curve([Vector2(74, y), Vector2(100, y + 6), Vector2(126, y)], false), c.darkened(0.18), 1.0, true)
		"mermaid":
			_shape([Vector2(80, 108), Vector2(100, 118), Vector2(120, 108), Vector2(128, 134), Vector2(120, 170), Vector2(130, 206), Vector2(130, 260), Vector2(122, 320), Vector2(124, 350), Vector2(150, 420), Vector2(100, 426), Vector2(50, 420), Vector2(76, 350), Vector2(78, 320), Vector2(70, 260), Vector2(70, 206), Vector2(80, 170), Vector2(72, 134)], c)
			draw_polyline(_curve([Vector2(76, 340), Vector2(100, 346), Vector2(124, 340)], false), c.lightened(0.3), 2.0, true)
			for x in [90.0, 110.0]:
				draw_polyline(_curve([Vector2(x, 350), Vector2(x + (x - 100) * 1.4, 390), Vector2(x + (x - 100) * 2.6, 420)], false), c.darkened(0.2), 1.2, true)
			for p in [Vector2(92, 150), Vector2(106, 190), Vector2(96, 240), Vector2(110, 280), Vector2(90, 300)]:
				draw_circle(p, 1.0, Color(1, 1, 1, 0.7))


# ---------- Chaquetas y abrigos (abiertas: se ve lo de abajo) ----------

func outer(shape: String, c: Color) -> void:
	match shape:
		"jacket":   # blazer
			_long_sleeves(c, 0.12)
			_pair([Vector2(71, 103), Vector2(90, 102), Vector2(88, 124), Vector2(96, 160), Vector2(96, 226), Vector2(68, 224), Vector2(75, 176), Vector2(69, 150), Vector2(65, 122)], c, 0.08)
			draw_polyline(_curve([Vector2(90, 102), Vector2(84, 126), Vector2(96, 160)], false), c.darkened(0.35), 1.6, true)
			draw_polyline(_curve([Vector2(110, 102), Vector2(116, 126), Vector2(104, 160)], false), c.darkened(0.35), 1.6, true)
			draw_circle(Vector2(93, 186), 2.0, Color("#e7b84a"))
		"leather":
			_long_sleeves(c, 0.12)
			_pair([Vector2(71, 103), Vector2(90, 102), Vector2(84, 118), Vector2(94, 140), Vector2(97, 196), Vector2(70, 196), Vector2(74, 170), Vector2(69, 148), Vector2(65, 122)], c, 0.08)
			draw_polyline(_curve([Vector2(90, 102), Vector2(80, 120), Vector2(94, 140)], false), c.lightened(0.3), 1.4, true)
			draw_line(Vector2(96, 150), Vector2(96, 194), Color("#c9c6d6"), 1.6)
			draw_line(Vector2(72, 192), Vector2(128, 192), c.lightened(0.2), 1.0)
			draw_circle(Vector2(80, 110), 1.6, Color("#c9c6d6"))
			draw_circle(Vector2(120, 110), 1.6, Color("#c9c6d6"))
		"denim":
			_long_sleeves(c, 0.12)
			_pair([Vector2(71, 103), Vector2(91, 102), Vector2(92, 130), Vector2(97, 160), Vector2(97, 202), Vector2(70, 202), Vector2(75, 172), Vector2(69, 148), Vector2(65, 122)], c, 0.08)
			for x in [80.0, 120.0]:
				_shape([Vector2(x - 8, 132), Vector2(x + 8, 132), Vector2(x + 8, 146), Vector2(x - 8, 146)], c.darkened(0.1))
				draw_line(Vector2(x - 8, 136), Vector2(x + 8, 136), Color("#e7b84a"), 1.0)
			for y in [150.0, 166.0, 182.0]:
				draw_circle(Vector2(94, y), 1.4, Color("#c9c6d6"))
			draw_line(Vector2(70, 196), Vector2(130, 196), c.lightened(0.25), 1.2)
		"coat":
			_long_sleeves(c, 0.12)
			_pair([Vector2(70, 103), Vector2(90, 102), Vector2(87, 124), Vector2(97, 166), Vector2(98, 250), Vector2(98, 330), Vector2(78, 332), Vector2(58, 328), Vector2(66, 250), Vector2(72, 200), Vector2(68, 150), Vector2(64, 122)], c, 0.08)
			draw_polyline(_curve([Vector2(90, 102), Vector2(82, 126), Vector2(97, 166)], false), c.darkened(0.35), 1.6, true)
			draw_polyline(_curve([Vector2(110, 102), Vector2(118, 126), Vector2(103, 166)], false), c.darkened(0.35), 1.6, true)
			_shape([Vector2(72, 178), Vector2(128, 178), Vector2(128, 186), Vector2(72, 186)], c.darkened(0.15), false)
			for y in [200.0, 230.0, 260.0]:
				draw_circle(Vector2(91, y), 2.0, c.darkened(0.4))
		"fur":
			var arc := _curve([Vector2(66, 150), Vector2(66, 116), Vector2(84, 103), Vector2(100, 108), Vector2(116, 103), Vector2(134, 116), Vector2(134, 150)], false, 4)
			for i in arc.size():
				_ellipse(arc[i], Vector2(9, 8), c.darkened(0.04 + 0.08 * float(i) / arc.size()))
			for i in arc.size():
				if i % 2 == 0:
					draw_circle(arc[i] + Vector2(-2, -3), 2.2, c.lightened(0.3))
		"track":
			_long_sleeves(c, 0.12)
			_pair([Vector2(71, 103), Vector2(94, 100), Vector2(97, 120), Vector2(97, 204), Vector2(70, 204), Vector2(75, 172), Vector2(69, 148), Vector2(65, 122)], c, 0.08)
			for side in [LONG_L, LONG_R]:
				var line := []
				for p in side.slice(0, 6):
					line.append(p + Vector2(4 if p.x < 100 else -4, 0))
				draw_polyline(_curve(line, false), Color(1, 1, 1, 0.85), 2.0, true)
			draw_line(Vector2(97, 110), Vector2(97, 202), Color("#c9c6d6"), 1.4)
			_shape([Vector2(70, 196), Vector2(130, 196), Vector2(130, 206), Vector2(70, 206)], c.darkened(0.2), false)


# ---------- Zapatos ----------

## Formas de zapato con tacón (los tobillos quedan más arriba).
const HEELED := ["heels", "platforms", "strappy", "kneeboots"]


func shoes(shape: String, c: Color) -> void:
	match shape:
		"sneakers":
			_shape([Vector2(80, 400), Vector2(94, 400), Vector2(97, 412), Vector2(96, 420), Vector2(76, 420), Vector2(76, 410)], c)
			_shape([Vector2(106, 400), Vector2(120, 400), Vector2(124, 410), Vector2(124, 420), Vector2(104, 420), Vector2(103, 412)], c.darkened(0.04))
			draw_line(Vector2(76, 418), Vector2(97, 418), Color(0, 0, 0, 0.2), 2.0)
			draw_line(Vector2(103, 418), Vector2(124, 418), Color(0, 0, 0, 0.2), 2.0)
		"heels":
			_shape([Vector2(83, 398), Vector2(92, 398), Vector2(94, 410), Vector2(91, 424), Vector2(86, 424), Vector2(82, 410)], c)
			_shape([Vector2(108, 398), Vector2(117, 398), Vector2(118, 410), Vector2(114, 424), Vector2(109, 424), Vector2(106, 410)], c.darkened(0.04))
			draw_line(Vector2(84, 410), Vector2(83, 424), c.darkened(0.3), 2.2)
			draw_line(Vector2(116, 410), Vector2(117, 424), c.darkened(0.3), 2.2)
		"boots":
			_shape([Vector2(77, 296), Vector2(95, 298), Vector2(94, 350), Vector2(94, 404), Vector2(98, 418), Vector2(76, 420), Vector2(78, 404), Vector2(78, 350)], c)
			_shape([Vector2(105, 298), Vector2(123, 296), Vector2(122, 350), Vector2(122, 404), Vector2(124, 420), Vector2(102, 418), Vector2(106, 404), Vector2(106, 350)], c.darkened(0.06))
		"sandals":
			_bare_feet()
			draw_polyline(_curve([Vector2(82, 408), Vector2(88, 405), Vector2(94, 410)], false), c, 2.4, true)
			draw_polyline(_curve([Vector2(106, 410), Vector2(112, 405), Vector2(118, 408)], false), c, 2.4, true)
			draw_line(Vector2(78, 419), Vector2(95, 418), c.darkened(0.2), 2.4)
			draw_line(Vector2(105, 418), Vector2(122, 419), c.darkened(0.2), 2.4)
		"platforms":
			_pair([Vector2(82, 396), Vector2(93, 396), Vector2(95, 410), Vector2(97, 418), Vector2(97, 426), Vector2(78, 426), Vector2(78, 418), Vector2(81, 410)], c, 0.04)
			_pair([Vector2(78, 419), Vector2(97, 419), Vector2(97, 426), Vector2(78, 426)], c.darkened(0.35), 0.0)
		"flats":
			_pair([Vector2(81, 404), Vector2(93, 404), Vector2(96, 414), Vector2(94, 420), Vector2(80, 420), Vector2(78, 414)], c, 0.04)
			for x in [87.0, 113.0]:
				_ellipse(Vector2(x, 408), Vector2(3, 2), c.darkened(0.3))
		"strappy":
			_bare_feet()
			for x in [87.5, 112.5]:
				draw_line(Vector2(x - 5, 402), Vector2(x + 5, 402), c, 2.0)
				draw_line(Vector2(x - 6, 412), Vector2(x + 6, 412), c, 2.0)
				draw_line(Vector2(x - 4, 418), Vector2(x + 5, 418), c, 2.0)
			draw_line(Vector2(84, 412), Vector2(83, 426), c.darkened(0.3), 2.0)
			draw_line(Vector2(116, 412), Vector2(117, 426), c.darkened(0.3), 2.0)
		"kneeboots":
			_pair([Vector2(76, 282), Vector2(96, 284), Vector2(95, 350), Vector2(93, 400), Vector2(95, 412), Vector2(91, 424), Vector2(83, 424), Vector2(80, 410), Vector2(78, 350)], c, 0.06)
			draw_line(Vector2(84, 410), Vector2(83, 426), c.darkened(0.35), 2.4)
			draw_line(Vector2(116, 410), Vector2(117, 426), c.darkened(0.35), 2.4)


# ---------- Accesorios del cuerpo ----------

func necklace(shape: String, c: Color) -> void:
	match shape:
		"necklace":
			var pts := []
			for i in 11:
				var a := PI * 0.12 + PI * 0.76 * float(i) / 10.0
				pts.append(Vector2(100, 98) + Vector2(cos(a) * 15, sin(a) * 14))
			draw_polyline(PackedVector2Array(pts), c, 1.4, true)
			_ellipse(Vector2(100, 114), Vector2(3.4, 4.2), c)
			draw_circle(Vector2(99, 113), 1.0, Color(1, 1, 1, 0.8))
		"choker":
			draw_polyline(_curve([Vector2(93, 92), Vector2(100, 95), Vector2(107, 92)], false), c, 3.2, true)
			draw_circle(Vector2(100, 98), 1.8, c.lightened(0.3))
		"pearls":
			for i in 13:
				var a := PI * 0.1 + PI * 0.8 * float(i) / 12.0
				draw_circle(Vector2(100, 98) + Vector2(cos(a) * 16, sin(a) * 15), 1.9, c)
				draw_circle(Vector2(100, 98) + Vector2(cos(a) * 16 - 0.6, sin(a) * 15 - 0.6), 0.7, Color(1, 1, 1, 0.9))


func belt(shape: String, c: Color) -> void:
	match shape:
		"belt":
			_shape([Vector2(79, 172), Vector2(121, 172), Vector2(123, 180), Vector2(77, 180)], c, false)
			_shape([Vector2(95, 171), Vector2(105, 171), Vector2(105, 181), Vector2(95, 181)], Color("#e7b84a"))
		"chain":
			for i in 12:
				draw_circle(Vector2(79 + i * 3.8, 176 + sin(i * 0.5) * 1.5), 1.5, c)
			for i in 4:
				draw_circle(Vector2(112, 180 + i * 4), 1.3, c)


func bag(shape: String, c: Color) -> void:
	match shape:
		"bag":
			draw_polyline(_curve([Vector2(141, 148), Vector2(152, 190), Vector2(160, 226)], false), c.darkened(0.3), 1.6, true)
			_shape([Vector2(146, 226), Vector2(176, 224), Vector2(182, 256), Vector2(142, 258)], c)
			draw_line(Vector2(146, 234), Vector2(178, 232), c.darkened(0.25), 1.4)
			draw_circle(Vector2(162, 240), 2.2, Color("#f5d36b"))
		"clutch":   # en la mano suelta
			_shape([Vector2(140, 232), Vector2(168, 230), Vector2(170, 246), Vector2(142, 248)], c)
			draw_line(Vector2(141, 238), Vector2(169, 237), c.darkened(0.25), 1.2)
			draw_circle(Vector2(155, 238), 1.8, Color("#f5d36b"))
		"tote":
			draw_polyline(_curve([Vector2(148, 196), Vector2(154, 172), Vector2(162, 196)], false), c.darkened(0.3), 2.0, true)
			_shape([Vector2(142, 196), Vector2(176, 194), Vector2(180, 244), Vector2(140, 246)], c)
			for y in [206.0, 220.0, 234.0]:
				draw_line(Vector2(142, y), Vector2(178, y - 1), c.darkened(0.15), 1.0)


func wrist(shape: String, c: Color) -> void:
	match shape:
		"bracelet":
			for w in _wrists():
				_ring(w, c, 1.6)
		"bangles":
			for w in _wrists():
				for k in 3:
					_ring(w + Vector2((k - 1) * 0.6, -6 + k * 4), c.lightened(0.15 * k), 1.4)
		"watch":
			var w: Vector2 = _wrists()[0]
			_ring(w, c.darkened(0.2), 2.4)
			draw_circle(w, 3.6, c)
			draw_circle(w, 2.4, Color("#fbf6f1"))


## Muñecas: las chicas tienen una mano en la cadera; los chicos, los brazos sueltos.
func _wrists() -> Array:
	return [Vector2(49, 224), Vector2(151, 224)] if look.male else [WRIST_HIP, WRIST_DOWN]


func _ring(center: Vector2, c: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var a := TAU * float(i) / 16.0
		pts.append(center + Vector2(cos(a) * 6.0, sin(a) * 2.2))
	draw_polyline(pts, c, width, true)


# ---------- Accesorios de la cabeza (van en el espacio de la cabeza) ----------

func earrings(shape: String, c: Color) -> void:
	match shape:
		"earrings":
			for x in [76.0, 124.0]:
				draw_circle(Vector2(x, 69), 2.2, Color("#e7b84a"))
				_ellipse(Vector2(x, 75), Vector2(3.0, 3.6), c)
		"hoops":
			for x in [76.0, 124.0]:
				var pts := PackedVector2Array()
				for i in 25:
					var a := TAU * float(i) / 24.0
					pts.append(Vector2(x, 74) + Vector2(cos(a) * 4.5, sin(a) * 5.5))
				draw_polyline(pts, c, 1.4, true)
		"studs":
			for x in [76.0, 124.0]:
				draw_circle(Vector2(x, 69), 2.0, c)
				draw_circle(Vector2(x - 0.6, 68.4), 0.7, Color(1, 1, 1, 0.9))


func glasses(shape: String, c: Color) -> void:
	match shape:
		"sunglasses":
			for cx in [90.0, 110.0]:
				_shape([Vector2(cx - 8, 53), Vector2(cx + 8, 53), Vector2(cx + 7, 61), Vector2(cx, 63), Vector2(cx - 7, 61)], c)
				draw_line(Vector2(cx - 5, 55), Vector2(cx - 1, 55), Color(1, 1, 1, 0.35), 1.4)
			draw_line(Vector2(98, 55), Vector2(102, 55), c, 1.6)
		"cateye":
			for side in [-1.0, 1.0]:
				var cx: float = 100.0 + side * 10.0
				_shape([Vector2(cx - side * 8, 55), Vector2(cx + side * 9, 50), Vector2(cx + side * 8, 58), Vector2(cx, 62), Vector2(cx - side * 7, 60)], c)
				draw_line(Vector2(cx - 4, 56), Vector2(cx, 55), Color(1, 1, 1, 0.4), 1.2)
			draw_line(Vector2(98, 55), Vector2(102, 55), c, 1.6)
		"round":
			for cx in [90.0, 110.0]:
				var pts := PackedVector2Array()
				for i in 25:
					var a := TAU * float(i) / 24.0
					pts.append(Vector2(cx, 57) + Vector2(cos(a) * 6.5, sin(a) * 6.0))
				draw_colored_polygon(pts, Color(1, 1, 1, 0.12))
				draw_polyline(pts, c, 1.3, true)
			draw_line(Vector2(96.5, 56), Vector2(103.5, 56), c, 1.3)


func hat(shape: String, c: Color) -> void:
	match shape:
		"hat":
			_ellipse(Vector2(100, 34), Vector2(54, 10), c)
			_shape([Vector2(78, 34), Vector2(81, 12), Vector2(100, 6), Vector2(119, 12), Vector2(122, 34)], c.darkened(0.05))
			draw_line(Vector2(79, 28), Vector2(121, 28), Color("#ff6fa8"), 4.0)
		"beret":
			_ellipse(Vector2(94, 26), Vector2(32, 11), c)
			_ellipse(Vector2(94, 23), Vector2(26, 8), c.lightened(0.1))
			draw_line(Vector2(96, 14), Vector2(97, 9), c.darkened(0.3), 2.4)
		"cap":
			_shape([Vector2(74, 34), Vector2(76, 16), Vector2(100, 8), Vector2(124, 16), Vector2(126, 34)], c)
			_shape([Vector2(74, 33), Vector2(126, 33), Vector2(140, 38), Vector2(100, 40), Vector2(70, 38)], c.darkened(0.12))
			draw_circle(Vector2(100, 9), 2.2, c.darkened(0.2))
		"tiara":
			var pts := [Vector2(80, 28), Vector2(86, 18), Vector2(92, 24), Vector2(100, 10), Vector2(108, 24), Vector2(114, 18), Vector2(120, 28)]
			draw_polyline(PackedVector2Array(pts), c, 2.4, true)
			draw_polyline(_curve([Vector2(80, 28), Vector2(100, 30), Vector2(120, 28)], false), c, 2.4, true)
			for p in [Vector2(86, 18), Vector2(100, 10), Vector2(114, 18)]:
				draw_circle(p, 2.2, Color("#ff6fa8"))
				draw_circle(p + Vector2(-0.6, -0.6), 0.8, Color(1, 1, 1, 0.9))
