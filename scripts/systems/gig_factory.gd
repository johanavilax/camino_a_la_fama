class_name GigFactory
extends RefCounted
## Inventa encargos para la Agenda de Dex: lugar abierto al azar, una marca y un tipo
## de trabajo. Pagan más cuanto más cerca estás del siguiente rango.


static func make(counter: int, city_id: String, rank: int) -> JobData:
	var open_locs: Array[LocationData] = []
	for loc in Db.locations_in(city_id):
		if rank >= loc.min_rank:
			open_locs.append(loc)
	if open_locs.is_empty():
		open_locs = Db.locations_in(city_id)
	var loc: LocationData = open_locs[randi() % open_locs.size()]
	var kind: Dictionary = Db.gig_kinds[randi() % Db.gig_kinds.size()]
	var task_keys: Array = Db.gig_task_sets[randi() % Db.gig_task_sets.size()]
	var target := next_target(rank)
	var fans := maxi(60, int(target * randf_range(0.05, 0.09)))
	var taps := 4 + rank

	var j := JobData.new()
	j.id = "gig_%d" % counter
	j.is_gig = true
	j.city_id = city_id
	j.location_id = loc.id
	j.gig_kind_key = str(kind["name"])
	j.brand_key = Db.brand_keys[randi() % Db.brand_keys.size()]
	j.style = str(kind["style"])
	j.fans = fans
	j.money = int(fans * randf_range(0.5, 0.9))
	for k in task_keys:
		j.tasks.append(JobTask.make(str(k), taps + randi() % 3))
	return j


static func next_target(rank: int) -> int:
	if rank + 1 < Db.ranks.size():
		return Db.ranks[rank + 1].fans
	return Db.ranks[Db.ranks.size() - 1].fans * 2
