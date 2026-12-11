extends Node2D
## Wires the world, HUD and build mode. Also hosts the optional command-line
## hooks used for automated verification (--smoke) and screenshots (--shot).

@onready var world: World = $World
@onready var hud: Hud = $Hud
@onready var placement: PlacementController = $Placement


func _ready() -> void:
	placement.setup(world.player, world.actors, World.BOUNDS)
	hud.bind(world.player, world)
	hud.building_chosen.connect(placement.begin)
	Bus.building_placed.connect(_on_building_placed)

	await get_tree().process_frame
	Bus.say("Bem-vindo a Faunsted. Siga os objetivos no canto inferior esquerdo — H abre a ajuda.", "info")
	_handle_cmdline()


func _on_building_placed(_building: Node) -> void:
	if hud:
		hud.close_build_menu()


func _handle_cmdline() -> void:
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	if "--smoke" in args:
		var smoke: Node = load("res://tests/smoke.gd").new()
		add_child(smoke)
		smoke.run(self)
	elif "--shot" in args:
		_capture_shots()
	elif "--motion" in args:
		_capture_motion()


func _capture_shots() -> void:
	await get_tree().create_timer(1.0).timeout
	_save_shot("shot_01_acampamento")

	world.player.teleport(World.GROVE + Vector2(-90, 150))
	world.creature.global_position = World.GROVE + Vector2(-40, 90)
	await get_tree().create_timer(0.7).timeout
	_save_shot("shot_02_bosque")

	# Colony scene: recruited creature actually working at a real workbench.
	Inventory.add("madeira", 14)
	Inventory.add("pedra", 8)
	Inventory.add("fruta", 6)
	# Report these as gathered so the HUD/objectives show a realistic state.
	Bus.resource_gathered.emit("madeira", 14)
	Bus.resource_gathered.emit("pedra", 8)
	Bus.resource_gathered.emit("fruta", 6)
	world.player.teleport(Vector2(760, 980))
	world.creature.global_position = Vector2(700, 1040)
	for i in range(3):
		world.creature.interact(world.player)
	await get_tree().create_timer(0.6).timeout
	placement.begin("bancada")
	await get_tree().create_timer(0.2).timeout
	placement.try_place_at(Vector2(880, 980))
	await get_tree().create_timer(0.5).timeout
	var bench := get_tree().get_first_node_in_group("buildings")
	if bench:
		bench.assign_worker(world.creature)
	world.creature.global_position = Vector2(824, 990)
	world.player.teleport(Vector2(892, 1012))
	await get_tree().create_timer(3.4).timeout
	_save_shot("shot_03_colonia")

	var event := InputEventAction.new()
	event.action = "build_menu"
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().create_timer(0.4).timeout
	_save_shot("shot_04_construir")
	await get_tree().create_timer(1.0).timeout
	print("[perf] fps=%d nós=%d desenhos=%d" % [
		Engine.get_frames_per_second(),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
	get_tree().quit()


## Motion harness: drives the real input map and captures viewport frames
## every 0.12s into user://motion/<scenario>/ (outside the repo, deleted
## after inspection). Scenarios: walks in the 4 directions (the recruited
## creature follows in FOLLOW), idle, happy (forced interact) and tired
## (forced low vigor). Run with a window, never --headless:
##   godot --path . -- --motion
func _capture_motion() -> void:
	var root: String = ProjectSettings.globalize_path("user://motion")
	DirAccess.make_dir_recursive_absolute(root)
	print("[motion] frames -> %s" % root)
	var creature: Node = world.creature
	paint_motion_setup(creature)

	# Walk the four directions in a square loop around the camp; the
	# creature follows and exercises walk_down/walk_side/walk_up + flips.
	var loop := [
		["walk_down", "move_down"], ["walk_right", "move_right"],
		["walk_up", "move_up"], ["walk_left", "move_left"],
	]
	for step_any in loop:
		var step: Array = step_any
		Input.action_press(str(step[1]))
		await _capture_for(root, str(step[0]), 1.8)
		Input.action_release(str(step[1]))
		await get_tree().create_timer(0.15).timeout

	# Idle: stand still and let the follower settle next to the player.
	await _capture_for(root, "idle", 1.2)

	# Happy: recruited interact() sets the non-looping happy timer (0.75s).
	creature.interact(world.player)
	await _capture_for(root, "happy", 0.9)

	# Tired: low vigor sends the creature to REST/TO_REST, which the sheet
	# animator maps to the tired clip.
	creature.vigor = 0.05
	await _capture_for(root, "tired", 1.5)
	creature.vigor = 1.0

	print("[motion] done")
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")
	get_tree().quit()


## Recruit the creature so it follows the player, then park both at camp.
func paint_motion_setup(creature: Node) -> void:
	world.player.teleport(World.CAMP)
	creature.global_position = World.CAMP + Vector2(80, 40)
	Inventory.add("fruta", 3)
	for i in range(creature.trust_required):
		creature.interact(world.player)


func _capture_for(root: String, scenario: String, seconds: float) -> void:
	var dir := "%s/%s" % [root, scenario]
	DirAccess.make_dir_recursive_absolute(dir)
	var frames := int(seconds / 0.12)
	var sprite: AnimatedSprite2D = world.creature.get_node_or_null("Body") as AnimatedSprite2D
	for i in range(frames):
		await get_tree().create_timer(0.12).timeout
		var image := get_viewport().get_texture().get_image()
		var path := "%s/f%02d.png" % [dir, i]
		var err := image.save_png(path)
		if err != OK:
			print("[motion] ERRO save %s (err=%d)" % [path, err])
	var anim: String = sprite.animation if sprite else "<sem sprite>"
	print("[motion] %s: %d frames, animação final=%s" % [scenario, frames, anim])


func _save_shot(name_ref: String) -> void:
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://tests/%s.png" % name_ref)
	var err := image.save_png(path)
	print("[shot] %s -> %s (err=%d)" % [name_ref, path, err])
	print("[shot] hud: card=%s prompt=%s menu=%s | alvo=%s | criatura=%s" % [
		hud._creature_card.visible, hud._prompt_card.visible, hud._build_menu.visible,
		world.player.current_target, world.creature.state_label()])
