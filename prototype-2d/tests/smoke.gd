extends Node
## Headless integration test of the full loop:
## move → gather → recruit → follow → build → assign → produce → rest.
## Invoked with: godot --headless --path . -- --smoke

var main: Node
var _checks := 0
var _fails := 0
var _lines: Array[String] = []


func run(main_node: Node) -> void:
	main = main_node
	var watchdog := Timer.new()
	watchdog.wait_time = 150.0
	watchdog.one_shot = true
	watchdog.ignore_time_scale = true
	watchdog.timeout.connect(_on_watchdog)
	add_child(watchdog)
	watchdog.start()

	await get_tree().create_timer(0.4).timeout
	Engine.time_scale = 4.0
	await _run_loop()
	_finish()


func _on_watchdog() -> void:
	print("FAIL  | watchdog timeout")
	_fails += 1
	_finish()


func _run_loop() -> void:
	var world = main.world
	var player = world.player
	var creature = world.creature
	var hud = main.hud

	print("--- FAUNSTED SMOKE TEST ---")
	_check(player != null, "jogador instanciado")
	_check(creature != null, "criatura instanciada")
	_check(world.nav_region.navigation_polygon.get_polygon_count() > 0, "navmesh gerado (%d polígonos)"
		% world.nav_region.navigation_polygon.get_polygon_count())

	# --- movement through the real input map -------------------------------
	var start: Vector2 = player.global_position
	Input.action_press("move_right")
	await _wait(0.4)
	Input.action_release("move_right")
	_check(player.global_position.x - start.x > 15.0, "movimento por input (%d px)" % int(player.global_position.x - start.x))

	# --- interaction probe + gathering -------------------------------------
	var tree = _first_harvest("arvore")
	_check(tree != null, "árvore encontrada no mundo")
	player.teleport(tree.global_position + Vector2(0, 28))
	await _wait(0.25)
	_check(player.current_target == tree, "sonda de interação encontra a árvore")
	var wood_before: int = Inventory.count("madeira")
	player.current_target.interact(player)
	_check(Inventory.count("madeira") == wood_before + 1, "coleta adiciona madeira")

	await _gather("madeira", 3)
	await _gather("pedra", 2)
	await _gather("fruta", 3)
	_check(Inventory.count("madeira") >= 3, "3 madeiras coletadas (%d)" % Inventory.count("madeira"))
	_check(Inventory.count("pedra") >= 2, "2 pedras coletadas (%d)" % Inventory.count("pedra"))
	_check(Inventory.count("fruta") >= 3, "frutas coletadas (%d)" % Inventory.count("fruta"))

	# --- recruitment --------------------------------------------------------
	player.teleport(creature.global_position + Vector2(40, 0))
	await _wait(0.3)
	_check(player.current_target != null and player.current_target.get("host") == creature,
		"sonda encontra o Farfalho selvagem")
	var fruits: int = Inventory.count("fruta")
	for i in range(creature.trust_required):
		creature.interact(player)
	await _wait(0.2)
	_check(creature.recruited, "Farfalho recrutado com frutas (gastou %d)" % (fruits - Inventory.count("fruta")))
	_check(creature.is_in_group("companion"), "criatura entrou no grupo companion")
	_check(creature.creature_name != "", "criatura recebeu nome próprio ('%s')" % creature.creature_name)
	_check(creature.personality != null, "personalidade sorteada ('%s')" % (creature.personality.display_name if creature.personality else "—"))
	_check(creature.trust >= creature.trust_required, "vínculo completo")

	# --- Blender sprite pilot (docs/ART_DIRECTION.md) -------------------------
	var sprite: AnimatedSprite2D = creature.get_node_or_null("Body") as AnimatedSprite2D
	_check(sprite != null, "Farfalho usa AnimatedSprite2D das sheets Blender")
	if sprite != null:
		var frames: SpriteFrames = sprite.sprite_frames
		_check(frames != null and frames.has_animation("idle_down") and frames.has_animation("walk_side")
			and frames.has_animation("happy_down") and frames.has_animation("tired_down"),
			"animações idle/walk/happy/tired presentes nas sheets")
		_check(frames.get_frame_count("walk_down") == 6, "walk_down tem 6 frames da sheet")
		_check(sprite.is_playing(), "sprite animado tocando após o recrutamento (%s)" % sprite.animation)
		creature.vigor = 0.05
		await _wait(1.5)
		_check(sprite.animation.begins_with("tired") or sprite.animation.begins_with("happy"),
			"sprite reage ao vigor baixo (%s)" % sprite.animation)
		creature.vigor = 1.0

	# --- Fase 2: jogador e props renderizados no Blender --------------------
	var player_sprite: AnimatedSprite2D = player.get_node_or_null("SheetBody") as AnimatedSprite2D
	_check(player_sprite != null, "jogador usa AnimatedSprite2D das sheets Blender (Fase 2)")
	if player_sprite != null:
		var pframes: SpriteFrames = player_sprite.sprite_frames
		_check(pframes != null and pframes.has_animation("idle_down") and pframes.has_animation("walk_side")
			and pframes.has_animation("walk_up"), "jogador tem idle/walk em down/up/side")
		_check(pframes.get_frame_count("walk_down") == 6 and pframes.get_frame_count("idle_down") == 4,
			"jogador: walk com 6 frames e idle com 4")
		Input.action_press("move_right")
		await _wait(0.5)
		Input.action_release("move_right")
		_check(player_sprite.animation.begins_with("walk"), "jogador anda com walk ao mover (%s)" % player_sprite.animation)
		await _wait(0.4)
		_check(player_sprite.animation.begins_with("idle"), "jogador volta para idle parado (%s)" % player_sprite.animation)
	var tree_data = Registry.gather("arvore")
	_check(tree_data != null and tree_data.texture != null and tree_data.texture.resource_path.ends_with("tree.png"),
		"árvore usa o PNG renderizado (Fase 2)")
	_check(tree_data != null and tree_data.prop_scale > 0.0 and tree_data.prop_scale < 1.0,
		"árvore tem prop_scale para caber na tela")

	# --- Fase 2 lote 2: acampamento e construções do Blender ------------------
	var bench_data = Registry.building("bancada")
	_check(bench_data != null and bench_data.texture != null and bench_data.texture.resource_path.ends_with("workbench.png"),
		"bancada usa o PNG renderizado (Fase 2 lote 2)")
	_check(bench_data != null and bench_data.prop_scale > 0.0 and bench_data.prop_scale < 1.0,
		"bancada tem prop_scale para caber na tela")
	var nest_data = Registry.building("ninho")
	_check(nest_data != null and nest_data.texture != null and nest_data.texture.resource_path.ends_with("nest.png"),
		"ninho usa o PNG renderizado (Fase 2 lote 2)")
	_check(nest_data != null and nest_data.prop_scale > 0.0 and nest_data.prop_scale < 1.0,
		"ninho tem prop_scale para caber na tela")
	_check(world.campfire_flame != null, "chama da fogueira instanciada no acampamento")

	# --- following ----------------------------------------------------------
	player.teleport(World.CAMP)
	creature.global_position = World.CAMP + Vector2(230, 40)
	await _wait(0.2)
	var followed := await _await_until(func() -> bool:
		return creature.global_position.distance_to(player.global_position) < 90.0, 14.0)
	_check(followed, "criatura segue o jogador até perto dele (%d px)" % int(
		creature.global_position.distance_to(player.global_position)))
	_check(hud._displayed == creature, "card da criatura exibido no HUD")

	# --- build the workbench ------------------------------------------------
	await _gather("madeira", 8)
	await _gather("pedra", 4)
	player.teleport(Vector2(900, 1040))
	creature.global_position = Vector2(760, 1200)
	var placement = main.placement
	var wood_before_build: int = Inventory.count("madeira")
	var stone_before_build: int = Inventory.count("pedra")
	placement.begin("bancada")
	_check(placement.active, "modo de construção ativado")
	var built: bool = placement.try_place_at(Vector2(964, 1040))
	_check(built, "bancada construída em local válido")
	_check(Inventory.count("madeira") == wood_before_build - 5 and Inventory.count("pedra") == stone_before_build - 3,
		"custo da bancada debitado (5 madeira / 3 pedra)")
	var buildings := get_tree().get_nodes_in_group("buildings")
	_check(buildings.size() == 1, "bancada registrada no mundo (%d)" % buildings.size())
	if buildings.is_empty():
		return
	var bench = buildings[0]

	# --- assignment ---------------------------------------------------------
	player.teleport(bench.global_position + Vector2(0, 34))
	await _wait(0.35)
	_check(player.current_target == bench, "sonda encontra a bancada")
	player.current_target.interact(player)
	await _wait(0.2)
	_check(bench.worker == creature, "criatura atribuída à bancada")
	_check(creature.assignment == bench, "criatura reconhece a estação")

	var reached_work := await _await_until(func() -> bool:
		return creature.state == Creature.State.WORK, 14.0)
	_check(reached_work, "criatura chegou à bancada e entrou em WORK (%s)" % creature.state_label())

	# --- production ---------------------------------------------------------
	var produced := await _await_until(func() -> bool:
		return Inventory.count("tabua") >= 1, 30.0)
	_check(produced, "produção automática entregou Tábua (%d)" % Inventory.count("tabua"))
	_check(creature.state == Creature.State.WORK, "criatura continua trabalhando sozinha (%s)" % creature.state_label())
	_check(bench.progress_ratio() >= 0.0, "progresso de produção exposto ao HUD")
	_check(creature.vigor < 1.0, "vigor consumido pelo trabalho (%.2f)" % creature.vigor)

	# --- resting loop -------------------------------------------------------
	creature.vigor = 0.05
	var resting := await _await_until(func() -> bool:
		return creature.state == Creature.State.REST or creature.state == Creature.State.TO_REST, 12.0)
	_check(resting, "criatura procura descanso quando o vigor acaba (%s)" % creature.state_label())
	creature.vigor = 1.0
	await _wait(1.2)
	_check(creature.state == Creature.State.TO_WORK or creature.state == Creature.State.WORK,
		"criatura retoma a tarefa após descansar (%s)" % creature.state_label())

	# --- second structure proves the building system is data driven ---------
	Inventory.add("tabua", 5)
	Inventory.add("fruta", 2)
	main.placement.begin("ninho")
	var nest_built: bool = main.placement.try_place_at(Vector2(1010, 1090))
	_check(nest_built, "ninho de musgo construído")
	_check(get_tree().get_first_node_in_group("rest_spot") != null, "ninho registrado como ponto de descanso")

	# --- objectives ---------------------------------------------------------
	_check(Objectives.step_index() >= 6, "objetivos avançaram (%d/%d)" % [Objectives.step_index(), Objectives.total_steps()])
	_check(Objectives.is_finished(), "tutorial concluído")

	# --- UI sanity ----------------------------------------------------------
	var viewport_size := Vector2(1280, 720)
	var hud_root: Control = hud._root
	_check(hud_root != null, "HUD construído")
	_check(hud._prompt_card != null, "prompt de interação existe")
	_check(hud._objective_title.text != "", "objetivo com texto: '%s'" % hud._objective_title.text)
	_check(hud._chips.size() == 4, "quatro recursos no HUD")
	for id in hud._chips.keys():
		var chip: Control = hud._chips[id]
		var rect := chip.get_global_rect()
		_check(rect.position.x >= 0 and rect.end.x <= viewport_size.x,
			"chip '%s' dentro da tela (x=%.0f..%.0f)" % [id, rect.position.x, rect.end.x])
	_check(hud._placement_banner.visible == false, "banner de posicionamento oculto fora da construção")

	print("\nInventário final: ", Inventory.snapshot())
	print("Criatura: %s | estado=%s | vigor=%.2f | trait=%s" % [
		creature.creature_name, creature.state_label(), creature.vigor,
		creature.personality.display_name if creature.personality else "—"])
	print("Objetivos: %d/%d" % [Objectives.step_index(), Objectives.total_steps()])
	print("Nós na cena: %d" % int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))


func _first_harvest(gather_id: String):
	for node in get_tree().get_nodes_in_group("harvest"):
		if node.data.id == gather_id and node.remaining > 0:
			return node
	return null


func _gather(item_id: String, target: int) -> void:
	var player = main.world.player
	var guard := 0
	while Inventory.count(item_id) < target and guard < 30:
		guard += 1
		var found = null
		for node in get_tree().get_nodes_in_group("harvest"):
			if node.data.item_id == item_id and node.remaining > 0:
				found = node
				break
		if found == null:
			return
		player.teleport(found.global_position + Vector2(0, 26))
		await get_tree().physics_frame
		while found.remaining > 0 and Inventory.count(item_id) < target:
			found.interact(player)
		await get_tree().physics_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _await_until(predicate: Callable, timeout_seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await get_tree().process_frame
	return predicate.call()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if condition:
		_lines.append("PASS  | " + label)
		print("PASS  | ", label)
	else:
		_fails += 1
		_lines.append("FAIL  | " + label)
		print("FAIL  | ", label)


func _finish() -> void:
	Engine.time_scale = 1.0
	print("\n=== RESULTADO: %d/%d verificações passaram, %d falha(s) ===" % [_checks - _fails, _checks, _fails])
	get_tree().quit(0 if _fails == 0 else 1)
