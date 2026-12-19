class_name Wardrobe
extends StatePart

## El rasgo propio de la protagonista: su broche de estrella dorada (se ve en todas sus fotos).
const SIGNATURE := "star_clip"
const BRIDE_ITEM := "dress_wedding_white"   ## con este vestido sale su dibujo de novia

signal item_added(id: String)   ## conseguiste una prenda nueva
## La ropa que tiene la protagonista y lo que lleva puesto, y cuánto encaja con un estilo.


const STYLE_BONUS_PER_PIECE := 15
const MAX_STYLE_POINTS := 5

var owned: Array[String] = []
var outfit := {}   # slot -> id de prenda ("" = nada)
var face := 0      # índice en Db.faces


const COVERED_BY_DRESS := ["top", "bottom"]   ## un vestido tapa la parte de arriba y la de abajo


func reset() -> void:
	face = 0
	outfit = {}
	for s in Db.slots:
		outfit[s.id] = ""
	for slot in Db.start_outfit:
		outfit[slot] = str(Db.start_outfit[slot])
	owned.clear()
	for it in Db.items:
		if it.is_free():
			owned.append(it.id)


func is_owned(id: String) -> bool:
	return owned.has(id)


## La prenda que se ve en un hueco (null si no hay, o si un vestido la tapa).
func worn(slot: String) -> ClothingItem:
	return items().get(slot, null)


func is_worn(id: String) -> bool:
	for it in items().values():
		if it != null and it.id == id:
			return true
	return false


## Prendas que se ven (slot -> ClothingItem o null). override ({slot: id}) sirve para "probarse"
## algo sin cambiar lo que llevas: se aplica con las mismas reglas que ponerse la prenda.
func items(override: Dictionary = {}) -> Dictionary:
	var o := outfit.duplicate()
	for slot in override:
		var it := Db.item(str(override[slot]))
		if it != null:
			_put(o, it)
		else:
			o[slot] = ""
	var dress_on := str(o.get("dress", "")) != ""
	var result := {}
	for slot in o:
		var id := str(o[slot])
		if id == "" or (dress_on and slot in COVERED_BY_DRESS):
			result[slot] = null
		else:
			result[slot] = Db.item(id)
	return result


## Cómo se ve la protagonista (para DollView).
func look(override: Dictionary = {}) -> Look:
	var l := Look.from_items(items(override))
	if not Db.faces.is_empty():
		Db.faces[clampi(face, 0, Db.faces.size() - 1)].apply_to(l)
	l.signature = SIGNATURE
	return l


func set_face(index: int) -> void:
	face = clampi(index, 0, Db.faces.size() - 1)
	changed.emit()


## Puntos de estilo de lo que se ve puesto (un vestido vale 2). Máximo MAX_STYLE_POINTS.
func style_matches(style: String, override: Dictionary = {}) -> int:
	var count := 0
	for it in items(override).values():
		if it != null and it.style == style:
			count += it.style_points()
	return mini(count, MAX_STYLE_POINTS)


## El estilo que más se ve en lo que llevas puesto ("casual" si no se ve ninguno).
func main_style(override: Dictionary = {}) -> String:
	var best := "casual"
	var best_n := 0
	for style in Db.style_keys:
		var n := style_matches(style, override)
		if n > best_n:
			best = style
			best_n = n
	return best


## Qué dibujo de la protagonista toca con esta ropa (ver GameState.art_id).
func art_id(override: Dictionary = {}) -> String:
	if override.is_empty() and is_worn(BRIDE_ITEM):
		return "laura_novia"
	return "laura_" + main_style(override)


func style_bonus_percent(style: String) -> int:
	return style_matches(style) * STYLE_BONUS_PER_PIECE


## Ponerse una prenda. Si el hueco se puede dejar vacío y ya la llevas, te la quitas.
func equip(id: String) -> void:
	var it := Db.item(id)
	if it == null or not is_owned(id):
		return
	var slot := Db.slot(it.slot)
	if slot != null and slot.optional and outfit.get(it.slot, "") == id:
		outfit[it.slot] = ""
	else:
		_put(outfit, it)
	changed.emit()


## Regla de vestirse: un vestido tapa arriba y abajo; ponerte algo de arriba o abajo te quita el vestido.
static func _put(o: Dictionary, it: ClothingItem) -> void:
	if it.slot in COVERED_BY_DRESS:
		o["dress"] = ""
	o[it.slot] = it.id


func add(id: String) -> void:
	if not owned.has(id):
		owned.append(id)
		changed.emit()
		item_added.emit(id)


func save_into(d: Dictionary) -> void:
	d["owned"] = owned.duplicate()
	d["outfit"] = outfit.duplicate()
	d["face"] = face


func load_from(d: Dictionary) -> void:
	for id in d.get("owned", []):
		if not owned.has(str(id)) and Db.item(str(id)) != null:
			owned.append(str(id))
	face = clampi(int(d.get("face", 0)), 0, maxi(0, Db.faces.size() - 1))
	# Cada prenda va al hueco que tiene hoy (las partidas viejas tenían "accessory" y los vestidos en "top").
	var saved: Dictionary = d.get("outfit", {})
	for slot in saved:
		var id := str(saved[slot])
		if id == "":
			if outfit.has(slot):
				outfit[slot] = ""
		elif owned.has(id):
			outfit[Db.item(id).slot] = id
