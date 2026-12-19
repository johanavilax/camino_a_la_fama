class_name Relationships
extends StatePart
## El afecto con cada chico (0 a 100), el nivel de la relación y la pareja oficial:
## noviazgo -> compromiso (con anillo) -> boda. Solo se puede tener una pareja.

signal stage_reached(character_id: String, stage: int)

enum Stage { NONE, DATING, ENGAGED, MARRIED }

const PER_LEVEL := 25
const MAX_AFFECTION := 100

var affection := {}   # id de personaje -> 0..100
var met: Array[String] = []   # chicos que ya conociste (los demás salen en negro en Citas)
var partner := ""     # id de la pareja oficial ("" = soltera)
var stage := Stage.NONE
var groom_suit := ""   ## dibujo del traje que eligió para la boda (art/people/johan_boda_N), "" = ninguno


func reset() -> void:
	affection.clear()
	met.clear()
	partner = ""
	stage = Stage.NONE
	groom_suit = ""


func of(id: String) -> int:
	return int(affection.get(id, 0))


## ¿Ya lo conoces? (lo viste en un lugar o ya tienen afecto, para partidas viejas)
func knows(id: String) -> bool:
	return met.has(id) or of(id) > 0


func meet(id: String) -> void:
	if not knows(id):
		met.append(id)
		changed.emit()


func best() -> int:
	var b := 0
	for k in affection:
		b = maxi(b, int(affection[k]))
	return b


func level(id: String) -> int:
	return mini(of(id) / PER_LEVEL, Db.relation_keys.size() - 1)


## El nombre de la relación: la etapa oficial si es su pareja, si no el nivel de afecto.
func level_name(id: String) -> String:
	if id == partner and stage != Stage.NONE:
		return TranslationServer.translate("STAGE_%d" % stage)
	return TranslationServer.translate(Db.relation_keys[level(id)])


func stage_of(id: String) -> Stage:
	return stage if id == partner else Stage.NONE


## Suma afecto y devuelve el nuevo nivel si subió, o -1.
func add(id: String, amount: int) -> int:
	var before := level(id)
	affection[id] = mini(MAX_AFFECTION, of(id) + amount)
	changed.emit()
	var after := level(id)
	return after if after > before else -1


## Pasa a la siguiente etapa con alguien (las reglas y premios están en GameState).
func advance(id: String) -> void:
	partner = id
	stage = mini(stage + 1, Stage.MARRIED) as Stage
	changed.emit()
	stage_reached.emit(id, stage)


func save_into(d: Dictionary) -> void:
	d["affection"] = affection.duplicate()
	d["met"] = met.duplicate()
	d["partner"] = partner
	d["stage"] = stage
	d["groom_suit"] = groom_suit


func load_from(d: Dictionary) -> void:
	var saved: Dictionary = d.get("affection", {})
	for k in saved:
		affection[k] = int(saved[k])
	for id in d.get("met", []):
		if not met.has(str(id)):
			met.append(str(id))
	partner = str(d.get("partner", ""))
	stage = clampi(int(d.get("stage", 0)), 0, Stage.MARRIED) as Stage
	groom_suit = str(d.get("groom_suit", ""))
	if Db.character(partner) == null:
		partner = ""
		stage = Stage.NONE
