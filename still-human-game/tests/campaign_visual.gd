extends "res://tests/campaign_playthrough.gd"
func capture(id: String) -> void:
 if DisplayServer.get_name()=="headless": return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/still-human-revision-"+id+".png")
func run() -> void:
 session = root.get_node("InventorySession")
 session.new_game()
 session.game_minutes_per_second = 0
 await load_world()
 story.debug_chapter(6)
 await create_timer(0.4).timeout
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 world.get_node("CombatWorld").enemy_limit = 0
 player.position = Vector2(580,390)
 player.get_node("Camera2D").reset_smoothing()
 story.suspend()
 story.ui.inspect_evidence(true)
 await capture("comparison")
 story.ui.actions.get_child(0).pressed.emit()
 await story.staging.move_ruth("bench")
 check(story.ruth.position.is_equal_approx(Vector2(635,400)),"Ruth alcança bancada real")
 await capture("bench")
 story.release()
 story.run_event("exam")
 await drain()
 story.mark("absence")
 story.evidence("letter")
 story.mark("letter_read")
 story.evidence("medication")
 story.mark("medicine")
 story.data.choices.keepsake = "book"
 story.mark("bag_packed")
 story.mark("hesitation")
 story.enter_captivity()
 await create_timer(0.7).timeout
 check(world.get_node("CombatWorld").free_point(player.position),"chegada ao cativeiro livre de caixas")
 await capture("captivity")
 story.run_event("ending")
 await drain()
 check(story.done("ending") and is_equal_approx(session.hour(),6.0),"encerramento chega ao amanhecer")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
