class_name Look
extends Resource
## Apariencia completa de una persona: cuerpo, cara y lo que lleva puesto.
## La usa DollView para dibujar a Laura, a los chicos y a los clientes.

const BODY_KEYS := ["male", "skin", "eyes", "lips", "face", "build", "height", "face_shape", "signature"]
## Complexión -> ancho del cuerpo (lenguaje de formas: delgada, con curvas, ancha).
const BUILDS := {"slim": 0.92, "regular": 1.0, "curvy": 1.06, "broad": 1.12}
const FACE_SHAPES := ["oval", "round", "heart", "square", "sharp"]
## Los looks viejos tenían un solo "accessory": se pasa al hueco que le toca por su forma.
const LEGACY_ACCESSORY := {"sunglasses": "glasses", "hat": "hat", "earrings": "earrings", "bag": "bag", "necklace": "necklace"}

@export var male := false
@export var skin := Color("#e8b08b")
@export var eyes := Color("#6b3f22")
@export var lips := Color("#c8466a")
@export var garments := {}   # slot -> Garment
# Cara (la protagonista elige una al empezar; ver FaceData)
@export var eye_scale := 1.32
@export var eye_tilt := 0.0              # > 0 ojos más rasgados hacia arriba
@export var shadow := Color(0.78, 0.36, 0.62, 0.45)
@export var blush := Color(1, 0.4, 0.5)   ## color del rubor (el salón de belleza lo cambia)
## Lo que se cambió en el salón ("lips", "shadow", "blush", "hair" -> true). La Laura por capas
## tiene el maquillaje pintado en su dibujo: solo le pone encima lo que diga acá.
@export var salon := {}
@export var face_art := ""   ## capa de cara de la Laura por piezas (cara_N); "" = la de la base
@export var brows := Color("#4a2c1c")
@export var freckles := false
@export var mole := false
## Proporciones y rasgo propio (para que cada personaje se reconozca por su silueta).
@export var width := 1.0                 # ancho del cuerpo (ver BUILDS)
@export var height := 1.0                # alto del cuerpo (0.92 bajita .. 1.08 alta)
@export var face_shape := ""             # "" = la forma por defecto de la figura
@export var signature := ""              # star_clip, rose, headphones...


static func from_dict(d: Dictionary) -> Look:
	var l := Look.new()
	l.male = bool(d.get("male", false))
	l.skin = Color(str(d.get("skin", "#e8b08b")))
	l.eyes = Color(str(d.get("eyes", "#6b3f22")))
	l.lips = Color(str(d.get("lips", "#c8466a")))
	l.width = float(BUILDS.get(str(d.get("build", "regular")), 1.0))
	l.height = float(d.get("height", 1.0))
	l.face_shape = str(d.get("face_shape", ""))
	l.signature = str(d.get("signature", ""))
	for key in d:
		if key in BODY_KEYS or not d[key] is Dictionary:
			continue
		var slot := str(key)
		if slot == "accessory":
			slot = LEGACY_ACCESSORY.get(str(d[key].get("shape", "")), "bag")
		l.garments[slot] = Garment.from_dict(d[key])
	return l


## La apariencia de la protagonista con las prendas que lleva.
static func from_items(items: Dictionary) -> Look:
	var l := Look.new()
	for slot in items:
		var it: ClothingItem = items[slot]
		if it != null:
			l.garments[slot] = it.garment
	return l


func garment(slot: String) -> Garment:
	return garments.get(slot, null)


func hair_color() -> Color:
	var h := garment("hair")
	return h.color if h else Color("#4a2c1c")


## Aspecto inventado para un cliente: siempre igual para la misma semilla.
static func random_client(seed_text: String, style: String) -> Look:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(seed_text)
	var pick := func(arr: Array): return arr[rng.randi() % arr.size()]
	var skins := ["#f3d0b5", "#e8b08b", "#d9a07a", "#c88a5e", "#a8704a", "#8a5a3c", "#6e4630"]
	var hairs := ["#1b1b24", "#3a2418", "#5b3a29", "#8a5a2b", "#d8b25c", "#b5442e", "#e9e2d8"]
	var palette := ["#ff6fa8", "#5fc6e0", "#ffc94d", "#b98bff", "#2fbf71", "#ffffff", "#25202e", "#c8466a", "#f2ece2", "#2c3e66"]
	var male := rng.randf() < 0.45
	var d := {"male": male, "skin": pick.call(skins), "eyes": pick.call(["#3d2516", "#5a3a22", "#4a7fb0", "#3f6e5a"])}
	var hc: String = pick.call(hairs)
	var c1: String = pick.call(palette)
	var c2: String = pick.call(palette)
	var formal := style in ["elegante", "fiesta"]
	if male:
		d["hair"] = {"shape": pick.call(["short", "quiff", "wavy", "curly", "buzz"]), "color": hc}
		var top_shape: String = pick.call(["suit", "shirt"]) if formal else pick.call(["tshirt", "shirt", "jacket", "tank"])
		var accent := "#25202e" if c1 in ["#ffffff", "#f2ece2"] else "#f2efe9"
		if top_shape == "suit":
			accent = c2
		d["top"] = {"shape": top_shape, "color": c1, "accent": accent}
		d["bottom"] = {"shape": "pants" if formal else pick.call(["jeans", "pants", "shorts"]), "color": pick.call(["#2f3550", "#3c3f5c", "#5a4636", "#ece6dc", "#111114"])}
		d["shoes"] = {"shape": "loafers" if formal else pick.call(["sneakers", "boots", "loafers"]), "color": pick.call(["#2b1e16", "#ffffff", "#111114", "#8a6a4a"])}
		if rng.randf() < 0.25:
			d["glasses"] = {"shape": "sunglasses", "color": "#222222"}
	else:
		d["hair"] = {"shape": pick.call(["long", "bob", "ponytail", "bun", "curly"]), "color": hc}
		if formal:
			d["dress"] = {"shape": pick.call(["dress", "gown", "slip", "bodycon", "mermaid"]), "color": c1}
			d["shoes"] = {"shape": "heels", "color": c2}
		else:
			d["top"] = {"shape": pick.call(["blouse", "tshirt", "crop", "tank", "offshoulder", "sweater", "halter", "corset"]), "color": c1}
			d["bottom"] = {"shape": pick.call(["jeans", "skirt", "leggings", "mini", "shorts", "wide", "pencil", "pleated", "cargo"]), "color": c2}
			d["shoes"] = {"shape": pick.call(["sneakers", "heels", "boots", "sandals", "platforms", "flats", "strappy", "kneeboots"]), "color": pick.call(palette)}
			if rng.randf() < 0.35:
				d["outer"] = {"shape": pick.call(["leather", "denim", "jacket", "coat"]), "color": pick.call(palette)}
		d["lips"] = pick.call(["#c8466a", "#b5442e", "#e07a8a", "#9a2f4f"])
		# Algunos accesorios al azar, cada uno en su hueco
		var extras := {"earrings": ["earrings", "hoops", "studs"], "necklace": ["necklace", "choker", "pearls"],
			"glasses": ["sunglasses", "cateye"], "bag": ["bag", "clutch", "tote"], "wrist": ["bracelet", "watch"]}
		for slot in extras:
			if rng.randf() < 0.25:
				d[slot] = {"shape": pick.call(extras[slot]), "color": pick.call(palette)}
	return from_dict(d)
