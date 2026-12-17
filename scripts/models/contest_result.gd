class_name ContestResult
extends RefCounted
## Lo que pasó en un Duelo de Estilo (resultado de una jugada, no se guarda).

var played := false     # false si no había energía
var won := false
var my_scores: Array[float] = []
var rival_scores: Array[float] = []
var rival_name := ""
var tier: ContestTier
var theme: ContestTheme


func my_total() -> float:
	var t := 0.0
	for s in my_scores:
		t += s
	return t


func rival_total() -> float:
	var t := 0.0
	for s in rival_scores:
		t += s
	return t
