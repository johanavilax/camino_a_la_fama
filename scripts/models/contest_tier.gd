class_name ContestTier
extends Resource
## Un nivel del Duelo de Estilo: rival, premio y rango que pide.

@export var name_key := ""
@export var min_rank := 0
@export var opponent := 5.0   # nota media del rival
@export var money := 0
@export var fans := 0
@export var stars := 0


static func from_dict(d: Dictionary) -> ContestTier:
	var t := ContestTier.new()
	t.name_key = str(d["name"])
	t.min_rank = int(d.get("min_rank", 0))
	t.opponent = float(d.get("opponent", 5.0))
	t.money = int(d.get("money", 0))
	t.fans = int(d.get("fans", 0))
	t.stars = int(d.get("stars", 0))
	return t


func display_name() -> String:
	return tr(name_key)
