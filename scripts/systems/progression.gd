extends Node
## Skills grow by use. Small numbers, no trees: each level is a real, felt
## improvement to one activity.

signal changed

const SKILLS := {
	"survival": "Sobrevivência",
	"building": "Construção",
	"taming": "Domesticação",
	"farming": "Agricultura",
	"cooking": "Culinária",
	"crafting": "Artesanato",
}

var skills: Dictionary = {}


func _ready() -> void:
	for id in SKILLS:
		skills[id] = {"xp": 0.0, "level": 1}


func add_xp(skill: String, amount: float) -> void:
	if not skills.has(skill):
		return
	var entry: Dictionary = skills[skill]
	entry["xp"] = float(entry["xp"]) + amount
	var needed := xp_to_next(int(entry["level"]))
	while float(entry["xp"]) >= needed:
		entry["xp"] = float(entry["xp"]) - needed
		entry["level"] = int(entry["level"]) + 1
		needed = xp_to_next(int(entry["level"]))
		Bus.toast.emit("%s subiu para o nível %d." % [SKILLS[skill], int(entry["level"])], "skill")
		Bus.skill_changed.emit(skill, int(entry["level"]))
	changed.emit()


func level(skill: String) -> int:
	return int(skills.get(skill, {}).get("level", 1))


func xp_to_next(level_value: int) -> float:
	return 40.0 + float(level_value) * 30.0


func progress(skill: String) -> float:
	var entry: Dictionary = skills.get(skill, {})
	if entry.is_empty():
		return 0.0
	return clampf(float(entry["xp"]) / xp_to_next(int(entry["level"])), 0.0, 1.0)


## Taming gets easier with practice: fewer gifts are needed per trust point.
func taming_bonus() -> float:
	return 1.0 + float(level("taming") - 1) * 0.15
