extends SceneTree
var failed: int = 0
var state: Node
var world: Node
var notices: Array[String] = []
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	print("PASS: " if ok else "FAIL: ",label)
	if not ok: failed += 1
func load_world() -> void:
	world = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(world)
	# Este teste isola o descanso/combate. A campanha possui teste integrado próprio.
	world.get_node("Campaign").free()
	current_scene = world
	await create_timer(0.05).timeout
func run() -> void:
	state = root.get_node("InventorySession")
	state.new_game()
	state.time_notice.connect(func(text): notices.append(text))
	for i in 60: state.advance_minutes(1.0/60.0)
	var sixty: float = state.elapsed_minutes
	state.new_game()
	for i in 30: state.advance_minutes(1.0/30.0)
	check(absf(sixty-state.elapsed_minutes)<0.0001,"independência dos frames")
	state.new_game()
	state.debug_jump(23.0+59.0/60.0)
	state.advance_minutes(2)
	check(state.day_number()==2 and state.hour()<0.1,"meia-noite incrementa uma vez")
	state.new_game()
	state.debug_jump(22)
	state.skip_to_morning()
	check(state.day_number()==2 and is_equal_approx(state.hour(),6),"22h → 06h do dia seguinte")
	state.new_game()
	state.debug_jump(2)
	state.skip_to_morning()
	check(state.day_number()==2 and is_equal_approx(state.hour(),6),"02h → 06h do mesmo dia")
	state.new_game()
	state.debug_jump(16.0+59.0/60.0)
	state.advance_minutes(1.1)
	state.debug_jump(18.0+59.0/60.0)
	state.advance_minutes(1.1)
	check(notices.size()==2,"avisos únicos de entardecer e noite")
	await load_world()
	var cycle = world.get_node("DayCycle")
	var player = world.get_node("Actors/Player")
	var door = world.get_node("Actors/ShelterDoor")
	var ui = world.get_node("InventoryUI")
	state.block_clock("test",true)
	check(cycle.light_color(23.999).is_equal_approx(cycle.light_color(0.001)),"luz contínua à meia-noite")
	check(cycle.light_color(19.0).is_equal_approx(cycle.night_color),"cor noturna no limite")
	player.position = Vector2(1760,700)
	cycle.update_protection()
	check(state.shelter_status()=="Fora do abrigo","casa vizinha não é abrigo")
	player.position = Vector2(780,430)
	cycle.update_protection()
	check(not state.rest_requirements().is_empty(),"janela sem reparo impede descanso")
	state.add("wood",3)
	state.repair("shelter_north_window",3)
	check(state.shelter_status()=="Abrigo preparado","reparo atualiza proteção imediatamente")
	door.animate_door(true)
	cycle.update_protection()
	check(not state.rest_requirements().is_empty(),"porta em abertura impede descanso")
	await create_timer(0.6).timeout
	check(not state.shelter_door_closed,"porta aberta impede descanso")
	door.animate_door(false)
	await create_timer(0.6).timeout
	state.block_clock("test",false)
	ui.open_inventory()
	var paused_time: float = state.elapsed_minutes
	await create_timer(0.1).timeout
	check(state.elapsed_minutes==paused_time,"inventário pausa relógio")
	state.add("neighbor_note",1)
	ui.select("neighbor_note")
	ui.open_document()
	ui.reader.hide()
	await create_timer(0.1).timeout
	check(state.elapsed_minutes==paused_time,"fechar leitura mantém pausa da mochila")
	ui.close_inventory()
	var escape := InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	cycle._unhandled_input(escape)
	var pause_time: float = state.elapsed_minutes
	await create_timer(0.1).timeout
	check(paused and state.elapsed_minutes == pause_time, "pausa do jogo congela relógio")
	root.get_node("GameFlow").resume()
	check(not paused and player.controls_enabled, "Esc retoma o jogo")
	cycle.request_rest()
	var before_cancel: float = state.elapsed_minutes
	cycle.close_dialog()
	check(state.elapsed_minutes==before_cancel,"cancelar não salta horário")
	state.debug_jump(22)
	state.remaining["yard_boards_a"] = 0
	state.add("food",2)
	var food_before: int = state.count("food")
	var energy_before: int = state.energy
	cycle.request_rest()
	cycle.confirm_rest()
	cycle.confirm_rest()
	await create_timer(1.2).timeout
	check(state.day_number()==2 and state.hour()>=6 and state.hour()<6.02,"confirmar repetidamente dorme uma vez")
	check(player.controls_enabled and not state.resting,"controles retornam")
	check(not player.test_move(player.global_transform,Vector2.ZERO),"ponto de despertar livre")
	check(state.count("food")==food_before and state.energy==energy_before and state.remaining.yard_boards_a==0 and state.repaired.shelter_north_window,"descanso preserva recursos, reparo e disposição")
	var before_reload: float = state.elapsed_minutes
	door.animate_door(true)
	await create_timer(0.6).timeout
	world.queue_free()
	await process_frame
	await load_world()
	check(state.elapsed_minutes>=before_reload and state.hour()<6.1,"horário preservado entre cenas")
	check(world.get_node("Actors/ShelterDoor").is_open,"porta preservada entre cenas")
	check(notices.size()==2,"troca de cena não repete avisos")
	state.debug_jump(5.0+59.0/60.0)
	state.advance_minutes(2)
	check(state.phase()=="Amanhecer","amanhecer natural")
	if DisplayServer.get_name() != "headless":
		state.debug_jump(22)
		world.get_node("Actors/Player").position = Vector2(580,528)
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/still-human-night.png")
		world.get_node("Actors/Player").position = Vector2(1300,1080)
		await create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/still-human-night-street.png")
	state.new_game()
	check(state.day_number()==1 and is_equal_approx(state.hour(),14) and state.doors.is_empty(),"novo jogo restaura tempo e porta")
	print("RESULT: ",failed)
	root.get_node("GameFlow").quit_game(failed)
