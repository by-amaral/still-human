extends Node
@export var enemy_limit: int = 2
@export var spawn_points: Array[Vector2] = [Vector2(2100,1320),Vector2(180,1320),Vector2(1320,250)]
var grid := AStarGrid2D.new()
var navigation_ready: bool = false
var poll: float = 0.0
var door_signature: String = ""
var health_label: Label
var defeat: PanelContainer
var night_key: String = ""
@onready var session = get_node("/root/InventorySession")
@onready var player = get_parent().get_node("Actors/Player")
const ENEMY = preload("res://scenes/night_enemy.tscn")
func _ready() -> void:
	add_to_group("combat_world")
	session.phase_changed.connect(on_phase_changed)
	build_ui()
	call_deferred("prepare_navigation")
func frozen() -> bool:
	return get_tree().paused or not session.clock_blocks.is_empty() or session.resting or session.player_health <= 0
func clear_line(from: Vector2, to: Vector2) -> bool:
	return player.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from,to,1)).is_empty()
func free_point(point: Vector2, mask: int = 1) -> bool:
	var shape := CircleShape2D.new()
	shape.radius = 15
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0,point)
	query.collision_mask = mask
	return player.get_world_2d().direct_space_state.intersect_shape(query).is_empty()
func prepare_navigation() -> void:
	grid.region = Rect2i(0,0,72,48)
	grid.cell_size = Vector2(32,32)
	grid.offset = Vector2(16,16)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in 48:
		for x in 72:
			grid.set_point_solid(Vector2i(x,y),not free_point(Vector2(x*32+16,y*32+16)))
	navigation_ready = true
	update_doors()
func update_doors() -> void:
	var signature := ""
	for name in ["ShelterDoor","NeighborDoor"]:
		var door = get_parent().get_node("Actors/"+name)
		signature += str(door.is_open)+str(door.is_moving)
	if signature == door_signature: return
	door_signature = signature
	for name in ["ShelterDoor","NeighborDoor"]:
		var door = get_parent().get_node("Actors/"+name)
		var center := Vector2i(door.position/32)
		for y in range(center.y-3,center.y+4):
			for x in range(center.x-3,center.x+4):
				var cell := Vector2i(x,y)
				if grid.region.has_point(cell): grid.set_point_solid(cell,not free_point(Vector2(x*32+16,y*32+16)))
func nearest_cell(point: Vector2) -> Vector2i:
	var center := Vector2i(point/32)
	var best := Vector2i(-1,-1)
	var distance := INF
	for y in range(center.y-2,center.y+3):
		for x in range(center.x-2,center.x+3):
			var cell := Vector2i(x,y)
			if not grid.region.has_point(cell) or grid.is_point_solid(cell): continue
			var p := Vector2(x*32+16,y*32+16)
			var d := p.distance_squared_to(point)
			if d < distance and clear_line(point,p): best = cell; distance = d
	return best
func find_path(from: Vector2,to: Vector2) -> PackedVector2Array:
	if not navigation_ready: return []
	var start := nearest_cell(from)
	var end := nearest_cell(to)
	if start.x < 0 or end.x < 0: return []
	return grid.get_point_path(start,end)
func _physics_process(delta: float) -> void:
	health_label.text = "VIDA  %d / %d    ·    Clique esquerdo: porrete" % [session.player_health,session.player_max_health]
	if not navigation_ready or frozen(): return
	poll -= delta
	if poll > 0: return
	poll = 0.5
	update_doors()
	if session.phase() != "Noite":
		for enemy in get_tree().get_nodes_in_group("night_enemies"):
			if enemy.state != "retreat": enemy.retreat()
		return
	var night: int = session.day_number() - (1 if session.hour() < session.dawn_hour else 0)
	night_key = str(maxi(1,night))
	for index in enemy_limit:
		if get_tree().get_nodes_in_group("night_enemies").size() >= enemy_limit: break
		var id := night_key+":"+str(index)
		if session.enemies.has(id):
			var record: Dictionary = session.enemies[id]
			if record.health <= 0 or record.get("retired",false): continue
			var exists := false
			for enemy in get_tree().get_nodes_in_group("night_enemies"):
				if enemy.enemy_id == id: exists = true
			if not exists: spawn(id,record.position,record.health,record.home)
		else:
			for point in spawn_points:
				var occupied := false
				for other in get_tree().get_nodes_in_group("night_enemies"):
					if point.distance_to(other.position) < 60: occupied = true
				if occupied: continue
				if point.distance_to(player.position)<360 or not free_point(point,7): continue
				var screen_point: Vector2 = player.get_viewport().get_canvas_transform()*point
				if player.get_viewport_rect().grow(40).has_point(screen_point): continue
				spawn(id,point,-1,point)
				break
func spawn(id: String,point: Vector2,health: int,home: Vector2) -> Node:
	# Não reposiciona em cima do jogador após uma troca de cena: aguarda espaço.
	if not free_point(point,7) or point.distance_to(player.position)<50: return null
	var enemy = ENEMY.instantiate()
	enemy.enemy_id = id
	enemy.position = point
	enemy.health = enemy.max_health if health < 0 else health
	enemy.home = home
	get_parent().get_node("Actors").add_child(enemy)
	remember(enemy)
	return enemy
func remember(enemy: Node) -> void:
	session.enemies[enemy.enemy_id] = {"position":enemy.position,"health":enemy.health,"home":enemy.home,"retired":false}
func retire(enemy: Node) -> void:
	remember(enemy)
	session.enemies[enemy.enemy_id].retired = true
	enemy.remove_from_group("night_enemies")
	enemy.state = "departed"
	enemy.timer = 0.5
	enemy.collision_layer = 0
	enemy.collision_mask = 0
	enemy.get_node("CollisionShape2D").set_deferred("disabled",true)
func rest_obstruction() -> bool:
	for enemy in get_tree().get_nodes_in_group("night_enemies"):
		if enemy.health <= 0: continue
		if get_parent().get_node("DayCycle").shelter_bounds.has_point(enemy.position): return true
		if enemy.state == "windup" and enemy.can_hit(): return true
	return player.get_node("Combat").busy()
func build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	health_label = Label.new()
	layer.add_child(health_label)
	health_label.position = Vector2(24,48)
	health_label.add_theme_color_override("font_color",Color(0.87,0.76,0.64))
	health_label.add_theme_color_override("font_shadow_color",Color.BLACK)
	health_label.add_theme_constant_override("shadow_offset_x",2)
	health_label.add_theme_constant_override("shadow_offset_y",2)
	defeat = PanelContainer.new()
	layer.add_child(defeat)
	defeat.anchor_left = 0.25
	defeat.anchor_right = 0.75
	defeat.anchor_top = 0.3
	defeat.anchor_bottom = 0.65
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09,0.10,0.09,0.98)
	style.border_color = Color(0.46,0.38,0.27)
	style.set_border_width_all(1)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	defeat.add_theme_stylebox_override("panel",style)
	var box := VBoxContainer.new()
	defeat.add_child(box)
	var title := Label.new()
	title.text = "A NOITE TERMINOU AQUI\n\nNeville não resistiu."
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(title)
	var restart := Button.new()
	restart.text = "Reiniciar partida"
	restart.pressed.connect(restart_game)
	box.add_child(restart)
	defeat.hide()
func show_defeat() -> void:
	session.block_clock("defeat",true)
	get_parent().get_node("Interaction").panel_open = true
	defeat.show()
func restart_game() -> void:
	get_tree().paused = false
	session.new_game()
	get_tree().reload_current_scene()

func on_phase_changed(phase: String, reason: String) -> void:
	if phase == "Noite": return
	for enemy in get_tree().get_nodes_in_group("night_enemies"):
		if reason == "rest": retire(enemy)
		else: enemy.retreat()
