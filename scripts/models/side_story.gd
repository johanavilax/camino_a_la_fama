class_name SideStory
extends Resource
## Una historia corta que va pasando de un personaje a otro, por distintos lugares y ciudades.

@export var id := ""
@export var title_key := ""
@export var desc_key := ""
@export var min_rank := 0
@export var min_mission := ""   # misión de la historia desde la que se puede empezar ("" = cuando sea)
@export var steps: Array[SideStep] = []
@export var reward_money := 0
@export var reward_fans := 0
@export var reward_stars := 0
@export var reward_affection := {}   # id de personaje -> afecto extra


static func from_dict(d: Dictionary) -> SideStory:
	var s := SideStory.new()
	s.id = str(d["id"])
	s.title_key = str(d["title"])
	s.desc_key = str(d["desc"])
	s.min_rank = int(d.get("min_rank", 0))
	s.min_mission = str(d.get("min_mission", ""))
	for st in d.get("steps", []):
		s.steps.append(SideStep.from_dict(st))
	var r: Dictionary = d.get("reward", {})
	s.reward_money = int(r.get("money", 0))
	s.reward_fans = int(r.get("fans", 0))
	s.reward_stars = int(r.get("stars", 0))
	s.reward_affection = r.get("affection", {})
	return s


func title() -> String:
	return tr(title_key)


func description() -> String:
	return tr(desc_key)
