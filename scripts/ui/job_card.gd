class_name JobCard
extends PanelContainer
## Tarjeta de un trabajo (se usa en la Agenda de Dex): título, cliente, pago y botón.

signal accepted(job_id: String)

var job: JobData


func _init(j: JobData) -> void:
	job = j
	add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 30, 26))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	var v := UI.vbox(self, 12)
	v.add_child(UI.label(job.title(), 34, UI.DARK))
	v.add_child(UI.label(UI.t("UI_JOB_CLIENT_STYLE") % [job.client(), Db.style_name(job.style)], 24, UI.MUTED))
	v.add_child(UI.label(UI.t("UI_JOB_PAY_LINE") % [UI.num(job.money), UI.num(job.fans), job.energy_cost()], 24, UI.DARK))
	var bonus := GameState.wardrobe.style_bonus_percent(job.style)
	if bonus > 0:
		v.add_child(UI.label(UI.t("UI_LOOK_BONUS") % bonus, 22, UI.GREEN))
	else:
		v.add_child(UI.label(UI.t("UI_LOOK_NO_MATCH"), 22, UI.MUTED))
	if GameState.fame.rank < job.min_rank:
		v.add_child(UI.disabled_button(UI.t("UI_NEEDS_RANK") % GameState.fame.rank_name(job.min_rank)))
	else:
		var label := UI.t("UI_CONTINUE") if GameState.work.active_id == job.id else UI.t("UI_ACCEPT_JOB")
		v.add_child(UI.button(label, func() -> void: accepted.emit(job.id), 84))
