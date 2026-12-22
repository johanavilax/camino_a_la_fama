class_name StoryProgress
extends StatePart
## En qué misión de la historia vas y cuánto llevas de ella.

var intro_seen := false
var mission_index := 0
var count := 0   # sucesos que ya cuentan para la misión actual
var started_at := 0       # cuándo empezó la partida: de ahí se cuentan los capítulos
var waiting_announce := false   # la misión llegó con su capítulo cerrado: presentarla al abrirse
var no_wait := false      # perfil "testing": todos los capítulos abiertos (no se guarda)

const CHAPTER_SECONDS := 2 * 24 * 3600   ## un capítulo nuevo cada 2 días (15 capítulos = un mes)


func reset() -> void:
	intro_seen = false
	mission_index = 0
	count = 0
	started_at = Clock.now()
	waiting_announce = false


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
	return i < 0 or mission_index > i or (mission_index == i and not locked())


## Cuándo se abre un capítulo (0 = el primero, abierto desde el inicio).
func chapter_opens_at(chapter: int) -> int:
	return started_at + chapter * CHAPTER_SECONDS


## La misión actual es de un capítulo que todavía no se abre.
func locked() -> bool:
	return seconds_to_unlock() > 0


func seconds_to_unlock() -> int:
	var m := current()
	if m == null or no_wait:
		return 0
	return maxi(0, chapter_opens_at(m.chapter) - Clock.now())


func finished() -> bool:
	return current() == null


## Avisa de algo que pasó ("job", "date", "buy", "contest_win", "travel").
func record(kind: String, info: Dictionary = {}) -> bool:
	var m := current()
	if m and not locked() and m.matches_event(kind, info):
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
	d["story_started_at"] = started_at
	d["waiting_announce"] = waiting_announce


func load_from(d: Dictionary) -> void:
	intro_seen = bool(d.get("intro_seen", false))
	mission_index = int(d.get("mission_index", 0))
	count = int(d.get("mission_count", 0))
	# partidas de antes: el reloj de capítulos cuenta desde que la abren, con el capítulo actual ya abierto
	var m := current()
	var default_start := Clock.now() - (m.chapter * CHAPTER_SECONDS if m else 0)
	started_at = int(d.get("story_started_at", default_start))
	waiting_announce = bool(d.get("waiting_announce", false))
