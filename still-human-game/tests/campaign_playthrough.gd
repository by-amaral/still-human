extends SceneTree
var failures := 0
var session: Node
var world: Node
var story: Node
var player: Node
var choices := ["Manter distância", "Oferecer água", "Abaixar", "Selecionar", "Examinar e registrar", "Examinar lâmina", "Comparar com", "Registrar observação", "Guardar esta", "Reler registro", "Levar a fotografia", "Conferir a casa"]
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
 print("PASS: " if ok else "FAIL: ",label)
 if not ok: failures += 1
func load_world() -> void:
 world = load("res://scenes/neighborhood.tscn").instantiate()
 root.add_child(world)
 current_scene = world
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 world.get_node("CombatWorld").enemy_limit = 0
 await create_timer(0.1).timeout
func drain() -> void:
 var deadline := Time.get_ticks_msec()+20000
 while story.busy and not story.done("ending") and Time.get_ticks_msec()<deadline:
  if story.ui.panel.visible:
   var buttons = story.ui.actions.get_children()
   if not buttons.is_empty():
    var selected = buttons[0]
    for prefix in choices:
     for b in buttons:
      if b.text.begins_with(prefix): selected = b
    selected.pressed.emit()
  await create_timer(0.02).timeout
 check(not story.busy or story.done("ending"),"diálogo encerra sem bloqueio órfão")
func interact(name: String, point: Vector2) -> void:
 if story.busy: await drain()
 if name=="Ruth":
  if story.ruth.moving: await story.ruth.arrived
  point = story.ruth.position+Vector2(55,0)
 player.position = point
 player.get_node("Camera2D").reset_smoothing()
 await physics_frame
 await physics_frame
 if story.busy: await drain()
 var manager = world.get_node("Interaction")
 var target = manager.find_target()
 check(target != null and str(target.name)==name,"alvo alcançável: "+name)
 if target == null or str(target.name)!=name: return
 # O mesmo E que abriu a interface não pode avançar a primeira fala.
 var event := InputEventKey.new()
 event.physical_keycode = KEY_E
 event.keycode = KEY_E
 event.pressed = true
 manager._unhandled_input(event)
 if story.ui.panel.visible:
  var first_line: String = story.ui.body.text
  story.ui._input(event)
  check(story.ui.body.text==first_line,"E inicial não pula fala")
  if DisplayServer.get_name() != "headless":
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/still-human-story-%s-%d.png" % [name,session.campaign.chapter])
 await drain()
func hour(value: float) -> void:
 var target: float = floor(session.elapsed_minutes/1440)*1440+value*60
 if target <= session.elapsed_minutes: target+=1440
 session.advance_minutes(target-session.elapsed_minutes)
 await create_timer(0.25).timeout
func rest() -> void:
 player.position = Vector2(780,430)
 var cycle = world.get_node("DayCycle")
 cycle.update_protection()
 cycle.request_rest()
 check(cycle.confirm.visible,"descanso disponível após conversa")
 cycle.confirm_rest()
 await create_timer(1.1).timeout
func run() -> void:
 if "alternate" in OS.get_cmdline_user_args():
  choices = ["Aproximar-se", "Oferecer espaço", "Desligar", "Selecionar", "Examinar e registrar", "Examinar lâmina", "Comparar com", "Registrar observação", "Guardar esta", "Reler registro", "Levar a fotografia", "Conferir a casa"]
 if "alternate" in OS.get_cmdline_user_args(): choices.append("Levar o livro")
 session = root.get_node("InventorySession")
 session.new_game()
 session.game_minutes_per_second = 0
 await load_world()
 # Coleta e reparo anteriores ao capítulo correspondente.
 await interact("NeighborNote",Vector2(1800,760))
 await interact("ResearchSample",Vector2(1715,700))
 await interact("RepairedChair",Vector2(1690,790))
 await interact("ShelterWindow",Vector2(452,270))
 await interact("YardBoards",Vector2(1060,610))
 await interact("StreetBoards",Vector2(1540,1040))
 await interact("ShelterWindow",Vector2(452,270))
 check(session.repaired.get("shelter_north_window",false),"tábuas coletadas e reparo pela interação")
 player.position = Vector2(1320,1000)
 await hour(22)
 check(not story.done("cortman"),"noite fora mantém evento pendente")
 await hour(8)
 player.position = Vector2(780,430)
 await hour(22)
 check(story.busy,"Cortman recuperado na próxima noite")
 check(not session.rest_requirements().is_empty(),"evento obrigatório impede descanso")
 var before: float = session.elapsed_minutes
 var hp: int = session.player_health
 check(not player.get_node("Combat").start_attack(),"diálogo bloqueia ataque")
 check(not player.get_node("Combat").take_damage(10,Vector2.ZERO),"diálogo bloqueia dano")
 await create_timer(0.1).timeout
 check(session.elapsed_minutes==before and session.player_health==hp,"relógio e vida congelados")
 await drain()
 await rest()
 story.evaluate()
 check(session.campaign.chapter==3,"coleta antecipada e reparo reconhecidos")
 var bag = world.get_node("InventoryUI")
 bag.open_inventory()
 check(bag.screen.visible,"inventário abre após diálogo")
 bag.close_inventory()
 await interact("ResearchBench",Vector2(580,390))
 check(story.done("sample_examined") and not story.done("research"),"procedência antes da interpretação")
 await interact("ResearchBench",Vector2(580,390))
 check(story.done("sample_compared") and not story.done("research"),"comparação antes da conclusão")
 await interact("ResearchBench",Vector2(580,390))
 check(story.done("research") and session.count("research_record")==1,"pesquisa registrada")
 # Repetição oferece apenas cancelar; nenhuma recompensa duplicada.
 await interact("ResearchBench",Vector2(580,390))
 check(session.count("research_record")==1,"bancada repetida idempotente")
 await hour(9)
 await interact("Ruth",Vector2(1320,955))
 check(session.campaign.ruth=="shelter","Ruth aceita e transição termina")
 await create_timer(0.3).timeout
 await drain()
 check(story.done("door"),"comentário da porta")
 check(not story.ruth.is_in_group("night_enemies") and not story.ruth.has_method("take_damage"),"Ruth não é combatente")
 await hour(22)
 check(not story.rest_obstruction().is_empty(),"Ruth pendente bloqueia sono")
 await interact("Ruth",Vector2(755,700))
 check(story.done("night_one"),"primeira noite")
 await interact("Ruth",Vector2(755,700))
 check(not story.done("night_two"),"repetir conversa não avança noites")
 await rest()
 await hour(9)
 await interact("RepairedChair",Vector2(1690,790))
 check(story.done("revisit"),"retorno diurno e pista registrada")
 await interact("DiningTable",Vector2(510,710))
 check(story.done("table_set"),"dois lugares preparados pelo jogador")
 # Troca de cena preserva escolhas, posições lógicas e itens.
 world.queue_free()
 await process_frame
 await load_world()
 check(session.campaign.choices.approach==("insist" if "alternate" in OS.get_cmdline_user_args() else "distance") and story.ruth.visible,"estado preservado na troca de cena")
 var ruth_count := 0
 for node in get_nodes_in_group("interactables"):
  if node.name=="Ruth": ruth_count+=1
 check(ruth_count==1 and not world.get_node("Actors/ResearchSample").visible,"Ruth única e coleta não reaparece")
 await hour(22)
 await interact("Ruth",Vector2(750,565))
 check(story.done("night_two"),"segunda noite")
 session.advance_minutes(1440*3,"debug")
 story.evaluate()
 check(story.pending_night().is_empty(),"salto de dias não dispensa descanso entre encontros")
 await rest()
 await interact("BedsideCabinet",Vector2(735,340))
 await interact("ResearchBench",Vector2(580,390))
 await hour(22)
 await interact("Ruth",Vector2(750,565))
 check(story.done("night_three") and session.count("ruth_sample"),"terceira noite e consentimento")
 await interact("ResearchBench",Vector2(580,390))
 check(story.done("exam") and not story.ruth.visible and session.player_health==hp,"exame e fuga sem derrota")
 await interact("ResearchBench",Vector2(580,390))
 check(session.count("exam_record")==1,"exame único")
 await interact("DiningTable",Vector2(510,710))
 check(story.done("absence") and not session.count("letter"),"ausência percebida antes da carta")
 await interact("DiningTable",Vector2(510,710))
 bag = world.get_node("InventoryUI")
 bag.open_inventory()
 bag.select("letter")
 bag.open_document()
 check(story.done("letter_read") and bag.reading.text.contains("meia-lua"),"carta liga marido à pista obrigatória")
 bag.open_document()
 check(session.count("letter")==1,"releitura preserva carta")
 bag.close_inventory()
 await interact("ResearchBench",Vector2(580,390))
 check(story.done("medicine"),"medicação reinterpreta pesquisa")
 await interact("BedsideCabinet",Vector2(735,340))
 check(story.done("bag_packed") and not story.done("captured"),"lembrança não dispara todo o final")
 await interact("DepartureBag",Vector2(740,770))
 check(story.done("hesitation") and not story.done("captured"),"controle retorna depois da hesitação")
 await interact("ShelterDoor",Vector2(672,800))
 check(story.done("captured") and player.position.x>1472,"captura muda de ambiente")
 await interact("Ruth",Vector2(1860,755))
 check(story.done("ending") and session.clock_blocks.has("campaign_complete"),"final alcançado, mundo suspenso")
 check(root.get_node("GameFlow").mode!="defeat","captura não usa derrota")
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/still-human-campaign-ending.png")
 root.get_node("GameFlow").request_new_game()
 if root.get_node("GameFlow").mode=="confirm_new": root.get_node("GameFlow").start_new_game()
 await create_timer(0.4).timeout
 check(session.campaign.chapter==1 and session.campaign.events.is_empty() and session.campaign.choices.is_empty() and session.documents.is_empty() and session.clock_blocks.is_empty(),"nova partida limpa campanha e bloqueios")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
