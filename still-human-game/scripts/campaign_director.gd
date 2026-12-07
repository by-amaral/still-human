extends Node
const Content = preload("res://scripts/campaign_dialogue.gd")
const Data = preload("res://scripts/campaign_data.gd")
var ui: CanvasLayer
var ruth: WorldInteractable
var busy := false
var poll := 0.0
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
 session.rest_finished.connect(rest_completed)
 sync_ruth()
 evaluate()
 if done("ending"): finish_screen()

func _exit_tree() -> void:
 session.block_clock("narrative",false)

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
 if not done("night_two") and done("revisit"): return "night_two"
 if done("night_two") and not done("night_three"): return "night_three"
 return ""

func rest_obstruction() -> String:
 if session.phase() != "Noite": return ""
 if data.chapter == 1 and not done("cortman"): return "É preciso ouvir a voz lá fora. Volte ao abrigo e feche este painel."
 if data.chapter == 5 and (not done("door") or not pending_night().is_empty()): return "Ruth quer conversar. Feche este painel e fale com ela junto à mesa (E)."
 return ""

func _process(delta: float) -> void:
 poll -= delta
 if poll > 0: return
 poll = 0.2
 evaluate()
 if busy or manager.panel_open or session.resting or get_tree().paused or session.player_health <= 0 or player.get_node("Combat").busy(): return
 if done("exam") and not done("wake"):
  run_event("wake")
 elif data.chapter == 1 and session.shelter_status() == "Abrigo preparado" and session.phase() == "Noite" and not done("cortman"):
  run_event("cortman")
 elif data.chapter == 5 and session.inside_shelter and session.shelter_door_closed and not done("door"):
  run_event("door")

func evaluate() -> void:
 var chapter: int = data.chapter
 if done("first_rest"): chapter = maxi(chapter,2)
 if chapter >= 2 and session.count("neighbor_note") and session.count("sample") and session.count("chair_record"): chapter = maxi(chapter,3)
 if done("research"): chapter = maxi(chapter,4)
 if done("arrival"): chapter = maxi(chapter,5)
 if done("night_three"): chapter = 6
 if chapter != data.chapter:
  data.chapter = chapter
  manager.hud.feedback("Objetivo concluído · "+Data.TITLES[chapter-1])
 data.objective = Data.RULES.keys()[chapter-1]
 ui.objective.text = "%d / 6 · %s\n%s" % [chapter,Data.TITLES[chapter-1],objective()]
 sync_ruth()
 var sample = world.get_node("Actors/ResearchSample")
 sample.visible = not session.count("sample")
 if not sample.visible: sample.remove_from_group("interactables")
 table_cloth.visible = done("revisit")
 table_note.visible = done("exam") and not session.count("letter")
 table_bottle.visible = done("exam") and not session.count("medication")
 var table = world.get_node("Actors/DiningTable")
 table.display_name = "Recolher carta e frasco" if table_note.visible or table_bottle.visible else "Comer refeição"

func objective() -> String:
 match int(data.chapter):
  1:
   if not session.repaired.get("shelter_north_window",false): return "Examine a janela junto ao fogão. Reúna 3 tábuas e repare."
   if not done("cortman"): return "Feche a porta. Espere a noite dentro do abrigo."
   return "Descanse na cama até amanhecer."
  2: return "Casa vizinha (leste): bilhete %s · lâmina %s · cadeira %s" % [check("neighbor_note"),check("sample"),check("chair_record")]
  3: return "Bancada do abrigo: selecione e examine a lâmina."
  4: return "Encontre a mulher de dia, no caminho entre as casas."
  5:
   if not done("door"): return "Feche a porta do abrigo. Ruth observa a barra."
   if not pending_night().is_empty(): return "À noite, converse com Ruth junto à mesa · E."
   if not done("revisit"): return "Descanse; de dia, reveja a cadeira da casa vizinha."
   return "Descanse. Na próxima noite, converse com Ruth à mesa."
  6:
   if not done("exam"): return "Bancada: examine a amostra de Ruth."
   if not done("letter_read"): return "Mesa: recolha a carta; leia em I → Documentos."
   if not done("medicine"): return "Recolha o frasco na mesa e examine na bancada."
   if not done("departure"): return "Preparar a partida: escolha a fotografia ao lado da cama."
   return "Campanha concluída" if done("ending") else "A partida"
 return ""

func check(id: String) -> String:
 return "✓" if session.count(id) else "○"

func sync_ruth() -> void:
 var mode: String = data.ruth
 ruth.visible = mode in ["outside","shelter"]
 if mode == "outside":
  if not busy: ruth.position = Vector2(1320,900)
  ruth.visible = session.phase() in ["Dia","Amanhecer"]
 elif mode == "shelter": ruth.position = Vector2(695,565) if done("revisit") else Vector2(735,650)
 if ruth.visible:
  if not ruth.is_in_group("interactables"): ruth.add_to_group("interactables")
 else: ruth.remove_from_group("interactables")

func try_interact(target: Node) -> bool:
 if busy or manager.panel_open or player.get_node("Combat").busy(): return false
 match str(target.name):
  "Ruth":
   if data.chapter == 4 and ruth.visible: run_event("contact")
   elif session.phase() == "Noite" and not pending_night().is_empty(): run_event(pending_night())
   else: manager.hud.feedback("Ruth: Vamos conversar mais tarde." if done("door") else "Ruth olha para a porta. Feche-a quando entrar.")
   return true
  "RepairedChair":
   if done("night_one") and data.rests > data.last_rest and session.phase() != "Noite" and not done("revisit"): run_event("revisit")
   elif not session.count("chair_record"): run_event("chair")
   else: manager.hud.feedback("O cuidado com a ripa está registrado nos documentos.")
   return true
  "ResearchBench":
   bench()
   return true
  "BedsideCabinet":
   if done("letter_read") and done("medicine") and not done("departure"): run_event("departure")
   else: run_event("photo",false)
   return true
  "DiningTable":
   if done("exam") and (not session.count("letter") or not session.count("medication")):
    evidence("letter")
    evidence("medication")
    manager.hud.feedback("Carta e frasco na mochila. Leia a carta em I → Documentos.")
    return true
  "ResearchSample":
   evidence("sample")
   target.remove_from_group("interactables")
   target.hide()
   manager.hud.feedback("Lâmina recolhida. Compare na bancada do abrigo.")
   return true
 return false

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
 if session.count("sample") and not done("research") and data.chapter >= 3: options["research"] = "Selecionar lâmina recolhida"
 if done("night_three") and not done("exam"): options["exam"] = "Selecionar amostra de Ruth"
 if session.count("medication") and done("letter_read") and not done("medicine"): options["medicine"] = "Selecionar frasco e carta"
 var id: String = await choose("BANCADA / EVIDÊNCIAS","Selecione uma evidência. Registros anteriores permanecem na mochila.",options)
 if id == "cancel":
  release()
  return
 var confirmation: String = await choose("BANCADA / EXAME","Evidência selecionada. Examinar e registrar a observação?",{"cancel":"Cancelar","examine":"Examinar e registrar"})
 release()
 if confirmation == "examine": run_event(id)

func run_event(id: String, once: bool = true) -> void:
 if busy or (once and done(id)) or player.get_node("Combat").busy(): return
 if id=="departure":
  get_node("/root/GameFlow").request_checkpoint()
  get_node("/root/GameFlow").save_now()
 suspend()
 if id == "contact":
  var retreat := create_tween()
  retreat.tween_property(ruth,"position",Vector2(1338,884),0.35)
  await say("contact")
  var approach: String = await choose("NEVILLE","Como se aproximar?",{"distance":"Manter distância e falar","insist":"Aproximar-se com insistência"})
  data.choices.approach = approach
  await say(approach)
  await say("arrival")
  await ui.transition(arrive_shelter)
  mark("arrival")
 elif id == "night_one":
  var gesture: String = await choose("NEVILLE","Ruth permanece perto da mesa.",{"water":"Oferecer água","space":"Oferecer espaço para descansar"})
  data.choices.gesture = gesture
  await say(gesture)
  await say(id)
 elif id == "night_two":
  await say(id)
  var music: String = await choose("NEVILLE","A mão permanece sobre o volume.",{"lower":"Abaixar a música","off":"Desligar e escutar"})
  data.choices.music = music
  ui.speak([["Ruth","Assim está bom. Gosto de ouvir as teclas." if music == "lower" else "O silêncio também pode ser companhia."]])
  await ui.finished
 elif id == "night_three":
  ui.speak([["Ruth","Você me deixou respirar quando nos conhecemos." if data.choices.get("approach") == "distance" else "Na rua, achei que você não ia parar. Ainda preciso saber que vai me ouvir."], ["Ruth","Guardei aquele copo ao lado do meu lugar." if data.choices.get("gesture") == "water" else "Obrigada por não ocupar todo o espaço quando cheguei."]])
  await ui.finished
  await say(id)
  evidence("ruth_sample")
 elif id == "exam":
  await say(id)
  await ui.transition(wake_after_exam)
  await say("wake")
  mark("wake")
 elif id == "departure":
  evidence("family")
  await say(id)
  await ui.transition(func(): session.advance_minutes(1440,"narrative"), 0.94)
  ui.speak([["Ruth","Lembro da música baixa naquela mesa." if data.choices.get("music") == "lower" else "Lembro de quando você desligou a música para me ouvir."]])
  await ui.finished
  await say("ending")
  mark(id)
  mark("ending")
  finish_screen()
  return
 else:
  await say(id)
 if once: mark(id)
 match id:
  "chair": evidence("chair_record")
  "revisit": evidence("chair_detail")
  "research":
   evidence("research_record")
   data.ruth = "outside"
  "medicine": evidence("medicine_record")
 if id in ["night_one","night_two","night_three"]:
  data.last_rest = data.rests
  data.last_night = night_key()
 release()

func arrive_shelter() -> void:
 player.position = Vector2(720,760)
 player.get_node("Camera2D").reset_smoothing()
 data.ruth = "shelter"
 sync_ruth()

func wake_after_exam() -> void:
 mark("exam")
 data.ruth = "gone"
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
  for id in ["night_one","revisit","night_two","night_three"]: mark(id)
  for id in ["chair_detail","ruth_sample"]: evidence(id)
  data.choices.gesture = "water"
  data.choices.music = "lower"
  data.rests = 3
 data.chapter = chapter
 get_tree().reload_current_scene()
