extends CanvasLayer
var screen: Control
var content: VBoxContainer
var first_focus: Control
var title: Label
var panel: PanelContainer

func _ready() -> void:
 layer = 100
 process_mode = Node.PROCESS_MODE_ALWAYS
 screen = Control.new()
 add_child(screen)
 screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var background := TextureRect.new()
 background.texture = load("res://assets/surfaces/wood.png")
 background.modulate = Color(0.24,0.25,0.23)
 background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 screen.add_child(background)
 background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var shade := ColorRect.new()
 shade.color = Color(0.02,0.025,0.025,0.8)
 screen.add_child(shade)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 panel = PanelContainer.new()
 screen.add_child(panel)
 panel.anchor_left = 0.26
 panel.anchor_right = 0.74
 panel.anchor_top = 0.06
 panel.anchor_bottom = 0.94
 var style := StyleBoxFlat.new()
 style.bg_color = Color("171c19f5")
 style.border_color = Color("8d7957")
 style.border_width_top = 3
 style.content_margin_left = 32
 style.content_margin_right = 32
 style.content_margin_top = 24
 style.content_margin_bottom = 24
 panel.add_theme_stylebox_override("panel",style)
 var scroll := ScrollContainer.new()
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 panel.add_child(scroll)
 content = VBoxContainer.new()
 content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",12)
 scroll.add_child(content)
 var theme := Theme.new()
 theme.default_font_size = 20
 var focus := StyleBoxFlat.new()
 focus.bg_color = Color.TRANSPARENT
 focus.border_color = Color("ebd6a5")
 focus.set_border_width_all(2)
 theme.set_stylebox("focus","Button",focus)
 theme.set_stylebox("focus","CheckButton",focus)
 screen.theme = theme
 screen.hide()

func clear(heading: String) -> void:
 for node in content.get_children():
  content.remove_child(node)
  node.queue_free()
 first_focus = null
 screen.show()
 title = label(heading,28)
 title.add_theme_color_override("font_color",Color("dcc698"))

func label(text: String, font_size := 18) -> Label:
 var node := Label.new()
 node.text = text
 node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 node.add_theme_font_size_override("font_size",font_size)
 content.add_child(node)
 return node

func button(text: String, callback: Callable, disabled := false) -> Button:
 var node := Button.new()
 node.text = text
 node.custom_minimum_size.y = 42
 node.disabled = disabled
 content.add_child(node)
 node.pressed.connect(func(): get_node("/root/Soundscape").play_ui(); callback.call())
 if first_focus==null and not disabled: first_focus = node
 return node

func slider(text: String, value: float, callback: Callable) -> HSlider:
 var caption := label("%s · %d%%" % [text,roundi(value*100)])
 var node := HSlider.new()
 node.min_value = 0
 node.max_value = 100
 node.step = 1
 node.value = round(value*100)
 node.custom_minimum_size.y = 28
 content.add_child(node)
 node.value_changed.connect(func(v): caption.text = "%s · %d%%" % [text,roundi(v)]; callback.call(v/100.0))
 if first_focus==null: first_focus = node
 return node

func toggle(text: String, value: bool, callback: Callable) -> void:
 var node := CheckButton.new()
 node.text = text+" · "+("Sim" if value else "Não")
 node.button_pressed = value
 content.add_child(node)
 node.toggled.connect(func(v): node.text = text+" · "+("Sim" if v else "Não"); callback.call(v))
 if first_focus==null: first_focus = node

func focus_first() -> void:
 call_deferred("apply_focus")

func apply_focus() -> void:
 if screen.visible and is_instance_valid(first_focus) and first_focus.is_inside_tree(): first_focus.grab_focus()
