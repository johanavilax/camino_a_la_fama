extends Node
## Capturas del Armario con la Laura por piezas en /tmp/shots/armario_*.png.
## Ejecutar: godot --path . res://tests/armario_test.tscn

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
	GameState.fame.money = 50000000
	GameState.fame.stars = 10000
	for id in ["shoes_heels_red", "dress_navy", "dress_sequin_pink", "gown_red_gold", "top_tank_coral", "top_crop_black",
			"top_sweater_cream", "top_offshoulder_white", "top_tshirt_sport", "bottom_shorts_denim", "bottom_leggings",
			"bottom_skirt_white", "bottom_pleated_pink", "bottom_cargo_olive", "shoes_sandals", "shoes_heels_black", "gown_black", "top_corset_black", "bottom_wide_white",
			"shoes_strappy_gold", "dress_bodycon_hot", "shoes_kneeboots_black",
			"dress_wedding_white", "acc_tiara", "acc_pearls", "gown_mermaid_red", "acc_earrings_pearl", "acc_clutch_silver",
			"top_jacket_pink", "acc_bag_pink", "acc_sunglasses_pink", "top_corset_pink", "bottom_pencil_red", "shoes_platforms_pink",
			"outer_leather_wine", "acc_hoops_gold", "acc_hat_sun", "acc_tote_straw", "acc_belt_gold",
			"hair_bob_blonde", "hair_curly_red", "hair_long_brown"]:
		GameState.buy_item(id)
	var looks := [
		["1_casual", ["top_tshirt_white", "bottom_jeans_blue", "shoes_heels_red"], "top"],
		["2_rosa", ["dress_sequin_pink"], "dress"],
		["3_azul", ["dress_navy"], "dress"],
		["4_rojo", ["gown_red_gold"], "dress"],
		["5_inicio", ["shoes_sneakers_white"], "shoes"],
		["6_sueter_falda", ["top_sweater_cream", "bottom_pleated_pink", "shoes_heels_black"], "bottom"],
		["7_crop_cargo", ["top_crop_black", "bottom_cargo_olive", "shoes_sneakers_white"], "top"],
		["7b_corset_palazzo", ["top_corset_black", "bottom_wide_white", "shoes_strappy_gold"], "bottom"],
		["7c_fucsia_botas", ["dress_bodycon_hot", "shoes_kneeboots_black"], "dress"],
		["9_novia", ["dress_wedding_white", "acc_tiara", "acc_pearls", "shoes_heels_red"], "dress"],
		["9b_sirena", ["gown_mermaid_red", "acc_earrings_pearl", "acc_clutch_silver"], "dress"],
		["9c_blazer", ["top_corset_pink", "bottom_pencil_red", "shoes_platforms_pink", "top_jacket_pink",
				"acc_bag_pink", "acc_sunglasses_pink", "acc_belt_gold"], "outer"],
		["9d_cuero", ["top_tshirt_white", "bottom_jeans_blue", "outer_leather_wine", "acc_hoops_gold",
				"acc_hat_sun", "acc_tote_straw"], "outer"],
		["9e_bob", ["hair_bob_blonde", "top_jacket_pink", "top_corset_pink", "bottom_pencil_red"], "hair"],
		["9f_rizos", ["hair_curly_red", "dress_navy"], "hair"],
	]
	for l in looks:
		for slot in Db.slots:  # sin chaquetas ni accesorios del look anterior
			if slot.optional:
				GameState.wardrobe.outfit[slot.id] = ""
		for id in l[1]:
			if GameState.wardrobe.is_owned(id) and not GameState.wardrobe.is_worn(id):
				GameState.wardrobe.equip(id)
		app.go(WardrobeScreen.new(false, l[2]))
		await _wait(5)
		_close_all()
		await _wait(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/shots/armario_%s.png" % l[0])
	GameState.wardrobe.equip("hair_long_brown")
	GameState.wardrobe.equip("top_tank_coral")
	GameState.wardrobe.equip("bottom_shorts_denim")
	GameState.wardrobe.equip("shoes_sandals")
	app.open_location("cafe")
	await _wait(5)
	_close_all()
	await _wait(2)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/armario_8_ciudad.png")
	GameState.relationships.reset()
	GameState.relationships.meet("marco")
	GameState.story.mission_index = 0
	app.go(DatesScreen.new())
	await _wait(5)
	_close_all()
	await _wait(2)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/armario_10_citas.png")
	print("armario_test: OK")
	get_tree().quit()


func _close_all() -> void:
	for c in app.overlays.get_children():
		c.queue_free()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
