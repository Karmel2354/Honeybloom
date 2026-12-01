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
	GameManager.balance = 0
	GameManager.current_level = 1
	GameManager.current_round = 1
	GameManager.player_deck = [
		"rs1", "bs1", "ys1", "ws1", "ybs1",
		"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]
	GameManager.player_relics.clear()
	queue_free()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func resume_game() -> void:
	get_tree().paused = false
	queue_free()
