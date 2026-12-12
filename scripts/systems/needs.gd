extends Node
## Survival needs. Gradual and forgiving: they shape how the day feels, they
## never kill the player. Hunger/thirst/energy/fatigue decay with in-game time.

signal changed

var hunger := 78.0
var thirst := 74.0
var energy := 88.0
var fatigue := 18.0

var _sprinting := false
var _emit_timer := 0.0

const DECAY := {"hunger": 3.4, "thirst": 4.6, "energy": 1.6, "fatigue": 3.2}


func _ready() -> void:
	WorldClock.time_advanced.connect(_on_time_advanced)
	# B3: bridge the local signal to the global bus so the HUD (which listens
	# to Bus.needs_changed) updates in real time. See BUG-011.
	changed.connect(func(): Bus.needs_changed.emit())


func _process(delta: float) -> void:
	if _sprinting:
		energy = maxf(0.0, energy - 2.4 * delta)
		fatigue = minf(100.0, fatigue + 0.55 * delta)
	_emit_timer += delta
	if _emit_timer >= 0.25:
		_emit_timer = 0.0
		changed.emit()


func _on_time_advanced(hours: float) -> void:
	hunger = maxf(0.0, hunger - DECAY["hunger"] * hours)
	thirst = maxf(0.0, thirst - DECAY["thirst"] * hours)
	energy = maxf(0.0, energy - DECAY["energy"] * hours)
	fatigue = minf(100.0, fatigue + DECAY["fatigue"] * hours)
	changed.emit()


func set_sprinting(value: bool) -> void:
	_sprinting = value


func consume(data: Dictionary) -> void:
	hunger = minf(100.0, hunger + float(data.get("hunger", 0.0)))
	thirst = minf(100.0, thirst + float(data.get("thirst", 0.0)))
	energy = minf(100.0, energy + float(data.get("energy", 0.0)))
	changed.emit()


func sleep(hours: float) -> void:
	energy = minf(100.0, energy + hours * 11.0)
	fatigue = maxf(0.0, fatigue - hours * 13.0)
	hunger = maxf(0.0, hunger - hours * 2.0)
	thirst = maxf(0.0, thirst - hours * 2.8)
	changed.emit()


## Multiplier applied to movement speed. Never below 0.72 so the player is
## slowed, not crippled.
func speed_multiplier() -> float:
	var mul := 1.0
	if hunger < 20.0:
		mul *= 0.92
	if hunger < 8.0:
		mul *= 0.9
	if thirst < 20.0:
		mul *= 0.94
	if thirst < 8.0:
		mul *= 0.9
	if energy < 15.0:
		mul *= 0.88
	if fatigue > 80.0:
		mul *= 0.92
	return clampf(mul, 0.72, 1.0)


func can_sprint() -> bool:
	return energy > 8.0 and fatigue < 96.0


func worst_need() -> String:
	var worst := "hunger"
	var value := hunger
	if thirst < value:
		worst = "thirst"
		value = thirst
	if energy < value:
		worst = "energy"
		value = energy
	if 100.0 - fatigue < value:
		worst = "fatigue"
	return worst


func status_line() -> String:
	if hunger < 12.0:
		return "Você está com muita fome."
	if thirst < 12.0:
		return "Sua garganta está seca."
	if fatigue > 88.0:
		return "Seus olhos pesam. Você precisa dormir."
	if energy < 15.0:
		return "Você está sem energia."
	return ""
