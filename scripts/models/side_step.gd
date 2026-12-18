class_name SideStep
extends Resource
## Un paso de una historia de personajes: hablar con alguien (y a veces cumplir algo antes).
## need: {} sin condición, {"kind": "style", "style": "fiesta", "value": 3},
##       {"kind": "money", "value": 400} (se paga) o {"kind": "affection", "char": "adrian", "value": 20}.

@export var who := ""                       # id de personaje
@export var lines: Array[DialogueLine] = []
@export var need := {}


static func from_dict(d: Dictionary) -> SideStep:
	var s := SideStep.new()
	s.who = str(d["who"])
	s.lines = DialogueLine.list_from(d.get("lines", []))
	s.need = d.get("need", {})
	return s


func need_kind() -> String:
	return str(need.get("kind", ""))
