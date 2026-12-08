extends Node
const SOUNDS = ["collect","repair","swing","impact","hurt","ui"]
var settings_path := "user://preferences.cfg"
var settings := {"master":0.8,"effects":0.8,"ambience":0.7,"fullscreen":false,"reduce_flashes":false}
var streams: Dictionary = {}
var voices: Array[AudioStreamPlayer2D] = []
var loops: Dictionary = {}
var levels := {"wind":0.0,"shelter":0.0,"night":0.0}
var ui_voice: AudioStreamPlayer
var last_played: Dictionary = {}
var played: Dictionary = {}
var was_blocked := false
var settings_error := ""

func _ready() -> void:
 process_mode = Node.PROCESS_MODE_ALWAYS
 for bus in ["Effects","Ambience","Interface"]:
  if AudioServer.get_bus_index(bus)<0:
   AudioServer.add_bus()
   AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
  AudioServer.set_bus_send(AudioServer.get_bus_index(bus),"Effects" if bus=="Interface" else "Master")
 for id in SOUNDS: streams[id] = load("res://assets/audio/"+id+".wav")
 for i in 6:
  var voice := AudioStreamPlayer2D.new()
  voice.bus = "Effects"
  voice.max_distance = 900
  voice.volume_db = -7
  voice.process_mode = Node.PROCESS_MODE_PAUSABLE
  add_child(voice)
  voices.append(voice)
 ui_voice = AudioStreamPlayer.new()
 ui_voice.bus = "Interface"
 ui_voice.volume_db = -14
 ui_voice.stream = streams.ui
 add_child(ui_voice)
 for id in levels:
  var voice := AudioStreamPlayer.new()
  var stream: AudioStreamWAV = load("res://assets/audio/"+id+".wav")
  voice.stream = stream
  voice.bus = "Ambience"
  voice.volume_db = -80
  add_child(voice)
  loops[id] = voice
 load_settings()

func load_settings() -> void:
 var config := ConfigFile.new()
 if config.load(settings_path)==OK:
  for key in settings:
   var value: Variant = config.get_value("preferences",key,settings[key])
   if key in ["fullscreen","reduce_flashes"]:
    if typeof(value)==TYPE_BOOL: settings[key] = value
   elif typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)): settings[key] = clampf(value,0,1)
 apply_settings()

func apply_settings() -> void:
 for pair in [["Master","master"],["Effects","effects"],["Ambience","ambience"]]:
  var index := AudioServer.get_bus_index(pair[0])
  var volume: float = settings[pair[1]]
  AudioServer.set_bus_mute(index,volume<=0)
  AudioServer.set_bus_volume_db(index,linear_to_db(maxf(0.0001,volume)))
 if DisplayServer.get_name()!="headless" and not OS.has_feature("web"):
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func set_preference(key: String, value: Variant) -> void:
 if not settings.has(key): return
 settings[key] = value
 apply_settings()
 var config := ConfigFile.new()
 for id in settings: config.set_value("preferences",id,settings[id])
 settings_error = "" if config.save(settings_path)==OK else "Não foi possível gravar as configurações."

func play_ui() -> void:
 ui_voice.play()

func play_effect(id: String, position: Vector2) -> void:
 if not streams.has(id) or get_tree().paused: return
 var session = get_node("/root/InventorySession")
 if not session.clock_blocks.is_empty(): return
 var now := Time.get_ticks_msec()
 if now-int(last_played.get(id,-1000))<65: return
 for voice in voices:
  if voice.playing: continue
  voice.global_position = position
  voice.stream = streams[id]
  voice.play()
  last_played[id] = now
  played[id] = int(played.get(id,0))+1
  return

func stop_actions() -> void:
 for voice in voices: voice.stop()
 for voice in get_tree().get_nodes_in_group("world_audio"): voice.stop()

func _process(delta: float) -> void:
 var session = get_node("/root/InventorySession")
 var active := is_instance_valid(session.active_world)
 var blocked: bool = get_tree().paused or not session.clock_blocks.is_empty() or not active
 if blocked and not was_blocked: stop_actions()
 was_blocked = blocked
 for id in loops:
  var target := 0.0
  if active:
   match id:
    "wind": target = 0.2 if session.inside_shelter else 0.8
    "shelter": target = 0.6 if session.inside_shelter else 0.0
    "night": target = 0.5 if session.phase()=="Noite" else 0.0
   if session.campaign.events.get("captured",false): target = 0.08 if id=="shelter" else 0.0
   if blocked: target *= 0.2
  levels[id] = move_toward(float(levels[id]),target,delta*0.35)
  loops[id].volume_db = linear_to_db(maxf(0.0001,levels[id]))
  if active and not loops[id].playing: loops[id].play()
  elif not active and levels[id]<0.001: loops[id].stop()

func _exit_tree() -> void:
 for voice in loops.values():
  voice.stop()
  voice.stream = null
 loops.clear()
 for voice in voices:
  voice.stop()
  voice.stream = null
 streams.clear()

func stop_everything() -> void:
 for voice in get_tree().get_nodes_in_group("story_audio"): voice.stop()
 set_process(false)
 stop_actions()
 ui_voice.stop()
 for voice in loops.values(): voice.stop()
