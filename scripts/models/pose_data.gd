class_name PoseData
extends Resource
## Una pose de la Laura por piezas (data/poses.json). Cada pose tiene su carpeta de capas
## art/doll/<id>/ y sus propias prendas, porque la ropa se acomoda distinto en cada pose.

@export var id := ""
@export var name_key := ""
@export var feet := "flat"            ## flat (descalza o zapatos bajos) o tiptoe (para tacones)
@export var fits: Array[String] = []  ## estilos que le quedan bien (casual, elegante...)
@export var contest_bonus := 0        ## puntos extra en el concurso de modelaje
@export var ready := false            ## false = la hoja de la pose existe pero aún no tiene ropa


static func from_dict(d: Dictionary) -> PoseData:
	var p := PoseData.new()
	p.id = str(d["id"])
	p.name_key = str(d.get("name", ""))
	p.feet = str(d.get("feet", "flat"))
	for s in d.get("fits", []):
		p.fits.append(str(s))
	p.contest_bonus = int(d.get("contest_bonus", 0))
	p.ready = bool(d.get("ready", false))
	return p


func folder() -> String:
	return "res://art/doll/%s/" % id


func display_name() -> String:
	return tr(name_key)
