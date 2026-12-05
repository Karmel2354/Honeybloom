extends Control

func _ready() -> void:
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/LoadButton.pressed.connect(_on_load_pressed)
	$VBoxContainer/TutorialButton.pressed.connect(_on_tutorial_pressed)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)
	
	if not FileAccess.file_exists(GameManager.SAVE_PATH):
		$VBoxContainer/LoadButton.disabled = true
		$VBoxContainer/LoadButton.text = "Load Game (Brak zapisu)"

func _on_start_pressed() -> void:
	GameManager.clear_save()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_tutorial_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Tutorial.tscn")

func _on_load_pressed() -> void:
	if FileAccess.file_exists(GameManager.SAVE_PATH):
		GameManager.load_game()
		
		match GameManager.current_scene_state:
			"summary":
				get_tree().change_scene_to_file("res://scenes/LevelSummary.tscn")
			"shop":
				get_tree().change_scene_to_file("res://scenes/Shop.tscn")
			_:
				get_tree().change_scene_to_file("res://scenes/Main.tscn")
	else:
		print("Brak pliku zapisu!")

func _on_settings_pressed() -> void:
	print("Otwórz ustawienia (do zaimplementowania)")
	# get_tree().change_scene_to_file("res://scenes/Settings.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
