class_name StoryDirector
extends RefCounted
## Lleva la historia: intro, inicio y fin de misiones, capítulos, subidas de rango
## y los premios al terminar trabajos, citas y duelos. Muestra todo con OverlayLayer.

var app: App


func _init(owner: App) -> void:
	app = owner


func start() -> void:
	if not GameState.story.intro_seen:
		app.overlays.dialogue(Db.intro, _on_intro_done)
	else:
		check_missions()   # al volver: presenta el capítulo que se abrió mientras no jugaba


func _on_intro_done() -> void:
	GameState.story.mark_intro_seen()
	announce_mission()


## Presenta la misión actual (y el capítulo si es la primera del capítulo).
func announce_mission() -> void:
	var m := GameState.story.current()
	if m == null:
		return
	if GameState.story.locked():   # capítulo todavía cerrado: avisa cuándo llega y lo presenta al abrirse
		GameState.story.waiting_announce = true
		app.overlays.popup(UI.t("UI_CHAPTER_N") % (m.chapter + 1),
			UI.t("UI_CHAPTER_LOCKED") % Clock.span_text(GameState.story.seconds_to_unlock()), [[UI.t("UI_UNDERSTOOD"), Callable()]])
		return
	GameState.story.waiting_announce = false
	if Db.is_first_of_chapter(m):
		app.overlays.popup(UI.t("UI_CHAPTER_N") % (m.chapter + 1), Db.chapter_title(m.chapter), [[UI.t("UI_START"), Callable()]])
	app.overlays.dialogue(m.start_lines)
	app.overlays.popup(UI.t("UI_NEW_MISSION"), "%s\n\n%s" % [m.title(), UI.with_name(m.description())], [[UI.t("UI_LETS_WORK"), app.refresh]])


## Revisa si la misión actual se cumplió; si sí, da el premio y presenta la siguiente.
func check_missions() -> void:
	if GameState.story.waiting_announce and not GameState.story.locked():
		announce_mission()
	var guard := 0
	while GameState.mission_done() and guard < 5:
		guard += 1
		var rank_before := GameState.fame.rank
		var m := GameState.complete_mission()
		var parts := []
		if m.reward_money > 0:
			parts.append("+$" + UI.num(m.reward_money))
		if m.reward_fans > 0:
			parts.append(UI.t("UI_PLUS_FANS") % UI.num(m.reward_fans))
		if m.reward_stars > 0:
			parts.append(UI.t("UI_PLUS_STARS") % m.reward_stars)
		app.overlays.dialogue(m.end_lines)
		app.overlays.popup(UI.t("UI_MISSION_DONE"), "%s\n\n%s" % [m.title(), "  ·  ".join(parts)], [[UI.t("UI_NICE"), Callable()]])
		ranks_gained(rank_before)
		if GameState.story.finished():
			app.overlays.popup(UI.t("UI_STORY_END_TITLE"), UI.t("UI_STORY_END_BODY"), [[UI.t("UI_THANKS"), Callable()]])
		else:
			announce_mission()


## Muestra un aviso por cada rango ganado desde rank_before.
func ranks_gained(rank_before: int) -> void:
	if GameState.fame.rank > rank_before:
		Sound.sfx("fanfare")
	for r in range(rank_before + 1, GameState.fame.rank + 1):
		app.overlays.popup(UI.t("UI_NEW_RANK") % GameState.fame.rank_name(r), UI.t("UI_NEW_RANK_BODY") % Fame.RANK_UP_STARS, [[UI.t("UI_LETS_GO"), app.refresh]])
		if Db.rank_events.has(r):
			app.overlays.dialogue(Db.rank_events[r])


func no_energy() -> void:
	var body := UI.t("UI_NO_ENERGY_BODY") % [Energy.MAX * Energy.REGEN_SECONDS / 3600, Clock.span_text(GameState.energy.seconds_to_next()), GameState.COFFEE_ENERGY, GameState.COFFEE_STARS]
	app.overlays.popup(UI.t("UI_NO_ENERGY"), body, [[UI.t("UI_COFFEE") % GameState.COFFEE_ENERGY, _drink_coffee], [UI.t("UI_WAIT"), Callable()]])


func _drink_coffee() -> void:
	if GameState.drink_coffee():
		app.overlays.toast(UI.t("UI_PLUS_ENERGY") % GameState.COFFEE_ENERGY)
	elif GameState.last_coffee_day == Clock.day() and GameState.player_name.to_lower() != "testing":
		app.overlays.toast(UI.t("UI_COFFEE_LIMIT"))
	else:
		app.overlays.toast(UI.t("UI_NO_STARS_COFFEE"))


## Termina un trabajo o una cita: cobra los premios (GameState) y muestra el resultado.
func job_completed(job: JobData) -> void:
	var rank_before := GameState.fame.rank
	var r := GameState.collect_job_rewards(job)
	var back := func() -> void:
		if job.is_gig:
			app.go(MapScreen.new())
		elif job.is_date() and GameState.whereabouts(Db.character(job.character_id)).city_id == GameState.current_city:
			app.open_location(GameState.whereabouts(Db.character(job.character_id)).id)
		else:
			app.open_location(job.location_id)
	if job.is_date():
		var c := Db.character(job.character_id)
		app.overlays.popup(UI.t("UI_DATE_DONE"), UI.t("UI_DATE_DONE_BODY") % [job.title(), c.display_name(), r.affection, UI.num(r.fans)], [[UI.t("UI_LOVED_IT"), back]])
		if r.new_level > 0:
			app.overlays.popup(UI.t("UI_RELATION_UP") % [GameState.player_name, c.display_name(), GameState.relationships.level_name(c.id)], UI.t("UI_RELATION_UP_BODY"), [[UI.t("UI_YES"), Callable()]])
			app.overlays.dialogue([DialogueLine.said(c.name_key, c.line_for_level(r.new_level))])
	else:
		var extra := UI.t("UI_STYLE_BONUS_LINE") % r.style_bonus if r.style_bonus > 0 else ""
		app.overlays.popup(UI.t("UI_JOB_DONE"), UI.t("UI_JOB_DONE_BODY") % [job.title(), UI.num(r.money), UI.num(r.fans), extra], [[UI.t("UI_GREAT"), back]])
	ranks_gained(rank_before)
	check_missions()


## Habla con alguien por su historia: muestra la conversación y el siguiente paso o el premio.
func talk(character_id: String) -> void:
	var rank_before := GameState.fame.rank
	var r := GameState.talk_to(character_id)
	if r.story == null or not r.ok:
		return
	app.overlays.dialogue(r.step.lines)
	if r.finished:
		Sound.sfx("fanfare")
		var parts := []
		if r.story.reward_money > 0:
			parts.append("+$" + UI.num(r.story.reward_money))
		if r.story.reward_fans > 0:
			parts.append(UI.t("UI_PLUS_FANS") % UI.num(r.story.reward_fans))
		if r.story.reward_stars > 0:
			parts.append(UI.t("UI_PLUS_STARS") % r.story.reward_stars)
		app.overlays.popup(UI.t("UI_SIDE_DONE"), "%s\n\n%s" % [r.story.title(), "  ·  ".join(parts)], [[UI.t("UI_NICE"), app.refresh]])
		ranks_gained(rank_before)
		check_missions()
	else:
		var next := Db.character(r.next_who)
		app.overlays.popup(UI.t("UI_SIDE_NEXT") % next.display_name(), where_text(next), [[UI.t("UI_LETS_GO"), app.refresh]])


## "Ahora está en ... · Mañana: ... · Tarde: ... · Noche: ..."
static func where_text(c: CharacterData) -> String:
	var loc := GameState.whereabouts(c)
	var now := UI.t("UI_IS_AT") % loc.display_name()
	if loc.city_id != GameState.current_city:
		now = UI.t("UI_IS_AT_CITY") % [loc.display_name(), Db.city(loc.city_id).display_name()]
	var names := []
	for p in Clock.PERIODS:
		names.append(Db.location(c.location_at(p)).display_name())
	return now + "\n" + UI.t("UI_SCHEDULE") % names


## Celebración de noviazgo, compromiso o boda: los dos juntos, con estrellas.
func romance(c: CharacterData) -> void:
	var stage := GameState.relationships.stage
	app.overlays.custom(func(dim: ColorRect) -> void:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 40, 36))
		panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel.grow_vertical = Control.GROW_DIRECTION_BOTH
		dim.add_child(panel)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 16)
		panel.add_child(v)
		var t := UI.title(UI.t("UI_ROMANCE_TITLE_%d" % stage), 56, UI.PINK)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", -40)
		v.add_child(row)
		row.add_child(PersonArt.full(GameState.art_id(), GameState.look(), 260, 540, true))
		var groom := GameState.relationships.groom_suit
		var art := groom if stage == Relationships.Stage.MARRIED and groom != "" else c.id
		row.add_child(PersonArt.full(art, c.look, 260, 540, true))
		v.add_child(UI.label(UI.with_name(UI.t("UI_ROMANCE_BODY_%d" % stage) % c.display_name()), 30, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
		var b := UI.button(UI.t("UI_ROMANCE_OK"), app.overlays.close.bind(dim, check_missions), 90)
		v.add_child(b)
		panel.add_child(Sparkles.create(16, 34, stage))
		Fx.pop_in(panel)
		for i in 3:
			Fx.star_burst(Vector2(560 + i * 400, 300 + (i % 2) * 200), 30, true))


## Regalo diario al entrar a la partida (si no se recogió hoy).
func offer_daily() -> void:
	if not GameState.daily.can_claim():
		return
	var day := GameState.daily.today_index() + 1
	app.overlays.popup(UI.t("UI_DAILY_TITLE") % day, UI.t("UI_DAILY_BODY") % GameState.reward_text(GameState.daily.today_reward()),
		[[UI.t("UI_DAILY_CLAIM"), func() -> void:
			GameState.claim_daily()
			Fx.star_burst(app.get_viewport_rect().get_center(), 30, true)
			app.refresh()]])
