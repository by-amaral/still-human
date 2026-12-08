extends Node
# Encenação específica desta campanha; não é um motor de diálogo.
const POSITIONS = {"outside":Vector2(1320,900),"exit":Vector2(735,750),"table":Vector2(695,565),"radio":Vector2(810,690),"photo":Vector2(735,350),"rest":Vector2(760,645),"bench":Vector2(635,400),"captive":Vector2(1805,755)}
var director: Node
var markers: Dictionary = {}
var cup: Polygon2D
var bag: Sprite2D
var bars: Node2D
var radio: AudioStreamPlayer2D
var domestic: AudioStreamPlayer2D
var cue: AudioStreamPlayer2D
var last_table := false
var captivity_set := false
var chair_motion: Tween

func _ready() -> void:
 director = get_parent()
 var anchors := Node2D.new()
 anchors.name = "NarrativePositions"
 add_child(anchors)
 for id in POSITIONS:
  var marker := Marker2D.new()
  marker.name = id
  marker.position = POSITIONS[id]
  anchors.add_child(marker)
  markers[id] = marker
 cup = Polygon2D.new()
 cup.polygon = PackedVector2Array([Vector2(-5,-6),Vector2(5,-6),Vector2(4,6),Vector2(-4,6)])
 cup.color = Color("c9bb99")
 director.world.get_node("Actors").add_child(cup)
 bag = Sprite2D.new()
 bag.texture = load("res://assets/atlas/backpack.tres")
 bag.scale = Vector2(0.15,0.15)
 bag.position = Vector2(730,798)
 director.world.get_node("Actors").add_child(bag)
 bars = Node2D.new()
 bars.name = "CaptivityBars"
 director.world.get_node("Actors").add_child(bars)
 for x in range(1710,1815,14):
  var bar := Line2D.new()
  bar.points = PackedVector2Array([Vector2(x,820),Vector2(x,868)])
  bar.width = 4
  bar.default_color = Color("252b2a")
  bars.add_child(bar)
 radio = source("record_noise",Vector2(870,720),"Ambience")
 domestic = source("domestic",Vector2(650,625),"Ambience")
 cue = source("knock",Vector2(450,238),"Effects")
 refresh()

func source(id: String, point: Vector2, bus: String) -> AudioStreamPlayer2D:
 var voice := AudioStreamPlayer2D.new()
 voice.stream = load("res://assets/audio/"+id+".wav")
 voice.position = point
 voice.bus = bus
 voice.volume_db = -16
 voice.max_distance = 900
 add_child(voice)
 voice.add_to_group("story_audio")
 return voice

func move_ruth(id: String, instant := false) -> void:
 director.data.ruth_spot = id
 director.ruth.travel_to(id,markers[id].global_position,instant)
 if director.ruth.moving: await director.ruth.arrived

func refresh() -> void:
 var familiar: bool = director.done("table_set")
 cup.visible = director.done("night_one") or director.busy and director.data.choices.has("gesture")
 cup.position = Vector2(668,648) if director.data.choices.get("gesture")=="water" else Vector2(735,670)
 bag.visible = director.done("bag_packed") and not director.done("captured")
 bars.visible = director.done("captured")
 if familiar!=last_table:
  last_table = familiar
  # A cadeira (incluindo colisão) sai da posição inicial; destinos continuam livres.
  var chair = director.world.get_node("Actors/ChairReserved")
  var target: Vector2 = Vector2(610,545) if familiar else Vector2(610,569.2)
  if director.busy:
   chair_motion = create_tween()
   chair_motion.tween_property(chair,"position",target,0.45)
   chair_motion.finished.connect(director.world.get_node("CombatWorld").prepare_navigation)
  else: chair.position = target
  director.table_cloth.position = Vector2(650,610) if familiar else Vector2(650,620)
 director.table_cloth.visible = familiar or director.done("revisit")
 var choice: String = director.data.choices.get("music","")
 var playing_record: bool = (director.done("table_set") or director.done("night_two")) and not director.done("exam") and choice!="off"
 if playing_record and not radio.playing: radio.play()
 if not playing_record: radio.stop()
 radio.volume_db = -26 if choice=="lower" else -12
 var domestic_active: bool = director.data.ruth=="shelter" and not director.done("exam") and director.session.phase()!="Noite"
 if domestic_active and not domestic.playing: domestic.play()
 if not domestic_active: domestic.stop()
 radio.stream_paused = get_tree().paused
 domestic.stream_paused = get_tree().paused
 if director.done("captured"):
  director.world.get_node("Ambient").color = Color(0.24,0.29,0.31)

func place_object() -> void:
 cue.stream = load("res://assets/audio/collect.wav")
 cue.position = Vector2(650,630)
 cue.play()

func knock() -> void:
 cue.stream = load("res://assets/audio/knock.wav")
 cue.position = Vector2(450,238)
 cue.play()

func face_each_other() -> void:
 director.player.orientation.rotation = (director.ruth.position-director.player.position).angle()
 director.ruth.look_at_point(director.player.position)

func put_weapon_away() -> void:
 director.player.get_node("Combat").hide()

func free_passage() -> void:
 # Dentro do abrigo, deslocamento curto e livre, sem cruzar móveis.
 var target: Vector2 = Vector2(735,790) if director.session.inside_shelter else director.player.position+Vector2(-22,0)
 var combat = director.world.get_node("CombatWorld")
 if combat.free_point(target) and combat.clear_line(director.player.position,target):
  var tween := create_tween()
  tween.tween_property(director.player,"position",target,0.45)
  await tween.finished

func show_captivity() -> void:
 director.session.block_clock("captivity",true)
 if captivity_set: return
 captivity_set = true
 director.player.get_node("Combat").hide()
 director.ruth.visible = true
 director.ruth.add_to_group("interactables")
 director.ruth.travel_to("captive",POSITIONS.captive,true)
 director.data.ruth_spot = "captive"
 var door = director.world.get_node("Actors/NeighborDoor")
 if door.is_open: door.animate_door(false)
 bars.show()
 refresh()

func examination_step() -> void:
 # Neville sai do lado da lâmina e ocupa a passagem que Ruth acabara de conferir.
 var target := Vector2(635,440)
 var combat = director.world.get_node("CombatWorld")
 if combat.free_point(target) and combat.clear_line(director.player.position,target):
  var step := create_tween()
  step.tween_property(director.player,"position",target,0.45)
  await step.finished
 face_each_other()
