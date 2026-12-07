extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	print("PASS: " if ok else "FAIL: ",label)
	if not ok: failures += 1
func run() -> void:
	var inv = root.get_node("InventorySession")
	inv.new_game()
	check(inv.add("wood",3)==3,"adição")
	check(inv.add("wood",4)==4 and inv.stacks[0].amount==5 and inv.stacks[1].amount==2,"completa pilha antes de abrir outra")
	check(inv.consume("wood",6) and inv.count("wood")==1,"consumo entre pilhas")
	inv.new_game()
	check(not inv.repair("test",3) and inv.repaired.is_empty(),"reparo insuficiente não altera estado")
	inv.add("wood",18)
	check(inv.collect("partial","wood",5)==2 and inv.remaining.partial==3,"coleta parcial")
	check(inv.collect("full","wood",2)==0 and inv.remaining.full==2,"cheio preserva objeto")
	check(inv.collect("document","neighbor_note",1)==1,"documento cabe com suprimentos cheios")
	check(inv.collect("document","neighbor_note",1)==0 and inv.documents.size()==1,"documento não duplica")
	check(not inv.consume("neighbor_note",1),"documento não é consumido")
	check(inv.repair("test",3) and inv.count("wood")==17,"reparo consome custo exato")
	check(not inv.repair("test",3) and inv.count("wood")==17,"reparo idempotente")
	var scene = load("res://scenes/neighborhood.tscn")
	var world = scene.instantiate()
	root.add_child(world)
	current_scene = world
	await create_timer(0.1).timeout
	inv.remaining.yard_boards_a = 0
	inv.remaining.street_boards_b = 1
	inv.repaired.shelter_north_window = true
	var count_before: int = inv.count("wood")
	world.queue_free()
	await process_frame
	world = scene.instantiate()
	root.add_child(world)
	current_scene = world
	await create_timer(0.15).timeout
	check(inv.count("wood")==count_before and not world.has_node("Actors/YardBoards"),"troca de cena preserva inventário e remoção")
	check(inv.remaining.street_boards_b==1 and world.has_node("Actors/StreetBoards"),"restante parcial persiste")
	check(world.get_node("Actors/ShelterWindow/ExtraBoards").visible,"janela reparada persiste")
	var ui = world.get_node("InventoryUI")
	ui.open_inventory()
	check(not world.get_node("Actors/Player").controls_enabled and world.get_node("Interaction").panel_open,"mochila bloqueia mundo")
	ui.select("neighbor_note")
	ui.open_document()
	check(ui.reader.visible and inv.count("neighbor_note")==1,"leitura preserva documento")
	var escape := InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	ui._input(escape)
	check(ui.screen.visible,"leitura retorna à mochila")
	if DisplayServer.get_name() != "headless":
		await create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/still-human-inventory.png")
	ui._input(escape)
	check(world.get_node("Actors/Player").controls_enabled,"fechar devolve controles")
	inv.new_game()
	check(inv.stacks.is_empty() and inv.documents.is_empty() and inv.remaining.is_empty() and inv.repaired.is_empty(),"novo jogo limpa sessão")
	world.queue_free()
	await process_frame
	world = scene.instantiate()
	root.add_child(world)
	await create_timer(0.1).timeout
	check(world.has_node("Actors/YardBoards") and not world.get_node("Actors/ShelterWindow/ExtraBoards").visible,"novo jogo restaura mundo")
	print("RESULT: ",failures)
	root.get_node("GameFlow").quit_game(failures)
