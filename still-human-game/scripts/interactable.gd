class_name WorldInteractable
extends Node2D

@export var display_name: String = "Examinar"
@export_multiline var description: String = ""
@export var interaction_radius: float = 86.0


func _ready() -> void:
	add_to_group("interactables")


func prompt_text() -> String:
	return "E · " + display_name


func interact() -> String:
	return description
