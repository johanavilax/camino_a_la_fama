extends Control
## "Desfile" del elenco (prueba de siluetas): Laura y todos los personajes en fila,
## en color arriba y como silueta negra abajo. Guarda /tmp/cast.png y /tmp/cast_silhouette.png.

func _ready() -> void:
	var looks: Array[Look] = []
	var w := Wardrobe.new()
	w.reset()
	looks.append(w.look())
	for c in Db.characters:
		looks.append(c.look)
	for pass_i in 2:
		var holder := Control.new()
		holder.size = Vector2(1920, 1080)
		add_child(holder)
		var bg := ColorRect.new()
		bg.color = Color("#3a1a4d") if pass_i == 0 else Color.WHITE
		bg.size = holder.size
		holder.add_child(bg)
		for i in looks.size():
			var d := DollView.create(looks[i], 170, 470, false)
			d.position = Vector2(10 + (i % 11) * 172, 30 + (i / 11) * 520)
			d.size = d.custom_minimum_size
			if pass_i == 1:
				d.modulate = Color(0, 0, 0)       # silueta
			holder.add_child(d)
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/cast.png" if pass_i == 0 else "/tmp/cast_silhouette.png")
		holder.queue_free()
	# Primer plano grande (como se ven en el juego)
	var big := Control.new()
	big.size = Vector2(1920, 1080)
	add_child(big)
	var bg2 := ColorRect.new()
	bg2.color = Color("#3a1a4d")
	bg2.size = big.size
	big.add_child(bg2)
	var picks := [looks[0], Db.character("sienna").look, Db.character("vera").look, Db.character("leo").look, Db.character("adrian").look]
	for i in picks.size():
		var d := DollView.create(picks[i], 380, 1060, false)
		d.position = Vector2(10 + i * 380, 10)
		d.size = d.custom_minimum_size
		big.add_child(d)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/closeup.png")
	big.queue_free()
	# Caras de cerca
	var faces := Control.new()
	faces.size = Vector2(1920, 1080)
	add_child(faces)
	var bg3 := ColorRect.new()
	bg3.color = Color("#3a1a4d")
	bg3.size = faces.size
	faces.add_child(bg3)
	for i in 4:
		var d := DollView.create_portrait(picks[[0, 2, 3, 4][i]], 470, 540)
		d.position = Vector2(10 + i * 478, 10)
		d.size = d.custom_minimum_size
		faces.add_child(d)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/faces.png")
	get_tree().quit()
