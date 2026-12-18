class_name Garment
extends Resource
## Cómo se dibuja una prenda o un peinado: forma, color y (opcional) color de detalle.
## La forma la entiende DollView ("long", "dress", "jeans", "heels", "suit"...).

@export var shape := ""
@export var color := Color.WHITE
@export var accent := Color(0, 0, 0, 0)
## Dibujo por capas de la Laura por piezas (art/doll/<pose>/<art>.png). "" = solo se dibuja a mano.
## Un peinado tiene dos capas: <art>_atras y <art>_adelante.
@export var art := ""


static func from_dict(d: Dictionary) -> Garment:
	var g := Garment.new()
	g.shape = str(d.get("shape", ""))
	g.color = Color(str(d.get("color", "#ffffff")))
	if d.has("accent"):
		g.accent = Color(str(d["accent"]))
	g.art = str(d.get("art", ""))
	return g


func has_accent() -> bool:
	return accent.a > 0.0
