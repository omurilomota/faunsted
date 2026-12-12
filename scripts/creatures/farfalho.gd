class_name Farfalho
extends CharacterBody3D
## The Farfalho: a mossy, curious creature that watches before it trusts.
## Independent behaviour (wander, watch, approach, rest, sleep) and a taming
## loop based on food, patience and proximity.
## Animation: when the rigged anchor model (DEC-012) is present, skeletal
## clips drive the body; otherwise the legacy bob/squash runs as fallback.

enum State { WANDER, WATCH, APPROACH, EAT, FOLLOW, REST, SLEEP }

const GRAVITY := 18.0
const TRUST_FRIEND := 100.0

var trust := 0.0
var recruited := false
var state: int = State.WANDER
var player: Player3D

var _model: Node3D
var _body: Node3D
var _core: MeshInstance3D
var _anim: AnimationPlayer
var _clip := ""
var _light: OmniLight3D
var _interact: CreatureInteractable
var _target := Vector3.ZERO
var _timer := 0.0
var _state_time := 0.0
var _cooldown := 0.0
var _hop := 0.0
var _fed_once := false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	# Prefer authored Collision/Model/Body/Light nodes from farfalho.tscn.
	if get_node_or_null("Collision") == null:
		var shape := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.3
		capsule.height = 0.7
		shape.shape = capsule
		shape.position.y = 0.35
		shape.name = "Collision"
		add_child(shape)

	# Blender-authored model: the wrapper carries facing, the body wrapper
	# carries bob/squash so the sleep animation never fights the base scale.
	_model = get_node_or_null("Model") as Node3D
	if _model == null:
		_model = Node3D.new()
		_model.name = "Model"
		_model.rotation.y = PI
		add_child(_model)
	_body = _model.get_node_or_null("Body") as Node3D
	if _body == null:
		_body = Node3D.new()
		_body.name = "Body"
		_model.add_child(_body)
		var visual := AssetLibrary.farfalho_anchor()
		var player_node := visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if player_node != null and player_node.has_animation("idle"):
			_anim = player_node
			visual.scale = Vector3.ONE * 0.78
			_body.add_child(visual)
		else:
			visual.queue_free()
			visual = AssetLibrary.farfalho()
			visual.scale = Vector3.ONE * 0.78
			_body.add_child(visual)
		_light = OmniLight3D.new()
		_light.name = "CoreLight"
		_light.position = Vector3(0, 0.3, -0.26)
		_light.light_color = Color(1.0, 0.68, 0.34)
		_light.light_energy = 0.6
		_light.omni_range = 2.2
		_body.add_child(_light)
	else:
		_light = _body.get_node_or_null("CoreLight") as OmniLight3D

	_interact = get_node_or_null("Interact") as CreatureInteractable
	if _interact == null:
		_interact = CreatureInteractable.new()
		_interact.name = "Interact"
		add_child(_interact)
	_interact.creature = self

	add_to_group("creature")
	global_position = VillageLayout.DEN + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5))
	_pick_wander_target()
	Bus.creature_state_changed.emit("observando")


func focus_text() -> String:
	if recruited:
		return "Fazer carinho no Farfalho"
	if Inventory.has("berry") or Inventory.has("mushroom"):
		return "Oferecer fruta ao Farfalho"
	return "Observar o Farfalho"


func can_interact() -> bool:
	return _cooldown <= 0.0


func _physics_process(delta: float) -> void:
	_timer -= delta
	_state_time += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	if player == null or not is_instance_valid(player):
		var found := get_tree().get_first_node_in_group("player")
		player = found as Player3D

	var to_player := Vector3.ZERO
	var player_distance := 999.0
	if player != null:
		to_player = player.global_position - global_position
		to_player.y = 0.0
		player_distance = to_player.length()

	if recruited:
		_follow(delta, player_distance)
	else:
		_think(delta, player_distance)

	_animate(delta, player_distance)
	_apply_gravity(delta)


func _think(delta: float, player_distance: float) -> void:
	var night := WorldClock.is_night()
	if night and state != State.SLEEP and state != State.EAT:
		if global_position.distance_to(VillageLayout.DEN) > 3.0:
			_set_state(State.REST)
			_target = VillageLayout.DEN
		else:
			_set_state(State.SLEEP)
		return
	if state == State.SLEEP:
		if not night:
			_set_state(State.WANDER)
			_pick_wander_target()
		return
	if state == State.EAT:
		if _timer <= 0.0:
			_set_state(State.WANDER)
			_pick_wander_target()
		return
	if player_distance < 3.0 and trust >= 25.0:
		_set_state(State.WATCH)
		_face(to_player_direction())
		return
	if player_distance < 11.0:
		if state != State.WATCH:
			_set_state(State.WATCH)
		_face(to_player_direction())
		if trust >= 45.0 and player_distance > 2.6:
			_set_state(State.APPROACH)
			_target = player.global_position
		if _timer <= 0.0:
			_timer = randf_range(2.5, 5.0)
			if randf() < 0.35:
				Audio.play_at("creature", global_position, -14.0, randf_range(0.9, 1.15))
		return
	if state == State.WATCH or state == State.APPROACH:
		_set_state(State.WANDER)
		_pick_wander_target()
	if state == State.WANDER:
		var to := _target - global_position
		to.y = 0.0
		if to.length() < 0.8 or _timer <= 0.0:
			_pick_wander_target()
		else:
			_move_toward(_target, 1.15, delta)
	elif state == State.REST:
		var to := _target - global_position
		to.y = 0.0
		if to.length() < 0.9:
			_set_state(State.SLEEP)
		else:
			_move_toward(_target, 1.6, delta)


func _follow(delta: float, player_distance: float) -> void:
	if player == null:
		return
	if WorldClock.is_night() and player_distance > 30.0:
		_set_state(State.REST)
		_target = VillageLayout.DEN
		return
	if player_distance > 2.4:
		var speed := 3.4 if player_distance > 6.0 else 2.2
		_move_toward(player.global_position, speed, delta)
		_set_state(State.FOLLOW)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		_face(to_player_direction())
		if WorldClock.is_night():
			_set_state(State.REST)
		else:
			_set_state(State.WATCH)


func _move_toward(point: Vector3, speed: float, delta: float) -> void:
	var to := point - global_position
	to.y = 0.0
	if to.length() < 0.05:
		return
	var direction := to.normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_face(direction)
	_hop += delta * (6.0 + speed * 1.5)


func _face(direction: Vector3) -> void:
	if direction.length() < 0.01:
		return
	_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-direction.x, -direction.z) + PI, 0.18)


func to_player_direction() -> Vector3:
	if player == null:
		return Vector3.ZERO
	var to := player.global_position - global_position
	to.y = 0.0
	return to.normalized()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	move_and_slide()


func _animate(delta: float, player_distance: float) -> void:
	if _body == null:
		return
	var moving := Vector2(velocity.x, velocity.z).length() > 0.2
	var bob := sin(_hop) * 0.05 if moving else sin(_state_time * 2.2) * 0.02
	_body.position.y = bob
	if state == State.SLEEP:
		_body.rotation.x = lerpf(_body.rotation.x, 0.35, minf(1.0, delta * 3.0))
		_body.scale = _body.scale.lerp(Vector3(1.0, 0.82, 1.0), minf(1.0, delta * 3.0))
	else:
		_body.rotation.x = lerpf(_body.rotation.x, 0.0, minf(1.0, delta * 5.0))
		_body.scale = _body.scale.lerp(Vector3.ONE, minf(1.0, delta * 5.0))
	if _light != null:
		_light.light_energy = 0.55 + sin(_state_time * 2.6) * 0.12
	if player_distance < 4.0 and state != State.SLEEP:
		_face(to_player_direction())
	if _anim == null:
		return
	var is_moving := Vector2(velocity.x, velocity.z).length() > 0.2
	var want := "idle"
	if state == State.EAT:
		want = "interact"
	elif state == State.SLEEP or state == State.REST:
		want = "tired"
	elif is_moving:
		want = "walk"
	if want != _clip and _anim.has_animation(want):
		_clip = want
		_anim.play(want)


func _pick_wander_target() -> void:
	var center := VillageLayout.DEN if not recruited else global_position
	var angle := randf() * TAU
	var radius := randf_range(2.0, 7.0)
	_target = center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
	_timer = randf_range(3.5, 7.0)
	if state != State.SLEEP:
		_set_state(State.WANDER)


func _set_state(next: int) -> void:
	if state == next:
		return
	state = next
	_state_time = 0.0
	var labels := {
		State.WANDER: "vagando perto da floresta",
		State.WATCH: "observando você",
		State.APPROACH: "se aproximando",
		State.EAT: "comendo",
		State.FOLLOW: "seguindo você",
		State.REST: "procurando um lugar para descansar",
		State.SLEEP: "dormindo",
	}
	Bus.creature_state_changed.emit(labels.get(next, ""))


func interact(player_node: Node) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.2
	var food := ""
	if Inventory.has("berry"):
		food = "berry"
	elif Inventory.has("mushroom"):
		food = "mushroom"
	if food != "":
		Inventory.remove(food, 1)
		var gain := 15.0 * Progression.taming_bonus()
		trust = minf(TRUST_FRIEND, trust + gain)
		Progression.add_xp("taming", 14.0)
		_set_state(State.EAT)
		_timer = 1.6
		Audio.play_at("creature_happy", global_position, -8.0, 1.1)
		Bus.toast.emit("O Farfalho aceitou %s. Confiança: %d%%" % [Registry.item_name(food).to_lower(), int(trust)], "creature")
		_fed_once = true
		if trust >= TRUST_FRIEND and not recruited:
			_recruit()
		return
	trust = minf(TRUST_FRIEND, trust + 3.0)
	Progression.add_xp("taming", 4.0)
	Audio.play_at("creature", global_position, -12.0, 1.2)
	Bus.toast.emit("O Farfalho deixa você se aproximar, mas ainda está arisco.", "creature")


func _recruit() -> void:
	recruited = true
	_set_state(State.FOLLOW)
	Bus.creature_recruited.emit(Registry.CREATURE["name"])
	Bus.toast.emit("O Farfalho confia em você. Agora ele caminha ao seu lado.", "event")
	Audio.play_at("creature_happy", global_position, -6.0, 1.0)
