extends Control

func _on_button_pressed() -> void:
	get_parent().current_time = get_parent().closing_time-1
