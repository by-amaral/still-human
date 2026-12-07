extends Node2D
@export var damage: int = 25
@export var reach: float = 66.0
@export var half_arc: float = 0.8
@export var preparation: float = 0.16
@export var active_time: float = 0.13
@export var recovery: float = 0.32
@export var invulnerability: float = 0.7
var stage: String = "idle"
var timer: float = 0.0
var locked_direction := Vector2.RIGHT
var hit_targets: Array[int] = []
var immune_time: float = 0.0
var hurt_time: float = 0.0
@onready var player = get_parent()
@onready var session = get_node("/root/InventorySession")

func manager() -> Node:
	return get_tree().get_first_node_in_group("combat_world")
func busy() -> bool: return stage != "idle"
func start_attack() -> bool:
	var world = manager()
	if busy() or not world or world.frozen() or not player.controls_enabled or not get_node("/root/GameFlow").attack_input_allowed(): return false
	locked_direction = Vector2.RIGHT.rotated(player.orientation.global_rotation)
	get_node("/root/Soundscape").play_effect("swing",player.global_position)
	stage = "windup"
	timer = preparation
	hit_targets.clear()
	return true
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if start_attack(): get_viewport().set_input_as_handled()
func _physics_process(delta: float) -> void:
	var world = manager()
	if not world or world.frozen(): return
	immune_time = maxf(0,immune_time-delta)
	hurt_time = maxf(0,hurt_time-delta)
	player.visual.modulate = Color(1,0.65,0.55) if hurt_time > 0 and not get_node("/root/Soundscape").settings.reduce_flashes else Color.WHITE
	if stage != "idle":
		timer -= delta
		if stage == "active":
			for enemy in get_tree().get_nodes_in_group("night_enemies"):
				if enemy.get_instance_id() in hit_targets or enemy.health <= 0: continue
				var offset: Vector2 = enemy.global_position-player.global_position
				if offset.length() <= reach and locked_direction.dot(offset.normalized()) >= cos(half_arc) and world.clear_line(player.global_position,enemy.global_position):
					hit_targets.append(enemy.get_instance_id())
					enemy.take_damage(damage,locked_direction)
					get_node("/root/Soundscape").play_effect("impact",enemy.global_position)
		if timer <= 0:
			match stage:
				"windup": stage = "active"; timer = active_time
				"active": stage = "recovery"; timer = recovery
				"recovery": stage = "idle"
	queue_redraw()
func take_damage(amount: int, direction: Vector2) -> bool:
	var world = manager()
	if not world or world.frozen() or immune_time > 0 or session.player_health <= 0: return false
	get_node("/root/Soundscape").play_effect("hurt",player.global_position)
	session.player_health = maxi(0,session.player_health-amount)
	immune_time = invulnerability
	hurt_time = 0.2
	player.move_and_collide(direction.normalized()*7.0)
	if session.player_health == 0:
		stage = "idle"
		player.velocity = Vector2.ZERO
		player.controls_enabled = false
		world.show_defeat()
	queue_redraw()
	return true
func _draw() -> void:
	if session.player_health <= 0: return
	var angle: float = locked_direction.angle() if busy() else player.orientation.global_rotation
	var sweep: float = -half_arc
	if stage == "active": sweep = lerpf(-half_arc,half_arc,1.0-timer/active_time)
	elif stage == "recovery": sweep = half_arc
	var tip := Vector2.RIGHT.rotated(angle+sweep)
	draw_line(tip*16,tip*52,Color(0.27,0.20,0.12),7,true)
	draw_line(tip*19,tip*49,Color(0.62,0.51,0.33),3,true)
	if stage == "active": draw_arc(Vector2.ZERO,reach,angle-half_arc,angle+half_arc,20,Color(0.82,0.76,0.59,0.4),2,true)
