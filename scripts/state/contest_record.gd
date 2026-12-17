class_name ContestRecord
extends StatePart
## Duelos de Estilo jugados y ganados, y qué tema toca hoy.

var won := 0
var entered := 0
var theme_index := 0


func reset() -> void:
	won = 0
	entered = 0
	theme_index = 0


func theme() -> ContestTheme:
	return Db.contest_themes[theme_index % Db.contest_themes.size()]


func add_result(res: ContestResult) -> void:
	entered += 1
	theme_index += 1
	if res.won:
		won += 1
	changed.emit()


func save_into(d: Dictionary) -> void:
	d["contests_won"] = won
	d["contests_entered"] = entered
	d["contest_theme"] = theme_index


func load_from(d: Dictionary) -> void:
	won = int(d.get("contests_won", 0))
	entered = int(d.get("contests_entered", 0))
	theme_index = int(d.get("contest_theme", 0))
