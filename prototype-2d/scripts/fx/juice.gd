class_name Juice
extends RefCounted
## Small procedural helpers for feedback: soft textures, lights, floating text
## and particle bursts. Keeps the prototype free of texture plumbing.

const EMOTES := {
	"fruit": preload("res://assets/icons/emote_fruit.svg"),
	"heart": preload("res://assets/icons/emote_heart.svg"),
	"zzz": preload("res://assets/icons/emote_zzz.svg"),
	"note": preload("res://assets/icons/emote_note.svg"),
	"hammer": preload("res://assets/icons/emote_hammer.svg"),
	"question": preload("res://assets/icons/emote_question.svg"),
}


static func radial_texture(size: int = 64) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([
		Color(1, 1, 1, 1),
		Color(1, 1, 1, 0.55),
		Color(1, 1, 1, 0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = size
	tex.height = size
	return tex


static func make_shadow(width: float, height: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = radial_texture(64)
	sprite.scale = Vector2(width / 64.0, height / 64.0)
	sprite.modulate = Color(0.02, 0.05, 0.05, 0.42)
	sprite.z_index = -1
	return sprite


static func make_light(color: Color, energy: float, radius: float) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = radial_texture(256)
	light.color = color
	light.energy = energy
	light.texture_scale = max(radius, 8.0) / 128.0
	light.blend_mode = Light2D.BLEND_MODE_ADD
	return light


static func float_text(parent: Node, local_pos: Vector2, text: String, color: Color = UiTheme.TEXT, size: int = 13) -> void:
	if parent == null:
		return
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.06, 0.9))
	label.add_theme_constant_override("outline_size", 3)
	label.z_index = 60
	label.position = local_pos + Vector2(-40, -18)
	label.custom_minimum_size = Vector2(80, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 26.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.35)
	tween.chain().tween_callback(label.queue_free)


static func burst(parent: Node, local_pos: Vector2, color: Color, amount: int = 8, spread: float = 180.0) -> void:
	if parent == null:
		return
	var particles := CPUParticles2D.new()
	particles.texture = radial_texture(16)
	particles.amount = maxi(amount, 1)
	particles.lifetime = 0.55
	particles.one_shot = true
	particles.explosiveness = 0.92
	particles.direction = Vector2.UP
	particles.spread = spread
	particles.initial_velocity_min = 22.0
	particles.initial_velocity_max = 62.0
	particles.gravity = Vector2(0, 46)
	particles.scale_amount_min = 0.25
	particles.scale_amount_max = 0.55
	particles.color = color
	particles.position = local_pos
	particles.z_index = 50
	parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


static func pop(node: CanvasItem, amount: float = 1.18, time: float = 0.18) -> void:
	if node == null:
		return
	var base: Vector2 = node.get("scale")
	var tween := node.create_tween()
	tween.tween_property(node, "scale", base * amount, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", base, time).set_trans(Tween.TRANS_SINE)


static func emote_bubble(icon_id: String, color: Color = Color(0.965, 0.925, 0.847, 1.0)) -> Control:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(4)
	style.set_border_width_all(1)
	style.border_color = Color(0.11, 0.16, 0.14, 0.9)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.texture = EMOTES.get(icon_id, EMOTES["note"])
	# Emote glyphs are authored in cream, so tint them dark on the light bubble.
	icon.modulate = Color(0.11, 0.16, 0.14, 1.0)
	icon.custom_minimum_size = Vector2(16, 16)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(icon)
	return panel
