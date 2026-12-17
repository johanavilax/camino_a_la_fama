class_name QuizGame
extends MiniGame
## "Ojo de estilista": te piden un estilo y hay que elegir, antes de que se acabe el tiempo,
## la prenda que es de ese estilo. Tres rondas.

const ROUNDS := 3
const ROUND_BEATS := 8.0     ## tiempo de cada ronda, en pulsos de su música

var correct := 0
var round_index := 0
var answer := -1             ## qué botón es el correcto en esta ronda
var _style := ""
var _left := 0.0
var _ask: Label
var _bar: ProgressBar
var _row: HBoxContainer


func _init() -> void:
	super()
	var v := VBoxContainer.new()
	v.size = SIZE
	v.add_theme_constant_override("separation", 22)
	add_child(v)
	_ask = UI.label("", 36, UI.DARK, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_ask)
	_bar = UI.bar(UI.GOLD, 18)
	_bar.max_value = 1.0
	_bar.step = 0.0
	v.add_child(_bar)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 18)
	v.add_child(_row)
	_next_round()


static func score_for(right: int) -> int:
	if right >= ROUNDS:
		return 2
	if right >= 2:
		return 1
	return 0


func _next_round() -> void:
	if round_index >= ROUNDS:
		finish(score_for(correct))
		return
	round_index += 1
	for c in _row.get_children():
		c.queue_free()
	var styles: Array = Db.style_keys.keys()
	_style = str(styles[randi() % styles.size()])
	var good := _items(func(it: ClothingItem) -> bool: return it.style == _style)
	var bad := _items(func(it: ClothingItem) -> bool: return it.style != _style)
	if good.is_empty() or bad.size() < 2:
		finish(score_for(correct))
		return
	var right: ClothingItem = good.pick_random()
	bad.shuffle()
	var options: Array[ClothingItem] = [right, bad[0], bad[1]]
	options.shuffle()
	answer = options.find(right)
	_ask.text = UI.t("MINI_QUIZ_ASK") % [round_index, ROUNDS, Db.style_name(_style)]
	for i in options.size():
		var b := UI.button(options[i].display_name(), pick.bind(i), 130, UI.PURPLE)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_row.add_child(b)
	_left = ROUND_BEATS * MiniGame.beat("quiz")


func _items(cond: Callable) -> Array[ClothingItem]:
	var out: Array[ClothingItem] = []
	for it in Db.items:
		if not it.exclusive and cond.call(it):
			out.append(it)
	return out


## Elegir una prenda (las pruebas también lo usan).
func pick(i: int) -> void:
	if _done:
		return
	if i == answer:
		correct += 1
		Sound.sfx("coin")
	else:
		Sound.sfx("miss")
	_next_round()


func _process(delta: float) -> void:
	if _done or _left <= 0.0:
		return
	_left -= delta
	_bar.value = _left / (ROUND_BEATS * MiniGame.beat("quiz"))
	if _left <= 0.0:
		pick(-1)
