extends Node
## Global signal bus. Systems talk through here instead of holding references
## to each other, which keeps the simulation and the presentation decoupled.

signal toast(text: String, kind: String)
signal interaction_changed(prompt: String, enabled: bool)
signal dialogue_started(npc_id: String, npc_name: String, role: String, line: String, options: Array)
signal dialogue_advanced(npc_id: String, line: String)
signal dialogue_choice(npc_id: String, option: String)
signal dialogue_ended(npc_id: String)
signal time_changed(hour: float, day: int)
signal phase_changed(phase: String)
signal needs_changed
signal inventory_changed
signal event_state_changed(state: int, label: String)
signal creature_state_changed(label: String)
signal creature_recruited(creature_name: String)
signal relationship_changed(npc_id: String, value: float)
signal skill_changed(skill: String, level: int)
signal sleep_started
signal sleep_finished(hours: float)
signal player_spawned(player: Node3D)
signal shop_toggled(open: bool)
signal help_given
signal objective_changed(text: String, progress: int, goal: int, done: bool)
signal tool_changed(tool_id: String)
