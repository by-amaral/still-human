extends CharacterBody2D
@export var max_health: int = 60
@export var damage: int = 20
@export var speed: float = 122.0
@export var detection_radius: float = 330.0
@export var attack_range: float = 43.0
@export var windup_time: float = 0.65
@export var recovery_time: float = 0.85
@export var search_time: float = 3.0
var health: int = 60
var enemy_id: String
var home := Vector2.ZERO
var state: String = "idle"
var timer: float = 0.0
var lost_time: float = 0.0
var path_timer: float = 0.0
var destination := Vector2.ZERO
var path: PackedVector2Array = []
var strike_direction := Vector2.RIGHT
var hurt_time: float = 0.0
var retreat_time: float = 0.0
var world: Node
@onready var art: Node2D = $Art
func _ready() -> void:
	add_to_group("night_enemies")
	world = get_tree().get_first_node_in_group("combat_world")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
func sees_player() -> bool:
	return global_position.distance_to(world.player.global_position) <= detection_radius and world.clear_line(global_position,world.player.global_position)
func can_hit() -> bool:
	var offset: Vector2 = world.player.global_position-global_position
	return world.session.player_health > 0 and offset.length() <= attack_range and strike_direction.dot(offset.normalized()) > 0.3 and world.clear_line(global_position,world.player.global_position)
func _physics_process(delta: float) -> void:
	if not world or world.frozen(): return
	if health <= 0 or state == "departed":
		timer -= delta
		art.modulate.a = maxf(0,timer/0.5)
		if timer <= 0: queue_free()
		return
	hurt_time = maxf(0,hurt_time-delta)
	art.modulate = Color(1,0.65,0.6) if hurt_time > 0 and not get_node("/root/Soundscape").settings.reduce_flashes else Color.WHITE
	velocity = Vector2.ZERO
	if state == "retreat":
		retreat_time += delta
		follow_path(home,delta)
		if global_position.distance_to(home)<30 or retreat_time>10:
			world.retire(self)
			return
	elif state in ["windup","active","recovery","stagger"]:
		timer -= delta
		if timer <= 0:
			if state == "windup":
				# O acerto é reavaliado depois da preparação, nunca pelo raio inicial.
				if can_hit(): world.player.get_node("Combat").take_damage(damage,strike_direction)
				state = "active"
				timer = 0.12
			elif state == "active":
				state = "recovery"
				timer = recovery_time
			else: state = "chase"
	else:
		if sees_player():
			destination = world.player.global_position
			lost_time = 0
			state = "chase"
		else:
			lost_time += delta
			if lost_time > search_time:
				state = "idle"
				path.clear()
		if state == "chase":
			if sees_player() and global_position.distance_to(destination)<attack_range-3:
				strike_direction = (destination-global_position).normalized()
				state = "windup"
				timer = windup_time
			else: follow_path(destination,delta)
	if velocity.length()>1: art.rotation = lerp_angle(art.rotation,velocity.angle(),0.15)
	if state == "windup":
		art.rotation = strike_direction.angle()
		art.position = -strike_direction*(1.0-timer/windup_time)*5
	else: art.position = art.position.lerp(Vector2.ZERO,0.2)
	move_and_slide()
	world.remember(self)
	queue_redraw()
func follow_path(target: Vector2, delta: float) -> void:
	path_timer -= delta
	if path_timer <= 0:
		path = world.find_path(global_position,target)
		path_timer = 0.45
	while not path.is_empty() and global_position.distance_to(path[0]) < 10: path.remove_at(0)
	if not path.is_empty(): velocity = (path[0]-global_position).normalized()*speed
func take_damage(amount: int, direction: Vector2) -> void:
	if health <= 0 or world.frozen(): return
	health = maxi(0,health-amount)
	hurt_time = 0.2
	move_and_collide(direction.normalized()*10)
	if health == 0:
		state = "dead"
		timer = 0.5
		collision_layer = 0
		collision_mask = 0
		$CollisionShape2D.set_deferred("disabled",true)
	else:
		state = "stagger"
		timer = 0.18
	world.remember(self)
func retreat() -> void:
	if health <= 0: return
	state = "retreat"
	path.clear()
	path_timer = 0
func _draw() -> void:
	if health <= 0: return
	if health < max_health or state == "windup":
		draw_rect(Rect2(-20,-34,40,3),Color(0.12,0.12,0.1))
		draw_rect(Rect2(-20,-34,40*float(health)/max_health,3),Color(0.6,0.45,0.31))
	if state == "windup": draw_arc(Vector2.ZERO,attack_range,strike_direction.angle()-0.8,strike_direction.angle()+0.8,16,Color(0.77,0.48,0.29,0.7),2,true)
