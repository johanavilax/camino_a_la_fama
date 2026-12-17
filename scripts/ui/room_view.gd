class_name RoomView
extends Control
## El cuarto de la casa: el dibujo de la casa, los muebles puestos en sus lugares,
## la protagonista y su mascota. Los lugares vienen de HomeData.spots (fracciones del cuarto).

## Orden de dibujo: lo de la pared primero, luego el piso de atrás hacia adelante.
const DRAW_ORDER := ["art", "rug", "lamp", "plant", "sofa", "special"]
const ME_SPOT := [0.56, 0.98, 0.8]
const PET_SPOT := [0.69, 0.99, 0.22]


static func create(home: HomeData, placed: Dictionary, look: Look, pet: PetData, w: float, h: float) -> RoomView:
	var v := RoomView.new()
	v.custom_minimum_size = Vector2(w, h)
	v.clip_contents = true
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := UI.picture(UI.texture(home.texture_path()), w, h, true)
	v.add_child(bg)
	for slot in DRAW_ORDER:
		var it := Db.decor_item(str(placed.get(slot, "")))
		if it and home.spots.has(slot):
			v._put(UI.texture(it.texture_path()), home.spots[slot], w, h)
	if look:
		var me := PersonArt.full(GameState.art_id(), look, ME_SPOT[2] * h * 200.0 / 440.0, ME_SPOT[2] * h)
		me.position = Vector2(ME_SPOT[0] * w - me.custom_minimum_size.x / 2, ME_SPOT[1] * h - me.custom_minimum_size.y)
		me.size = me.custom_minimum_size
		v.add_child(me)
	if pet:
		v._put(UI.texture(pet.texture_path()), PET_SPOT, w, h)
	return v


## Pone una imagen parada en un punto: [x, y del piso, alto], todo en fracciones.
func _put(tex: Texture2D, spot: Array, w: float, h: float) -> void:
	if tex == null:
		return
	var ph := float(spot[2]) * h
	var pw := ph * tex.get_width() / float(tex.get_height())
	var r := UI.picture(tex, pw, ph)
	r.position = Vector2(float(spot[0]) * w - pw / 2, float(spot[1]) * h - ph)
	r.size = Vector2(pw, ph)
	add_child(r)
