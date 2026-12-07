extends CharacterBody2D

@export_range(1.0, 600.0, 1.0) var move_speed: float = 180.0
@export_range(0.0, 32.0, 0.5) var aim_deadzone: float = 6.0
@export var acceleration: float = 1600.0
@export var braking: float = 2200.0
@export_range(0.2, 1.0) var backward_speed: float = 0.58
@export_range(0.2, 1.0) var sideways_speed: float = 0.8

var controls_enabled: bool = true
var walk_phase: float = 0.0
var gait: String = "idle"
var previous_step: int = 0

@onready var orientation: Node2D = $Orientation
@onready var flashlight: PointLight2D = $Orientation/Flashlight
@onready var visual: Node2D = $Orientation/Visual
@onready var left_foot: Sprite2D = $Orientation/Feet/Left
@onready var right_foot: Sprite2D = $Orientation/Feet/Right
@onready var footsteps: AudioStreamPlayer2D = $Footsteps

func _ready() -> void:
	footsteps.bus = "Effects"
	footsteps.add_to_group("world_audio")

func _physics_process(delta: float) -> void:
	if not controls_enabled or get_node("/root/InventorySession").player_health <= 0:
		velocity = Vector2.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var facing := Vector2.RIGHT.rotated(orientation.global_rotation)
	var forward_amount := direction.dot(facing)
	var speed_factor := 1.0
	if not direction.is_zero_approx():
		# Recuar usa passos curtos; deslocamento lateral não imita corrida frontal.
		if forward_amount < -0.35:
			gait = "backward"
			speed_factor = backward_speed
		elif absf(forward_amount) <= 0.35:
			gait = "sideways"
			speed_factor = sideways_speed
		else:
			gait = "forward"
	else:
		gait = "idle"
	if $Combat.busy(): speed_factor *= 0.45
	velocity = velocity.move_toward(direction * move_speed * speed_factor, (braking if direction.is_zero_approx() else acceleration) * delta)
	move_and_slide()

func _process(delta: float) -> void:
	if controls_enabled and get_node("/root/InventorySession").player_health > 0:
		var aim_direction := get_global_mouse_position() - global_position
		if aim_direction.length_squared() > aim_deadzone * aim_deadzone:
			orientation.global_rotation = aim_direction.angle()
	var local_motion := velocity.rotated(-orientation.global_rotation)
	var moving: bool = controls_enabled and get_real_velocity().length() > 5.0 and get_node("/root/InventorySession").clock_blocks.is_empty()
	var blend := 1.0 - exp(-18.0 * delta)
	if moving:
		walk_phase += delta * (9.0 if gait == "backward" else 12.0)
		var stride := local_motion.normalized() * (5.0 if gait == "backward" else 8.0)
		left_foot.position = Vector2(7, -10) + stride * sin(walk_phase)
		right_foot.position = Vector2(7, 10) - stride * sin(walk_phase)
		visual.position = visual.position.lerp(local_motion.normalized() * 1.3 + Vector2(0, sin(walk_phase) * 0.6), blend)
		visual.rotation = lerp_angle(visual.rotation, sin(walk_phase) * (0.025 if gait == "backward" else 0.045), blend)
		var step := int(walk_phase / PI)
		if step != previous_step:
			previous_step = step
			footsteps.pitch_scale = 0.9 + randf() * 0.18
			footsteps.play()
	else:
		footsteps.stop()
		left_foot.position = left_foot.position.lerp(Vector2(5, -10), blend)
		right_foot.position = right_foot.position.lerp(Vector2(5, 10), blend)
		visual.position = visual.position.lerp(Vector2.ZERO, blend)
		visual.rotation = lerp_angle(visual.rotation, 0.0, blend)
		walk_phase = 0.0
		previous_step = 0

func _unhandled_input(event: InputEvent) -> void:
	if controls_enabled and event.is_action_pressed("toggle_flashlight"):
		flashlight.enabled = not flashlight.enabled
