class_name FeedScreen
extends Screen
## Redes sociales: la moda de hoy, el botón para publicar una selfie y las publicaciones
## de la protagonista (selfies, trabajos, citas, viajes, casa, mascota, pareja) con
## "me gusta" y comentarios de fans.

const SHOWN := 12   ## publicaciones que se muestran (las más nuevas)

var _followers_label: Label
var _selfie_button: Button
var _growth_label: Label
var _growth_bar: ProgressBar


func _ready() -> void:
	GameState.tick.connect(_refresh_live_status)


func _exit_tree() -> void:
	if GameState.tick.is_connected(_refresh_live_status):
		GameState.tick.disconnect(_refresh_live_status)


func background() -> String:
	return "ciudad"


func build() -> void:
	_followers_label = null
	_selfie_button = null
	_growth_label = null
	_growth_bar = null
	header(UI.t("UI_NAV_FEED"), UI.t("UI_FEED_SUB") % [GameState.player_name.to_lower().replace(" ", ""), UI.num(GameState.fame.fans)])
	_followers_label = header_subtitle_label
	var top := UI.card(self, UI.PAPER_GOLD)
	var row := UI.hbox(top, 20)
	var info := UI.vbox(row, 6)
	var trend := Feed.trend_style()
	info.add_child(UI.label(UI.t("UI_FEED_TREND") % Db.style_name(trend), 32, UI.DARK))
	info.add_child(UI.label(UI.t("UI_FEED_TREND_HINT") % [GameState.wardrobe.style_matches(trend), UI.num(GameState.selfie_fans())], 24, UI.MUTED))
	if not GameState.feed.can_post_selfie():
		_growth_label = UI.label("", 24, UI.MUTED)
		info.add_child(_growth_label)
		_growth_bar = UI.bar(UI.GOLD, 20)
		_growth_bar.max_value = Feed.FAN_GROWTH_SECONDS
		info.add_child(_growth_bar)
	_selfie_button = UI.button(UI.t("UI_FEED_SELFIE") % int(Db.feed.get("selfie_energy", 3)), _selfie, 90)
	_selfie_button.custom_minimum_size = Vector2(420, 90)
	_selfie_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_selfie_button)
	if GameState.feed.posts.is_empty():
		add_child(UI.label(UI.t("UI_FEED_EMPTY"), 30, UI.SOFT))
	var grid := UI.grid(self, 2)
	for i in mini(SHOWN, GameState.feed.posts.size()):
		_post(grid, GameState.feed.posts[i])
	_refresh_live_status()


func _selfie() -> void:
	var got := GameState.post_selfie()
	if got == GameState.SELFIE_POST_IN_PROGRESS:
		return
	if got < 0:
		app.story.no_energy()
		return
	Fx.star_burst(get_global_mouse_position(), 24, true)
	toast(UI.t("UI_FEED_POSTED"))
	app.story.check_missions()
	rebuild()


func _refresh_live_status() -> void:
	if is_instance_valid(_followers_label):
		_followers_label.text = UI.t("UI_FEED_SUB") % [
			GameState.player_name.to_lower().replace(" ", ""),
			UI.num(GameState.fame.fans),
		]

	var waiting := not GameState.feed.can_post_selfie()
	if is_instance_valid(_selfie_button):
		_selfie_button.disabled = waiting
		_selfie_button.text = UI.t("UI_FEED_WAITING") if waiting else UI.t("UI_FEED_SELFIE") % int(Db.feed.get("selfie_energy", 3))
	if is_instance_valid(_growth_label):
		_growth_label.visible = waiting
		if waiting:
			_growth_label.text = UI.t("UI_FEED_GROWING") % [
				UI.num(GameState.feed.pending_fans_remaining()),
				_countdown_text(GameState.feed.fan_growth_seconds_remaining()),
			]
	if is_instance_valid(_growth_bar):
		_growth_bar.visible = waiting
		_growth_bar.value = GameState.feed.fan_growth_seconds_elapsed()


static func _countdown_text(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]


func _post(grid: GridContainer, p: Dictionary) -> void:
	var v := UI.card(grid, UI.CARD, 20)
	var row := UI.hbox(v, 18)
	row.add_child(_photo(p))
	var col := UI.vbox(row, 8)
	col.add_child(UI.label("@" + GameState.player_name.to_lower().replace(" ", "") + "  ·  " + _ago(int(p.get("t", 0))), 22, UI.MUTED))
	var args := []
	for a in p.get("args", []):
		args.append(TranslationServer.translate(str(a)))
	var text := TranslationServer.translate(str(p.get("text", "")))
	col.add_child(UI.label(UI.with_name(text % args if args.size() > 0 else text), 26, UI.DARK))
	var likes := UI.hbox(col, 8)
	likes.add_child(UI.picture(UI.texture("res://art/ui/i_heart.png"), 32, 32))
	likes.add_child(UI.label(UI.num(int(p.get("likes", 0))), 24, UI.PINK))
	for c in p.get("comments", []):
		var line := UI.label("@%s  %s" % [c[0], UI.with_name(TranslationServer.translate(str(c[1])))], 21, UI.DARK)
		col.add_child(line)


## La foto: el fondo del lugar con la protagonista (y quien salga con ella).
func _photo(p: Dictionary) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(250, 300)
	box.clip_contents = true
	box.add_child(UI.picture(UI.photo_texture(str(p.get("bg", ""))), 250, 300, true))
	var who := Db.character(str(p.get("who", "")))
	if who:
		var other := PersonArt.portrait(who.id, who.look, 170, 220)
		other.position = Vector2(100, 80)
		box.add_child(other)
	var me := PersonArt.portrait(GameState.art_id(), GameState.look(), 190, 240)
	me.position = Vector2(-10 if who else 30, 60)
	box.add_child(me)
	if str(p.get("kind", "")) == "pet" and GameState.pets.pet():
		var pet := UI.picture(UI.texture(GameState.pets.pet().texture_path()), 110, 110)
		pet.position = Vector2(140, 190)
		box.add_child(pet)
	return box


static func _ago(t: int) -> String:
	var secs := maxi(0, Clock.now() - t)
	if secs < 60:
		return UI.t("UI_FEED_NOW")
	return UI.t("UI_FEED_AGO") % Clock.span_text(secs)
