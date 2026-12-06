extends Node
signal changed
const Catalog = preload("res://scripts/item_catalog.gd")
@export var capacity: int = 4
var stacks: Array[Dictionary] = []
var documents: Array[String] = []
var remaining: Dictionary = {}
var repaired: Dictionary = {}
var energy: int = 65

func new_game() -> void:
	stacks.clear()
	documents.clear()
	remaining.clear()
	repaired.clear()
	energy = 65
	changed.emit()

func count(item: String) -> int:
	if item in documents: return 1
	var total := 0
	for stack in stacks:
		if stack.id == item: total += stack.amount
	return total

func add(item: String, amount: int) -> int:
	if not Catalog.ITEMS.has(item) or amount <= 0: return 0
	var definition: Dictionary = Catalog.ITEMS[item]
	if definition.category == "documents":
		if item in documents: return 0
		documents.append(item)
		changed.emit()
		return 1
	var pending := amount
	for stack in stacks:
		if stack.id == item:
			var moved: int = mini(pending, definition.stack_limit - stack.amount)
			stack.amount += moved
			pending -= moved
	while pending > 0 and stacks.size() < capacity:
		var moved: int = mini(pending, definition.stack_limit)
		stacks.append({"id": item, "amount": moved})
		pending -= moved
	if pending != amount: changed.emit()
	return amount - pending

func consume(item: String, amount: int) -> bool:
	if amount <= 0 or not Catalog.ITEMS.has(item) or Catalog.ITEMS[item].category != "supplies" or count(item) < amount: return false
	var pending := amount
	for stack in stacks:
		if stack.id == item:
			var used: int = mini(pending, stack.amount)
			stack.amount -= used
			pending -= used
	stacks = stacks.filter(func(stack): return stack.amount > 0)
	changed.emit()
	return true

func collect(instance_id: String, item: String, initial: int) -> int:
	var available: int = remaining.get(instance_id, initial)
	var moved := add(item, available)
	remaining[instance_id] = available - moved
	changed.emit()
	return moved

func repair(window_id: String, cost: int) -> bool:
	if repaired.get(window_id, false) or count("wood") < cost: return false
	# Sem await: marca e consumo formam uma operação indivisível para os sinais.
	repaired[window_id] = true
	consume("wood", cost)
	return true

func cook() -> bool:
	if count("food") < 1: return false
	var before := stacks.duplicate(true)
	consume("food", 1)
	if add("meal", 1) == 0:
		stacks = before
		changed.emit()
		return false
	return true
