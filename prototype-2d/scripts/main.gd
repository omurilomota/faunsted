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


func _save_shot(name_ref: String) -> void:
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://tests/%s.png" % name_ref)
	var err := image.save_png(path)
	print("[shot] %s -> %s (err=%d)" % [name_ref, path, err])
	print("[shot] hud: card=%s prompt=%s menu=%s | alvo=%s | criatura=%s" % [
		hud._creature_card.visible, hud._prompt_card.visible, hud._build_menu.visible,
		world.player.current_target, world.creature.state_label()])
