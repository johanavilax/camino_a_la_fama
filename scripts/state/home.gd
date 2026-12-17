class_name Home
extends StatePart
## Las casas de la protagonista, sus muebles y dónde están puestos.
## Cada mueble suma comodidad; descansar en casa recarga más energía con más comodidad.

const START_HOME := "home_studio"

var homes: Array[String] = []     ## casas compradas
var current := START_HOME
var decor: Array[String] = []     ## muebles comprados
var placed := {}                  ## hueco -> id de mueble ("" = vacío)
var placed_pos := {}              ## hueco -> [x, y del piso, alto] en fracciones
var last_rest := 0


func reset() -> void:
	homes.assign([START_HOME])
	current = START_HOME
	decor.clear()
	placed = {}
	placed_pos = {}
	last_rest = 0


func home() -> HomeData:
	return Db.home(current)


func owns_home(id: String) -> bool:
	return homes.has(id)


func owns_decor(id: String) -> bool:
	return decor.has(id)


func is_placed(id: String) -> bool:
	return placed.values().has(id)


func add_home(id: String) -> void:
	if not homes.has(id):
		homes.append(id)
	current = id
	changed.emit()


func move_to(id: String) -> void:
	if homes.has(id):
		current = id
		changed.emit()


func add_decor(id: String) -> void:
	if not decor.has(id):
		decor.append(id)
	place(id)


## Pone un mueble en su hueco; si ya estaba puesto, lo quita.
func place(id: String) -> void:
	var it := Db.decor_item(id)
	if it == null or not decor.has(id):
		return
	placed[it.slot] = "" if placed.get(it.slot, "") == id else id
	changed.emit()


## Guarda una posición personalizada para un mueble colocado.
func set_placed_pos(slot: String, pos: Array) -> void:
	if pos.size() != 3:
		return
	var x: float = clampf(float(pos[0]), 0.0, 1.0)
	var y: float = clampf(float(pos[1]), 0.0, 1.0)
	var height: float = clampf(float(pos[2]), 0.05, 1.0)
	placed_pos[slot] = [x, y, height]
	changed.emit()


func position_for(slot: String, default_pos: Array) -> Array:
	var pos: Array = placed_pos.get(slot, default_pos)
	if pos.size() != 3:
		return default_pos
	return pos


## Comodidad total: la de la casa más la de cada mueble puesto.
func comfort() -> int:
	var total := home().comfort if home() else 0
	for slot in placed:
		var it := Db.decor_item(str(placed[slot]))
		if it:
			total += it.comfort
	return total


func rest_energy() -> int:
	return int(Db.life.get("home_rest_energy", 10)) + comfort()


func seconds_to_rest() -> int:
	var wait := int(Db.life.get("home_rest_hours", 3)) * 3600
	return maxi(0, last_rest + wait - Clock.now())


## Marca que descansó (si se puede). Devuelve true si descansó.
func rest() -> bool:
	if seconds_to_rest() > 0:
		return false
	last_rest = Clock.now()
	changed.emit()
	return true


func save_into(d: Dictionary) -> void:
	d["homes"] = homes.duplicate()
	d["home"] = current
	d["decor"] = decor.duplicate()
	d["placed"] = placed.duplicate()
	d["placed_pos"] = placed_pos.duplicate()
	d["last_rest"] = last_rest


func load_from(d: Dictionary) -> void:
	for id in d.get("homes", []):
		if Db.home(str(id)) and not homes.has(str(id)):
			homes.append(str(id))
	current = str(d.get("home", current))
	if not homes.has(current):
		current = START_HOME
	for id in d.get("decor", []):
		if Db.decor_item(str(id)) and not decor.has(str(id)):
			decor.append(str(id))
	var saved: Dictionary = d.get("placed", {})
	for slot in saved:
		if decor.has(str(saved[slot])):
			placed[slot] = str(saved[slot])
	var saved_pos: Dictionary = d.get("placed_pos", {})
	for slot in saved_pos:
		var pos: Array = saved_pos[slot]
		if pos.size() == 3:
			set_placed_pos(str(slot), pos)
	last_rest = int(d.get("last_rest", 0))
