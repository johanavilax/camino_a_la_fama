class_name LocationScreen
extends Screen
## Un lugar por dentro. Cada persona del lugar (un cliente con trabajo, un chico para citas
## o alguien del elenco) está en su propia zona: Laura a la izquierda, la persona a la derecha
## y en medio el globo con lo que dice y lo que ofrece. Se cambia de zona con las flechas
## de los lados; arriba, un título mágico dice quién está.
## Quién está depende de la hora del día; "!" marca a quien tiene una historia para ti.


## Alguien que está en el lugar: un cliente (job) o un chico (character).
class Encounter:
	var job: JobData
	var character: CharacterData

	func label() -> String:
		if character == null:
			return job.title()
		return character.display_name() + (" !" if GameState.side_story_for(character.id) else "")

	## Dibujo ilustrado: el de la persona, o uno de los clientes (elegido por el trabajo).
	func art_id() -> String:
		if character:
			return character.id
		return PersonArt.client_for(job.id, job.style)

	func look() -> Look:
		return character.look if character else Look.random_client(job.id, job.style)


var location: LocationData
var zone := 0


func _init(location_id: String, start_zone: int = -1) -> void:
	super()
	location = Db.location(location_id)
	zone = start_zone


func background() -> String:
	return location.bg


func encounters() -> Array[Encounter]:
	var out: Array[Encounter] = []
	for id in location.job_ids:
		var j := Db.job(id)
		if j:
			var e := Encounter.new()
			e.job = j
			out.append(e)
	for c in GameState.people_at(location.id):
		var e := Encounter.new()
		e.character = c
		out.append(e)
	return out


func build() -> void:
	var people := encounters()
	_pick_zone(people)
	header(location.display_name(), "", func() -> void: app.go(MapScreen.new()))
	if people.is_empty():
		return
	var who := people[zone]
	if who.character and who.character.dateable:
		GameState.relationships.meet(who.character.id)
	app.zoom_location_bg(location.bg, (zone % 3) + 1, 0.5 if people.size() <= 1 else float(zone) / float(people.size() - 1), zone % 2 == 0)
	_zone_title(people)

	var row := UI.hbox(self, 20)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var n := people.size()
	if n > 1:
		row.add_child(_arrow("<", (zone - 1 + n) % n))
	var me := PersonArt.full(GameState.art_id(), GameState.look(), 320, 690)
	me.add_to_group(Fx.PLAYER_GROUP)
	me.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(me)
	var mid := UI.vbox(row, 0)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	var other := PersonArt.full(who.art_id(), who.look(), 320, 690)
	other.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(other)
	if n > 1:
		row.add_child(_arrow(">", (zone + 1) % n))

	var speech := SpeechBubble.new(UI.PINK if who.character else location.color)
	mid.add_child(speech)
	if who.character and who.character.dateable:
		_date_offer(speech.body, who.character)
	elif who.character:
		_person_offer(speech.body, who.character)
	else:
		_job_offer(speech.body, who.job)


## Al entrar: la zona donde estabas, o la del trabajo a medias.
func _pick_zone(people: Array[Encounter]) -> void:
	if zone < 0:
		zone = int(app.location_zones.get(location.id, 0))
		for i in people.size():
			if people[i].job and people[i].job.id == GameState.work.active_id:
				zone = i
	zone = clampi(zone, 0, maxi(0, people.size() - 1))
	app.location_zones[location.id] = zone


func _go_zone(i: int) -> void:
	zone = i
	app.location_zones[location.id] = zone
	rebuild()


## Arriba: quién está en esta zona (título mágico) y en cuál vas (puntitos).
func _zone_title(people: Array[Encounter]) -> void:
	var who := people[zone]
	add_child(UI.magic_title(who.label(), 58))
	if people.size() <= 1:
		return
	var dots := UI.hbox(self, 10)
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in people.size():
		var d := UI.picture(UI.texture("res://art/ui/star.png"), 30 if i == zone else 20, 30 if i == zone else 20)
		d.modulate = Color.WHITE if i == zone else Color(1, 1, 1, 0.35)
		d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dots.add_child(d)


## Flecha grande de un lado para pasar a la zona de al lado.
func _arrow(text: String, to: int) -> Button:
	var b := UI.button(text, _go_zone.bind(to), 120, UI.PURPLE)
	b.custom_minimum_size = Vector2(110, 120)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 56)
	return b


func _speaker(v: VBoxContainer, name: String, sub: String, col: Color) -> void:
	v.add_child(UI.title(name, 40, col))
	if sub != "":
		v.add_child(UI.label(sub, 22, UI.MUTED))


func _job_offer(v: VBoxContainer, job: JobData) -> void:
	_speaker(v, job.client(), UI.t("UI_OFFERS_JOB"), UI.DARK)
	var locked := GameState.fame.rank < job.min_rank
	var active := GameState.work.active_id == job.id
	var said := ""
	if locked:
		said = UI.t("UI_SAY_LOCKED") % [GameState.player_name, job.title(), GameState.fame.rank_name(job.min_rank)]
	elif active:
		said = UI.t("UI_SAY_CONTINUE") % job.title()
	else:
		var hellos := ["UI_SAY_HELLO_1", "UI_SAY_HELLO_2", "UI_SAY_HELLO_3", "UI_SAY_HELLO_4"]
		said = UI.t(hellos[absi(hash(job.id)) % hellos.size()]) % GameState.player_name
		said += " " + UI.t("UI_SAY_OFFER") % [job.title(), UI.num(job.money)]
	v.add_child(UI.label("“%s”" % said, 30, UI.DARK))
	var bonus := GameState.wardrobe.style_bonus_percent(job.style)
	v.add_child(UI.label(UI.t("UI_OFFER_DETAILS") % [UI.num(job.fans), job.energy_cost(), Db.style_name(job.style)], 24, UI.MUTED))
	v.add_child(UI.label(UI.t("UI_LOOK_BONUS") % bonus if bonus > 0 else UI.t("UI_LOOK_NO_MATCH"), 22, UI.GREEN if bonus > 0 else UI.MUTED))
	var btns := UI.hbox(v, 14)
	if locked:
		btns.add_child(UI.disabled_button(UI.t("UI_NEEDS_RANK") % GameState.fame.rank_name(job.min_rank)))
	elif not active and GameState.work.wait_left(job) > 0:
		btns.add_child(UI.disabled_button(UI.t("UI_JOB_RESTING") % Clock.span_text(GameState.work.wait_left(job))))
	else:
		btns.add_child(UI.button(UI.t("UI_CONTINUE") if active else UI.t("UI_ACCEPT"), app.open_job.bind(job.id), 84))
		if bonus == 0:
			btns.add_child(UI.button(UI.t("UI_CHANGE_LOOK"), func() -> void: app.go(WardrobeScreen.new(false)), 84, UI.PURPLE))


func _date_offer(v: VBoxContainer, c: CharacterData) -> void:
	var date := Db.date_for(c.id)
	_speaker(v, c.display_name(), GameState.relationships.level_name(c.id), UI.PINK)
	v.add_child(UI.label("“%s”" % UI.with_name(c.line_for_level(GameState.relationships.level(c.id))), 30, UI.DARK))
	var bar := UI.bar(UI.PINK, 18)
	bar.max_value = 100
	bar.value = GameState.relationships.of(c.id)
	v.add_child(bar)
	_story_offer(v, c)
	if date == null:
		return
	v.add_child(UI.label(UI.t("UI_DATE_DETAILS") % [date.title(), Db.style_name(date.style), date.energy_cost()], 22, UI.MUTED))
	var label := UI.t("UI_CONTINUE_DATE") if GameState.work.active_id == date.id else UI.t("UI_INVITE_DATE")
	var wait := GameState.work.wait_left(date)
	if GameState.work.active_id != date.id and wait > 0:
		v.add_child(UI.disabled_button(UI.t("UI_DATE_RESTING") % Clock.span_text(wait)))
	else:
		v.add_child(UI.button(label, app.open_job.bind(date.id), 84))


## Alguien del elenco: saluda según la hora y, si tiene una historia, te la cuenta.
func _person_offer(v: VBoxContainer, c: CharacterData) -> void:
	_speaker(v, c.display_name(), c.description(), UI.PURPLE)
	if GameState.side_story_for(c.id) == null:
		v.add_child(UI.label("“%s”" % UI.with_name(c.line_for_period(Clock.period())), 30, UI.DARK))
	_story_offer(v, c)


## La historia que esta persona tiene para ti: qué pide y el botón para hablar.
func _story_offer(v: VBoxContainer, c: CharacterData) -> void:
	var story := GameState.side_story_for(c.id)
	if story == null:
		return
	var st := GameState.sides.current_step(story, GameState.fame.rank)
	v.add_child(UI.label(UI.t("UI_STORY_TAG") % story.title(), 26, Color("#c98a00")))
	if GameState.sides.status(story, GameState.fame.rank) == SideStories.Status.AVAILABLE:
		v.add_child(UI.label(UI.with_name(story.description()), 24, UI.MUTED))
	if GameState.need_met(st):
		if st.need_kind() == "money":
			v.add_child(UI.label(UI.t("UI_NEED_MONEY") % UI.num(int(st.need["value"])), 24, UI.MUTED))
		v.add_child(UI.button(UI.t("UI_TALK"), _talk.bind(c.id), 84, UI.PURPLE))
		return
	v.add_child(UI.label(need_text(st), 24, UI.PINK))
	if st.need_kind() == "style":
		v.add_child(UI.button(UI.t("UI_CHANGE_LOOK"), func() -> void: app.go(WardrobeScreen.new(false)), 84, UI.PURPLE))


static func need_text(st: SideStep) -> String:
	var p := GameState.need_progress(st)
	match st.need_kind():
		"style":
			return UI.t("UI_NEED_STYLE") % [Db.style_name(str(st.need["style"])), p[0], p[1]]
		"money":
			return UI.t("UI_NEED_MONEY") % UI.num(p[1])
		"affection":
			return UI.t("UI_NEED_AFFECTION") % [p[1], Db.character(str(st.need["char"])).display_name()]
	return ""


func _talk(id: String) -> void:
	app.story.talk(id)
