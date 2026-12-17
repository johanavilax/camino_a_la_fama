class_name PetData
extends Priced
## Una mascota: da un poco más de fans en cada trabajo (bonus en %).

@export var art := ""
@export var bonus := 0


static func from_dict(d: Dictionary) -> PetData:
	var p := PetData.new()
	p._read_price(d)
	p.name_key = str(d.get("name", p.id.to_upper()))
	p.art = str(d.get("art", ""))
	p.bonus = int(d.get("bonus", 0))
	return p


func description() -> String:
	return tr(name_key + "_DESC")


func texture_path() -> String:
	return "res://art/pets/%s.png" % art
