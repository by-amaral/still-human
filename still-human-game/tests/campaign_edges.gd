extends "res://tests/campaign_playthrough.gd"
func run() -> void:
 session = root.get_node("InventorySession")
 session.new_game()
 session.game_minutes_per_second = 0
 await load_world()
 for chapter in range(1,7):
  story.debug_chapter(chapter)
  await create_timer(0.2).timeout
  world = current_scene
  story = world.get_node("Campaign")
  player = world.get_node("Actors/Player")
  world.get_node("CombatWorld").enemy_limit = 0
  check(session.campaign.chapter==chapter,"debug prepara capítulo %d" % chapter)
  if chapter>1: check(session.repaired.get("shelter_north_window",false) and story.done("first_rest"),"debug prepara abrigo e descanso")
  if chapter>2: check(session.count("sample") and session.count("chair_record") and session.count("neighbor_note"),"debug prepara evidências")
  if chapter>3: check(story.done("research"),"debug prepara pesquisa")
  if chapter>4: check(story.ruth.visible and session.campaign.ruth=="shelter","debug prepara Ruth")
  if chapter>5: check(session.count("ruth_sample") and story.done("night_three"),"debug prepara consentimento")
 # Nenhum encontro começa enquanto o jogador golpeia.
 var weapon = player.get_node("Combat")
 check(weapon.start_attack(),"golpe de teste inicia")
 check(not story.try_interact(world.get_node("Actors/ResearchBench")) and not story.busy,"interação rejeitada durante ataque")
 await create_timer(0.7).timeout
 # Suspensão também cancela um golpe inimigo pronto para acertar.
 var combat = world.get_node("CombatWorld")
 player.position = Vector2(1120,1180)
 var enemy = combat.spawn("edge:attack",Vector2(1190,1180),60,Vector2(2100,1320))
 enemy.position = Vector2(1150,1180)
 enemy.state = "windup"
 enemy.timer = 0.01
 enemy.strike_direction = Vector2.LEFT
 var hp: int = session.player_health
 story.run_event("photo",false)
 check(enemy.state=="recovery" and enemy.timer>1,"golpe pendente cancelado")
 var bag = world.get_node("InventoryUI")
 bag.open_inventory()
 check(not bag.screen.visible,"mochila não sobrepõe diálogo")
 await drain()
 await create_timer(0.2).timeout
 check(session.player_health==hp,"retomada não acerta golpe congelado")
 # Interrupção de cena não deixa bloqueios ou duplica Ruth.
 story.run_event("photo",false)
 world.queue_free()
 await process_frame
 await load_world()
 check(not session.clock_blocks.has("narrative") and player.controls_enabled,"troca de cena libera bloqueio narrativo")
 # Bancada: cancelar seleção preserva consentimento e não executa exame.
 story.bench()
 story.ui.actions.get_child(0).pressed.emit()
 await process_frame
 check(not story.done("exam") and not story.busy and session.count("ruth_sample"),"cancelar bancada preserva evidência")
 # Interrompe depois do exame confirmado, antes de terminar o despertar.
 story.run_event("exam")
 var deadline := Time.get_ticks_msec()+20000
 while not story.done("exam") and Time.get_ticks_msec()<deadline:
  if story.ui.panel.visible: story.ui.actions.get_child(0).pressed.emit()
  await process_frame
 check(story.done("exam") and not story.done("wake"),"exame confirmado antes da interrupção")
 world.queue_free()
 await process_frame
 await load_world()
 await create_timer(0.3).timeout
 await drain()
 check(story.done("exam") and story.done("wake") and session.count("exam_record")==1,"despertar recuperado sem repetir exame")
 check(session.campaign.ruth=="gone","fuga preservada após interrupção")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
