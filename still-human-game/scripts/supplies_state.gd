extends Node
var food: int = 2
var wood: int = 2
var meals: int = 0
var stored: int = 3
var energy: int = 65
func _ready() -> void:
	add_to_group("supplies_state")
func summary() -> String:
	return "MOCHILA\n\nMantimentos: %d\nRefeições: %d\nTábuas: %d\n\nDisposição: %d / 100\n\nUse o fogão para preparar comida, a mesa para comer e a cama para descansar." % [food, meals, wood, energy]
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_I:
		var interaction = get_parent().get_node("Interaction")
		if interaction.panel_open:
			interaction.close_panel()
		else:
			interaction.panel_open = true
			interaction.player.controls_enabled = false
			interaction.hud.show_description("Pertences de Neville", summary())
		get_viewport().set_input_as_handled()
