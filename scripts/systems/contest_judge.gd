class_name ContestJudge
extends RefCounted
## Califica un Duelo de Estilo: tres jueces ponen nota del 1 al 10 a ti y a la rival.
## Tu nota sube con cada prenda del estilo del tema y con tu rango.


static func judge(tier: ContestTier, theme: ContestTheme, style_matches: int, rank: int) -> ContestResult:
	var res := ContestResult.new()
	res.played = true
	res.tier = tier
	res.theme = theme
	for i in 3:
		res.my_scores.append(_score(3.0 + style_matches * 1.4 + rank * 0.2))
		res.rival_scores.append(_score(tier.opponent))
	res.won = res.my_total() > res.rival_total()
	var celeb: CelebrityData = Db.celebrities[randi() % Db.celebrities.size()]
	res.rival_name = celeb.display_name()
	return res


static func _score(base: float) -> float:
	return snappedf(clampf(base + randf_range(-1.5, 1.5), 1.0, 10.0), 0.1)
