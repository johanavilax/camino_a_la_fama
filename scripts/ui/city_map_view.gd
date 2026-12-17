class_name CityMapView
extends Control
## El mapa ilustrado de una ciudad con un cartelito tocable por cada lugar.
## Se ajusta para caber entero en pantalla sin deformarse (16:9).

signal location_pressed(id: String)
signal locked_pressed(loc: LocationData)

const ASPECT := 16.0 / 9.0
const RESERVED_HEIGHT := 330.0   # barra de arriba + título de la pantalla

var city: CityData


func _init(c: CityData) -> void:
	city = c
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW


func _ready() -> void:
	var img := TextureRect.new()
	img.texture = UI.texture(city.map_texture_path())
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(img)

	var m := GameState.story.current()
	var mission_loc := str(m.goal.get("location", "")) if m else ""
	var aj := GameState.active_job()
	var job_loc := aj.location_id if aj else ""
	for loc in Db.locations_in(city.id):
		_add_marker(loc, loc.id == mission_loc, loc.id == job_loc)

	var border := Panel.new()
	var bsb := StyleBoxFlat.new()
	bsb.draw_center = false
	bsb.set_corner_radius_all(34)
	bsb.set_border_width_all(6)
	bsb.border_color = UI.GOLD
	border.add_theme_stylebox_override("panel", bsb)
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)

	get_parent().resized.connect(_fit)
	_fit()


func _fit() -> void:
	var parent := get_parent() as Control
	if parent == null:
		return
	var avail := get_viewport_rect().size.y - RESERVED_HEIGHT
	var h := maxf(300.0, minf(parent.size.x / ASPECT, avail))
	var want := Vector2(roundf(h * ASPECT), roundf(h))
	if custom_minimum_size.distance_to(want) > 1.0:
		custom_minimum_size = want


func _add_marker(loc: LocationData, has_mission: bool, has_job: bool) -> void:
	var locked := not GameState.is_location_open(loc)
	var hit := UI.invisible_button()
	_anchor_at(hit, loc.map_pos)
	hit.offset_left = -130
	hit.offset_right = 130
	hit.offset_top = -150
	hit.offset_bottom = 120
	add_child(hit)

	var col: Color = UI.LOCKED if locked else loc.color
	var sb := UI.bubble_box(UI.PINK if has_mission and not locked else col, 26, 6 if has_mission and not locked else 4)
	sb.bg_color = Color("#3a3040") if locked else UI.CREAM
	sb.content_margin_left = 16
	sb.content_margin_right = 22
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	sb.shadow_size = 8
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", sb)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := UI.hbox(pill, 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot := Panel.new()
	dot.add_theme_stylebox_override("panel", UI.box(col, 12, 0))
	dot.custom_minimum_size = Vector2(22, 22)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(dot)
	var txt := UI.vbox(row, -4, false)
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nl := UI.label(loc.display_name(), 23, UI.SOFT if locked else UI.DARK, HORIZONTAL_ALIGNMENT_LEFT, false)
	nl.add_theme_font_override("font", UI.FONT_BOLD)
	txt.add_child(nl)
	var sub := loc.short_text()
	var sub_col := UI.MUTED
	if locked:
		sub = UI.t("UI_OPENS_AT_RANK") % GameState.fame.rank_name(loc.min_rank)
		sub_col = UI.SOFT
	elif has_mission:
		sub = UI.t("UI_MAP_MISSION_HERE")
		sub_col = UI.PINK
	elif story_person_at(loc) != "":
		sub = "! " + UI.t("UI_MAP_STORY_HERE") % story_person_at(loc)
		sub_col = UI.PURPLE
	elif has_job:
		sub = UI.t("UI_MAP_JOB_PENDING")
		sub_col = Color("#c98a00")
	elif not GameState.people_at(loc.id).is_empty():
		sub = loc.short_text() + " · " + UI.t("UI_PEOPLE_HERE") % GameState.people_at(loc.id).size()
	txt.add_child(UI.label(sub, 17, sub_col, HORIZONTAL_ALIGNMENT_LEFT, false))

	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anchor_at(holder, loc.map_pos)
	holder.offset_top = 52
	holder.offset_bottom = 52
	add_child(holder)
	holder.add_child(pill)
	# El cartelito va centrado bajo el dibujo, sin salirse del mapa.
	var place := func() -> void:
		if not is_instance_valid(pill):
			return
		var hx: float = holder.anchor_left * size.x
		var x := clampf(-pill.size.x / 2.0, 10.0 - hx, size.x - hx - pill.size.x - 10.0)
		pill.position = Vector2(x, 0)
		pill.pivot_offset = pill.size / 2.0
	pill.resized.connect(place)
	resized.connect(place)

	if has_mission and not locked:
		var tw := pill.create_tween().set_loops()
		tw.tween_property(pill, "scale", Vector2(1.07, 1.07), 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(pill, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	if locked:
		hit.pressed.connect(func() -> void: locked_pressed.emit(loc))
	else:
		hit.pressed.connect(func() -> void: location_pressed.emit(loc.id))
		hit.mouse_entered.connect(func() -> void: pill.modulate = Color(1.08, 1.08, 1.08))
		hit.mouse_exited.connect(func() -> void: pill.modulate = Color.WHITE)


static func _anchor_at(c: Control, p: Vector2) -> void:
	c.anchor_left = p.x
	c.anchor_right = p.x
	c.anchor_top = p.y
	c.anchor_bottom = p.y


## Quién de los que están ahora en el lugar tiene una historia para ti (o "").
static func story_person_at(loc: LocationData) -> String:
	for c in GameState.people_at(loc.id):
		if GameState.side_story_for(c.id):
			return c.display_name()
	return ""
