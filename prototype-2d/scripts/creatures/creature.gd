class_name Creature
extends CharacterBody2D
## Farfalho behaviour. A compact state machine with explicit fallbacks: if a
## creature cannot reach a point it gives up loudly instead of grinding
## against a rock forever.

signal state_changed(label: String)
signal trust_changed(trust: int, required: int)
signal became_companion(creature: Creature)
signal assignment_changed(building: Node)

enum State { IDLE, WANDER, FOLLOW, TO_WORK, WORK, TO_REST, REST, RETURNING }

const STATE_LABELS := {
	State.IDLE: "Observando",
	State.WANDER: "Passeando",
	State.FOLLOW: "Seguindo você",
	State.TO_WORK: "Indo trabalhar",
	State.WORK: "Trabalhando",
	State.TO_REST: "Indo descansar",
	State.REST: "Descansando",
	State.RETURNING: "Voltando para você",
}

## The creature itself is a CharacterBody2D, so interaction goes through a
## small Area2D proxy that forwards prompts and interactions to the host.
class InteractionProxy:
	extends Interactable

	var host: Node

	func get_prompt() -> String:
		return host.get_prompt()

	func interact(actor: Node) -> void:
		host.interact(actor)


const REST_THRESHOLD := 0.22
const RESTED := 0.96
const ARRIVE_DISTANCE := 14.0
const WORK_ARRIVE_DISTANCE := 22.0

@export var species: CreatureSpecies
@export var personality: CreatureTrait

var creature_name := ""
var trust := 0
var trust_required := 3
var recruited := false
var vigor := 1.0
var state: State = State.IDLE
var assignment: Node = null
var home := Vector2.ZERO
var wander_radius := 110.0

var _body: Sprite2D
var _eyes: Sprite2D
var _shadow: Sprite2D
var _light: PointLight2D
var _agent: NavigationAgent2D
var _sprite: AnimatedSprite2D
var _use_sheets := false
var _sheet_dir := "down"
var _sheet_flip := false
var _happy_timer := 0.0

var _player: Node2D
var _state_time := 0.0
var _anim_time := 0.0
var _facing := 1.0
var _blink := 0.0
var _blink_timer := 3.0
var _emote_cooldown := 0.0
var _chatter_timer := 8.0
var _wander_target := Vector2.ZERO
var _rest_point := Vector2.ZERO
var _at_rest_spot := false

var _detour_time := 0.0
var _detour_point := Vector2.ZERO
var _stuck_ticks := 0
var _stuck_timer := 0.0
var _last_sample := Vector2.ZERO
var _give_ups := 0
var _retry_cooldown := 0.0


func _ready() -> void:
	add_to_group("creature")
	collision_layer = 4
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	if species == null:
		species = Registry.creature_species("farfalho")
	trust_required = species.trust_required
	if personality == null:
		personality = _roll_trait()
	if creature_name == "":
		creature_name = species.individual_names[0] if species.individual_names.size() > 0 else "Farfalho"

	home = global_position if home == Vector2.ZERO else home
	wander_radius = species.wander_radius
	_player = get_tree().get_first_node_in_group("player")

	_build_visuals()
	_last_sample = global_position
	_set_state(State.IDLE)


## Builds the Blender-rendered sheet sprite (docs/ART_DIRECTION.md) when the
## species carries all four sheets. Leaves the legacy SVG visuals untouched
## (only hidden) so a species without sheets behaves exactly as before.
func _setup_sheet_sprite() -> void:
	if species == null:
		return
	if species.idle_sheet == null or species.walk_sheet == null \
			or species.happy_sheet == null or species.tired_sheet == null:
		return
	var frames := _build_sprite_frames()
	if frames == null:
		return
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Body"
	_sprite.sprite_frames = frames
	_sprite.scale = Vector2.ONE * species.sheet_sprite_scale
	_sprite.position = Vector2(0, -15.9)
	add_child(_sprite)
	_use_sheets = true
	_body.visible = false
	_eyes.visible = false
	_sprite.play("idle_down")


func _build_sprite_frames() -> SpriteFrames:
	var cell := int(species.sheet_cell_size)
	if cell <= 0:
		return null
	var sheets := {
		"idle": species.idle_sheet,
		"walk": species.walk_sheet,
		"happy": species.happy_sheet,
		"tired": species.tired_sheet,
	}
	var fps := {"idle": 3.0, "walk": 8.0, "happy": 8.0, "tired": 2.0}
	var rows := ["down", "up", "side"]
	var frames := SpriteFrames.new()
	for clip in sheets.keys():
		var sheet: Texture2D = sheets[clip]
		var cols := int(sheet.get_width() / cell)
		for row in range(rows.size()):
			var anim := "%s_%s" % [clip, rows[row]]
			if not frames.has_animation(anim):
				frames.add_animation(anim)
			frames.set_animation_loop(anim, clip != "happy")
			frames.set_animation_speed(anim, float(fps[clip]))
			for col in range(cols):
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2i(col * cell, row * cell, cell, cell)
				frames.add_frame(anim, atlas)
	return frames


func _roll_trait() -> CreatureTrait:
	if species.trait_ids.size() == 0:
		return null
	var id := species.trait_ids[randi() % species.trait_ids.size()]
	return Registry.creature_trait(id)


func _build_visuals() -> void:
	_shadow = Juice.make_shadow(22.0, 9.0)
	_shadow.position = Vector2(0, -1)
	add_child(_shadow)

	_body = Sprite2D.new()
	_body.texture = species.body_texture
	_body.scale = Vector2.ONE * species.sprite_scale
	_body.position = Vector2(0, -9)
	add_child(_body)

	_eyes = Sprite2D.new()
	_eyes.texture = species.eyes_open_texture
	_eyes.scale = Vector2.ONE * species.sprite_scale
	_eyes.position = Vector2(0, -9)
	add_child(_eyes)

	_light = Juice.make_light(species.glow_color, 0.45, 46.0)
	_light.position = Vector2(0, -9)
	add_child(_light)
	_setup_sheet_sprite()

	var proxy := InteractionProxy.new()
	proxy.host = self
	proxy.name = "Interact"
	proxy.position = Vector2(0, -8)
	var proxy_shape := CollisionShape2D.new()
	var proxy_circle := CircleShape2D.new()
	proxy_circle.radius = 30.0
	proxy_shape.shape = proxy_circle
	proxy.add_child(proxy_shape)
	add_child(proxy)

	_agent = NavigationAgent2D.new()
	_agent.path_desired_distance = 6.0
	_agent.target_desired_distance = 10.0
	_agent.avoidance_enabled = false
	add_child(_agent)


# ---------------------------------------------------------------------------
# Interaction (wild recruitment and companion petting)
# ---------------------------------------------------------------------------

func get_prompt() -> String:
	if species == null:
		return ""
	if recruited:
		return "Fazer carinho em %s" % creature_name
	var item_name := Registry.item_name(species.recruit_item_id)
	if Inventory.count(species.recruit_item_id) > 0:
		return "Oferecer %s para %s  (%d/%d)" % [item_name.to_lower(), creature_name, trust, trust_required]
	return "Faltam %s — %s está desconfiado" % [item_name.to_lower(), creature_name]


func interact(actor: Node) -> void:
	if recruited:
		_happy_timer = 0.75
		_emote("heart")
		Bus.say(_random_chatter(), "info")
		Juice.burst(get_parent(), position + Vector2(0, -20), species.glow_color, 6, 120.0)
		if actor is Node2D:
			_face_point(actor.global_position)
		return

	var item_id := species.recruit_item_id
	if Inventory.count(item_id) <= 0:
		_emote("question")
		Bus.say("%s fareja seus bolsos. Traga uma %s." % [creature_name, Registry.item_name(item_id).to_lower()], "warn")
		return

	Inventory.remove(item_id, 1)
	_happy_timer = 0.75
	trust += 1
	_emote("heart")
	Bus.say(species.recruit_line, "info")
	Juice.float_text(get_parent(), position + Vector2(0, -34),
		"vínculo %d/%d" % [trust, trust_required], UiTheme.GOOD, 12)
	Juice.burst(get_parent(), position + Vector2(0, -18), UiTheme.GOOD, 8, 140.0)
	trust_changed.emit(trust, trust_required)
	Bus.creature_trust_changed.emit(self, trust, trust_required)

	if trust >= trust_required:
		_recruit()


func _recruit() -> void:
	recruited = true
	add_to_group("companion")
	_emote("heart", 2.2)
	Juice.burst(get_parent(), position + Vector2(0, -20), species.glow_color, 16, 180.0)
	Bus.say("%s juntou-se a você. Aproxime-se de uma bancada e atribua uma tarefa." % creature_name, "good")
	became_companion.emit(self)
	Bus.creature_recruited.emit(self)
	_set_state(State.FOLLOW)


func _random_chatter() -> String:
	if personality and personality.chatter.size() > 0:
		return "%s: %s" % [creature_name, personality.chatter[randi() % personality.chatter.size()]]
	return "%s balança as orelhas." % creature_name


# ---------------------------------------------------------------------------
# Work API used by buildings
# ---------------------------------------------------------------------------

func assign_to(building: Node) -> void:
	if assignment == building:
		return
	if assignment != null and assignment.has_method("release_worker"):
		assignment.release_worker(self)
	assignment = building
	if recruited:
		_set_state(State.TO_WORK)
	assignment_changed.emit(building)


func clear_assignment(go_home := true) -> void:
	var had := assignment != null
	assignment = null
	if had:
		assignment_changed.emit(null)
	if go_home and recruited:
		_set_state(State.RETURNING)


func work_factor() -> float:
	if species == null:
		return 1.0
	var trait_mult := personality.work_speed_mult if personality else 1.0
	var vigor_mult := lerpf(0.72, 1.0, clampf(vigor, 0.0, 1.0))
	return maxf(0.25, species.base_work_speed * trait_mult * vigor_mult)


func is_working_at(building: Node) -> bool:
	if building == null or state != State.WORK or assignment != building:
		return false
	if not building.has_method("work_position"):
		return false
	return global_position.distance_to(building.work_position()) < 70.0


func state_label() -> String:
	return STATE_LABELS.get(state, "—")


# ---------------------------------------------------------------------------
# State machine
# ---------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	_state_time += delta
	_emote_cooldown = maxf(0.0, _emote_cooldown - delta)
	_retry_cooldown = maxf(0.0, _retry_cooldown - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")

	match state:
		State.IDLE:
			_tick_idle(delta)
		State.WANDER:
			_tick_wander(delta)
		State.FOLLOW:
			_tick_follow(delta)
		State.TO_WORK:
			_tick_to_work(delta)
		State.WORK:
			_tick_work(delta)
		State.TO_REST:
			_tick_to_rest(delta)
		State.REST:
			_tick_rest(delta)
		State.RETURNING:
			_tick_returning(delta)

	_police_stuck(delta)
	_animate(delta)


func _set_state(next: State) -> void:
	if state == next and _state_time > 0.0:
		return
	state = next
	_state_time = 0.0
	_stuck_ticks = 0
	_give_ups = 0
	velocity = Vector2.ZERO
	_detour_time = 0.0
	var label: String = STATE_LABELS.get(next, "—")
	state_changed.emit(label)
	Bus.creature_state_changed.emit(self, label)


func _player_distance() -> float:
	if _player == null:
		return INF
	return global_position.distance_to(_player.global_position)


func _tick_idle(delta: float) -> void:
	velocity = Vector2.ZERO
	if recruited:
		if assignment != null and vigor > REST_THRESHOLD:
			if _retry_cooldown <= 0.0:
				_set_state(State.TO_WORK)
				return
		if vigor < REST_THRESHOLD:
			_set_state(State.TO_REST)
			return
		if _player_distance() > 210.0:
			_set_state(State.RETURNING)
			return
		if _state_time > 2.0:
			_set_state(State.FOLLOW)
		return

	# Wild: shy but curious. Watches the player, occasionally peeks closer.
	if _player and _player_distance() < 90.0:
		_face_point(_player.global_position)
		if _emote_cooldown <= 0.0:
			_emote("question")
			_emote_cooldown = 7.0
	if _state_time > 2.6:
		_set_state(State.WANDER)


func _tick_wander(delta: float) -> void:
	if _state_time < 0.01:
		_wander_target = _random_near(home, wander_radius)
	if _move_towards(_wander_target, species.move_speed, delta):
		_set_state(State.IDLE)
	elif _state_time > 6.0:
		_set_state(State.IDLE)


func _tick_follow(delta: float) -> void:
	if _player == null:
		velocity = Vector2.ZERO
		return
	if assignment != null and vigor > REST_THRESHOLD and _retry_cooldown <= 0.0:
		_set_state(State.TO_WORK)
		return
	if vigor < REST_THRESHOLD:
		_set_state(State.TO_REST)
		return

	var to_player := _player.global_position - global_position
	var distance := to_player.length()
	if distance > 900.0:
		global_position = _player.global_position - _player.facing * 52.0
		Juice.burst(get_parent(), position, species.glow_color, 8, 160.0)
		return
	if distance > 56.0:
		_move_towards(_player.global_position - to_player.normalized() * 34.0, species.move_speed * 1.12, delta)
	else:
		velocity = Vector2.ZERO
		if _player.facing != Vector2.ZERO:
			_face_point(_player.global_position)

	_chatter_timer -= delta
	if _chatter_timer <= 0.0:
		_chatter_timer = randf_range(16.0, 26.0)
		_emote(["note", "heart", "zzz"][randi() % 3])


func _tick_to_work(delta: float) -> void:
	if assignment == null:
		_set_state(State.RETURNING)
		return
	var slot: Vector2 = assignment.work_position()
	if _move_towards(slot, species.move_speed * 1.05, delta):
		_set_state(State.WORK)
		_emote("hammer")
	elif _state_time > 9.0 or _give_ups >= 3:
		_give_up_work()


func _tick_work(delta: float) -> void:
	velocity = Vector2.ZERO
	if assignment == null:
		_set_state(State.RETURNING)
		return
	if global_position.distance_to(assignment.work_position()) > 56.0:
		_set_state(State.TO_WORK)
		return
	if vigor <= 0.08:
		vigor = 0.08
		_set_state(State.TO_REST)
		return

	var drain: float = species.vigor_drain * (personality.vigor_drain_mult if personality else 1.0)
	vigor = clampf(vigor - drain * delta, 0.0, 1.0)
	if vigor < REST_THRESHOLD:
		_set_state(State.TO_REST)
		return
	_face_point(assignment.work_position() + Vector2(0, -10))
	# Occasional work chatter keeps the station feeling alive.
	if _emote_cooldown <= 0.0 and randf() < 0.008:
		_emote("hammer")
		_emote_cooldown = 9.0


func _tick_to_rest(delta: float) -> void:
	if _state_time < 0.01:
		_rest_point = _find_rest_point()
		_at_rest_spot = _rest_point != global_position
	if vigor >= RESTED:
		_resume_after_rest()
		return
	if not _at_rest_spot:
		# No nest built yet: sit down wherever we are instead of trekking home.
		_set_state(State.REST)
		return
	if _move_towards(_rest_point, species.move_speed * 0.95, delta):
		_set_state(State.REST)
	elif _state_time > 10.0 or _give_ups >= 3:
		# Cannot reach the nest: rest right here instead of fighting geometry.
		_rest_point = global_position
		_at_rest_spot = false
		_set_state(State.REST)


func _tick_rest(delta: float) -> void:
	velocity = Vector2.ZERO
	var rate := 0.30 if _at_rest_spot else 0.14
	vigor = clampf(vigor + rate * delta, 0.0, 1.0)
	if _emote_cooldown <= 0.0:
		_emote("zzz")
		_emote_cooldown = 4.5
	if vigor >= RESTED:
		_resume_after_rest()


func _tick_returning(delta: float) -> void:
	if _player == null:
		_set_state(State.IDLE)
		return
	var distance := _player_distance()
	if distance > 900.0:
		global_position = _player.global_position - _player.facing * 52.0
		_set_state(State.FOLLOW)
		return
	if distance < 60.0:
		_set_state(State.FOLLOW)
		return
	_move_towards(_player.global_position, species.move_speed * 1.18, delta)
	if _state_time > 14.0:
		_set_state(State.FOLLOW)


func _resume_after_rest() -> void:
	if assignment != null:
		_set_state(State.TO_WORK)
	else:
		_set_state(State.RETURNING)


func _give_up_work() -> void:
	var target := assignment
	assignment = null
	if target != null and target.has_method("release_worker"):
		target.release_worker(self)
	_retry_cooldown = 6.0
	_emote("question")
	Bus.say("%s não conseguiu chegar à bancada e voltou." % creature_name, "warn")
	_set_state(State.RETURNING)


func _find_rest_point() -> Vector2:
	var best := global_position
	var best_distance := INF
	for spot in get_tree().get_nodes_in_group("rest_spot"):
		var d := global_position.distance_to(spot.global_position)
		if d < best_distance:
			best_distance = d
			best = spot.global_position + spot.get_rest_offset()
	return best


# ---------------------------------------------------------------------------
# Movement helpers with stuck detection
# ---------------------------------------------------------------------------

func _move_towards(target: Vector2, speed: float, delta: float) -> bool:
	var goal := target
	if _detour_time > 0.0:
		_detour_time -= delta
		goal = _detour_point

	if global_position.distance_to(target) <= ARRIVE_DISTANCE:
		velocity = Vector2.ZERO
		return true

	var direction := (goal - global_position)
	if direction.length_squared() < 0.01:
		velocity = Vector2.ZERO
		return true
	direction = direction.normalized()

	if _agent != null:
		_agent.target_position = goal
		var next := _agent.get_next_path_position()
		if next.distance_to(global_position) > 1.0:
			direction = (next - global_position).normalized()

	velocity = direction * speed
	move_and_slide()
	return false


func _police_stuck(delta: float) -> void:
	_stuck_timer += delta
	if _stuck_timer < 0.5:
		return
	_stuck_timer = 0.0
	var moved := global_position.distance_to(_last_sample)
	_last_sample = global_position

	var trying := velocity.length() > 4.0
	if not trying:
		_stuck_ticks = 0
		return
	if moved > 3.0:
		_stuck_ticks = 0
		return

	_stuck_ticks += 1
	if _stuck_ticks >= 2:
		_stuck_ticks = 0
		_give_ups += 1
		_start_detour()


func _start_detour() -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	var dir := velocity.normalized() if velocity.length() > 1.0 else Vector2.DOWN
	var perpendicular := Vector2(-dir.y, dir.x) * side
	_detour_point = global_position + perpendicular * randf_range(34.0, 56.0)
	_detour_time = 0.55


func _random_near(center: Vector2, radius: float) -> Vector2:
	var angle := randf() * TAU
	var distance := radius * sqrt(randf())
	return center + Vector2(cos(angle), sin(angle)) * distance


# ---------------------------------------------------------------------------
# Presentation
# ---------------------------------------------------------------------------

func _face_point(point: Vector2) -> void:
	var dx := point.x - global_position.x
	if absf(dx) > 2.0:
		_facing = signf(dx)


func _animate(delta: float) -> void:
	_anim_time += delta
	if _use_sheets:
		_animate_sheets(delta)
		return
	if absf(velocity.x) > 6.0:
		_facing = signf(velocity.x)

	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink = 0.13
		_blink_timer = randf_range(2.4, 5.0)
	_blink = maxf(0.0, _blink - delta)

	var resting := state == State.REST
	_eyes.texture = species.eyes_closed_texture if (resting or _blink > 0.0) else species.eyes_open_texture

	var base_y := -9.0
	var moving := velocity.length() > 6.0
	if moving:
		var phase := _anim_time * 10.0
		_body.position.y = base_y - absf(sin(phase)) * 3.0
		_body.rotation = sin(phase) * 0.07
		_body.scale = Vector2(species.sprite_scale * (1.0 + 0.05 * cos(phase)),
			species.sprite_scale * (1.0 - 0.05 * cos(phase)))
		_shadow.scale = Vector2(22.0 / 64.0 * (1.0 - absf(sin(phase)) * 0.12), 9.0 / 64.0)
	elif state == State.WORK:
		var phase := _anim_time * 8.5
		_body.position.y = base_y - absf(sin(phase)) * 2.2
		_body.rotation = sin(phase * 0.5) * 0.09
		_body.scale = Vector2.ONE * species.sprite_scale
		_shadow.scale = Vector2(22.0 / 64.0, 9.0 / 64.0)
	elif resting:
		_body.position.y = base_y + sin(_anim_time * 1.5) * 0.8
		_body.rotation = -0.08 * _facing
		_body.scale = Vector2(species.sprite_scale * 1.04, species.sprite_scale * 0.94)
		_shadow.scale = Vector2(24.0 / 64.0, 10.0 / 64.0)
	else:
		_body.position.y = base_y + sin(_anim_time * 2.1) * 0.6
		_body.rotation = 0.0
		_body.scale = Vector2.ONE * species.sprite_scale

	_eyes.position = _body.position
	_eyes.rotation = _body.rotation
	_eyes.scale = _body.scale
	_body.flip_h = _facing < 0.0
	_eyes.flip_h = _body.flip_h
	if _light:
		_light.position.y = _body.position.y
		_light.energy = 0.32 + 0.1 * sin(_anim_time * 2.3)


## Sheet-driven presentation: clip follows state/velocity/vigor, direction
## follows the dominant movement axis. The Blender profile render faces
## screen-left, so moving right flips it horizontally (the 4th direction).
func _animate_sheets(delta: float) -> void:
	if _sprite == null:
		return
	if absf(velocity.x) > 6.0:
		_facing = signf(velocity.x)
	if velocity.length() > 6.0:
		if absf(velocity.y) >= absf(velocity.x):
			_sheet_dir = "down" if velocity.y >= 0.0 else "up"
			_sheet_flip = false
		else:
			_sheet_dir = "side"
			_sheet_flip = velocity.x > 0.0
	var clip := "idle"
	if _happy_timer > 0.0:
		_happy_timer = maxf(0.0, _happy_timer - delta)
		clip = "happy"
	elif state == State.REST or state == State.TO_REST or vigor < REST_THRESHOLD:
		clip = "tired"
	elif velocity.length() > 6.0:
		clip = "walk"
	var anim := "%s_%s" % [clip, _sheet_dir]
	if _sprite.animation != anim or not _sprite.is_playing():
		_sprite.animation = anim
		_sprite.play()
	_sprite.flip_h = _sheet_flip and _sheet_dir == "side"
	if _light:
		_light.position.y = -19.0
		_light.energy = 0.32 + 0.1 * sin(_anim_time * 2.3)


func _emote(icon_id: String, duration: float = 1.6) -> void:
	var bubble := Juice.emote_bubble(icon_id)
	bubble.position = Vector2(-13, -34)
	bubble.z_index = 30
	add_child(bubble)
	bubble.pivot_offset = Vector2(13, 13)
	bubble.scale = Vector2(0.4, 0.4)
	bubble.modulate.a = 0.0
	var tween := bubble.create_tween()
	tween.set_parallel(true)
	tween.tween_property(bubble, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(bubble, "modulate:a", 1.0, 0.12)
	tween.tween_property(bubble, "position:y", -42.0, duration).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_property(bubble, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(bubble.queue_free)
