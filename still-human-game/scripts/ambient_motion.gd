extends Node2D
@export var strength: float = 0.025
var elapsed: float = 0.0
var initial_rotation: float
func _ready() -> void:
	initial_rotation = rotation
	elapsed = position.x * 0.01
func _process(delta: float) -> void:
	elapsed += delta
	rotation = initial_rotation + sin(elapsed * 1.3) * strength
