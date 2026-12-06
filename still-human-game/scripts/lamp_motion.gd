extends PointLight2D
var elapsed: float = 0.0
var base_energy: float
func _ready() -> void:
	base_energy = energy
	elapsed = position.x
func _process(delta: float) -> void:
	elapsed += delta
	energy = base_energy * (1.0 + sin(elapsed * 2.1) * 0.035 + sin(elapsed * 5.7) * 0.012)
