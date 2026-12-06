extends Control

@export var scale_modifier : float
func _ready() -> void:
	$Button.text = str(int(scale_modifier),'x speed')
func _on_button_button_down() -> void:
	Engine.time_scale = scale_modifier

func _on_button_button_up() -> void:
	Engine.time_scale = 1
