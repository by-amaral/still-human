extends Control
var compared := false
func _ready() -> void:
 custom_minimum_size.y = 116
 mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
 var width := size.x/2-12
 for i in (2 if compared else 1):
  var x: float = i*(width+24)
  draw_style_box(panel_style(),Rect2(x,0,width,110))
  draw_string(ThemeDB.fallback_font,Vector2(x+12,23),"FICHA ANTERIOR · SEM RESPOSTA" if i==0 and compared else "M. VALE · VIVO · 14H",HORIZONTAL_ALIGNMENT_LEFT,width-24,15,Color("d6c69d"))
  draw_string(ThemeDB.fallback_font,Vector2(x+12,48),"Mesmo posto · preparos comparáveis",HORIZONTAL_ALIGNMENT_LEFT,width-24,13,Color("bcb8a5"))
  for n in 5:
   draw_circle(Vector2(x+24+n*24,78),4,Color("9ba18b"))
  draw_string(ThemeDB.fallback_font,Vector2(x+160,83),"sinal presente",HORIZONTAL_ALIGNMENT_LEFT,width-168,13,Color("bcb8a5"))
func panel_style() -> StyleBoxFlat:
 var style := StyleBoxFlat.new()
 style.bg_color = Color("222b27")
 style.set_border_width_all(1)
 style.border_color = Color("847657")
 return style
