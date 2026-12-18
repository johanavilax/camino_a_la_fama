class_name JobRewards
extends RefCounted
## Lo que dio un trabajo o una cita al terminarlo (resultado de una jugada, no se guarda).

var money := 0
var fans := 0
var style_bonus := 0        # % extra de fans por ir vestida con el estilo del trabajo
var affection := 0          # solo en citas
var new_level := -1         # nivel de relación nuevo si subió (citas), o -1
var ranks_gained := 0
