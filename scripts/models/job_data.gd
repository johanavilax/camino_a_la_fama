class_name JobData
extends Resource
## Un trabajo, una cita (si tiene character_id) o un encargo de la Agenda (gig).

@export var id := ""
@export var location_id := ""
@export var title_key := ""
@export var client_key := ""
@export var min_rank := 0
@export var money := 0
@export var fans := 0
@export var style := ""
@export var tasks: Array[JobTask] = []
@export var character_id := ""   # solo en citas
@export var is_gig := false      # encargos generados por la Agenda
@export var city_id := ""        # solo en encargos
@export var gig_kind_key := ""   # solo en encargos: "Sesión de fotos"...
@export var brand_key := ""      # solo en encargos: la marca que paga


static func from_dict(d: Dictionary) -> JobData:
	var j := JobData.new()
	j.id = str(d["id"])
	j.location_id = str(d.get("location", ""))
	j.title_key = str(d.get("title", ""))
	j.client_key = str(d.get("client", ""))
	j.min_rank = int(d.get("min_rank", 0))
	j.money = int(d.get("money", 0))
	j.fans = int(d.get("fans", 0))
	j.style = str(d.get("style", ""))
	j.character_id = str(d.get("character", ""))
	j.is_gig = bool(d.get("gig", false))
	j.city_id = str(d.get("city", ""))
	j.gig_kind_key = str(d.get("kind", ""))
	j.brand_key = str(d.get("brand", ""))
	for t in d.get("tasks", []):
		j.tasks.append(JobTask.make(str(t["name"]), int(t["taps"])))
	return j


## Para guardar los encargos de la Agenda en la partida.
func to_dict() -> Dictionary:
	var ts := []
	for t in tasks:
		ts.append({"name": t.name_key, "taps": t.taps})
	return {"id": id, "location": location_id, "title": title_key, "client": client_key, "min_rank": min_rank,
		"money": money, "fans": fans, "style": style, "tasks": ts, "character": character_id, "gig": is_gig,
		"city": city_id, "kind": gig_kind_key, "brand": brand_key}


func is_date() -> bool:
	return character_id != ""


func title() -> String:
	if is_gig:
		return tr("GIG_TITLE") % [tr(gig_kind_key), tr(brand_key)]
	return tr(title_key)


func client() -> String:
	return tr(brand_key) if is_gig else tr(client_key)


func energy_cost() -> int:
	var total := 0
	for t in tasks:
		total += t.taps
	return total
