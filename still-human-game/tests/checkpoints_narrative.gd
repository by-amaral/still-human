extends "res://tests/campaign_playthrough.gd"
func run() -> void:
 session = root.get_node("InventorySession")
 var flow = root.get_node("GameFlow")
 flow.configure_test_slot("user://tests/checkpoint_narrative")
 session.game_minutes_per_second = 0
 await flow.start_new_game()
 await create_timer(0.5).timeout
 world = current_scene
 story = world.get_node("Campaign")
 var initial_bytes := FileAccess.get_file_as_string(flow.store.path)
 story.debug_chapter(5)
 await create_timer(0.5).timeout
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 check(flow.debug_session and not flow.save_now() and FileAccess.get_file_as_string(flow.store.path)==initial_bytes,"atalho de capítulo não sobrescreve checkpoint")
 # Autoriza somente este slot de teste a gravar o fixture narrativo.
 flow.debug_session = false
 flow.pending_save = false
 player.position = Vector2(780,430)
 session.player_health = 64
 await create_timer(0.3).timeout
 check(flow.save_now(),"checkpoint noturno com Ruth e pré-requisitos válidos")
 session.campaign.ruth = "gone"
 session.campaign.choices.approach = "insist"
 session.documents.clear()
 await flow.load_checkpoint()
 await create_timer(0.4).timeout
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 check(session.player_health==64 and session.campaign.ruth=="shelter" and session.campaign.choices.approach=="distance","vida, Ruth e escolha restauradas")
 var count := 0
 for node in get_nodes_in_group("interactables"):
  if node.name=="Ruth": count+=1
 check(count==1 and story.ruth.visible and story.ruth.position==Vector2(735,650),"Ruth única no local correto")
 check(story.done("door") and story.done("arrival") and not story.busy,"conversas concluídas não repetem")
 check(not world.get_node("Actors/ResearchSample").visible,"evidência coletada não reaparece")
 check(world.get_node("Ambient").color.is_equal_approx(world.get_node("DayCycle").light_color(session.hour())),"iluminação corresponde ao horário salvo")
 # Fallback físico validado: JSON válido com posição dentro da parede.
 var data: Dictionary = flow.last_snapshot.duplicate(true)
 data.position = [192,400]
 check(flow.store.write_checkpoint(data),"fixture de colisão escrito no slot de teste")
 await flow.load_checkpoint()
 await create_timer(0.3).timeout
 player = current_scene.get_node("Actors/Player")
 check(player.position==Vector2(780,430) and not player.test_move(player.global_transform,Vector2.ZERO),"posição obstruída usa entrada segura")
 # Nova partida mantém preferências e substitui também backup por início retomável.
 var sound = root.get_node("Soundscape")
 sound.set_preference("effects",0.27)
 await flow.start_new_game()
 await create_timer(0.5).timeout
 check(session.campaign.chapter==1 and session.documents.is_empty() and session.repaired.is_empty() and session.player_health==100,"nova partida limpa todos os sistemas")
 check(sound.settings.effects==0.27,"nova partida preserva preferências")
 check(flow.store.read_file(flow.store.path+".bak").data.campaign.chapter==1,"backup de nova partida não ressuscita campanha antiga")
 # Terminal não substitui o último checkpoint retomável.
 story = current_scene.get_node("Campaign")
 var before := FileAccess.get_file_as_string(flow.store.path)
 story.mark("ending")
 story.finish_screen()
 flow.request_checkpoint()
 check(not flow.save_now() and FileAccess.get_file_as_string(flow.store.path)==before and flow.mode=="ending","final preserva checkpoint e apresentação própria")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
