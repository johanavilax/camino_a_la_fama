class_name CharacterData
extends Resource
## Una persona de la bahía: un chico para citas (dateable) o alguien del elenco
## (amigas, rival, representante...). Cada uno va a distintos lugares según la hora (schedule).

@export var id := ""
@export var name_key := ""
@export var desc_key := ""
@export var location_id := ""
@export var color := Color.WHITE
@export var line_keys: Array[String] = []   # chicos: una frase por nivel de relación; elenco: una por momento del día
@export var dateable := true
@export var schedule := {}                   # "morning"/"afternoon"/"night" -> id de lugar
@export var appears_at := ""                 # misión de la historia desde la que aparece ("" = desde el inicio)
@export var city_schedules := {}             # ubicaciones por ciudad, activadas al llegar a una misión
@export var look: Look


static func from_dict(d: Dictionary) -> CharacterData:
	var c := CharacterData.new()
	c.id = str(d["id"])
	c.name_key = str(d["name"])
	c.desc_key = str(d["desc"])
	c.location_id = str(d["location"])
	c.color = Color(str(d.get("color", "#ffffff")))
	for k in d.get("lines", []):
		c.line_keys.append(str(k))
	c.dateable = bool(d.get("dateable", true))
	c.schedule = d.get("schedule", {})
	c.appears_at = str(d.get("appears_at", ""))
	c.city_schedules = d.get("city_schedules", {})
	c.look = Look.from_dict(d.get("look", {"male": true}))
	return c


func display_name() -> String:
	return tr(name_key)


func description() -> String:
	return tr(desc_key)


## Lo que dice según el nivel de relación (0 a 4).
func line_for_level(level: int) -> String:
	if line_keys.is_empty():
		return ""
	return tr(line_keys[clampi(level, 0, line_keys.size() - 1)])


## Dónde está en un momento del día (si no tiene horario, siempre en su lugar).
func location_at(period: String) -> String:
	return str(schedule.get(period, location_id))


## Lo que dice alguien del elenco según el momento del día.
func line_for_period(period: String) -> String:
	if line_keys.is_empty():
		return ""
	return tr(line_keys[clampi(Clock.PERIODS.find(period), 0, line_keys.size() - 1)])
