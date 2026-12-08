extends CanvasLayer
signal finished
signal selected(id: String)
var panel: PanelContainer
var speaker: Label
var body: Label
var actions: VBoxContainer
var objective: Label
var fade: ColorRect
var evidence_view: Control
var lines: Array = []
var cursor := 0

func _ready() -> void:
 layer = 30
 objective = Label.new()
 add_child(objective)
 objective.position = Vector2(24,82)
 objective.size = Vector2(460,110)
 objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 objective.add_theme_font_size_override("font_size",16)
 objective.add_theme_color_override("font_color",Color("d4c5a2"))
 objective.add_theme_color_override("font_shadow_color",Color.BLACK)
 objective.add_theme_constant_override("shadow_offset_x",2)
 objective.add_theme_constant_override("shadow_offset_y",2)
 panel = PanelContainer.new()
 add_child(panel)
 panel.anchor_left = 0.12
 panel.anchor_right = 0.88
 panel.anchor_top = 0.60
 panel.anchor_bottom = 0.96
 var style := StyleBoxFlat.new()
 style.bg_color = Color("151b19f7")
 style.border_color = Color("887454")
 style.border_width_top = 3
 style.content_margin_left = 28
 style.content_margin_right = 28
 style.content_margin_top = 18
 style.content_margin_bottom = 18
 panel.add_theme_stylebox_override("panel",style)
 var box := VBoxContainer.new()
 box.add_theme_constant_override("separation",12)
 panel.add_child(box)
 speaker = Label.new()
 speaker.add_theme_color_override("font_color",Color("c6aa77"))
 box.add_child(speaker)
 body = Label.new()
 body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 body.add_theme_font_size_override("font_size",21)
 body.size_flags_vertical = Control.SIZE_EXPAND_FILL
 box.add_child(body)
 evidence_view = preload("res://scripts/evidence_view.gd").new()
 box.add_child(evidence_view)
 evidence_view.hide()
 actions = VBoxContainer.new()
 box.add_child(actions)
 panel.hide()
 fade = ColorRect.new()
 add_child(fade)
 move_child(fade,0)
 fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 fade.color = Color(0.015,0.02,0.025,0)
 fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func clear_actions() -> void:
 for child in actions.get_children():
  actions.remove_child(child)
  child.queue_free()

func button(text: String, callback: Callable) -> void:
 var b := Button.new()
 b.text = text
 b.pressed.connect(callback)
 actions.add_child(b)
 b.grab_focus()

func speak(content: Array) -> void:
 lines = content
 cursor = 0
 panel.show()
 show_line()

func show_line() -> void:
 evidence_view.hide()
 panel.anchor_top = 0.60
 clear_actions()
 speaker.text = lines[cursor][0]
 body.text = lines[cursor][1]
 button("Continuar · Enter", advance)

func advance() -> void:
 cursor += 1
 if cursor >= lines.size():
  panel.hide()
  finished.emit()
 else: show_line()

func choose(title: String, text: String, options: Dictionary) -> void:
 evidence_view.hide()
 panel.anchor_top = 0.60
 panel.show()
 clear_actions()
 speaker.text = title
 body.text = text
 for id in options:
  button(options[id], func(): panel.hide(); selected.emit(id))

func _input(event: InputEvent) -> void:
 if not panel.visible: return
 # Enter é processado pelo botão; E nunca avança o diálogo que acabou de abrir.
 if event.is_action_pressed("ui_cancel"):
  get_node("/root/GameFlow").open_pause()
 if event is InputEventKey and event.physical_keycode in [KEY_E,KEY_ESCAPE,KEY_I]:
  get_viewport().set_input_as_handled()

func transition(midpoint: Callable = Callable(), reveal_alpha: float = 0.0) -> void:
 var tween := create_tween()
 tween.tween_property(fade,"color:a",1.0,0.35)
 await tween.finished
 if midpoint.is_valid(): midpoint.call()
 await get_tree().create_timer(0.3,false).timeout
 tween = create_tween()
 tween.tween_property(fade,"color:a",reveal_alpha,0.45)
 await tween.finished

func inspect_evidence(compared: bool) -> void:
 choose("BANCADA / COMPARAÇÃO" if compared else "BANCADA / PROCEDÊNCIA", "Observe o sinal e compare o estado registrado nas fichas." if compared else "O estojo identifica pessoa, posto e horário. A lâmina pode ser relacionada a uma ficha conhecida.", {"cancel":"Voltar sem registrar","observe":"Guardar esta observação"})
 panel.anchor_top = 0.28
 evidence_view.compared = compared
 evidence_view.show()
 evidence_view.queue_redraw()
