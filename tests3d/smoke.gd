extends Node
## Headless integration test for the 3D vertical slice.
## Run with: godot --headless --path . -- --smoke

var _checks := 0
var _passed := 0
var _failures: Array[String] = []


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await _run()
	_finish()


func check(label: String, condition: bool) -> void:
	_checks += 1
	if condition:
		_passed += 1
		print("  ok    ", label)
	else:
		_failures.append(label)
		print("  FAIL  ", label)


func _run() -> void:
	var main := get_parent()
	var village: VillageWorld = main.village
	var player: Player3D = main.player

	print("== mundo ==")
	check("terreno construído", village.terrain != null)
	check("seis construções", village.houses.size() == 6)
	check("jogador instanciado", player != null)
	check("câmera em terceira pessoa", main.camera_rig != null and not main.camera_rig.first_person)
	check("três moradores", village.villagers.size() == 3)
	check("criatura presente", village.creature != null)
	check("jogador sobre o chão", player.is_on_floor() or player.global_position.y > -1.0)

	print("== relógio e necessidades ==")
	var hour_before := WorldClock.hour
	WorldClock.advance(2.0)
	check("relógio avança", WorldClock.hour > hour_before or WorldClock.day > 1)
	check("fase do dia válida", WorldClock.phase() in ["manhã", "tarde", "noite", "madrugada"])
	var hunger_before := Needs.hunger
	WorldClock.advance(1.0)
	check("fome decai com o tempo", Needs.hunger < hunger_before)
	var energy_before := Needs.energy
	Needs.sleep(6.0)
	check("dormir recupera energia", Needs.energy > energy_before)
	check("dormir reduz fadiga", Needs.fatigue < 5.0)

	print("== inventário ==")
	Inventory.add("wood", 3)
	check("adiciona madeira", Inventory.count("wood") >= 3)
	check("remove madeira", Inventory.remove("wood", 2) and Inventory.count("wood") >= 1)
	check("não remove o que não tem", not Inventory.remove("diamond", 1))
	var thirst_before := Needs.thirst
	Inventory.add("water", 1)
	check("beber água restaura sede", Inventory.use("water") and Needs.thirst >= thirst_before)

	print("== moradores ==")
	for villager in village.villagers:
		print("   %s em %s (alvo %s, oculto=%s)" % [
			villager.id, villager.global_position, villager._target, villager._hidden])
	WorldClock.set_hour(10.0)
	await get_tree().create_timer(0.4).timeout
	var ivo: Villager = null
	for villager in village.villagers:
		if villager.id == "ivo":
			ivo = villager
	check("Ivo existe", ivo != null)
	if ivo != null:
		check("Ivo está perto da oficina às 10h",
			ivo.global_position.distance_to(VillageLayout.waypoint("workshop_bench")) < 6.0)
		check("Ivo visível durante o dia", ivo.rig.visible)
	var positions: Array[Vector3] = []
	for villager in village.villagers:
		positions.append(villager.global_position)
	WorldClock.set_hour(12.6)
	await get_tree().create_timer(2.0).timeout
	var moved := 0
	for i in range(village.villagers.size()):
		if village.villagers[i].global_position.distance_to(positions[i]) > 0.15:
			moved += 1
	check("moradores se deslocam quando o horário muda", moved >= 1)

	print("== interação ==")
	var house := village._house("player_house")
	check("casa do jogador existe", house != null)
	var bed := house.get_node_or_null("BedUse") as Interactable
	check("cama é interativa", bed != null)
	if bed != null:
		player.teleport(house.to_global(Vector3(-2.2, 0.2, -0.6)))
		await get_tree().physics_frame
		await get_tree().physics_frame
		var found := false
		for area in player._probe.get_overlapping_areas():
			if area == bed:
				found = true
		check("sonda encontra a cama", found)
		var hour_sleep := WorldClock.hour
		bed.use(player)
		await get_tree().create_timer(2.6).timeout
		check("dormir avança o relógio", WorldClock.hour != hour_sleep or WorldClock.day > 1)
		check("controles voltam após dormir", not player.controls_locked)

	print("== criatura ==")
	var creature: Farfalho = village.creature
	check("Farfalho tem confiança inicial zero", creature.trust < 1.0)
	Inventory.add("berry", 4)
	player.teleport(creature.global_position + Vector3(1.0, 0, 0))
	await get_tree().physics_frame
	var berries_before := Inventory.count("berry")
	creature._cooldown = 0.0
	creature.interact(player)
	check("alimentar aumenta a confiança", creature.trust > 0.0)
	check("alimentar consome a fruta", Inventory.count("berry") == berries_before - 1)
	creature.trust = 99.0
	creature._cooldown = 0.0
	creature.interact(player)
	check("confiança máxima domestica", creature.recruited)
	check("criatura domesticada segue o jogador", creature.state == Farfalho.State.FOLLOW)

	print("== evento ==")
	Village.force_state(Village.State.CRISIS)
	await get_tree().process_frame
	check("crise fecha a mercearia", not Village.shop_open())
	check("crise ergue a barricada", village.barricade.visible)
	check("crise muda o clima", main.day_night._crisis > 0.5)
	Village.force_state(Village.State.RECOVERY)
	await get_tree().process_frame
	check("recuperação reabre o comércio", Village.shop_open())
	check("recuperação remove a barricada", not village.barricade.visible)
	Village.force_state(Village.State.CALM)

	print("== input ==")
	var press := InputEventKey.new()
	press.physical_keycode = KEY_W
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	check("tecla W aciona move_forward", Input.is_action_pressed("move_forward"))
	var release := InputEventKey.new()
	release.physical_keycode = KEY_W
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	check("soltar W encerra o movimento", not Input.is_action_pressed("move_forward"))

	print("== câmera ==")
	main.camera_rig.toggle_view()
	check("alterna para primeira pessoa", main.camera_rig.first_person)
	main.camera_rig.toggle_view()
	check("volta para terceira pessoa", not main.camera_rig.first_person)

	print("== lote B/C: pulo, ferramentas, objetivo ==")
	check("ação jump existe", InputMap.has_action("jump"))
	check("ação toggle_tool existe", InputMap.has_action("toggle_tool"))
	check("machado no Registry", not Registry.item("axe").is_empty())
	check("picareta no Registry", not Registry.item("pickaxe").is_empty())
	check("jogador começa com machado equipado", player.equipped_tool == "axe")
	check("objetivo diário ativo", Objectives.current_id != "" and Objectives.goal > 0)
	var coin_before := Inventory.count("coin")
	Inventory.add(Objectives.current_id, Objectives.goal)
	check("objetivo completa com coleta", Objectives.done)
	check("objetivo paga 5 moedas uma vez", Inventory.count("coin") >= coin_before + 5)
	check("holder da ferramenta existe no braço", player.rig.refs["arm_r"].get_node_or_null("ToolHolder") != null)
	var holder := player.rig.refs["arm_r"].get_node_or_null("ToolHolder") as Node3D
	check("holder girado 90° (machado para frente)", holder != null and absf(holder.rotation_degrees.x - 90.0) < 1.0)
	check("ação help existe", InputMap.has_action("help"))
	check("painel de tutorial existe na HUD", main.hud._help != null)
	main.hud.show_help_panel()
	check("tutorial abre com show_help_panel", main.hud._help.visible)
	main.hud.hide_help_panel()
	check("tutorial fecha com hide_help_panel", not main.hud._help.visible)
	var workshop_house := village._house("workshop")
	var shop_house := village._house("shop")
	check("oficina e mercearia existem", workshop_house != null and shop_house != null)
	var forge := village.find_child("OutdoorForge", true, false) as Node3D
	check("forja externa existe", forge != null)
	if forge != null and workshop_house != null:
		var forge_local: Vector3 = workshop_house.to_local(forge.global_position)
		check("forja fora da parede frontal", forge_local.z > 3.5)
	var sign_node := village.find_child("Sign", true, false) as Node3D
	check("placa de loja na cena", sign_node != null)
	if sign_node != null and shop_house != null:
		var sign_local: Vector3 = shop_house.to_local(sign_node.global_position)
		check("placa da mercearia fora da parede", sign_local.z > 3.0)
	# The jump check must run on the floor. Earlier steps teleport the player
	# (bed, creature) and is_on_floor can be stale at the await boundary.
	# Wait a bounded number of physics frames until grounded, then jump.
	var ground_frames := 0
	while not player.is_on_floor() and ground_frames < 30:
		await get_tree().physics_frame
		ground_frames += 1
	var jumped := player.try_jump()
	check("try_jump sobe quando no chão", jumped and player.velocity.y > 0.0)
	var land_frames := 0
	while not player.is_on_floor() and land_frames < 120:
		await get_tree().physics_frame
		land_frames += 1
	check("jogador aterrissa após o pulo", player.is_on_floor())
	var res := ResourceNode.new()
	res.resource_id = "wood"
	res.amount = 2
	res.uses = 3
	add_child(res)
	var wood_before := Inventory.count("wood")
	res.use(player)
	check("machado dá bônus +2 em madeira", Inventory.count("wood") >= wood_before + 4)
	res.queue_free()

	print("== desempenho ==")
	var nodes := get_tree().get_node_count()
	print("   nós na cena: %d" % nodes)
	check("cena abaixo de 4000 nós", nodes < 4000)


func _finish() -> void:
	print("")
	if _failures.is_empty():
		print("=== RESULTADO: %d/%d verificações passaram, 0 falha(s) ===" % [_passed, _checks])
		get_tree().quit(0)
	else:
		print("=== RESULTADO: %d/%d verificações passaram, %d falha(s) ===" % [
			_passed, _checks, _failures.size()])
		for failure in _failures:
			print("   - ", failure)
		get_tree().quit(1)
