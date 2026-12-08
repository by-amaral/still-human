extends Node
const Store = preload("res://scripts/checkpoint_store.gd")
const WORLD := "res://scenes/neighborhood.tscn"
const MENU := "res://scenes/main_menu.tscn"
var store := Store.new()
var ui: CanvasLayer
var mode := ""
var return_page := "menu"
var active_game := false
var loading := false
var autosave_enabled := true
var debug_session := false
var pending_save := false
var fresh_campaign := false
var last_snapshot: Dictionary = {}
var saved_focus: WeakRef
var input_until := 0
var poll := 0.0
var error_notice := ""
@onready var session = get_node("/root/InventorySession")
@onready var sound = get_node("/root/Soundscape")

func _ready() -> void:
 process_mode = Node.PROCESS_MODE_ALWAYS
 get_tree().auto_accept_quit = false
 # Scripts de testes existentes nunca escrevem no slot pessoal.
 autosave_enabled = not ("--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args())
 if not autosave_enabled: store.path = "user://tests/legacy/checkpoint.json"
 ui = preload("res://scripts/shell_ui.gd").new()
 add_child(ui)
 session.rest_finished.connect(func(): request_checkpoint())
 if OS.is_debug_build() and "--checkpoint-test" in OS.get_cmdline_user_args(): configure_test_slot("user://tests/manual")

func configure_test_slot(directory: String) -> void:
 assert(directory.begins_with("user://tests/") and directory.length()>13)
 DirAccess.make_dir_recursive_absolute(directory)
 store.path = directory+"/checkpoint.json"
 sound.settings_path = directory+"/preferences.cfg"
 sound.load_settings()
 autosave_enabled = true

func _process(delta: float) -> void:
 if loading or not active_game: return
 poll -= delta
 if poll>0: return
 poll = 0.25
 update_tutorial()
 if pending_save and stable(): save_now()

func request_checkpoint() -> void:
 if autosave_enabled and active_game and not debug_session: pending_save = true

func stable() -> bool:
 if not active_game or loading or debug_session or get_tree().paused or session.clock_blocks.keys().any(func(key): return key!="captivity") or session.resting or session.player_health<=0: return false
 var world = session.active_world
 if not is_instance_valid(world): return false
 var player = world.get_node("Actors/Player")
 var weapon = player.get_node("Combat")
 if weapon.busy() or weapon.hurt_time>0 or weapon.immune_time>0 or player.velocity.length()>1: return false
 if world.get_node("Campaign").ruth.moving: return false
 var chair_motion: Tween = world.get_node("Campaign").staging.chair_motion
 if chair_motion and chair_motion.is_running(): return false
 if world.get_node("Campaign").busy or session.campaign.events.get("ending",false): return false
 for door_name in ["ShelterDoor","NeighborDoor"]:
  if world.get_node("Actors/"+door_name).is_moving: return false
 var combat = world.get_node("CombatWorld")
 if not combat.navigation_ready or not combat.free_point(player.position): return false
 for enemy in get_tree().get_nodes_in_group("night_enemies"):
  if enemy.health>0 and (enemy.state in ["windup","active","recovery","stagger"] or enemy.position.distance_to(player.position)<360): return false
 return true

func snapshot() -> Dictionary:
 var player = session.active_world.get_node("Actors/Player")
 var enemies := {}
 for id in session.enemies:
  var record: Dictionary = session.enemies[id]
  enemies[id] = {"health":record.health,"retired":record.get("retired",false),"position":[record.position.x,record.position.y],"home":[record.home.x,record.home.y]}
 return {"version":Store.VERSION,"scene":WORLD,"position":[player.position.x,player.position.y],"health":session.player_health,"minutes":session.elapsed_minutes,"energy":session.energy,"stacks":session.stacks.duplicate(true),"documents":session.documents.duplicate(),"remaining":session.remaining.duplicate(true),"repaired":session.repaired.duplicate(true),"doors":session.doors.duplicate(true),"campaign":session.campaign.duplicate(true),"tutorial":session.tutorial.duplicate(true),"enemies":enemies,"flashlight":player.flashlight.enabled}

func save_now() -> bool:
 if not autosave_enabled or not stable(): return false
 var data := snapshot()
 if not store.write_checkpoint(data,fresh_campaign):
  pending_save = false
  feedback("Checkpoint não gravado. "+store.last_message)
  return false
 last_snapshot = data.duplicate(true)
 pending_save = false
 fresh_campaign = false
 feedback("Checkpoint salvo.")
 return true

func has_unsaved_progress() -> bool:
 if not active_game or not is_instance_valid(session.active_world): return false
 if last_snapshot.is_empty(): return true
 return JSON.stringify(snapshot())!=JSON.stringify(last_snapshot)

func feedback(text: String) -> void:
 var hud = get_tree().get_first_node_in_group("game_hud")
 if hud: hud.feedback(text)

func update_tutorial() -> void:
 if not session.clock_blocks.is_empty() or get_tree().paused or not is_instance_valid(session.active_world): return
 var world = session.active_world
 if not session.tutorial.get("movement",false):
  tip("movement","Mova-se com WASD ou setas. O mouse orienta o olhar.")
 elif not session.tutorial.get("interact",false) and is_instance_valid(world.get_node("Interaction").target):
  tip("interact","E interage com o objeto indicado. Esc fecha os painéis.")
 elif not session.tutorial.get("inventory",false) and (not session.stacks.is_empty() or not session.documents.is_empty()):
  tip("inventory","I abre a mochila. Documentos podem ser relidos sem serem consumidos.")
 elif not session.tutorial.get("attack",false) and session.hour()>=17 and safe_for_hint():
  tip("attack","Clique esquerdo: porrete na direção do olhar. Há uma preparação antes do golpe; mantenha distância das ameaças.")


func safe_for_hint() -> bool:
 var player = session.active_world.get_node("Actors/Player")
 for enemy in get_tree().get_nodes_in_group("night_enemies"):
  if enemy.health>0 and enemy.position.distance_to(player.position)<360: return false
 return true

func tip(id: String, text: String) -> void:
 session.tutorial[id] = true
 feedback(text)

func attack_input_allowed() -> bool:
 return not loading and not ui.screen.visible and Time.get_ticks_msec()>=input_until

func show_menu() -> void:
 mode = "menu"
 ui.clear("STILL HUMAN")
 ui.label("Uma casa. Mais uma noite.")
 var result := store.read_checkpoint()
 var valid: bool = result.has("data")
 if valid: ui.label("Checkpoint · capítulo %d · dia %d" % [result.data.campaign.chapter,int(result.data.minutes/1440)+1])
 elif FileAccess.file_exists(store.path) or FileAccess.file_exists(store.path+".bak"): ui.label(result.error)
 if result.has("warning"): ui.label(result.warning)
 if not error_notice.is_empty(): ui.label(error_notice)
 ui.button("Continuar",load_checkpoint,not valid)
 ui.button("Nova partida",request_new_game)
 ui.button("Configurações",func(): show_settings("menu"))
 ui.button("Controles",func(): show_controls("menu"))
 ui.button("Créditos",show_credits)
 if not OS.has_feature("web"): ui.button("Sair",quit_game)
 ui.focus_first()

func open_pause() -> void:
 if loading or session.resting or session.player_health<=0 or session.campaign.events.get("ending",false): return
 if ui.screen.visible: return
 var focus = get_viewport().gui_get_focus_owner()
 saved_focus = weakref(focus) if focus else null
 session.block_clock("pause",true)
 get_tree().paused = true
 sound.stop_actions()
 show_pause()

func show_pause() -> void:
 mode = "pause"
 ui.clear("PAUSA")
 ui.button("Retomar",resume)
 ui.button("Configurações",func(): show_settings("pause"))
 ui.button("Controles",func(): show_controls("pause"))
 ui.button("Voltar ao menu",request_menu)
 ui.focus_first()

func resume() -> void:
 ui.screen.hide()
 mode = ""
 session.block_clock("pause",false)
 get_tree().paused = false
 input_until = Time.get_ticks_msec()+180
 call_deferred("restore_focus")

func restore_focus() -> void:
 if saved_focus and is_instance_valid(saved_focus.get_ref()) and saved_focus.get_ref().is_inside_tree(): saved_focus.get_ref().grab_focus()

func show_settings(origin: String) -> void:
 return_page = origin
 mode = "settings"
 ui.clear("CONFIGURAÇÕES")
 ui.slider("Volume geral",sound.settings.master,func(v): sound.set_preference("master",v))
 ui.slider("Efeitos",sound.settings.effects,func(v): sound.set_preference("effects",v))
 ui.slider("Ambiente",sound.settings.ambience,func(v): sound.set_preference("ambience",v))
 if not OS.has_feature("web") and DisplayServer.get_name()!="headless":
  ui.toggle("Tela cheia",sound.settings.fullscreen,func(v): sound.set_preference("fullscreen",v))
 ui.toggle("Reduzir flashes de dano",sound.settings.reduce_flashes,func(v): sound.set_preference("reduce_flashes",v))
 ui.button("Voltar",back)
 ui.focus_first()

func show_controls(origin: String) -> void:
 return_page = origin
 mode = "controls"
 ui.clear("CONTROLES")
 var lines: Array[String] = []
 for pair in [["move_up","Mover para cima"],["move_left","Mover para a esquerda"],["move_down","Mover para baixo"],["move_right","Mover para a direita"],["interact","Interagir"],["toggle_flashlight","Lanterna"]]:
  var keys: Array[String] = []
  for event in InputMap.action_get_events(pair[0]):
   if event is InputEventKey: keys.append(OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode))
  lines.append(pair[1]+": "+" / ".join(keys))
 lines.append("Mouse: direção do olhar\nBotão esquerdo: porrete\nI: mochila\nEsc: fechar documento, mochila ou pausar\nEnter / clique: avançar fala\nTab / setas: navegar nos menus")
 ui.label("\n".join(lines))
 ui.button("Voltar",back)
 ui.focus_first()

func show_credits() -> void:
 return_page = "menu"
 mode = "credits"
 ui.clear("CRÉDITOS")
 ui.label("STILL HUMAN · Guilherme Amaral\nProjeto de adaptação de Eu Sou a Lenda, de Richard Matheson.\n\nArte provisória gerada para o projeto. Efeitos sonoros originais sintetizados com Python, sem amostras de terceiros. Código-fonte dos sons: tools/make_audio.py.\n\nGodot Engine · licença MIT\nEfeitos sob licença MIT do projeto.\nRecursos e licenças detalhados em assets/CREDITS.md e LICENSE.")
 ui.button("Voltar",back)
 ui.focus_first()

func back() -> void:
 if return_page=="pause": show_pause()
 elif return_page=="defeat": show_defeat()
 elif return_page=="ending": show_ending()
 else: show_menu()

func request_new_game() -> void:
 var exists := FileAccess.file_exists(store.path) or FileAccess.file_exists(store.path+".bak") or active_game
 if not exists:
  start_new_game()
  return
 return_page = mode if mode in ["menu","defeat","ending"] else "pause"
 mode = "confirm_new"
 ui.clear("COMEÇAR DE NOVO?")
 ui.label("O progresso anterior será substituído pelo início da campanha. Suas configurações serão mantidas.")
 ui.button("Cancelar",back)
 ui.button("Iniciar nova campanha",start_new_game)
 ui.focus_first()

func request_menu() -> void:
 return_page = mode if mode in ["pause","defeat","ending"] else "pause"
 mode = "confirm_menu"
 ui.clear("VOLTAR AO MENU")
 ui.label("A retomada será pelo último checkpoint. O progresso posterior será perdido." if has_unsaved_progress() else "Você poderá continuar pelo último checkpoint.")
 ui.button("Cancelar",back)
 ui.button("Voltar ao menu",go_menu)
 ui.focus_first()

func show_defeat() -> void:
 mode = "defeat"
 ui.clear("A NOITE TERMINOU AQUI")
 ui.label("Neville não resistiu. Retomar restaura o mundo inteiro ao último checkpoint.")
 var result := store.read_checkpoint()
 if result.has("warning"): ui.label(result.warning)
 ui.button("Retomar último checkpoint",load_checkpoint,not result.has("data"))
 ui.button("Reiniciar campanha",request_new_game)
 ui.button("Voltar ao menu",request_menu)
 ui.focus_first()

func show_ending() -> void:
 mode = "ending"
 ui.clear("STILL HUMAN / FIM")
 ui.label("Amanheceu.\n\nFim da campanha.\n\nContinuar retorna ao último checkpoint anterior ao desfecho.")
 ui.button("Nova partida",request_new_game)
 ui.button("Voltar ao menu",request_menu)
 ui.focus_first()

func remove_world() -> void:
 sound.stop_actions()
 active_game = false
 get_tree().paused = false
 var old = get_tree().current_scene
 get_tree().current_scene = null
 if is_instance_valid(old): old.free()
 session.active_world = null

func start_new_game() -> void:
 if loading: return
 loading = true
 ui.screen.hide()
 remove_world()
 session.new_game()
 debug_session = false
 last_snapshot.clear()
 fresh_campaign = true
 await install_world({},true)

func load_checkpoint() -> void:
 if loading: return
 # Só altera a sessão depois de validar o documento inteiro.
 var result := store.read_checkpoint()
 if not result.has("data"):
  var origin := mode
  mode = "load_error"
  return_page = origin
  ui.clear("NÃO FOI POSSÍVEL CONTINUAR")
  ui.label(result.error+" O arquivo foi preservado.")
  ui.button("Voltar",back)
  ui.focus_first()
  return
 loading = true
 ui.screen.hide()
 var data: Dictionary = result.data
 remove_world()
 restore_data(data)
 debug_session = false
 last_snapshot = data.duplicate(true)
 fresh_campaign = false
 pending_save = false
 await install_world(data,false)
 if result.has("warning"): feedback(result.warning)

func restore_data(data: Dictionary) -> void:
 session.stacks.clear()
 for stack in data.stacks: session.stacks.append({"id":stack.id,"amount":int(stack.amount)})
 session.documents.assign(data.documents)
 session.remaining = data.remaining.duplicate(true)
 session.repaired = data.repaired.duplicate(true)
 session.doors = data.doors.duplicate(true)
 session.campaign = data.campaign.duplicate(true)
 for id in ["chapter","rests","last_rest","last_night"]: session.campaign[id] = int(session.campaign[id])
 session.tutorial = data.tutorial.duplicate(true)
 session.player_health = int(data.health)
 session.energy = int(data.energy)
 session.elapsed_minutes = data.minutes
 session.enemies.clear()
 for id in data.enemies:
  var record: Dictionary = data.enemies[id]
  session.enemies[id] = {"health":int(record.health),"retired":record.retired,"position":Vector2(record.position[0],record.position[1]),"home":Vector2(record.home[0],record.home[1])}
 session.notices.clear()
 session.clock_blocks.clear()
 session.resting = false
 session.debug_speed = 1.0
 session.inside_shelter = false
 session.shelter_door_closed = false
 session.last_shelter = ""

func install_world(data: Dictionary, new_campaign: bool) -> void:
 session.block_clock("loading",true)
 get_tree().paused = true
 var world = load(WORLD).instantiate()
 get_tree().root.add_child(world)
 get_tree().current_scene = world
 var player = world.get_node("Actors/Player")
 player.controls_enabled = false
 var target := Vector2(720,760) if data.is_empty() else Vector2(data.position[0],data.position[1])
 player.position = target
 await get_tree().physics_frame
 await get_tree().physics_frame
 var combat = world.get_node("CombatWorld")
 if not combat.free_point(target):
  # Validação física independente da validação JSON; entrada conhecida e livre no abrigo.
  player.position = Vector2(1850,770) if session.campaign.events.get("captured",false) else Vector2(780,430)
  error_notice = "O ponto salvo estava obstruído. Retomada em um ponto seguro do abrigo."
 if not data.is_empty(): player.flashlight.enabled = data.flashlight
 player.velocity = Vector2.ZERO
 player.get_node("Combat").stage = "idle"
 player.get_node("Camera2D").reset_smoothing()
 var cycle = world.get_node("DayCycle")
 cycle.update_protection()
 cycle.update_clock()
 cycle.apply_light()
 world.get_node("Campaign").evaluate()
 world.get_node("HUD").clear_feedback()
 session.clock_blocks.clear()
 session.resting = false
 world.get_node("Interaction").panel_open = false
 player.controls_enabled = true
 world.get_node("Campaign").restore_presentation()
 get_tree().paused = false
 active_game = true
 loading = false
 mode = ""
 input_until = Time.get_ticks_msec()+180
 if new_campaign: request_checkpoint()
 if not error_notice.is_empty(): feedback(error_notice); error_notice = ""

func go_menu() -> void:
 if loading: return
 loading = true
 pending_save = false
 remove_world()
 session.clock_blocks.clear()
 ui.screen.hide()
 get_tree().change_scene_to_file(MENU)
 loading = false

func _input(event: InputEvent) -> void:
 if ui.screen.visible:
  if event.is_action_pressed("ui_cancel") and not event.is_echo():
   if mode=="pause": resume()
   elif mode in ["settings","controls","credits","confirm_new","confirm_menu","load_error"]: back()
   get_viewport().set_input_as_handled()
  elif event is InputEventKey and event.pressed and event.physical_keycode in [KEY_E,KEY_I,KEY_F]: get_viewport().set_input_as_handled()
 elif OS.is_debug_build() and active_game and event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed and event.shift_pressed:
  if event.physical_keycode==KEY_F5:
   request_checkpoint()
   feedback("Gravação desativada nesta sessão de capítulo em debug." if debug_session else "Checkpoint solicitado; será gravado quando estiver seguro e parado.")
   get_viewport().set_input_as_handled()
  elif event.physical_keycode==KEY_F12 and store.path.begins_with("user://tests/"):
   session.active_world.get_node("Actors/Player/Combat").take_damage(1000,Vector2.ZERO)
   get_viewport().set_input_as_handled()

func quit_game(exit_code: int = 0) -> void:
 loading = true
 sound.stop_everything()
 # Dá ao mixer uma atualização para liberar playbacks antes de remover os recursos.
 await get_tree().create_timer(0.15,true).timeout
 get_tree().quit(exit_code)

func _notification(what: int) -> void:
 if what==NOTIFICATION_WM_CLOSE_REQUEST: quit_game()
