class_name Clock
extends RefCounted
## Hora actual en segundos (un solo lugar para poder simularla en pruebas).

static var offset := 0


static func now() -> int:
	return int(Time.get_unix_time_from_system()) + offset


const PERIODS := ["morning", "afternoon", "night"]

## Si no está vacío, fuerza el momento del día (para pruebas).
static var forced_period := ""


## Momento del día según la hora del teléfono: "morning" (6 a 13), "afternoon" (13 a 19) o "night".
static func period() -> String:
	if forced_period != "":
		return forced_period
	var hour := int(Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system()) + offset + _utc_bias())["hour"])
	if hour >= 6 and hour < 13:
		return "morning"
	if hour >= 13 and hour < 19:
		return "afternoon"
	return "night"


static func period_name(p: String = "") -> String:
	return TranslationServer.translate("TIME_" + (p if p != "" else period()).to_upper())


static func _utc_bias() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


const DAY := 86400
const WEEK := 604800
const MONDAY_SHIFT := 3 * DAY   ## el 1/1/1970 fue jueves: así las semanas empiezan el lunes


## Número del día de hoy (cambia a medianoche, hora del teléfono).
static func day() -> int:
	return (now() + _utc_bias()) / DAY


## Número de la semana (de lunes a domingo, hora del teléfono).
static func week() -> int:
	return (now() + _utc_bias() + MONDAY_SHIFT) / WEEK


## Segundos que faltan para que termine la semana.
static func seconds_to_week_end() -> int:
	return (week() + 1) * WEEK - (now() + _utc_bias() + MONDAY_SHIFT)


## "2 d 5 h", "3 h 10 min" o "12 min".
static func span_text(secs: int) -> String:
	var d := secs / DAY
	var h := (secs % DAY) / 3600
	var m := (secs % 3600) / 60
	if d > 0:
		return "%d d %d h" % [d, h]
	if h > 0:
		return "%d h %d min" % [h, m]
	return "%d min" % maxi(1, m)
