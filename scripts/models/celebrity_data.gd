class_name CelebrityData
extends Resource
## Una famosa del ranking (rival de la protagonista).

@export var name_key := ""
@export var fans := 0


static func from_dict(d: Dictionary) -> CelebrityData:
	var c := CelebrityData.new()
	c.name_key = str(d["name"])
	c.fans = int(d.get("fans", 0))
	return c


func display_name() -> String:
	return tr(name_key)
