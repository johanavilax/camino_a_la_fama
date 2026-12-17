class_name Pets
extends StatePart
## Mascotas adoptadas y cuál acompaña a la protagonista (da bonus de fans).
## Jugar con ella cada pocas horas regala una estrella.

var owned: Array[String] = []
var active := ""
var last_play := 0


func reset() -> void:
	owned.clear()
	active = ""
	last_play = 0


func pet() -> PetData:
	return Db.pet(active) if active != "" else null


func owns(id: String) -> bool:
	return owned.has(id)


func adopt(id: String) -> void:
	if not owned.has(id):
		owned.append(id)
	active = id
	changed.emit()


func choose(id: String) -> void:
	if owned.has(id):
		active = id
		changed.emit()


## Bonus de fans (en %) de la mascota que te acompaña.
func bonus() -> int:
	return pet().bonus if pet() else 0


func seconds_to_play() -> int:
	var wait := int(Db.life.get("pet_play_hours", 4)) * 3600
	return maxi(0, last_play + wait - Clock.now())


func play() -> bool:
	if pet() == null or seconds_to_play() > 0:
		return false
	last_play = Clock.now()
	changed.emit()
	return true


func save_into(d: Dictionary) -> void:
	d["pets"] = owned.duplicate()
	d["pet"] = active
	d["pet_play"] = last_play


func load_from(d: Dictionary) -> void:
	for id in d.get("pets", []):
		if Db.pet(str(id)) and not owned.has(str(id)):
			owned.append(str(id))
	active = str(d.get("pet", ""))
	if not owned.has(active):
		active = ""
	last_play = int(d.get("pet_play", 0))
