extends SceneTree
var failures := 0
func _initialize(): call_deferred("run")
func check(ok: bool,text: String):
	print("PASS: " if ok else "FAIL: ",text)
	if not ok: failures += 1
func run():
	var session = root.get_node("InventorySession")
	session.new_game()
	session.debug_jump(22)
	var world = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(world)
	# Este teste isola o descanso/combate. A campanha possui teste integrado próprio.
	world.get_node("Campaign").free()
	current_scene = world
	await create_timer(0.4).timeout
	var combat = world.get_node("CombatWorld")
	combat.enemy_limit = 0
	for enemy in get_nodes_in_group("night_enemies"): enemy.queue_free()
	await process_frame
	var player = world.get_node("Actors/Player")
	player.position = Vector2(1470,1180)
	var enemy = combat.spawn("route:test",Vector2(1130,1180),60,Vector2(2100,1320))
	# Alvo visto antes da cobertura: testa o caminho real até a última posição conhecida.
	enemy.destination = player.position
	enemy.state = "chase"
	enemy.search_time = 8.0
	var start: Vector2 = enemy.position
	await create_timer(3.5).timeout
	check(enemy.position.distance_to(start)>200,"perseguição avança contornando carro")
	check(enemy.position.x > 1300,"inimigo alcança outro lado do obstáculo")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/still-human-combat.png")
	player.position = Vector2(580,620)
	enemy.search_time = 1.0
	await create_timer(3.0).timeout
	check(enemy.state=="idle","perda de visão encerra perseguição")
	player.position = Vector2(1530,1180)
	enemy.position = Vector2(1580,1180)
	enemy.set_physics_process(false)
	var weapon = player.get_node("Combat")
	for hit in 3:
		player.orientation.rotation = 0
		check(weapon.start_attack(), "golpe do percurso inicia")
		for frame in 100:
			await physics_frame
			await process_frame
			if not weapon.busy(): break
		if not is_instance_valid(enemy) or enemy.health<=0: break
		enemy.position = Vector2(1580,1180)
	check(session.enemies["route:test"].health==0,"três golpes derrotam ameaça")
	if is_instance_valid(enemy): enemy.queue_free()
	var outside = combat.spawn("outside:test",Vector2(672,930),60,Vector2(180,1320))
	player.position = Vector2(780,430)
	session.add("wood",3)
	session.repair("shelter_north_window",3)
	var cycle = world.get_node("DayCycle")
	cycle.update_protection()
	check(session.rest_requirements().is_empty(),"inimigo bloqueado fora não impede descanso")
	cycle.request_rest()
	cycle.confirm_rest()
	await create_timer(1.3).timeout
	check(session.phase()=="Amanhecer" and get_nodes_in_group("night_enemies").is_empty(),"descanso encerra ameaça externa")
	print("RESULT: ",failures)
	root.get_node("GameFlow").quit_game(failures)
