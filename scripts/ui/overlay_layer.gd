class_name OverlayLayer
extends Control
## Capa de ventanas encima de todo: avisos (popup), diálogos y mensajes cortos (toast).
## Los popups y diálogos hacen fila: se muestran de uno en uno, en orden.

var _queue: Array[Callable] = []
var _busy := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## buttons: [[texto, Callable], ...]
func popup(title: String, body: String, buttons: Array) -> void:
	_enqueue(_show_popup.bind(title, body, buttons))


func dialogue(lines: Array[DialogueLine], on_done: Callable = Callable()) -> void:
	if lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	_enqueue(_show_dialogue.bind(lines, on_done))


## Muestra cualquier ventana propia; build recibe la capa oscura y debe llamar close(dim) al terminar.
func custom(build: Callable) -> void:
	_enqueue(func() -> void: build.call(_dim(0.6)))


func toast(msg: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0.85), 30, 22))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.offset_left = -440
	p.offset_right = 440
	p.offset_top = 150
	p.add_child(UI.label(msg, 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func close(dim: Node, then: Callable = Callable()) -> void:
	if not is_instance_valid(dim) or dim.is_queued_for_deletion():
		return
	dim.queue_free()
	_busy = false
	if then.is_valid():
		then.call()
	_next()


func clear() -> void:
	_queue.clear()
	_busy = false
	for c in get_children():
		c.queue_free()


func is_showing() -> bool:
	return _busy


# ---------- Interno ----------

func _enqueue(c: Callable) -> void:
	_queue.append(c)
	_next()


func _next() -> void:
	if _busy or _queue.is_empty():
		return
	_busy = true
	_queue.pop_front().call()


func _dim(alpha: float) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0, 0, 0, alpha)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(d)
	return d


func _show_popup(title: String, body: String, buttons: Array) -> void:
	var dim := _dim(0.6)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 40, 36))
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -460
	panel.offset_right = 460
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	dim.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	panel.add_child(v)
	var tl := UI.title(title, 50, UI.PINK)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tl)
	v.add_child(UI.label(body, 30, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := UI.hbox(v, 18)
	for btn in buttons:
		row.add_child(UI.button(str(btn[0]), close.bind(dim, btn[1]), 96))
	panel.add_child(Sparkles.create(10, 30, title.hash()))
	Fx.pop_in(panel)


func _show_dialogue(lines: Array[DialogueLine], on_done: Callable) -> void:
	var dim := _dim(0.55)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.card_box(UI.CARD, 40, 36))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = 0
	panel.anchor_right = 1
	panel.anchor_top = 1
	panel.anchor_bottom = 1
	panel.offset_left = 200
	panel.offset_right = -200
	panel.offset_bottom = -60
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	dim.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	var who := UI.title("", 42, UI.PINK)
	var text := UI.label("", 34, UI.DARK)
	v.add_child(who)
	v.add_child(text)
	v.add_child(UI.label(UI.t("UI_TAP_TO_CONTINUE"), 24, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT))
	var state := {"i": 0}
	var show_line := func() -> void:
		var line: DialogueLine = lines[state["i"]]
		who.text = UI.with_name(line.speaker())
		who.visible = who.text != ""
		text.text = UI.with_name(line.text())
	show_line.call()
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			state["i"] += 1
			if state["i"] >= lines.size():
				close(dim, on_done)
			else:
				show_line.call()
	)
