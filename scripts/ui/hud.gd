class_name GameHUD
extends CanvasLayer
## The interface: a quiet clock, four needs bars, contextual prompts, dialogue,
## inventory, toasts and the event banner. Dark panels with amber accents, no
## emoji, no clutter.

const AMBER := Color("e8b06a")
const CREAM := Color("f4ead6")
const MUTED := Color("9aa89e")
const PANEL_BG := Color(0.055, 0.075, 0.08, 0.9)

var _root: Control
var _clock_label: Label
var _phase_label: Label
var _objective_label: Label
var _tool_label: Label
var _event_chip: Label
var _creature_label: Label
var _bars: Dictionary = {}
var _prompt: PanelContainer
var _prompt_label: Label
var _toasts: VBoxContainer
var _dialogue: PanelContainer
var _dlg_name: Label
var _dlg_role: Label
var _dlg_line: Label
var _dlg_options: VBoxContainer
var _inventory: PanelContainer
var _inv_grid: GridContainer
var _inv_info: Label
var _pause: PanelContainer
var _fade: ColorRect
var _banner: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _debug: Label
var _banner_tween: Tween

var _current_npc := ""
var _options: Array = []
var _open_panel := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build()
	_connect_signals()
	_update_clock()
	_update_needs()


func _build() -> void:
	# Prefer the authored Root control placed in hud.tscn.
	_root = get_node_or_null("Root") as Control
	if _root == null:
		_root = Control.new()
		_root.set_anchors_preset(Control.PRESET_FULL_RECT)
		_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_root)
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	theme.default_font_size = 15
	_root.theme = theme

	# Clock and village mood, top left.
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", _panel_style())
	left.position = Vector2(16, 16)
	left.custom_minimum_size = Vector2(238, 0)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(left)
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 2)
	left.add_child(left_box)
	_clock_label = _label("Dia 1 · 07:30", 22, CREAM)
	left_box.add_child(_clock_label)
	_phase_label = _label("manhã", 13, AMBER)
	left_box.add_child(_phase_label)
	_event_chip = _label("Calmaria", 13, Color("8fbf9f"))
	left_box.add_child(_event_chip)
	_creature_label = _label("", 12, Color("9fb4a0"))
	left_box.add_child(_creature_label)
	_objective_label = _label("", 12, AMBER)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_box.add_child(_objective_label)
	_tool_label = _label("", 12, MUTED)
	left_box.add_child(_tool_label)

	# Needs, top right.
	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", _panel_style())
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -236
	right.offset_right = -16
	right.offset_top = 16
	right.offset_bottom = 232
	right.custom_minimum_size = Vector2(220, 0)
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(right)
	var needs_box := VBoxContainer.new()
	needs_box.add_theme_constant_override("separation", 6)
	right.add_child(needs_box)
	var needs_title := _label("CONDIÇÃO", 11, MUTED)
	needs_box.add_child(needs_title)
	for entry in [
		{"id": "hunger", "label": "Fome", "color": Color("d9a04a")},
		{"id": "thirst", "label": "Sede", "color": Color("5a8fb5")},
		{"id": "energy", "label": "Energia", "color": Color("7aa86a")},
		{"id": "fatigue", "label": "Fadiga", "color": Color("a07ab5")},
	]:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 1)
		var caption := _label(str(entry["label"]), 12, MUTED)
		row.add_child(caption)
		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = 70.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(158, 7)
		bar.add_theme_stylebox_override("background", _bar_style(Color(0.12, 0.15, 0.15, 0.9)))
		bar.add_theme_stylebox_override("fill", _bar_style(entry["color"]))
		row.add_child(bar)
		needs_box.add_child(row)
		_bars[str(entry["id"])] = bar

	# Interaction prompt, bottom center.
	_prompt = PanelContainer.new()
	_prompt.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.07, 0.92), AMBER))
	_prompt.anchor_left = 0.5
	_prompt.anchor_right = 0.5
	_prompt.anchor_top = 1.0
	_prompt.anchor_bottom = 1.0
	_prompt.offset_left = -190
	_prompt.offset_right = 190
	_prompt.offset_top = -62
	_prompt.offset_bottom = -22
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.visible = false
	_root.add_child(_prompt)
	_prompt_label = _label("", 15, CREAM)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_child(_prompt_label)

	# Toasts, bottom left.
	_toasts = VBoxContainer.new()
	_toasts.anchor_left = 0.0
	_toasts.anchor_top = 1.0
	_toasts.anchor_bottom = 1.0
	_toasts.offset_left = 16
	_toasts.offset_right = 430
	_toasts.offset_top = -330
	_toasts.offset_bottom = -16
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.add_theme_constant_override("separation", 6)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toasts)

	# Dialogue, bottom center.
	_dialogue = PanelContainer.new()
	_dialogue.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.075, 0.96), AMBER))
	_dialogue.anchor_left = 0.5
	_dialogue.anchor_right = 0.5
	_dialogue.anchor_top = 1.0
	_dialogue.anchor_bottom = 1.0
	_dialogue.offset_left = -350
	_dialogue.offset_right = 350
	_dialogue.offset_top = -318
	_dialogue.offset_bottom = -22
	_dialogue.visible = false
	_root.add_child(_dialogue)
	var dlg_box := VBoxContainer.new()
	dlg_box.add_theme_constant_override("separation", 8)
	_dialogue.add_child(dlg_box)
	var dlg_head := HBoxContainer.new()
	dlg_head.add_theme_constant_override("separation", 10)
	dlg_box.add_child(dlg_head)
	_dlg_name = _label("", 19, AMBER)
	dlg_head.add_child(_dlg_name)
	_dlg_role = _label("", 13, MUTED)
	dlg_head.add_child(_dlg_role)
	_dlg_line = _label("", 16, CREAM)
	_dlg_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_line.custom_minimum_size = Vector2(0, 56)
	dlg_box.add_child(_dlg_line)
	_dlg_options = VBoxContainer.new()
	_dlg_options.add_theme_constant_override("separation", 4)
	dlg_box.add_child(_dlg_options)

	# Inventory.
	_inventory = PanelContainer.new()
	_inventory.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.075, 0.97), AMBER))
	_inventory.anchor_left = 0.5
	_inventory.anchor_right = 0.5
	_inventory.anchor_top = 0.5
	_inventory.anchor_bottom = 0.5
	_inventory.offset_left = -390
	_inventory.offset_right = 390
	_inventory.offset_top = -260
	_inventory.offset_bottom = 260
	_inventory.visible = false
	_root.add_child(_inventory)
	var inv_box := VBoxContainer.new()
	inv_box.add_theme_constant_override("separation", 10)
	_inventory.add_child(inv_box)
	var inv_title := _label("MOCHILA", 20, AMBER)
	inv_box.add_child(inv_title)
	_inv_info = _label("", 13, MUTED)
	inv_box.add_child(_inv_info)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inv_box.add_child(scroll)
	_inv_grid = GridContainer.new()
	_inv_grid.columns = 4
	_inv_grid.add_theme_constant_override("h_separation", 8)
	_inv_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_inv_grid)
	var inv_hint := _label("Clique em um item consumível para usar. Tab ou Esc para fechar.", 12, MUTED)
	inv_box.add_child(inv_hint)

	# Pause.
	_pause = PanelContainer.new()
	_pause.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.075, 0.98), AMBER))
	_pause.anchor_left = 0.5
	_pause.anchor_right = 0.5
	_pause.anchor_top = 0.5
	_pause.anchor_bottom = 0.5
	_pause.offset_left = -200
	_pause.offset_right = 200
	_pause.offset_top = -130
	_pause.offset_bottom = 130
	_pause.visible = false
	_root.add_child(_pause)
	var pause_box := VBoxContainer.new()
	pause_box.add_theme_constant_override("separation", 12)
	_pause.add_child(pause_box)
	var pause_title := _label("FAUNSTEAD", 26, AMBER)
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_box.add_child(pause_title)
	var pause_sub := _label("Um lar em um mundo que ainda se recupera.", 13, MUTED)
	pause_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_box.add_child(pause_sub)
	var resume := Button.new()
	resume.text = "Continuar"
	resume.custom_minimum_size = Vector2(0, 40)
	resume.pressed.connect(func(): _close_panels())
	pause_box.add_child(resume)
	var quit := Button.new()
	quit.text = "Sair do jogo"
	quit.custom_minimum_size = Vector2(0, 40)
	quit.pressed.connect(func(): get_tree().quit())
	pause_box.add_child(quit)

	# Event banner, top center.
	_banner = PanelContainer.new()
	_banner.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.06, 0.05, 0.95), Color("c96a4a")))
	_banner.anchor_left = 0.5
	_banner.anchor_right = 0.5
	_banner.offset_left = -260
	_banner.offset_right = 260
	_banner.offset_top = 86
	_banner.offset_bottom = 176
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	_root.add_child(_banner)
	var banner_box := VBoxContainer.new()
	_banner.add_child(banner_box)
	_banner_title = _label("", 20, Color("f0b48a"))
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_box.add_child(_banner_title)
	_banner_sub = _label("", 13, CREAM)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_box.add_child(_banner_sub)

	# Fade for sleeping.
	_fade = ColorRect.new()
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0.02, 0.03, 0.035, 1.0)
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)

	# Debug overlay.
	_debug = _label("", 12, Color("8fd9a0"))
	_debug.position = Vector2(18, 150)
	_debug.visible = false
	_debug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_debug)


func _connect_signals() -> void:
	Bus.time_changed.connect(func(_h, _d): _update_clock())
	Bus.phase_changed.connect(func(p): _phase_label.text = p)
	Bus.needs_changed.connect(_update_needs)
	Bus.interaction_changed.connect(_on_interaction)
	Bus.toast.connect(_on_toast)
	Bus.dialogue_started.connect(_on_dialogue_started)
	Bus.dialogue_advanced.connect(_on_dialogue_advanced)
	Bus.dialogue_ended.connect(_on_dialogue_ended)
	Bus.event_state_changed.connect(_on_event_state)
	Bus.creature_state_changed.connect(_on_creature_state)
	Bus.sleep_started.connect(_on_sleep_started)
	Bus.sleep_finished.connect(_on_sleep_finished)
	Bus.inventory_changed.connect(func(): if _open_panel == "inventory": _refresh_inventory())
	Bus.objective_changed.connect(func(text: String, _p: int, _g: int, _d: bool): _objective_label.text = text)
	Bus.tool_changed.connect(_on_tool_changed)


func _process(_delta: float) -> void:
	if _debug.visible:
		var pos := Vector3.ZERO
		var player := get_tree().get_first_node_in_group("player")
		if player is Node3D:
			pos = (player as Node3D).global_position
		_debug.text = "FPS %d\nPos %.1f  %.1f  %.1f\nHora %.2f  Dia %d\nVila: %s\nConfiança: %d%%\nNós: %d" % [
			Engine.get_frames_per_second(), pos.x, pos.y, pos.z,
			WorldClock.hour, WorldClock.day, Village.label(),
			int(_creature_trust()), get_tree().get_node_count(),
		]


func _creature_trust() -> float:
	var creature := get_tree().get_first_node_in_group("creature")
	if creature != null and "trust" in creature:
		return float(creature.trust)
	return 0.0


func _update_clock() -> void:
	_clock_label.text = "Dia %d · %s" % [WorldClock.day, WorldClock.time_string()]
	_phase_label.text = WorldClock.phase()
	match WorldClock.phase():
		"manhã":
			_phase_label.add_theme_color_override("font_color", AMBER)
		"tarde":
			_phase_label.add_theme_color_override("font_color", CREAM)
		"noite":
			_phase_label.add_theme_color_override("font_color", Color("8fb0d9"))
		_:
			_phase_label.add_theme_color_override("font_color", Color("9aa89e"))


func _on_tool_changed(tool_id: String) -> void:
	_tool_label.text = "Ferramenta: %s (R)" % (Registry.item_name(tool_id) if tool_id != "" else "nenhuma")


func _update_needs() -> void:
	_bars["hunger"].value = Needs.hunger
	_bars["thirst"].value = Needs.thirst
	_bars["energy"].value = Needs.energy
	_bars["fatigue"].value = Needs.fatigue


func _on_interaction(prompt: String, enabled: bool) -> void:
	_prompt.visible = enabled and prompt != ""
	_prompt_label.text = "E  ·  %s" % prompt


func _on_toast(text: String, kind: String) -> void:
	var panel := PanelContainer.new()
	var border := AMBER
	match kind:
		"warn":
			border = Color("c96a4a")
		"event":
			border = Color("d98a5a")
		"creature":
			border = Color("8fbf9f")
		"radio":
			border = Color("7a9ab5")
		"debug":
			border = Color("8fd9a0")
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.07, 0.9), border))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := _label(text, 13, CREAM)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(360, 0)
	panel.add_child(label)
	_toasts.add_child(panel)
	while _toasts.get_child_count() > 4:
		var oldest := _toasts.get_child(0)
		_toasts.remove_child(oldest)
		oldest.queue_free()
	var tween := create_tween()
	tween.tween_interval(4.5)
	tween.tween_property(panel, "modulate:a", 0.0, 0.8)
	tween.tween_callback(func():
		if is_instance_valid(panel):
			panel.queue_free())


func _on_dialogue_started(npc_id: String, npc_name: String, role: String, line: String, options: Array) -> void:
	_current_npc = npc_id
	_options = options
	_dlg_name.text = npc_name
	_dlg_role.text = role
	_dlg_line.text = line
	_dialogue.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_rebuild_options()


func _rebuild_options() -> void:
	for child in _dlg_options.get_children():
		child.queue_free()
	for i in range(_options.size()):
		var option: Dictionary = _options[i]
		var button := Button.new()
		button.text = "%d  ·  %s" % [i + 1, option.get("label", "")]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 32)
		button.add_theme_font_size_override("font_size", 14)
		var option_id := str(option.get("id", ""))
		button.pressed.connect(func(): Bus.dialogue_choice.emit(_current_npc, option_id))
		_dlg_options.add_child(button)


func _on_dialogue_advanced(_npc_id: String, line: String) -> void:
	_dlg_line.text = line


func _on_dialogue_ended(_npc_id: String) -> void:
	_current_npc = ""
	_options = []
	_dialogue.visible = false
	if _open_panel == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_event_state(state: int, label: String) -> void:
	var color := Color("8fbf9f")
	var subtitle := "A vila segue sua rotina."
	match state:
		Village.State.TENSION:
			color = Color("d9b06a")
			subtitle = "Rumores de escassez. Os moradores falam mais baixo."
		Village.State.CRISIS:
			color = Color("d96a4a")
			subtitle = "A mercearia fechou. A vila precisa de ajuda."
		Village.State.RECOVERY:
			color = Color("8fbf9f")
			subtitle = "Aos poucos, a rotina volta."
	_event_chip.text = label
	_event_chip.add_theme_color_override("font_color", color)
	_show_banner(label.to_upper(), subtitle, color)


func _show_banner(title: String, subtitle: String, color: Color) -> void:
	_banner_title.text = title
	_banner_title.add_theme_color_override("font_color", color)
	_banner_sub.text = subtitle
	_banner.visible = true
	_banner.modulate.a = 0.0
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.35)
	_banner_tween.tween_interval(3.6)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.7)
	_banner_tween.tween_callback(func(): _banner.visible = false)


func _on_creature_state(label: String) -> void:
	_creature_label.text = "Farfalho: %s" % label


func _on_sleep_started() -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 1.0, 0.9)


func _on_sleep_finished(_hours: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 0.0, 0.9)


func _refresh_inventory() -> void:
	for child in _inv_grid.get_children():
		child.queue_free()
	for entry in Inventory.summary():
		var data: Dictionary = entry["data"]
		var button := Button.new()
		button.text = "%s\nx%d" % [data.get("name", ""), int(entry["amount"])]
		button.custom_minimum_size = Vector2(172, 68)
		button.add_theme_font_size_override("font_size", 14)
		button.tooltip_text = str(data.get("desc", ""))
		var id := str(entry["id"])
		button.pressed.connect(func(): _use_item(id))
		_inv_grid.add_child(button)
	_inv_info.text = "Moedas: %d     Espaços: %d/%d" % [
		Inventory.count("coin"), Inventory.items.size(), Inventory.slots]


func _use_item(id: String) -> void:
	if Inventory.use(id):
		Audio.play("click", -16.0)
		_refresh_inventory()
	else:
		Bus.toast.emit("Este item não pode ser usado agora.", "warn")


func _toggle_panel(panel_name: String) -> void:
	if _open_panel == panel_name:
		_close_panels()
		return
	_close_panels()
	_open_panel = panel_name
	if panel_name == "inventory":
		_refresh_inventory()
		_inventory.visible = true
	elif panel_name == "pause":
		_pause.visible = true
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _close_panels() -> void:
	_inventory.visible = false
	_pause.visible = false
	_open_panel = ""
	get_tree().paused = false
	if _current_npc == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if _current_npc == "":
			_toggle_panel("inventory")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		if _current_npc != "":
			Bus.dialogue_choice.emit(_current_npc, "bye")
		else:
			_toggle_panel("pause")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("debug_overlay"):
		_debug.visible = not _debug.visible
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("debug_time"):
		WorldClock.speed = 1.0 if WorldClock.speed >= 12.0 else WorldClock.speed * 4.0
		Bus.toast.emit("Velocidade do tempo: %dx" % int(WorldClock.speed), "debug")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("debug_event"):
		Village.advance_stage()
		Bus.toast.emit("Evento avançado: %s" % Village.label(), "debug")
		get_viewport().set_input_as_handled()
		return
	if _current_npc != "" and event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key >= KEY_1 and key <= KEY_4:
			var index := key - KEY_1
			if index < _options.size():
				Bus.dialogue_choice.emit(_current_npc, str(_options[index].get("id", "")))
				get_viewport().set_input_as_handled()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _panel_style(bg := PANEL_BG, border := Color(0.85, 0.65, 0.35, 0.45)) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(12)
	return style


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(3)
	return style
