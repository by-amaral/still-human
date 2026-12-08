extends Node
const Content = preload("res://scripts/campaign_dialogue.gd")
const Data = preload("res://scripts/campaign_data.gd")
var ui: CanvasLayer
var ruth: WorldInteractable
var busy := false
var poll := 0.0
var staging: Node
var was_outside := false
var table_note: Sprite2D
var table_bottle: Polygon2D
var table_cloth: Polygon2D
@onready var session = get_node("/root/InventorySession")
@onready var world = get_parent()
@onready var manager = world.get_node("Interaction")
@onready var player = world.get_node("Actors/Player")
@onready var door = world.get_node("Actors/ShelterDoor")
var data: Dictionary:
 get: return session.campaign

func _ready() -> void:
 add_to_group("campaign")
 ui = preload("res://scripts/narrative_ui.gd").new()
 add_child(ui)
 ruth = preload("res://scripts/ruth.gd").new()
 ruth.name = "Ruth"
 world.get_node("Actors").add_child(ruth)
 table_note = Sprite2D.new()
 table_note.texture = load("res://assets/structure/note.svg")
 table_note.scale = Vector2(0.32,0.32)
 table_note.position = Vector2(640,630)
 world.get_node("Actors").add_child(table_note)
 table_bottle = Polygon2D.new()
 table_bottle.polygon = PackedVector2Array([Vector2(-3,-9),Vector2(3,-9),Vector2(3,-5),Vector2(6,-3),Vector2(6,8),Vector2(-6,8),Vector2(-6,-3),Vector2(-3,-5)])
 table_bottle.color = Color("859581")
 table_bottle.position = Vector2(660,630)
 world.get_node("Actors").add_child(table_bottle)
 table_cloth = Polygon2D.new()
 table_cloth.polygon = PackedVector2Array([Vector2(-10,-7),Vector2(11,-6),Vector2(10,8),Vector2(-11,7)])
 table_cloth.color = Color("b4aa8a")
 table_cloth.position = Vector2(650,610)
 world.get_node("Actors").add_child(table_cloth)
 staging = preload("res://scripts/campaign_staging.gd").new()
 add_child(staging)
 add_story_target("TimeDesk","Organizar anotações / passar tempo",Vector2(520,425))
 add_story_target("DepartureBag","Preparar a saída",Vector2(730,798))
 session.rest_finished.connect(rest_completed)
 sync_ruth()
 evaluate()
 restore_presentation()
 if done("ending"): finish_screen()

func _exit_tree() -> void:
 session.block_clock("narrative",false)
 session.block_clock("captivity",false)

func done(id: String) -> bool:
 return data.events.get(id,false)

func mark(id: String) -> void:
 data.events[id] = true

func evidence(id: String) -> void:
 data.evidence[id] = true
 if session.add(id,1)>0: get_node("/root/Soundscape").play_effect("collect",player.position)

func night_key() -> int:
 return session.day_number() - (1 if session.hour() < session.dawn_hour else 0)

func rest_completed() -> void:
 data.rests += 1
 if done("cortman"): mark("first_rest")
 evaluate()

func pending_night() -> String:
 if data.chapter != 5 or not done("door"): return ""
 if not done("night_one"): return "night_one"
 if data.rests <= data.last_rest or night_key() <= data.last_night: return ""
 if not done("night_two") and done("revisit") and done("table_set"): return "night_two"
 if done("night_two") and not done("night_three") and done("family_seen") and done("record_read"): return "night_three"
 return ""

func rest_obstruction() -> String:
 if session.phase() != "Noite": return ""
 if data.chapter == 1 and not done("cortman"): return "É preciso ouvir a voz lá fora. Volte ao abrigo e feche este painel."
 if data.chapter == 5 and (not done("door") or (not pending_night().is_empty() or (done("revisit") and not done("night_two") and data.rests>data.last_rest) or (done("night_two") and data.rests>data.last_rest))): return "Ruth quer conversar. Feche este painel e fale com ela junto à mesa (E)."
 return ""

func _process(delta: float) -> void:
 poll -= delta
 if poll > 0: return
 poll = 0.2
 evaluate()
 if data.ruth=="shelter" and not session.inside_shelter: was_outside = true
 if busy or manager.panel_open or session.resting or get_tree().paused or session.player_health <= 0 or player.get_node("Combat").busy(): return
 if done("captured"): return
 if done("exam") and not done("wake"):
  run_event("wake")
 elif data.chapter == 1 and session.shelter_status() == "Abrigo preparado" and session.phase() == "Noite" and not done("cortman"):
  run_event("cortman")
 elif data.chapter == 5 and session.inside_shelter and session.shelter_door_closed and not done("door"):
  run_event("door")
 elif data.ruth=="shelter" and session.inside_shelter and session.phase()!="Noite":
  if was_outside and done("night_one") and not done("return_notice"):
   was_outside = false
   run_event("return_notice")
  elif done("night_one") and not done("family_question") and player.position.distance_to(ruth.position)<130:
   run_event("family_question")

func evaluate() -> void:
 var chapter: int = data.chapter
 if done("first_rest"): chapter = maxi(chapter,2)
 if chapter >= 2 and session.count("neighbor_note") and session.count("sample") and session.count("chair_record"): chapter = maxi(chapter,3)
 if done("research"): chapter = maxi(chapter,4)
 if done("arrival"): chapter = maxi(chapter,5)
 if done("night_three"): chapter = 6
 if chapter != data.chapter:
  var completed_title: String = Data.TITLES[int(data.chapter)-1]
  data.chapter = chapter
  manager.hud.feedback("Concluído: "+completed_title)
  manager.hud.feedback("Novo capítulo: "+Data.TITLES[chapter-1])
 data.objective = Data.STAGES[chapter-1]
 ui.objective.text = "%d / 6 · %s\n%s" % [chapter,Data.TITLES[chapter-1],objective()]
 sync_ruth()
 var sample = world.get_node("Actors/ResearchSample")
 sample.visible = not session.count("sample")
 if not sample.visible: sample.remove_from_group("interactables")
 table_cloth.visible = done("revisit")
 table_note.visible = done("exam") and not session.count("letter")
 table_bottle.visible = done("exam") and not session.count("medication")
 var table = world.get_node("Actors/DiningTable")
 table.display_name = "Examinar o lugar vazio" if done("wake") and not done("absence") else ("Recolher carta e frasco" if table_note.visible or table_bottle.visible else ("Preparar dois lugares" if done("revisit") and not done("table_set") else "Comer refeição"))
 var bag_target = world.get_node("Actors/DepartureBag")
 if done("bag_packed") and not done("captured"): bag_target.add_to_group("interactables")
 else: bag_target.remove_from_group("interactables")
 staging.refresh()

func objective() -> String:
 match int(data.chapter):
  1:
   if not session.repaired.get("shelter_north_window",false): return "Janela junto ao fogão: reúna 3 tábuas e repare."
   if not done("cortman"): return "Feche a porta. Anotações junto à bancada: preparar a noite."
   return "Descanse na cama até amanhecer."
  2: return "Casa vizinha: bilhete %s · lâmina etiquetada %s · cadeira %s" % [check("neighbor_note"),check("sample"),check("chair_record")]
  3:
   if not done("sample_examined"): return "Bancada: examine a etiqueta e a lâmina."
   if not done("sample_compared"): return "Bancada: compare as duas fichas do posto."
   return "Bancada: registre a diferença e os limites."
  4: return "Encontre a mulher de dia entre as casas. Às 06h, pode organizar as anotações até as 07h."
  5:
   if not done("door"): return "Feche a porta. Mostre a barra a Ruth."
   if not done("night_one"): return "Converse com Ruth à noite. Nas anotações, pode preparar o abrigo até as 19h."
   if data.rests<=data.last_rest: return "Descanse na cama antes do próximo encontro."
   if not done("revisit"): return "De dia, compare o bilhete com a ficha na casa vizinha. Examine a cadeira."
   if not done("table_set"): return "À mesa do abrigo: prepare dois lugares."
   if done("night_two") and not done("family_seen"): return "Examine a fotografia ao lado da cama."
   if done("night_two") and not done("record_read"): return "Bancada: releia o registro das suas saídas."
   return "Converse com Ruth à noite. As anotações permitem passar o tempo restante."
  6:
   if done("captured"): return "Ruth está do outro lado da sala. Fale com ela."
   if not done("exam"): return "Bancada: combine a posição de Ruth e examine a amostra."
   if not done("absence"): return "Veja o lugar de Ruth à mesa."
   if not done("letter_read"): return "Mesa: recolha a carta e leia em I → Documentos."
   if not done("medicine"): return "Compare o frasco e a pesquisa na bancada."
   if not done("bag_packed"): return "Preparar a partida: escolha uma lembrança junto à cama."
   if not done("hesitation"): return "A bolsa está junto à porta. Termine de preparar a saída."
   return "Há outras vozes lá fora. Aproxime-se da porta."
 return ""

func check(id: String) -> String:
 return "✓" if session.count(id) else "○"

func sync_ruth() -> void:
 if done("captured"):
  if not busy: staging.show_captivity()
  return
 var mode: String = data.ruth
 ruth.visible = mode in ["outside","shelter"]
 if mode == "outside":
  ruth.visible = session.phase() in ["Dia","Amanhecer"]
  if not busy: set_ruth_spot("outside")
 elif mode == "shelter" and not busy:
  var desired := "table"
  if not done("night_two") and data.choices.get("approach")=="insist": desired = "exit"
  if session.phase()!="Noite":
   if session.hour()<10: desired = "rest"
   elif not done("family_seen"): desired = "photo"
   elif session.hour()<15: desired = "radio"
  set_ruth_spot(desired)
 if ruth.visible:
  if not ruth.is_in_group("interactables"): ruth.add_to_group("interactables")
 else: ruth.remove_from_group("interactables")

func set_ruth_spot(id: String) -> void:
 if ruth.spot==id: return
 var instant: bool = ruth.spot.is_empty() or ruth.spot=="absent" or ruth.spot=="outside"
 data.ruth_spot = id
 ruth.travel_to(id,staging.markers[id].global_position,instant)

func restore_presentation() -> void:
 if done("captured"):
  staging.show_captivity()
 elif data.ruth in ["outside","shelter"]:
  var id: String = data.get("ruth_spot","outside" if data.ruth=="outside" else "exit")
  if id not in staging.markers: id = "exit"
  ruth.travel_to(id,staging.markers[id].global_position,true)
 staging.refresh()

func try_interact(target: Node) -> bool:
 if busy or manager.panel_open or player.get_node("Combat").busy(): return false
 if done("captured"):
  if target==ruth: run_event("ending")
  else: manager.hud.feedback("Ruth espera junto à cadeira.")
  return true
 match str(target.name):
  "Ruth":
   if data.chapter == 4 and ruth.visible: run_event("contact")
   elif session.phase() == "Noite" and not pending_night().is_empty(): run_event(pending_night())
   else: daytime_conversation()
   return true
  "TimeDesk":
   pass_time()
   return true
  "RepairedChair":
   if done("research") and session.phase() != "Noite" and not done("revisit"): run_event("revisit")
   elif not session.count("chair_record"): run_event("chair")
   else: manager.hud.feedback("Ripa clara, marca de montagem. O registro está na mochila.")
   return true
  "ResearchBench":
   bench()
   return true
  "BedsideCabinet":
   if done("medicine") and not done("bag_packed"): run_event("departure")
   else: run_event("photo",false)
   return true
  "DepartureBag":
   if not done("hesitation"): run_event("hesitation")
   else: manager.hud.feedback("A bolsa está pronta. As vozes vêm da porta.")
   return true
  "ShelterDoor":
   if done("hesitation"):
    run_event("capture")
    return true
  "DiningTable":
   if done("wake") and not done("absence"):
    run_event("absence")
    return true
   if done("exam") and (not session.count("letter") or not session.count("medication")):
    evidence("letter")
    evidence("medication")
    manager.hud.feedback("Carta e frasco na mochila. Leia a carta em I → Documentos.")
    return true
   if done("revisit") and not done("table_set"):
    run_event("table_set")
    return true
  "ResearchSample":
   evidence("sample")
   target.remove_from_group("interactables")
   target.hide()
   manager.hud.feedback("Etiqueta do posto da escola. Há uma ficha correspondente na bancada.")
   return true
 return false

func daytime_conversation() -> void:
 var id := "day_exit"
 if done("night_one"):
  id = "day_rest" if ruth.spot=="rest" else "day_radio"
 if not done(id): run_event(id)
 elif not done("table_set") and done("revisit"): manager.hud.feedback("Ruth: Pode trazer a outra cadeira para a mesa?")
 elif done("night_two") and not done("record_read"): manager.hud.feedback("Ruth: Deixou seu registro aberto. Queria perguntar uma coisa sobre ele.")
 elif session.phase()!="Noite": manager.hud.feedback("Ruth continua o que estava fazendo. As anotações permitem preparar a próxima noite.")
 else: manager.hud.feedback(objective())

func read_document(id: String) -> void:
 if id == "letter" and session.count("letter"):
  mark("letter_read")
  evaluate()
  get_node("/root/GameFlow").request_checkpoint()

func suspend() -> void:
 busy = true
 session.block_clock("narrative",true)
 manager.panel_open = true
 player.controls_enabled = false
 player.velocity = Vector2.ZERO
 manager.hud.show_target(null)
 manager.hud.clear_feedback()
 manager.hud.get_node("Controls").hide()
 world.get_node("CombatWorld").health_label.hide()
 ui.objective.hide()
 var weapon = player.get_node("Combat")
 weapon.stage = "idle"
 for enemy in get_tree().get_nodes_in_group("night_enemies"):
  if enemy.health <= 0: continue
  enemy.state = "recovery"
  enemy.timer = 1.2
  enemy.velocity = Vector2.ZERO

func release() -> void:
 session.block_clock("narrative",false)
 manager.panel_open = false
 player.controls_enabled = true
 busy = false
 if not done("captured"): player.get_node("Combat").show()
 manager.hud.get_node("Controls").show()
 world.get_node("CombatWorld").health_label.show()
 ui.objective.show()
 evaluate()
 get_node("/root/GameFlow").request_checkpoint()

func say(id: String) -> void:
 ui.speak(Content.LINES[id])
 await ui.finished

func choose(title: String, text: String, options: Dictionary) -> String:
 ui.choose(title,text,options)
 return await ui.selected

func bench() -> void:
 suspend()
 var options := {"cancel":"Voltar ao abrigo"}
 if session.count("sample") and not done("research") and data.chapter >= 3:
  if not done("sample_examined"): options["sample_examined"] = "Examinar lâmina e etiqueta"
  elif not done("sample_compared"): options["sample_compared"] = "Comparar com ficha anterior"
  else: options["research"] = "Registrar observação, hipótese e dúvida"
 if done("night_two") and not done("record_read"): options["record_read"] = "Reler registro das saídas"
 if done("night_three") and not done("exam"): options["exam"] = "Selecionar amostra de Ruth"
 if session.count("medication") and done("letter_read") and not done("medicine"): options["medicine"] = "Selecionar frasco e carta"
 var id: String = await choose("BANCADA / EVIDÊNCIAS","Compare o que está identificado com o que realmente observou.",options)
 if id == "cancel":
  release()
  return
 if id in ["sample_examined","sample_compared"]:
  ui.inspect_evidence(id=="sample_compared")
  var action: String = await ui.selected
  if action=="cancel":
   release()
   return
 elif id in ["exam","medicine"]:
  var confirmation: String = await choose("BANCADA / EXAME","Examinar a evidência e registrar o resultado?",{"cancel":"Cancelar","examine":"Examinar e registrar"})
  if confirmation!="examine":
   release()
   return
 release()
 run_event(id)

func run_event(id: String, once: bool = true) -> void:
 if busy or (once and done(id)) or player.get_node("Combat").busy(): return
 suspend()
 if ruth.moving: await ruth.arrived
 if id == "contact":
  var retreat := create_tween()
  retreat.tween_property(ruth,"position",Vector2(1338,884),0.45)
  await retreat.finished
  await say("contact")
  var approach: String = await choose("NEVILLE","Ela olha para o porrete e para o caminho atrás de você.",{"distance":"Manter distância e falar","insist":"Aproximar-se com insistência"})
  data.choices.approach = approach
  if approach=="insist":
   var step := create_tween()
   step.tween_property(ruth,"position",Vector2(1350,870),0.4)
   await step.finished
  await say(approach)
  staging.put_weapon_away()
  await staging.free_passage()
  await say("arrival")
  await ui.transition(arrive_shelter)
  mark("arrival")
 elif id=="door":
  await staging.move_ruth("exit")
  staging.put_weapon_away()
  await staging.free_passage()
  staging.face_each_other()
  await say(id)
 elif id == "night_one":
  staging.put_weapon_away()
  var gesture: String = await choose("NEVILLE","Ruth ainda segura a bolsa.",{"water":"Oferecer água","space":"Oferecer espaço para descansar"})
  data.choices.gesture = gesture
  staging.refresh()
  staging.place_object()
  await say(gesture)
  await say(id)
  await staging.move_ruth("rest" if gesture=="space" else "table")
  await say("garlic")
  await staging.move_ruth("exit")
  await say("night_one_end")
 elif id == "table_set":
  staging.put_weapon_away()
  await staging.move_ruth("table")
  mark("table_set")
  staging.refresh()
  staging.place_object()
  await say(id)
 elif id == "night_two":
  staging.put_weapon_away()
  await staging.move_ruth("table")
  staging.face_each_other()
  await say(id)
  await say("record_noise")
  var music: String = await choose("APARELHO","O estalo da agulha continua no fim do disco.",{"lower":"Abaixar o aparelho","off":"Desligar e escutar"})
  data.choices.music = music
  staging.refresh()
  await say("night_two_after")
 elif id == "night_three":
  await staging.move_ruth("table")
  staging.face_each_other()
  await say(id)
  await say("virginia")
  staging.put_weapon_away()
  await staging.move_ruth("rest")
  await say("consent")
  evidence("ruth_sample")
 elif id == "exam":
  staging.put_weapon_away()
  await staging.move_ruth("bench")
  staging.face_each_other()
  await say("exam_conditions")
  await staging.examination_step()
  await say(id)
  var strike := create_tween()
  strike.tween_property(ruth,"position",player.position+Vector2(20,0),0.18)
  await strike.finished
  staging.place_object()
  await ui.transition(wake_after_exam)
  await say("wake")
  mark("wake")
 elif id == "departure":
  var object: String = await choose("PREPARAR A PARTIDA","Uma lembrança cabe na bolsa. O resto vai ficar.",{"cancel":"Ainda não","photo":"Levar a fotografia","book":"Levar o livro de Kathy"})
  if object=="cancel":
   release()
   return
  data.choices.keepsake = object
  evidence("family" if object=="photo" else "family_book")
  mark("bag_packed")
  staging.refresh()
  staging.place_object()
  await say(id)
 elif id=="hesitation":
  var action: String = await choose("JUNTO À PORTA","A bolsa está pronta. Neville ainda quer conferir a casa.",{"cancel":"Voltar","stay":"Conferir a casa antes de partir"})
  if action=="cancel":
   release()
   return
  await say(id)
  await ui.transition(func(): world.get_node("DayCycle").advance_safely_to(19.0))
 elif id=="capture":
  staging.knock()
  await say(id)
  await ui.transition(enter_captivity)
 elif id=="ending":
  staging.face_each_other()
  await say(id)
  await say("ending_book" if data.choices.get("keepsake")=="book" else "ending_photo")
  await ui.transition(func(): world.get_node("DayCycle").advance_safely_to(6.0))
  await say("ending_close")
  player.hide()
  staging.place_object()
  mark("ending")
  finish_screen()
  return
 else:
  if id=="cortman": staging.knock()
  if id=="family_question": await staging.move_ruth("photo")
  if id=="day_rest": staging.put_weapon_away()
  await say(id)
 if once: mark(id)
 match id:
  "chair": evidence("chair_record")
  "photo": mark("family_seen")
  "revisit": evidence("chair_detail")
  "record_read": evidence("hunt_record")
  "research":
   evidence("research_record")
   data.ruth = "outside"
   data.ruth_spot = "outside"
  "medicine": evidence("medicine_record")
 if id in ["night_one","night_two","night_three"]:
  data.last_rest = data.rests
  data.last_night = night_key()
 release()

func arrive_shelter() -> void:
 player.position = Vector2(720,760)
 player.get_node("Camera2D").reset_smoothing()
 data.ruth = "shelter"
 data.ruth_spot = "exit"
 ruth.travel_to("exit",staging.POSITIONS.exit,true)
 sync_ruth()

func wake_after_exam() -> void:
 mark("exam")
 data.ruth = "gone"
 data.ruth_spot = "absent"
 evidence("exam_record")
 session.advance_minutes(180,"narrative")
 player.position = Vector2(780,430)
 player.get_node("Camera2D").reset_smoothing()
 sync_ruth()

func finish_screen() -> void:
 suspend()
 session.block_clock("campaign_complete",true)
 ui.fade.color.a = 0.96
 manager.hud.hide()
 world.get_node("DayCycle").clock_label.hide()
 world.get_node("DayCycle").status_label.hide()
 ui.panel.anchor_top = 0.30
 ui.panel.anchor_bottom = 0.70
 get_node("/root/GameFlow").show_ending()

func _unhandled_input(event: InputEvent) -> void:
 if not OS.is_debug_build() or busy or manager.panel_open: return
 if event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed and event.shift_pressed:
  var chapter: int = event.physical_keycode - KEY_0
  if chapter >= 1 and chapter <= 6:
   debug_chapter(chapter)
   get_viewport().set_input_as_handled()

func debug_chapter(chapter: int) -> void:
 get_node("/root/GameFlow").debug_session = true
 get_node("/root/GameFlow").pending_save = false
 session.new_game()
 if chapter > 1:
  session.repaired.shelter_north_window = true
  session.doors.shelter_main = false
  mark("cortman")
  mark("first_rest")
  data.rests = 1
  session.elapsed_minutes = 1920
 if chapter > 2:
  for id in ["neighbor_note","sample","chair_record"]: evidence(id)
 if chapter > 3:
  mark("sample_examined")
  mark("sample_compared")
  mark("research")
  evidence("research_record")
  data.ruth = "outside"
 if chapter > 4:
  mark("arrival")
  mark("door")
  data.ruth = "shelter"
  data.choices.approach = "distance"
  session.elapsed_minutes = 2640
 if chapter > 5:
  for id in ["night_one","revisit","table_set","night_two","family_seen","record_read","night_three"]: mark(id)
  for id in ["chair_detail","ruth_sample","hunt_record"]: evidence(id)
  data.choices.gesture = "water"
  data.choices.music = "lower"
  data.rests = 3
 data.chapter = chapter
 data.objective = Data.STAGES[chapter-1]
 data.ruth_spot = "table" if chapter>=5 else ("outside" if chapter==4 else "absent")
 get_tree().reload_current_scene()

func add_story_target(id: String, title: String, point: Vector2) -> void:
 var target := WorldInteractable.new()
 target.name = id
 target.display_name = title
 target.position = point
 target.interaction_radius = 72
 world.get_node("Actors").add_child(target)
 if id=="TimeDesk":
  var art := Sprite2D.new()
  art.texture = load("res://assets/structure/note.svg")
  art.scale = Vector2(0.45,0.45)
  target.add_child(art)

func wait_target() -> float:
 if data.chapter==1 and not done("cortman"): return 19.0
 if data.chapter==4 and session.phase() not in ["Dia"]: return 7.0
 if data.chapter==5:
  if not done("night_one"): return 19.0
  if data.rests>data.last_rest and done("revisit") and done("table_set"):
   if not done("night_two") or done("family_seen") and done("record_read"): return 19.0
 return -1.0

func wait_problem() -> String:
 if session.shelter_status()!="Abrigo preparado": return "Prepare a janela, feche a porta e entre no abrigo."
 if session.resting or session.player_health<=0 or get_tree().paused: return "Não é possível organizar a casa agora."
 if world.get_node("CombatWorld").rest_obstruction() or not get_node("/root/GameFlow").safe_for_hint(): return "Há uma ameaça próxima. Espere estar em segurança."
 if player.get_node("Combat").hurt_time>0: return "Recupere o fôlego antes."
 if session.phase()=="Noite" and (not pending_night().is_empty() or data.chapter==1): return "Há uma conversa pendente nesta noite."
 if wait_target()<0: return "Ainda há algo a fazer neste período. "+objective()
 if wait_target()==19.0 and session.phase()=="Noite": return "A noite já chegou. Converse ou descanse na cama."
 return ""

func pass_time() -> void:
 var problem := wait_problem()
 if not problem.is_empty():
  manager.hud.feedback(problem)
  return
 suspend()
 var action: String = await choose("ORGANIZAR A CASA","Conferir anotações e preparar o abrigo até %02dh? Você também pode continuar explorando." % int(wait_target()),{"cancel":"Continuar explorando","wait":"Organizar e passar o tempo"})
 if action=="wait":
  problem = wait_problem()
  if problem.is_empty():
   var hour: float = wait_target()
   await ui.transition(func(): world.get_node("DayCycle").advance_safely_to(hour))
  else: manager.hud.feedback(problem)
 release()

func enter_captivity() -> void:
 mark("captured")
 session.block_clock("captivity",true)
 for enemy in get_tree().get_nodes_in_group("night_enemies"):
  world.get_node("CombatWorld").retire(enemy)
 player.position = Vector2(1850,770)
 player.velocity = Vector2.ZERO
 player.get_node("Camera2D").reset_smoothing()
 staging.show_captivity()
