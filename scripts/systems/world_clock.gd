extends Node
## In-game clock. One day lasts DAY_LENGTH_MINUTES of real time; the clock is
## the single source of truth for schedules, lighting and needs decay.

signal time_advanced(hours: float)
signal hour_changed(hour: float)
signal day_changed(day: int)
signal phase_changed(phase: String)

const DAY_LENGTH_MINUTES := 14.0
const START_HOUR := 7.5

var hour: float = START_HOUR
var day: int = 1
var paused := false
var speed := 1.0

var _phase := ""


func _ready() -> void:
	_phase = phase()
	Bus.time_changed.emit(hour, day)


func _process(delta: float) -> void:
	if paused:
		return
	advance(delta * 24.0 / (DAY_LENGTH_MINUTES * 60.0) * speed)


func advance(hours: float) -> void:
	if hours <= 0.0:
		return
	hour += hours
	while hour >= 24.0:
		hour -= 24.0
		day += 1
		day_changed.emit(day)
	time_advanced.emit(hours)
	hour_changed.emit(hour)
	Bus.time_changed.emit(hour, day)
	var current := phase()
	if current != _phase:
		_phase = current
		phase_changed.emit(current)
		Bus.phase_changed.emit(current)


func set_hour(value: float) -> void:
	var target := fposmod(value, 24.0)
	var diff := target - hour
	if diff < 0.0:
		diff += 24.0
	advance(diff)


## Advances to the next occurrence of `target_hour` (used by sleep).
func sleep_until(target_hour: float) -> float:
	var target := fposmod(target_hour, 24.0)
	var diff := target - hour
	if diff <= 0.0:
		diff += 24.0
	advance(diff)
	return diff


func phase() -> String:
	if hour >= 5.0 and hour < 11.0:
		return "manhã"
	if hour >= 11.0 and hour < 17.0:
		return "tarde"
	if hour >= 17.0 and hour < 22.0:
		return "noite"
	return "madrugada"


func is_night() -> bool:
	return hour >= 19.0 or hour < 6.0


## 0 at full day, 1 at full night. Drives lights, windows and ambience.
func night_factor() -> float:
	if hour >= 20.0 or hour < 5.0:
		return 1.0
	if hour >= 18.0:
		return (hour - 18.0) / 2.0
	if hour < 6.5:
		return 1.0 - (hour - 5.0) / 1.5
	return 0.0


func time_string() -> String:
	var h := int(hour)
	var m := int((hour - float(h)) * 60.0)
	return "%02d:%02d" % [h, m]


func day_label() -> String:
	return "Dia %d · %s" % [day, time_string()]
