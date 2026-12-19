extends Node
## Captura escenas por zona dentro de un lugar en /tmp/shots/zona_<lugar>_<n>.png.
## Ejecutar: godot --path . res://tests/zonas_test.tscn

const SHOTS := [["yate", 0], ["yate", 1], ["festival", 2], ["pasarela", 0]]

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
	for s in SHOTS:
		app.overlays.clear()
		app.open_location(str(s[0]), int(s[1]))
		await _wait(6)
		app.overlays.clear()
		await _wait(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/shots/zona_%s_%d.png" % s)
	print("zonas_test: OK")
	get_tree().quit()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
