class_name GameManager
extends Node

## Game Manager - Central game state and management

# Game state
@export enum GameState { MENU, LOADING, PLAYING, PAUSED, GAME_OVER, VICTORY }
@export var current_state: GameState = GameState.MENU

# Game mode
@export enum GameMode { SURVIVAL, CAMPAIGN, HORDE, TIME_TRIAL }
@export var game_mode: GameMode = GameMode.SURVIVAL

# Difficulty
@export enum Difficulty { EASY, NORMAL, HARD, INSANE }
@export var difficulty: Difficulty = Difficulty.NORMAL

# Player reference
@export var player_entity_id: int = -1

# Score and statistics
@export var score: int = 0
@export var kills: int = 0
@export var headshots: int = 0
@export var time_survived: float = 0.0
@export var waves_survived: int = 0

# Game settings
@export var max_players: int = 4
@export var friendly_fire: bool = false
@export var infinite_ammo: bool = false
@export var god_mode: bool = false

# UI references
@export var hud: Node = null
@export var pause_menu: Node = null
@export var game_over_screen: Node = null

# Signals
signal game_state_changed(old_state: GameState, new_state: GameState)
signal player_died()
signal game_started()
signal game_paused()
signal game_resumed()
signal game_ended()
signal score_changed(new_score: int, delta: int)
signal kills_changed(new_kills: int)
signal headshots_changed(new_headshots: int)


func _ready() -> void:
	# Initialize game
	initialize_game()


func _process(delta: float) -> void:
	# Update game timer
	if current_state == GameState.PLAYING:
		time_survived += delta


## Initialize the game
func initialize_game() -> void:
	set_state(GameState.MENU)


## Start a new game
func start_game(mode: GameMode = GameMode.SURVIVAL, diff: Difficulty = Difficulty.NORMAL) -> void:
	game_mode = mode
	difficulty = diff
	
	# Reset statistics
	score = 0
	kills = 0
	headshots = 0
	time_survived = 0.0
	waves_survived = 0
	
	# Set game state
	set_state(GameState.LOADING)
	
	# Load level
	yield(load_level(), "completed")
	
	# Start round manager
	var round_manager = get_node_or_null("/root/RoundManager")
	if round_manager != null:
		round_manager.start_rounds()
	
	# Set game state to playing
	set_state(GameState.PLAYING)
	game_started.emit()


## Load the game level
func load_level() -> void:
	# Load the main game scene
	var scene = preload("res://scenes/levels/main_level.tscn")
	get_tree().change_scene_to(scene)


## Pause the game
func pause_game() -> void:
	if current_state == GameState.PLAYING:
		set_state(GameState.PAUSED)
		get_tree().paused = true
		game_paused.emit()


## Resume the game
func resume_game() -> void:
	if current_state == GameState.PAUSED:
		set_state(GameState.PLAYING)
		get_tree().paused = false
		game_resumed.emit()


## End the game
func end_game(victory: bool = false) -> void:
	if victory:
		set_state(GameState.VICTORY)
	else:
		set_state(GameState.GAME_OVER)
	
	get_tree().paused = true
	game_ended.emit()


## Set game state
func set_state(new_state: GameState) -> void:
	var old_state = current_state
	current_state = new_state
	game_state_changed.emit(old_state, new_state)


## Add score
func add_score(points: int) -> void:
	score += points
	score_changed.emit(score, points)


## Add kill
func add_kill(is_headshot: bool = false) -> void:
	kills += 1
	kills_changed.emit(kills)
	
	if is_headshot:
		headshots += 1
		headshots_changed.emit(headshots)
		add_score(100)  # Bonus for headshot
	else:
		add_score(50)


## Player died
func on_player_died() -> void:
	player_died.emit()
	
	if game_mode == GameMode.SURVIVAL:
		end_game(false)


## Set player entity
func set_player(entity_id: int) -> void:
	player_entity_id = entity_id


## Get player entity
func get_player() -> int:
	return player_entity_id


## Get game difficulty multiplier
func get_difficulty_multiplier() -> float:
	match difficulty:
		Difficulty.EASY:
			return 0.5
		Difficulty.NORMAL:
			return 1.0
		Difficulty.HARD:
			return 1.5
		Difficulty.INSANE:
			return 2.0
		_:
			return 1.0


## Get zombie spawn rate based on difficulty
func get_zombie_spawn_rate() -> float:
	var base_rate = 1.0
	match difficulty:
		Difficulty.EASY:
			return base_rate * 0.7
		Difficulty.NORMAL:
			return base_rate
		Difficulty.HARD:
			return base_rate * 1.5
		Difficulty.INSANE:
			return base_rate * 2.5
		_:
			return base_rate


## Get zombie health multiplier based on difficulty
func get_zombie_health_multiplier() -> float:
	match difficulty:
		Difficulty.EASY:
			return 0.5
		Difficulty.NORMAL:
			return 1.0
		Difficulty.HARD:
			return 1.5
		Difficulty.INSANE:
			return 2.0
		_:
			return 1.0


## Get zombie damage multiplier based on difficulty
func get_zombie_damage_multiplier() -> float:
	match difficulty:
		Difficulty.EASY:
			return 0.5
		Difficulty.NORMAL:
			return 1.0
		Difficulty.HARD:
			return 1.5
		Difficulty.INSANE:
			return 2.5
		_:
			return 1.0


## Save game state
func save_game() -> Dictionary:
	return {
		"score": score,
		"kills": kills,
		"headshots": headshots,
		"time_survived": time_survived,
		"waves_survived": waves_survived,
		"game_mode": game_mode,
		"difficulty": difficulty
	}


## Load game state
func load_game(data: Dictionary) -> void:
	if data.has("score"):
		score = data["score"]
	if data.has("kills"):
		kills = data["kills"]
	if data.has("headshots"):
		headshots = data["headshots"]
	if data.has("time_survived"):
		time_survived = data["time_survived"]
	if data.has("waves_survived"):
		waves_survived = data["waves_survived"]
	if data.has("game_mode"):
		game_mode = data["game_mode"]
	if data.has("difficulty"):
		difficulty = data["difficulty"]
