class_name StoryScreen
extends Screen
## Las historias entre personajes (a quién buscar ahora) y los capítulos de la historia
## con sus misiones: hechas, la actual y las que faltan.


func background() -> String:
	return "ciudad"


func build() -> void:
	header(UI.t("UI_NAV_STORY"), UI.t("UI_STORY_HINT") % GameState.player_name)
	_side_stories()
	var current_card: Control = null
	for ch in Db.chapter_keys.size():
		var v := UI.card(self, UI.ROW, 22)
		v.add_child(UI.label(UI.t("UI_CHAPTER_TITLE") % [ch + 1, Db.chapter_title(ch)], 36, UI.GOLD))
		for i in Db.missions.size():
			var m := Db.missions[i]
			if m.chapter != ch:
				continue
			var text := ""
			var col := UI.SOFT
			if i < GameState.story.mission_index:
				text = UI.t("UI_MISSION_DONE_LINE") % m.title()
				col = Color("#7ef0c8")
			elif i == GameState.story.mission_index:
				var p := GameState.mission_progress(m)
				text = UI.t("UI_MISSION_NOW_LINE") % [m.title(), UI.num(mini(p[0], p[1])), UI.num(p[1]), UI.with_name(m.description())]
				col = Color.WHITE
				current_card = v
			else:
				text = UI.t("UI_MISSION_LOCKED_LINE")
				col = UI.MUTED
			v.add_child(UI.label(text, 26, col))
	if current_card:
		app.scroll_to(current_card)


func _side_stories() -> void:
	var v := UI.card(self, UI.ROW, 22)
	v.add_child(UI.label(UI.t("UI_SIDE_TITLE"), 36, UI.GOLD))
	v.add_child(UI.label(UI.t("UI_SIDE_HINT"), 22, UI.SOFT))
	var rank := GameState.fame.rank
	var locked := false
	for s in Db.side_stories:
		var st := GameState.sides.status(s, rank)
		var step := GameState.sides.current_step(s, rank)
		match st:
			SideStories.Status.ACTIVE:
				var who := Db.character(step.who)
				var where := StoryDirector.where_text(who).replace("\n", " · ")
				v.add_child(UI.label(UI.t("UI_SIDE_ACTIVE_LINE") % [s.title(), GameState.sides.step_index(s) + 1, s.steps.size(), who.display_name(), where], 26, Color.WHITE))
			SideStories.Status.AVAILABLE:
				var who := Db.character(step.who)
				v.add_child(UI.label(UI.t("UI_SIDE_AVAILABLE_LINE") % [s.title(), who.display_name(), StoryDirector.where_text(who).get_slice("\n", 0)], 26, Color("#ffe9a8")))
			SideStories.Status.DONE:
				v.add_child(UI.label(UI.t("UI_SIDE_DONE_LINE") % s.title(), 24, Color("#7ef0c8")))
			_:
				locked = true
	if locked:
		v.add_child(UI.label(UI.t("UI_SIDE_LOCKED_LINE"), 24, UI.MUTED))
