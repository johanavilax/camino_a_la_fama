extends Node
## Música y sonidos (autoload "Sound").
## Sound.music("city") cambia la música con un fundido; Sound.sfx("coin") toca un sonido.
## Si la música o los sonidos están apagados (Settings), no suena nada.
## Las pistas están en audio/music y los sonidos en audio/sfx (los crea tools/make_music.py).

const FADE := 0.8
const MUSIC_DB := -8.0

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _current := ""
var _sfx: Array[AudioStreamPlayer] = []
var _cache := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_players.append(p)
	for i in 4:
		var s := AudioStreamPlayer.new()
		s.volume_db = -4.0
		add_child(s)
		_sfx.append(s)
	Settings.changed.connect(_apply_settings)


## Cambia la pista de fondo ("title", "city", "date", "contest"). La misma pista no se reinicia.
func music(track: String) -> void:
	if track == _current:
		return
	_current = track
	if not Settings.music_on:
		return
	_crossfade(track)


func sfx(name: String) -> void:
	if not Settings.sfx_on:
		return
	var stream := _load("res://audio/sfx/%s.ogg" % name, false)
	if stream == null:
		return
	for p in _sfx:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	_sfx[0].stream = stream
	_sfx[0].play()


func _crossfade(track: String) -> void:
	var stream := _load("res://audio/music/%s.ogg" % track, true)
	if stream == null:
		return
	var old := _players[_active]
	_active = 1 - _active
	var new := _players[_active]
	new.stream = stream
	new.volume_db = -40.0
	new.play()
	var tw := create_tween().set_parallel()
	tw.tween_property(new, "volume_db", MUSIC_DB, FADE)
	if old.playing:
		tw.tween_property(old, "volume_db", -60.0, FADE)
		tw.chain().tween_callback(old.stop)


func _apply_settings() -> void:
	if Settings.music_on and not _players[_active].playing and _current != "":
		_crossfade(_current)
	elif not Settings.music_on:
		for p in _players:
			p.stop()


func _load(path: String, loop: bool) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path)
	if s is AudioStreamOggVorbis:
		s.loop = loop
	_cache[path] = s
	return s
