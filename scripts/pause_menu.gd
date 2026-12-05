extends Control

func _ready() -> void:
	$VBoxContainer/ResumeButton.pressed.connect(_on_resume_pressed)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)
	$VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

func _on_resume_pressed() -> void:
	resume_game()

func _on_settings_pressed() -> void:
	print("Otwórz ustawienia")

func _on_menu_pressed() -> void:
	get_tree().paused = false
	queue_free()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_restart_pressed() -> void:
	get_tree().paused = false
	
	var current_scene_path = get_tree().current_scene.scene_file_path
	
	if "Tutorial" in current_scene_path:
		queue_free()
		get_tree().reload_current_scene()
	else:
		GameManager.clear_save()
		queue_free()
		get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		resume_game()
		get_viewport().set_input_as_handled()

func resume_game() -> void:
	get_tree().paused = false
	queue_free()
