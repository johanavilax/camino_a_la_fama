extends Node
## Cuadros de las animaciones de Laura en el Armario (reposo, vuelta al cambiar de ropa, saltito al tocarla)
## en /tmp/shots/anim/NNN.png. Ejecutar: godot --path . res://tests/anim_test.tscn

var app: App


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots/anim")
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
	GameState.fame.money = 50000000
	GameState.buy_item("dress_sequin_pink")
	app.go(WardrobeScreen.new(false, "dress"))
	await _wait(5)
	_close_all()
	var screen := app.current as WardrobeScreen
	var frame := 0
	frame = await _shots(frame, 30)          # reposo: respira, se balancea, el pelo se mece
	screen._equip("dress_sequin_pink")        # cambiar de ropa: da una vuelta
	frame = await _shots(frame, 16)
	(app.current as WardrobeScreen)._doll.cheer()   # tocarla: saltito
	frame = await _shots(frame, 14)
	var heard := [false]
	GameState.got_something.connect(func() -> void: heard[0] = true, CONNECT_ONE_SHOT)
	GameState.fame.add_rewards(500, 100)      # conseguir algo: Laura salta sola
	frame = await _shots(frame, 14)
	if not heard[0]:
		push_error("FALLO: ganar premios no avisó got_something")
	print("anim_test: OK (%d cuadros)" % frame)
	get_tree().quit()


func _shots(from: int, n: int) -> int:
	for i in n:
		await _wait(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/shots/anim/%03d.png" % (from + i))
	return from + n


func _close_all() -> void:
	for c in app.overlays.get_children():
		c.queue_free()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
