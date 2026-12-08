extends Node
@export var day_color: Color = Color(0.84,0.88,0.94)
@export var dusk_color: Color = Color(0.59,0.55,0.54)
@export var night_color: Color = Color(0.30,0.37,0.50)
@export var shelter_bounds: Rect2 = Rect2(216,216,720,624)
@export var wake_position: Vector2 = Vector2(780,430)
var clock_label: Label
var status_label: Label
var dialog: PanelContainer
var message: Label
var confirm: Button
var cancel: Button
var fade: ColorRect
var mode: String = ""
var interior_lights: Array[PointLight2D] = []
@onready var state = get_node("/root/InventorySession")
@onready var world = get_parent()
@onready var player = world.get_node("Actors/Player")
@onready var door = world.get_node("Actors/ShelterDoor")
@onready var manager = world.get_node("Interaction")
@onready var hud = world.get_node("HUD")
@onready var ambient: CanvasModulate = world.get_node("Ambient")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("day_cycle")
	state.active_world = world
	state.block_clock("modal", false)
	state.block_clock("rest", false)
	build_ui()
	add_interior_light(Vector2(576,528),768,672)
	add_interior_light(Vector2(1760,592),576,544)
	state.clock_changed.connect(update_clock)
	state.shelter_changed.connect(update_status)
	state.changed.connect(update_protection)
	state.time_notice.connect(hud.feedback)
	update_protection()
	update_clock()
	apply_light()

func _exit_tree() -> void:
	if is_instance_valid(state) and state.active_world == world:
		state.active_world = null
		state.resting = false
		if mode == "pause":
			get_tree().paused = false
			state.block_clock("pause", false)
		state.block_clock("modal", false)
		state.block_clock("rest", false)

func build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	clock_label = Label.new()
	layer.add_child(clock_label)
	clock_label.anchor_left = 1.0
	clock_label.anchor_right = 1.0
	clock_label.offset_left = -380
	clock_label.offset_right = -24
	clock_label.offset_top = 20
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.add_theme_color_override("font_shadow_color",Color.BLACK)
	clock_label.add_theme_constant_override("shadow_offset_x",2)
	clock_label.add_theme_constant_override("shadow_offset_y",2)
	status_label = Label.new()
	layer.add_child(status_label)
	status_label.anchor_left = 1
	status_label.anchor_right = 1
	status_label.offset_left = -380
	status_label.offset_right = -24
	status_label.offset_top = 48
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.add_theme_color_override("font_color",Color(0.85,0.79,0.61))
	status_label.add_theme_color_override("font_shadow_color",Color.BLACK)
	status_label.add_theme_constant_override("shadow_offset_x",2)
	status_label.add_theme_constant_override("shadow_offset_y",2)
	dialog = PanelContainer.new()
	layer.add_child(dialog)
	dialog.anchor_left = 0.25
	dialog.anchor_right = 0.75
	dialog.anchor_top = 0.30
	dialog.anchor_bottom = 0.65
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10,0.12,0.11,0.98)
	style.border_color = Color(0.5,0.46,0.34)
	style.set_border_width_all(1)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	dialog.add_theme_stylebox_override("panel",style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",16)
	dialog.add_child(content)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(message)
	confirm = Button.new()
	confirm.text = "Descansar até as 06h"
	confirm.pressed.connect(confirm_rest)
	content.add_child(confirm)
	cancel = Button.new()
	cancel.text = "Cancelar · Esc"
	cancel.pressed.connect(close_dialog)
	content.add_child(cancel)
	dialog.hide()
	fade = ColorRect.new()
	layer.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0.025,0.03,0.04,0)
	fade.hide()

func add_interior_light(position: Vector2, width: int, height: int) -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0,0.65,1])
	gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.8),Color(1,1,1,0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = width
	texture.height = height
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5,0.5)
	texture.fill_to = Vector2(1,0.5)
	var light := PointLight2D.new()
	light.position = position
	light.texture = texture
	light.color = Color(0.83,0.80,0.68)
	world.get_node("Lights").add_child(light)
	interior_lights.append(light)

func light_color(at_hour: float) -> Color:
	if at_hour < state.dawn_hour or at_hour >= state.night_hour: return night_color
	if at_hour < state.day_hour: return night_color.lerp(day_color,(at_hour-state.dawn_hour)/(state.day_hour-state.dawn_hour))
	if at_hour < state.dusk_hour: return day_color
	var blend: float = (at_hour-state.dusk_hour)/(state.night_hour-state.dusk_hour)
	return day_color.lerp(dusk_color,blend*2.0) if blend < 0.5 else dusk_color.lerp(night_color,(blend-0.5)*2.0)

func apply_light() -> void:
	if state.campaign.events.get("captured",false):
		ambient.color = Color(0.24,0.29,0.31)
		return
	ambient.color = light_color(state.hour())
	var darkness := 1.0 - ambient.color.r
	for light in interior_lights: light.energy = darkness * 0.65

func _process(_delta: float) -> void:
	update_protection()
	apply_light()

func update_clock() -> void:
	clock_label.text = state.time_text()

func update_status(value: String) -> void:
	status_label.text = value if state.inside_shelter else ""

func update_protection() -> void:
	state.refresh_shelter(shelter_bounds.has_point(player.global_position), not door.is_open and not door.is_moving)
	if status_label and status_label.text.is_empty() and state.inside_shelter: update_status(state.shelter_status())

func request_rest() -> void:
	if state.resting or manager.panel_open or get_tree().paused: return
	update_protection()
	var pending: Array[String] = state.rest_requirements()
	mode = "rest"
	message.text = "Descansar até as 06h?" if pending.is_empty() else "PREPARAR O ABRIGO\n\n" + "\n".join(pending)
	confirm.visible = pending.is_empty()
	cancel.text = "Cancelar · Esc" if pending.is_empty() else "Voltar · Esc"
	manager.panel_open = true
	player.controls_enabled = false
	hud.show_target(null)
	dialog.show()
	cancel.grab_focus()

func close_dialog() -> void:
	if state.resting: return
	dialog.hide()
	if mode == "pause":
		get_tree().paused = false
		state.block_clock("pause", false)
	mode = ""
	manager.panel_open = false
	player.controls_enabled = true

func confirm_rest() -> void:
	if state.resting or mode != "rest" or not dialog.visible: return
	update_protection()
	var pending: Array[String] = state.rest_requirements()
	if not pending.is_empty():
		message.text = "\n".join(pending)
		confirm.hide()
		return
	state.resting = true
	state.block_clock("rest", true)
	state.rest_started.emit()
	dialog.hide()
	fade.show()
	var tween := create_tween()
	tween.tween_property(fade,"color:a",1.0,0.4)
	await tween.finished
	state.skip_to_morning()
	player.global_position = wake_position
	player.velocity = Vector2.ZERO
	player.get_node("Camera2D").reset_smoothing()
	apply_light()
	update_protection()
	await get_tree().create_timer(0.15).timeout
	tween = create_tween()
	tween.tween_property(fade,"color:a",0.0,0.4)
	await tween.finished
	fade.hide()
	state.resting = false
	state.block_clock("rest", false)
	close_dialog()
	state.rest_finished.emit()
	hud.feedback(state.time_text())

func _input(event: InputEvent) -> void:
	if state.resting:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and dialog.visible:
		close_dialog()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if dialog.visible:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and not manager.panel_open:
		get_node("/root/GameFlow").open_pause()
		get_viewport().set_input_as_handled()
	if OS.is_debug_build() and not manager.panel_open and event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_F6: state.debug_speed = 30.0 if state.debug_speed == 1.0 else 1.0
			KEY_F7: state.debug_jump(state.dusk_hour - 1.0/60.0)
			KEY_F8: state.debug_jump(state.night_hour - 1.0/60.0)
			KEY_F9: state.debug_jump(23.0 + 59.0/60.0)
			KEY_F10: state.debug_jump(state.dawn_hour - 1.0/60.0)

func advance_safely_to(target_hour: float) -> void:
	# Chamado somente após a confirmação e revalidação do diretor, sob bloqueio narrativo.
	for enemy in get_tree().get_nodes_in_group("night_enemies"):
		world.get_node("CombatWorld").retire(enemy)
	var target: float = floor(state.elapsed_minutes/1440.0)*1440.0+target_hour*60.0
	if target <= state.elapsed_minutes: target += 1440.0
	state.advance_minutes(target-state.elapsed_minutes,"shelter_wait")
	apply_light()
	update_clock()
