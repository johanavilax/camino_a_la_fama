class_name Energy
extends StatePart
## La energía de la protagonista: se gasta al trabajar y se recarga sola con el tiempo.

signal filled   ## se llenó sola (para el aviso "tu energía está llena")


const MAX := 50
const REGEN_SECONDS := 288   ## 50 de energía en 4 horas, como en los juegos del género

var current := MAX
var last_regen := 0
var unlimited := false   ## perfil "testing": jugar sin gastar energía (no se guarda)


func reset() -> void:
	current = MAX
	last_regen = Clock.now()


## Suma la energía que se recargó desde la última vez. Devuelve true si cambió.
func regen() -> bool:
	var t := Clock.now()
	if current >= MAX:
		last_regen = t
		return false
	var gained: int = (t - last_regen) / REGEN_SECONDS
	if gained <= 0:
		return false
	current = mini(MAX, current + gained)
	last_regen += gained * REGEN_SECONDS
	if current >= MAX:
		last_regen = t
		filled.emit()
	changed.emit()
	return true


func seconds_to_next() -> int:
	if current >= MAX:
		return 0
	return maxi(0, REGEN_SECONDS - (Clock.now() - last_regen))


func spend(amount: int) -> bool:
	if unlimited:
		return true
	if current < amount:
		return false
	if current >= MAX:
		last_regen = Clock.now()
	current -= amount
	changed.emit()
	return true


func add(amount: int) -> void:
	current = mini(MAX, current + amount)
	changed.emit()


func refill() -> void:
	current = MAX
	last_regen = Clock.now()
	changed.emit()


func save_into(d: Dictionary) -> void:
	d["energy"] = current
	d["last_regen"] = last_regen


func load_from(d: Dictionary) -> void:
	current = int(d.get("energy", current))
	last_regen = int(d.get("last_regen", Clock.now()))
