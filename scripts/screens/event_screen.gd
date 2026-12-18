class_name EventScreen
extends Screen
## El evento de la semana: qué hay que hacer, cuánto falta para que termine y sus
## 3 premios por etapas. El último es una prenda exclusiva (se ve puesta en Laura).


func music() -> String:
	return "contest"


func background() -> String:
	return "festival"


func build() -> void:
	var e := GameState.events.current()
	header(e.display_name(), UI.t("UI_EVENT_ENDS") % Clock.span_text(Clock.seconds_to_week_end()), func() -> void: app.go(LifeScreen.new()))
	var row := UI.hbox(self, 26)
	var prize := e.prize_item()
	var it := Db.item(prize)
	var left := UI.vbox(row, 12, false)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.card_box(Color(0.22, 0.08, 0.3, 0.75), 30, 10))
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_child(frame)
	var trying := {it.slot: it.id} if it else {}
	frame.add_child(PersonArt.full(GameState.art_id(trying), GameState.look(trying), 320, 670, true))
	if it:
		var prize_label := UI.label(UI.t("UI_EVENT_PRIZE") % it.display_name(), 24, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		prize_label.custom_minimum_size = Vector2(340, 70)
		left.add_child(prize_label)

	var right := UI.vbox(row, 18)
	var v := UI.card(right, UI.PAPER_GOLD)
	v.add_child(UI.label(UI.with_name(e.description()), 30, UI.DARK))
	var bar := UI.bar(UI.PINK, 30)
	bar.max_value = e.target()
	bar.value = GameState.events.value()
	v.add_child(bar)
	v.add_child(UI.label(UI.t("UI_EVENT_GOAL_%s" % e.goal.to_upper()) % [GameState.events.value(), e.target()], 26, UI.MUTED))
	for i in e.steps.size():
		_step_card(right, e, i)


func _step_card(parent: Control, e: EventData, i: int) -> void:
	var claimed := i < GameState.events.claimed
	var reached := GameState.events.value() >= e.steps[i]
	var v := UI.card(parent, UI.PAPER_PINK if reached and not claimed else UI.CARD)
	var row := UI.hbox(v, 18)
	var info := UI.vbox(row, 6)
	info.add_child(UI.label(UI.t("UI_EVENT_STEP") % [i + 1, e.steps[i]], 30, UI.DARK))
	info.add_child(UI.label(GameState.reward_text(e.rewards[i]), 26, UI.PINK))
	var b: Button
	if claimed:
		b = UI.disabled_button(UI.t("UI_EVENT_CLAIMED"), 76)
	elif reached and i == GameState.events.claimed:
		b = UI.button(UI.t("UI_EVENT_CLAIM"), _claim, 76, UI.GREEN)
	else:
		b = UI.disabled_button(UI.t("UI_EVENT_LOCKED"), 76)
	b.custom_minimum_size = Vector2(300, 76)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)


func _claim() -> void:
	var r := GameState.claim_event()
	if r.is_empty():
		return
	Fx.star_burst(get_global_mouse_position(), 30, true)
	app.overlays.popup(UI.t("UI_EVENT_PRIZE_TITLE"), GameState.reward_text(r), [[UI.t("UI_NICE"), Callable()]])
	rebuild()
