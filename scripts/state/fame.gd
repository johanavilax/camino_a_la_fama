class_name Fame
extends StatePart
## Dinero, estrellas, fans y rango. Avisa cuando se sube de rango.

signal rank_reached(rank: int)
signal rewarded   ## ganaste dinero, fans o estrellas

const RANK_UP_STARS := 3

var money := 500
var stars := 5
var fans := 0
var rank := 0


func reset() -> void:
	money = 500
	stars = 5
	fans = 0
	rank = 0


## Suma premios y devuelve cuántos rangos se subieron.
func add_rewards(add_money: int, add_fans: int, add_stars: int = 0) -> int:
	money += add_money
	fans += add_fans
	stars += add_stars
	var gained := 0
	while rank < Db.ranks.size() - 1 and fans >= Db.ranks[rank + 1].fans:
		rank += 1
		gained += 1
		stars += RANK_UP_STARS
		rank_reached.emit(rank)
	changed.emit()
	if add_money > 0 or add_fans > 0 or add_stars > 0:
		rewarded.emit()
	return gained


func spend_money(amount: int) -> bool:
	if money < amount:
		return false
	money -= amount
	changed.emit()
	return true


func spend_stars(amount: int) -> bool:
	if stars < amount:
		return false
	stars -= amount
	changed.emit()
	return true


func rank_name(r: int = -1) -> String:
	if r < 0:
		r = rank
	return Db.ranks[clampi(r, 0, Db.ranks.size() - 1)].display_name()


func rank_floor() -> int:
	return Db.ranks[rank].fans


## Fans para el siguiente rango, o -1 si ya estás en el último.
func next_rank_fans() -> int:
	if rank >= Db.ranks.size() - 1:
		return -1
	return Db.ranks[rank + 1].fans


## Lista ordenada de {"name", "fans", "me"}.
func ranking(player_name: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for c in Db.celebrities:
		list.append({"name": c.display_name(), "fans": c.fans, "me": false})
	list.append({"name": player_name, "fans": fans, "me": true})
	list.sort_custom(func(a, b): return a["fans"] > b["fans"])
	return list


func ranking_position() -> int:
	var pos := 1
	for c in Db.celebrities:
		if c.fans > fans:
			pos += 1
	return pos


func save_into(d: Dictionary) -> void:
	d["money"] = money
	d["stars"] = stars
	d["fans"] = fans
	d["rank"] = rank


func load_from(d: Dictionary) -> void:
	money = int(d.get("money", money))
	stars = int(d.get("stars", stars))
	fans = int(d.get("fans", fans))
	rank = clampi(int(d.get("rank", rank)), 0, Db.ranks.size() - 1)
