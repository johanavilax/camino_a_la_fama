extends Node
## Prueba automática: juega un poco y guarda capturas en /tmp/shots.
## Ejecutar: godot --path . res://tests/shot.tscn  (crea la carpeta /tmp/shots antes)

var app: App


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Clock.forced_period = "morning"   # así siempre está la misma gente en cada lugar
	for n in range(1, SaveSlots.COUNT + 1):
		SaveSlots.erase(n)
	app = load("res://scenes/main.tscn").instantiate()
	add_child(app)
	await _wait(10)
	await _shot("00_inicio")
	app.new_game(1)
	await _wait(5)
	await _shot("00b_crear")
	var creator := app.current as CreatorScreen
	creator._pick_face(2)
	creator._set_tab("hair")
	creator._pick_item(Db.item("hair_curly_red"))
	await _wait(5)
	await _shot("00c_peinado")
	creator._pick_face(0)
	creator._pick_item(Db.item("hair_long_brown"))
	creator._start()
	await _wait(10)
	await _shot("01_intro")
	for i in 6:
		_click_dialog()
		await _wait(3)
	await _close_all()
	await _shot("02_mapa")
	app.open_location("cafe")
	await _wait(5)
	await _shot("03_lugar")
	app.open_location("cafe", 3)
	await _wait(5)
	await _shot("03b_persona")
	# Historia entre personajes: Doña Rosa (café) -> Dex (estudio)
	var cafe := LocationScreen.new("cafe")
	var rosa_zone := 0
	var people := cafe.encounters()
	for i in people.size():
		if people[i].character and people[i].character.id == "rosa":
			rosa_zone = i
	app.open_location("cafe", rosa_zone)
	await _wait(5)
	await _shot("03c_historia")
	app.story.talk("rosa")
	await _wait(5)
	await _shot("03d_dialogo")
	await _close_all()
	print("historia cake paso=", GameState.sides.step_index(Db.side_story("cake")))
	app.go(StoryScreen.new())
	await _wait(5)
	await _shot("03e_historias")
	app.go(MapScreen.new())
	await _wait(5)
	await _shot("03f_mapa_historia")
	app.open_job("estudio_primera")
	await _wait(5)
	var job := app.current as JobScreen
	for i in 5:
		job._on_tap(0)
	job._on_tap(1)
	await _wait(5)
	await _shot("04_trabajo")
	await _minigame_shots(job)
	for t in 3:
		for i in 6:
			job._on_tap(t)
	await _wait(5)
	await _shot("05_completado")
	await _close_all()
	print("mision=", GameState.story.mission_index, " fans=", GameState.fame.fans)
	app.go(StoryScreen.new())
	await _wait(5)
	await _shot("05b_historia")
	GameState.energy.current = 50
	app.go(ContestScreen.new())
	await _wait(5)
	await _shot("05c_duelo")
	(app.current as ContestScreen)._play(0)
	await _wait(5)
	await _shot("05d_resultado")
	await _close_all()
	print("duelos ganados=", GameState.contests.won, "/", GameState.contests.entered)
	GameState.fame.money = 5000
	app.go(WardrobeScreen.new(true, "top"))
	await _wait(5)
	await _shot("06_tienda")
	var shop := app.current as WardrobeScreen
	for id in ["dress_red", "shoes_heels_gold", "acc_bag_pink", "hair_bob_blonde"]:
		shop._buy(id)
	app.go(WardrobeScreen.new(true, "earrings"))
	await _wait(5)
	await _shot("06b_tienda_accesorios")
	GameState.fame.money = 20000
	for id in ["acc_hoops_gold", "acc_choker_black", "outer_leather_black"]:
		(app.current as WardrobeScreen)._buy(id)
	app.go(WardrobeScreen.new(false, "outer"))
	await _wait(5)
	await _shot("07_armario")
	print("puesto=", GameState.wardrobe.outfit)
	GameState.fame.fans = 600
	GameState.fame.rank = 1
	app.open_location("club", 0)
	await _wait(5)
	await _shot("08_club")
	app.open_job("date_nico")
	await _wait(3)
	job = app.current as JobScreen
	for t in 3:
		for i in 6:
			job._on_tap(t)
	await _wait(5)
	await _shot("09_cita")
	await _close_all()
	app.go(DatesScreen.new())
	await _wait(5)
	await _shot("10_citas")
	app.go(ProfileScreen.new())
	await _wait(5)
	await _shot("11_perfil")
	print("fans=", GameState.fame.fans, " money=", GameState.fame.money, " aff=", GameState.relationships.affection, " outfit=", GameState.wardrobe.outfit)
	var gig_id: String = GameState.agenda.gigs[0].id
	app.open_job(gig_id)
	GameState.energy.current = 50
	job = app.current as JobScreen
	for t in 3:
		for i in 12:
			job._on_tap(t)
	await _wait(3)
	await _close_all()
	print("gigs=", GameState.agenda.gigs.size(), " first=", GameState.agenda.gigs[0].title(), " replaced=", GameState.agenda.gigs[0].id != gig_id)
	GameState.fame.rank = 5
	GameState.fame.fans = 160000
	GameState.fame.money = 100000
	app.go(TravelScreen.new())
	await _wait(5)
	await _shot("12_viajar")
	(app.current as TravelScreen)._travel("aurora")
	await _wait(5)
	await _close_all()
	app.go(MapScreen.new())
	await _wait(5)
	await _shot("13_aurora")
	app.go(RankingScreen.new())
	await _wait(5)
	await _shot("14_ranking")
	print("city=", GameState.current_city, " gigs city=", GameState.agenda.gigs[0].city_id)
	await _life_shots()
	app.main_menu()
	await _wait(5)
	await _shot("15_inicio_continuar")
	app.go(SlotsScreen.new())
	await _wait(5)
	await _shot("16_partidas")
	print("guardada=", SaveSlots.exists(1), " ultima=", Settings.last_slot)
	get_tree().quit()


## "Mi vida": regalo diario, casa, salón, mascotas, redes, evento y boda.
func _life_shots() -> void:
	GameState.fame.money = 300000
	GameState.fame.stars = 80
	app.go(LifeScreen.new())
	await _wait(5)
	await _shot("17_mi_vida")
	app.story.offer_daily()
	await _wait(5)
	await _shot("17b_regalo_diario")
	await _close_all()
	for id in ["sofa_pink", "rug_star", "plant_monstera", "lamp_star", "art_neon", "special_vanity"]:
		GameState.buy_decor(id)
	GameState.adopt_pet("pet_zeus")
	app.go(HomeScreen.new())
	await _wait(5)
	await _shot("18_casa")
	await _close_all()
	GameState.buy_home("home_penthouse")
	for id in ["sofa_velvet", "special_piano", "plant_palm", "art_mirror"]:
		GameState.buy_decor(id)
	app.go(HomeScreen.new())
	await _wait(5)
	await _close_all()
	await _shot("18b_penthouse")
	app.go(HomeScreen.new("move"))
	await _wait(5)
	await _shot("18c_mudarse")
	app.go(SalonScreen.new())
	await _wait(5)
	var salon := app.current as SalonScreen
	salon._try("#e0245e")
	await _wait(5)
	await _shot("19_salon")
	salon._buy()
	salon._set_kind("hair")
	salon._try("#ff6fa8")
	await _wait(5)
	await _shot("19b_salon_tinte")
	app.go(PetScreen.new())
	await _wait(5)
	await _close_all()
	await _shot("20_mascotas")
	GameState.energy.refill()
	app.go(FeedScreen.new())
	await _wait(3)
	(app.current as FeedScreen)._selfie()
	await _wait(5)
	await _close_all()
	await _shot("21_redes")
	for i in 3:
		GameState.record_event(GameState.events.current().goal)
	app.go(EventScreen.new())
	await _wait(5)
	await _shot("22_evento")
	GameState.relationships.affection["johan"] = 100
	app.go(DatesScreen.new())
	await _wait(5)
	await _shot("23_citas_noviazgo")
	(app.current as DatesScreen)._advance("johan")
	await _wait(8)
	await _shot("23b_novios")
	await _close_all()
	GameState.advance_romance("johan")
	GameState.buy_item("dress_wedding_white")
	(app.current as DatesScreen)._advance("johan")
	await _wait(8)
	await _shot("23c_boda")
	await _close_all()
	print("pareja=", GameState.relationships.partner, " etapa=", GameState.relationships.stage, " posts=", GameState.feed.posts.size())


## Un minijuego de cada tipo: se abre, se juega (aquí, a mano) y avanza la tarea al cerrar.
func _minigame_shots(job: JobScreen) -> void:
	var seen := {}
	for kind in MiniGame.KINDS:
		var game: MiniGame = null
		for i in job.job.tasks.size():
			if MiniGame.kind_for(job.job.tasks[i]) == kind:
				game = job.open_game(i)
				break
		if game == null:   # este trabajo no tiene ese minijuego: se muestra uno suelto
			game = MiniGame.create(kind)
			var g := game
			app.overlays.custom(func(dim: ColorRect) -> void:
				g.position = Vector2(530, 320)
				dim.add_child(g))
		await get_tree().create_timer(1.6).timeout
		await _shot("04b_minijuego_%s" % kind)
		if game is StarsGame:
			for c in game.get_children():
				if c is TextureButton:
					(game as StarsGame).catch_star(c)
		game.finish(MiniGame.MAX_SCORE)
		await get_tree().create_timer(1.3).timeout
		await _close_all()
		seen[kind] = true
	print("minijuegos=", seen.keys(), " progreso=", GameState.work.progress)


func _close_all() -> void:
	var guard := 0
	while app.overlays.get_child_count() > 0 and guard < 30:
		guard += 1
		var top = app.overlays.get_child(0)
		app.overlays.remove_child(top)
		if top is ColorRect:
			app.overlays.close(top)
		else:
			top.queue_free()
		await _wait(2)


func _click_dialog() -> void:
	if app.overlays.get_child_count() == 0:
		return
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	app.overlays.get_child(0).gui_input.emit(ev)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)
