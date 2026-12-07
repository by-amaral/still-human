extends WorldInteractable
@export var window_id: String = "shelter_north_window"
@export var repair_cost: int = 3
@onready var inventory = get_node("/root/InventorySession")
func _ready() -> void:
	super._ready()
	inventory.changed.connect(refresh)
	refresh()
func refresh() -> void:
	$Art.modulate = Color.WHITE if inventory.repaired.get(window_id, false) else Color(0.55,0.55,0.5,1)
	if has_node("ExtraBoards"): $ExtraBoards.visible = inventory.repaired.get(window_id, false)
func prompt_text() -> String:
	return "Janela reparada" if inventory.repaired.get(window_id, false) else "E — Reparar janela (%d tábuas)" % repair_cost
func interact() -> String:
	var message: String
	if inventory.repaired.get(window_id, false):
		message = "Esta janela já foi reparada."
	elif inventory.repair(window_id, repair_cost):
		get_node("/root/Soundscape").play_effect("repair",global_position)
		message = "Janela reparada. Tábuas −%d" % repair_cost
	else:
		message = "Preciso de %d tábuas; tenho %d." % [repair_cost, inventory.count("wood")]
	get_tree().get_first_node_in_group("game_hud").feedback(message)
	return ""
