class_name ContestScreen
extends Screen
## Duelo de Estilo: el tema de hoy, tu look, y los niveles de duelo con sus premios.


func music() -> String:
	return "contest"


func background() -> String:
	return "estudio"


func build() -> void:
	var theme_d := GameState.contests.theme()
	header(UI.t("UI_NAV_CONTEST"), UI.t("UI_CONTEST_HINT") % Db.contest_energy)
	var row := UI.hbox(self, 26)
	standing_me(row)
	var right := UI.vbox(row, 20)

	var t := UI.card(right, UI.PAPER_GOLD, 22)
	t.add_child(UI.label(UI.t("UI_CONTEST_THEME") % theme_d.display_name(), 40, UI.DARK))
	var matches := GameState.wardrobe.style_matches(theme_d.style)
	t.add_child(UI.label(UI.t("UI_CONTEST_STYLE") % [Db.style_name(theme_d.style), matches, Wardrobe.MAX_STYLE_POINTS], 26, UI.DARK))
	t.add_child(UI.label(UI.t("UI_CONTEST_WON") % [GameState.contests.won, GameState.contests.entered], 24, UI.MUTED))
	t.add_child(UI.button(UI.t("UI_CHANGE_MY_LOOK"), func() -> void: app.go(WardrobeScreen.new(false)), 76, UI.PURPLE))

	var grid := UI.grid(right, 3)
	for i in Db.contest_tiers.size():
		var tier := Db.contest_tiers[i]
		var v := UI.card(grid, UI.CARD, 20)
		v.add_child(UI.label(tier.display_name(), 32, UI.DARK))
		var prize := UI.t("UI_PRIZE") % [UI.num(tier.money), UI.num(tier.fans)]
		if tier.stars > 0:
			prize += UI.t("UI_PRIZE_STARS") % tier.stars
		v.add_child(UI.label(prize, 24, UI.MUTED))
		if GameState.fame.rank < tier.min_rank:
			v.add_child(UI.disabled_button(UI.t("UI_RANK_X") % GameState.fame.rank_name(tier.min_rank)))
		else:
			v.add_child(UI.button(UI.t("UI_COMPETE"), _play.bind(i), 84))


func _play(tier_index: int) -> void:
	var rank_before := GameState.fame.rank
	var res := GameState.play_contest(tier_index)
	if not res.played:
		app.story.no_energy()
		return
	var lines := []
	for i in 3:
		lines.append(UI.t("UI_JUDGE_LINE") % [UI.t(Db.judge_keys[i]), res.my_scores[i], res.rival_name, res.rival_scores[i]])
	lines.append("")
	lines.append(UI.t("UI_TOTAL_LINE") % [res.my_total(), res.rival_name, res.rival_total()])
	Sound.sfx("fanfare" if res.won else "tap")
	if res.won:
		var prize := UI.t("UI_WIN_PRIZE") % [UI.num(res.tier.money), UI.num(res.tier.fans)]
		if res.tier.stars > 0:
			prize += UI.t("UI_WIN_PRIZE_STARS") % res.tier.stars
		lines.append(prize)
		app.overlays.popup(UI.t("UI_CONTEST_WIN"), "\n".join(lines), [[UI.t("UI_QUEEN"), app.refresh]])
	else:
		lines.append(UI.t("UI_CONTEST_LOSE_BODY") % UI.num(res.tier.fans / 10))
		app.overlays.popup(UI.t("UI_CONTEST_LOSE"), "\n".join(lines), [[UI.t("UI_AGAIN"), app.refresh]])
	app.story.ranks_gained(rank_before)
	app.story.check_missions()
