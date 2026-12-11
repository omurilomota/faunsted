extends Node
## The village's mood: CALM -> TENSION -> CRISIS -> RECOVERY -> CALM.
## The first crisis is a supply shortage. It is scripted but not cosmetic:
## it closes the shop, moves villagers, blocks the forest path and changes
## what everyone says.

signal state_changed(state: int, label: String)
signal stage_changed(stage: int)

enum State { CALM, TENSION, CRISIS, RECOVERY }

const LABELS := {
	State.CALM: "Calmaria",
	State.TENSION: "Tensão",
	State.CRISIS: "Crise",
	State.RECOVERY: "Recuperação",
}

const CRISIS_DAY := 2
const TENSION_HOUR := 13.0
const CRISIS_HOUR := 15.5
const RECOVERY_HOUR := 18.5
const CALM_HOUR := 7.0

var state: int = State.CALM
var stage: int = 0
var auto := true
var help_given := false
var crisis_seen := false

var _last_day := 1


func _ready() -> void:
	WorldClock.day_changed.connect(_on_day_changed)
	WorldClock.hour_changed.connect(_on_hour_changed)
	Bus.help_given.connect(_on_help_given)


func _on_day_changed(day: int) -> void:
	_last_day = day


func _on_hour_changed(hour: float) -> void:
	if not auto:
		return
	if WorldClock.day < CRISIS_DAY:
		return
	if WorldClock.day > CRISIS_DAY:
		if state != State.CALM:
			_set_state(State.CALM)
		return
	if state == State.CALM and hour >= TENSION_HOUR:
		_set_state(State.TENSION)
	elif state == State.TENSION and hour >= CRISIS_HOUR:
		_set_state(State.CRISIS)
	elif state == State.CRISIS and (hour >= RECOVERY_HOUR or help_given):
		_set_state(State.RECOVERY)
	elif state == State.RECOVERY and hour >= 22.0:
		_set_state(State.CALM)


func _on_help_given() -> void:
	help_given = true
	if state == State.CRISIS:
		_set_state(State.RECOVERY)


func _set_state(next: int) -> void:
	if next == state:
		return
	state = next
	stage += 1
	if state == State.CRISIS:
		crisis_seen = true
	state_changed.emit(state, LABELS[state])
	stage_changed.emit(stage)
	Bus.event_state_changed.emit(state, LABELS[state])


func label() -> String:
	return LABELS.get(state, "?")


func is_calm() -> bool:
	return state == State.CALM


func shop_open() -> bool:
	return state != State.CRISIS


func crisis_active() -> bool:
	return state == State.CRISIS


## Debug / test hook: jump straight to a state without waiting for the clock.
func force_state(next: int) -> void:
	_set_state(next)


func advance_stage() -> void:
	match state:
		State.CALM:
			_set_state(State.TENSION)
		State.TENSION:
			_set_state(State.CRISIS)
		State.CRISIS:
			_set_state(State.RECOVERY)
		State.RECOVERY:
			_set_state(State.CALM)


## Context key used to pick dialogue lines.
func dialogue_context() -> String:
	match state:
		State.TENSION:
			return "tension"
		State.CRISIS:
			return "crisis"
		State.RECOVERY:
			return "recovery"
	if WorldClock.hour < 11.0:
		return "morning"
	if WorldClock.hour < 17.0:
		return "day"
	return "night"
