class_name FeedScreen
extends Screen
## Redes sociales: la moda de hoy, el botón para publicar una selfie y las publicaciones
## de la protagonista (selfies, trabajos, citas, viajes, casa, mascota, pareja) con
## "me gusta" y comentarios de fans.

const SHOWN := 12   ## publicaciones que se muestran (las más nuevas)


func background() -> String:
	return "ciudad"


func build() -> void:
	header(UI.t("UI_NAV_FEED"), UI.t("UI_FEED_SUB") % [GameState.player_name.to_lower().replace(" ", ""), UI.num(GameState.fame.fans)])
	var top := UI.card(self, UI.PAPER_GOLD)
	var row := UI.hbox(top, 20)
	var info := UI.vbox(row, 6)
	var trend := Feed.trend_style()
	info.add_child(UI.label(UI.t("UI_FEED_TREND") % Db.style_name(trend), 32, UI.DARK))
	info.add_child(UI.label(UI.t("UI_FEED_TREND_HINT") % [GameState.wardrobe.style_matches(trend), UI.num(GameState.selfie_fans())], 24, UI.MUTED))
	var b := UI.button(UI.t("UI_FEED_SELFIE") % int(Db.feed.get("selfie_energy", 3)), _selfie, 90)
	b.custom_minimum_size = Vector2(420, 90)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)
	if GameState.feed.posts.is_empty():
		add_child(UI.label(UI.t("UI_FEED_EMPTY"), 30, UI.SOFT))
	var grid := UI.grid(self, 2)
	for i in mini(SHOWN, GameState.feed.posts.size()):
		_post(grid, GameState.feed.posts[i])


func _selfie() -> void:
	var got := GameState.post_selfie()
	if got < 0:
		app.story.no_energy()
		return
	Fx.star_burst(get_global_mouse_position(), 24, true)
	toast(UI.t("UI_FEED_POSTED") % UI.num(got))
	app.story.check_missions()
	rebuild()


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
