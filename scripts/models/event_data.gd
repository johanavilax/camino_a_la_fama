class_name EventData
extends Resource
## Un evento de la semana: una meta (contar algo que pasa) con 3 premios por etapas.
## El último premio suele ser una prenda exclusiva que no se vende en la tienda.

@export var id := ""
@export var goal := ""                 ## job, date, contest_win, selfie, buy, side_story
@export var steps: Array[int] = []     ## cuánto hay que llevar para cada premio
@export var rewards: Array[Dictionary] = []   ## {money, stars, fans, energy, item}


static func from_dict(d: Dictionary) -> EventData:
	var e := EventData.new()
	e.id = str(d["id"])
	e.goal = str(d["goal"])
	for s in d.get("steps", []):
		e.steps.append(int(s))
	for r in d.get("rewards", []):
		e.rewards.append(r)
	return e


func display_name() -> String:
	return tr(id.to_upper())


func description() -> String:
	return tr(id.to_upper() + "_DESC")


func target() -> int:
	return steps[-1] if not steps.is_empty() else 1


## La prenda exclusiva del evento ("" si no hay).
func prize_item() -> String:
	for r in rewards:
		if r.has("item"):
			return str(r["item"])
	return ""
