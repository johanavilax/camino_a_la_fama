class_name MiniGame
extends Control
## Un minijuego corto para avanzar una tarea (en vez de solo tocar).
## Cada partida gasta 1 de energía y avanza la tarea 1 + score pasos (score de 0 a 2):
## nunca se pierde, solo se gana más o menos.

signal finished(score: int)

const SIZE := Vector2(860, 440)
const MAX_SCORE := 2
const STANDARD_KINDS := ["timing", "stars", "memory", "rhythm", "hearts", "quiz"]
const KINDS := ["timing", "stars", "memory", "rhythm", "hearts", "quiz", "photo", "makeup"]
const ROMANTIC_KINDS := ["timing", "stars", "memory", "hearts", "quiz"]
## Cada minijuego tiene su música (audio/music/mini_<kind>.ogg) y su ritmo en pulsos por minuto:
## los juegos de ritmo y tiempo se mueven al compás de su pista.
const BPM := {"timing": 104.0, "stars": 128.0, "memory": 92.0, "rhythm": 120.0, "hearts": 84.0, "quiz": 110.0, "photo": 116.0, "makeup": 100.0}

var _done := false


## Qué minijuego tiene una tarea: siempre el mismo para la misma tarea.
static func kind_for(task: JobTask, romantic: bool = false) -> String:
	var task_hash := absi(hash(task.name_key))
	# Reserve one hash bucket for photography without shifting the existing assignments.
	if not romantic and task_hash % (STANDARD_KINDS.size() + 1) == STANDARD_KINDS.size():
		return "photo"
	if not romantic and task_hash % KINDS.size() == KINDS.size() - 1:
		return "makeup"
	var kinds := ROMANTIC_KINDS if romantic else STANDARD_KINDS
	return kinds[task_hash % kinds.size()]


static func create(kind: String) -> MiniGame:
	match kind:
		"stars":
			return StarsGame.new()
		"memory":
			return MemoryGame.new()
		"rhythm":
			return RhythmGame.new()
		"hearts":
			return HeartsGame.new()
		"quiz":
			return QuizGame.new()
		"photo":
			return PhotoGame.new()
		"makeup":
			return MakeupGame.new()
	return TimingGame.new()


## La pista de música del minijuego (para Sound.music).
static func track(kind: String) -> String:
	return "mini_" + kind


## Segundos por pulso de la música de ese minijuego.
static func beat(kind: String) -> float:
	return 60.0 / float(BPM.get(kind, 110.0))


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS


## Textos del minijuego en i18n/ui.csv: MINI_<KIND>_TITLE y MINI_<KIND>_HINT.
static func title_key(kind: String) -> String:
	return "MINI_%s_TITLE" % kind.to_upper()


static func hint_key(kind: String) -> String:
	return "MINI_%s_HINT" % kind.to_upper()


## Termina una sola vez, aunque se toque de más.
func finish(score: int) -> void:
	if _done:
		return
	_done = true
	finished.emit(clampi(score, 0, MAX_SCORE))
