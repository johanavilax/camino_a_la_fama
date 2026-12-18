class_name DialogueLine
extends Resource
## Una línea de diálogo: quién habla y qué dice (ambos son claves de traducción).
## "{name}" se reemplaza por el nombre de la protagonista al mostrarse.

@export var speaker_key := ""
@export var text_key := ""


static func from_dict(d: Dictionary) -> DialogueLine:
	var l := DialogueLine.new()
	l.speaker_key = str(d.get("who", ""))
	l.text_key = str(d.get("text", ""))
	return l


static func list_from(arr: Array) -> Array[DialogueLine]:
	var out: Array[DialogueLine] = []
	for d in arr:
		out.append(DialogueLine.from_dict(d))
	return out


## Línea con texto ya traducido (para frases armadas en el código).
static func said(speaker: String, text: String) -> DialogueLine:
	var l := DialogueLine.new()
	l.speaker_key = speaker
	l.text_key = text
	return l


func speaker() -> String:
	return tr(speaker_key) if speaker_key != "" else ""


func text() -> String:
	return tr(text_key)
