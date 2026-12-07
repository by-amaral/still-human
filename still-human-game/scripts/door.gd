extends WorldInteractable

@export var persistent_id: String = ""
@export var opening_time: float = 0.48
var is_open: bool = false
var is_moving: bool = false
var closing: bool = false
var motion: Tween

@onready var blocker: CollisionShape2D = $Body/CollisionShape2D
@onready var hinge: Node2D = $Hinge
@onready var creak: AudioStreamPlayer2D = $Creak

func _ready() -> void:
	super._ready()
	creak.bus = "Effects"
	creak.add_to_group("world_audio")
	if not persistent_id.is_empty():
		is_open = get_node("/root/InventorySession").doors.get(persistent_id, false)
		hinge.rotation = -PI / 2.0 if is_open else 0.0
		blocker.disabled = is_open

func prompt_text() -> String:
	if is_moving:
		return "Abrindo…" if not closing else "Fechando…"
	return "E · " + ("Fechar " if is_open else "Abrir ") + display_name

func doorway_occupied() -> bool:
	var clearance := RectangleShape2D.new()
	clearance.size = Vector2(112, 50)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = clearance
	query.transform = global_transform
	query.collision_mask = 6
	return not get_world_2d().direct_space_state.intersect_shape(query).is_empty()

func interact() -> String:
	if is_moving:
		return ""
	if is_open and doorway_occupied():
		return "Afaste-se um pouco do vão para fechar a porta."
	animate_door(not is_open)
	return ""

func _physics_process(_delta: float) -> void:
	# Quem entra durante o fechamento faz a folha recuar, sem colisão repentina.
	if closing and doorway_occupied():
		animate_door(true)

func animate_door(opening: bool) -> void:
	if motion and motion.is_valid():
		motion.kill()
	closing = not opening
	is_moving = true
	if not persistent_id.is_empty():
		# Durante uma transição de cena, uma folha em movimento é conservada aberta.
		get_node("/root/InventorySession").doors[persistent_id] = true
	creak.pitch_scale = 0.9 if opening else 0.8
	creak.play()
	motion = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_property(hinge, "rotation", -PI / 2.0 if opening else 0.0, opening_time)
	motion.finished.connect(func():
		if not opening and doorway_occupied():
			animate_door(true)
			return
		is_open = opening
		if not persistent_id.is_empty():
			get_node("/root/InventorySession").doors[persistent_id] = opening
		closing = false
		is_moving = false
		blocker.set_deferred("disabled", opening)
	)
