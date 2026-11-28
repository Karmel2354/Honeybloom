extends Control


func _on_continue_pressed() -> void:
	GameManager.current_level += 1
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
