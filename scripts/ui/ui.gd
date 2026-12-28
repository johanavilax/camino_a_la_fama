class_name UI
extends RefCounted
## Kit de interfaz: colores, fuentes, estilos y piezas reutilizables (etiquetas,
## botones, tarjetas, barras). Todas las pantallas lo usan para verse iguales.

const FONT_REGULAR := preload("res://fonts/Poppins-Regular.ttf")
const FONT_SEMI := preload("res://fonts/Poppins-SemiBold.ttf")
const FONT_BOLD := preload("res://fonts/Poppins-Bold.ttf")
const FONT_TITLE := preload("res://fonts/PlayfairDisplay.ttf")
## Solo trae los símbolos que usan los textos (★ ♥ ✓ ✗ 🔒), que las otras fuentes no tienen.
## Su altura está recortada a propósito, para que no separe las líneas de los demás textos.
const FONT_SYMBOLS := preload("res://fonts/NotoSansSymbols2-Subset.ttf")

const BG := Color("#2b0f3a")
const PINK := Color("#ff4f9a")
const GOLD := Color("#ffc94d")
const CARD := Color("#fff3f8")
const DARK := Color("#3a1440")
const MUTED := Color("#8a6b93")
const SOFT := Color("#e8d6ef")
const ROW := Color("#3d1a4d")
const LOCKED := Color("#5a4563")
const GREEN := Color("#2fbf71")
const PURPLE := Color("#b05cff")
const TEAL := Color("#1fa3b8")
const CREAM := Color("#fffaf1")
const PAPER_PINK := Color("#ffe1ec")
const PAPER_GOLD := Color("#ffe9a8")


# ---------- Texto ----------

## Traduce una clave y pone el nombre de la protagonista donde diga {name}.
static func t(key: String) -> String:
	return with_name(TranslationServer.translate(key))


static func with_name(s: String) -> String:
	return s.replace("{name}", GameState.player_name)


## 12345 -> "12,345"
static func num(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func price(item: ClothingItem) -> String:
	return cost(item.price, item.currency == ClothingItem.Currency.STARS)


## "$1,200" o "5 estrellas".
static func cost(amount: int, in_stars: bool) -> String:
	if in_stars:
		return t("UI_PRICE_STARS") % amount
	return "$" + num(amount)


# ---------- Estilos ----------
# Los botones y marcos son texturas 9-patch dibujadas por tools/make_ui.py (art/ui/).
# Cada estilo se crea una sola vez y se guarda en _styles (no uno nuevo por botón).

## Pieles de botón dibujadas y el color de UI que representan.
const BUTTON_SKINS := {"pink": PINK, "purple": PURPLE, "teal": TEAL, "green": GREEN, "plum": ROW, "gold": GOLD}
## Márgenes 9-patch (izq, arriba, der, abajo): las puntas con estrellas no se estiran.
const BTN_MARGIN := [40, 28, 40, 32]
const FRAME_MARGIN := 36
const SHINE := preload("res://shaders/shine.gdshader")

static var _styles := {}
static var _shine: ShaderMaterial


static func theme() -> Theme:
	var th := Theme.new()
	if OS.has_feature("web"):   # el navegador no presta las fuentes del sistema para los símbolos
		for font: FontFile in [FONT_REGULAR, FONT_SEMI, FONT_BOLD, FONT_TITLE]:
			font.fallbacks = [FONT_SYMBOLS]
	th.default_font = FONT_REGULAR
	th.default_font_size = 30
	th.set_font("font", "Button", FONT_SEMI)
	for st in ["normal", "hover", "pressed", "disabled"]:
		th.set_stylebox(st, "Button", button_style(PINK, st))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())   # en táctil no hay foco; el botón rebota al tocarlo
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		th.set_color(c, "Button", Color.WHITE)
	th.set_color("font_outline_color", "Button", Color(0.2, 0.02, 0.15, 0.55))
	th.set_constant("outline_size", "Button", 6)
	th.set_constant("h_separation", "Button", 12)
	th.set_color("font_disabled_color", "Button", Color("#f4ecf7"))
	th.set_color("font_color", "Label", Color.WHITE)
	th.set_stylebox("normal", "LineEdit", box(Color.WHITE, 20, 18))
	th.set_stylebox("focus", "LineEdit", box(Color.WHITE, 20, 18))
	th.set_color("font_color", "LineEdit", DARK)
	return th


static func box(color: Color, radius: int = 24, pad: int = 20) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb


## Estilo de botón brillante para un color de la paleta y un estado (normal/hover/pressed/disabled).
## small: botones bajitos (pestañas) dejan menos espacio a los lados para el texto.
static func button_style(color: Color, state: String, small := false) -> StyleBox:
	var name := "btn_disabled" if state == "disabled" else "btn_%s_%s" % [_skin_for(color), state]
	var key := name + ("_s" if small else "")
	if not _styles.has(key):
		var sb := _texture_box(name, BTN_MARGIN)
		sb.content_margin_left = 20 if small else 34
		sb.content_margin_right = 20 if small else 34
		sb.content_margin_top = 8 if state != "pressed" else 12
		sb.content_margin_bottom = 16 if state != "pressed" else 12
		_styles[key] = sb
	return _styles[key]


## La piel de botón más parecida a un color (así UI.ROW.lightened() sigue siendo ciruela).
static func _skin_for(color: Color) -> String:
	var best := "pink"
	var best_d := INF
	for skin in BUTTON_SKINS:
		var c: Color = BUTTON_SKINS[skin]
		var d := Vector3(c.r - color.r, c.g - color.g, c.b - color.b).length_squared()
		if d < best_d:
			best_d = d
			best = skin
	return best


static func _texture_box(name: String, m: Array) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://art/ui/%s.png" % name)
	sb.texture_margin_left = m[0]
	sb.texture_margin_top = m[1]
	sb.texture_margin_right = m[2]
	sb.texture_margin_bottom = m[3]
	return sb


## Tarjeta con marco dorado y estrellas en las esquinas: crema si el color es claro,
## vidrio ciruela si es oscuro (respeta su transparencia).
static func card_box(color: Color, _radius: int = 30, pad: int = 26) -> StyleBox:
	var light := color.get_luminance() > 0.6
	var key := "frame_%s_%d_%d" % ["cream" if light else "plum", pad, roundi(color.a * 100)]
	if not _styles.has(key):
		var m := FRAME_MARGIN
		var sb := _texture_box("frame_cream" if light else "frame_plum", [m, m, m, m])
		var inner := maxi(pad, 22)
		sb.content_margin_left = inner + 6
		sb.content_margin_right = inner + 6
		sb.content_margin_top = inner + 4
		sb.content_margin_bottom = inner + 6
		if not light:
			sb.modulate_color = Color(1, 1, 1, clampf(color.a + 0.1, 0.7, 1.0))
		_styles[key] = sb
	return _styles[key]


## Globo de diálogo o cartelito (fondo crema con borde de color).
static func bubble_box(border: Color, radius: int = 30, border_w: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = CREAM
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(border_w)
	sb.border_color = border
	sb.content_margin_left = 30
	sb.content_margin_right = 30
	sb.content_margin_top = 22
	sb.content_margin_bottom = 24
	sb.shadow_color = Color(0.1, 0.0, 0.15, 0.45)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	return sb


# ---------- Piezas ----------

static func label(text: String, size: int = 32, color: Color = Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func title(text: String, size: int = 40, color: Color = GOLD) -> Label:
	var l := label(text, size, color)
	l.add_theme_font_override("font", FONT_TITLE)
	l.add_theme_color_override("font_outline_color", Color(0.25, 0.04, 0.2, 0.9))
	l.add_theme_constant_override("outline_size", maxi(4, size / 9))
	l.add_theme_color_override("font_shadow_color", Color(1, 0.45, 0.7, 0.35))
	l.add_theme_constant_override("shadow_offset_y", 3)
	return l


static func button(text: String, on_press: Callable, height: int = 90, color: Color = PINK) -> Button:
	var b := Button.new()
	b.text = text
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.custom_minimum_size = Vector2(0, height)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var small := height <= 72
	if _skin_for(color) != "pink" or small:
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, button_style(color, st, small))
	add_shine(b)
	b.pressed.connect(_juice.bind(b))
	if on_press.is_valid():
		b.pressed.connect(on_press)
	return b


## Botón con ícono a la izquierda (menú lateral).
static func icon_button(text: String, icon_name: String, on_press: Callable, height: int = 84, color: Color = PINK) -> Button:
	var b := button(text, on_press, height, color)
	b.icon = texture("res://art/ui/%s.png" % icon_name)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.expand_icon = false
	return b


## Al tocar: sonido, rebote y lluvia de estrellitas.
static func _juice(b: Button) -> void:
	Sound.sfx("click")
	Fx.star_burst(b.get_global_rect().get_center(), 10)
	Fx.bounce(b)


## Brillo dorado que cruza el control cada pocos segundos (un solo material para todos).
static func add_shine(c: Control) -> void:
	if _shine == null:
		_shine = ShaderMaterial.new()
		_shine.shader = SHINE
	var shine := ColorRect.new()
	shine.material = _shine
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.set_anchors_preset(Control.PRESET_FULL_RECT)
	shine.offset_top = 6
	shine.offset_bottom = -14
	shine.offset_left = 14
	shine.offset_right = -14
	c.add_child(shine)


static func disabled_button(text: String, height: int = 84) -> Button:
	var b := button(text, Callable(), height)
	b.disabled = true
	for ch in b.get_children():
		ch.free()                     # sin brillo
	return b


static func bar(color: Color, height: int = 24) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, height)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.add_theme_stylebox_override("background", box(Color(0, 0, 0, 0.25), height / 2, 0))
	pb.add_theme_stylebox_override("fill", box(color, height / 2, 0))
	return pb


## Tarjeta con fondo; devuelve la columna de adentro para ir agregando cosas.
static func card(parent: Control, color: Color = CARD, pad: int = 26) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", card_box(color, 30, pad))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	return v


static func grid(parent: Control, columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 22)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(g)
	return g


static func hbox(parent: Control, separation: int = 20) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	parent.add_child(h)
	return h


static func vbox(parent: Control, separation: int = 20, expand := true) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	if expand:
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(v)
	return v


static func texture(path: String, fallback: String = "") -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return load(fallback) if fallback != "" and ResourceLoader.exists(fallback) else null


## Título mágico: letras doradas con brillo rosa, destellos alrededor y un latido suave.
static func magic_title(text: String, size: int = 64) -> Control:
	var box := MarginContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", FONT_TITLE)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("#fff2b0"))
	l.add_theme_color_override("font_outline_color", Color(PINK, 0.85))
	l.add_theme_constant_override("outline_size", 14)
	l.add_theme_color_override("font_shadow_color", Color(0.3, 0.05, 0.35, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 5)
	box.add_child(l)
	box.add_child(Sparkles.create(10, 34, text.hash()))
	l.resized.connect(func() -> void: l.pivot_offset = l.size / 2)
	var tw := l.create_tween().set_loops()
	tw.tween_property(l, "scale", Vector2(1.04, 1.04), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(l, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)
	return box


## Una imagen de tamaño fijo (cover = llena el cuadro recortando; si no, cabe entera).
static func picture(tex: Texture2D, w: float, h: float, cover := false) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.custom_minimum_size = Vector2(w, h)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.clip_contents = cover
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Fondo de una foto: "home:<arte>" es una casa (art/home); si no, un fondo de art/bg.
static func photo_texture(name: String) -> Texture2D:
	if name.begins_with("home:"):
		return texture("res://art/home/%s.png" % name.trim_prefix("home:"), "res://art/bg/ciudad.png")
	return bg_texture(name)


static func bg_texture(name: String) -> Texture2D:
	return texture("res://art/bg/%s.png" % name, "res://art/bg/ciudad.png")


## Botón invisible (para zonas tocables sobre dibujos).
static func invisible_button() -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	return b
