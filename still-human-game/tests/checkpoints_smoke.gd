extends "res://tests/campaign_playthrough.gd"
var flow: Node
var audio_system: Node
var expected: Dictionary
func run() -> void:
 session = root.get_node("InventorySession")
 flow = root.get_node("GameFlow")
 audio_system = root.get_node("Soundscape")
 flow.configure_test_slot("user://tests/checkpoint_roundtrip")
 session.game_minutes_per_second = 0
 if "read" in OS.get_cmdline_user_args():
  await flow.load_checkpoint()
  await create_timer(0.4).timeout
  check_state()
  audio_system.load_settings()
  check(audio_system.settings.master==0 and AudioServer.is_bus_mute(0),"preferências persistem em outro processo e zero silencia")
  print("RESULT: ",failures)
  root.get_node("GameFlow").quit_game(failures)
  return
 # Limpa somente os arquivos da pasta de teste explicitamente isolada.
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  if FileAccess.file_exists(flow.store.path+suffix): DirAccess.remove_absolute(flow.store.path+suffix)
 flow.show_menu()
 check(flow.ui.content.get_child(2).disabled,"Continuar desabilitado sem checkpoint")
 flow.start_new_game()
 await create_timer(0.6).timeout
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 world.get_node("CombatWorld").enemy_limit = 0
 check(flow.store.read_checkpoint().has("data"),"checkpoint inicial gravado depois da inicialização")
 await interact("YardBoards",Vector2(1060,610))
 await interact("StreetBoards",Vector2(1540,1040))
 await interact("ShelterWindow",Vector2(452,270))
 session.player_health = 73
 player.position = Vector2(780,430)
 await hour(22)
 await drain()
 await rest()
 await create_timer(0.5).timeout
 check(flow.store.read_checkpoint().has("data"),"descanso gera checkpoint válido")
 expected = flow.store.read_checkpoint().data.duplicate(true)
 check(expected.campaign.chapter==2 and expected.health==73 and expected.repaired.shelter_north_window,"snapshot contém objetivo, reparo e vida exata")
 var wood: int = session.count("wood")
 session.consume("wood",1)
 session.add("food",2)
 session.remaining.street_boards_b = 4
 session.repaired.clear()
 session.campaign.choices.approach = "insist"
 session.elapsed_minutes += 60
 var saved_wood := 0
 for stack in expected.stacks:
  if stack.id=="wood": saved_wood += int(stack.amount)
 check(saved_wood==wood,"snapshot independente de alterações posteriores")
 player.get_node("Combat").take_damage(1000,Vector2.ZERO)
 check(flow.mode=="defeat" and session.player_health==0,"derrota oferece menu próprio")
 check(not flow.save_now(),"morte não substitui checkpoint")
 await flow.load_checkpoint()
 await create_timer(0.4).timeout
 check_state()
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 # Prioridade de Esc e pausa sobre conversa sem alterar a posição da fala.
 var bag = world.get_node("InventoryUI")
 session.add("neighbor_note",1)
 bag.open_inventory()
 bag.select("neighbor_note")
 bag.open_document()
 send_escape()
 await process_frame
 check(not bag.reader.visible and bag.screen.visible and not paused,"Esc fecha somente documento")
 send_escape()
 await process_frame
 check(not bag.screen.visible and not paused,"Esc seguinte fecha somente mochila")
 var enemy = world.get_node("CombatWorld").spawn("2:0",Vector2(2100,1320),60,Vector2(2100,1320))
 enemy.state = "windup"
 enemy.timer = 0.5
 var enemy_timer: float = enemy.timer
 send_escape()
 await process_frame
 check(paused and flow.mode=="pause","Esc em jogo abre pausa")
 var time_before: float = session.elapsed_minutes
 await create_timer(0.2).timeout
 check(session.elapsed_minutes==time_before and enemy.timer==enemy_timer,"pausa congela relógio e preparação do inimigo")
 enemy.queue_free()
 session.enemies.erase("2:0")
 send_escape()
 await process_frame
 check(not paused and not player.get_node("Combat").start_attack(),"retomar não permite golpe do clique de fechar")
 await create_timer(0.2).timeout
 story.run_event("photo",false)
 var line: int = story.ui.cursor
 send_escape()
 await process_frame
 check(paused and flow.mode=="pause" and story.ui.cursor==line,"pausa sobre diálogo preserva fala")
 send_escape()
 await process_frame
 check(not paused and story.busy and session.clock_blocks.has("narrative"),"retomar preserva bloqueio narrativo")
 check(not flow.save_now(),"não grava diálogo em andamento")
 await drain()
 # Teste de volumes e sons sem inferir audição a partir do driver.
 audio_system.set_preference("master",0.0)
 check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")),"volume zero silencia bus")
 var before_bytes := FileAccess.get_file_as_string(flow.store.path)
 audio_system.set_preference("effects",0.31)
 check(FileAccess.get_file_as_string(flow.store.path)==before_bytes,"preferências não alteram checkpoint")
 var loops: int = audio_system.loops.size()
 session.clock_changed.emit()
 session.clock_changed.emit()
 check(audio_system.loops.size()==loops and loops==3,"ambientes únicos")
 var weapon = player.get_node("Combat")
 await create_timer(0.8).timeout
 var impacts: int = audio_system.played.get("impact",0)
 weapon.start_attack()
 await create_timer(0.8).timeout
 check(audio_system.played.get("swing",0)>0 and audio_system.played.get("impact",0)==impacts,"golpe no ar não produz impacto")
 flow.open_pause()
 for voice in audio_system.voices: check(not voice.playing,"pausa interrompe efeito obsoleto")
 flow.resume()
 # Cancelar a nova partida nunca toca no arquivo.
 before_bytes = FileAccess.get_file_as_string(flow.store.path)
 flow.open_pause()
 flow.request_new_game()
 flow.back()
 check(FileAccess.get_file_as_string(flow.store.path)==before_bytes,"cancelar nova partida preserva checkpoint")
 flow.resume()
 # Proteção contra dados arbitrários, versão e estado terminal.
 var bad: Dictionary = expected.duplicate(true)
 bad.scene = "res://evil.gd"
 check(not flow.store.validate(bad).is_empty(),"cena desconhecida rejeitada")
 bad = expected.duplicate(true)
 bad.version = 99
 check(not flow.store.validate(bad).is_empty(),"versão incompatível rejeitada")
 bad = expected.duplicate(true)
 bad.health = 0
 check(not flow.store.validate(bad).is_empty(),"snapshot morto rejeitado")
 bad = expected.duplicate(true)
 bad.campaign.events.ending = true
 check(not flow.store.validate(bad).is_empty(),"snapshot terminal rejeitado")
 # Backup e corrupção apenas no slot de testes.
 check(flow.store.write_checkpoint(expected),"snapshot de referência escrito")
 var file := FileAccess.open(flow.store.path,FileAccess.WRITE)
 file.store_string("{corrompido")
 file.close()
 var recovered: Dictionary = flow.store.read_checkpoint()
 check(recovered.has("data") and recovered.has("warning"),"backup válido recupera arquivo corrompido")
 check(FileAccess.get_file_as_string(flow.store.path)=="{corrompido","leitura não apaga arquivo inválido")
 file = FileAccess.open(flow.store.path+".bak",FileAccess.WRITE)
 file.store_string("[]")
 file.close()
 check(not flow.store.read_checkpoint().has("data"),"dois arquivos inválidos retornam erro sem crash")
 var health_before: int = session.player_health
 await flow.load_checkpoint()
 check(session.player_health==health_before and flow.mode=="load_error","falha de carga não inicia nova partida nem altera sessão")
 # Recria somente o slot de teste para o processo seguinte.
 check(flow.store.write_checkpoint(expected,true),"referência preparada para reabertura")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)

func send_escape() -> void:
 var event := InputEventKey.new()
 event.keycode = KEY_ESCAPE
 event.physical_keycode = KEY_ESCAPE
 event.pressed = true
 Input.parse_input_event(event)

func check_state() -> void:
 check(flow.active_game and not flow.loading,"retomada terminou")
 check(session.player_health==73,"vida restaurada sem cura extra")
 check(session.count("wood")==3 and session.count("food")==0,"inventário inteiro revertido")
 check(session.remaining.get("street_boards_b",-1)==0 and session.repaired.get("shelter_north_window",false),"loot e reparo restaurados")
 check(session.campaign.chapter==2 and session.campaign.choices.is_empty(),"campanha e escolhas restauradas")
 check(session.hour()>=6 and session.hour()<6.01,"horário restaurado")
 var p = current_scene.get_node("Actors/Player")
 check(not p.test_move(p.global_transform,Vector2.ZERO),"entrada segura fora de colisões")
 check(session.clock_blocks.is_empty() and p.get_node("Combat").stage=="idle","bloqueios e ataques antigos removidos")
 check(session.tutorial.get("movement",false),"orientações preservadas")
