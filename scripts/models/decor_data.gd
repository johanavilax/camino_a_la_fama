class_name DecorData
extends Priced
## Un mueble o adorno para la casa. Va en un hueco (sofa, rug, plant, lamp, art, special).

@export var slot := ""
@export var comfort := 0


static func from_dict(d: Dictionary) -> DecorData:
	var it := DecorData.new()
	it._read_price(d)
	it.name_key = str(d.get("name", "DECOR_" + it.id.to_upper()))
	it.slot = str(d["slot"])
	it.comfort = int(d.get("comfort", 0))
	return it


func texture_path() -> String:
	return "res://art/decor/%s.png" % id
