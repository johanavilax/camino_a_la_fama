class_name TaskCard
extends PanelContainer
## Una tarea de un trabajo: nombre, barra de progreso, qué minijuego es y el botón para jugar.

signal tapped

var task: JobTask
var _label: Label
var _bar: ProgressBar
var _button: Button


func _init(t: JobTask) -> void:
	task = t
	add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 30, 26))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UI.vbox(self, 12)
	_label = UI.label("", 30, UI.DARK)
	_label.custom_minimum_size = Vector2(0, 90)
	v.add_child(_label)
	_bar = UI.bar(UI.PINK, 28)
	_bar.max_value = task.taps
	v.add_child(_bar)
	v.add_child(UI.label(UI.t(MiniGame.title_key(MiniGame.kind_for(task))), 22, UI.MUTED))
	_button = UI.button("", func() -> void: tapped.emit(), 150)
	_button.add_theme_font_size_override("font_size", 40)
	v.add_child(_button)


func show_progress(have: int) -> void:
	var done := have >= task.taps
	_label.text = "%s\n%d/%d" % [task.display_name(), have, task.taps]
	_bar.value = have
	_button.text = UI.t("UI_TASK_DONE") if done else UI.t("UI_PLAY")
	_button.disabled = done
