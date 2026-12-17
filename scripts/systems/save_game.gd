class_name SaveGame
extends RefCounted
## Lee y escribe el archivo de guardado (JSON). No sabe qué hay dentro:
## GameState arma el diccionario con lo que guarda cada parte (scripts/state/).
## Es compatible con las partidas guardadas por versiones anteriores (mismas claves).

const VERSION := 11


static func write(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


## Devuelve el guardado, o {} si no hay o está dañado.
static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


static func erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
