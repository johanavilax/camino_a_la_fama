extends Node
## Pruebas rápidas de las reglas de la partida (sin pantallas).
## Ejecutar: godot --headless --path . res://tests/state_test.tscn

var failures := 0


func _ready() -> void:
	GameState.save_path = "user://test_save.json"   # no tocar la partida de verdad
	GameState.reset_game()
	_test_energy()
	_test_chapter_lock()
	_test_shop_and_style()
	_test_job_flow()
	_test_rank_up_refills_energy()
	_test_rank_progression_balance()
	_test_side_story()
	_test_story_mission_changes()
	_test_characters_follow_story()
	_test_daily()
	_test_pet_unlock_progression()
	_test_home_and_pets()
	_test_salon()
	_test_feed_and_event()
	_test_romance()
	_test_person_art()
	_test_minigames()
	_test_location_scenes()
	_test_wardrobe_layer_art()
	_test_coffee_limit()
	_test_met()
	_test_salon_marks()
	_test_groom_suit()
	_test_face_bodies()
	_test_save_round_trip()
	SaveGame.erase(GameState.save_path)
	print("state_test: ", "OK" if failures == 0 else "%d fallos" % failures)
	get_tree().quit(failures)


func check(cond: bool, what: String) -> void:
	if not cond:
		failures += 1
		push_error("FALLO: " + what)


func _test_rank_progression_balance() -> void:
	for rank in range(Db.ranks.size() - 1):
		var job_fans: Array[int] = []
		for job in Db.jobs:
			if job.min_rank == rank and not job.is_date() and not job.is_gig:
				job_fans.append(job.fans)
		job_fans.sort()
		if job_fans.is_empty():
			check(false, "hay trabajos disponibles para el rango %d" % rank)
			continue

		var middle := job_fans.size() / 2
		var median_fans := float(job_fans[middle])
		if job_fans.size() % 2 == 0:
			median_fans = (float(job_fans[middle - 1]) + median_fans) / 2.0
		var required_fans := Db.ranks[rank + 1].fans - Db.ranks[rank].fans
		check(float(required_fans) / median_fans <= 9.0,
			"el siguiente rango se alcanza en un máximo de 9 trabajos medianos (rango %d)" % rank)


func _test_energy() -> void:
	var e := Energy.new()
	e.reset()
	check(e.spend(10) and e.current == Energy.MAX - 10, "gastar energía")
	check(not e.spend(999), "no gastar más de la que hay")
	Clock.offset = Energy.REGEN_SECONDS * 3
	e.regen()
	Clock.offset = 0
	check(e.current == Energy.MAX - 7, "recarga con el tiempo")
	var filled_count := [0]
	e.filled.connect(func() -> void: filled_count[0] += 1)
	e.current = Energy.MAX - 1
	e.last_regen = Clock.now()
	Clock.offset = Energy.REGEN_SECONDS
	e.regen()
	check(e.current == Energy.MAX and filled_count[0] == 1, "avisa al llenarse la energía")
	e.regen()
	check(filled_count[0] == 1, "no repite el aviso al estar llena")
	Clock.offset = 0


func _test_shop_and_style() -> void:
	var item: ClothingItem = null
	for it in Db.items:
		if not it.is_free() and it.currency == ClothingItem.Currency.MONEY and it.price <= GameState.fame.money:
			item = it
			break
	var money_before := GameState.fame.money
	check(GameState.buy_item(item.id) == GameState.BuyResult.OK, "comprar prenda")
	check(GameState.fame.money == money_before - item.price, "cobra la prenda")
	check(GameState.wardrobe.is_worn(item.id), "se pone lo que compra")
	check(GameState.wardrobe.style_matches(item.style) >= 1, "cuenta para el estilo")


func _test_job_flow() -> void:
	var job: JobData = Db.jobs[0]
	GameState.start_job(job.id)
	var result := GameState.TapResult.PROGRESS
	for i in job.tasks.size():
		for _t in job.tasks[i].taps:
			result = GameState.tap_task(i)
	check(result == GameState.TapResult.COMPLETE, "terminar trabajo")
	check(GameState.work.active_id == "", "sin trabajo activo al terminar")
	check(GameState.work.wait_left(job) > 0 and not GameState.start_job(job.id), "un trabajo no se repite enseguida")
	Clock.offset += int(Db.repeat_hours["job"]) * 3600 + 60
	check(GameState.work.wait_left(job) == 0, "después de unas horas se puede repetir")
	Clock.offset -= int(Db.repeat_hours["job"]) * 3600 + 60
	var fans_before := GameState.fame.fans
	var r := GameState.collect_job_rewards(job)
	check(GameState.fame.fans == fans_before + r.fans, "da fans")


func _test_rank_up_refills_energy() -> void:
	GameState.energy.spend(20)
	var gained := GameState.fame.add_rewards(0, Db.ranks[GameState.fame.rank + 1].fans)
	check(gained >= 1, "sube de rango")
	check(GameState.energy.current == Energy.MAX, "subir de rango llena la energía")


func _test_location_scenes() -> void:
	check(ResourceLoader.exists("res://art/bg/cafe_1.png"), "existe la primera escena del café")
	check(ResourceLoader.exists("res://art/bg/cafe_2.png"), "existe la segunda escena del café")
	check(ResourceLoader.exists("res://art/bg/cafe_3.png"), "existe la tercera escena del café")
	for location in ["estudio", "playa", "club"]:
		for scene in range(1, 4):
			check(FileAccess.file_exists("res://art/bg/%s_%d.png" % [location, scene]),
				"existe la escena %d de %s" % [scene, location])
	check(FileAccess.file_exists("res://tools/make_locations.py"), "existe el generador de escenas")


func _test_wardrobe_layer_art() -> void:
	for item in Db.items:
		var art := item.garment.art
		if art.is_empty():
			continue
		var layer_names: Array[String] = [art]
		if item.slot == "hair":
			layer_names = [art + "_atras", art + "_adelante"]
		for layer_name in layer_names:
			check(FileAccess.file_exists("res://art/doll/front/%s.png" % layer_name),
				"existe la capa %s para %s" % [layer_name, item.id])


func _test_chapter_lock() -> void:
	GameState.reset_game()
	var st := GameState.story
	check(Energy.MAX * Energy.REGEN_SECONDS == 4 * 3600, "la energía se llena en 4 horas")
	check(not st.locked(), "el capítulo 1 está abierto desde el inicio")
	var first_ch2 := -1
	for i in Db.missions.size():
		if Db.missions[i].chapter == 1:
			first_ch2 = i
			break
	st.mission_index = first_ch2
	check(st.locked(), "el capítulo 2 espera 2 días")
	check(not GameState.mission_done(), "una misión de un capítulo cerrado no se completa")
	check(not st.reached(Db.missions[first_ch2].id), "un capítulo cerrado todavía no cuenta como alcanzado")
	st.started_at -= StoryProgress.CHAPTER_SECONDS
	check(not st.locked(), "a los 2 días se abre el capítulo 2")
	st.started_at += StoryProgress.CHAPTER_SECONDS
	st.no_wait = true
	check(not st.locked(), "el perfil testing no espera capítulos")
	GameState.reset_game()
	check(not GameState.story.no_wait and not GameState.energy.unlimited, "una partida nueva vuelve a esperar")


func _test_groom_suit() -> void:
	var r := GameState.relationships
	var before := {}
	r.save_into(before)
	r.groom_suit = "johan_boda_3"
	var d := {}
	r.save_into(d)
	r.reset()
	check(r.groom_suit == "", "reiniciar borra el traje de la boda")
	r.load_from(d)
	check(r.groom_suit == "johan_boda_3", "se guarda el traje que eligió para la boda")
	for suit in Db.romance.get("groom_suits", []):
		check(PersonArt.has_art(str(suit["art"])), "hay dibujo del traje " + str(suit["art"]))
	r.reset()
	r.load_from(before)


func _test_face_bodies() -> void:
	for f in Db.faces:
		var l := Look.new()
		f.apply_to(l)
		check(l.body_art == f.art, "la cara %s pone su cuerpo en el Look" % f.id)
		if f.art != "":
			check(FileAccess.file_exists("res://art/doll/front/%s.png" % f.art), "existe el cuerpo " + f.art)


func _test_salon_marks() -> void:
	var l := GameState.look({}, {"lips": "#ff6fa8", "hair": "#e2c27a"})
	check(l.salon.has("lips") and l.salon.has("hair") and not l.salon.has("blush"),
		"el salón marca en el Look lo que se cambió (la Laura por capas lo pinta encima)")


func _test_met() -> void:
	GameState.story.no_wait = true   # salta a la misión 37
	var r := GameState.relationships
	var before := {}
	r.save_into(before)   # las otras pruebas siguen con la pareja de antes
	r.reset()
	check(not r.knows("julien"), "al empezar no conoces a nadie")
	r.meet("julien")
	check(r.knows("julien"), "conocerlo en un lugar lo desbloquea en Citas")
	var d := {}
	r.save_into(d)
	r.reset()
	r.load_from(d)
	check(r.knows("julien"), "se guarda a quién conociste")
	r.reset()
	r.add("marco", 5)
	check(r.knows("marco"), "con afecto ya lo conoces (partidas viejas)")
	# Johan llega a mitad de la historia (misión m37), no antes.
	var st := GameState.story
	var saved_index := st.mission_index
	var johan := Db.character("johan")
	var mid := Db.mission_index("m37")
	check(mid > 0 and str(Db.missions[mid].goal.get("char", "")) == "johan", "la misión m37 es la cita con Johan")
	check(absi(mid - Db.missions.size() / 2) <= 3, "Johan aparece más o menos a la mitad de la historia")
	r.reset()
	st.mission_index = 0
	check(not GameState.has_appeared(johan), "al empezar Johan todavía no sale")
	var where := johan.location_at("morning")
	check(not Db.characters_at(where, "morning").filter(func(c): return c.id == "johan").is_empty(), "Johan tiene su lugar por la mañana")
	check(not GameState.side_story_for("johan") and GameState.sides.status(Db.side_story("cupid"), 9) == SideStories.Status.LOCKED,
		"la historia de Mafe con Johan espera a la mitad")
	st.mission_index = mid
	check(GameState.has_appeared(johan), "en la misión m37 Johan ya sale")
	check(GameState.sides.status(Db.side_story("cupid"), 9) == SideStories.Status.AVAILABLE, "y la historia de Mafe se abre")
	st.mission_index = 0
	r.add("johan", 5)
	check(GameState.has_appeared(johan), "en partidas viejas con afecto Johan sigue saliendo")
	st.mission_index = saved_index
	r.reset()
	r.load_from(before)


func _test_save_round_trip() -> void:
	GameState.set_player_name("Prueba")
	GameState.relationships.add("mateo", 30)
	GameState.home.set_placed_pos("sofa", [0.25, 0.80, 0.30])
	var saved := GameState.to_save()
	GameState.reset_game()
	check(GameState.player_name == "Laura", "reiniciar borra el nombre")
	GameState.from_save(saved)
	check(GameState.player_name == "Prueba", "carga el nombre")
	check(GameState.relationships.of("mateo") == 30, "carga el afecto")
	check(GameState.home.position_for("sofa", [0.3, 0.86, 0.3]) == [0.25, 0.80, 0.30], "carga la posición de los muebles")
	check(GameState.relationships.partner == "johan" and GameState.home.current == "home_loft" and GameState.pets.active == "pet_cat", "carga pareja, casa y mascota")
	var again := GameState.to_save()
	again.erase("saved_at")
	saved.erase("saved_at")
	check(again == saved, "guardar y cargar da lo mismo")


func _test_side_story() -> void:
	Clock.forced_period = "morning"
	var cake := Db.side_story("cake")
	check(GameState.side_story_for("rosa") == cake, "Doña Rosa tiene la historia del pastel")
	var r := GameState.talk_to("rosa")
	check(r.ok and r.next_who == "dex", "Rosa te manda con Dex")
	check(GameState.side_story_for("rosa") == null, "Rosa ya no tiene nada nuevo")
	check(GameState.talk_to("dex").next_who == "marco", "Dex te manda con Marco")
	GameState.talk_to("marco")
	var money_before := GameState.fame.money
	var last := GameState.talk_to("vera")
	check(last.finished, "la historia termina con Vera")
	check(GameState.fame.money == money_before + cake.reward_money, "da el premio")
	check(GameState.sides.status(cake, GameState.fame.rank) == SideStories.Status.DONE, "queda hecha")
	check(not GameState.people_at("cafe").is_empty(), "hay gente en el café de mañana")
	Clock.forced_period = "night"
	check(GameState.whereabouts(Db.character("vera")).id == "club", "de noche Vera está en el club")
	Clock.forced_period = ""


func _test_story_mission_changes() -> void:
	GameState.story.no_wait = true   # estas pruebas saltan de capítulo
	var saved_mission_index := GameState.story.mission_index
	var saved_story_count := GameState.story.count
	var saved_rank := GameState.fame.rank
	var saved_affection := GameState.relationships.affection.duplicate(true)
	GameState.fame.rank = maxi(saved_rank, 8)

	var m43: MissionData = Db.missions[Db.mission_index("m43")]
	var m52: MissionData = Db.missions[Db.mission_index("m52")]
	var m54: MissionData = Db.missions[Db.mission_index("m54")]
	var m58: MissionData = Db.missions[Db.mission_index("m58")]
	var m67: MissionData = Db.missions[Db.mission_index("m67")]
	var ethan_story := Db.side_story("ethan_friend")
	var julien_story := Db.side_story("julien_work")
	var luca_story := Db.side_story("luca_friend")

	check(m43.matches_event("side_story", {"story": "ethan_friend"}), "la amistad con Ethan avanza m43")
	check(not m43.matches_event("side_story", {"story": "stadium"}), "m43 solo cuenta su historia de amistad")
	check(m52.goal_type() == "job" and m52.matches_event("job", {"job": "estadio_himno"}),
		"m52 cuenta el trabajo con Dante")
	check(not m52.matches_event("date", {"char": "dante"}), "m52 ya no pide citas con Dante")
	check(m58.matches_event("side_story", {"story": "julien_work"}), "la colaboración con Julien avanza m58")
	check(m67.matches_event("side_story", {"story": "luca_friend"}), "la amistad con Luca avanza m67")

	GameState.story.mission_index = Db.mission_index("m42")
	check(GameState.sides.status(ethan_story, GameState.fame.rank) == SideStories.Status.LOCKED,
		"la historia de amistad de Ethan espera a m43")
	GameState.story.mission_index = Db.mission_index("m43")
	check(GameState.side_story_for("ethan") == ethan_story,
		"la historia de misión de Ethan tiene prioridad sobre otras historias")
	GameState.story.count = 0
	GameState.story.record("side_story", {"story": "stadium"})
	check(GameState.story.count == 0, "una historia distinta no avanza m43")
	GameState.story.record("side_story", {"story": "ethan_friend"})
	check(GameState.mission_done(), "terminar la historia de Ethan completa m43")
	GameState.story.mission_index = Db.mission_index("m58")
	check(GameState.side_story_for("julien") == julien_story,
		"la colaboración de Julien se ofrece durante m58")
	GameState.story.mission_index = Db.mission_index("m66")
	check(GameState.sides.status(luca_story, GameState.fame.rank) == SideStories.Status.LOCKED,
		"la amistad de Luca espera a m67")
	GameState.story.mission_index = Db.mission_index("m67")
	check(GameState.side_story_for("luca") == luca_story, "la historia de amistad de Luca se ofrece en m67")

	GameState.relationships.affection["ethan"] = 100
	GameState.relationships.affection["dante"] = 100
	GameState.relationships.affection["johan"] = 30
	check(GameState.mission_progress(m54) == [30, 60], "los celos de m54 solo progresan con el afecto de Johan")

	GameState.story.mission_index = saved_mission_index
	GameState.story.count = saved_story_count
	GameState.fame.rank = saved_rank
	GameState.relationships.affection = saved_affection


func _test_characters_follow_story() -> void:
	GameState.story.no_wait = true   # estas pruebas saltan de capítulo
	var saved_mission_index := GameState.story.mission_index
	var saved_city := GameState.current_city
	var saved_period := Clock.forced_period
	var johan := Db.character("johan")
	var mafe := Db.character("mafe")
	Clock.forced_period = "morning"

	GameState.current_city = "esmeralda"
	GameState.story.mission_index = Db.mission_index("m36")
	check(GameState.whereabouts(johan).id == "cafe", "Johan no se adelanta a su llegada en la historia")
	GameState.story.mission_index = Db.mission_index("m37")
	check(GameState.whereabouts(johan).id == "yate", "Johan sigue a Laura a Costa Esmeralda")
	check(GameState.people_at("yate").has(johan), "Johan aparece en el lugar asignado de Costa Esmeralda")

	GameState.current_city = "aurora"
	GameState.story.mission_index = Db.mission_index("m40")
	check(GameState.people_at("rooftop").has(johan) == false, "Johan no se adelanta a Ciudad Aurora")
	GameState.story.mission_index = Db.mission_index("m41")
	check(GameState.whereabouts(johan).id == "rooftop", "Johan acompaña a Laura en Ciudad Aurora")
	check(GameState.whereabouts(mafe).id == "plaza", "Mafe se suma al llegar a Ciudad Aurora")
	check(GameState.people_at("plaza").has(mafe), "Mafe aparece en su ubicación de Ciudad Aurora")

	GameState.current_city = "lumiere"
	GameState.story.mission_index = Db.mission_index("m55")
	check(GameState.people_at("bistro").has(johan) == false, "Johan no se adelanta a Isla Lumière")
	GameState.story.mission_index = Db.mission_index("m56")
	check(GameState.whereabouts(johan).id == "bistro", "Johan sigue a Laura a Isla Lumière")
	check(GameState.whereabouts(mafe).id == "bistro", "Mafe acompaña a Laura a Isla Lumière")
	check(GameState.people_at("bistro").has(johan) and GameState.people_at("bistro").has(mafe),
		"Johan y Mafe están disponibles en Lumière")

	GameState.story.mission_index = saved_mission_index
	GameState.current_city = saved_city
	Clock.forced_period = saved_period


func _test_daily() -> void:
	var d := Daily.new()
	d.reset()
	check(d.can_claim() and d.today_index() == 0, "el primer regalo es el día 1")
	d.claim()
	check(not d.can_claim(), "solo un regalo por día")
	Clock.offset = Clock.DAY
	check(d.can_claim() and d.today_index() == 1, "al día siguiente toca el día 2")
	d.claim()
	Clock.offset = Clock.DAY * 4
	check(d.today_index() == 0, "saltarse un día reinicia la racha")
	Clock.offset = 0
	var stars := GameState.fame.stars
	GameState.daily.reset()
	var r := GameState.claim_daily()
	check(not r.is_empty() and GameState.claim_daily().is_empty(), "GameState entrega el regalo una vez")
	check(GameState.fame.stars == stars + int(r.get("stars", 0)), "suma las estrellas del regalo")


func _test_coffee_limit() -> void:
	GameState.set_player_name("Cafetera")
	GameState.last_coffee_day = -1
	GameState.fame.stars = 100
	GameState.energy.current = 0
	check(GameState.drink_coffee() and not GameState.drink_coffee(), "solo un café helado por día")
	Clock.offset = Clock.DAY
	check(GameState.drink_coffee(), "el café vuelve al día siguiente")
	Clock.offset = 0
	GameState.set_player_name("testing")
	GameState.fame.stars = 0
	GameState.energy.current = 0
	check(GameState.drink_coffee() and GameState.drink_coffee(), "testing tiene cafés ilimitados")
	GameState.reset_game()
	GameState.relationships.partner = "johan"
	GameState.relationships.stage = Relationships.Stage.DATING
	GameState.home.add_home("home_loft")
	GameState.home.move_to("home_loft")
	GameState.pets.adopt("pet_cat")


func _test_home_and_pets() -> void:
	GameState.fame.money = 100000
	GameState.fame.stars = 100
	check(GameState.buy_decor("sofa_pink") == GameState.BuyResult.OK, "comprar sofá")
	check(GameState.home.placed.get("sofa") == "sofa_pink", "el sofá queda puesto")
	GameState.buy_decor("sofa_teal")
	check(GameState.home.placed.get("sofa") == "sofa_teal", "otro sofá reemplaza al primero")
	check(GameState.home.comfort() == Db.decor_item("sofa_teal").comfort, "la comodidad cuenta lo puesto")
	GameState.home.set_placed_pos("sofa", [0.42, 0.75, 0.30])
	check(GameState.home.position_for("sofa", [0.3, 0.86, 0.3]) == [0.42, 0.75, 0.30], "guardar posición personalizada del mueble")
	GameState.energy.current = 10
	var got := GameState.rest_at_home()
	check(got > 0 and GameState.rest_at_home() == 0, "descansar una vez y esperar")
	GameState.fame.rank = 1
	check(GameState.buy_home("home_loft") == GameState.BuyResult.OK and GameState.home.current == "home_loft", "comprar y mudarse al loft")
	check(GameState.buy_home("home_penthouse") == GameState.BuyResult.OK and GameState.home.current == "home_loft", "el penthouse pide más rango")
	var job: JobData = Db.jobs[0]
	var fans_before := GameState.fans_with_bonus(job)
	check(GameState.adopt_pet("pet_bunny") == GameState.BuyResult.OK, "adoptar coneja")
	check(GameState.fans_with_bonus(job) > fans_before or job.fans < 20, "la mascota da más fans")
	var stars := GameState.fame.stars
	check(GameState.play_with_pet() and GameState.fame.stars == stars + 1, "jugar con la mascota da una estrella")
	check(not GameState.play_with_pet(), "jugar otra vez tiene que esperar")


func _test_pet_unlock_progression() -> void:
	var saved_rank := GameState.fame.rank
	GameState.fame.rank = 0
	check(GameState._can_buy(Db.pet("pet_bunny")) and not GameState._can_buy(Db.pet("pet_dog")),
		"la conejita inicia y el pomerania espera al rango Local")
	GameState.fame.rank = 1
	check(GameState._can_buy(Db.pet("pet_dog")) and not GameState._can_buy(Db.pet("pet_parrot")),
		"el pomerania abre en Local y el loro en Promesa")
	GameState.fame.rank = 2
	check(GameState._can_buy(Db.pet("pet_parrot")) and not GameState._can_buy(Db.pet("pet_pig")),
		"el loro abre en Promesa y la cerdita en Famosa")
	GameState.fame.rank = 3
	check(GameState._can_buy(Db.pet("pet_pig")) and not GameState._can_buy(Db.pet("pet_cat")),
		"la cerdita abre en Famosa y Gatita Nube espera a Celebridad")
	GameState.fame.rank = 5
	check(GameState._can_buy(Db.pet("pet_cat")) and not GameState._can_buy(Db.pet("pet_panelita")),
		"Gatita Nube abre en Celebridad y Panelita espera a Mito")
	GameState.fame.rank = 8
	check(GameState._can_buy(Db.pet("pet_madrigal"))
		and not GameState._can_buy(Db.pet("pet_panelita"))
		and not GameState._can_buy(Db.pet("pet_sara"))
		and not GameState._can_buy(Db.pet("pet_zeus")),
		"Madrigal abre en Leyenda mientras Panelita, Sara y Zeus esperan a Mito")
	GameState.fame.rank = 9
	check(GameState._can_buy(Db.pet("pet_panelita"))
		and GameState._can_buy(Db.pet("pet_sara"))
		and GameState._can_buy(Db.pet("pet_zeus")),
		"Panelita, Sara y Zeus abren en Mito")
	GameState.fame.rank = saved_rank


func _test_salon() -> void:
	var money := GameState.fame.money
	check(GameState.apply_makeup("lips", "#e0245e") == GameState.BuyResult.OK, "pintarse los labios")
	check(GameState.fame.money == money - int(Db.makeup["lips"]["price"]), "el salón cobra")
	check(GameState.look().lips == Color("#e0245e"), "el look lleva el labial")
	GameState.apply_makeup("hair", "#ff6fa8")
	check(GameState.look().hair_color() == Color("#ff6fa8"), "el tinte cambia el pelo")
	check(Db.item(GameState.wardrobe.outfit["hair"]).garment.color != Color("#ff6fa8"), "el tinte no cambia la prenda original")
	GameState.apply_makeup("lips", "")
	check(GameState.look().lips != Color("#e0245e"), "volver al natural")


func _test_feed_and_event() -> void:
	GameState.events.reset()
	var e := GameState.events.current()
	check(e != null, "hay evento esta semana")
	var posts := GameState.feed.posts.size()
	GameState.energy.refill()
	var saved_slot := GameState.slot
	GameState.slot = 1
	var feed_screen := FeedScreen.new()
	feed_screen.theme = UI.theme()
	add_child(feed_screen)
	feed_screen.rebuild()
	var fans_before := GameState.fame.fans
	var gained := GameState.post_selfie()
	check(gained > 0, "publicar selfie atrae fans")
	check(GameState.fame.fans == fans_before and GameState.feed.pending_fans_remaining() == gained,
		"los fans de la selfie llegan poco a poco")
	feed_screen.rebuild()
	check(feed_screen._selfie_button.disabled and feed_screen._growth_label.visible,
		"Redes bloquea otra selfie y muestra el progreso")
	var energy_after_post := GameState.energy.current
	check(GameState.post_selfie() == GameState.SELFIE_POST_IN_PROGRESS, "no se publica otra selfie mientras llegan fans")
	check(GameState.energy.current == energy_after_post, "la selfie bloqueada no consume energía")
	check(GameState.feed.posts.size() == posts + 1 and GameState.feed.posts[0]["kind"] == "selfie", "la selfie sale en redes")
	check(not GameState.feed.posts[0]["comments"].is_empty(), "la publicación tiene comentarios")
	var saved_feed := {}
	GameState.feed.save_into(saved_feed)
	var restored_feed := Feed.new()
	restored_feed.load_from(saved_feed)
	check(restored_feed.pending_fans_remaining() == gained, "el progreso de fans se guarda")
	GameState._notification(NOTIFICATION_APPLICATION_PAUSED)
	GameState._on_tick()
	check(GameState.fame.fans == fans_before and GameState.feed.pending_fans_remaining() == gained,
		"los fans se pausan al cerrar la app")
	GameState._notification(NOTIFICATION_APPLICATION_RESUMED)
	for i in Feed.FAN_GROWTH_SECONDS:
		GameState._on_tick()
	check(GameState.fame.fans == fans_before + gained and GameState.feed.can_post_selfie(),
		"la publicación entrega todos los fans al completar cinco minutos")
	check(not feed_screen._selfie_button.disabled and feed_screen._followers_label.text.contains(UI.num(GameState.fame.fans)),
		"Redes actualiza los seguidores y permite otra selfie al terminar")
	feed_screen.queue_free()
	GameState.slot = saved_slot
	for i in e.target():
		GameState.record_event(e.goal)
	check(GameState.events.value() == e.target(), "el evento cuenta su meta")
	check(GameState.events.ready_count() == e.steps.size(), "todas las etapas listas")
	for i in e.steps.size():
		GameState.claim_event()
	check(GameState.events.ready_count() == 0, "premios cobrados")
	check(e.prize_item() == "" or GameState.wardrobe.is_owned(e.prize_item()), "la prenda del evento queda en el armario")
	check(not Db.item("evt_gown_stars").is_free(), "las prendas de evento no son gratis al empezar")


func _test_romance() -> void:
	GameState.relationships.affection["johan"] = 40
	check(GameState.can_advance_romance("johan") == GameState.RomanceResult.LOW_AFFECTION, "noviazgo pide afecto")
	GameState.relationships.affection["johan"] = 100
	GameState.fame.money = 100000
	check(GameState.advance_romance("johan") == GameState.RomanceResult.OK, "son novios")
	check(GameState.relationships.stage_of("johan") == Relationships.Stage.DATING, "etapa novios")
	check(GameState.can_advance_romance("leo") == GameState.RomanceResult.NOT_THE_ONE, "solo Johan puede ser el novio")
	GameState.relationships.affection["nico"] = 100
	check(GameState.can_advance_romance("nico") == GameState.RomanceResult.NOT_THE_ONE, "con los demás, solo amistad")
	check(GameState.advance_romance("johan") == GameState.RomanceResult.OK, "compromiso")
	check(GameState.can_advance_romance("johan") == GameState.RomanceResult.NEED_LOOK, "la boda pide look elegante")
	GameState.buy_item("dress_wedding_white")
	check(GameState.advance_romance("johan") == GameState.RomanceResult.OK, "boda")
	check(GameState.relationships.level_name("johan") == TranslationServer.translate("STAGE_3"), "casados")
	check(GameState.feed.posts[0]["kind"] == "romance", "la boda sale en redes")


func _test_person_art() -> void:
	for c in Db.characters:
		check(PersonArt.has_art(c.id), "hay dibujo para " + c.id)
	for style in Db.style_keys:
		var id := PersonArt.client_for("job_x", style)
		check(PersonArt.has_art(id), "hay cliente para el estilo " + style)
		check(id == PersonArt.client_for("job_x", style), "el mismo trabajo da el mismo cliente")
	for style in Db.style_keys:
		check(PersonArt.has_art("laura_" + style), "Laura tiene dibujo de estilo " + style)
	check(PersonArt.has_art("laura_novia"), "Laura tiene dibujo de novia")
	var bride := GameState.wardrobe.is_worn(Wardrobe.BRIDE_ITEM)
	var expected := "laura_novia" if bride else "laura_" + GameState.wardrobe.main_style()
	check(GameState.art_id() == expected, "Laura usa el dibujo de su estilo (o de novia)")
	var gown := Db.item(Wardrobe.BRIDE_ITEM)
	check(gown != null, "existe el vestido de novia")
	if gown:
		check(GameState.art_id({gown.slot: gown.id}) == "laura_" + gown.style, "probarse el vestido no cambia a novia")
	var c0: CharacterData = Db.characters[0]
	var full := PersonArt.full(c0.id, c0.look, 200, 400)
	check(full.get_child_count() == 2 and full.get_child(1) is TextureRect, "cuerpo entero usa el dibujo")
	full.free()
	var face := PersonArt.portrait(c0.id, c0.look, 100, 100)
	check(face is TextureRect, "retrato usa el dibujo")
	face.free()
	var doll := PersonArt.full("nadie", c0.look, 200, 400)
	check(doll is DollView, "sin dibujo vuelve a la muñeca")
	doll.free()


func _test_minigames() -> void:
	check(TimingGame.score_for(0) == 2 and TimingGame.score_for(TimingGame.ZONE_W / 2 + 10) == 1 and TimingGame.score_for(500) == 0, "puntaje de pose perfecta")
	check(StarsGame.score_for(StarsGame.COUNT) == 2 and StarsGame.score_for(3) == 1 and StarsGame.score_for(0) == 0, "puntaje de destellos")
	check(MemoryGame.score_for(MemoryGame.LENGTH) == 2 and MemoryGame.score_for(2) == 1 and MemoryGame.score_for(0) == 0, "puntaje de memoria")
	check(RhythmGame.score_for(RhythmGame.NOTES) == 2 and RhythmGame.score_for(4) == 1 and RhythmGame.score_for(1) == 0, "puntaje de ritmo")
	check(HeartsGame.score_for(9) == 2 and HeartsGame.score_for(4) == 1 and HeartsGame.score_for(0) == 0, "puntaje de corazones")
	check(QuizGame.score_for(QuizGame.ROUNDS) == 2 and QuizGame.score_for(2) == 1 and QuizGame.score_for(0) == 0, "puntaje de estilista")
	check(PhotoGame.score_for(PhotoGame.SHOTS) == 2 and PhotoGame.score_for(2) == 1 and PhotoGame.score_for(0) == 0, "puntaje de foto con encuadre")
	check(MakeupGame.score_for(MakeupGame.ROUNDS) == 2 and MakeupGame.score_for(2) == 1 and MakeupGame.score_for(0) == 0, "puntaje de maquillaje rápido")
	var quiz := QuizGame.new()
	var quiz_score := [-1]
	quiz.finished.connect(func(sc: int) -> void: quiz_score[0] = sc)
	for r in QuizGame.ROUNDS:
		quiz.pick(quiz.answer)
	check(quiz_score[0] == 2, "acertar las tres rondas da 2")
	quiz.free()
	var photo: PhotoGame
	for k in MiniGame.KINDS:
		var g := MiniGame.create(k)
		check(g is MiniGame and TranslationServer.translate(MiniGame.title_key(k)) != MiniGame.title_key(k), "minijuego " + k)
		if k == "photo":
			check(g is PhotoGame, "la fábrica crea el minijuego de fotografía")
			photo = g as PhotoGame
		elif k == "makeup":
			check(g is MakeupGame, "la fábrica crea el minijuego de maquillaje")
		if k == "photo":
			continue
		g.free()
	if photo != null:
		var photo_score := [-1]
		photo.finished.connect(func(sc: int) -> void: photo_score[0] = sc)
		for _shot in PhotoGame.SHOTS:
			photo.subject_x = photo.frame_x
			photo.capture()
		check(photo_score[0] == 2, "tres fotos centradas dan puntaje perfecto")
		photo.free()
	else:
		check(false, "se pudo crear el minijuego de fotografía")
	for k in MiniGame.KINDS:
		check(MiniGame.BPM.has(k) and ResourceLoader.exists("res://audio/music/%s.ogg" % MiniGame.track(k)), "música propia para " + k)
	var kinds := {}
	for j in Db.jobs:
		for t in j.tasks:
			var k := MiniGame.kind_for(t)
			check(k in MiniGame.KINDS and k == MiniGame.kind_for(t), "cada tarea tiene siempre el mismo minijuego")
			kinds[k] = true
	check(kinds.size() == MiniGame.KINDS.size(), "se usan todos los minijuegos")
	for d in Db.dates:
		for t in d.tasks:
			var romantic_kind := MiniGame.kind_for(t, true)
			check(romantic_kind in MiniGame.ROMANTIC_KINDS, "las citas usan minijuegos románticos")
			check(romantic_kind == MiniGame.kind_for(t, true), "cada tarea de cita conserva su minijuego")
	var mem := MemoryGame.new()
	mem.skip_demo()
	var got := [-1]
	mem.finished.connect(func(score: int) -> void: got[0] = score)
	for i in mem.sequence:
		mem.press(i)
	check(got[0] == 2, "memoria perfecta da 2")
	mem.free()
	# una partida perfecta avanza 3 pasos, sin pasarse de la tarea
	GameState.energy.current = 10
	var job: JobData = Db.jobs[1]
	check(GameState.start_job(job.id), "empieza otro trabajo")
	var before := GameState.energy.current
	GameState.play_task(0, 3)
	check(GameState.work.progress[0] == mini(3, job.tasks[0].taps), "partida perfecta avanza 3 pasos")
	check(GameState.energy.current == before - 1, "cada partida gasta 1 de energía")
	GameState.play_task(0, 99)
	check(GameState.work.progress[0] == job.tasks[0].taps, "no se pasa del total de la tarea")
	GameState.work.cancel()
