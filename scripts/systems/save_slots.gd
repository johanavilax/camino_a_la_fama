class_name SaveSlots
extends RefCounted
## Los espacios de partidas guardadas (user://save_1.json ... save_3.json).
## Cada espacio es una historia distinta. Aquí solo se leen resúmenes para el menú;
## la partida en sí la carga GameState.

const COUNT := 3
const LEGACY_PATH := "user://save.json"   # versiones anteriores tenían una sola partida


static func path(slot: int) -> String:
	return "user://save_%d.json" % slot


static func exists(slot: int) -> bool:
	return FileAccess.file_exists(path(slot))


## Lo guardado en un espacio ({} si está libre).
static func read(slot: int) -> Dictionary:
	return SaveGame.read(path(slot))


static func erase(slot: int) -> void:
	SaveGame.erase(path(slot))


static func first_free() -> int:
	for i in range(1, COUNT + 1):
		if not exists(i):
			return i
	return 0


## La partida vieja (de antes de los espacios) pasa al espacio 1.
static func migrate_legacy() -> void:
	if FileAccess.file_exists(LEGACY_PATH) and not exists(1):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(LEGACY_PATH), ProjectSettings.globalize_path(path(1)))
		Settings.set_last_slot(1)


## Cómo se ve la protagonista de un espacio (para el menú).
static func look_of(d: Dictionary) -> Look:
	return _wardrobe_of(d).look()


## El dibujo de la protagonista de esa partida (según su ropa).
static func art_of(d: Dictionary) -> String:
	return _wardrobe_of(d).art_id()


static func _wardrobe_of(d: Dictionary) -> Wardrobe:
	var w := Wardrobe.new()
	w.reset()
	w.load_from(d)
	return w


## "15/12 10:34" en la hora del teléfono.
static func saved_text(d: Dictionary) -> String:
	var t := int(d.get("saved_at", 0))
	if t == 0:
		return ""
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var dt := Time.get_datetime_dict_from_unix_time(t + bias)
	return "%02d/%02d %02d:%02d" % [dt["day"], dt["month"], dt["hour"], dt["minute"]]
