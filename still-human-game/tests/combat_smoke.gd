extends SceneTree
var failures: int = 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	print("PASS: " if ok else "FAIL: ",label)
	if not ok: failures += 1
func run() -> void:
	var session = root.get_node("InventorySession")
	session.new_game()
	session.debug_jump(22)
	var world = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await create_timer(0.3).timeout
	var combat = world.get_node("CombatWorld")
	combat.enemy_limit = 0
	for e in get_nodes_in_group("night_enemies"): e.queue_free()
	await process_frame
	var player = world.get_node("Actors/Player")
	player.position = Vector2(1120,1180)
	await create_timer(0.1).timeout
	var enemy = combat.spawn("test:1",Vector2(1230,1180),60,Vector2(2100,1320))
	check(enemy != null,"instância reutilizável")
	check(enemy.sees_player(),"detecção em campo aberto")
	check(not combat.clear_line(Vector2(920,620),Vector2(980,620)),"parede bloqueia visão e golpe")
	check(not combat.clear_line(Vector2(672,800),Vector2(672,910)),"porta fechada bloqueia visão")
	var path = combat.find_path(Vector2(1120,1225),Vector2(1490,1225))
	check(path.size()>3,"caminho contorna carro")
	for point: Vector2 in path:
		check(combat.free_point(point),"nó do caminho fora da colisão")
	enemy.set_physics_process(false)
	player.position = Vector2(1120,1180)
	enemy.position = Vector2(1170,1180)
	player.orientation.rotation = 0
	var weapon = player.get_node("Combat")
	check(weapon.start_attack(),"golpe inicia")
	check(not weapon.start_attack(),"golpes não se sobrepõem")
	var locked: Vector2 = weapon.locked_direction
	player.orientation.rotation = PI
	check(weapon.locked_direction == locked,"direção do golpe fixada")
	await create_timer(0.7).timeout
	check(enemy.health==35,"um dano por golpe")
	var ui = world.get_node("InventoryUI")
	player.orientation.rotation = 0
	weapon.start_attack()
	ui.open_inventory()
	check(not ui.screen.visible,"mochila não abre durante golpe")
	await create_timer(0.7).timeout
	var wall_enemy = combat.spawn("wall:test",Vector2(980,620),60,Vector2(2100,1320))
	wall_enemy.set_physics_process(false)
	player.position = Vector2(920,620)
	player.orientation.rotation = 0
	weapon.start_attack()
	await create_timer(0.7).timeout
	check(wall_enemy.health==60,"ataque real não atravessa parede")
	wall_enemy.position = Vector2(866,620)
	player.orientation.rotation = 0
	weapon.start_attack()
	await create_timer(0.7).timeout
	check(wall_enemy.health==60,"alvo atrás fica fora do arco")
	wall_enemy.queue_free()
	player.position = Vector2(1120,1180)
	var hp: int = session.player_health
	check(weapon.take_damage(20,Vector2.LEFT),"dano central do jogador")
	check(not weapon.take_damage(20,Vector2.LEFT) and session.player_health==hp-20,"invulnerabilidade impede dano acumulado")
	var immune: float = weapon.immune_time
	world.get_node("InventoryUI").open_inventory()
	await create_timer(0.15).timeout
	check(weapon.immune_time==immune,"inventário pausa invulnerabilidade")
	check(not weapon.start_attack(),"UI impede golpe")
	world.get_node("InventoryUI").close_inventory()
	enemy.position = Vector2(1160,1180)
	enemy.state = "windup"
	enemy.timer = 0.2
	enemy.strike_direction = Vector2.LEFT
	enemy.set_physics_process(true)
	player.position = Vector2(1000,1180)
	await create_timer(0.3).timeout
	check(session.player_health==hp-20,"sair do alcance evita acerto")
	enemy.take_damage(100,Vector2.RIGHT)
	check(enemy.health==0 and enemy.state=="dead","morte cancela ataques")
	await create_timer(0.6).timeout
	check(session.enemies["test:1"].health==0,"morte registrada")
	var record_health: int = session.player_health
	world.queue_free()
	await process_frame
	world = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await create_timer(0.25).timeout
	check(session.player_health==record_health and session.enemies["test:1"].health==0,"vida e mortes persistem entre cenas")
	check(get_nodes_in_group("night_enemies").size()<=2,"grupo limitado")
	session.skip_to_morning()
	await create_timer(0.1).timeout
	check(get_nodes_in_group("night_enemies").is_empty(),"descanso resolve retirada sem ataques")
	player = world.get_node("Actors/Player")
	weapon = player.get_node("Combat")
	weapon.take_damage(1000,Vector2.ZERO)
	check(session.player_health==0 and not player.controls_enabled,"derrota bloqueia jogador")
	check(root.get_node("GameFlow").mode=="defeat","reinício disponível")
	world.get_node("CombatWorld").restart_game()
	await create_timer(0.4).timeout
	check(session.player_health==100 and session.enemies.is_empty() and session.hour()>=14 and session.hour()<14.1,"reinício recarrega uma sessão limpa")
	print("RESULT: ",failures)
	root.get_node("GameFlow").quit_game(failures)
