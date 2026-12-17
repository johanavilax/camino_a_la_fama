class_name SlotData
extends Resource
## Un hueco del cuerpo donde va una prenda ("top", "shoes", "earrings"...).
## Los huecos se juntan en grupos para las pestañas del armario (Ropa, Zapatos, Accesorios...).

@export var id := ""
@export var name_key := ""
@export var group := ""
@export var optional := false   ## se puede quitar (accesorios, chaquetas, vestidos)


static func from_dict(d: Dictionary) -> SlotData:
	var s := SlotData.new()
	s.id = str(d["id"])
	s.name_key = str(d["name"])
	s.group = str(d.get("group", s.id))
	s.optional = bool(d.get("optional", false))
	return s


func display_name() -> String:
	return tr(name_key)
