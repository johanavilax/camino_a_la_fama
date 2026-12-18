class_name Work
extends StatePart
## El trabajo (o cita) que se está haciendo, su avance por tarea y cuántos se terminaron.

var active_id := ""
var progress: Array[int] = []
var completed := {}   # id -> veces
var last_done := {}   # id -> cuándo se terminó por última vez (Clock.now)


func reset() -> void:
	active_id = ""
	progress.clear()
	completed.clear()
	last_done.clear()


func start(job: JobData) -> void:
	if active_id == job.id:
		return
	active_id = job.id
	progress.clear()
	for _t in job.tasks:
		progress.append(0)
	changed.emit()


func is_active(job: JobData) -> bool:
	return job != null and active_id == job.id


func task_done(job: JobData, index: int) -> bool:
	return progress[index] >= job.tasks[index].taps


## Avanza una tarea un paso (no gasta energía: eso lo decide GameState).
func tap(index: int) -> void:
	advance(index, 1)


## Avanza una tarea varios pasos (un minijuego bien jugado), sin pasarse del total.
func advance(index: int, steps: int, limit: int = 1 << 30) -> void:
	progress[index] = mini(progress[index] + maxi(steps, 0), limit)
	changed.emit()


func all_done(job: JobData) -> bool:
	for i in progress.size():
		if not task_done(job, i):
			return false
	return true


func finish(job: JobData) -> void:
	completed[job.id] = int(completed.get(job.id, 0)) + 1
	last_done[job.id] = Clock.now()
	active_id = ""
	progress.clear()
	changed.emit()


## Deja el trabajo activo sin terminar (por ejemplo, si ya no existe).
func cancel() -> void:
	active_id = ""
	progress.clear()


## Segundos que faltan para poder repetir un trabajo o cita (0 = ya se puede).
## Los trabajos de la agenda de Dex no esperan: se reemplazan por otros al terminarlos.
func wait_left(job: JobData) -> int:
	if job == null or job.is_gig or not last_done.has(job.id):
		return 0
	var hours := float(Db.repeat_hours.get("date" if job.is_date() else "job", 0))
	return maxi(0, int(last_done[job.id]) + int(hours * 3600) - Clock.now())


func total_completed() -> int:
	var total := 0
	for k in completed:
		total += int(completed[k])
	return total


func save_into(d: Dictionary) -> void:
	d["active_job"] = {"id": active_id, "progress": progress.duplicate()} if active_id != "" else {}
	d["jobs_completed"] = completed.duplicate()
	d["jobs_last"] = last_done.duplicate()


func load_from(d: Dictionary) -> void:
	completed = (d.get("jobs_completed", {}) as Dictionary).duplicate()
	last_done = (d.get("jobs_last", {}) as Dictionary).duplicate()
	var aj: Dictionary = d.get("active_job", {})
	if aj.has("id"):
		active_id = str(aj["id"])
		progress.clear()
		for p in aj.get("progress", []):
			progress.append(int(p))
