extends CanvasLayer

signal close_requested

var domestic_hint: Label
var page_tween: Tween
var current_target: Node2D
var toast: Label
var toast_tween: Tween
var notifications: Array[String] = []

@onready var prompt: Label = $Prompt
@onready var marker: Label = $TargetMarker
@onready var panel: PanelContainer = $Description
@onready var title_label: Label = $Description/Margin/Content/Title
@onready var body_label: Label = $Description/Margin/Content/Body
@onready var close_button: Button = $Description/Margin/Content/Close
@onready var location_label: Label = $Location
@onready var player: Node2D = get_parent().get_node("Actors/Player")


func _ready() -> void:
	add_to_group("game_hud")
	domestic_hint = Label.new()
	add_child(domestic_hint)
	domestic_hint.position = Vector2(24, 196)
	domestic_hint.add_theme_color_override("font_color", Color(0.9,0.83,0.65))
	domestic_hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	domestic_hint.add_theme_constant_override("shadow_offset_x",2)
	domestic_hint.add_theme_constant_override("shadow_offset_y",2)
	close_button.pressed.connect(func(): close_requested.emit())


func _process(_delta: float) -> void:
	if is_instance_valid(current_target) and not panel.visible:
		marker.position = current_target.get_global_transform_with_canvas().origin + Vector2(-6, -28)
	var point := player.global_position
	if get_node("/root/InventorySession").campaign.events.get("captured",false):
		location_label.text = "STILL HUMAN  /  CATIVEIRO"
	elif Rect2(192, 192, 768, 672).has_point(point):
		location_label.text = "STILL HUMAN  /  ABRIGO"
	elif Rect2(1472, 320, 576, 544).has_point(point):
		location_label.text = "STILL HUMAN  /  CASA VIZINHA"
	else:
		location_label.text = "STILL HUMAN  /  RUA RESIDENCIAL"


func show_target(value: WorldInteractable) -> void:
	current_target = value
	domestic_hint.text = ""
	if is_instance_valid(value) and value.get_script() == load("res://scripts/home_station.gd"):
		var state = get_node("/root/InventorySession")
		match value.kind:
			"cook": domestic_hint.text = "FOGÃO\n1 mantimento → 1 refeição\nDisponível: %d" % state.count("food")
			"eat": domestic_hint.text = "MESA\nRefeições: %d · Disposição: %d/100" % [state.count("meal"),state.energy]
			"bed": domestic_hint.text = "DESCANSO\n" + state.shelter_status() + " · E para conferir requisitos"
			"storage": domestic_hint.text = "ARMÁRIO\nPrateleiras e mantimentos organizados"
	prompt.visible = is_instance_valid(value)
	marker.visible = is_instance_valid(value)
	if is_instance_valid(value):
		prompt.text = value.prompt_text()


func show_description(title: String, text: String) -> void:
	show_target(null)
	title_label.text = title
	body_label.text = text
	panel.show()
	if page_tween and page_tween.is_valid():
		page_tween.kill()
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.96, 0.96)
	panel.modulate.a = 0.0
	page_tween = create_tween().set_parallel(true)
	page_tween.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	page_tween.tween_property(panel, "modulate:a", 1.0, 0.18)
	close_button.grab_focus()


func hide_description() -> void:
	panel.hide()
	close_button.release_focus()

func clear_feedback() -> void:
	notifications.clear()
	if toast_tween and toast_tween.is_valid(): toast_tween.kill()
	if is_instance_valid(toast): toast.queue_free()
	toast = null

func feedback(message: String) -> void:
	if message in notifications or (is_instance_valid(toast) and toast.text == message): return
	if notifications.size() >= 4: notifications.pop_front()
	notifications.append(message)
	if not is_instance_valid(toast): next_notification()

func next_notification() -> void:
	if notifications.is_empty(): return
	var message: String = notifications.pop_front()
	toast = Label.new()
	add_child(toast)
	toast.text = message
	toast.anchor_left = 1.0
	toast.anchor_right = 1.0
	toast.offset_left = -430
	toast.offset_right = -24
	toast.offset_top = 84
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toast.add_theme_color_override("font_color", Color(0.95,0.86,0.6))
	toast.add_theme_color_override("font_shadow_color", Color.BLACK)
	toast.add_theme_constant_override("shadow_offset_x",2)
	toast.add_theme_constant_override("shadow_offset_y",2)
	toast_tween = create_tween()
	toast_tween.tween_interval(3.0)
	toast_tween.tween_property(toast,"modulate:a",0.0,0.4)
	toast_tween.tween_callback(func():
		if is_instance_valid(toast): toast.queue_free()
		toast = null
		next_notification()
	)
