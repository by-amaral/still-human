extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, text: String) -> void:
 print("PASS: " if ok else "FAIL: ",text)
 if not ok: failures+=1
func run() -> void:
 var session = root.get_node("InventorySession")
 var sound = root.get_node("Soundscape")
 root.get_node("GameFlow").configure_test_slot("user://tests/audio")
 root.get_node("GameFlow").autosave_enabled = false
 session.new_game()
 var world = load("res://scenes/neighborhood.tscn").instantiate()
 root.add_child(world)
 current_scene = world
 await create_timer(0.3).timeout
 var player = world.get_node("Actors/Player")
 player.position = Vector2(1120,1180)
 Input.action_press("move_right")
 var heard_event := false
 for i in 70:
  await physics_frame
  heard_event = heard_event or player.footsteps.playing
 Input.action_release("move_right")
 await create_timer(0.2).timeout
 check(heard_event,"passos acionados por deslocamento real")
 check(not player.footsteps.playing,"passos param ao parar")
 player.position = Vector2(918,620)
 Input.action_press("move_right")
 await create_timer(0.6).timeout
 check(player.get_real_velocity().length()<1 and not player.footsteps.playing,"empurrar parede não produz passos")
 Input.action_release("move_right")
 player.position = Vector2(1120,1180)
 var combat = world.get_node("CombatWorld")
 var enemy = combat.spawn("1:0",Vector2(1190,1180),60,Vector2(2100,1320))
 enemy.set_physics_process(false)
 enemy.position = Vector2(1170,1180)
 player.controls_enabled = false
 player.orientation.rotation = 0
 var weapon = player.get_node("Combat")
 # Liga somente para iniciar; mantém a orientação fixa durante o golpe.
 player.controls_enabled = true
 weapon.start_attack()
 player.controls_enabled = false
 await create_timer(0.7).timeout
 check(enemy.health==35 and sound.played.get("impact",0)==1,"um impacto apenas no acerto válido")
 enemy.position = Vector2(1250,1180)
 player.controls_enabled = true
 weapon.start_attack()
 player.controls_enabled = false
 await create_timer(0.7).timeout
 check(sound.played.get("impact",0)==1,"golpe fora de alcance não toca impacto")
 for id in sound.SOUNDS: sound.play_effect(id,player.position)
 var count := 0
 for voice in sound.voices:
  if voice.playing: count+=1
 check(count<=6,"polifonia limitada a seis efeitos espaciais")
 root.get_node("GameFlow").open_pause()
 for voice in sound.voices: check(not voice.playing,"pausa cancela efeitos de ações")
 check(sound.loops.size()==3,"três ambientes sem duplicação")
 for voice in sound.loops.values():
  check(voice.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and absf(voice.stream.get_length()-8.0)<0.01,"loop usa os oito segundos completos")
 root.get_node("GameFlow").resume()
 sound.set_preference("reduce_flashes",true)
 weapon.take_damage(10,Vector2.ZERO)
 await physics_frame
 await physics_frame
 check(player.visual.modulate==Color.WHITE,"redução de flashes de dano funciona")
 print("RESULT: ",failures)
 root.get_node("GameFlow").quit_game(failures)
