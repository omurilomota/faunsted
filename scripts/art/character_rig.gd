class_name CharacterRig
extends Node3D
## Procedural animation for the humanoid rig. No imported animation clips:
## the limbs are pivots and the motion is driven by speed and activity, which
## keeps the blockout expressive without external assets.

var refs: Dictionary = {}
var look_target: Node3D

var _phase := 0.0
var _speed := 0.0
var _activity := "idle"
var _time := 0.0
var _activity_time := 0.0
var _tool_timer := 0.0
var _tool_activity := ""
var current_tool := ""


func setup(look: Dictionary) -> void:
	refs = ModelKit.character(look)
	var root: Node3D = refs["root"]
	# The model is built facing +Z; the game uses -Z as forward.
	root.rotation.y = PI
	add_child(root)


func set_motion(ratio: float) -> void:
	_speed = clampf(ratio, 0.0, 1.0)


func set_activity(activity: String) -> void:
	if _activity != activity:
		_activity = activity
		_activity_time = 0.0


func activity() -> String:
	return _activity


## Equips a held tool in the right hand. "" clears it. The tool pivot is
## created once on the right arm and its children are swapped.
func set_tool(tool_id: String) -> void:
	current_tool = tool_id
	if refs.is_empty():
		return
	var arm_r: Node3D = refs["arm_r"]
	var holder := arm_r.get_node_or_null("ToolHolder") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "ToolHolder"
		holder.position = Vector3(0, -0.62, 0.05)
		arm_r.add_child(holder)
	# The holder is created once, so every reused holder must get the same
	# grip rotation. The arm hangs along -Y; rotating the holder 90 degrees
	# around X makes the tool's +Y (haft) point forward (+Z) instead of
	# toward the elbow. Fixes the axe held sideways (BUG-013 follow-up).
	holder.rotation_degrees = Vector3(90, 0, 0)
	for child in holder.get_children():
		child.queue_free()
	var tool: Node3D
	match tool_id:
		"axe":
			tool = ModelKit.axe_tool()
		"pickaxe":
			tool = ModelKit.pickaxe_tool()
		_:
			return
	holder.add_child(tool)


## One-shot swing (chop/mine) layered over the walk/idle pose.
func play_tool_swing(kind: String) -> void:
	_tool_activity = kind
	_tool_timer = 0.55


func _process(delta: float) -> void:
	if refs.is_empty():
		return
	_time += delta
	_activity_time += delta
	if _tool_timer > 0.0:
		_tool_timer -= delta
	if _speed > 0.05:
		_phase += delta * (5.0 + 7.0 * _speed)
	else:
		_phase = lerpf(_phase, 0.0, minf(1.0, delta * 6.0))

	var body: Node3D = refs["body"]
	var head: Node3D = refs["head"]
	var arm_l: Node3D = refs["arm_l"]
	var arm_r: Node3D = refs["arm_r"]
	var leg_l: Node3D = refs["leg_l"]
	var leg_r: Node3D = refs["leg_r"]

	body.position.y = 0.0
	body.rotation.x = 0.0
	head.rotation = Vector3.ZERO
	for limb in [arm_l, arm_r, leg_l, leg_r]:
		limb.rotation = Vector3.ZERO

	var swing := sin(_phase) * 0.6 * _speed
	leg_l.rotation.x = swing
	leg_r.rotation.x = -swing
	arm_l.rotation.x = -swing * 0.75
	arm_r.rotation.x = swing * 0.75
	body.position.y = absf(sin(_phase * 2.0)) * 0.045 * _speed
	body.rotation.x = -0.07 * _speed
	arm_l.rotation.z = 0.07
	arm_r.rotation.z = -0.07

	# Idle breathing and a small sway keep the character alive when standing.
	if _speed < 0.1:
		body.position.y += sin(_time * 1.6) * 0.009
		arm_l.rotation.z += sin(_time * 1.3) * 0.02
		arm_r.rotation.z -= sin(_time * 1.3) * 0.02
		head.rotation.y = sin(_time * 0.5) * 0.08

	if _tool_timer > 0.0 and _tool_activity != "":
		var t := clampf(_tool_timer / 0.55, 0.0, 1.0)
		var swing_tool := sin((1.0 - t) * PI) * 1.1
		arm_r.rotation.x = -0.4 - swing_tool
		arm_r.rotation.z = -0.1
		body.rotation.x += 0.1 * swing_tool
	elif _tool_timer <= 0.0:
		_tool_activity = ""

	match _activity:
		"hammer":
			arm_r.rotation.x = -1.15 + sin(_activity_time * 9.0) * 0.55
			arm_r.rotation.z = -0.15
			arm_l.rotation.x = -0.5
			body.rotation.x = 0.14
			head.rotation.x = 0.3
		"hoe":
			var swing_hoe := sin(_activity_time * 2.6)
			arm_l.rotation.x = -1.0 + swing_hoe * 0.45
			arm_r.rotation.x = -1.0 + swing_hoe * 0.45
			body.rotation.x = 0.2 + swing_hoe * 0.08
			head.rotation.x = 0.25
		"sell":
			arm_l.rotation.x = -1.25
			arm_l.rotation.z = 0.55
			arm_r.rotation.x = -1.25
			arm_r.rotation.z = -0.55
			head.rotation.y = sin(_time * 0.7) * 0.15
		"sit":
			leg_l.rotation.x = -1.45
			leg_r.rotation.x = -1.45
			body.position.y = -0.42
			arm_l.rotation.x = -0.55
			arm_r.rotation.x = -0.55
			head.rotation.x = 0.1
		"sleep":
			leg_l.rotation.x = -1.5
			leg_r.rotation.x = -1.5
			body.position.y = -0.45
			body.rotation.x = 0.35
			head.rotation.x = 0.5
			arm_l.rotation.x = -0.3
			arm_r.rotation.x = -0.3
		"wave":
			arm_r.rotation.z = -2.3 + sin(_activity_time * 7.0) * 0.25
			arm_r.rotation.x = -0.2
		"carry":
			arm_l.rotation.x = -1.1
			arm_r.rotation.x = -1.1
			body.rotation.x = 0.08
		"jump":
			leg_l.rotation.x = -0.7
			leg_r.rotation.x = 0.35
			arm_l.rotation.z = 0.8
			arm_r.rotation.z = -0.8
			arm_l.rotation.x = -0.4
			arm_r.rotation.x = -0.4

	if look_target != null and is_instance_valid(look_target):
		var to := look_target.global_position - global_position
		to.y = 0.0
		if to.length() < 7.0 and to.length() > 0.2:
			var local := global_transform.basis.inverse() * to
			var yaw := clampf(atan2(local.x, local.z), -0.9, 0.9)
			head.rotation.y = lerpf(head.rotation.y, yaw, minf(1.0, delta * 4.0))
