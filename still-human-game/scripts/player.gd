extends CharacterBody2D

@export_range(1.0, 600.0, 1.0) var move_speed: float = 220.0
@export_range(0.0, 32.0, 0.5) var aim_deadzone: float = 6.0

@onready var orientation: Node2D = $Orientation
@onready var flashlight: PointLight2D = $Orientation/Flashlight


func _physics_process(_delta: float) -> void:
	# get_vector limita a diagonal; move_and_slide já aplica o passo de física.
	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_direction * move_speed
	move_and_slide()


func _process(_delta: float) -> void:
	var aim_direction := get_global_mouse_position() - global_position
	# Perto do centro, preservamos a última direção para evitar tremores.
	if aim_direction.length_squared() > aim_deadzone * aim_deadzone:
		orientation.global_rotation = aim_direction.angle()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_flashlight"):
		flashlight.enabled = not flashlight.enabled
