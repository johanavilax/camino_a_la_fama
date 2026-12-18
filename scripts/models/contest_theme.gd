class_name ContestTheme
extends Resource
## El tema de un Duelo de Estilo y el estilo que buscan los jueces.

@export var name_key := ""
@export var style := ""


static func from_dict(d: Dictionary) -> ContestTheme:
	var t := ContestTheme.new()
	t.name_key = str(d["name"])
	t.style = str(d.get("style", ""))
	return t


func display_name() -> String:
	return tr(name_key)
