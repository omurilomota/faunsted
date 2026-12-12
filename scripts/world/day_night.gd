class_name DayNight
extends Node3D
## Sun, moon, sky, fog and every warm light in the village. One clock drives
## all of it, so the world changes as a whole instead of in isolated pieces.

var sun: DirectionalLight3D
var moon: DirectionalLight3D
var world_env: WorldEnvironment
var sky_material: ProceduralSkyMaterial
var environment: Environment

var _lamps: Array[Node] = []
var _interiors: Array[Node] = []
var _last_night := -1.0
var _crisis := 0.0


func _ready() -> void:
	_build()
	WorldClock.phase_changed.connect(_on_phase)


func _build() -> void:
	# Prefer authored nodes from day_night.tscn; create them only as fallback
	# when this script is attached to a bare Node3D in code.
	world_env = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		world_env = WorldEnvironment.new()
		world_env.name = "WorldEnvironment"
		add_child(world_env)
	environment = world_env.environment
	if environment == null:
		environment = Environment.new()
	world_env.environment = environment
	environment.background_mode = Environment.BG_SKY
	var sky := environment.sky
	if sky == null:
		sky = Sky.new()
	sky_material = sky.sky_material as ProceduralSkyMaterial
	if sky_material == null:
		sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Palette.SKY_DAY
	sky_material.sky_horizon_color = Color("c9c9b8")
	sky_material.ground_bottom_color = Color("252a24")
	sky_material.ground_horizon_color = Color("717a6a")
	sky_material.sun_angle_max = 7.0
	sky_material.sun_curve = 0.32
	sky_material.sky_energy_multiplier = 0.9
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Color("d6d2c0")
	environment.ambient_light_sky_contribution = 0.55
	environment.ambient_light_energy = 0.62
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = 0.95
	environment.tonemap_white = 1.0
	# A4: SSAO nao e suportado no renderer Mobile (registrado em ERRORS); tonemap ACES + specular baixo sao a correcao valida aqui.
	environment.fog_enabled = true
	environment.fog_light_color = Color("b8c4c0")
	environment.fog_density = 0.003
	environment.fog_sky_affect = 0.3
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.06
	environment.adjustment_contrast = 1.05
	world_env.environment = environment

	sun = get_node_or_null("Sun") as DirectionalLight3D
	if sun == null:
		sun = DirectionalLight3D.new()
		sun.name = "Sun"
		add_child(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = 0.45
	sun.shadow_normal_bias = 4.0
	sun.directional_shadow_pancake_size = 60.0
	sun.light_energy = 1.1
	sun.light_color = Palette.SUN_NOON

	moon = get_node_or_null("Moon") as DirectionalLight3D
	if moon == null:
		moon = DirectionalLight3D.new()
		moon.name = "Moon"
		add_child(moon)
	moon.light_color = Palette.MOON
	moon.light_energy = 0.0
	moon.shadow_enabled = false
	if OS.get_cmdline_user_args().has("--noshadow"):
		sun.shadow_enabled = false


func _process(_delta: float) -> void:
	var hour := WorldClock.hour
	var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var elevation := sin(t * PI) * 62.0
	sun.rotation_degrees = Vector3(elevation, 35.0 + t * 70.0, 0.0)
	sun.light_energy = clampf(elevation / 16.0, 0.0, 1.0) * 0.92
	sun.light_color = _sample([
		[5.0, Color("ff9a5a")],
		[8.0, Palette.SUN_WARM],
		[12.0, Palette.SUN_NOON],
		[16.5, Palette.SUN_WARM],
		[19.0, Color("ff8a4a")],
		[20.5, Color("6a5a6a")],
	], hour)

	moon.rotation_degrees = Vector3(52.0, 35.0 + t * 70.0 + 180.0, 0.0)
	var night := WorldClock.night_factor()
	moon.light_energy = night * 0.42

	sky_material.sky_top_color = _sample([
		[0.0, Palette.SKY_NIGHT],
		[5.0, Palette.SKY_NIGHT],
		[6.2, Color("8fa0b8")],
		[8.0, Palette.SKY_DAY],
		[16.0, Palette.SKY_DAY],
		[18.5, Palette.SKY_DUSK],
		[20.5, Palette.SKY_NIGHT],
		[24.0, Palette.SKY_NIGHT],
	], hour)
	sky_material.sky_horizon_color = _sample([
		[0.0, Color("1e2638")],
		[5.0, Color("1e2638")],
		[6.0, Color("d98a5f")],
		[7.8, Color("c9c9b8")],
		[16.0, Color("c9c9b8")],
		[18.5, Color("d98a5f")],
		[20.5, Color("1e2638")],
		[24.0, Color("1e2638")],
	], hour)
	environment.ambient_light_energy = lerpf(0.62, 0.22, night) * (1.0 - _crisis * 0.22)
	environment.fog_light_color = sky_material.sky_horizon_color.lerp(Color("6a5a52"), _crisis * 0.5)
	environment.fog_density = 0.0025 + night * 0.006 + _crisis * 0.004

	if absf(night - _last_night) > 0.02:
		_last_night = night
		_apply_lights(night)


func _apply_lights(night: float) -> void:
	ModelKit.window_material().emission_energy_multiplier = night * 1.9
	ModelKit.lamp_material().emission_energy_multiplier = night * 2.2
	if _lamps.is_empty():
		_lamps = get_tree().get_nodes_in_group("lamp_light")
	if _interiors.is_empty():
		_interiors = get_tree().get_nodes_in_group("interior_light")
	for lamp in _lamps:
		if is_instance_valid(lamp):
			lamp.light_energy = night * 1.7
	for interior in _interiors:
		if is_instance_valid(interior):
			interior.light_energy = 1.15 + night * 0.85
	Audio.set_ambience_volume(-20.0 + night * 5.0)


## 0 = calm, 1 = crisis. The light itself gets heavier when the village does.
func set_crisis(value: float) -> void:
	_crisis = clampf(value, 0.0, 1.0)


func _on_phase(phase: String) -> void:
	if phase == "noite":
		Bus.toast.emit("A noite caiu sobre a vila.", "time")
	elif phase == "manhã":
		Bus.toast.emit("Amanheceu. A vila começa a se mover.", "time")


func _sample(keys: Array, hour: float) -> Color:
	for i in range(keys.size() - 1):
		var a: Array = keys[i]
		var b: Array = keys[i + 1]
		if hour >= float(a[0]) and hour <= float(b[0]):
			var t := (hour - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0]))
			return (a[1] as Color).lerp(b[1], t)
	return keys[keys.size() - 1][1]
