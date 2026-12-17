class_name Garment
extends Resource
## Cómo se dibuja una prenda o un peinado: forma, color y (opcional) color de detalle.
## La forma la entiende DollView ("long", "dress", "jeans", "heels", "suit"...).

@export var shape := ""
@export var color := Color.WHITE
@export var accent := Color(0, 0, 0, 0)


static func from_dict(d: Dictionary) -> Garment:
	var g := Garment.new()
	g.shape = str(d.get("shape", ""))
	g.color = Color(str(d.get("color", "#ffffff")))
	if d.has("accent"):
		g.accent = Color(str(d["accent"]))
	return g


func has_accent() -> bool:
	return accent.a > 0.0
