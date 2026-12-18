class_name JobScreen
extends Screen
## El trabajo (o la cita) en curso: Laura a un lado, el cliente o la cita al otro,
## y en medio las tareas. Cada tarea es un minijuego (MiniGame); cada partida gasta 1 de energía.

var job: JobData
var _tasks: Array[TaskCard] = []


func _init() -> void:
	super()
	job = GameState.active_job()


func music() -> String:
	return "date" if job and job.is_date() else "city"


func background() -> String:
	var loc := Db.location(job.location_id) if job else null
	return loc.bg if loc else ""


func build() -> void:
	_tasks.clear()
	if job == null:
		app.go.call_deferred(MapScreen.new())
		return
	header(job.title(), UI.t("UI_JOB_HINT"), _leave)
	var row := UI.hbox(self, 26)
	standing_me(row)
	var right := UI.vbox(row, 22)

	var bonus := GameState.wardrobe.style_bonus_percent(job.style)
	var fans := GameState.fans_with_bonus(job)
	var reward := UI.card(right, UI.ROW, 20)
	if job.is_date():
		var c := Db.character(job.character_id)
		reward.add_child(UI.label(UI.t("UI_DATE_REWARD") % [c.display_name(), GameState.date_affection(job), UI.num(fans)], 28, UI.GOLD))
	else:
		reward.add_child(UI.label(UI.t("UI_JOB_REWARD") % [UI.num(job.money), UI.num(fans)], 28, UI.GOLD))
	reward.add_child(UI.label(UI.t("UI_JOB_STYLE_BONUS") % [Db.style_name(job.style), bonus], 24, UI.SOFT))

	var tasks_row := UI.hbox(right, 20)
	for i in job.tasks.size():
		var card := TaskCard.new(job.tasks[i])
		card.tapped.connect(_on_play.bind(i))
		tasks_row.add_child(card)
		_tasks.append(card)
	_refresh()

	if job.is_date():
		var c := Db.character(job.character_id)
		standing_person(row, c.id, c.look)
	else:
		standing_person(row, PersonArt.client_for(job.id, job.style), Look.random_client(job.id, job.style))


func _leave() -> void:
	if job.is_gig:
		app.go(MapScreen.new())
	else:
		app.open_location(job.location_id)


## Si el trabajo ya terminó (ya no es el activo), se ve todo completo.
func _refresh() -> void:
	var running := GameState.work.active_id == job.id
	for i in _tasks.size():
		_tasks[i].show_progress(GameState.work.progress[i] if running else job.tasks[i].taps)


## Tocar "Jugar": abre el minijuego de la tarea; al terminar avanza según el puntaje.
func _on_play(index: int) -> void:
	if GameState.energy.current < 1:
		app.story.no_energy()
		return
	open_game(index)


func open_game(index: int) -> MiniGame:
	var kind := MiniGame.kind_for(job.tasks[index], job.is_date())
	var game := MiniGame.create(kind)
	Sound.music(MiniGame.track(kind))
	app.overlays.custom(func(dim: ColorRect) -> void:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 40, 30))
		panel.set_anchors_preset(Control.PRESET_CENTER)
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel.grow_vertical = Control.GROW_DIRECTION_BOTH
		dim.add_child(panel)
		var v := UI.vbox(panel, 14)
		var t := UI.title(UI.t(MiniGame.title_key(kind)), 50, UI.PINK)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		v.add_child(UI.label(UI.t(MiniGame.hint_key(kind)), 28, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(game)
		var result := UI.label("", 44, UI.PINK, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(result)
		Fx.pop_in(panel)
		game.finished.connect(func(score: int) -> void:
			result.text = UI.t("MINI_RESULT_%d" % score)
			if score == MiniGame.MAX_SCORE:
				Fx.star_burst(result.get_global_rect().get_center(), 24, true)
			var tm := get_tree().create_timer(1.0)
			tm.timeout.connect(func() -> void: app.overlays.close(dim, _game_over.bind(index, 1 + score)))))
	return game


func _game_over(index: int, steps: int) -> void:
	Sound.music(music())
	_on_tap(index, steps)


func _on_tap(index: int, steps := 1) -> void:
	match GameState.play_task(index, steps):
		GameState.TapResult.NO_ENERGY:
			app.story.no_energy()
		GameState.TapResult.COMPLETE:
			Sound.sfx("coin")
			_refresh()
			app.story.job_completed(job)
		_:
			Sound.sfx("tap")
			_refresh()
