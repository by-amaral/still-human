extends WorldInteractable
var motion := 0.0
func _ready() -> void:
 super._ready()
 display_name = "Ruth"
 interaction_radius = 120
func _process(delta: float) -> void:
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
func draw_shadow_oval(center: Vector2, radius: Vector2, color: Color) -> void:
 var points := PackedVector2Array()
 for i in 24: points.append(center+Vector2(cos(i*TAU/24),sin(i*TAU/24))*radius)
 draw_colored_polygon(points,color)
