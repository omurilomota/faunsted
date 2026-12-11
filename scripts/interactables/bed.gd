class_name BedInteractable
extends Interactable
## Sleeping advances the clock and restores the body. It is never mandatory:
## the player can choose to stay up and carry the fatigue.

var _sleeping := false


func _ready() -> void:
	prompt = "Dormir"
	kind = "bed"
	radius = 1.2
	super._ready()


func use(player: Node) -> void:
	if _sleeping:
		return
	_sleeping = true
	var p := player as Player3D
	if p != null:
		p.lock_controls(true)
	Bus.sleep_started.emit()
	Audio.play("sleep", -14.0)
	await get_tree().create_timer(1.0).timeout
	var hours := 0.0
	if WorldClock.hour >= 20.0 or WorldClock.hour < 5.0:
		hours = WorldClock.sleep_until(7.0)
	else:
		hours = WorldClock.sleep_until(WorldClock.hour + 6.0)
	Needs.sleep(hours)
	Bus.sleep_finished.emit(hours)
	await get_tree().create_timer(0.7).timeout
	if p != null:
		p.lock_controls(false)
	_sleeping = false
	Bus.toast.emit("Você dormiu %d horas e acordou disposto." % int(round(hours)), "info")
