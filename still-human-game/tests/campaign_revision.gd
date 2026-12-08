extends "res://tests/campaign_playthrough.gd"
func run() -> void:
 session = root.get_node("InventorySession")
 session.new_game()
 session.game_minutes_per_second = 0
 await load_world()
 var flow = root.get_node("GameFlow")
 flow.active_game = true
 story.debug_chapter(5)
 await create_timer(0.4).timeout
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 world.get_node("CombatWorld").enemy_limit = 0
 player.position = Vector2(780,430)
 await hour(10)
 if story.ruth.moving: await story.ruth.arrived
 story.suspend()
 var previous: Vector2 = story.ruth.position
 story.staging.move_ruth("bench")
 await create_timer(0.2).timeout
 var intermediate: Vector2 = story.ruth.position
 story.sync_ruth()
 check(story.ruth.moving and intermediate!=previous and story.ruth.position==intermediate,"rotina não recoloca Ruth durante tween")
 if story.ruth.moving: await story.ruth.arrived
 story.release()
 if story.ruth.moving: await story.ruth.arrived
 var health: int = session.player_health
 var energy: int = session.energy
 var supplies: Array = session.stacks.duplicate(true)
 check(story.wait_problem().is_empty(),"passagem contextual disponível em abrigo preparado")
 var before: float = session.elapsed_minutes
 story.pass_time()
 # Mudança entre abrir e confirmar deve ser revalidada.
 session.shelter_door_closed = false
 story.ui.actions.get_child(1).pressed.emit()
 await drain()
 check(session.elapsed_minutes==before,"confirmar revalida porta e não avança estado inseguro")
 session.shelter_door_closed = true
 story.pass_time()
 story.ui.actions.get_child(1).pressed.emit()
 await drain()
 check(session.hour()>=19 and story.pending_night()=="night_one" and not story.done("night_one"),"avanço deixa primeira conversa pendente")
 check(session.player_health==health and session.energy==energy and session.stacks==supplies,"organizar não cura nem consome suprimentos")
 check(not story.wait_problem().is_empty(),"conversa pendente impede novo salto")
 # A pista pode ser revista antes da primeira noite, sem prender o descanso seguinte.
 story.mark("revisit")
 await interact("Ruth",Vector2.ZERO)
 check(story.rest_obstruction().is_empty(),"revisita antecipada não bloqueia descanso entre noites")
 story.mark("table_set")
 story.data.choices.music = "lower"
 story.staging.refresh()
 check(story.staging.radio.playing and story.staging.radio.volume_db==-26,"abaixar altera fonte sonora real")
 story.data.choices.music = "off"
 story.staging.refresh()
 check(not story.staging.radio.playing,"desligar interrompe fonte sonora")
 print("RESULT: ",failures)
 flow.quit_game(failures)
