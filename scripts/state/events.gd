class_name Events
extends StatePart
## El evento de la semana: cada lunes empieza otro (rotan los de data/life.json).
## Cuenta lo que pide (trabajos, duelos ganados, citas, selfies...) y guarda qué premios se recogieron.

var week := -1        ## semana (Clock.week) a la que pertenece el progreso
var progress := 0
var claimed := 0      ## cuántas etapas ya se cobraron


func reset() -> void:
	week = Clock.week()
	progress = 0
	claimed = 0


## El evento de esta semana.
func current() -> EventData:
	if Db.events.is_empty():
		return null
	return Db.events[posmod(Clock.week(), Db.events.size())]


## Si cambió la semana, empieza de cero.
func _roll() -> void:
	if week != Clock.week():
		week = Clock.week()
		progress = 0
		claimed = 0


func value() -> int:
	_roll()
	return progress


func record(kind: String) -> void:
	_roll()
	var e := current()
	if e and e.goal == kind and progress < e.target():
		progress += 1
		changed.emit()


## Etapas que ya se pueden cobrar y no se cobraron.
func ready_count() -> int:
	var e := current()
	if e == null:
		return 0
	var n := 0
	for s in e.steps:
		if value() >= s:
			n += 1
	return n - claimed


## Cobra la siguiente etapa. Devuelve su premio, o {} si no hay.
func claim_next() -> Dictionary:
	if ready_count() <= 0:
		return {}
	var r: Dictionary = current().rewards[claimed]
	claimed += 1
	changed.emit()
	return r


func save_into(d: Dictionary) -> void:
	d["event_week"] = week
	d["event_progress"] = progress
	d["event_claimed"] = claimed


func load_from(d: Dictionary) -> void:
	week = int(d.get("event_week", Clock.week()))
	progress = int(d.get("event_progress", 0))
	claimed = int(d.get("event_claimed", 0))
	_roll()
