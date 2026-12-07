extends Node

@export var player_path: NodePath
@export var hud_path: NodePath

var target: WorldInteractable
var panel_open: bool = false:
	set(value):
		panel_open = value
		get_node("/root/InventorySession").block_clock("modal", value)

@onready var player: CharacterBody2D = get_node(player_path)
@onready var hud: CanvasLayer = get_node(hud_path)


func _ready() -> void:
	hud.close_requested.connect(close_panel)


func _physics_process(_delta: float) -> void:
	if panel_open:
		return
	target = find_target()
	hud.show_target(target)


func find_target() -> WorldInteractable:
	var nearest: WorldInteractable = null
	var distance := INF
	for candidate: WorldInteractable in get_tree().get_nodes_in_group("interactables"):
		var candidate_distance := player.global_position.distance_to(candidate.global_position)
		if candidate_distance > candidate.interaction_radius or candidate_distance >= distance:
			continue
		var ray := PhysicsRayQueryParameters2D.create(player.global_position, candidate.global_position, 1, [player.get_rid()])
		var hit := player.get_world_2d().direct_space_state.intersect_ray(ray)
		# O corpo do próprio alvo pode ser atingido; paredes intermediárias não.
		if not hit.is_empty() and not candidate.is_ancestor_of(hit.collider) and hit.collider != candidate:
			continue
		nearest = candidate
		distance = candidate_distance
	return nearest


func _unhandled_input(event: InputEvent) -> void:
	if get_node("/root/InventorySession").player_health <= 0: return
	if player.get_node("Combat").busy(): return
	if panel_open:
		if event.is_action_pressed("ui_cancel"):
			close_panel()
		# E não fecha o painel, evitando usar o mesmo acionamento para duas ações.
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		target = find_target()
		if is_instance_valid(target):
			get_node("/root/Soundscape").play_ui()
			var story = get_tree().get_first_node_in_group("campaign")
			if story and story.try_interact(target):
				get_viewport().set_input_as_handled()
				return
			var text := target.interact()
			if not text.is_empty():
				panel_open = true
				player.controls_enabled = false
				hud.show_description(target.display_name, text)
		get_viewport().set_input_as_handled()


func close_panel() -> void:
	panel_open = false
	player.controls_enabled = true
	hud.hide_description()
