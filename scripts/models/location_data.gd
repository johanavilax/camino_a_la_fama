class_name LocationData
extends Resource
## Un lugar de una ciudad: tiene trabajos, quizá un chico, un fondo y un punto en el mapa.

@export var id := ""
@export var city_id := ""
@export var name_key := ""
@export var short_key := ""
@export var desc_key := ""
@export var color := Color.WHITE
@export var min_rank := 0
@export var bg := ""
@export var map_pos := Vector2(0.5, 0.5)   # posición en el mapa ilustrado (0..1)
@export var job_ids: Array[String] = []


static func from_dict(d: Dictionary) -> LocationData:
	var l := LocationData.new()
	l.id = str(d["id"])
	l.city_id = str(d.get("city", "brillo"))
	l.name_key = str(d["name"])
	l.short_key = str(d.get("short", ""))
	l.desc_key = str(d.get("desc", ""))
	l.color = Color(str(d.get("color", "#ff4f9a")))
	l.min_rank = int(d.get("min_rank", 0))
	l.bg = str(d.get("bg", l.id))
	var m: Array = d.get("map", [0.5, 0.5])
	l.map_pos = Vector2(float(m[0]), float(m[1]))
	for j in d.get("jobs", []):
		l.job_ids.append(str(j))
	return l


func display_name() -> String:
	return tr(name_key)


func short_text() -> String:
	return tr(short_key)


func description() -> String:
	return tr(desc_key)
