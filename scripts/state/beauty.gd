class_name Beauty
extends StatePart
## Lo que se hizo en el salón de belleza: color de labios, sombra, rubor y tinte de pelo.
## "" = el de su cara (o el color original del peinado).

const KINDS := ["lips", "shadow", "blush", "hair"]

var colors := {}   # tipo -> "#rrggbb" o ""


func reset() -> void:
	colors = {}
	for k in KINDS:
		colors[k] = ""


func get_color(kind: String) -> String:
	return str(colors.get(kind, ""))


func set_color(kind: String, hex: String) -> void:
	colors[kind] = hex
	changed.emit()


## Cuánto cuesta un color en el salón y si se paga con estrellas.
static func price(kind: String, hex: String) -> Array:
	var info: Dictionary = Db.makeup.get(kind, {})
	if hex in info.get("stars", []):
		return [int(Db.makeup.get("star_price", 2)), true]
	return [int(info.get("price", 0)), false]


## Le pone el maquillaje (o lo que se prueba en `preview`) a un Look ya armado.
func apply_to(l: Look, preview: Dictionary = {}) -> void:
	var c := colors.duplicate()
	c.merge(preview, true)
	for k in KINDS:
		if str(c.get(k, "")) != "":
			l.salon[k] = true
	if str(c.get("lips", "")) != "":
		l.lips = Color(str(c["lips"]))
	if str(c.get("shadow", "")) != "":
		l.shadow = Color(Color(str(c["shadow"])), l.shadow.a)
	if str(c.get("blush", "")) != "":
		l.blush = Color(str(c["blush"]))
	var hair := l.garment("hair")
	if str(c.get("hair", "")) != "" and hair != null:
		hair = hair.duplicate()   # la prenda es de la base de datos: no se toca la original
		hair.color = Color(str(c["hair"]))
		l.garments["hair"] = hair


func save_into(d: Dictionary) -> void:
	d["beauty"] = colors.duplicate()


func load_from(d: Dictionary) -> void:
	var saved: Dictionary = d.get("beauty", {})
	for k in KINDS:
		colors[k] = str(saved.get(k, ""))
