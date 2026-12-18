extends Node
## Ajustes del teléfono, no de la partida (autoload "Settings"): música, sonidos y
## cuál fue la última partida jugada. Se guardan en user://settings.cfg.

signal changed

const PATH := "user://settings.cfg"

var music_on := true
var sfx_on := true
var last_slot := 0     # 0 = ninguna
var tutorial_done := false


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		music_on = bool(cfg.get_value("audio", "music", true))
		sfx_on = bool(cfg.get_value("audio", "sfx", true))
		last_slot = int(cfg.get_value("game", "last_slot", 0))
		tutorial_done = bool(cfg.get_value("game", "tutorial_done", false))


func set_music(on: bool) -> void:
	music_on = on
	_save()


func set_sfx(on: bool) -> void:
	sfx_on = on
	_save()


func set_last_slot(slot: int) -> void:
	last_slot = slot
	_save()


func set_tutorial_done(done: bool) -> void:
	tutorial_done = done
	_save()


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_on)
	cfg.set_value("audio", "sfx", sfx_on)
	cfg.set_value("game", "last_slot", last_slot)
	cfg.set_value("game", "tutorial_done", tutorial_done)
	cfg.save(PATH)
	changed.emit()
