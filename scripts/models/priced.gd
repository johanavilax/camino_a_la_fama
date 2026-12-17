class_name Priced
extends Resource
## Algo que se compra con dinero o con estrellas (casas, muebles, mascotas).

@export var id := ""
@export var name_key := ""
@export var price := 0
@export var in_stars := false
@export var min_rank := 0


func _read_price(d: Dictionary) -> void:
	id = str(d["id"])
	name_key = str(d.get("name", id.to_upper()))
	price = int(d.get("price", 0))
	in_stars = str(d.get("currency", "money")) == "stars"
	min_rank = int(d.get("min_rank", 0))


func display_name() -> String:
	return tr(name_key)


func is_free() -> bool:
	return price == 0
