extends Control


func _on_button_toggled(toggled_on: bool) -> void:
	Engine.time_scale = int(!toggled_on)
