extends SceneTree

# Reproduz o percurso com o controlador real, sem teletransportar o jogador.
# Executar: godot --headless --path . --script res://tests/exploration_smoke.gd
var failures: int = 0
var level: Node2D
var player: CharacterBody2D
var interaction: Node
var camera: Camera2D

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		failures += 1
		push_error("FAIL: " + label)

func frames(count: int = 2) -> void:
	for i in count:
		await physics_frame
		await process_frame

func release_movement() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)

func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: int) -> void:
	key(code, true)
	await frames()
	key(code, false)
	await frames()

func go_to(point: Vector2) -> bool:
	var budget := int(player.position.distance_to(point) / player.move_speed * 60.0) + 100
	for i in budget:
		var direction := point - player.position
		if direction.length() < 5.0:
			release_movement()
			await frames()
			return true
		direction = direction.normalized()
		release_movement()
		Input.action_press("move_right" if direction.x > 0 else "move_left", absf(direction.x))
		Input.action_press("move_down" if direction.y > 0 else "move_up", absf(direction.y))
		await frames(1)
	release_movement()
	print("DEBUG movement: controls=", player.controls_enabled, " panel=", interaction.panel_open, " velocity=", player.velocity, " focus=", root.has_focus())
	await capture("blocked")
	check(false, "percurso bloqueado rumo a " + str(point) + "; posição " + str(player.position))
	return false

func route(points: Array) -> bool:
	for point: Vector2 in points:
		if not await go_to(point):
			return false
	return true

func examine(node_name: String) -> void:
	check(interaction.find_target() == level.get_node("Actors/" + node_name), "alvo: " + node_name)
	await tap(KEY_E)
	check(interaction.panel_open, "E abre descrição: " + node_name)
	var stopped := player.position
	key(KEY_D, true)
	await frames(5)
	key(KEY_D, false)
	check(player.position.distance_to(stopped) < 0.01, "leitura bloqueia movimento")
	await tap(KEY_E)
	check(interaction.panel_open, "E não fecha nem reabre painel")
	await tap(KEY_ESCAPE)
	check(not interaction.panel_open and player.controls_enabled, "Esc fecha painel e devolve controle")

func capture(name: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/still-human-" + name + ".png")

func verify_selection() -> void:
	var fixture := WorldInteractable.new()
	fixture.position = player.position + Vector2(0, -70)
	fixture.interaction_radius = 100.0
	level.add_child(fixture)
	var wall := StaticBody2D.new()
	wall.position = player.position + Vector2(0, -35)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(80, 12)
	shape.shape = rectangle
	wall.add_child(shape)
	level.add_child(wall)
	await frames()
	check(interaction.find_target() != fixture, "parede impede interação")
	wall.queue_free()
	await frames()
	check(interaction.find_target() == fixture, "alvo visível e próximo selecionado")
	fixture.position += Vector2(0, -150)
	await frames()
	check(interaction.find_target() != fixture, "alvo removido ao sair do alcance")
	fixture.queue_free()
	await frames()

func run() -> void:
	# Eventos sintéticos são entregues imediatamente, sem agrupamento por frame.
	Input.use_accumulated_input = false
	level = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	player = level.get_node("Actors/Player")
	camera = player.get_node("Camera2D")
	interaction = level.get_node("Interaction")
	await frames(3)
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/neighborhood.tscn", "cena principal configurada")
	check(not player.test_move(player.global_transform, Vector2.ZERO), "spawn livre")
	await verify_selection()
	for code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT]:
		key(code, true)
		await frames(3)
		check(is_equal_approx(player.velocity.length(), player.move_speed), "tecla " + OS.get_keycode_string(code))
		key(code, false)
		await frames()
	check(player.velocity == Vector2.ZERO, "parada imediata")
	key(KEY_S, true)
	key(KEY_D, true)
	await frames(3)
	check(absf(player.velocity.length() - player.move_speed) < 0.01, "diagonal normalizada")
	check(not is_zero_approx(player.get_node("Orientation/Visual").rotation), "animação de caminhada")
	key(KEY_S, false)
	key(KEY_D, false)
	await frames()
	check(player.get_node("Orientation/Visual").rotation == 0.0, "estado parado alinhado")
	var flashlight: PointLight2D = player.get_node("Orientation/Flashlight")
	await tap(KEY_F)
	check(not flashlight.enabled, "lanterna desliga")
	await tap(KEY_F)
	check(flashlight.enabled, "lanterna liga")
	if DisplayServer.get_name() != "headless":
		root.warp_mouse(Vector2(900, 180))
		await frames()
	await capture("start")
	for cycle in 2:
		print("PERCURSO ", cycle + 1)
		if not await route([Vector2(450,790), Vector2(440,680), Vector2(320,680), Vector2(440,680), Vector2(440,520), Vector2(380,520), Vector2(380,435), Vector2(400,380), Vector2(400,435), Vector2(540,435), Vector2(580,380)]):
			break
		await examine("ResearchBench")
		await capture("research")
		if not await route([Vector2(540,435), Vector2(380,435), Vector2(380,520), Vector2(780,520), Vector2(780,390), Vector2(735,340)]):
			break
		await examine("BedsideCabinet")
		if not await route([Vector2(780,390), Vector2(780,520), Vector2(740,760), Vector2(672,800)]):
			break
		var shelter_door = level.get_node("Actors/ShelterDoor")
		check(interaction.find_target() == shelter_door, "alvo porta abrigo")
		if not shelter_door.is_open:
			await tap(KEY_E)
		check(shelter_door.is_open, "porta abrigo abre")
		if not await go_to(Vector2(672,852)):
			break
		await tap(KEY_E)
		check(shelter_door.is_open and interaction.panel_open, "porta não fecha sobre jogador")
		await tap(KEY_ESCAPE)
		if not await go_to(Vector2(672,910)):
			break
		await tap(KEY_E)
		check(not shelter_door.is_open, "porta fecha fora do vão")
		if not await route([Vector2(672,1008), Vector2(870,1008), Vector2(870,1180), Vector2(1120,1180), Vector2(1120,1355), Vector2(1490,1355), Vector2(1490,1008), Vector2(1760,1008), Vector2(1760,910)]):
			break
		check(interaction.find_target() == level.get_node("Actors/NeighborDoor"), "alvo porta vizinha")
		var neighbor_door = level.get_node("Actors/NeighborDoor")
		if not neighbor_door.is_open:
			await tap(KEY_E)
		check(neighbor_door.is_open, "porta vizinha abre")
		if not await route([Vector2(1760,800), Vector2(1690,790)]):
			break
		await examine("RepairedChair")
		await capture("neighbor")
		if not await route([Vector2(1760,800), Vector2(1760,910), Vector2(1760,1008), Vector2(672,1008), Vector2(672,910)]):
			break
		if not shelter_door.is_open:
			await tap(KEY_E)
		if not await route([Vector2(672,800), Vector2(720,760)]):
			break
		check(true, "retorno ao abrigo sem transição nem jogador duplicado")
	check(level.find_children("Player", "CharacterBody2D", true, false).size() == 1, "um único jogador")
	check(level.find_children("Camera2D", "Camera2D", true, false).size() == 1, "uma única câmera")
	if DisplayServer.get_name() != "headless":
		var aim := player.get_global_mouse_position() - player.global_position
		var facing := Vector2.RIGHT.rotated(player.get_node("Orientation").global_rotation)
		check(facing.dot(aim.normalized()) > 0.999, "mira e câmera alinhadas após percurso")
	check(is_zero_approx(player.rotation) and is_zero_approx(camera.global_rotation), "corpo e câmera não giram")
	check(camera.get_screen_center_position().distance_to(player.global_position) < 4.0, "câmera acompanha jogador")
	print("VALIDATION COMPLETE: ", failures, " failure(s); display=", DisplayServer.get_name())
	quit(1 if failures > 0 else 0)
