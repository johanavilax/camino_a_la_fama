class_name RankData
extends Resource
## Un rango de fama (Desconocida, Local, Promesa...) y los fans que pide.

@export var name_key := ""
@export var fans := 0


static func from_dict(d: Dictionary) -> RankData:
	var r := RankData.new()
	r.name_key = str(d["name"])
	r.fans = int(d.get("fans", 0))
	return r


func display_name() -> String:
	return tr(name_key)
