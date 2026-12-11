extends Node
## Decouples gameplay systems from presentation. Anything that wants to shout
## to the rest of the game emits here; HUD and objectives listen.

signal resource_gathered(item_id: String, amount: int)
signal creature_recruited(creature: Node)
signal creature_state_changed(creature: Node, state_label: String)
signal creature_trust_changed(creature: Node, trust: int, required: int)
signal building_placed(building: Node)
signal worker_assigned(building: Node, creature: Node)
signal production_started(building: Node, output_id: String)
signal production_completed(building: Node, output_id: String, amount: int)
signal production_blocked(building: Node, missing: Dictionary)
signal interaction_target_changed(target: Node)
signal placement_changed(active: bool)
signal region_changed(region_name: String)
signal toast(text: String, kind: String)


func say(text: String, kind: String = "info") -> void:
	toast.emit(text, kind)
