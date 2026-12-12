class_name Player3D
extends CharacterBody3D
## Third-person player: camera-relative movement, sprint, contextual
## interaction probe and procedural animation.

const WALK_SPEED := 3.4
const RUN_SPEED := 6.1
const ACCELERATION := 16.0
const DECELERATION := 20.0
const GRAVITY := 18.0
const JUMP_VELOCITY := 6.0

var rig: CharacterRig
var camera_rig: CameraRig
var controls_locked := false

var _probe: Area3D
var _current: Interactable
var _step_timer := 0.0
var _sprinting := false
var _safe_ground := Vector3.ZERO
var _has_safe_ground := false
var equipped_tool := ""
var _was_on_floor := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	safe_margin = 0.04
	# Prefer the authored Rig/Probe placed in player.tscn; create them only
	# when the scene was built by code (tests, older saved scenes).
	rig = get_node_or_null("Rig") as CharacterRig
	if rig == null:
		rig = CharacterRig.new()
		rig.name = "Rig"
		add_child(rig)
	rig.setup({
		"skin": Palette.SKIN,
		"hair": Palette.HAIR,
		"shirt": Palette.CLOTH_BLUE,
		"pants": Palette.WOOD_DARK,
		"accent": Palette.CLOTH_YELLOW,
		"backpack": true,
	})
	_probe = get_node_or_null("InteractionProbe") as Area3D
	if _probe == null:
		_probe = Area3D.new()
		_probe.name = "InteractionProbe"
		_probe.collision_layer = 0
		_probe.collision_mask = 16
		_probe.monitoring = true
		_probe.monitorable = false
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 2.3
		shape.shape = sphere
		shape.position = Vector3(0, 1.0, 0)
		_probe.add_child(shape)
		add_child(_probe)
	else:
		_probe.collision_mask = 16
		_probe.monitorable = false
		_probe.monitoring = true
	Bus.player_spawned.emit(self)


func _physics_process(delta: float) -> void:
	if controls_locked:
		velocity.x = move_toward(velocity.x, 0.0, DECELERATION * delta)
		velocity.z = move_toward(velocity.z, 0.0, DECELERATION * delta)
		velocity.y -= GRAVITY * delta
		move_and_slide()
		rig.set_motion(0.0)
		Needs.set_sprinting(false)
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera_rig.yaw_basis() if camera_rig != null else Basis()
	var direction := (basis * Vector3(input.x, 0.0, input.y))
	if direction.length() > 1.0:
		direction = direction.normalized()

	var wants_sprint := Input.is_action_pressed("sprint") and direction.length() > 0.1 and Needs.can_sprint()
	_sprinting = wants_sprint
	Needs.set_sprinting(_sprinting)
	var target_speed := (RUN_SPEED if _sprinting else WALK_SPEED) * Needs.speed_multiplier()
	var target_velocity := direction * target_speed
	var rate := ACCELERATION if direction.length() > 0.05 else DECELERATION
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		floor_snap_length = 0.0
	else:
		velocity.y = -0.5
		floor_snap_length = 0.6
		remember_safe_ground()
	if Input.is_action_just_pressed("jump"):
		try_jump()
	move_and_slide()
	_check_kill_plane()
	_was_on_floor = is_on_floor()

	var horizontal := Vector2(velocity.x, velocity.z)
	var speed_ratio := horizontal.length() / RUN_SPEED
	rig.set_motion(speed_ratio)
	if not is_on_floor():
		rig.set_activity("jump")
	elif _tool_timer_active():
		pass
	elif horizontal.length() > 0.4:
		rig.rotation.y = lerp_angle(rig.rotation.y, atan2(-velocity.x, -velocity.z), minf(1.0, delta * 12.0))
		rig.set_activity("walk" if not _sprinting else "walk")
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = clampf(0.62 / maxf(0.4, speed_ratio * 1.6), 0.22, 0.6)
			Audio.play("step" if randf() > 0.5 else "step2", -20.0, randf_range(0.92, 1.08))
	else:
		rig.set_activity("idle")
		_step_timer = 0.0

	_update_interaction()


func _update_interaction() -> void:
	var best: Interactable = null
	var best_score := 999.0
	var forward := -camera_rig.global_transform.basis.z if camera_rig != null else -global_transform.basis.z
	for area in _probe.get_overlapping_areas():
		var interactable := area as Interactable
		if interactable == null or not interactable.can_use(self):
			continue
		var to := interactable.global_position - global_position
		var distance := to.length()
		if distance > 3.2:
			continue
		var dot := forward.dot(to.normalized())
		if dot < -0.1:
			continue
		var score := distance - dot * 1.6
		if score < best_score:
			best_score = score
			best = interactable
	if best != _current:
		_current = best
		if _current != null:
			Bus.interaction_changed.emit(_current.focus_text(), true)
		else:
			Bus.interaction_changed.emit("", false)


func _unhandled_input(event: InputEvent) -> void:
	if controls_locked:
		return
	if event.is_action_pressed("toggle_tool"):
		cycle_tool()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_view") and camera_rig != null:
		camera_rig.toggle_view()
		rig.visible = not camera_rig.first_person
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and _current != null:
		if _current.can_use(self):
			_current.use(self)
			get_viewport().set_input_as_handled()


## B2 jump: SPACE. Extracted so the smoke test can call it deterministically.
func try_jump() -> bool:
	if controls_locked or not is_on_floor():
		return false
	velocity.y = JUMP_VELOCITY
	floor_snap_length = 0.0
	return true


func _tool_timer_active() -> bool:
	return rig != null and rig._tool_timer > 0.0


func swing_tool(kind: String) -> void:
	if rig != null:
		rig.play_tool_swing(kind)


## B4: cycle none -> axe -> pickaxe -> none, only among owned tools.
func cycle_tool() -> String:
	var owned: Array[String] = []
	if Inventory.has("axe"):
		owned.append("axe")
	if Inventory.has("pickaxe"):
		owned.append("pickaxe")
	if owned.is_empty():
		set_tool("")
		Bus.toast.emit("Você não tem machado nem picareta.", "warn")
		return ""
	var idx := owned.find(equipped_tool)
	var next := owned[(idx + 1) % owned.size()] if idx >= 0 else owned[0]
	set_tool(next)
	return next


func set_tool(tool_id: String) -> void:
	equipped_tool = tool_id
	if rig != null:
		rig.set_tool(tool_id)
	Bus.tool_changed.emit(tool_id)
	if tool_id != "":
		Bus.toast.emit("Ferramenta equipada: %s (R troca)" % Registry.item_name(tool_id), "info")


func lock_controls(value: bool) -> void:
	controls_locked = value
	if camera_rig != null:
		camera_rig.input_enabled = not value
	if value:
		Bus.interaction_changed.emit("", false)
		_current = null


func face(direction: Vector3) -> void:
	if direction.length() > 0.01:
		rig.rotation.y = atan2(-direction.x, -direction.z)


## Kill plane (A1): below the terrain every body falls forever. Remember
## the last grounded spot inside the perimeter and respawn there.
func remember_safe_ground() -> void:
	if absi(global_position.x) <= Terrain.PERIMETER and absi(global_position.z) <= Terrain.PERIMETER:
		_safe_ground = global_position
		_has_safe_ground = true


func _check_kill_plane() -> void:
	if global_position.y < Terrain.KILL_Y:
		teleport(_safe_ground + Vector3(0, 0.5, 0) if _has_safe_ground else Vector3(0, 1.0, 0))


func teleport(position: Vector3) -> void:
	global_position = position
	velocity = Vector3.ZERO
	if camera_rig != null:
		camera_rig.global_position = position + Vector3(0, camera_rig.follow_height, 0)
