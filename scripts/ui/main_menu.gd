extends Control

## Main Menu Controller

# Button references
@onready var play_button: Button = $PlayButton
@onready var settings_button: Button = $SettingsButton
@onready var quit_button: Button = $QuitButton


func _ready() -> void:
	# Connect button signals
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


## Play button pressed
func _on_play_pressed() -> void:
	# Start the game
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.start_game(GameManager.GameMode.SURVIVAL, GameManager.Difficulty.NORMAL)


## Settings button pressed
func _on_settings_pressed() -> void:
	# Open settings menu
	get_tree().change_scene_to_file("res://scenes/ui/settings_menu.tscn")


## Quit button pressed
func _on_quit_pressed() -> void:
	get_tree().quit()
