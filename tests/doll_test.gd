extends Control
## Dibuja varias muñecas (looks de la tienda y personajes) en /tmp/dolls.png.

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#3a1a4d")
	bg.size = Vector2(1920, 1080)
	add_child(bg)
	var sets := [
		["hair_long_brown", "top_tshirt_white", "bottom_jeans_blue", "shoes_sneakers_white", "outer_denim_blue", "acc_watch_silver"],
		["hair_bob_blonde", "dress_red", "shoes_heels_gold", "acc_bag_pink", "acc_hoops_gold", "acc_choker_black"],
		["hair_bun_black", "gown_mermaid_red", "shoes_strappy_gold", "acc_pearls", "acc_studs_diamond", "outer_fur_white"],
		["hair_curly_red", "top_offshoulder_white", "bottom_shorts_denim", "shoes_sandals", "acc_hat_sun", "acc_tote_straw", "acc_bracelet_beads"],
		["hair_long_black", "top_corset_black", "bottom_wide_black", "shoes_platforms_black", "outer_leather_black", "acc_cateye_black", "acc_chain_belt"],
		["hair_pony_brown", "top_sweater_cream", "bottom_pleated_plaid", "shoes_kneeboots_black", "acc_beret_red", "acc_clutch_black", "acc_belt_black"],
		["hair_long_pink", "dress_slip_lilac", "shoes_flats_red", "outer_coat_camel", "acc_round_gold", "acc_tiara"],
		["hair_pony_blonde", "top_halter_turq", "bottom_cargo_sand", "shoes_sneakers_platform", "outer_track_pink", "acc_cap_white", "acc_watch_sport"],
		["hair_bob_silver", "dress_bodycon_hot", "shoes_kneeboots_white", "acc_bangles_gold", "acc_sunglasses_pink"],
		["hair_curly_black", "top_crop_gold", "bottom_pencil_red", "shoes_heels_red", "acc_earrings_gold", "acc_belt_gold"],
	]
	var looks: Array[Look] = []
	for s in sets:
		var items := {}
		for id in s:
			var it := Db.item(id)
			assert(it != null, id)
			items[it.slot] = it
		looks.append(Look.from_items(items))
	for id in ["marco", "leo", "nico", "julien"]:
		looks.append(Db.character(id).look)
	for i in looks.size():
		var d := DollView.create(looks[i], 230, 520, true)
		d.position = Vector2(10 + (i % 7) * 270, 10 + (i / 7) * 530)
		d.size = d.custom_minimum_size
		add_child(d)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/dolls.png")
	get_tree().quit()
