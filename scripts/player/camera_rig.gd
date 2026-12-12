class_name CameraRig
extends Node3D
## Third-person orbit camera: yaw on the mouse, pitch clamped, spring arm for
## collision, smoothed follow. The arm keeps the camera out of walls and the
## roof is hidden by the village while the player is indoors (A3).

@export var sensitivity := 0.0026
@export var min_pitch := -62.0
@export var max_pitch := 16.0
@export var min_distance := 1.5
@export var max_distance := 7.5
@export var follow_height := 1.45

var target: Node3D
var input_enabled := true
var first_person := false
var third_distance := 3.8
var eye_height := 1.62

var _pitch_node: Node3D
var _spring: SpringArm3D
var _camera: Camera3D
var _yaw := 0.0
var _yaw_target := 0.0
var _pitch := -14.0
var _pitch_target := -14.0
var _distance := 4.2
var _distance_target := 4.2


func _ready() -> void:
	# Prefer the authored Pitch/Spring/Camera chain from camera_rig.tscn.
	_pitch_node = get_node_or_null("Pitch") as Node3D
	if _pitch_node == null:
		_pitch_node = Node3D.new()
		_pitch_node.name = "Pitch"
		add_child(_pitch_node)
	_spring = _pitch_node.get_node_or_null("Spring") as SpringArm3D
	if _spring == null:
		_spring = SpringArm3D.new()
		_spring.name = "Spring"
		_spring.		spring_length = _distance
		_spring.margin = 0.1
		_spring.collision_mask = 1
		var shape := SphereShape3D.new()
		shape.radius = 0.22
		_spring.shape = shape
		_pitch_node.add_child(_spring)
	_camera = _spring.get_node_or_null("Camera") as Camera3D
	if _camera == null:
		_camera = Camera3D.new()
		_camera.name = "Camera"
		_camera.fov = 62.0
		_camera.near = 0.08
		_camera.far = 220.0
		_camera.current = true
		_spring.add_child(_camera)
	else:
		_camera.current = true
	_spring.spring_length = _distance
	_pitch_node.rotation_degrees.x = _pitch


func set_target(node: Node3D) -> void:
	target = node
	if target is CollisionObject3D:
		_spring.add_excluded_object((target as CollisionObject3D).get_rid())
	global_position = target.global_position + Vector3(0, follow_height, 0)


## First person is the same camera moved to the eyes and pushed to zero
## length; the spring arm stays in place so switching back is instant.
func toggle_view() -> void:
	first_person = not first_person
	if first_person:
		_distance_target = 0.0
		_pitch_target = clampf(_pitch_target, -75.0, 60.0)
	else:
		_distance_target = third_distance
	Bus.toast.emit("Visão em %s pessoa." % ("primeira" if first_person else "terceira"), "info")


func yaw_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)


func camera() -> Camera3D:
	return _camera


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		_yaw_target -= motion.relative.x * sensitivity
		_pitch_target = clampf(_pitch_target - motion.relative.y * sensitivity * 60.0,
			min_pitch, max_pitch)
	elif event is InputEventMouseButton and event.pressed:
		var button := event as InputEventMouseButton
		if first_person:
			return
		if button.button_index == MOUSE_BUTTON_WHEEL_UP:
			_distance_target = clampf(_distance_target - 0.45, min_distance, max_distance)
		elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_distance_target = clampf(_distance_target + 0.45, min_distance, max_distance)


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var height := eye_height if first_person else follow_height
	var desired := target.global_position + Vector3(0, height, 0)
	global_position = global_position.lerp(desired, minf(1.0, delta * 12.0) if not first_person else 1.0)
	_yaw = lerp_angle(_yaw, _yaw_target, minf(1.0, delta * 14.0))
	_pitch = lerpf(_pitch, _pitch_target, minf(1.0, delta * 14.0))
	rotation.y = _yaw
	_pitch_node.rotation_degrees.x = _pitch
	_distance = lerpf(_distance, _distance_target, minf(1.0, delta * (14.0 if first_person else 8.0)))
	_spring.spring_length = maxf(0.0, _distance)
	_spring.margin = 0.0 if first_person else 0.1


## Points the camera behind the player after a teleport or a long dialogue.
func snap_behind(direction: Vector3) -> void:
	if direction.length() < 0.01:
		return
	_yaw_target = atan2(-direction.x, -direction.z)
	_yaw = _yaw_target
