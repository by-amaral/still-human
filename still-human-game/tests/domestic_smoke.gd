extends SceneTree
var failed: int = 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	print("PASS: " if ok else "FAIL: ",label)
	if not ok: failed += 1
func run() -> void:
	var world = load("res://scenes/neighborhood.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var state = world.get_node("SuppliesState")
	var actors = world.get_node("Actors")
	actors.get_node("KitchenCounter").interact()
	check(state.food == 1 and state.meals == 1,"cozinhar consome mantimento")
	actors.get_node("DiningTable").interact()
	check(state.meals == 0 and state.energy == 90,"comer consome refeição e recupera disposição")
	actors.get_node("Bed").interact()
	check(state.energy == 100,"descansar")
	actors.get_node("ShelterWindow").interact()
	check(state.wood == 1,"barricada consome madeira")
	actors.get_node("YardBoards").interact()
	actors.get_node("YardBoards").interact()
	check(state.wood == 4,"coleta finita sem duplicação")
	actors.get_node("KitchenCupboard").interact()
	check(state.food == 3 and state.stored == 1,"armário preserva quantidades")
	var door = actors.get_node("ShelterDoor")
	var player = actors.get_node("Player")
	player.position = Vector2(672,800)
	await physics_frame
	door.interact()
	check(door.is_moving and not door.is_open,"abertura não é instantânea")
	await create_timer(0.65).timeout
	check(door.is_open and door.blocker.disabled,"porta termina de abrir")
	player.position = Vector2(672,852)
	await create_timer(0.1).timeout
	check(not door.interact().is_empty(),"porta não fecha no jogador")
	world.get_node("HUD").show_description("Pertences de Neville",state.summary())
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/revision-journal.png")
	print("RESULT: ",failed)
	quit(failed)
