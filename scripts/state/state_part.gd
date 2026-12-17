class_name StatePart
extends RefCounted
## Base de cada parte de la partida (energía, fama, ropa...).
## Cada parte guarda sus propios datos y avisa con "changed" cuando algo cambia
## ("señal hacia arriba"): GameState escucha, guarda la partida y avisa a la interfaz.

signal changed


## Vuelve a los valores de una partida nueva.
func reset() -> void:
	pass


## Escribe sus datos en el diccionario del guardado.
func save_into(_d: Dictionary) -> void:
	pass


## Lee sus datos del diccionario del guardado (con valores por defecto si faltan).
func load_from(_d: Dictionary) -> void:
	pass
