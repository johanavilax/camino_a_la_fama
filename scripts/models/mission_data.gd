class_name MissionData
extends Resource
## Una misión de la historia: qué hay que lograr, el premio y los diálogos.

@export var id := ""
@export var chapter := 0
@export var title_key := ""
@export var desc_key := ""
@export var goal := {}          # {"type": "job", "location": "estudio", "count": 1}...
@export var reward_money := 0
@export var reward_fans := 0
@export var reward_stars := 0
@export var start_lines: Array[DialogueLine] = []
@export var end_lines: Array[DialogueLine] = []


static func from_dict(d: Dictionary) -> MissionData:
	var m := MissionData.new()
	m.id = str(d["id"])
	m.chapter = int(d.get("chapter", 0))
	m.title_key = str(d["title"])
	m.desc_key = str(d.get("desc", ""))
	m.goal = d.get("goal", {})
	var r: Dictionary = d.get("reward", {})
	m.reward_money = int(r.get("money", 0))
	m.reward_fans = int(r.get("fans", 0))
	m.reward_stars = int(r.get("stars", 0))
	m.start_lines = DialogueLine.list_from(d.get("start", []))
	m.end_lines = DialogueLine.list_from(d.get("end", []))
	return m


func title() -> String:
	return tr(title_key)


func description() -> String:
	return tr(desc_key)


func goal_type() -> String:
	return str(goal.get("type", ""))


## ¿Este suceso cuenta para la misión? (mismo tipo y mismos filtros)
func matches_event(kind: String, info: Dictionary) -> bool:
	if goal_type() != kind:
		return false
	for key in ["location", "job", "char", "style", "city", "story"]:
		if goal.has(key) and str(goal[key]) != str(info.get(key, "")):
			return false
	return true
