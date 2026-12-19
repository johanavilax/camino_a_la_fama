class_name SideStories
extends StatePart
## En qué paso va cada historia de personajes y cuáles ya se terminaron.

enum Status { LOCKED, AVAILABLE, ACTIVE, DONE }

var step := {}                 # id de historia -> paso actual (solo las empezadas)
var done: Array[String] = []
var progress: StoryProgress   # para las historias que esperan a una misión (min_mission)


func reset() -> void:
	step.clear()
	done.clear()


func status(s: SideStory, rank: int) -> Status:
	if done.has(s.id):
		return Status.DONE
	if step.has(s.id):
		return Status.ACTIVE
	var story_ok := progress == null or progress.reached(s.min_mission)
	return Status.AVAILABLE if rank >= s.min_rank and story_ok else Status.LOCKED


func step_index(s: SideStory) -> int:
	return int(step.get(s.id, 0))


## El paso que toca ahora (null si está bloqueada o terminada).
func current_step(s: SideStory, rank: int) -> SideStep:
	var st := status(s, rank)
	if st == Status.LOCKED or st == Status.DONE:
		return null
	return s.steps[step_index(s)]


## La historia que esta persona tiene para ti ahora (primero las empezadas), o null.
func story_for(character_id: String, rank: int) -> SideStory:
	if progress != null:
		var mission := progress.current()
		if mission != null:
			for s in Db.side_stories:
				if s.min_mission != mission.id:
					continue
				var current := current_step(s, rank)
				if current != null and current.who == character_id:
					return s

	var found: SideStory = null
	for s in Db.side_stories:
		var cur := current_step(s, rank)
		if cur == null or cur.who != character_id:
			continue
		if status(s, rank) == Status.ACTIVE:
			return s
		if found == null:
			found = s
	return found


## Pasa al siguiente paso. Devuelve true si la historia se terminó.
func advance(s: SideStory) -> bool:
	var next := step_index(s) + 1
	if next >= s.steps.size():
		step.erase(s.id)
		done.append(s.id)
		changed.emit()
		return true
	step[s.id] = next
	changed.emit()
	return false


func save_into(d: Dictionary) -> void:
	d["side_steps"] = step.duplicate()
	d["side_done"] = done.duplicate()


func load_from(d: Dictionary) -> void:
	var saved: Dictionary = d.get("side_steps", {})
	for k in saved:
		var s := Db.side_story(str(k))
		if s != null:
			step[s.id] = clampi(int(saved[k]), 0, s.steps.size() - 1)
	for k in d.get("side_done", []):
		if Db.side_story(str(k)) != null and not done.has(str(k)):
			done.append(str(k))
