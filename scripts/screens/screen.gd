class_name Screen
extends VBoxContainer
## Base de todas las pantallas. Cada pantalla:
##  - guarda lo que necesita en variables (por ejemplo, qué lugar muestra),
##  - dibuja todo en build() (se vuelve a llamar con rebuild() cuando algo cambia),
##  - dice qué fondo usar con background().

const SCROLL_GESTURE_CAPTURE_GROUP := "scroll_gesture_capture"

var app: App
var header_subtitle_label: Label


func _init() -> void:
	add_theme_constant_override("separation", 22)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


## Pantalla completa, sin la barra de arriba ni el menú (inicio, partidas, crear personaje).
func fullscreen() -> bool:
	return false


## Música de fondo de esta pantalla ("city", "title", "date", "contest").
func music() -> String:
	return "city"


## Nombre del fondo en art/bg ("" = dejar el que está).
func background() -> String:
	return ""


## Dibuja la pantalla. Cada pantalla lo implementa.
func build() -> void:
	pass


func rebuild() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	build()
	_allow_scroll_passthrough(self)


func _allow_scroll_passthrough(control: Control) -> void:
	if control.is_in_group(SCROLL_GESTURE_CAPTURE_GROUP):
		return
	if control.mouse_filter == Control.MOUSE_FILTER_STOP:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	for child in control.get_children():
		if child is Control:
			_allow_scroll_passthrough(child)


# ---------- Ayudas comunes ----------

func header(title: String, subtitle: String = "", back: Callable = Callable()) -> HBoxContainer:
	header_subtitle_label = null
	var row := UI.hbox(self, 24)
	if back.is_valid():
		var b := UI.button(UI.t("UI_BACK"), back, 80)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size = Vector2(220, 80)
		row.add_child(b)
	var t := UI.title(title, 60)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	t.add_theme_constant_override("shadow_offset_x", 0)
	t.add_theme_constant_override("shadow_offset_y", 3)
	var star := TextureRect.new()
	star.texture = UI.texture("res://art/ui/star.png")
	star.custom_minimum_size = Vector2(56, 56)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(star)
	var title_box := MarginContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(t)
	title_box.add_child(Sparkles.create(6, 28, title.hash()))
	row.add_child(title_box)
	if subtitle != "":
		header_subtitle_label = UI.label(subtitle, 28, Color.WHITE)
		header_subtitle_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		header_subtitle_label.add_theme_constant_override("shadow_offset_y", 2)
		add_child(header_subtitle_label)
	return row


## La protagonista de pie, con su dibujo del estilo que lleva (o la muñeca si falta).
func standing_me(parent: Control, w: float = 300, h: float = 630) -> Control:
	var me := standing_person(parent, GameState.art_id(), GameState.look(), w, h)
	me.add_to_group(Fx.PLAYER_GROUP)
	return me


## Otra persona de pie: su dibujo ilustrado si lo tiene (PersonArt), si no la muñeca.
func standing_person(parent: Control, art_id: String, look: Look, w: float = 300, h: float = 630) -> Control:
	var p := PersonArt.full(art_id, look, w, h)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	parent.add_child(p)
	return p


func toast(msg: String) -> void:
	app.overlays.toast(msg)
