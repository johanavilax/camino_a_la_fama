class_name HomeData
extends Priced
## Una casa que se puede comprar: su dibujo (art/home), su comodidad y dónde van los muebles.

@export var desc_key := ""
@export var art := ""
@export var comfort := 0
@export var fans := 0          ## fans que da mudarse por primera vez (todos lo ven en redes)
@export var spots := {}        ## hueco de mueble -> [x, y del piso, alto] en fracciones del cuarto


static func from_dict(d: Dictionary) -> HomeData:
	var h := HomeData.new()
	h._read_price(d)
	h.desc_key = str(d.get("desc", ""))
	h.art = str(d.get("art", ""))
	h.comfort = int(d.get("comfort", 0))
	h.fans = int(d.get("fans", 0))
	h.spots = d.get("spots", {})
	return h


func description() -> String:
	return tr(desc_key)


func texture_path() -> String:
	return "res://art/home/%s.png" % art
