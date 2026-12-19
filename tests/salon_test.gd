extends Node
## Capturas del salón con la Laura por piezas: natural y con labios, sombra, rubor y tinte.
## Guarda /tmp/shots/salon_*.png. Ejecutar: godot --path . res://tests/salon_test.tscn

var app: App


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	for n in range(1, SaveSlots.COUNT + 1):
		SaveSlots.erase(n)
	app = load("res://scenes/main.tscn").instantiate()
	add_child(app)
	await _wait(5)
	app.new_game(1)
	await _wait(3)
	(app.current as CreatorScreen)._start()
	await _wait(5)
	_close_all()
	var shots := [["0_natural", "lips", ""], ["1_labios", "lips", "#ff6fa8"], ["2_sombra", "shadow", "#8a5cd8"],
		["3_rubor", "blush", "#ff6680"], ["4_pelo", "hair", "#e2c27a"]]
	var look := GameState.look({}, {"lips": "#ff6fa8"})
	if not look.salon.has("lips"):
		push_error("FALLO: el salón no marca los labios en el Look")
	for s in shots:
		var screen := SalonScreen.new()
		screen.kind = s[1]
		app.go(screen)
		await _wait(3)
		if s[2] != "":
			screen._try(s[2])
		await _wait(4)
		_close_all()
		await _wait(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/shots/salon_%s.png" % s[0])
	print("salon_test: OK")
	get_tree().quit()


func _close_all() -> void:
	for c in app.overlays.get_children():
		c.queue_free()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
