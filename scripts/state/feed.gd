class_name Feed
extends StatePart
## Las redes sociales de la protagonista: sus publicaciones (las más nuevas primero),
## con "me gusta" y comentarios de fans. Los textos se guardan como claves (se traducen al mostrar).

const FAN_GROWTH_SECONDS := 300

var posts: Array[Dictionary] = []
var selfies := 0
var pending_fans_total := 0
var pending_fans_awarded := 0
var pending_fans_elapsed := 0


func reset() -> void:
	posts.clear()
	selfies = 0
	_clear_fan_growth()


func can_post_selfie() -> bool:
	return pending_fans_total == 0


func pending_fans_remaining() -> int:
	return maxi(0, pending_fans_total - pending_fans_awarded)


func fan_growth_seconds_elapsed() -> int:
	return pending_fans_elapsed


func fan_growth_seconds_remaining() -> int:
	return maxi(0, FAN_GROWTH_SECONDS - pending_fans_elapsed)


func start_fan_growth(amount: int) -> bool:
	if not can_post_selfie() or amount <= 0:
		return false
	pending_fans_total = amount
	pending_fans_awarded = 0
	pending_fans_elapsed = 0
	changed.emit()
	return true


func advance_fan_growth() -> int:
	if can_post_selfie():
		return 0
	pending_fans_elapsed = mini(pending_fans_elapsed + 1, FAN_GROWTH_SECONDS)
	var earned_total := floori(float(pending_fans_total) * pending_fans_elapsed / FAN_GROWTH_SECONDS)
	var earned_now := earned_total - pending_fans_awarded
	pending_fans_awarded = earned_total
	if pending_fans_elapsed >= FAN_GROWTH_SECONDS:
		_clear_fan_growth()
	changed.emit()
	return earned_now


func _clear_fan_growth() -> void:
	pending_fans_total = 0
	pending_fans_awarded = 0
	pending_fans_elapsed = 0


## kind: selfie, job, date, contest, travel, home, pet, romance.
## args: claves de texto que se meten en el texto de la publicación.
## bg: fondo de la foto (art/bg o art/home); who: id de alguien que sale en la foto.
func add(kind: String, text_key: String, args: Array, bg: String, fans: int, who: String = "") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%s" % [Clock.now(), posts.size() + selfies, text_key])
	var post := {"kind": kind, "text": text_key, "args": args, "bg": bg, "who": who, "t": Clock.now(),
		"likes": int(maxf(12, fans * rng.randf_range(0.03, 0.09))) + rng.randi_range(0, 40),
		"comments": _comments(kind, rng)}
	posts.push_front(post)
	var limit := int(Db.feed.get("max_posts", 40))
	while posts.size() > limit:
		posts.pop_back()
	if kind == "selfie":
		selfies += 1
	changed.emit()
	return post


## 2 o 3 comentarios: uno sobre lo que pasó y alguno general. [[fan, clave], ...]
static func _comments(kind: String, rng: RandomNumberGenerator) -> Array:
	var fans: Array = Db.feed.get("fans", ["fan"])
	var counts: Dictionary = Db.feed.get("comments", {})
	var out := []
	var used := {}
	var n := rng.randi_range(2, 3)
	for i in n:
		var pool := kind if i == 0 and counts.has(kind) else "any"
		var key := "FEED_C_%s_%d" % [pool.to_upper(), rng.randi_range(1, int(counts.get(pool, 1)))]
		if used.has(key):
			continue
		used[key] = true
		out.append([str(fans[rng.randi() % fans.size()]), key])
	return out


## El estilo que está de moda hoy (las selfies con ese estilo dan más fans).
static func trend_style() -> String:
	var styles := Db.style_keys.keys()
	styles.sort()
	return str(styles[posmod(Clock.day(), styles.size())]) if not styles.is_empty() else ""


func save_into(d: Dictionary) -> void:
	d["posts"] = posts.duplicate(true)
	d["selfies"] = selfies
	d["pending_fans_total"] = pending_fans_total
	d["pending_fans_awarded"] = pending_fans_awarded
	d["pending_fans_elapsed"] = pending_fans_elapsed


func load_from(d: Dictionary) -> void:
	posts.clear()
	for p in d.get("posts", []):
		if p is Dictionary:
			posts.append(p)
	selfies = int(d.get("selfies", 0))
	pending_fans_total = maxi(0, int(d.get("pending_fans_total", 0)))
	pending_fans_awarded = clampi(int(d.get("pending_fans_awarded", 0)), 0, pending_fans_total)
	pending_fans_elapsed = clampi(int(d.get("pending_fans_elapsed", 0)), 0, FAN_GROWTH_SECONDS)
	if pending_fans_total == 0 or pending_fans_awarded >= pending_fans_total or pending_fans_elapsed >= FAN_GROWTH_SECONDS:
		_clear_fan_growth()
