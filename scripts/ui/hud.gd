class_name Hud
extends CanvasLayer
## Player-facing information: inventory, creature card, objectives, prompts,
## toasts, build picker and help. Built in code so layout and theme stay in one
## place and scale with the anchored viewport.

signal building_chosen(building_id: String)

const CARD_WIDTH := 268.0

var _root: Control
var _chips: Dictionary = {}
var _chip_flash: Dictionary = {}

var _creature_card: PanelContainer
var _portrait: TextureRect
var _creature_name: Label
var _creature_sub: Label
var _creature_state: Label
var _creature_trait: Label
var _creature_vigor: ProgressBar
var _creature_vigor_value: Label
var _creature_task: Label
var _creature_task_bar: ProgressBar

var _objective_header: Label
var _objective_title: Label
var _objective_progress: Label
var _objective_hint: Label

var _prompt_card: PanelContainer
var _prompt_label: Label
var _prompt_key: Label
var _toasts: ToastLayer
var _banner: Label
var _build_menu: BuildMenu
var _help_card: PanelContainer
var _placement_banner: PanelContainer

var _player: Player
var _world: Node2D
var _target: Interactable
var _placement_active := false
var _help_visible := false
var _poll := 0.0
var _banner_tween: Tween
var _displayed: Creature


func _ready() -> void:
	layer = 10
	_build()
	Inventory.changed.connect(_on_inventory_changed)
	Inventory.gained.connect(_on_inventory_gained)
	Bus.toast.connect(_on_toast)
	Bus.region_changed.connect(_on_region_changed)
	Bus.placement_changed.connect(set_placement_active)
	Bus.creature_recruited.connect(_on_creature_recruited)
	Objectives.step_changed.connect(_on_step_changed)
	_refresh_all()


func bind(player: Player, world: Node2D) -> void:
	_player = player
	_world = world
	if _player:
		_player.interaction_target_changed.connect(_on_target_changed)
	_refresh_all()


# ---------------------------------------------------------------------------
# Layout
# ---------------------------------------------------------------------------

func _build() -> void:
	_root = Control.new()
	_root.name = "HudRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiTheme.build_theme()
	add_child(_root)

	_build_resource_bar()
	_build_creature_card()
	_build_objective_card()
	_build_prompt()
	_build_toasts()
	_build_banner()
	_build_controls_hint()
	_build_build_menu()
	_build_help()
	_build_placement_banner()


## Hidden controls are never sorted by the parent, so their zero-size rect must
## be recalculated the first time they are revealed.
func _reveal(control: Control, shown: bool) -> void:
	control.visible = shown
	if shown:
		control.reset_size()


func _place(control: Control, ax: float, ay: float, grow_h: int, grow_v: int, ox: float, oy: float) -> void:
	control.anchor_left = ax
	control.anchor_right = ax
	control.anchor_top = ay
	control.anchor_bottom = ay
	control.offset_left = ox
	control.offset_right = ox
	control.offset_top = oy
	control.offset_bottom = oy
	control.grow_horizontal = grow_h as Control.GrowDirection
	control.grow_vertical = grow_v as Control.GrowDirection


func _build_resource_bar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for item in Registry.ITEMS:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UiTheme.panel(UiTheme.PANEL, 4, 8))
		chip.tooltip_text = "%s\n%s" % [item.display_name, item.description]
		chip.mouse_filter = Control.MOUSE_FILTER_PASS

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var icon := TextureRect.new()
		icon.texture = item.icon
		icon.custom_minimum_size = Vector2(18, 18)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var count := UiTheme.make_label("0", 14, UiTheme.TEXT)
		count.custom_minimum_size.x = 18

		row.add_child(icon)
		row.add_child(count)
		chip.add_child(row)
		bar.add_child(chip)
		_chips[item.id] = chip
		_chip_flash[item.id] = count

	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 6)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(bar)
	var label := UiTheme.make_label("Suprimentos", 10, Color(UiTheme.TEXT_DIM, 0.9))
	holder.add_child(label)
	_root.add_child(holder)
	_place(holder, 0.0, 0.0, Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_END, 16, 14)


func _build_creature_card() -> void:
	_creature_card = UiTheme.card(CARD_WIDTH)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	_creature_card.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 9)

	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(44, 44)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	_creature_name = UiTheme.make_label("Pingo", 17, UiTheme.TEXT)
	_creature_sub = UiTheme.make_label("Farfalho", 11, UiTheme.TEXT_DIM)
	titles.add_child(_creature_name)
	titles.add_child(_creature_sub)

	header.add_child(_portrait)
	header.add_child(titles)
	box.add_child(header)
	box.add_child(UiTheme.hsep())

	_creature_state = UiTheme.make_label("Seguindo você", 12, UiTheme.COOL)
	box.add_child(_creature_state)

	var vigor_row := HBoxContainer.new()
	vigor_row.add_child(UiTheme.make_label("Vigor", 11, UiTheme.TEXT_DIM))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vigor_row.add_child(spacer)
	_creature_vigor_value = UiTheme.make_label("100%", 11, UiTheme.TEXT_DIM)
	vigor_row.add_child(_creature_vigor_value)
	box.add_child(vigor_row)

	_creature_vigor = UiTheme.bar(5, UiTheme.ACCENT)
	box.add_child(_creature_vigor)

	_creature_task = UiTheme.make_wrapped("Sem tarefa", 12, UiTheme.TEXT_DIM, CARD_WIDTH - 26.0)
	box.add_child(_creature_task)
	_creature_task_bar = UiTheme.bar(3, UiTheme.COOL)
	_creature_task_bar.visible = false
	box.add_child(_creature_task_bar)

	_creature_trait = UiTheme.make_wrapped("", 11, Color(UiTheme.TEXT_DIM, 0.9), CARD_WIDTH - 26.0)
	box.add_child(_creature_trait)
	if _creature_trait.text == "":
		_creature_trait.text = " "

	_root.add_child(_creature_card)
	_place(_creature_card, 1.0, 0.0, Control.GROW_DIRECTION_BEGIN, Control.GROW_DIRECTION_END, -16, 14)
	_creature_card.visible = false


func _build_objective_card() -> void:
	var card := UiTheme.card(300)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	card.add_child(box)

	var header := HBoxContainer.new()
	_objective_header = UiTheme.make_label("OBJETIVO", 10, UiTheme.ACCENT)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var steps := UiTheme.make_label("1/7", 10, UiTheme.TEXT_DIM)
	steps.name = "Steps"
	header.add_child(_objective_header)
	header.add_child(spacer)
	header.add_child(steps)
	box.add_child(header)
	box.add_child(UiTheme.hsep())

	_objective_title = UiTheme.make_wrapped("", 15, UiTheme.TEXT, 272.0)
	box.add_child(_objective_title)
	_objective_progress = UiTheme.make_label("", 12, UiTheme.ACCENT)
	box.add_child(_objective_progress)
	_objective_hint = UiTheme.make_wrapped("", 12, UiTheme.TEXT_DIM, 272.0)
	box.add_child(_objective_hint)

	_root.add_child(card)
	_place(card, 0.0, 1.0, Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_BEGIN, 16, -16)


func _build_prompt() -> void:
	_prompt_card = UiTheme.card()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_prompt_key = UiTheme.make_label("[E]", 13, UiTheme.ACCENT)
	_prompt_key.custom_minimum_size.x = 28
	_prompt_label = UiTheme.make_label("", 14, UiTheme.TEXT)
	row.add_child(_prompt_key)
	row.add_child(_prompt_label)
	_prompt_card.add_child(row)
	_root.add_child(_prompt_card)
	_place(_prompt_card, 0.5, 1.0, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN, 0, -18)
	_prompt_card.visible = false


func _build_toasts() -> void:
	_toasts = ToastLayer.new()
	_toasts.custom_minimum_size.x = 620.0
	_root.add_child(_toasts)
	_place(_toasts, 0.5, 1.0, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN, 0, -62)


func _build_banner() -> void:
	_banner = UiTheme.make_label("", UiTheme.SIZE_BANNER, UiTheme.TEXT_DIM)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.custom_minimum_size.x = 820.0
	_banner.modulate.a = 0.0
	_root.add_child(_banner)
	_place(_banner, 0.5, 0.0, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_END, 0, 16)


func _build_controls_hint() -> void:
	var label := UiTheme.make_label("WASD mover    E interagir    B construir    H ajuda", 11, Color(UiTheme.TEXT_DIM, 0.85))
	_root.add_child(label)
	_place(label, 1.0, 1.0, Control.GROW_DIRECTION_BEGIN, Control.GROW_DIRECTION_BEGIN, -16, -14)


func _build_build_menu() -> void:
	_build_menu = BuildMenu.new()
	_build_menu.chosen.connect(_on_building_chosen)
	_root.add_child(_build_menu)
	_place(_build_menu, 0.5, 1.0, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN, 0, -18)


func _build_help() -> void:
	_help_card = UiTheme.card(560)
	_help_card.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_help_card.add_child(box)

	var title := UiTheme.make_label("FAUNSTED", 22, UiTheme.TEXT)
	var subtitle := UiTheme.make_label("Protótipo 0.1  ·  colônia de criaturas", 12, UiTheme.TEXT_DIM)
	box.add_child(title)
	box.add_child(subtitle)
	box.add_child(UiTheme.hsep())

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 5)
	var rows := [
		["WASD / setas", "andar em oito direções"],
		["E", "interagir, coletar, oferecer fruta, atribuir tarefa"],
		["B", "abrir a construção"],
		["Esc", "cancelar a construção atual"],
		["H", "abrir ou fechar esta ajuda"],
	]
	for row in rows:
		grid.add_child(UiTheme.make_label(row[0], 12, UiTheme.ACCENT))
		grid.add_child(UiTheme.make_label(row[1], 12, UiTheme.TEXT))
	box.add_child(grid)
	box.add_child(UiTheme.hsep())

	var body := UiTheme.make_wrapped(
		"Você acorda no Acampamento de Orvalho. Colete madeira, pedra e frutas, encontre o Farfalho no Bosque de Musgo (a leste) e conquiste sua confiança oferecendo frutas. Com ele ao lado, construa uma bancada e atribua a tarefa: a criatura trabalha, descansa e produz sozinha.",
		12, UiTheme.TEXT_DIM, 520.0)
	box.add_child(body)
	box.add_child(UiTheme.make_label("H ou Esc para fechar", 11, Color(UiTheme.TEXT_DIM, 0.8)))

	_root.add_child(_help_card)
	_place(_help_card, 0.5, 0.5, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BOTH, 0, 0)


func _build_placement_banner() -> void:
	_placement_banner = UiTheme.card()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var title := UiTheme.make_label("POSICIONANDO", 10, UiTheme.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint := UiTheme.make_label("Clique ou E para construir   ·   Esc cancela", 13, UiTheme.TEXT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(hint)
	_placement_banner.add_child(box)
	_placement_banner.visible = false
	_root.add_child(_placement_banner)
	_place(_placement_banner, 0.5, 0.0, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_END, 0, 58)


# ---------------------------------------------------------------------------
# Refresh
# ---------------------------------------------------------------------------

func _refresh_all() -> void:
	for id in _chips.keys():
		_chip_flash[id].text = str(Inventory.count(id))
	_refresh_objectives()
	_refresh_creature_card()
	_refresh_prompt()


func _on_inventory_changed(item_id: String, total: int) -> void:
	if _chip_flash.has(item_id):
		_chip_flash[item_id].text = str(total)
	if _build_menu and _build_menu.visible:
		_build_menu.refresh()


func _on_inventory_gained(item_id: String, amount: int) -> void:
	var chip: Control = _chips.get(item_id)
	if chip == null:
		return
	var tween := chip.create_tween()
	chip.modulate = Color(1.45, 1.4, 1.25, 1.0)
	tween.tween_property(chip, "modulate", Color(1, 1, 1, 1), 0.4)

	var float_label := UiTheme.make_label("+%d" % amount, 12, UiTheme.ACCENT)
	float_label.position = chip.global_position + Vector2(chip.size.x - 12, -14)
	_root.add_child(float_label)
	var t := float_label.create_tween()
	t.set_parallel(true)
	t.tween_property(float_label, "position:y", float_label.position.y - 16.0, 0.7)
	t.tween_property(float_label, "modulate:a", 0.0, 0.7).set_delay(0.2)
	t.chain().tween_callback(float_label.queue_free)


func _on_target_changed(target: Interactable) -> void:
	_target = target
	_refresh_prompt()


func _refresh_prompt() -> void:
	if _placement_active or _help_visible or _build_menu.visible:
		_prompt_card.visible = false
		return
	if _target != null and is_instance_valid(_target) and _target.is_interactable():
		_prompt_label.text = _target.get_prompt()
		_reveal(_prompt_card, true)
	else:
		_prompt_card.visible = false


func _on_toast(text: String, kind: String) -> void:
	_toasts.push(text, kind)


func _on_region_changed(region_name: String) -> void:
	_banner.text = region_name
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner.modulate.a = 0.0
	_banner_tween = _banner.create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.5)
	_banner_tween.tween_interval(2.4)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.8)


func _on_creature_recruited(_creature: Node) -> void:
	_refresh_creature_card()


func _on_step_changed(_index: int) -> void:
	_refresh_objectives()


func _refresh_objectives() -> void:
	var step := Objectives.current_step()
	var steps_label: Label = _root.find_child("Steps", true, false)
	if steps_label:
		steps_label.text = "%d/%d" % [min(Objectives.step_index() + 1, Objectives.total_steps()), Objectives.total_steps()]
	if step.is_empty():
		_objective_header.text = "COLÔNIA"
		_objective_title.text = "A colônia está viva"
		_objective_progress.text = "%d/%d" % [Objectives.total_steps(), Objectives.total_steps()]
		_objective_hint.text = "Continue explorando. Um Ninho de Musgo (B) faz as criaturas descansarem melhor."
		return
	_objective_header.text = "OBJETIVO"
	_objective_title.text = step["title"]
	var progress: Callable = step["progress"]
	_objective_progress.text = progress.call()
	_objective_hint.text = step["hint"]


func _refresh_creature_card() -> void:
	var target := _pick_creature()
	if target == null:
		_creature_card.visible = false
		_displayed = null
		return
	_displayed = target
	_reveal(_creature_card, true)
	_portrait.texture = target.species.body_texture
	_creature_name.text = target.creature_name
	var trait_name := target.personality.display_name if target.personality else "—"
	_creature_sub.text = "%s  ·  %s%s" % [target.species.display_name, trait_name, "" if target.recruited else "  ·  selvagem"]

	if target.recruited:
		_creature_state.text = target.state_label()
		_creature_state.add_theme_color_override("font_color", UiTheme.COOL)
	else:
		_creature_state.text = "Vínculo %d/%d" % [target.trust, target.trust_required]
		_creature_state.add_theme_color_override("font_color", UiTheme.ACCENT)

	_creature_vigor.value = target.vigor * 100.0
	_creature_vigor_value.text = "%d%%" % int(round(target.vigor * 100.0))

	var task_text := "Sem tarefa"
	var task_ratio := -1.0
	var task_color := UiTheme.TEXT_DIM
	if target.assignment != null and target.assignment.data != null and target.assignment.data.recipe != null:
		var building = target.assignment
		var recipe: RecipeData = building.data.recipe
		task_color = UiTheme.ACCENT
		if building.job_active:
			task_text = "Trabalhando: %s — %d%%" % [recipe.display_name, int(building.progress_ratio() * 100.0)]
			task_ratio = building.progress_ratio()
		else:
			task_text = "%s: aguardando recursos" % recipe.display_name
	_creature_task.text = task_text
	_creature_task.add_theme_color_override("font_color", task_color)
	_creature_task_bar.visible = task_ratio >= 0.0
	if task_ratio >= 0.0:
		_creature_task_bar.value = task_ratio * 100.0

	if target.personality:
		_creature_trait.text = target.personality.description
	else:
		_creature_trait.text = target.species.description
	_creature_card.reset_size()


func _pick_creature() -> Creature:
	var companion := get_tree().get_first_node_in_group("companion")
	if companion != null:
		return companion
	if _player == null:
		return null
	var best: Creature = null
	var best_distance := 210.0
	for node in get_tree().get_nodes_in_group("creature"):
		var distance: float = _player.global_position.distance_to(node.global_position)
		if distance < best_distance:
			best_distance = distance
			best = node
	return best


func _process(delta: float) -> void:
	_poll += delta
	if _poll < 0.16:
		return
	_poll = 0.0
	_refresh_prompt()
	_refresh_creature_card()
	var step := Objectives.current_step()
	if not step.is_empty():
		var progress: Callable = step["progress"]
		_objective_progress.text = progress.call()


# ---------------------------------------------------------------------------
# Input
# ---------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_help"):
		_toggle_help()
		get_viewport().set_input_as_handled()
		return
	if _placement_active:
		return
	if event.is_action_pressed("build_menu"):
		_toggle_build_menu()
		get_viewport().set_input_as_handled()
		return
	if _help_visible and event.is_action_pressed("cancel"):
		_toggle_help()
		get_viewport().set_input_as_handled()
		return
	if _build_menu.visible:
		if event.is_action_pressed("cancel"):
			_build_menu.visible = false
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("select_one"):
			_build_menu.choose(0)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("select_two"):
			_build_menu.choose(1)
			get_viewport().set_input_as_handled()


func _toggle_build_menu() -> void:
	if _build_menu.visible:
		_build_menu.visible = false
		return
	_build_menu.refresh()
	_reveal(_build_menu, true)
	_prompt_card.visible = false
	_refresh_prompt()


func _toggle_help() -> void:
	_help_visible = not _help_visible
	_reveal(_help_card, _help_visible)
	if _help_visible:
		_build_menu.visible = false
		_prompt_card.visible = false


func _on_building_chosen(building_id: String) -> void:
	_build_menu.visible = false
	building_chosen.emit(building_id)


func set_placement_active(active: bool) -> void:
	_placement_active = active
	_reveal(_placement_banner, active)
	if active:
		_build_menu.visible = false
		_prompt_card.visible = false


func close_build_menu() -> void:
	_build_menu.visible = false
