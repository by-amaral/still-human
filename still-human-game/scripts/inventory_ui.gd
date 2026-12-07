extends CanvasLayer
var inventory: Node
var manager: Node
var screen: Control
var rows: VBoxContainer
var details: Label
var read_button: Button
var reader: PanelContainer
var reading: Label
var selected: String = ""
var heading: Label

func _ready() -> void:
	inventory = get_node("/root/InventorySession")
	manager = get_parent().get_node("Interaction")
	layer = 5
	screen = Control.new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02,0.025,0.025,0.8)
	screen.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	screen.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.anchor_left = 0.18
	panel.anchor_right = 0.82
	panel.anchor_top = 0.14
	panel.anchor_bottom = 0.86
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10,0.12,0.105,1)
	style.border_color = Color(0.43,0.4,0.3,1)
	style.set_border_width_all(2)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel",style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	panel.add_child(content)
	var header := HBoxContainer.new()
	content.add_child(header)
	var bag := TextureRect.new()
	bag.texture = load("res://assets/atlas/backpack.tres")
	bag.custom_minimum_size = Vector2(62, 66)
	bag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(bag)
	heading = Label.new()
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size",24)
	header.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	details = Label.new()
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(details)
	read_button = Button.new()
	read_button.text = "Ler documento"
	read_button.pressed.connect(open_document)
	content.add_child(read_button)
	var close := Button.new()
	close.text = "Fechar mochila · I / Esc"
	close.pressed.connect(close_inventory)
	content.add_child(close)
	reader = PanelContainer.new()
	screen.add_child(reader)
	reader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reader.anchor_left = 0.14
	reader.anchor_right = 0.86
	reader.anchor_top = 0.1
	reader.anchor_bottom = 0.9
	var paper := StyleBoxTexture.new()
	paper.texture = load("res://assets/sources/journal_paper.png")
	paper.content_margin_left = 45
	paper.content_margin_right = 45
	paper.content_margin_top = 45
	paper.content_margin_bottom = 45
	reader.add_theme_stylebox_override("panel",paper)
	var page := VBoxContainer.new()
	reader.add_child(page)
	var page_scroll := ScrollContainer.new()
	page_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(page_scroll)
	reading = Label.new()
	reading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reading.add_theme_color_override("font_color",Color(0.18,0.14,0.1))
	reading.add_theme_font_size_override("font_size",20)
	page_scroll.add_child(reading)
	var back := Button.new()
	back.text = "Voltar à mochila · Esc"
	back.pressed.connect(func(): reader.hide())
	page.add_child(back)
	reader.hide()
	screen.hide()
	inventory.changed.connect(refresh)
	refresh()

func refresh() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	heading.text = "MOCHILA  /  NEVILLE    %d / %d espaços" % [inventory.stacks.size(),inventory.capacity]
	for category in ["supplies","documents"]:
		var label := Label.new()
		label.text = "SUPRIMENTOS" if category == "supplies" else "DOCUMENTOS"
		rows.add_child(label)
		for id in inventory.Catalog.ITEMS:
			var item: Dictionary = inventory.Catalog.ITEMS[id]
			if item.category != category or inventory.count(id) == 0: continue
			var button := Button.new()
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.icon = load(item.icon)
			button.add_theme_constant_override("icon_max_width",32)
			button.text = item.name + ("  ×%d" % inventory.count(id) if category == "supplies" else "")
			button.pressed.connect(select.bind(id))
			rows.add_child(button)
	select(selected)

func select(id: String) -> void:
	selected = id
	read_button.visible = id in inventory.documents
	details.text = inventory.Catalog.ITEMS[id].description if inventory.Catalog.ITEMS.has(id) else "Selecione um item. Suprimentos ocupam espaços; documentos ficam separados."

func open_document() -> void:
	if selected not in inventory.documents: return
	reading.text = inventory.Catalog.ITEMS[selected].text
	reader.show()
	var story = get_tree().get_first_node_in_group("campaign")
	if story: story.read_document(selected)

func open_inventory() -> void:
	if manager.panel_open or manager.player.get_node("Combat").busy() or inventory.player_health <= 0: return
	manager.panel_open = true
	manager.player.controls_enabled = false
	manager.hud.show_target(null)
	refresh()
	screen.show()

func close_inventory() -> void:
	reader.hide()
	screen.hide()
	manager.panel_open = false
	manager.player.controls_enabled = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_I:
			if screen.visible: close_inventory()
			else: open_inventory()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_cancel") and screen.visible:
			if reader.visible: reader.hide()
			else: close_inventory()
			get_viewport().set_input_as_handled()

func _unhandled_input(_event: InputEvent) -> void:
	if screen.visible: get_viewport().set_input_as_handled()
