class_name Screen
extends VBoxContainer
## Base de todas las pantallas. Cada pantalla:
##  - guarda lo que necesita en variables (por ejemplo, qué lugar muestra),
##  - dibuja todo en build() (se vuelve a llamar con rebuild() cuando algo cambia),
##  - dice qué fondo usar con background().

var app: App


func _init() -> void:
	add_theme_constant_override("separation", 22)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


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


# ---------- Ayudas comunes ----------

func header(title: String, subtitle: String = "", back: Callable = Callable()) -> HBoxContainer:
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
		var st := UI.label(subtitle, 28, Color.WHITE)
		st.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		st.add_theme_constant_override("shadow_offset_y", 2)
		add_child(st)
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
