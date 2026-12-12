class_name Villager
extends CharacterBody3D
## A villager with a schedule, a workplace, a home and something to say.
## Movement is waypoint steering (no navmesh): the village is open and the
## paths are authored, so a straight line with a short obstacle probe is
## enough and costs almost nothing.

const WALK_SPEED := 1.45
const GRAVITY := 18.0

## Set on instances placed in village.tscn (nara/ivo/tala); empty when the
## villager is created by code, in which case setup() is called explicitly.
@export var npc_id := ""

var id := ""
var data: Dictionary = {}
var rig: CharacterRig
var player: Player3D

var _target := Vector3.ZERO
var _has_target := false
var _place := ""
var _activity := "idle"
var _label := ""
var _talking := false
var _line_index := 0
var _stuck := 0.0
var _talk: TalkInteractable
var _offset := Vector3.ZERO
var _hidden := false


func _ready() -> void:
	# Authored instances carry npc_id in the scene; code-built ones don't.
	if npc_id != "" and id == "":
		setup(npc_id)


func setup(npc_id: String) -> void:
	id = npc_id
	data = Registry.npc(npc_id)
	name = "Villager_%s" % npc_id
	collision_layer = 4
	collision_mask = 1
	safe_margin = 0.04
	# Authored collision in villager.tscn when present; create only as fallback.
	if get_node_or_null("Collision") == null:
		var shape := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.3
		capsule.height = 1.7
		shape.shape = capsule
		shape.position.y = 0.85
		shape.name = "Collision"
		add_child(shape)

	rig = get_node_or_null("Rig") as CharacterRig
	if rig == null:
		rig = CharacterRig.new()
		rig.name = "Rig"
		add_child(rig)
	var look: Dictionary = (data.get("look", {}) as Dictionary).duplicate()
	for key in ["skin", "hair", "shirt", "pants", "accent", "boots"]:
		if look.has(key):
			look[key] = Color(str(look[key]))
	rig.setup(look)

	_talk = get_node_or_null("Talk") as TalkInteractable
	if _talk == null:
		_talk = TalkInteractable.new()
		_talk.name = "Talk"
		add_child(_talk)
	_talk.villager = self
	_talk.prompt = "Conversar com %s" % data.get("name", "morador")

	add_to_group("villagers")
	Bus.dialogue_choice.connect(_on_choice)
	_offset = Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
	# Spawn where the schedule says they should already be, so the village is
	# alive on the first frame instead of everyone leaving home at once.
	var entry := _current_entry()
	_place = str(entry.get("place", "plaza"))
	_target = VillageLayout.waypoint(_place) + _offset
	global_position = _target


func focus_text() -> String:
	return "Conversar com %s" % data.get("name", "morador")


func _current_entry() -> Dictionary:
	var hour := WorldClock.hour
	if hour >= 21.0 or hour < 6.0:
		return {"place": str(data.get("home", "plaza")), "activity": "sleep", "label": "dormindo"}
	if Village.state == Village.State.CRISIS:
		match id:
			"nara":
				return {"place": "plaza", "activity": "idle", "label": "reunida na praça"}
			"ivo":
				return {"place": "workshop_bench", "activity": "hammer", "label": "protegendo a oficina"}
			"tala":
				return {"place": "farm", "activity": "hoe", "label": "protegendo a horta"}
	if Village.state == Village.State.RECOVERY:
		return {"place": "plaza", "activity": "idle", "label": "ajudando na recuperação"}
	var schedule: Array = data.get("schedule", [])
	for entry in schedule:
		if hour >= float(entry["from"]) and hour < float(entry["to"]):
			return entry
	return schedule[0] if not schedule.is_empty() else {"place": "plaza", "activity": "idle", "label": ""}


func _physics_process(delta: float) -> void:
	if _talking:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		velocity.y -= GRAVITY * delta
		move_and_slide()
		rig.set_motion(0.0)
		rig.set_activity("idle")
		if player != null and is_instance_valid(player):
			var to := player.global_position - global_position
			to.y = 0.0
			if to.length() > 0.2:
				rig.rotation.y = lerp_angle(rig.rotation.y, atan2(-to.x, -to.z), minf(1.0, delta * 6.0))
		return

	var entry := _current_entry()
	var place := str(entry.get("place", "plaza"))
	_activity = str(entry.get("activity", "idle"))
	_label = str(entry.get("label", ""))
	if place != _place:
		_place = place
		_target = VillageLayout.waypoint(place) + _offset
		_has_target = true

	var to := _target - global_position
	to.y = 0.0
	var distance := to.length()
	if _has_target and distance > 0.75:
		var direction := to.normalized()
		# Short probe: if something solid is right ahead, slide around it.
		var space := get_world_3d().direct_space_state
		var from := global_position + Vector3(0, 0.9, 0)
		var query := PhysicsRayQueryParameters3D.create(from, from + direction * 1.3, 1)
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			direction = direction.rotated(Vector3.UP, 0.85)
		velocity.x = direction.x * WALK_SPEED
		velocity.z = direction.z * WALK_SPEED
		rig.rotation.y = lerp_angle(rig.rotation.y, atan2(-direction.x, -direction.z), minf(1.0, delta * 7.0))
		rig.set_motion(0.55)
		_stuck += delta
		if _stuck > 2.5:
			_stuck = 0.0
			_target = VillageLayout.waypoint(place) + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5))
	else:
		_has_target = false
		_stuck = 0.0
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		rig.set_motion(0.0)
		# C2: a standing villager waves when the player is close.
		var wave := false
		if player != null and is_instance_valid(player):
			var dp := player.global_position - global_position
			dp.y = 0.0
			wave = dp.length() < 3.5
		rig.set_activity("wave" if wave else _activity)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	move_and_slide()

	if player != null and is_instance_valid(player):
		var to_player := player.global_position - global_position
		to_player.y = 0.0
		rig.look_target = player if to_player.length() < 6.0 else null

	# At home and asleep, the villager goes inside: the porch is the last
	# place we see them, which is enough to sell the routine.
	var asleep := _activity == "sleep" and global_position.distance_to(_target) < 1.6
	if asleep != _hidden:
		_hidden = asleep
		rig.visible = not asleep
		_talk.enabled = not asleep


func begin_dialogue(player_node: Node) -> void:
	if _talking:
		return
	_talking = true
	player = player_node as Player3D
	if player != null:
		player.lock_controls(true)
	_line_index = 0
	var context := _context()
	var line := Registry.npc_line(id, context, _line_index)
	Bus.dialogue_started.emit(id, str(data.get("name", "")), str(data.get("role", "")), line, _options())
	Audio.play("click", -18.0)


func _context() -> String:
	if not Relationships.met(id):
		return "first"
	if Relationships.value(id) >= 60.0 and Village.is_calm() and randf() < 0.55:
		return "friend"
	return Village.dialogue_context()


func _options() -> Array:
	var options: Array = [{"id": "talk", "label": "Conversar"}]
	match id:
		"nara":
			if Village.shop_open():
				options.append({"id": "buy", "label": "Comprar pão (6 moedas)"})
				options.append({"id": "sell", "label": "Vender sucata (4 moedas)"})
				if not Inventory.has("backpack"):
					options.append({"id": "backpack", "label": "Comprar mochila (18 moedas)"})
			else:
				options.append({"id": "closed", "label": "Perguntar sobre a loja"})
		"ivo":
			options.append({"id": "repair", "label": "Consertar ferramenta (2 sucata)"})
		"tala":
			options.append({"id": "seeds", "label": "Pedir sementes"})
	if Village.state == Village.State.CRISIS and not Village.help_given:
		options.append({"id": "help", "label": "Ajudar a vila (3 madeira)"})
	options.append({"id": "bye", "label": "Até logo"})
	return options


func _on_choice(npc_id: String, option: String) -> void:
	if npc_id != id or not _talking:
		return
	match option:
		"talk":
			_line_index += 1
			Relationships.add(id, 2.0)
			var line := Registry.npc_line(id, _context(), _line_index)
			Bus.dialogue_advanced.emit(id, line)
			Audio.play("click", -20.0)
		"buy":
			if Inventory.has("coin", 6):
				Inventory.remove("coin", 6)
				Inventory.add("bread", 1)
				Relationships.add(id, 1.0)
				Bus.toast.emit("Você comprou pão por 6 moedas.", "trade")
				Audio.play("pickup", -14.0)
			else:
				Bus.toast.emit("Você não tem moedas suficientes.", "warn")
		"sell":
			if Inventory.has("scrap", 1):
				Inventory.remove("scrap", 1)
				Inventory.add("coin", 4)
				Relationships.add(id, 1.0)
				Bus.toast.emit("Você vendeu sucata por 4 moedas.", "trade")
				Audio.play("pickup", -14.0)
			else:
				Bus.toast.emit("Você não tem sucata para vender.", "warn")
		"backpack":
			if Inventory.has("coin", 18):
				Inventory.remove("coin", 18)
				Inventory.add("backpack", 1)
				Inventory.add_slots(8)
				Relationships.add(id, 3.0)
				Bus.toast.emit("Você comprou uma mochila de retalhos. Espaço extra: 8 itens.", "trade")
				Audio.play("pickup", -12.0)
			else:
				Bus.toast.emit("A mochila custa 18 moedas.", "warn")
		"closed":
			Bus.dialogue_advanced.emit(id, "A loja está fechada. Sem estoque, não há o que vender — e eu não vou fingir que há.")
		"repair":
			if Inventory.has("scrap", 2):
				Inventory.remove("scrap", 2)
				Inventory.add("hammer", 1)
				Progression.add_xp("crafting", 18.0)
				Relationships.add(id, 4.0)
				Bus.toast.emit("Ivo remendou um martelo para você.", "craft")
				Audio.play("pickup", -12.0)
			else:
				Bus.toast.emit("Ivo precisa de 2 sucatas para o conserto.", "warn")
		"seeds":
			Inventory.add("seed", 2)
			Relationships.add(id, 3.0)
			Progression.add_xp("farming", 8.0)
			Bus.toast.emit("Tala separou duas sementes para você.", "info")
		"help":
			if Inventory.has("wood", 3):
				Inventory.remove("wood", 3)
				Relationships.add(id, 15.0)
				Bus.help_given.emit()
				Bus.toast.emit("Você entregou madeira para reforçar a mercearia. A vila vai lembrar.", "event")
				Audio.play("pickup", -10.0)
			else:
				Bus.toast.emit("Você precisa de 3 madeiras para ajudar.", "warn")
		"bye":
			end_dialogue()


func end_dialogue() -> void:
	if not _talking:
		return
	_talking = false
	if player != null and is_instance_valid(player):
		player.lock_controls(false)
	Bus.dialogue_ended.emit(id)
