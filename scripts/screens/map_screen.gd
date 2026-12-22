class_name MapScreen
extends Screen
## Mapa de la ciudad actual: el mapa ilustrado con sus lugares, la misión en curso,
## el trabajo a medias y la Agenda de Dex (encargos que se renuevan solos).


func background() -> String:
	return GameState.city().bg


func build() -> void:
	var city := GameState.city()
	var head := header(city.display_name(), UI.t("UI_NOW_TIME") % Clock.period_name() + ". " + UI.t("UI_MAP_HINT"))
	var travel := UI.button(UI.t("UI_TRAVEL"), func() -> void: app.go(TravelScreen.new()), 72, UI.TEAL)
	travel.size_flags_horizontal = Control.SIZE_SHRINK_END
	travel.custom_minimum_size = Vector2(220, 72)
	head.add_child(travel)

	var map := CityMapView.new(city)
	map.location_pressed.connect(func(id: String) -> void: app.open_location(id))
	map.locked_pressed.connect(func(loc: LocationData) -> void: toast(UI.t("UI_NEED_RANK_TO_ENTER") % GameState.fame.rank_name(loc.min_rank)))
	add_child(map)

	_mission_tracker()
	_pending_job()
	_agenda()


func _mission_tracker() -> void:
	var m := GameState.story.current()
	if m == null:
		return
	var p := GameState.mission_progress(m)
	var v := UI.card(self, UI.PAPER_GOLD, 18)
	var row := UI.hbox(v, 20)
	var info := UI.vbox(row, 6)
	if GameState.story.locked():   # capítulo cerrado: cuándo llega
		info.add_child(UI.label(UI.t("UI_CHAPTER_N") % (m.chapter + 1), 30, UI.DARK))
		info.add_child(UI.label(UI.t("UI_CHAPTER_WAIT") % Clock.span_text(GameState.story.seconds_to_unlock()), 24, UI.MUTED))
		return
	info.add_child(UI.label(UI.t("UI_MISSION_TITLE") % m.title(), 30, UI.DARK))
	info.add_child(UI.label("%s  (%s/%s)" % [UI.with_name(m.description()), UI.num(mini(p[0], p[1])), UI.num(p[1])], 24, UI.MUTED))
	var bar := UI.bar(UI.PINK, 18)
	bar.max_value = maxi(1, p[1])
	bar.value = mini(p[0], p[1])
	info.add_child(bar)
	var b := UI.button(UI.t("UI_NAV_STORY"), func() -> void: app.go(StoryScreen.new()), 70)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.custom_minimum_size = Vector2(200, 70)
	row.add_child(b)


func _pending_job() -> void:
	var job := GameState.active_job()
	if job == null:
		return
	var v := UI.card(self, UI.GOLD, 18)
	var row := UI.hbox(v, 20)
	row.add_child(UI.label(UI.t("UI_HALF_DONE") % job.title(), 30, UI.DARK))
	var b := UI.button(UI.t("UI_CONTINUE"), app.continue_job, 70)
	b.custom_minimum_size = Vector2(260, 70)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	row.add_child(b)


func _agenda() -> void:
	add_child(UI.title(UI.t("UI_AGENDA_TITLE"), 40))
	add_child(UI.label(UI.t("UI_AGENDA_HINT"), 24, Color.WHITE))
	var grid := UI.grid(self, 3)
	for gig in GameState.agenda.gigs:
		var card := JobCard.new(gig)
		card.accepted.connect(app.open_job)
		grid.add_child(card)
