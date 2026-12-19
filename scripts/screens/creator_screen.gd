class_name CreatorScreen
extends Screen
## Al empezar una partida: "¡Aquí está tu súper star!". Se elige el nombre, la cara,
## el peinado y el primer look (de la lista "creator" de config.json). Al terminar,
## esas prendas quedan en el armario y empieza la historia.

const TABS := ["face", "hair", "top", "bottom", "shoes"]

var tab := "face"
var picks := {}            # slot -> id de prenda elegida
var _doll: DollView
var _title: Label


func _init() -> void:
	super()
	for slot in ["hair", "top", "bottom", "shoes"]:
		picks[slot] = str(Db.start_outfit.get(slot, ""))


func fullscreen() -> bool:
	return true


func music() -> String:
	return "title"


func background() -> String:
	return "estudio"


func build() -> void:
	_title = UI.title(UI.t("UI_CREATOR_TITLE") % GameState.player_name, 64, UI.GOLD)
	add_child(_title)
	add_child(UI.label(UI.t("UI_CREATOR_HINT"), 28, Color.WHITE))
	var row := UI.hbox(self, 30)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var left := UI.vbox(row, 14, false)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.card_box(Color(0.22, 0.08, 0.3, 0.75), 30, 10))
	left.add_child(frame)
	_doll = DollView.create(_preview(), 340, 690, true)
	_doll.make_tappable()
	frame.add_child(_doll)
	left.add_child(UI.button(UI.t("UI_CREATOR_START"), _start, 100, UI.GREEN))

	var right := UI.vbox(row, 18)
	var name_card := UI.card(right, UI.CREAM, 16)
	name_card.add_child(UI.label(UI.t("UI_YOUR_NAME"), 24, UI.MUTED))
	var edit := LineEdit.new()
	edit.text = GameState.player_name
	edit.max_length = 20
	edit.custom_minimum_size = Vector2(0, 80)
	edit.add_theme_font_size_override("font_size", 36)
	edit.text_changed.connect(_on_name)
	name_card.add_child(edit)

	var tabs := UI.hbox(right, 12)
	for t in TABS:
		var label := UI.t("UI_CREATOR_FACE") if t == "face" else Db.slot(t).display_name()
		tabs.add_child(UI.button(label, _set_tab.bind(t), 70, UI.PINK if t == tab else UI.ROW))

	var grid := UI.grid(right, 4)
	if tab == "face":
		for i in Db.faces.size():
			_face_card(grid, i)
	else:
		for id in Db.creator.get(tab, []):
			_item_card(grid, Db.item(str(id)))


func _preview() -> Look:
	return GameState.look(picks)


func _face_card(grid: GridContainer, i: int) -> void:
	var chosen := GameState.wardrobe.face == i
	var v := UI.card(grid, UI.PAPER_PINK if chosen else UI.CARD, 12)
	var l := Look.from_items(GameState.wardrobe.items(picks))
	Db.faces[i].apply_to(l)
	v.add_child(_framed(DollView.create_portrait(l, 0, 190)))
	v.add_child(UI.label(Db.faces[i].display_name(), 26, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.button(UI.t("UI_WORN") if chosen else UI.t("UI_WEAR"), _pick_face.bind(i), 64, UI.PINK if chosen else UI.PURPLE))


func _item_card(grid: GridContainer, it: ClothingItem) -> void:
	var chosen: bool = picks.get(it.slot, "") == it.id
	var v := UI.card(grid, UI.PAPER_PINK if chosen else UI.CARD, 12)
	var p := picks.duplicate()
	p[it.slot] = it.id
	var d := DollView.create_portrait(GameState.look(p), 0, 190) if it.slot == "hair" else DollView.create(GameState.look(p), 0, 190)
	v.add_child(_framed(d))
	v.add_child(UI.label(it.display_name(), 22, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.button(UI.t("UI_WORN") if chosen else UI.t("UI_WEAR"), _pick_item.bind(it), 64, UI.PINK if chosen else UI.PURPLE))


## Fondo oscuro detrás de la muñeca para que resalte.
func _framed(d: DollView) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.box(Color(0.22, 0.08, 0.3, 0.85), 18, 0))
	frame.clip_contents = true
	frame.add_child(d)
	return frame


func _set_tab(t: String) -> void:
	tab = t
	rebuild()


func _pick_face(i: int) -> void:
	GameState.wardrobe.set_face(i)
	rebuild()


func _pick_item(it: ClothingItem) -> void:
	picks[it.slot] = it.id
	rebuild()


func _on_name(text: String) -> void:
	if text.strip_edges() != "":
		GameState.set_player_name(text)
		_title.text = UI.t("UI_CREATOR_TITLE") % GameState.player_name


## Guarda lo elegido (las prendas pasan al armario gratis) y empieza la historia.
func _start() -> void:
	for slot in picks:
		var id := str(picks[slot])
		if id != "":
			GameState.wardrobe.add(id)
			GameState.wardrobe.equip(id)
	GameState.save_game()
	Sound.sfx("fanfare")
	app.go(MapScreen.new())
	app.story.start()
	_show_tutorial()


func _show_tutorial() -> void:
	if Settings.tutorial_done:
		return
	app.overlays.popup(UI.t("UI_TUTORIAL_MAP_TITLE"), UI.t("UI_TUTORIAL_MAP_BODY"),
		[[UI.t("UI_CONTINUE"), Callable()]])
	app.overlays.popup(UI.t("UI_TUTORIAL_WORK_TITLE"), UI.t("UI_TUTORIAL_WORK_BODY"),
		[[UI.t("UI_CONTINUE"), Callable()]])
	app.overlays.popup(UI.t("UI_TUTORIAL_STYLE_TITLE"), UI.t("UI_TUTORIAL_STYLE_BODY"),
		[[UI.t("UI_TUTORIAL_DONE"), func() -> void: Settings.set_tutorial_done(true)]])
