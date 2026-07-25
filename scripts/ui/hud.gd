class_name HUD
extends CanvasLayer

## HUD - Heads-Up Display for the game

# Health bar
@onready var health_bar: ProgressBar = $HealthBar
@onready var health_label: Label = $HealthBar/HealthLabel

# Stamina bar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var stamina_label: Label = $StaminaBar/StaminaLabel

# Ammo display
@onready var ammo_label: Label = $AmmoDisplay

# Score display
@onready var score_label: Label = $ScoreDisplay

# Wave display
@onready var wave_label: Label = $WaveDisplay

# Kills display
@onready var kills_label: Label = $KillsDisplay

# Crosshair
@onready var crosshair: Control = $Crosshair

# Game over panel
@onready var game_over_panel: Panel = $GameOverPanel
@onready var game_over_label: Label = $GameOverPanel/GameOverLabel
@onready var restart_button: Button = $GameOverPanel/RestartButton

# Pause menu
@onready var pause_panel: Panel = $PausePanel
@onready var resume_button: Button = $PausePanel/ResumeButton
@onready var quit_button: Button = $PausePanel/QuitButton

# Round timer
@onready var timer_label: Label = $TimerDisplay

# References
var game_manager: GameManager = null
var round_manager: RoundManager = null
var ecs: ECSManager = null

# Player entity ID
var player_id: int = -1


func _ready() -> void:
	# Get references
	game_manager = get_node_or_null("/root/GameManager")
	round_manager = get_node_or_null("/root/RoundManager")
	ecs = get_node_or_null("/root/ECS")
	
	# Connect signals
	if game_manager != null:
		game_manager.connect("game_state_changed", Callable(self, "_on_game_state_changed"))
		game_manager.connect("score_changed", Callable(self, "_on_score_changed"))
		game_manager.connect("kills_changed", Callable(self, "_on_kills_changed"))
		game_manager.connect("headshots_changed", Callable(self, "_on_headshots_changed"))
		game_manager.connect("player_died", Callable(self, "_on_player_died"))
	
	if round_manager != null:
		round_manager.connect("round_started", Callable(self, "_on_round_started"))
		round_manager.connect("round_ended", Callable(self, "_on_round_ended"))
		round_manager.connect("wave_started", Callable(self, "_on_wave_started"))
		round_manager.connect("round_time_updated", Callable(self, "_on_round_time_updated"))
	
	# Connect button signals
	restart_button.pressed.connect(_on_restart_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# Hide panels
	game_over_panel.hide()
	pause_panel.hide()
	
	# Get player ID
	if game_manager != null:
		player_id = game_manager.get_player()
		update_hud()


func _process(delta: float) -> void:
	# Update HUD every frame
	update_hud()


## Update HUD elements
func update_hud() -> void:
	if ecs == null or player_id == -1:
		return
	
	# Update health
	update_health()
	
	# Update stamina
	update_stamina()
	
	# Update ammo
	update_ammo()
	
	# Update score
	update_score()
	
	# Update wave info
	update_wave_info()


## Update health display
func update_health() -> void:
	if ecs == null or player_id == -1:
		return
	
	var health = ecs.get_component(player_id, "Health")
	if health != null:
		var health_percent = (health.current_health / health.max_health) * 100
		health_bar.value = health_percent
		health_label.text = "%d/%d" % [int(health.current_health), int(health.max_health)]


## Update stamina display
func update_stamina() -> void:
	if ecs == null or player_id == -1:
		return
	
	var movement = ecs.get_component(player_id, "Movement")
	if movement != null:
		var stamina_percent = (movement.current_stamina / movement.max_stamina) * 100
		stamina_bar.value = stamina_percent
		stamina_label.text = "%d/%d" % [int(movement.current_stamina), int(movement.max_stamina)]


## Update ammo display
func update_ammo() -> void:
	if ecs == null or player_id == -1:
		return
	
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		ammo_label.text = "%d / %d" % [weapon.current_ammo, weapon.current_reserve]


## Update score display
func update_score() -> void:
	if game_manager == null:
		return
	
	score_label.text = "Score: %d" % game_manager.score


## Update wave info display
func update_wave_info() -> void:
	if round_manager == null:
		return
	
	wave_label.text = "Wave: %d" % round_manager.current_round


## Game state changed
func _on_game_state_changed(old_state: int, new_state: int) -> void:
	match new_state:
		GameManager.GameState.PAUSED:
			pause_panel.show()
			
		GameManager.GameState.PLAYING:
			pause_panel.hide()
			game_over_panel.hide()
			
		GameManager.GameState.GAME_OVER:
			game_over_panel.show()
			game_over_label.text = "GAME OVER"
			
		GameManager.GameState.VICTORY:
			game_over_panel.show()
			game_over_label.text = "VICTORY!"


## Score changed
func _on_score_changed(new_score: int, delta: int) -> void:
	# Score is updated in update_hud()
	pass


## Kills changed
func _on_kills_changed(new_kills: int) -> void:
	if kills_label != null:
		kills_label.text = "Kills: %d" % new_kills


## Headshots changed
func _on_headshots_changed(new_headshots: int) -> void:
	# Could add headshot display
	pass


## Player died
func _on_player_died() -> void:
	game_over_panel.show()
	game_over_label.text = "YOU DIED"


## Round started
func _on_round_started(round_number: int, special_type: int) -> void:
	# Could show round start notification
	pass


## Round ended
func _on_round_ended(round_number: int) -> void:
	# Could show round end notification
	pass


## Wave started
func _on_wave_started(wave_number: int) -> void:
	# Could show wave start notification
	pass


## Round time updated
func _on_round_time_updated(remaining_time: float) -> void:
	if timer_label != null:
		timer_label.text = "Time: %d" % int(remaining_time)


## Restart button pressed
func _on_restart_pressed() -> void:
	if game_manager != null:
		game_manager.start_game()
	
	game_over_panel.hide()


## Resume button pressed
func _on_resume_pressed() -> void:
	if game_manager != null:
		game_manager.resume_game()


## Quit button pressed
func _on_quit_pressed() -> void:
	get_tree().quit()
