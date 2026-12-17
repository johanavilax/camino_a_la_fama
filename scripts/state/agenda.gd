class_name Agenda
extends StatePart
## La Agenda de Dex: siempre hay algunos encargos nuevos en la ciudad donde estás.

const SLOTS := 3

var gigs: Array[JobData] = []
var counter := 0


func reset() -> void:
	gigs.clear()
	counter = 0


func find(id: String) -> JobData:
	for g in gigs:
		if g.id == id:
			return g
	return null


## Quita los encargos de otras ciudades y completa hasta tener SLOTS.
func refresh(city_id: String, rank: int) -> void:
	var kept: Array[JobData] = []
	for g in gigs:
		if g.city_id == city_id:
			kept.append(g)
	gigs = kept
	while gigs.size() < SLOTS:
		gigs.append(_new_gig(city_id, rank))
	changed.emit()


func replace(id: String, city_id: String, rank: int) -> void:
	for i in gigs.size():
		if gigs[i].id == id:
			gigs[i] = _new_gig(city_id, rank)
	changed.emit()


func _new_gig(city_id: String, rank: int) -> JobData:
	counter += 1
	return GigFactory.make(counter, city_id, rank)


func save_into(d: Dictionary) -> void:
	var list := []
	for g in gigs:
		list.append(g.to_dict())
	d["gigs"] = list
	d["gig_counter"] = counter


func load_from(d: Dictionary) -> void:
	counter = int(d.get("gig_counter", 0))
	gigs.clear()
	if int(d.get("version", 0)) >= 8:   # los encargos viejos tenían textos, no claves: se regeneran
		for g in d.get("gigs", []):
			if g is Dictionary:
				gigs.append(JobData.from_dict(g))
