class_name TalkResult
extends RefCounted
## Lo que pasó al hablar con alguien que tiene una historia (resultado de una jugada, no se guarda).

var story: SideStory
var step: SideStep
var ok := false          # false si falta cumplir la condición del paso
var started := false     # era el primer paso
var finished := false    # era el último paso
var next_who := ""       # a quién hay que buscar ahora
