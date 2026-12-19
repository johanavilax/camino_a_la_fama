class_name FaceData
extends Resource
## Una cara para la protagonista: tono de piel, ojos, labios, maquillaje y detalles.

@export var id := ""
@export var name_key := ""
@export var skin := Color("#e8b08b")
@export var eyes := Color("#6b3f22")
@export var lips := Color("#c8466a")
@export var shadow := Color(0.78, 0.36, 0.62, 0.45)
@export var brows := Color("#4a2c1c")
@export var eye_scale := 1.32
@export var eye_tilt := 0.0
@export var freckles := false
@export var mole := false
@export var art := ""   ## cuerpo entero con este tono y esta cara (art/doll/front/<art>.png)


static func from_dict(d: Dictionary) -> FaceData:
	var f := FaceData.new()
	f.id = str(d["id"])
	f.name_key = str(d["name"])
	f.skin = Color(str(d.get("skin", "#e8b08b")))
	f.eyes = Color(str(d.get("eyes", "#6b3f22")))
	f.lips = Color(str(d.get("lips", "#c8466a")))
	f.shadow = Color(str(d.get("shadow", "#c75c9e73")))
	f.brows = Color(str(d.get("brows", "#4a2c1c")))
	f.eye_scale = float(d.get("eye_scale", 1.32))
	f.eye_tilt = float(d.get("eye_tilt", 0.0))
	f.freckles = bool(d.get("freckles", false))
	f.mole = bool(d.get("mole", false))
	f.art = str(d.get("art", ""))
	return f


func display_name() -> String:
	return tr(name_key)


## Le pone esta cara a un Look.
func apply_to(l: Look) -> void:
	l.skin = skin
	l.eyes = eyes
	l.lips = lips
	l.shadow = shadow
	l.brows = brows
	l.eye_scale = eye_scale
	l.eye_tilt = eye_tilt
	l.freckles = freckles
	l.mole = mole
	l.body_art = art
