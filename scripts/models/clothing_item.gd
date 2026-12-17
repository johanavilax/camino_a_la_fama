class_name ClothingItem
extends Resource
## Una prenda de la tienda o del armario.

enum Currency { MONEY, STARS }

@export var id := ""
@export var slot := ""          # un id de config.json "slots" (top, dress, earrings...)
@export var name_key := ""
@export var style := ""         # casual, elegante, fiesta, playa, deportivo
@export var price := 0
@export var currency: Currency = Currency.MONEY
@export var garment: Garment
@export var exclusive := false   ## premio de evento: no se vende en la tienda


static func from_dict(d: Dictionary) -> ClothingItem:
	var it := ClothingItem.new()
	it.id = str(d["id"])
	it.slot = str(d["slot"])
	it.name_key = str(d["name"])
	it.style = str(d.get("style", ""))
	it.price = int(d.get("price", 0))
	it.currency = Currency.STARS if str(d.get("currency", "money")) == "stars" else Currency.MONEY
	it.garment = Garment.from_dict(d.get("garment", {}))
	it.exclusive = bool(d.get("exclusive", false))
	return it


func display_name() -> String:
	return tr(name_key)


func is_free() -> bool:
	return price == 0 and not exclusive


## Cuánto cuenta para el estilo: un vestido reemplaza dos prendas, así que vale 2.
func style_points() -> int:
	return 2 if slot == "dress" else 1
