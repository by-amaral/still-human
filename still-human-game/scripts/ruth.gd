extends WorldInteractable
signal arrived
var motion := 0.0
var spot := ""
var moving := false
var travel: Tween
var gaze := 0.0
var step_clock := 0.0
var steps: AudioStreamPlayer2D

func travel_to(id: String, target: Vector2, instant: bool = false) -> void:
 if spot==id and not instant: return
 if travel and travel.is_valid(): travel.kill()
 spot = id
 if instant or position.distance_to(target)<2:
  position = target
  moving = false
  return
 var world = get_tree().get_first_node_in_group("combat_world")
 var route: PackedVector2Array = world.find_path(position,target) if world and world.navigation_ready else PackedVector2Array()
 if route.is_empty():
  moving = false
  return
 moving = true
 travel = create_tween()
 var previous := position
 for point in route:
  if point.distance_to(previous)<2: continue
  travel.tween_property(self,"position",point,maxf(0.04,previous.distance_to(point)/135.0))
  previous = point
 travel.tween_property(self,"position",target,maxf(0.04,previous.distance_to(target)/135.0))
 travel.finished.connect(func(): moving = false; arrived.emit())

func look_at_point(point: Vector2) -> void:
 gaze = (point-position).angle()
 queue_redraw()

func _ready() -> void:
 super._ready()
 display_name = "Ruth"
 interaction_radius = 120
 steps = AudioStreamPlayer2D.new()
 steps.stream = load("res://assets/audio/footstep.wav")
 steps.bus = "Effects"
 steps.volume_db = -18
 add_child(steps)
 steps.add_to_group("world_audio")
func _process(delta: float) -> void:
 if moving:
  step_clock -= delta
  if step_clock<=0:
   steps.play()
   step_clock = 0.42
 else: steps.stop()
 if not get_node("/root/InventorySession").clock_blocks.is_empty(): return
 motion += delta
 queue_redraw()
func _draw() -> void:
 # Silhueta provisória própria, sem corpo físico nem vínculo com inimigos.
 draw_shadow_oval(Vector2(0,3),Vector2(15,7),Color(0,0,0,0.35))
 draw_colored_polygon(PackedVector2Array([Vector2(-11,-17),Vector2(10,-17),Vector2(14,0),Vector2(-13,0)]),Color("575b4c"))
 draw_line(Vector2(-5,0),Vector2(-6,9),Color("312d29"),5)
 draw_line(Vector2(5,0),Vector2(6,9),Color("312d29"),5)
 draw_circle(Vector2(0,-22+sin(motion*1.5)*0.6),8,Color("86715a"))
 draw_arc(Vector2(0,-23),8,PI,TAU,12,Color("40352d"),5)
 draw_circle(Vector2(0,-22)+Vector2.RIGHT.rotated(gaze)*4,2,Color("b29a79"))
func draw_shadow_oval(center: Vector2, radius: Vector2, color: Color) -> void:
 var points := PackedVector2Array()
 for i in 24: points.append(center+Vector2(cos(i*TAU/24),sin(i*TAU/24))*radius)
 draw_colored_polygon(points,color)
