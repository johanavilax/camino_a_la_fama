class_name Daily
extends StatePart
## Regalo diario: un premio por día que entras. Si entras días seguidos, la racha
## avanza por los 7 premios (el 7.º es el mejor) y vuelve a empezar.
## Si te saltas un día, la racha vuelve al día 1.

var last_day := -1   ## día (Clock.day) del último regalo recogido
var streak := 0      ## regalos seguidos recogidos


func reset() -> void:
	last_day = -1
	streak = 0


func can_claim() -> bool:
	return last_day != Clock.day()


## Qué regalo toca hoy (0..6). Ya recogido hoy: el que se recogió.
func today_index() -> int:
	var n := maxi(1, Db.daily_rewards.size())
	if last_day == Clock.day():
		return posmod(streak - 1, n)
	if last_day == Clock.day() - 1:
		return posmod(streak, n)
	return 0


func today_reward() -> Dictionary:
	return Db.daily_rewards[today_index()] if not Db.daily_rewards.is_empty() else {}


## Marca el regalo de hoy como recogido y lo devuelve ({} si ya se recogió).
func claim() -> Dictionary:
	if not can_claim():
		return {}
	var reward := today_reward()
	streak = streak + 1 if last_day == Clock.day() - 1 else 1
	last_day = Clock.day()
	changed.emit()
	return reward


func save_into(d: Dictionary) -> void:
	d["daily_last"] = last_day
	d["daily_streak"] = streak


func load_from(d: Dictionary) -> void:
	last_day = int(d.get("daily_last", -1))
	streak = int(d.get("daily_streak", 0))
