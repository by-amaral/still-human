extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
 print("PASS: " if ok else "FAIL: ",label)
 if not ok: failures+=1
func capture(name: String) -> void:
 await process_frame
 await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().get_width()==int(name.get_slice("-",1)),"captura acompanha resolução: "+name)
 root.get_texture().get_image().save_png("/tmp/still-human-"+name+".png")
func run() -> void:
 var flow = root.get_node("GameFlow")
 flow.configure_test_slot("user://tests/interface_visual")
 var session = root.get_node("InventorySession")
 session.game_minutes_per_second = 0
 var width: int = 1920 if "1080p" in OS.get_cmdline_user_args() else 1280
 await create_timer(0.3).timeout
 if width==1920:
  DisplayServer.window_set_size(Vector2i(1280,720))
  await create_timer(0.2).timeout
  DisplayServer.window_set_size(Vector2i(1920,1080))
  await create_timer(0.3).timeout
 flow.show_menu()
 await capture("menu-%d" % width)
 check(is_instance_valid(root.gui_get_focus_owner()),"menu tem foco de teclado")
 var focus_before = root.gui_get_focus_owner()
 var tab := InputEventKey.new()
 tab.keycode = KEY_TAB
 tab.physical_keycode = KEY_TAB
 tab.pressed = true
 Input.parse_input_event(tab)
 await process_frame
 check(root.gui_get_focus_owner()!=focus_before,"Tab avança foco")
 tab.pressed = false
 Input.parse_input_event(tab)
 flow.show_settings("menu")
 await capture("settings-%d" % width)
 var last = flow.ui.content.get_child(flow.ui.content.get_child_count()-1)
 check(last.get_global_rect().end.y<=root.get_visible_rect().size.y,"configurações cabem na tela")
 flow.show_controls("menu")
 await capture("controls-%d" % width)
 await flow.start_new_game()
 await create_timer(0.6).timeout
 await capture("hud-%d" % width)
 flow.open_pause()
 await capture("pause-%d" % width)
 check(root.get_texture().get_image().get_width()==width,"resolução solicitada foi renderizada")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
