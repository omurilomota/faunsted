extends Node
## Procedural audio. Every sound is synthesized at startup into an
## AudioStreamWAV, so the prototype ships with ambience and feedback without
## any external asset or licence question.

const RATE := 22050

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _ambience: AudioStreamPlayer
var _bird_timer := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20260401
	_build_streams()
	for i in range(8):
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		_pool.append(player)
	_ambience = AudioStreamPlayer.new()
	_ambience.stream = _streams["wind"]
	_ambience.volume_db = -20.0
	add_child(_ambience)
	_ambience.play()


func _process(delta: float) -> void:
	_bird_timer -= delta
	if _bird_timer <= 0.0:
		_bird_timer = _rng.randf_range(7.0, 16.0)
		if not WorldClock.is_night():
			play("bird", -22.0, _rng.randf_range(0.9, 1.15))


func play(name: String, volume_db := -10.0, pitch := 1.0) -> void:
	if not _streams.has(name):
		return
	for player in _pool:
		if not player.playing:
			player.stream = _streams[name]
			player.volume_db = volume_db
			player.pitch_scale = pitch
			player.play()
			return


func play_at(name: String, position: Vector3, volume_db := -8.0, pitch := 1.0) -> void:
	if not _streams.has(name):
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = _streams[name]
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.unit_size = 6.0
	player.max_distance = 30.0
	player.position = position
	get_tree().current_scene.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func set_ambience_volume(db: float) -> void:
	_ambience.volume_db = db


# ---------------------------------------------------------------------------
# Synthesis
# ---------------------------------------------------------------------------

func _build_streams() -> void:
	_streams["step"] = _wav(_step(0.11, 0.9))
	_streams["step2"] = _wav(_step(0.11, 1.15))
	_streams["click"] = _wav(_click())
	_streams["pickup"] = _wav(_pickup())
	_streams["creature"] = _wav(_creature())
	_streams["creature_happy"] = _wav(_creature(1.35))
	_streams["radio"] = _wav(_radio())
	_streams["door"] = _wav(_door())
	_streams["sleep"] = _wav(_sleep())
	_streams["bird"] = _wav(_bird())
	_streams["wind"] = _wav(_wind(), true)


func _wav(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream


func _step(duration: float, pitch: float) -> PackedFloat32Array:
	var count := int(RATE * duration)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var env := exp(-t * 18.0)
		phase += TAU * 90.0 * pitch / RATE
		var noise := _rng.randf_range(-1.0, 1.0) * 0.5
		out[i] = (sin(phase) * 0.35 + noise) * env * 0.5
	return out


func _click() -> PackedFloat32Array:
	var count := int(RATE * 0.05)
	var out := PackedFloat32Array()
	out.resize(count)
	for i in range(count):
		var t := float(i) / float(count)
		var env := exp(-t * 30.0)
		out[i] = signf(sin(TAU * 880.0 * float(i) / RATE)) * env * 0.18
	return out


func _pickup() -> PackedFloat32Array:
	var count := int(RATE * 0.22)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := 520.0 + 380.0 * t
		phase += TAU * freq / RATE
		out[i] = sin(phase) * exp(-t * 6.0) * 0.3
	return out


func _creature(pitch := 1.0) -> PackedFloat32Array:
	var count := int(RATE * 0.4)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := (420.0 + 320.0 * sin(t * PI)) * pitch
		freq += sin(t * 40.0) * 18.0
		phase += TAU * freq / RATE
		var env := sin(t * PI) * (1.0 - t * 0.4)
		out[i] = (sin(phase) * 0.7 + sin(phase * 2.0) * 0.15) * env * 0.28
	return out


func _radio() -> PackedFloat32Array:
	var count := int(RATE * 0.7)
	var out := PackedFloat32Array()
	out.resize(count)
	var smooth := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		smooth = smooth * 0.7 + _rng.randf_range(-1.0, 1.0) * 0.3
		var env := sin(t * PI)
		out[i] = smooth * env * 0.22
	return out


func _door() -> PackedFloat32Array:
	var count := int(RATE * 0.55)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := 190.0 - 90.0 * t
		phase += TAU * freq / RATE
		var env := sin(t * PI) * 0.8
		out[i] = (sin(phase) * 0.5 + _rng.randf_range(-1.0, 1.0) * 0.08) * env * 0.3
	return out


func _sleep() -> PackedFloat32Array:
	var count := int(RATE * 1.1)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := 320.0 - 220.0 * t
		phase += TAU * freq / RATE
		out[i] = sin(phase) * sin(t * PI) * 0.22
	return out


func _bird() -> PackedFloat32Array:
	var count := int(RATE * 0.3)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := 1900.0 + 700.0 * sin(t * PI * 2.0)
		phase += TAU * freq / RATE
		var env := sin(t * PI) * (1.0 - t * 0.5)
		out[i] = sin(phase) * env * 0.16
	return out


func _wind() -> PackedFloat32Array:
	var seconds := 6.0
	var count := int(RATE * seconds)
	var out := PackedFloat32Array()
	out.resize(count)
	var brown := 0.0
	var peak := 0.001
	for i in range(count):
		var t := float(i) / float(count)
		brown = brown * 0.996 + _rng.randf_range(-1.0, 1.0) * 0.02
		var lfo := 0.55 + 0.45 * sin(TAU * 0.09 * t * seconds)
		var value := brown * lfo
		out[i] = value
		peak = maxf(peak, absf(value))
	var scale := 0.5 / peak
	for i in range(count):
		out[i] = out[i] * scale
	return out
