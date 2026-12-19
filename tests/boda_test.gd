extends Node
## Captura de la elección del traje de Johan antes de la boda en /tmp/shots/boda_traje.png.
## Ejecutar: godot --path . res://tests/boda_test.tscn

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
	app.overlays.clear()
	var r := GameState.relationships
	r.affection["johan"] = 100
	r.partner = "johan"
	r.stage = Relationships.Stage.ENGAGED
	GameState.fame.money = 1000000
	GameState.wardrobe.add(Wardrobe.BRIDE_ITEM)
	GameState.wardrobe.equip(Wardrobe.BRIDE_ITEM)
	var screen := DatesScreen.new()
	app.go(screen)
	await _wait(4)
	screen._advance("johan")
	await _wait(8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/boda_traje.png")
	print("boda_test: OK")
	get_tree().quit()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
