extends Node
## Captura de las caras y tonos de piel de la Laura por piezas (Creador) en /tmp/shots/caras.png.
## Ejecutar: godot --path . res://tests/faces_test.tscn

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	var box := VBoxContainer.new()
	add_child(box)
	var row := HBoxContainer.new()
	box.add_child(row)
	var portraits := HBoxContainer.new()
	box.add_child(portraits)
	for i in Db.faces.size():
		var l := Look.from_dict({"male": false})
		for slot in ["hair", "top", "bottom", "shoes"]:
			var id := str(Db.creator.get(slot, [""])[0]) if Db.creator.has(slot) else ""
			if id != "":
				l.garments[slot] = Db.item(id).garment
		Db.faces[i].apply_to(l)
		if not LayeredFigure.can_draw(l):
			push_error("FALLO: la cara %s no se dibuja por capas" % Db.faces[i].id)
		row.add_child(DollView.create(l, 140, 300))
		portraits.add_child(DollView.create_portrait(l, 140, 170))
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/caras.png")
	print("faces_test: OK")
	get_tree().quit()
