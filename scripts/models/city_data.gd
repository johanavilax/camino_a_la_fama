class_name CityData
extends Resource
## Una ciudad a la que se puede viajar.

@export var id := ""
@export var name_key := ""
@export var desc_key := ""
@export var min_rank := 0
@export var cost := 0
@export var bg := ""


static func from_dict(d: Dictionary) -> CityData:
	var c := CityData.new()
	c.id = str(d["id"])
	c.name_key = str(d["name"])
	c.desc_key = str(d.get("desc", ""))
	c.min_rank = int(d.get("min_rank", 0))
	c.cost = int(d.get("cost", 0))
	c.bg = str(d.get("bg", "ciudad"))
	return c


func display_name() -> String:
	return tr(name_key)


func description() -> String:
	return tr(desc_key)


func map_texture_path() -> String:
	return "res://art/map/%s.png" % id
