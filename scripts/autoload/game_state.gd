extends Node
## La partida en curso (autoload "GameState").
##
## No guarda los datos directamente: está COMPUESTA por partes pequeñas (scripts/state/),
## cada una con sus datos y sus reglas:
##   energy (Energy)  fame (Fame)  wardrobe (Wardrobe)  relationships (Relationships)
##   work (Work)  agenda (Agenda)  story (StoryProgress)  contests (ContestRecord)
##   sides (SideStories: las historias entre personajes)
##   "Mi vida": daily (Daily), beauty (Beauty), home (Home), pets (Pets), events (Events), feed (Feed)
## Para leer algo, la interfaz va directo a la parte: GameState.fame.money, GameState.wardrobe.look().
## Aquí solo quedan las acciones que tocan VARIAS partes a la vez (trabajar, comprar, viajar,
## concursar, misiones) y el guardado. Cada parte avisa con su señal "changed"; GameState
## guarda la partida una vez por cuadro y reenvía "changed" a la interfaz.

signal changed      ## algo de la partida cambió (la interfaz se redibuja)
signal tick         ## pasa un segundo (para relojes de energía)
signal passive_fans_added(rank_before: int)
signal got_something   ## ganaste algo (dinero, fans, estrellas o una prenda): Laura da un saltito

var slot := 0                 ## espacio de partida abierto (0 = ninguno, en el menú)
var save_path := ""            ## "" = no se guarda (todavía no se eligió partida)
const COFFEE_ENERGY := 25
const COFFEE_STARS := 1
const SELFIE_POST_IN_PROGRESS := -2
const DATE_BASE_AFFECTION := 12
const DATE_AFFECTION_PER_STYLE := 2

enum TapResult { NO_ENERGY, FULL, PROGRESS, COMPLETE }
enum BuyResult { OK, NO_MONEY, NO_STARS }
enum TravelResult { OK, LOCKED, NO_MONEY }
enum RomanceResult { OK, LOW_AFFECTION, NO_MONEY, TAKEN, NEED_LOOK, DONE, NOT_THE_ONE }

var player_name := "Laura"
var current_city := "brillo"

var energy := Energy.new()
var fame := Fame.new()
var wardrobe := Wardrobe.new()
var relationships := Relationships.new()
var work := Work.new()
var agenda := Agenda.new()
var story := StoryProgress.new()
var contests := ContestRecord.new()
var sides := SideStories.new()
var daily := Daily.new()
var beauty := Beauty.new()
var home := Home.new()
var pets := Pets.new()
var events := Events.new()
var feed := Feed.new()

var _save_queued := false
var _loading := false
var _quiet := false   ## premios que no hacen saltar a Laura (los fans que llegan de a poco)
var _application_paused := false
var last_coffee_day := -1


func _ready() -> void:
	sides.progress = story
	fame.rewarded.connect(_on_got_something)
	wardrobe.item_added.connect(func(_id: String) -> void: _on_got_something())
	for part in parts():
		part.changed.connect(_on_part_changed)
	fame.rank_reached.connect(func(_r: int) -> void: energy.refill())
	SaveSlots.migrate_legacy()
	_new_game()
	agenda.refresh(current_city, fame.rank)
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(_on_tick)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_application_paused = true
		save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_application_paused = false


func _on_got_something() -> void:
	if not _loading and not _quiet:
		got_something.emit()


## Todas las partes, en el orden en que se guardan y se cargan.
func parts() -> Array[StatePart]:
	return [energy, fame, wardrobe, relationships, agenda, work, story, contests, sides,
		daily, beauty, home, pets, events, feed]


func _new_game() -> void:
	_loading = true
	player_name = "Laura"
	current_city = Db.start_city
	for part in parts():
		part.reset()
	energy.unlimited = false
	story.no_wait = false
	_loading = false


func _on_tick() -> void:
	energy.regen()
	if slot != 0 and not _application_paused:
		var rank_before := fame.rank
		var growing := not feed.can_post_selfie()
		var gained := feed.advance_fan_growth()
		if gained > 0:
			_quiet = true   # los fans van llegando de a poco: Laura no salta cada segundo
			fame.add_rewards(0, gained)
			_quiet = false
			passive_fans_added.emit(rank_before)
		if growing and feed.can_post_selfie():
			got_something.emit()   # ya llegaron todos los fans de la selfie
	tick.emit()


func _on_part_changed() -> void:
	if _loading:
		return
	changed.emit()
	if not _save_queued:
		_save_queued = true
		_save_later.call_deferred()


func _save_later() -> void:
	_save_queued = false
	save_game()


# ---------- Perfil ----------

func set_player_name(new_name: String) -> void:
	new_name = new_name.strip_edges()
	if new_name.is_empty():
		return
	player_name = new_name
	_on_part_changed()
	if player_name.to_lower() == "testing":
		_apply_testing_profile()


func ranking() -> Array[Dictionary]:
	return fame.ranking(player_name)


func drink_coffee() -> bool:
	if player_name.to_lower() == "testing":
		energy.add(COFFEE_ENERGY)
		return true
	if last_coffee_day == Clock.day():
		return false
	if not fame.spend_stars(COFFEE_STARS):
		return false
	last_coffee_day = Clock.day()
	energy.add(COFFEE_ENERGY)
	return true


func _apply_testing_profile() -> void:
	_loading = true
	energy.unlimited = true
	story.no_wait = true
	energy.refill()
	fame.money = 999999999
	fame.stars = 999999
	fame.fans = Db.ranks[-1].fans if not Db.ranks.is_empty() else 8000000
	fame.rank = Db.ranks.size() - 1 if not Db.ranks.is_empty() else 0

	for it in Db.items:
		wardrobe.add(it.id)
	for id in Db.start_outfit:
		wardrobe.outfit[id] = str(Db.start_outfit[id])

	for h in Db.homes:
		if not home.owns_home(h.id):
			home.add_home(h.id)
	home.current = Db.homes[-1].id if not Db.homes.is_empty() else Home.START_HOME

	for it in Db.decor:
		if not home.owns_decor(it.id):
			home.add_decor(it.id)

	for pet in Db.pets:
		if not pets.owns(pet.id):
			pets.adopt(pet.id)
	if not Db.pets.is_empty():
		pets.choose(Db.pets[-1].id)

	for character in Db.characters:
		if character.dateable:
			relationships.affection[character.id] = Relationships.MAX_AFFECTION
	relationships.partner = "johan"
	relationships.stage = Relationships.Stage.MARRIED

	story.intro_seen = true
	story.mission_index = Db.missions.size()
	story.count = 0
	for s in Db.side_stories:
		if not sides.done.has(s.id):
			sides.done.append(s.id)
	sides.step.clear()

	for job in Db.jobs:
		work.completed[job.id] = 999
	for date in Db.dates:
		work.completed[date.id] = 999

	contests.entered = 999
	contests.won = 999
	events.week = Clock.week()
	events.progress = 999999
	events.claimed = 0
	daily.last_day = -1
	daily.streak = 0
	_loading = false
	save_game()
	changed.emit()


# ---------- Trabajos y citas ----------

## Busca trabajos, citas y encargos de la Agenda.
func get_job(id: String) -> JobData:
	var j := Db.job(id)
	return j if j else agenda.find(id)


func active_job() -> JobData:
	return get_job(work.active_id) if work.active_id != "" else null


func is_location_open(loc: LocationData) -> bool:
	return fame.rank >= loc.min_rank


## Empieza (o retoma) un trabajo. No empieza uno que todavía está descansando (work.wait_left).
func start_job(id: String) -> bool:
	var job := get_job(id)
	if job == null or (work.active_id != id and work.wait_left(job) > 0):
		return false
	work.start(job)
	return true


## Un toque en una tarea del trabajo activo.
func tap_task(index: int) -> TapResult:
	return play_task(index, 1)


## Una partida de minijuego en una tarea: gasta 1 de energía y avanza `steps` pasos.
func play_task(index: int, steps: int) -> TapResult:
	var job := active_job()
	if job == null or work.task_done(job, index):
		return TapResult.FULL
	if not energy.spend(1):
		return TapResult.NO_ENERGY
	work.advance(index, steps, job.tasks[index].taps)
	if not work.all_done(job):
		return TapResult.PROGRESS
	work.finish(job)
	if job.is_gig:
		agenda.replace(job.id, current_city, fame.rank)
	return TapResult.COMPLETE


## Fans que da un trabajo con el look que llevas puesto (y tu mascota).
func fans_with_bonus(job: JobData) -> int:
	return job.fans * (100 + wardrobe.style_bonus_percent(job.style) + pets.bonus()) / 100


## Afecto que da una cita (más si vas vestida con su estilo).
func date_affection(job: JobData) -> int:
	return DATE_BASE_AFFECTION + DATE_AFFECTION_PER_STYLE * wardrobe.style_matches(job.style)


## Entrega los premios de un trabajo o cita terminado y lo cuenta para la misión.
func collect_job_rewards(job: JobData) -> JobRewards:
	var r := JobRewards.new()
	r.money = job.money
	r.fans = fans_with_bonus(job)
	r.style_bonus = wardrobe.style_bonus_percent(job.style)
	r.ranks_gained = fame.add_rewards(r.money, r.fans)
	if job.is_date():
		r.affection = date_affection(job)
		r.new_level = relationships.add(job.character_id, r.affection)
		record_event("date", {"char": job.character_id, "location": job.location_id})
	else:
		var loc := Db.location(job.location_id)
		record_event("job", {"location": job.location_id, "job": job.id, "city": loc.city_id if loc else ""})
	return r


# ---------- Ropa y belleza ----------

## Cómo se ve la protagonista: su ropa (override = probarse prendas) y su maquillaje
## (makeup = probarse colores del salón, {tipo: "#color"}).
func look(override: Dictionary = {}, makeup: Dictionary = {}) -> Look:
	var l := wardrobe.look(override)
	beauty.apply_to(l, makeup)
	return l


## El dibujo de la protagonista en las escenas (art/people/laura_<estilo>.png): el de su estilo
## dominante, o el de novia con el vestido de novia. El Armario y la Tienda usan la muñeca.
func art_id(override: Dictionary = {}) -> String:
	return wardrobe.art_id(override)


## Pagar un color en el salón de belleza ("" = volver al natural, gratis).
func apply_makeup(kind: String, hex: String) -> BuyResult:
	if hex != "" and hex != beauty.get_color(kind):
		var p := Beauty.price(kind, hex)
		var r := pay(int(p[0]), bool(p[1]))
		if r != BuyResult.OK:
			return r
	beauty.set_color(kind, hex)
	return BuyResult.OK


## Cobra un precio en dinero o estrellas.
func pay(amount: int, in_stars: bool) -> BuyResult:
	if in_stars:
		return BuyResult.OK if fame.spend_stars(amount) else BuyResult.NO_STARS
	return BuyResult.OK if fame.spend_money(amount) else BuyResult.NO_MONEY


## Entrega un premio {money, stars, fans, energy, item}. Devuelve los rangos subidos.
func grant(reward: Dictionary) -> int:
	if reward.has("energy"):
		energy.add(int(reward["energy"]))
	if reward.has("item") and Db.item(str(reward["item"])):
		wardrobe.add(str(reward["item"]))
	return fame.add_rewards(int(reward.get("money", 0)), int(reward.get("fans", 0)), int(reward.get("stars", 0)))


## Texto corto de un premio: "+300 $  ·  +2 estrellas".
static func reward_text(reward: Dictionary) -> String:
	var parts: Array[String] = []
	if reward.has("money"):
		parts.append(TranslationServer.translate("UI_REWARD_MONEY") % UI.num(int(reward["money"])))
	if reward.has("stars"):
		parts.append(TranslationServer.translate("UI_REWARD_STARS") % int(reward["stars"]))
	if reward.has("fans"):
		parts.append(TranslationServer.translate("UI_REWARD_FANS") % UI.num(int(reward["fans"])))
	if reward.has("energy"):
		parts.append(TranslationServer.translate("UI_REWARD_ENERGY") % int(reward["energy"]))
	if reward.has("item") and Db.item(str(reward["item"])):
		parts.append(Db.item(str(reward["item"])).display_name())
	return "  ·  ".join(parts)


# ---------- Ropa ----------

func buy_item(id: String) -> BuyResult:
	var it := Db.item(id)
	if it == null or wardrobe.is_owned(id):
		return BuyResult.OK
	if it.currency == ClothingItem.Currency.STARS:
		if not fame.spend_stars(it.price):
			return BuyResult.NO_STARS
	elif not fame.spend_money(it.price):
		return BuyResult.NO_MONEY
	wardrobe.add(id)
	wardrobe.equip(id)
	record_event("buy", {"style": it.style})
	return BuyResult.OK


# ---------- Misiones ----------

## Avisa de algo que pasó ("job", "date", "buy", "contest_win", "travel").
func record_event(kind: String, info: Dictionary = {}) -> void:
	story.record(kind, info)
	events.record(kind)
	_post_about(kind, info)


## [lo que llevas, lo que se necesita]
func mission_progress(m: MissionData = null) -> Array[int]:
	if m == null:
		m = story.current()
	if m == null:
		return [0, 0]
	var goal := m.goal
	var need := int(goal.get("value", goal.get("count", 1)))
	match m.goal_type():
		"rank":
			return [fame.rank, need]
		"fans":
			return [fame.fans, need]
		"wear_style":
			return [wardrobe.style_matches(str(goal["style"])), need]
		"affection_any":
			var best_any := 0
			for k in goal.get("chars", []):
				best_any = maxi(best_any, relationships.of(str(k)))
			return [best_any, need]
		"affection":
			return [relationships.best(), need]
		"ranking":
			return [1 if fame.ranking_position() <= need else 0, 1]
	return [story.count, need]


func mission_done() -> bool:
	var m := story.current()
	if m == null or story.locked():
		return false
	var p := mission_progress(m)
	return p[0] >= p[1]


## Entrega el premio y pasa a la siguiente misión. Devuelve la misión terminada.
func complete_mission() -> MissionData:
	var m := story.current()
	if m == null:
		return null
	story.advance()
	fame.add_rewards(m.reward_money, m.reward_fans, m.reward_stars)
	return m


# ---------- Gente e historias entre personajes ----------

## Quién está ahora en un lugar (según la hora del día).
func people_at(location_id: String) -> Array[CharacterData]:
	var out: Array[CharacterData] = []
	for c in Db.characters:
		if character_location_id(c) == location_id and has_appeared(c):
			out.append(c)
	return out


func character_location_id(c: CharacterData, period: String = Clock.period()) -> String:
	var city_route: Dictionary = c.city_schedules.get(current_city, {})
	if city_route.is_empty() or not story.reached(str(city_route.get("from_mission", ""))):
		return c.location_at(period)
	var route_schedule: Dictionary = city_route.get("schedule", {})
	return str(route_schedule.get(period, c.location_at(period)))


## Si esta persona ya salió en la historia (algunos llegan a mitad, como Johan).
## En partidas viejas, quien ya tiene afecto cuenta como aparecido.
func has_appeared(c: CharacterData) -> bool:
	return story.reached(c.appears_at) or relationships.of(c.id) > 0


## Dónde está ahora una persona.
func whereabouts(c: CharacterData) -> LocationData:
	return Db.location(character_location_id(c))


func side_story_for(character_id: String) -> SideStory:
	return sides.story_for(character_id, fame.rank)


## Si se cumple lo que pide un paso. Devuelve [lo que llevas, lo que se necesita].
func need_progress(st: SideStep) -> Array[int]:
	var value := int(st.need.get("value", 0))
	match st.need_kind():
		"style":
			return [wardrobe.style_matches(str(st.need["style"])), value]
		"money":
			return [mini(fame.money, value), value]
		"affection":
			return [relationships.of(str(st.need["char"])), value]
	return [1, 1]


func need_met(st: SideStep) -> bool:
	var p := need_progress(st)
	return p[0] >= p[1]


## Hablar con alguien por su historia: si se cumple lo que pide, avanza (y paga o premia).
func talk_to(character_id: String) -> TalkResult:
	var r := TalkResult.new()
	r.story = side_story_for(character_id)
	if r.story == null:
		return r
	r.step = sides.current_step(r.story, fame.rank)
	r.started = sides.status(r.story, fame.rank) == SideStories.Status.AVAILABLE
	if not need_met(r.step):
		return r
	r.ok = true
	if r.step.need_kind() == "money":
		fame.spend_money(int(r.step.need["value"]))
	r.finished = sides.advance(r.story)
	if r.finished:
		for cid in r.story.reward_affection:
			relationships.add(str(cid), int(r.story.reward_affection[cid]))
		fame.add_rewards(r.story.reward_money, r.story.reward_fans, r.story.reward_stars)
		record_event("side_story", {"story": r.story.id})
	else:
		r.next_who = sides.current_step(r.story, fame.rank).who
	return r


# ---------- Ciudades ----------

func city() -> CityData:
	return Db.city(current_city)


func city_locations() -> Array[LocationData]:
	return Db.locations_in(current_city)


func travel(city_id: String) -> TravelResult:
	var c := Db.city(city_id)
	if fame.rank < c.min_rank:
		return TravelResult.LOCKED
	if city_id == current_city:
		return TravelResult.OK
	if not fame.spend_money(c.cost):
		return TravelResult.NO_MONEY
	current_city = city_id
	agenda.refresh(current_city, fame.rank)
	record_event("travel", {"city": city_id})
	return TravelResult.OK


# ---------- Duelo de Estilo ----------

func play_contest(tier_index: int) -> ContestResult:
	if not energy.spend(Db.contest_energy):
		return ContestResult.new()
	var tier := Db.contest_tiers[tier_index]
	var theme := contests.theme()
	var res := ContestJudge.judge(tier, theme, wardrobe.style_matches(theme.style), fame.rank)
	contests.add_result(res)
	if res.won:
		fame.add_rewards(tier.money, tier.fans, tier.stars)
		record_event("contest_win")
	else:
		fame.add_rewards(0, tier.fans / 10)
	return res


# ---------- Regalo diario y evento de la semana ----------

## Recoge el regalo de hoy. Devuelve el premio ({} si ya se recogió).
func claim_daily() -> Dictionary:
	var r := daily.claim()
	if not r.is_empty():
		grant(r)
	return r


func claim_event() -> Dictionary:
	var r := events.claim_next()
	if not r.is_empty():
		grant(r)
	return r


# ---------- Casa ----------

func _can_buy(p: Priced) -> bool:
	return p != null and fame.rank >= p.min_rank


func buy_home(id: String) -> BuyResult:
	var h := Db.home(id)
	if not _can_buy(h) or home.owns_home(id):
		home.move_to(id)
		return BuyResult.OK
	var r := pay(h.price, h.in_stars)
	if r == BuyResult.OK:
		home.add_home(id)
		fame.add_rewards(0, h.fans)
		record_event("home", {"home": id})
	return r


func buy_decor(id: String) -> BuyResult:
	var it := Db.decor_item(id)
	if it == null or home.owns_decor(id):
		home.place(id)
		return BuyResult.OK
	var r := pay(it.price, it.in_stars)
	if r == BuyResult.OK:
		home.add_decor(id)
	return r


## Descansa en casa: recarga energía según la comodidad. Devuelve cuánta (0 = todavía no se puede).
func rest_at_home() -> int:
	if not home.rest():
		return 0
	var gained := mini(home.rest_energy(), Energy.MAX - energy.current)
	energy.add(home.rest_energy())
	return gained


# ---------- Mascotas ----------

func adopt_pet(id: String) -> BuyResult:
	var p := Db.pet(id)
	if not _can_buy(p) or pets.owns(id):
		pets.choose(id)
		return BuyResult.OK
	var r := pay(p.price, p.in_stars)
	if r == BuyResult.OK:
		pets.adopt(id)
		record_event("pet", {"pet": id})
	return r


## Jugar con la mascota: regala una estrella cada pocas horas.
func play_with_pet() -> bool:
	if not pets.play():
		return false
	fame.add_rewards(0, 0, 1)
	return true


# ---------- Redes sociales ----------

## Fans que daría una selfie ahora (más si vas vestida con el estilo de moda).
func selfie_fans() -> int:
	var base := 25 * (fame.rank + 1) * (fame.rank + 1)
	return base * (100 + 20 * wardrobe.style_matches(Feed.trend_style())) / 100


## Publica una selfie con el look de ahora. Devuelve los fans que irán llegando.
func post_selfie() -> int:
	if not feed.can_post_selfie():
		return SELFIE_POST_IN_PROGRESS
	if not energy.spend(int(Db.feed.get("selfie_energy", 3))):
		return -1
	var gained := selfie_fans()
	var started := feed.start_fan_growth(gained)   # no va dentro de assert(): en el juego exportado se borraría
	if not started:
		push_warning("La selfie no pudo empezar a sumar fans.")
	record_event("selfie", {"style": Feed.trend_style()})
	return gained


## Crea la publicación que corresponde a algo que pasó (si es algo que se publica).
func _post_about(kind: String, info: Dictionary) -> void:
	var loc := Db.location(str(info.get("location", "")))
	var bg := loc.bg if loc else (city().bg if city() else "")
	match kind:
		"selfie":
			feed.add("selfie", "FEED_POST_SELFIE", [Db.style_keys.get(str(info.get("style", "")), "")], bg, fame.fans)
		"job":
			if loc:
				feed.add("job", "FEED_POST_JOB", [loc.name_key], bg, fame.fans)
		"date":
			var c := Db.character(str(info.get("char", "")))
			if c:
				feed.add("date", "FEED_POST_DATE", [c.name_key], bg, fame.fans, c.id)
		"contest_win":
			feed.add("contest", "FEED_POST_CONTEST", [], "pasarela", fame.fans)
		"travel":
			var cc := Db.city(str(info.get("city", "")))
			if cc:
				feed.add("travel", "FEED_POST_TRAVEL", [cc.name_key], cc.bg, fame.fans)
		"home":
			var h := Db.home(str(info.get("home", "")))
			if h:
				feed.add("home", "FEED_POST_HOME", [h.name_key], "home:" + h.art, fame.fans)
		"pet":
			var p := Db.pet(str(info.get("pet", "")))
			if p:
				feed.add("pet", "FEED_POST_PET", [p.name_key], "home:" + home.home().art, fame.fans)
		"romance":
			var who := Db.character(str(info.get("char", "")))
			if who:
				feed.add("romance", "FEED_POST_STAGE_%d" % int(info.get("stage", 1)), [who.name_key], bg, fame.fans, who.id)


# ---------- Noviazgo, compromiso y boda ----------

## Qué hace falta para el siguiente paso con alguien: {"stage": a qué etapa, "affection", "money", "look"}.
func romance_next(id: String) -> Dictionary:
	var st := relationships.stage_of(id)
	var rc := Db.romance
	match st:
		Relationships.Stage.NONE:
			return {"stage": 1, "affection": int(rc.get("dating_affection", 50)), "money": 0}
		Relationships.Stage.DATING:
			return {"stage": 2, "affection": Relationships.MAX_AFFECTION, "money": int(rc.get("ring_price", 5000))}
		Relationships.Stage.ENGAGED:
			return {"stage": 3, "affection": Relationships.MAX_AFFECTION, "money": int(rc.get("wedding_price", 20000)),
				"look": str(rc.get("wedding_style", "elegante")), "points": int(rc.get("wedding_points", 2))}
	return {}


## El novio final de la historia (life.json -> romance.the_one). Con los demás, solo amistad y citas.
func is_the_one(id: String) -> bool:
	var one := str(Db.romance.get("the_one", ""))
	return one == "" or one == id


func can_advance_romance(id: String) -> RomanceResult:
	var next := romance_next(id)
	if next.is_empty():
		return RomanceResult.DONE
	if not is_the_one(id):
		return RomanceResult.NOT_THE_ONE
	if relationships.partner != "" and relationships.partner != id:
		return RomanceResult.TAKEN
	if relationships.of(id) < int(next["affection"]):
		return RomanceResult.LOW_AFFECTION
	if fame.money < int(next["money"]):
		return RomanceResult.NO_MONEY
	if next.has("look") and wardrobe.style_matches(str(next["look"])) < int(next["points"]):
		return RomanceResult.NEED_LOOK
	return RomanceResult.OK


## Pedir noviazgo, comprometerse o casarse (según la etapa). Paga, premia y publica.
func advance_romance(id: String) -> RomanceResult:
	var r := can_advance_romance(id)
	if r != RomanceResult.OK:
		return r
	var next := romance_next(id)
	fame.spend_money(int(next["money"]))
	relationships.advance(id)
	var rc := Db.romance
	match relationships.stage:
		Relationships.Stage.DATING:
			fame.add_rewards(0, int(rc.get("dating_fans", 0)))
		Relationships.Stage.ENGAGED:
			fame.add_rewards(0, int(rc.get("engaged_fans", 0)), int(rc.get("engaged_stars", 0)))
		Relationships.Stage.MARRIED:
			fame.add_rewards(0, int(rc.get("wedding_fans", 0)), int(rc.get("wedding_stars", 0)))
	var c := Db.character(id)
	var loc := whereabouts(c) if c else null
	record_event("romance", {"char": id, "stage": relationships.stage, "location": loc.id if loc else ""})
	return RomanceResult.OK


# ---------- Guardado ----------

func save_game() -> void:
	if save_path != "":
		SaveGame.write(save_path, to_save())


## Abre una partida guardada.
func open_slot(n: int) -> void:
	slot = n
	save_path = SaveSlots.path(n)
	_new_game()
	load_game()
	agenda.refresh(current_city, fame.rank)
	energy.regen()
	Settings.set_last_slot(n)
	changed.emit()


## Empieza una partida nueva en un espacio (borra lo que hubiera).
func new_game_in_slot(n: int) -> void:
	slot = n
	save_path = SaveSlots.path(n)
	Settings.set_last_slot(n)
	reset_game()


func delete_slot(n: int) -> void:
	SaveSlots.erase(n)
	if n == slot:
		slot = 0
		save_path = ""
	if Settings.last_slot == n:
		Settings.set_last_slot(0)


## Vuelve al menú: deja de guardar en la partida (ya quedó guardada).
func close_slot() -> void:
	save_game()
	slot = 0
	save_path = ""


func load_game() -> void:
	var d := SaveGame.read(save_path)
	if not d.is_empty():
		from_save(d)


func reset_game() -> void:
	SaveGame.erase(save_path)
	_new_game()
	last_coffee_day = -1
	agenda.refresh(current_city, fame.rank)
	save_game()
	changed.emit()


## Toda la partida en un diccionario plano (cada parte escribe sus claves).
func to_save() -> Dictionary:
	var d := {"version": SaveGame.VERSION, "player_name": player_name, "current_city": current_city,
		"saved_at": int(Time.get_unix_time_from_system()), "last_coffee_day": last_coffee_day}
	for part in parts():
		part.save_into(d)
	return d


func from_save(d: Dictionary) -> void:
	_loading = true
	player_name = str(d.get("player_name", player_name))
	current_city = str(d.get("current_city", Db.start_city))
	last_coffee_day = int(d.get("last_coffee_day", -1))
	if Db.city(current_city) == null:
		current_city = Db.start_city
	for part in parts():
		part.load_from(d)
	if work.active_id != "" and get_job(work.active_id) == null:
		work.cancel()
	_loading = false
	energy.unlimited = false
	story.no_wait = false
	if player_name.to_lower() == "testing":
		_apply_testing_profile()
