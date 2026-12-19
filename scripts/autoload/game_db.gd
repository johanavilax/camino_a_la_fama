extends Node
## Base de datos del juego (autoload "Db"): lee los JSON de data/ y los convierte
## en modelos (scripts/models). Solo se lee: el progreso vive en GameState.
##
## Los textos de los JSON son claves de traducción; el texto real está en i18n/*.csv.

const DATA_DIR := "res://data/"
const LOCALE := "es"

var cities: Array[CityData] = []
var locations: Array[LocationData] = []
var jobs: Array[JobData] = []
var dates: Array[JobData] = []
var items: Array[ClothingItem] = []
var characters: Array[CharacterData] = []
var side_stories: Array[SideStory] = []
var ranks: Array[RankData] = []
var celebrities: Array[CelebrityData] = []
var missions: Array[MissionData] = []
var chapter_keys: Array[String] = []
var intro: Array[DialogueLine] = []
var rank_events := {}            # rango (int) -> Array[DialogueLine]
var style_keys := {}             # "casual" -> "STYLE_CASUAL"
var slots: Array[SlotData] = []
var poses: Array[PoseData] = []   ## poses de la Laura por piezas (data/poses.json)
var faces: Array[FaceData] = []
var creator := {}   # opciones al crear la protagonista: slot -> [ids de prendas]
var slot_groups: Array[Dictionary] = []   # [{"id": "acc", "name": "GROUP_ACC"}]
var relation_keys: Array[String] = []
var start_outfit := {}
var start_city := "brillo"
var contest_energy := 8
var repeat_hours := {"job": 4, "date": 8}   # horas antes de poder repetir un trabajo o una cita
var contest_themes: Array[ContestTheme] = []
var contest_tiers: Array[ContestTier] = []
var judge_keys: Array[String] = []
var gig_kinds: Array[Dictionary] = []   # [{"name": clave, "style": "casual"}]
var brand_keys: Array[String] = []
var gig_task_sets: Array = []           # [[clave, clave, clave], ...]
# "Mi vida" (data/life.json): casa, mascotas, salón, regalo diario, eventos, redes y boda
var homes: Array[HomeData] = []
var decor: Array[DecorData] = []
var decor_slots: Array[String] = []
var pets: Array[PetData] = []
var events: Array[EventData] = []
var daily_rewards: Array[Dictionary] = []
var makeup := {}      # "lips"/"shadow"/"blush"/"hair" -> {price, colors, stars}; "star_price"
var romance := {}     # requisitos y premios de noviazgo, compromiso y boda
var feed := {}        # fans, comentarios y costo de las selfies
var life := {}        # números sueltos (descanso en casa, juego con la mascota)

var _by_id := {}   # "tipo:id" -> modelo


func _ready() -> void:
	TranslationServer.set_locale(LOCALE)
	load_all()


func load_all() -> void:
	_by_id.clear()
	for d in _read("cities.json"):
		cities.append(_index("city", CityData.from_dict(d)))
	for d in _read("locations.json"):
		locations.append(_index("location", LocationData.from_dict(d)))
	for d in _read("jobs.json"):
		jobs.append(_index("job", JobData.from_dict(d)))
	for d in _read("dates.json"):
		dates.append(_index("job", JobData.from_dict(d)))
	for d in _read("items.json"):
		items.append(_index("item", ClothingItem.from_dict(d)))
	for d in _read("poses.json"):
		poses.append(_index("pose", PoseData.from_dict(d)))
	for d in _read("characters.json"):
		characters.append(_index("character", CharacterData.from_dict(d)))
	for d in _read("side_stories.json"):
		side_stories.append(SideStory.from_dict(d))
	for d in _read("ranks.json"):
		ranks.append(RankData.from_dict(d))
	for d in _read("celebrities.json"):
		celebrities.append(CelebrityData.from_dict(d))

	var story: Dictionary = _read("story.json")
	intro = DialogueLine.list_from(story.get("intro", []))
	for ch in story.get("chapters", []):
		chapter_keys.append(str(ch["title"]))
	for d in story.get("missions", []):
		missions.append(MissionData.from_dict(d))
	var events: Dictionary = story.get("rank_events", {})
	for r in events:
		rank_events[int(r)] = DialogueLine.list_from(events[r])

	var cfg: Dictionary = _read("config.json")
	style_keys = cfg.get("styles", {})
	for s in cfg.get("slots", []):
		slots.append(SlotData.from_dict(s))
	for fd in cfg.get("faces", []):
		faces.append(FaceData.from_dict(fd))
	creator = cfg.get("creator", {})
	for g in cfg.get("slot_groups", []):
		slot_groups.append(g)
	for k in cfg.get("relation_levels", []):
		relation_keys.append(str(k))
	start_outfit = cfg.get("start_outfit", {})
	repeat_hours = cfg.get("repeat_hours", repeat_hours)
	start_city = str(cfg.get("start_city", "brillo"))

	var contest: Dictionary = _read("contest.json")
	contest_energy = int(contest.get("energy", 8))
	for d in contest.get("themes", []):
		contest_themes.append(ContestTheme.from_dict(d))
	for d in contest.get("tiers", []):
		contest_tiers.append(ContestTier.from_dict(d))
	for k in contest.get("judges", []):
		judge_keys.append(str(k))

	var gigs: Dictionary = _read("gigs.json")
	for k in gigs.get("kinds", []):
		gig_kinds.append(k)
	for b in gigs.get("brands", []):
		brand_keys.append(str(b))
	gig_task_sets = gigs.get("task_sets", [])

	_load_life(_read("life.json"))


func _load_life(d: Dictionary) -> void:
	life = d
	for h in d.get("homes", []):
		homes.append(_index("home", HomeData.from_dict(h)))
	for x in d.get("decor", []):
		decor.append(_index("decor", DecorData.from_dict(x)))
	for s in d.get("decor_slots", []):
		decor_slots.append(str(s))
	for p in d.get("pets", []):
		pets.append(_index("pet", PetData.from_dict(p)))
	for e in d.get("events", []):
		events.append(_index("event", EventData.from_dict(e)))
	for r in d.get("daily", []):
		daily_rewards.append(r)
	makeup = d.get("makeup", {})
	romance = d.get("romance", {})
	feed = d.get("feed", {})


# ---------- Búsquedas ----------

func city(id: String) -> CityData:
	return _by_id.get("city:" + id, cities[0])


func location(id: String) -> LocationData:
	return _by_id.get("location:" + id, null)


func locations_in(city_id: String) -> Array[LocationData]:
	var out: Array[LocationData] = []
	for l in locations:
		if l.city_id == city_id:
			out.append(l)
	return out


## Trabajos y citas (los encargos de la Agenda los busca GameState).
func job(id: String) -> JobData:
	return _by_id.get("job:" + id, null)


func date_for(character_id: String) -> JobData:
	for d in dates:
		if d.character_id == character_id:
			return d
	return null


func item(id: String) -> ClothingItem:
	return _by_id.get("item:" + id, null)


func pose(id: String) -> PoseData:
	return _by_id.get("pose:" + id, null)


## La pose con la que se muestra un look: la lista que ya tiene ropa y a la que más le queda
## el estilo que domina. Por ahora solo "front" está lista.
func pose_for(style: String) -> PoseData:
	var best: PoseData = null
	for p in poses:
		if p.ready and (best == null or (style in p.fits and not style in best.fits)):
			best = p
	return best


func slot(id: String) -> SlotData:
	for s in slots:
		if s.id == id:
			return s
	return null


func slots_in_group(group: String) -> Array[SlotData]:
	var out: Array[SlotData] = []
	for s in slots:
		if s.group == group:
			out.append(s)
	return out


func items_for_slot(slot: String) -> Array[ClothingItem]:
	var out: Array[ClothingItem] = []
	for it in items:
		if it.slot == slot:
			out.append(it)
	return out


func home(id: String) -> HomeData:
	return _by_id.get("home:" + id, null)


func decor_item(id: String) -> DecorData:
	return _by_id.get("decor:" + id, null)


func decor_for_slot(slot: String) -> Array[DecorData]:
	var out: Array[DecorData] = []
	for x in decor:
		if x.slot == slot:
			out.append(x)
	return out


func pet(id: String) -> PetData:
	return _by_id.get("pet:" + id, null)


func event(id: String) -> EventData:
	return _by_id.get("event:" + id, null)


func character(id: String) -> CharacterData:
	return _by_id.get("character:" + id, null)


## Quién está en un lugar en un momento del día ("morning", "afternoon", "night").
func characters_at(location_id: String, period: String) -> Array[CharacterData]:
	var out: Array[CharacterData] = []
	for c in characters:
		if c.location_at(period) == location_id:
			out.append(c)
	return out


func side_story(id: String) -> SideStory:
	for s in side_stories:
		if s.id == id:
			return s
	return null


func style_name(style: String) -> String:
	return tr(str(style_keys.get(style, style)))


func chapter_title(index: int) -> String:
	return tr(chapter_keys[index]) if index < chapter_keys.size() else ""


## Posición de una misión en la historia (-1 si no existe).
func mission_index(id: String) -> int:
	for i in missions.size():
		if missions[i].id == id:
			return i
	return -1


func is_first_of_chapter(m: MissionData) -> bool:
	for other in missions:
		if other.chapter == m.chapter:
			return other == m
	return false


# ---------- Lectura ----------

func _index(kind: String, model: RefCounted) -> RefCounted:
	_by_id[kind + ":" + model.id] = model
	return model


func _read(file: String) -> Variant:
	var f := FileAccess.open(DATA_DIR + file, FileAccess.READ)
	if f == null:
		push_error("No se pudo abrir " + file)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed == null:
		push_error("JSON inválido: " + file)
		return {}
	return parsed
