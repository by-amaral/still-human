extends WorldInteractable
@export var instance_id: String
@export var item_id: String = "wood"
@export var initial_amount: int = 2
var busy: bool = false
@onready var inventory = get_node("/root/InventorySession")
func _ready() -> void:
	super._ready()
	if inventory.remaining.get(instance_id, initial_amount) == 0: queue_free()
func prompt_text() -> String:
	return "E · %s ×%d" % [inventory.Catalog.ITEMS[item_id].name, inventory.remaining.get(instance_id, initial_amount)]
func interact() -> String:
	if busy: return ""
	busy = true
	var moved: int = inventory.collect(instance_id, item_id, initial_amount)
	if moved > 0: get_node("/root/Soundscape").play_effect("collect",global_position)
	var hud = get_tree().get_first_node_in_group("game_hud")
	if hud: hud.feedback("%s +%d" % [inventory.Catalog.ITEMS[item_id].name, moved] if moved > 0 else "Inventário cheio")
	if inventory.remaining.get(instance_id, initial_amount) == 0:
		remove_from_group("interactables")
		if hud: hud.show_target(null)
		queue_free()
	else:
		busy = false
	return ""
