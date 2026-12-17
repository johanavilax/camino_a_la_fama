class_name Feed
extends StatePart
## Las redes sociales de la protagonista: sus publicaciones (las más nuevas primero),
## con "me gusta" y comentarios de fans. Los textos se guardan como claves (se traducen al mostrar).

var posts: Array[Dictionary] = []
var selfies := 0


func reset() -> void:
	posts.clear()
	selfies = 0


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


func load_from(d: Dictionary) -> void:
	posts.clear()
	for p in d.get("posts", []):
		if p is Dictionary:
			posts.append(p)
	selfies = int(d.get("selfies", 0))
