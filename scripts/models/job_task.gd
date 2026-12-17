class_name JobTask
extends Resource
## Una parte de un trabajo: se completa tocando "taps" veces.

@export var name_key := ""
@export var taps := 1


static func make(key: String, amount: int) -> JobTask:
	var t := JobTask.new()
	t.name_key = key
	t.taps = amount
	return t


func display_name() -> String:
	return tr(name_key)
