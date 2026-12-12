extends Node3D
## Glue for the authored game scene (scenes/main/main.tscn): resolves the
## DayNight/Village/Player/CameraRig/HUD nodes placed in the editor, wires
## them together and hosts the headless smoke/perf modes and the screenshot
## mode used to review the art direction. The world itself is built by
## village.tscn + village.gd under Village/Generated; nothing here creates
## those nodes any more.

var player: Player3D
var camera_rig: CameraRig
var village: VillageWorld
var hud: GameHUD
var day_night: DayNight


func _ready() -> void:
	# Resolve the authored nodes. Children _ready() already ran (bottom-up),
	# so Village is built and connected to Bus.player_spawned before Player
	# emitted it during its own _ready -- the spawn signal is not lost.
	day_night = get_node("DayNight") as DayNight
	village = get_node("Village") as VillageWorld
	village.day_night = day_night

	player = get_node("Actors/Player") as Player3D
	camera_rig = get_node("CameraRig") as CameraRig
	camera_rig.set_target(player)
	player.camera_rig = camera_rig
	camera_rig.snap_behind(Vector3(0, 0, -1))

	hud = get_node("HUD") as GameHUD

	Inventory.add("coin", 25)
	Inventory.add("berry", 3)
	Inventory.add("water", 1)
	Inventory.add("axe", 1)
	player.set_tool("axe")

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Bus.toast.emit("Você acordou na sua casa. A vila está lá fora.", "info")

	var args := OS.get_cmdline_user_args()
	if args.has("--smoke"):
		var test: Node = load("res://tests3d/smoke.gd").new()
		test.name = "SmokeTest"
		add_child(test)
	elif args.has("--shot"):
		_take_shots()
	elif args.has("--perf"):
		_run_perf()


func _take_shots() -> void:
	# Review shots for the correction batch (DEC-014): workshop sign + forge,
	# tutorial panel, and a side view of the held axe. Harmless in normal play.
	WorldClock.set_hour(10.0)
	player.teleport(Vector3(-4.5, 0, -2.0))
	camera_rig.snap_behind(Vector3(-1, 0, 0))
	await get_tree().create_timer(1.0).timeout
	await _capture("shot_workshop")
	player.teleport(Vector3(0, 0, 3.2))
	player.rig.rotation_degrees = Vector3(0, 90, 0)
	camera_rig.snap_behind(Vector3(1, 0, 0))
	hud.show_help_panel()
	await get_tree().create_timer(0.6).timeout
	await _capture("shot_help")
	hud.hide_help_panel()
	player.rig.rotation_degrees = Vector3.ZERO
	player.teleport(Vector3(0, 0, 3.2))
	camera_rig.snap_behind(Vector3(-1, 0, 0))
	await get_tree().create_timer(0.8).timeout
	await _capture("shot_axe_side")
	await get_tree().create_timer(1.4).timeout
	await _capture("shot_house")
	player.teleport(Vector3(0, 0, 7.5))
	camera_rig.snap_behind(Vector3(0, 0, -1))
	await get_tree().create_timer(1.0).timeout
	await _capture("shot_plaza")
	player.teleport(Vector3(0, 0, -30))
	camera_rig.snap_behind(Vector3(0, 0, -1))
	await get_tree().create_timer(1.0).timeout
	await _capture("shot_forest")
	WorldClock.set_hour(10.0)
	player.teleport(Vector3(-8.5, 0, -1.5))
	camera_rig.snap_behind(Vector3(-1, 0, 0))
	await get_tree().create_timer(1.0).timeout
	await _capture("shot_npc")
	village.creature.global_position = VillageLayout.DEN + Vector3(0, 0, 2.0)
	player.teleport(Vector3(7.0, 0, -37.0))
	camera_rig.snap_behind(Vector3(0, 0, -1))
	await get_tree().create_timer(1.0).timeout
	await _capture("shot_creature")
	WorldClock.set_hour(10.0)
	player.teleport(Vector3(0, 0, 7.5))
	camera_rig.snap_behind(Vector3(0, 0, -1))
	camera_rig.toggle_view()
	player.rig.visible = false
	await get_tree().create_timer(0.8).timeout
	await _capture("shot_first_person")
	camera_rig.toggle_view()
	player.rig.visible = true
	WorldClock.set_hour(21.0)
	player.teleport(Vector3(0, 0, 7.5))
	camera_rig.snap_behind(Vector3(0, 0, -1))
	await get_tree().create_timer(1.2).timeout
	await _capture("shot_night")
	get_tree().quit()


func _run_perf() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().create_timer(3.0).timeout
	var frames := 0
	var elapsed := 0.0
	while elapsed < 5.0:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		frames += 1
	print("PERF: %.1f FPS médio | %d nós | %d draw calls | %d objetos" % [
		float(frames) / maxf(0.001, elapsed),
		get_tree().get_node_count(),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
	])
	get_tree().quit()


func _capture(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("res://tests3d/%s.png" % shot_name)
