class_name RoomView
extends Control
## El cuarto de la casa: el dibujo de la casa, los muebles puestos en sus lugares,
## la protagonista y su mascota. Los lugares vienen de HomeData.spots (fracciones del cuarto).

## Orden de dibujo: lo de la pared primero, luego el piso de atrás hacia adelante.
const DRAW_ORDER := ["art", "rug", "lamp", "plant", "sofa", "special"]
const ME_SPOT := [0.56, 0.98, 0.8]
const PET_SPOT := [0.69, 0.99, 0.22]

var _room_w := 0.0
var _room_h := 0.0
var _drag_slot := ""


static func create(home: HomeData, placed: Dictionary, placed_pos: Dictionary, look: Look, pet: PetData, w: float, h: float) -> RoomView:
	var v := RoomView.new()
	v.custom_minimum_size = Vector2(w, h)
	v.clip_contents = true
	v._room_w = w
	v._room_h = h
	v.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := UI.picture(UI.texture(home.texture_path()), w, h, true)
	v.add_child(bg)
	for slot in DRAW_ORDER:
		var it := Db.decor_item(str(placed.get(slot, "")))
		if it and home.spots.has(slot):
			var default_pos: Array = home.spots[slot]
			var pos: Array = placed_pos.get(slot, default_pos)
			if pos.size() != 3:
				pos = default_pos
			v._put_movable(UI.texture(it.texture_path()), pos, slot)
	if look:
		var me := PersonArt.full(GameState.art_id(), look, ME_SPOT[2] * h * 200.0 / 440.0, ME_SPOT[2] * h)
		me.add_to_group(Fx.PLAYER_GROUP)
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


func _put_movable(tex: Texture2D, spot: Array, slot: String) -> void:
	if tex == null:
		return
	var ph := float(spot[2]) * _room_h
	var pw := ph * tex.get_width() / float(tex.get_height())
	var r := UI.picture(tex, pw, ph)
	r.position = Vector2(float(spot[0]) * _room_w - pw / 2, float(spot[1]) * _room_h - ph)
	r.size = Vector2(pw, ph)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.add_to_group(Screen.SCROLL_GESTURE_CAPTURE_GROUP)
	r.gui_input.connect(_drag_decor.bind(slot, r))
	add_child(r)


func _drag_decor(slot: String, decor: TextureRect, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_drag_slot = slot if mouse_event.pressed else ""
			if not mouse_event.pressed:
				_save_decor_position(slot, decor)
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		_drag_slot = slot if touch_event.pressed else ""
		if not touch_event.pressed:
			_save_decor_position(slot, decor)
	elif event is InputEventScreenDrag and _drag_slot == slot:
		var drag := event as InputEventScreenDrag
		decor.position += drag.relative
		var half_w := decor.size.x / 2.0
		var bottom := clampf(decor.position.y + decor.size.y, decor.size.y, _room_h)
		var center_x := clampf(decor.position.x + half_w, half_w, _room_w - half_w)
		decor.position = Vector2(center_x - half_w, bottom - decor.size.y)
	elif event is InputEventMouseMotion and _drag_slot == slot:
		var motion := event as InputEventMouseMotion
		if not (motion.button_mask & MOUSE_BUTTON_MASK_LEFT):
			_save_decor_position(slot, decor)
			_drag_slot = ""
			return
		decor.position += motion.relative
		var half_w := decor.size.x / 2.0
		var bottom := clampf(decor.position.y + decor.size.y, decor.size.y, _room_h)
		var center_x := clampf(decor.position.x + half_w, half_w, _room_w - half_w)
		decor.position = Vector2(center_x - half_w, bottom - decor.size.y)


func _save_decor_position(slot: String, decor: TextureRect) -> void:
	if not is_instance_valid(decor):
		return
	var center_x := decor.position.x + decor.size.x / 2.0
	var floor_y := decor.position.y + decor.size.y
	GameState.home.set_placed_pos(slot, [center_x / _room_w, floor_y / _room_h, decor.size.y / _room_h])
