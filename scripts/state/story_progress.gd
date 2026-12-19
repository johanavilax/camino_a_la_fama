class_name StoryProgress
extends StatePart
## En qué misión de la historia vas y cuánto llevas de ella.

var intro_seen := false
var mission_index := 0
var count := 0   # sucesos que ya cuentan para la misión actual


func reset() -> void:
	intro_seen = false
	mission_index = 0
	count = 0


func mark_intro_seen() -> void:
	intro_seen = true
	changed.emit()


func current() -> MissionData:
	return Db.missions[mission_index] if mission_index < Db.missions.size() else null


## Si la historia ya llegó a esta misión (la estás jugando o ya pasó). "" = siempre.
func reached(mission_id: String) -> bool:
	if mission_id == "":
		return true
	var i := Db.mission_index(mission_id)
	return i < 0 or mission_index >= i


func finished() -> bool:
	return current() == null


## Avisa de algo que pasó ("job", "date", "buy", "contest_win", "travel").
func record(kind: String, info: Dictionary = {}) -> bool:
	var m := current()
	if m and m.matches_event(kind, info):
		count += 1
		changed.emit()
		return true
	return false


func advance() -> void:
	mission_index += 1
	count = 0
	changed.emit()


func save_into(d: Dictionary) -> void:
	d["intro_seen"] = intro_seen
	d["mission_index"] = mission_index
	d["mission_count"] = count


func load_from(d: Dictionary) -> void:
	intro_seen = bool(d.get("intro_seen", false))
	mission_index = int(d.get("mission_index", 0))
	count = int(d.get("mission_count", 0))
