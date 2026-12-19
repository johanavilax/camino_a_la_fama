class_name App
extends Control
## Ventana principal (horizontal). Arma el marco fijo (barra de estado arriba, menú a
## la izquierda, fondo y capa de ventanas) y muestra una pantalla (Screen) a la vez.
## Cada pantalla vive en su propio archivo en scripts/screens/.

var overlays: OverlayLayer
var story: StoryDirector
var current: Screen

var _bg: TextureRect
var _safe_content: Control
var _scroll: ScrollContainer
var _holder: MarginContainer
var _top: TopBar
var _nav: Control
var _energy_notice_pending := false
# Recuerda en qué zona estabas en cada lugar, para volver ahí.
var location_zones := {}


func _ready() -> void:
	theme = UI.theme()
	_build_layout()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	story = StoryDirector.new(self)
	GameState.passive_fans_added.connect(_on_passive_fans_added)
	GameState.energy.filled.connect(_on_energy_full)
	go(TitleScreen.new())


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and GameState.slot != 0:
		GameState.energy.regen()


# ---------- Navegación ----------

func go(screen: Screen) -> void:
	if current:
		_holder.remove_child(current)
		current.queue_free()
	current = screen
	screen.app = self
	_holder.add_child(screen)
	_top.visible = not screen.fullscreen()
	_nav.visible = not screen.fullscreen()
	Sound.music(screen.music())
	_set_bg(screen.background())
	screen.rebuild()
	_scroll.scroll_vertical = 0
	_show_pending_energy_notice()


## Vuelve a dibujar la pantalla actual (por ejemplo después de un premio).
func refresh() -> void:
	if current:
		current.rebuild()


func open_location(id: String, zone: int = -1) -> void:
	go(LocationScreen.new(id, zone))


func open_job(job_id: String) -> void:
	var wait := GameState.work.wait_left(GameState.get_job(job_id))
	if GameState.work.active_id != job_id and wait > 0:
		overlays.toast(UI.t("UI_JOB_RESTING") % Clock.span_text(wait))
		return
	if GameState.work.active_id != "" and GameState.work.active_id != job_id:
		overlays.toast(UI.t("UI_LEFT_PREVIOUS_JOB"))
	GameState.start_job(job_id)
	go(JobScreen.new())


func continue_job() -> void:
	if GameState.active_job():
		go(JobScreen.new())
	else:
		go(MapScreen.new())


func scroll_to(c: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(c):
		_scroll.ensure_control_visible(c)


# ---------- Fondo ----------

func _set_bg(name: String) -> void:
	if name != "":
		_bg.texture = UI.bg_texture(name)


## Muestra solo una parte del fondo (cada zona de un lugar mira a otro lado).
func zoom_bg(name: String, t: float, high: bool) -> void:
	var tex := UI.bg_texture(name)
	var sz := tex.get_size()
	var k := 1.45
	var rw := sz.x / k
	var rh := sz.y / k
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2((sz.x - rw) * t, (sz.y - rh) * (0.35 if high else 0.65), rw, rh)
	_bg.texture = at


## Usa una escena numerada si existe: <lugar>_1, _2, _3, y la muestra entera (ya es la vista de esa zona).
## Si no hay, acerca una parte del fondo del lugar para que cada zona se vea distinta.
func zoom_location_bg(base_name: String, scene: int, t: float, high: bool) -> void:
	if scene > 0:
		var scene_name := "%s_%d" % [base_name, scene]
		if ResourceLoader.exists("res://art/bg/%s.png" % scene_name):
			_set_bg(scene_name)
			return
	zoom_bg(base_name, t, high)


# ---------- Marco ----------

func _build_layout() -> void:
	var base := ColorRect.new()
	base.color = UI.BG
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	_bg = TextureRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_bg)
	var shade := TextureRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.1, 0.02, 0.16, 0.5))
	grad.set_color(1, Color(0.1, 0.02, 0.16, 0.8))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(shade)

	_safe_content = Control.new()
	_safe_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe_content)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	_safe_content.add_child(root)
	_top = TopBar.new()
	root.add_child(_top)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	root.add_child(body)
	_nav = _build_nav()
	body.add_child(_nav)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 20
	_scroll.follow_focus = true
	body.add_child(_scroll)
	_holder = MarginContainer.new()
	_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_holder.mouse_filter = Control.MOUSE_FILTER_PASS
	for side in ["left", "right", "top", "bottom"]:
		_holder.add_theme_constant_override("margin_" + side, 30)
	_scroll.add_child(_holder)

	overlays = OverlayLayer.new()
	_safe_content.add_child(overlays)


func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		_safe_content.offset_left = 0
		_safe_content.offset_top = 0
		_safe_content.offset_right = 0
		_safe_content.offset_bottom = 0
		return

	var screen_size := DisplayServer.screen_get_size()
	var safe_area := DisplayServer.get_display_safe_area()
	if screen_size.x <= 0 or screen_size.y <= 0 or safe_area.size.x <= 0 or safe_area.size.y <= 0:
		push_warning("No se pudo determinar el área segura de la pantalla.")
		return

	var viewport_size := get_viewport_rect().size
	var scale_x := viewport_size.x / screen_size.x
	var scale_y := viewport_size.y / screen_size.y
	var safe_end := safe_area.end
	_safe_content.offset_left = ceilf(maxf(safe_area.position.x, 0) * scale_x)
	_safe_content.offset_top = ceilf(maxf(safe_area.position.y, 0) * scale_y)
	_safe_content.offset_right = -ceilf(maxf(screen_size.x - safe_end.x, 0) * scale_x)
	_safe_content.offset_bottom = -ceilf(maxf(screen_size.y - safe_end.y, 0) * scale_y)


func _build_nav() -> Control:
	var nav := PanelContainer.new()
	nav.add_theme_stylebox_override("panel", UI.box(Color(0.07, 0.02, 0.1, 0.72), 0, 16))
	nav.custom_minimum_size = Vector2(300, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	nav.add_child(v)
	var entries := [
		["UI_NAV_MAP", "nav_map", func(): go(MapScreen.new())],
		["UI_NAV_STORY", "nav_story", func(): go(StoryScreen.new())],
		["UI_NAV_LIFE", "nav_life", func(): go(LifeScreen.new())],
		["UI_NAV_FEED", "nav_feed", func(): go(FeedScreen.new())],
		["UI_NAV_CONTEST", "nav_contest", func(): go(ContestScreen.new())],
		["UI_NAV_WARDROBE", "nav_wardrobe", func(): go(WardrobeScreen.new(false))],
		["UI_NAV_SHOP", "nav_shop", func(): go(WardrobeScreen.new(true))],
		["UI_NAV_DATES", "nav_dates", func(): go(DatesScreen.new())],
		["UI_NAV_RANKING", "nav_ranking", func(): go(RankingScreen.new())],
		["UI_NAV_PROFILE", "nav_profile", func(): go(ProfileScreen.new())],
	]
	for e in entries:
		var b := UI.icon_button(UI.t(e[0]), e[1], e[2], 72, UI.ROW)
		b.pressed.connect(_mark_nav.bind(b))
		v.add_child(b)
	_mark_nav(v.get_child(0))
	return nav


## La sección abierta del menú se ve rosa; las demás, ciruela.
func _mark_nav(active: Button) -> void:
	for b in active.get_parent().get_children():
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, UI.button_style(UI.PINK if b == active else UI.ROW, st, b.custom_minimum_size.y <= 72))


## Aviso cuando la energía se llenó sola (solo dentro de una partida).
func _on_energy_full() -> void:
	if GameState.slot == 0:
		return
	if current == null or current.fullscreen():
		_energy_notice_pending = true
		return
	overlays.toast(UI.t("UI_ENERGY_FULL"))


func _on_passive_fans_added(rank_before: int) -> void:
	story.ranks_gained(rank_before)
	story.check_missions()


func _show_pending_energy_notice() -> void:
	if not _energy_notice_pending or current == null or current.fullscreen():
		return
	_energy_notice_pending = false
	overlays.toast(UI.t("UI_ENERGY_FULL"))


# ---------- Partidas ----------

## Abre una partida guardada y entra al mapa.
func play_slot(n: int) -> void:
	_energy_notice_pending = false
	GameState.open_slot(n)
	overlays.clear()
	go(MapScreen.new())
	story.start()
	story.offer_daily()


## Empieza una partida nueva en un espacio: primero se crea a la protagonista.
func new_game(n: int) -> void:
	_energy_notice_pending = false
	GameState.new_game_in_slot(n)
	overlays.clear()
	go(CreatorScreen.new())


## Guarda y vuelve a la pantalla de inicio.
func main_menu() -> void:
	_energy_notice_pending = false
	GameState.close_slot()
	overlays.clear()
	go(TitleScreen.new())
