extends Node
signal changed
const Catalog = preload("res://scripts/item_catalog.gd")
@export var capacity: int = 4
var stacks: Array[Dictionary] = []
var documents: Array[String] = []
var remaining: Dictionary = {}
var repaired: Dictionary = {}
@export var player_max_health: int = 100
var player_health: int = 100
var enemies: Dictionary = {}
var energy: int = 65
var tutorial: Dictionary = {}
var campaign: Dictionary = preload("res://scripts/campaign_data.gd").initial()

func new_game() -> void:
	tutorial.clear()
	campaign = preload("res://scripts/campaign_data.gd").initial()
	stacks.clear()
	documents.clear()
	remaining.clear()
	repaired.clear()
	energy = 65
	player_health = player_max_health
	enemies.clear()
	elapsed_minutes = initial_hour * 60.0
	doors.clear()
	notices.clear()
	clock_blocks.clear()
	debug_speed = 1.0
	resting = false
	inside_shelter = false
	shelter_door_closed = false
	last_shelter = ""
	phase_changed.emit(phase(), "new_game")
	clock_changed.emit()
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

# O relógio usa minutos absolutos: meia-noite não exige incrementar outro contador.
signal clock_changed
signal phase_changed(phase: String, reason: String)
signal night_started(day: int, reason: String)
signal dawn_started(day: int, reason: String)
signal time_notice(message: String)
signal shelter_changed(status: String)
signal rest_started
signal rest_finished
@export var initial_hour: float = 14.0
@export var game_minutes_per_second: float = 1.0
@export var dawn_hour: float = 6.0
@export var day_hour: float = 7.0
@export var dusk_hour: float = 17.0
@export var night_hour: float = 19.0
var elapsed_minutes: float = 840.0
var debug_speed: float = 1.0
var clock_blocks: Dictionary = {}
var notices: Dictionary = {}
var doors: Dictionary = {}
var inside_shelter: bool = false
var shelter_door_closed: bool = false
var last_shelter: String = ""
var resting: bool = false
var active_world: Node

func _ready() -> void:
	elapsed_minutes = initial_hour * 60.0

func day_number() -> int:
	return int(floor(elapsed_minutes / 1440.0)) + 1

func hour() -> float:
	return fposmod(elapsed_minutes, 1440.0) / 60.0

func phase() -> String:
	var h := hour()
	if h < dawn_hour or h >= night_hour: return "Noite"
	if h < day_hour: return "Amanhecer"
	if h < dusk_hour: return "Dia"
	return "Entardecer"

func time_text() -> String:
	var minutes := int(fposmod(elapsed_minutes, 1440.0))
	return "Dia %d — %02d:%02d · %s" % [day_number(), minutes / 60, minutes % 60, phase()]

func block_clock(key: String, blocked: bool) -> void:
	if blocked: clock_blocks[key] = true
	else: clock_blocks.erase(key)

func _process(delta: float) -> void:
	if is_instance_valid(active_world) and clock_blocks.is_empty() and not get_tree().paused:
		advance_minutes(delta * game_minutes_per_second * debug_speed)

func advance_minutes(amount: float, reason: String = "normal") -> void:
	if amount <= 0.0: return
	var previous := elapsed_minutes
	var previous_phase := phase()
	elapsed_minutes += amount
	if reason == "normal":
		for day_index in range(int(previous / 1440.0), int(elapsed_minutes / 1440.0) + 1):
			for boundary in [dawn_hour, dusk_hour, night_hour]:
				var timestamp: float = day_index * 1440.0 + boundary * 60.0
				var key := "%d:%s" % [day_index, boundary]
				if previous < timestamp and elapsed_minutes >= timestamp and not notices.has(key):
					notices[key] = true
					if boundary == dusk_hour: time_notice.emit("Está escurecendo. Prepare o abrigo.")
					elif boundary == night_hour:
						time_notice.emit("A noite começou." if inside_shelter else "Anoiteceu. Volte para casa.")
						night_started.emit(day_index + 1, reason)
					else: dawn_started.emit(day_index + 1, reason)
	if previous_phase != phase(): phase_changed.emit(phase(), reason)
	if int(previous) != int(elapsed_minutes): clock_changed.emit()

func skip_to_morning() -> void:
	var target: float = floor(elapsed_minutes / 1440.0) * 1440.0 + dawn_hour * 60.0
	if target <= elapsed_minutes: target += 1440.0
	advance_minutes(target - elapsed_minutes, "rest")
	dawn_started.emit(day_number(), "rest")

func debug_jump(target_hour: float) -> void:
	var target: float = floor(elapsed_minutes / 1440.0) * 1440.0 + target_hour * 60.0
	if target <= elapsed_minutes: target += 1440.0
	advance_minutes(target - elapsed_minutes, "debug")

func shelter_status() -> String:
	if not inside_shelter: return "Fora do abrigo"
	if not shelter_door_closed or not repaired.get("shelter_north_window", false): return "Abrigo despreparado"
	return "Abrigo preparado"

func refresh_shelter(inside: bool, closed: bool) -> void:
	inside_shelter = inside
	shelter_door_closed = closed
	var status := shelter_status()
	if status != last_shelter:
		last_shelter = status
		shelter_changed.emit(status)

func rest_requirements() -> Array[String]:
	var pending: Array[String] = []
	if not inside_shelter: pending.append("Entre no abrigo de Neville.")
	if not shelter_door_closed: pending.append("Feche a porta principal.")
	if not repaired.get("shelter_north_window", false): pending.append("Repare a janela ao lado do fogão.")
	if not (hour() >= night_hour or hour() < dawn_hour): pending.append("Você pode descansar quando anoitecer.")
	var combat = get_tree().get_first_node_in_group("combat_world")
	if combat and combat.rest_obstruction(): pending.append("Afaste a ameaça de dentro do abrigo antes de descansar.")
	if player_health <= 0: pending.append("Neville não pode descansar.")
	var story = get_tree().get_first_node_in_group("campaign")
	if story:
		var reason: String = story.rest_obstruction()
		if not reason.is_empty(): pending.append(reason)
	return pending
